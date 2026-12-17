import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import '../config/api_client_config.dart';
import '../core/app_error.dart';
import '../core/app_logger.dart';
import '../network/connectivity_service.dart';
import '../storage/hive_cache_store.dart';
import '../storage/mutation_queue_store.dart';

/// Dio Interceptor providing:
/// - **Offline GET Caching (`HiveCacheStore`)** with configurable [CachePolicy] & TTL.
/// - **Automatic Cache Invalidation** on `POST`, `PUT`, `PATCH`, `DELETE`.
/// - **Durable Offline Mutation Queue (`MutationQueueStore`)** when shop-floor tablets
///   submit mutations while offline (replayed automatically by [SyncEngine]).
class OfflineCacheInterceptor extends Interceptor {
  final Dio? _dio;
  final HiveCacheStore _cacheStore;
  final MutationQueueStore _mutationQueue;
  final ConnectivityService _connectivity;
  final ApiClientConfig _config;
  final ApiLogger _logger;

  OfflineCacheInterceptor({
    Dio? dio,
    required HiveCacheStore cacheStore,
    required MutationQueueStore mutationQueue,
    required ConnectivityService connectivity,
    required ApiClientConfig config,
    required ApiLogger logger,
  })  : _dio = dio,
        _cacheStore = cacheStore,
        _mutationQueue = mutationQueue,
        _connectivity = connectivity,
        _config = config,
        _logger = logger;

  CachePolicy _resolvePolicy(RequestOptions options) {
    final override = options.extra['cachePolicy'];
    if (override is CachePolicy) return override;
    if (options.path.startsWith('/api/oauth/') ||
        options.path.startsWith('/api/auth/') ||
        options.path.startsWith('/oauth/') ||
        options.path.startsWith('/auth/')) {
      return CachePolicy.networkOnly;
    }
    return _config.defaultCachePolicy;
  }

  Duration _resolveTtl(RequestOptions options) {
    final override = options.extra['cacheTtl'];
    if (override is Duration) return override;
    return _config.defaultCacheTtl;
  }

  bool _isMutation(String method) {
    final m = method.toUpperCase();
    return m == 'POST' || m == 'PUT' || m == 'PATCH' || m == 'DELETE';
  }

  bool _shouldSkipOfflineQueue(RequestOptions options, String method) {
    if (options.extra['skipOfflineQueue'] == true) return true;
    final path = options.path;
    if (path.startsWith('/api/oauth/') ||
        path.startsWith('/api/auth/') ||
        path.startsWith('/oauth/') ||
        path.startsWith('/auth/') ||
        path.endsWith('/optimize')) {
      return true;
    }
    // Dependent multi-step wizard mutations that return or chain server-assigned IDs
    if (method == 'POST' &&
        (path == '/api/sales/quotes' ||
            (path.startsWith('/api/sales/quotes/') &&
                path.endsWith('/convert')) ||
            (path.startsWith('/api/sales/orders/') &&
                path.endsWith('/invoice')) ||
            path == '/api/sales/price-versions' ||
            path == '/api/catalog-items' ||
            path == '/api/inventory/transfers' ||
            path == '/api/branch-inventory/adjust' ||
            path == '/api/procurement/purchase-orders' ||
            path == '/api/procurement/receipts' ||
            path == '/api/procurement/cash-and-carry' ||
            path == '/api/invoices')) {
      return true;
    }
    return false;
  }

  Future<void> _revalidateInBackground(RequestOptions options) async {
    final dio = _dio;
    if (dio == null) return;
    try {
      await dio.fetch<dynamic>(
        options.copyWith(
          extra: {
            ...options.extra,
            '_swrBackgroundRefresh': true,
          },
        ),
      );
      _logger.debug('[SWR Revalidate] Refreshed cache for ${options.path}');
    } catch (err) {
      _logger.debug('[SWR Revalidate] Background refresh skipped/failed for ${options.path}: $err');
    }
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final method = options.method.toUpperCase();

    // 1. Handle GET Requests according to CachePolicy
    if (method == 'GET') {
      if (options.extra['_swrBackgroundRefresh'] == true) {
        return handler.next(options);
      }

      final policy = _resolvePolicy(options);
      if (policy == CachePolicy.networkOnly) {
        return handler.next(options);
      }

      final cacheKey = _cacheStore.buildKey(method, options.path, options.queryParameters);
      final cached = _cacheStore.get(cacheKey);

      if (!_connectivity.isOnline) {
        if (cached != null) {
          _logger.info('[OfflineCache HIT] Serving cached GET ${options.path}');
          return handler.resolve(_buildSyntheticResponse(options, cached.statusCode, cached.jsonBody, fromCache: true));
        }
        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            error: const ApiException(
              code: AppErrorCode.networkOffline,
              message: 'Device is offline and no cached response is available.',
            ),
          ),
        );
      }

