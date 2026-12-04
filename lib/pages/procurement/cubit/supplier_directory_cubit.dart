import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

class SupplierDirectoryState extends Equatable {
  const SupplierDirectoryState({
    this.suppliers = const [],
    this.searchQuery = '',
    this.cashVendorOnly = false,
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<SupplierDto> suppliers;
  final String searchQuery;
  final bool cashVendorOnly;
  final bool isLoading;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  List<SupplierDto> get filteredSuppliers {
    final q = searchQuery.trim().toLowerCase();
    return suppliers.where((s) {
      if (cashVendorOnly && !s.isCashVendor) return false;
      if (q.isEmpty) return true;
      return s.code.toLowerCase().contains(q) ||
          s.name.toLowerCase().contains(q) ||
          (s.contactPerson?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  SupplierDirectoryState copyWith({
    List<SupplierDto>? suppliers,
    String? searchQuery,
    bool? cashVendorOnly,
    bool? isLoading,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return SupplierDirectoryState(
      suppliers: suppliers ?? this.suppliers,
      searchQuery: searchQuery ?? this.searchQuery,
      cashVendorOnly: cashVendorOnly ?? this.cashVendorOnly,
      isLoading: isLoading ?? this.isLoading,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props => [
        suppliers,
        searchQuery,
        cashVendorOnly,
        isLoading,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Supplier Directory CRUD Cubit (`/api/suppliers`).
class SupplierDirectoryCubit extends Cubit<SupplierDirectoryState> {
  SupplierDirectoryCubit(this._client) : super(const SupplierDirectoryState());

  final GlassAluApiClient _client;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final resp = await _client.inventoryProcurement.listSuppliers(
        const PageFilterQuery(limit: 100),
      );
      emit(state.copyWith(suppliers: resp.data, isLoading: false));
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isLoading: false,
          feedbackMessage: msg,
          feedbackSeverity: sev,
        ),
      );
    }
  }

  void setSearchQuery(String query) => emit(state.copyWith(searchQuery: query));

  void toggleCashVendorOnly(bool value) =>
      emit(state.copyWith(cashVendorOnly: value));

  Future<bool> createSupplier(CreateSupplierReq req) async {
    try {
      await _client.inventoryProcurement.createSupplier(req);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.supplierRegistered(req.name),
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return false;
    }
  }

  Future<bool> updateSupplier(String id, UpdateSupplierReq req) async {
    try {
      await _client.inventoryProcurement.updateSupplier(id, req);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.supplierUpdated,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return false;
    }
  }

  Future<void> deactivateSupplier(String id) async {
    try {
      await _client.inventoryProcurement.deleteSupplier(id);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.supplierDeactivated,
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));
}
