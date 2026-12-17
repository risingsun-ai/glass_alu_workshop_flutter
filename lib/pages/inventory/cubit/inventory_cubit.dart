import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/paginated_resource_cubit.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Paginated Branch Inventory & Inter-Branch Transfer Controller (`/api/branch-inventory`).
class StockInventoryCubit extends PaginatedResourceCubit<BranchInventoryDto> {
  StockInventoryCubit(this._client, {String? branchId})
      : _activeBranchId = branchId,
        super(
          fetcher: (query, filters) =>
              _client.branchInventory.listBranchInventory(
            page: query,
            branchId: filters['branch_id'] as String?,
            materialId: filters['material_id'] as String?,
            catalogItemId: filters['catalog_item_id'] as String?,
            includeZero: filters['include_zero'] as bool?,
          ),
        ) {
    if (branchId != null) {
      setFilter('branch_id', branchId);
    }
  }

  final GlassAluApiClient _client;
  String? _activeBranchId;

  /// Syncs with global [BranchContextCubit] changes.
  void syncBranch(String? branchId) {
    if (_activeBranchId == branchId) return;
    _activeBranchId = branchId;
    setFilter('branch_id', branchId);
  }

  Future<BranchInventoryDto?> adjustInventory(
    AdjustBranchInventoryReq req,
  ) async {
    try {
      final resp = await _client.branchInventory.adjustBranchInventory(req);
      await load();
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  Future<List<CostLayerDto>> loadCostLayers(String branchInventoryId) async {
    try {
      final resp =
          await _client.branchInventory.listCostLayers(branchInventoryId);
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return const [];
    }
  }

  Future<TransferStockReceipt?> transferStock({
    required String fromBranchId,
    required String toBranchId,
    String? catalogItemId,
    String? remnantId,
    required int quantity,
    String? notes,
  }) async {
    try {
      final resp = await _client.branchInventory.transferInventory(
        TransferStockReq(
          fromBranchId: fromBranchId,
          toBranchId: toBranchId,
          catalogItemId: catalogItemId,
          remnantId: remnantId,
          quantity: quantity,
          notes: notes,
        ),
      );
      await load();
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }
}

/// Paginated QR Remnants Controller (`/api/remnants`).
class RemnantsCubit extends PaginatedResourceCubit<RemnantDto> {
  RemnantsCubit(this._client, {String? branchId})
      : _activeBranchId = branchId,
        super(
          fetcher: (query, filters) => _client.branchInventory.listRemnants(
            page: query,
            branchId: filters['branch_id'] as String?,
            materialId: filters['material_id'] as String?,
            status: filters['status'] as String?,
          ),
        ) {
    if (branchId != null) {
      setFilter('branch_id', branchId);
    }
  }

  final GlassAluApiClient _client;
  String? _activeBranchId;

  void syncBranch(String? branchId) {
    if (_activeBranchId == branchId) return;
    _activeBranchId = branchId;
    setFilter('branch_id', branchId);
  }

  Future<RemnantDto?> scrapRemnant(String id, String reason) async {
    try {
      final resp = await _client.branchInventory
          .scrapRemnant(id, ScrapRemnantReq(reason: reason));
      await load();
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(errorMessage: msg, errorSeverity: sev));
      return null;
    }
  }

  Future<TransferStockReceipt?> transferRemnant({
    required String fromBranchId,
    required String toBranchId,
    required String remnantId,
    String? notes,
  }) async {
    try {
      final resp = await _client.branchInventory.transferInventory(
        TransferStockReq(
          fromBranchId: fromBranchId,
          toBranchId: toBranchId,
          remnantId: remnantId,
          quantity: 1,
          notes: notes,
        ),
      );
      await load();
      return resp.data;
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
    this.branches = const [],
    this.catalogItems = const [],
    this.suppliers = const [],
    this.activeBranchId,
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<ReorderAlertDto> alerts;
  final List<ReorderLevelDto> levels;
  final List<BranchDto> branches;
  final List<CatalogItemDto> catalogItems;
  final List<SupplierDto> suppliers;
  final String? activeBranchId;
  final bool isLoading;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  ReorderState copyWith({
    List<ReorderAlertDto>? alerts,
    List<ReorderLevelDto>? levels,
    List<BranchDto>? branches,
    List<CatalogItemDto>? catalogItems,
    List<SupplierDto>? suppliers,
    String? activeBranchId,
    bool clearBranchId = false,
    bool? isLoading,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return ReorderState(
      alerts: alerts ?? this.alerts,
      levels: levels ?? this.levels,
      branches: branches ?? this.branches,
      catalogItems: catalogItems ?? this.catalogItems,
      suppliers: suppliers ?? this.suppliers,
      activeBranchId:
          clearBranchId ? null : (activeBranchId ?? this.activeBranchId),
      isLoading: isLoading ?? this.isLoading,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props => [
        alerts,
        levels,
        branches,
        catalogItems,
        suppliers,
        activeBranchId,
        isLoading,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Par/Reorder Governance & Replenishment Alerts Cubit.
class ReorderGovernanceCubit extends Cubit<ReorderState> {
  ReorderGovernanceCubit(this._client) : super(const ReorderState());

  final GlassAluApiClient _client;

  Future<void> load({String? branchId}) async {
    emit(
      state.copyWith(
        isLoading: true,
        activeBranchId: branchId,
        clearBranchId: branchId == null,
        clearFeedback: true,
      ),
    );
    try {
      final results = await Future.wait([
        _client.branchInventory.getReorderAlerts(
          const PageFilterQuery(limit: 100),
        ),
        _client.branchInventory.listReorderLevels(
          page: const PageFilterQuery(limit: 100),
          branchId: branchId,
        ),
        _client.inventoryProcurement.listBranches(
          const PageFilterQuery(limit: 100),
        ),
        _client.catalogUom.listCatalogItems(
          page: const PageFilterQuery(limit: 100),
          isActive: true,
        ),
        _client.inventoryProcurement.listSuppliers(
          const PageFilterQuery(limit: 100),
        ),
      ]);
      final allAlerts = (results[0] as ApiEnvelope<List<ReorderAlertDto>>).data;
      final filteredAlerts = branchId == null
          ? allAlerts
          : allAlerts.where((a) => a.branchId == branchId).toList();
      final levels = (results[1] as ApiEnvelope<List<ReorderLevelDto>>).data;
      final branches = (results[2] as ApiEnvelope<List<BranchDto>>).data;
      final catalogItems =
          (results[3] as ApiEnvelope<List<CatalogItemDto>>).data;
      final suppliers = (results[4] as ApiEnvelope<List<SupplierDto>>).data;

      emit(
        state.copyWith(
          alerts: filteredAlerts,
          levels: levels,
          branches: branches,
          catalogItems: catalogItems,
          suppliers: suppliers,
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

  Future<bool> upsertReorderLevel(UpsertReorderLevelReq req) async {
    try {
      await _client.branchInventory.upsertReorderLevel(req);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.parThresholdSaved,
          feedbackSeverity: AppSnackSeverity.success,
        ),
      );
      await load(branchId: state.activeBranchId);
      return true;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return false;
    }
  }

  Future<void> deleteReorderLevel(String id) async {
    try {
      await _client.branchInventory.deleteReorderLevel(id);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.reorderRuleDeleted,
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load(branchId: state.activeBranchId);
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));
}
