import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

/// Represents an offline write operation (`POST`, `PUT`, `PATCH`, `DELETE`) queued
/// in Hive when the shop-floor tablet or mobile device loses network connectivity.
class QueuedMutation {
  final String id;
  final String idempotencyKey;
  final String method;
  final String path;
  final Map<String, dynamic>? queryParameters;
  final dynamic body;
  final DateTime createdAt;
  final int retryCount;
  final String? lastError;

  const QueuedMutation({
    required this.id,
    required this.idempotencyKey,
    required this.method,
    required this.path,
    this.queryParameters,
    this.body,
    required this.createdAt,
    this.retryCount = 0,
    this.lastError,
  });

  factory QueuedMutation.create({
    required String method,
    required String path,
    Map<String, dynamic>? queryParameters,
    dynamic body,
  }) {
    final id = const Uuid().v4();
    return QueuedMutation(
      id: id,
      idempotencyKey: 'offline-$id',
      method: method.toUpperCase(),
      path: path,
      queryParameters: queryParameters,
      body: body,
      createdAt: DateTime.now().toUtc(),
    );
  }

  QueuedMutation copyWith({int? retryCount, String? lastError}) {
    return QueuedMutation(
      id: id,
      idempotencyKey: idempotencyKey,
      method: method,
      path: path,
      queryParameters: queryParameters,
      body: body,
      createdAt: createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastError: lastError ?? this.lastError,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'idempotencyKey': idempotencyKey,
        'method': method,
        'path': path,
        'queryParameters': queryParameters,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'retryCount': retryCount,
        'lastError': lastError,
      };

  factory QueuedMutation.fromJson(Map<String, dynamic> json) {
    return QueuedMutation(
      id: json['id'] as String,
      idempotencyKey: json['idempotencyKey'] as String,
      method: json['method'] as String,
      path: json['path'] as String,
      queryParameters: json['queryParameters'] as Map<String, dynamic>?,
      body: json['body'],
      createdAt: DateTime.parse(json['createdAt'] as String),
      retryCount: (json['retryCount'] as num?)?.toInt() ?? 0,
      lastError: json['lastError'] as String?,
    );
  }
}

/// Durable FIFO Hive store for offline mutations replayed by [SyncEngine].
class MutationQueueStore {
  static const String boxName = 'glass_alu_mutation_queue';
  late final Box<String> _box;

  Future<void> init() async {
    _box = await Hive.openBox<String>(boxName);
  }

  int get pendingCount => _box.length;

  Future<void> enqueue(QueuedMutation mutation) async {
    await _box.put(mutation.id, jsonEncode(mutation.toJson()));
  }

  Future<void> update(QueuedMutation mutation) async {
    await _box.put(mutation.id, jsonEncode(mutation.toJson()));
  }

  Future<void> remove(String id) async {
    await _box.delete(id);
  }

  /// Returns all queued mutations ordered chronologically (oldest first = FIFO).
  List<QueuedMutation> getAllOrdered() {
    final items = <QueuedMutation>[];
    for (final raw in _box.values) {
      try {
        items.add(QueuedMutation.fromJson(jsonDecode(raw) as Map<String, dynamic>));
      } catch (_) {}
    }
    items.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return items;
  }

  Future<void> clearAll() => _box.clear();
}
