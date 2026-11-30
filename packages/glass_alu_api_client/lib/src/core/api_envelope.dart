/// Standard pagination metadata matching `PaginationMeta` in `src/AppError.rs`.
class PaginationMeta {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPrevPage;

  const PaginationMeta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      total: (json['total'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 1,
      limit: (json['limit'] as num?)?.toInt() ?? 20,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 0,
      hasNextPage: (json['hasNextPage'] as bool?) ?? false,
      hasPrevPage: (json['hasPrevPage'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'total': total,
        'page': page,
        'limit': limit,
        'totalPages': totalPages,
        'hasNextPage': hasNextPage,
        'hasPrevPage': hasPrevPage,
      };
}

/// Standard backend response envelope:
/// `{ "success": true, "data": ..., "message": "...", "meta": ... }`
class ApiEnvelope<T> {
  final bool success;
  final T data;
  final String message;
  final Map<String, dynamic> meta;
  final bool fromCache;
  final bool queuedOffline;

  const ApiEnvelope({
    required this.success,
    required this.data,
    required this.message,
    this.meta = const {},
    this.fromCache = false,
    this.queuedOffline = false,
  });

  PaginationMeta? get pagination {
    if (meta.containsKey('total') && meta.containsKey('totalPages')) {
      return PaginationMeta.fromJson(meta);
    }
    return null;
  }

  factory ApiEnvelope.fromJson(
    Map<String, dynamic> json,
    T Function(Object? rawData) parser, {
    bool fromCache = false,
    bool queuedOffline = false,
  }) {
    return ApiEnvelope<T>(
      success: (json['success'] as bool?) ?? true,
      data: parser(json['data']),
      message: (json['message'] as String?) ?? '',
      meta: (json['meta'] as Map<String, dynamic>?) ?? const {},
      fromCache: fromCache,
      queuedOffline: queuedOffline,
    );
  }
}
