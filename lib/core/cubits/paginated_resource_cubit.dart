import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

class PaginatedState<T> extends Equatable {
  const PaginatedState({
    this.items = const [],
    this.meta,
    this.query = const PageFilterQuery(),
    this.filters = const {},
    this.isLoading = false,
    this.fromCache = false,
    this.errorMessage,
    this.errorSeverity,
  });

  final List<T> items;
  final PaginationMeta? meta;
  final PageFilterQuery query;
  final Map<String, dynamic> filters;
  final bool isLoading;
  final bool fromCache;
  final String? errorMessage;
  final AppSnackSeverity? errorSeverity;

  PaginatedState<T> copyWith({
    List<T>? items,
    PaginationMeta? meta,
    PageFilterQuery? query,
    Map<String, dynamic>? filters,
    bool? isLoading,
    bool? fromCache,
    String? errorMessage,
    AppSnackSeverity? errorSeverity,
    bool clearError = false,
  }) {
    return PaginatedState<T>(
      items: items ?? this.items,
      meta: meta ?? this.meta,
      query: query ?? this.query,
      filters: filters ?? this.filters,
      isLoading: isLoading ?? this.isLoading,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorSeverity: clearError ? null : (errorSeverity ?? this.errorSeverity),
    );
  }

  @override
  List<Object?> get props => [
        items,
        meta,
        query,
        filters,
        isLoading,
        fromCache,
        errorMessage,
        errorSeverity,
      ];
}

/// Reusable paginated list controller matching `PageFilterQuery` + `PaginationMeta`
/// with debounced 350ms search and standardized [ApiErrorMapper] error state.
class PaginatedResourceCubit<T> extends Cubit<PaginatedState<T>> {
  PaginatedResourceCubit({
    required this.fetcher,
    PageFilterQuery initialQuery = const PageFilterQuery(),
    Map<String, dynamic> initialFilters = const {},
  }) : super(
          PaginatedState<T>(
            query: initialQuery,
            filters: initialFilters,
          ),
        );

  final Future<ApiEnvelope<List<T>>> Function(
    PageFilterQuery query,
    Map<String, dynamic> filters,
  ) fetcher;

  Timer? _searchDebounce;

  Future<void> load({int? page}) async {
    final nextQuery = page != null
        ? PageFilterQuery(
            page: page,
            limit: state.query.limit,
            sortBy: state.query.sortBy,
            sortOrder: state.query.sortOrder,
            startDate: state.query.startDate,
            endDate: state.query.endDate,
            search: state.query.search,
          )
        : state.query;
    emit(state.copyWith(query: nextQuery, isLoading: true, clearError: true));
    try {
      final resp = await fetcher(nextQuery, state.filters);
      emit(
        state.copyWith(
          items: resp.data,
          meta: resp.pagination,
          fromCache: resp.fromCache,
          isLoading: false,
        ),
      );
    } catch (err) {
      final (severity, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: msg,
          errorSeverity: severity,
        ),
      );
    }
  }

  void setSearch(String search) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      emit(
        state.copyWith(
          query: PageFilterQuery(
            page: 1,
            limit: state.query.limit,
            sortBy: state.query.sortBy,
            sortOrder: state.query.sortOrder,
            startDate: state.query.startDate,
            endDate: state.query.endDate,
            search: search.trim().isEmpty ? null : search.trim(),
          ),
        ),
      );
      load(page: 1);
    });
  }

  void setFilter(String key, dynamic value) {
    final next = Map<String, dynamic>.from(state.filters);
    if (value == null || (value is String && value.isEmpty)) {
      next.remove(key);
    } else {
      next[key] = value;
    }
    emit(state.copyWith(filters: next));
    load(page: 1);
  }

  void setDateRange(String? startDate, String? endDate) {
    emit(
      state.copyWith(
        query: PageFilterQuery(
          page: 1,
          limit: state.query.limit,
          sortBy: state.query.sortBy,
          sortOrder: state.query.sortOrder,
          startDate: startDate,
          endDate: endDate,
          search: state.query.search,
        ),
      ),
    );
    load(page: 1);
  }

  void setSort(String? sortBy, String? sortOrder) {
    emit(
      state.copyWith(
        query: PageFilterQuery(
          page: 1,
          limit: state.query.limit,
          sortBy: sortBy,
          sortOrder: sortOrder,
          startDate: state.query.startDate,
          endDate: state.query.endDate,
          search: state.query.search,
        ),
      ),
    );
    load(page: 1);
  }

  void clearError() => emit(state.copyWith(clearError: true));

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    return super.close();
  }
}
