import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

class MaterialCatalogState extends Equatable {
  const MaterialCatalogState({
    this.materials = const [],
    this.unitTypeFilter,
    this.searchQuery = '',
    this.isLoading = false,
    this.feedbackMessage,
    this.feedbackSeverity,
  });

  final List<MaterialDto> materials;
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

  MaterialCatalogState copyWith({
    List<MaterialDto>? materials,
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
        unitTypeFilter,
        searchQuery,
        isLoading,
        feedbackMessage,
        feedbackSeverity,
      ];
}

/// Multi-Type Material Catalog Cubit (`/api/materials`).
class MaterialCatalogCubit extends Cubit<MaterialCatalogState> {
  MaterialCatalogCubit(this._client) : super(const MaterialCatalogState());

  final GlassAluApiClient _client;

  Future<void> load() async {
    emit(state.copyWith(isLoading: true, clearFeedback: true));
    try {
      final resp = await _client.inventoryProcurement.listMaterials(
        page: const PageFilterQuery(limit: 100),
      );
      emit(state.copyWith(materials: resp.data, isLoading: false));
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

  void clearFeedback() => emit(state.copyWith(clearFeedback: true));
}
