import 'dart:async';
import 'package:dio/dio.dart';
import '../core/app_logger.dart';
import '../network/connectivity_service.dart';
import '../storage/device_session_storage.dart';
import '../storage/hive_cache_store.dart';
import '../storage/mutation_queue_store.dart';

class SyncProgressEvent {
  final int total;
  final int synced;
  final int failed;
  final bool isSyncing;
  final String? lastError;

  const SyncProgressEvent({
    required this.total,
    required this.synced,
    required this.failed,
    required this.isSyncing,
    this.lastError,
  });
}

/// Replays queued offline mutations (`POST`, `PUT`, `PATCH`, `DELETE`) in strict FIFO
/// order whenever [ConnectivityService] transitions back online, invalidating stale
/// Hive caches and emitting real-time [SyncProgressEvent] updates for Flutter UI badges.
class SyncEngine {
  final Dio _dio;
  final MutationQueueStore _mutationQueue;
  final HiveCacheStore _cacheStore;
  final ConnectivityService _connectivity;
  final DeviceSessionStorage _sessionStorage;
  final ApiLogger _logger;

  final StreamController<SyncProgressEvent> _progressController =
      StreamController<SyncProgressEvent>.broadcast();

  StreamSubscription<bool>? _connSub;
  bool _isSyncing = false;
  static const int maxRetries = 5;

  SyncEngine({
    required Dio dio,
    required MutationQueueStore mutationQueue,
    required HiveCacheStore cacheStore,
    required ConnectivityService connectivity,
    required DeviceSessionStorage sessionStorage,
    required ApiLogger logger,
  })  : _dio = dio,
        _mutationQueue = mutationQueue,
        _cacheStore = cacheStore,
        _connectivity = connectivity,
        _sessionStorage = sessionStorage,
        _logger = logger;

  Stream<SyncProgressEvent> get onSyncProgress => _progressController.stream;
  bool get isSyncing => _isSyncing;
  int get pendingCount => _mutationQueue.pendingCount;

  void startAutoSync() {
    _connSub?.cancel();
    _connSub = _connectivity.onStatusChanged.listen((online) {
      if (online && _mutationQueue.pendingCount > 0) {
        _logger.info('Connectivity restored — triggering SyncEngine replay...');
        syncNow();
      }
    });
  }

  /// Flushes all pending offline mutations in chronological FIFO order.
  Future<SyncProgressEvent> syncNow() async {
    if (_isSyncing) {
      return SyncProgressEvent(
        total: _mutationQueue.pendingCount,
        synced: 0,
        failed: 0,
        isSyncing: true,
      );
    }

    if (!_connectivity.isOnline) {
      return SyncProgressEvent(
        total: _mutationQueue.pendingCount,
        synced: 0,
        failed: 0,
        isSyncing: false,
        lastError: 'Device is still offline.',
      );
    }

    final pending = _mutationQueue.getAllOrdered();
    if (pending.isEmpty) {
      return const SyncProgressEvent(total: 0, synced: 0, failed: 0, isSyncing: false);
    }

    _isSyncing = true;
    int synced = 0;
    int failed = 0;
    String? lastErr;

    _progressController.add(SyncProgressEvent(
      total: pending.length,
      synced: 0,
      failed: 0,
      isSyncing: true,
    ));

    for (final item in pending) {
      if (!_connectivity.isOnline) break;

      try {
        await _dio.request<dynamic>(
          item.path,
          data: item.body,
          queryParameters: item.queryParameters,
          options: Options(
            method: item.method,
            headers: {'X-Idempotency-Key': item.idempotencyKey},
            extra: {'skipOfflineQueue': true},
          ),
        );

        await _mutationQueue.remove(item.id);
        await _cacheStore.invalidatePrefixes(
          HiveCacheStore.deriveInvalidationPrefixes(item.path),
        );
        synced++;
        _logger.info('[SyncEngine] Replayed ${item.method} ${item.path} ($synced/${pending.length})');
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        // Drop unrecoverable 4xx client conflicts (except 401/408/429) so queue is never blocked
        if (status != null && status >= 400 && status < 500 && status != 401 && status != 408 && status != 429) {
          _logger.error('[SyncEngine] Dropping unrecoverable ${item.method} ${item.path} (HTTP $status)');
          await _mutationQueue.remove(item.id);
          failed++;
          lastErr = 'HTTP $status on ${item.path}';
        } else {
          final nextRetry = item.retryCount + 1;
          lastErr = e.message ?? 'Sync replay failed';
          if (nextRetry >= maxRetries) {
            await _mutationQueue.remove(item.id);
            failed++;
          } else {
            await _mutationQueue.update(
              item.copyWith(retryCount: nextRetry, lastError: lastErr),
            );
            failed++;
          }
        }
      }

      _progressController.add(SyncProgressEvent(
        total: pending.length,
        synced: synced,
        failed: failed,
        isSyncing: true,
        lastError: lastErr,
      ));
    }

    _isSyncing = false;
    if (synced > 0) {
      await _sessionStorage.setLastSyncAt(DateTime.now());
    }

    final finalEvent = SyncProgressEvent(
      total: pending.length,
      synced: synced,
      failed: failed,
      isSyncing: false,
      lastError: lastErr,
    );
    _progressController.add(finalEvent);
    return finalEvent;
  }

  Future<void> dispose() async {
    await _connSub?.cancel();
    await _progressController.close();
  }
}