      if (policy == CachePolicy.cacheFirst && cached != null && !cached.isExpired) {
        _logger.debug('[CacheFirst HIT] ${options.path}');
        return handler.resolve(_buildSyntheticResponse(options, cached.statusCode, cached.jsonBody, fromCache: true));
      }

      if (policy == CachePolicy.staleWhileRevalidate && cached != null) {
        _logger.debug('[SWR HIT] Serving cached GET ${options.path} & revalidating in background');
        unawaited(_revalidateInBackground(options));
        return handler.resolve(_buildSyntheticResponse(options, cached.statusCode, cached.jsonBody, fromCache: true));
      }

      return handler.next(options);
    }

    // 2. Handle Mutations (POST, PUT, PATCH, DELETE)
    if (_isMutation(method)) {
      final skipQueue = _shouldSkipOfflineQueue(options, method);

      if (!_connectivity.isOnline) {
        if (_config.enableOfflineMutationQueue && !skipQueue) {
          final queued = QueuedMutation.create(
            method: method,
            path: options.path,
            queryParameters: options.queryParameters,
            body: options.data,
          );
          await _mutationQueue.enqueue(queued);
          await _cacheStore.invalidatePrefixes(
            HiveCacheStore.deriveInvalidationPrefixes(options.path),
          );

          _logger.warn(
            '[OfflineQueue] Queued ${queued.method} ${queued.path} (id=${queued.id})',
          );

          final syntheticEnvelope = jsonEncode({
            'success': true,
            'data': {
              'queuedMutationId': queued.id,
              'idempotencyKey': queued.idempotencyKey,
              'queuedAt': queued.createdAt.toIso8601String(),
            },
            'message': 'Operation queued offline and will sync automatically when reconnected.',
            'meta': {'queuedOffline': true},
          });

          return handler.resolve(
            _buildSyntheticResponse(options, 202, syntheticEnvelope, queuedOffline: true),
          );
        }

        return handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
            error: const ApiException(
              code: AppErrorCode.networkOffline,
              message: 'This operation requires an active internet connection and cannot be queued offline.',
            ),
          ),
        );
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final method = response.requestOptions.method.toUpperCase();
    final path = response.requestOptions.path;

    // Store successful JSON GET responses in Hive
    if (method == 'GET' &&
        response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300 &&
        response.requestOptions.responseType != ResponseType.bytes) {
      final policy = _resolvePolicy(response.requestOptions);
      if (policy != CachePolicy.networkOnly && response.data != null) {
        final cacheKey = _cacheStore.buildKey(
          method,
          path,
          response.requestOptions.queryParameters,
        );
        final serialized = response.data is String
            ? response.data as String
            : jsonEncode(response.data);
        await _cacheStore.put(
          CachedHttpEntry(
            cacheKey: cacheKey,
            urlPath: path,
            statusCode: response.statusCode!,
            jsonBody: serialized,
            cachedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
            ttlMs: _resolveTtl(response.requestOptions).inMilliseconds,
          ),
        );
      }
    }

    // Invalidate affected domain caches on successful mutations
    if (_isMutation(method) &&
        response.statusCode != null &&
        response.statusCode! >= 200 &&
        response.statusCode! < 300) {
      final prefixes = HiveCacheStore.deriveInvalidationPrefixes(path);
      final removed = await _cacheStore.invalidatePrefixes(prefixes);
      if (removed > 0) {
        _logger.debug('Invalidated $removed cached entries after $method $path');
      }
    }

    handler.next(response);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    // Fallback to Hive cache on network failure / 502 / 503 / 504 for GET requests
    if (options.method.toUpperCase() == 'GET' &&
        _resolvePolicy(options) != CachePolicy.networkOnly) {
      final isTransient = err.type == DioExceptionType.connectionError ||
          err.type == DioExceptionType.connectionTimeout ||
          (err.response?.statusCode != null && err.response!.statusCode! >= 500);

      if (isTransient) {
        final cacheKey = _cacheStore.buildKey('GET', options.path, options.queryParameters);
        final cached = _cacheStore.get(cacheKey);
        if (cached != null) {
          _logger.warn('[OfflineFallback HIT] Serving stale cache for ${options.path}');
          return handler.resolve(
            _buildSyntheticResponse(options, cached.statusCode, cached.jsonBody, fromCache: true),
          );
        }
      }
    }

    handler.next(err);
  }

  Response<dynamic> _buildSyntheticResponse(
    RequestOptions options,
    int statusCode,
    String rawJson, {
    bool fromCache = false,
    bool queuedOffline = false,
  }) {
    dynamic parsed;
    try {
      parsed = jsonDecode(rawJson);
    } catch (_) {
      parsed = rawJson;
    }

    return Response<dynamic>(
      requestOptions: options,
      statusCode: statusCode,
      data: parsed,
      headers: Headers.fromMap({
        'content-type': ['application/json'],
        if (fromCache) 'x-offline-cache': ['HIT'],
        if (queuedOffline) 'x-offline-queued': ['TRUE'],
      }),
    );
  }
}
