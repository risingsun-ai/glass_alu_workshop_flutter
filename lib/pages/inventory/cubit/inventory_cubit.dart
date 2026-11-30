import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Screen 5.1 paginated stock & QR remnants controller.
class StockInventoryCubit extends PaginatedResourceCubit<StockItemDto> {
  StockInventoryCubit(this._client, {String? branchId})
      : super(
          fetcher: (query, filters) => _client.cuttingFloor.listStockItems(
            page: query,
            branchId: (filters['branch_id'] as String?) ?? branchId,
            isRemnant: filters['is_remnant'] as bool?,
            status: filters['status'] as String?,
          ),
        );

  final GlassAluApiClient _client;

  Future<StockItemDto?> createStockItem(Map<String, dynamic> body) async {
    try {
      final resp = await _client.cuttingFloor.createStockItem(body);
      await load();
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  Future<StockItemDto?> updateStockItem(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      final resp = await _client.cuttingFloor.updateStockItem(id, body);
      await load();
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  Future<bool> deleteStockItem(String id) async {
    try {
      await _client.cuttingFloor.deleteStockItem(id);
      await load();
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return false;
    }
  }

  Future<String?> transferStock({
    required String fromBranchId,
    required String toBranchId,
    required String stockItemId,
    required int quantity,
    required String operatorId,
  }) async {
    try {
      final resp = await _client.inventoryProcurement.transferStock({
        'from_branch_id': fromBranchId,
        'to_branch_id': toBranchId,
        'stock_item_id': stockItemId,
        'quantity': quantity,
        'operator_id': operatorId,
      });
      await load();
      return resp.message;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }
}

class ReorderState extends Equatable {
  const ReorderState({
    this.alerts = const [],
    this.levels = const [],
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<ReorderAlertDto> alerts;
  final List<Map<String, dynamic>> levels;
  final bool isLoading;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  ReorderState copyWith({
    List<ReorderAlertDto>? alerts,
    List<Map<String, dynamic>>? levels,
    bool? isLoading,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return ReorderState(
      alerts: alerts ?? this.alerts,
      levels: levels ?? this.levels,
      isLoading: isLoading ?? this.isLoading,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props =>
      [alerts, levels, isLoading, feedbackMessage, feedbackSeverity];
}

/// Screen 5.2 Par/Reorder Governance & Replenishment Alerts Cubit.
class ReorderGovernanceCubit extends Cubit<ReorderState> {
  ReorderGovernanceCubit(this._client) : super(const ReorderState());

  final GlassAluApiClient _client;

  Future<void> load({String? branchId}) async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final results = await Future.wait([
        _client.inventoryProcurement.getReorderAlerts(),
        _client.inventoryProcurement.listReorderLevels(branchId: branchId),
      ]);
      final alertsResp = results[0] as ApiEnvelope<List<ReorderAlertDto>>;
      final levelsResp =
          results[1] as ApiEnvelope<List<Map<String, dynamic>>>;
      emit(
        state.copyWith(
          alerts: alertsResp.data,
          levels: levelsResp.data,
          isLoading: false,
        ),
      );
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

  Future<void> upsertReorderLevel(Map<String, dynamic> body) async {
    try {
      await _client.inventoryProcurement.upsertReorderLevel(body);
      emit(
        state.copyWith(
          feedbackMessage: 'Reorder par level saved.',
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<void> deleteReorderLevel(String id) async {
    try {
      await _client.inventoryProcurement.deleteReorderLevel(id);
      emit(
        state.copyWith(
          feedbackMessage: 'Reorder rule deleted.',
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
