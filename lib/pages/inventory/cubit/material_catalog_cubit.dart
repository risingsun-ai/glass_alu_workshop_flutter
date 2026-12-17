import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

class MaterialCatalogState extends Equatable {
  const MaterialCatalogState({
    this.materials = const [],
    this.catalogItems = const [],
    this.uomConversions = const [],
    this.suppliers = const [],
    this.unitTypeFilter,
    this.searchQuery = '',
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<MaterialDto> materials;
  final List<CatalogItemDto> catalogItems;
  final List<UomConversionDto> uomConversions;
  final List<SupplierDto> suppliers;
  final String? unitTypeFilter;
  final String searchQuery;
  final bool isLoading;
  final String? feedbackMessage;
  final AppSnackSeverity? feedbackSeverity;

  List<MaterialDto> get filteredMaterials {
    final q = searchQuery.trim().toLowerCase();
    return materials.where((m) {
      if (unitTypeFilter != null && m.stockUnitType != unitTypeFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return m.code.toLowerCase().contains(q) ||
          m.name.toLowerCase().contains(q) ||
          m.category.toLowerCase().contains(q);
    }).toList();
  }

  List<CatalogItemDto> get filteredCatalogItems {
    final q = searchQuery.trim().toLowerCase();
    return catalogItems.where((c) {
      if (unitTypeFilter != null && c.stockUnitType != unitTypeFilter) {
        return false;
      }
      if (q.isEmpty) return true;
      return c.sku.toLowerCase().contains(q) ||
          c.name.toLowerCase().contains(q) ||
          c.materialCode.toLowerCase().contains(q);
    }).toList();
  }

  MaterialCatalogState copyWith({
    List<MaterialDto>? materials,
    List<CatalogItemDto>? catalogItems,
    List<UomConversionDto>? uomConversions,
    List<SupplierDto>? suppliers,
    String? unitTypeFilter,
    bool clearUnitTypeFilter = false,
    String? searchQuery,
    bool? isLoading,
    String? feedbackMessage,
    AppSnackSeverity? feedbackSeverity,
    bool clearFeedback = false,
  }) {
    return MaterialCatalogState(
      materials: materials ?? this.materials,
      catalogItems: catalogItems ?? this.catalogItems,
      uomConversions: uomConversions ?? this.uomConversions,
      suppliers: suppliers ?? this.suppliers,
      unitTypeFilter:
          clearUnitTypeFilter ? null : (unitTypeFilter ?? this.unitTypeFilter),
      searchQuery: searchQuery ?? this.searchQuery,
      isLoading: isLoading ?? this.isLoading,
      feedbackMessage:
          clearFeedback ? null : (feedbackMessage ?? this.feedbackMessage),
      feedbackSeverity:
          clearFeedback ? null : (feedbackSeverity ?? this.feedbackSeverity),
    );
  }

  @override
  List<Object?> get props => [
        materials,
        catalogItems,
        uomConversions,
        suppliers,
        unitTypeFilter,
        searchQuery,
        isLoading,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Multi-Type Material, Catalog Item & UoM Conversion Cubit.
class MaterialCatalogCubit extends Cubit<MaterialCatalogState> {
  MaterialCatalogCubit(this._client) : super(const MaterialCatalogState());

  final GlassAluApiClient _client;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final results = await Future.wait([
        _client.inventoryProcurement.listMaterials(
          page: const PageFilterQuery(limit: 100),
        ),
        _client.catalogUom
            .listCatalogItems(page: const PageFilterQuery(limit: 100))
            .catchError((_) => const ApiEnvelope<List<CatalogItemDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.catalogUom
            .listUomConversions(page: const PageFilterQuery(limit: 100))
            .catchError((_) => const ApiEnvelope<List<UomConversionDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
        _client.inventoryProcurement
            .listSuppliers(const PageFilterQuery(limit: 100))
            .catchError((_) => const ApiEnvelope<List<SupplierDto>>(
                  success: false,
                  message: '',
                  data: [],
                )),
      ]);
      emit(
        state.copyWith(
          materials: (results[0] as ApiEnvelope<List<MaterialDto>>).data,
          catalogItems: (results[1] as ApiEnvelope<List<CatalogItemDto>>).data,
          uomConversions:
              (results[2] as ApiEnvelope<List<UomConversionDto>>).data,
          suppliers: (results[3] as ApiEnvelope<List<SupplierDto>>).data,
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

  void setUnitTypeFilter(String? unitType) {
    emit(
      state.copyWith(
        unitTypeFilter: unitType,
        clearUnitTypeFilter: unitType == null,
      ),
    );
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  Future<bool> createMaterial(CreateMaterialReq req) async {
    try {
      await _client.inventoryProcurement.createMaterial(req);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.materialRegistered(req.code),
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

  Future<bool> updateMaterial(String id, UpdateMaterialReq req) async {
    try {
      await _client.inventoryProcurement.updateMaterial(id, req);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.materialUpdated,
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

  Future<void> deleteMaterial(String id) async {
    try {
      await _client.inventoryProcurement.deleteMaterial(id);
      emit(
        state.copyWith(
          feedbackMessage: AppFeedback.materialRemoved,
          feedbackSeverity: AppSnackSeverity.warning,
        ),
      );
      await load();
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
    }
  }

  Future<bool> createCatalogItem(CreateCatalogItemReq req) async {
    try {
      await _client.catalogUom.createCatalogItem(req);
      emit(
        state.copyWith(
          feedbackMessage: 'Catalog SKU ${req.sku} registered.',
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

  Future<bool> updateCatalogItem(String id, UpdateCatalogItemReq req) async {
    try {
      await _client.catalogUom.updateCatalogItem(id, req);
      emit(
        state.copyWith(
          feedbackMessage: 'Catalog item updated.',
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

  Future<bool> upsertCatalogSupplier(
    String catalogItemId,
    UpsertCatalogSupplierReq req,
  ) async {
    try {
      await _client.catalogUom.upsertCatalogSupplier(catalogItemId, req);
      emit(
        state.copyWith(
          feedbackMessage: 'Supplier pricing contract saved.',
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

  Future<bool> upsertUomConversion(UpsertUomConversionReq req) async {
    try {
      await _client.catalogUom.upsertUomConversion(req);
      emit(
        state.copyWith(
          feedbackMessage:
              'UoM rule saved (${req.fromUom} → ${req.toUom} × ${req.conversionFactor}).',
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

  Future<ConvertUomPreviewDto?> previewUomConversion(
    ConvertUomPreviewReq req,
  ) async {
    try {
      final resp = await _client.catalogUom.convertUomPreview(req);
      return resp.data;
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(state.copyWith(feedbackMessage: msg, feedbackSeverity: sev));
      return null;
    }
  }

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));
}
