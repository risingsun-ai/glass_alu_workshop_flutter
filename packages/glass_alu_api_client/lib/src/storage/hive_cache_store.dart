import 'dart:convert';
import 'package:hive/hive.dart';

class CachedHttpEntry {
  final String cacheKey;
  final String urlPath;
  final int statusCode;
  final String jsonBody;
  final int cachedAtEpochMs;
  final int ttlMs;

  const CachedHttpEntry({
    required this.cacheKey,
    required this.urlPath,
    required this.statusCode,
    required this.jsonBody,
    required this.cachedAtEpochMs,
    required this.ttlMs,
  });

  bool get isExpired =>
      DateTime.now().millisecondsSinceEpoch > (cachedAtEpochMs + ttlMs);

  Map<String, dynamic> toJson() => {
        'cacheKey': cacheKey,
        'urlPath': urlPath,
        'statusCode': statusCode,
        'jsonBody': jsonBody,
        'cachedAtEpochMs': cachedAtEpochMs,
        'ttlMs': ttlMs,
      };

  factory CachedHttpEntry.fromJson(Map<String, dynamic> json) {
    return CachedHttpEntry(
      cacheKey: json['cacheKey'] as String,
      urlPath: json['urlPath'] as String,
      statusCode: (json['statusCode'] as num).toInt(),
      jsonBody: json['jsonBody'] as String,
      cachedAtEpochMs: (json['cachedAtEpochMs'] as num).toInt(),
      ttlMs: (json['ttlMs'] as num).toInt(),
    );
  }
}

/// Hive-backed HTTP GET response cache supporting TTL expiration and
/// domain-prefix invalidation on mutations (`POST`, `PUT`, `PATCH`, `DELETE`).
class HiveCacheStore {
  static const String boxName = 'glass_alu_http_cache';
  late final Box<String> _box;

  Future<void> init() async {
    _box = await Hive.openBox<String>(boxName);
  }

  String buildKey(String method, String path, Map<String, dynamic>? queryParams) {
    final sortedParams = <String>[];
    if (queryParams != null && queryParams.isNotEmpty) {
      final keys = queryParams.keys.toList()..sort();
      for (final k in keys) {
        sortedParams.add('$k=${queryParams[k]}');
      }
    }
    final qs = sortedParams.isEmpty ? '' : '?${sortedParams.join('&')}';
    return '${method.toUpperCase()}:$path$qs';
  }

  CachedHttpEntry? get(String cacheKey) {
    final raw = _box.get(cacheKey);
    if (raw == null) return null;
    try {
      return CachedHttpEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> put(CachedHttpEntry entry) async {
    await _box.put(entry.cacheKey, jsonEncode(entry.toJson()));
  }

  /// Invalidates all cached GET responses matching any of the given URL prefixes
  /// (e.g. mutating `/api/sales/orders/123/invoice` invalidates `/api/sales/orders`,
  /// `/api/sales/invoices`, `/api/stock`, and `/api/reports`).
  Future<int> invalidatePrefixes(Iterable<String> pathPrefixes) async {
    final normalized = pathPrefixes.map((p) => p.trim()).where((p) => p.isNotEmpty).toList();
    if (normalized.isEmpty) return 0;

    final keysToDelete = <dynamic>[];
    for (final key in _box.keys) {
      final keyStr = key.toString();
      // Key format: "GET:/api/sales/orders?page=1"
      final colonIdx = keyStr.indexOf(':');
      final urlPart = colonIdx >= 0 ? keyStr.substring(colonIdx + 1) : keyStr;
      if (normalized.any((prefix) => urlPart.startsWith(prefix))) {
        keysToDelete.add(key);
      }
    }

    if (keysToDelete.isNotEmpty) {
      await _box.deleteAll(keysToDelete);
    }
    return keysToDelete.length;
  }

  /// Derives domain cache prefixes to invalidate automatically when a mutation succeeds.
  static List<String> deriveInvalidationPrefixes(String mutationPath) {
    final prefixes = <String>{};

    // Strip trailing UUID or barcode segment to invalidate parent collection
    final segments = mutationPath.split('/').where((s) => s.isNotEmpty).toList();
    if (segments.length >= 2) {
      prefixes.add('/${segments.take(2).join('/')}');
    }
    if (segments.length >= 3) {
      prefixes.add('/${segments.take(3).join('/')}');
    }

    // Cross-module dependency invalidation rules
    if (mutationPath.contains('/jobs')) {
      prefixes.addAll(['/api/jobs', '/api/branch-inventory', '/api/remnants', '/api/reports']);
    }
    if (mutationPath.contains('/pieces/')) {
      prefixes.addAll(['/api/jobs', '/api/reports']);
    }
    if (mutationPath.contains('/branch-inventory') ||
        mutationPath.contains('/remnants') ||
        mutationPath.contains('/catalog-items') ||
        mutationPath.contains('/uom-conversions') ||
        mutationPath.contains('/inventory') ||
        mutationPath.contains('/procurement') ||
        mutationPath.contains('/invoices')) {
      prefixes.addAll([
        '/api/branch-inventory',
        '/api/remnants',
        '/api/catalog-items',
        '/api/uom-conversions',
        '/api/inventory',
        '/api/procurement',
        '/api/invoices',
        '/api/reports',
      ]);
    }
    if (mutationPath.contains('/sales')) {
      prefixes.addAll([
        '/api/sales',
        '/api/sales/price-versions',
        '/api/jobs',
        '/api/branch-inventory',
        '/api/remnants',
        '/api/reports',
      ]);
    }
    if (mutationPath.contains('/admin')) {
      prefixes.addAll(['/api/admin', '/auth/me']);
    }

    return prefixes.toList();
  }

  Future<void> clearAll() => _box.clear();
}
