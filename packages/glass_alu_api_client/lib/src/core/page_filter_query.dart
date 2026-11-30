/// Reusable pagination, sorting, and `YYYY-MM-DD` date-range query parameters
/// matching `PageFilterQuery` in `src/AppError.rs`.
class PageFilterQuery {
  final int? page;
  final int? limit;
  final String? sortBy;
  final String? sortOrder;
  final String? startDate; // YYYY-MM-DD
  final String? endDate; // YYYY-MM-DD
  final String? search;

  const PageFilterQuery({
    this.page,
    this.limit,
    this.sortBy,
    this.sortOrder,
    this.startDate,
    this.endDate,
    this.search,
  });

  Map<String, dynamic> toQueryParameters([Map<String, dynamic>? extra]) {
    final map = <String, dynamic>{
      if (page != null) 'page': page,
      if (limit != null) 'limit': limit,
      if (sortBy != null && sortBy!.isNotEmpty) 'sortBy': sortBy,
      if (sortOrder != null && sortOrder!.isNotEmpty) 'sortOrder': sortOrder,
      if (startDate != null && startDate!.isNotEmpty) 'startDate': startDate,
      if (endDate != null && endDate!.isNotEmpty) 'endDate': endDate,
      if (search != null && search!.isNotEmpty) 'search': search,
    };
    if (extra != null) {
      extra.forEach((key, value) {
        if (value != null && value.toString().isNotEmpty) {
          map[key] = value;
        }
      });
    }
    return map;
  }
}
