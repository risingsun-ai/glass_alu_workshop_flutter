import 'package:dio/dio.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/inventory_models.dart';

/// API Service for OpenAPI Tag: `Branch Inventory & Remnants`.
abstract class BranchInventoryApiService {
  factory BranchInventoryApiService(Dio dio, {String? baseUrl}) =
      _BranchInventoryApiService;

  Future<ApiEnvelope<List<BranchInventoryDto>>> listBranchInventory({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    String? catalogItemId,
    bool? includeZero,
  });

  Future<ApiEnvelope<BranchInventoryDto>> getBranchInventoryById(String id);

  Future<ApiEnvelope<List<CostLayerDto>>> listCostLayers(String id);

  Future<ApiEnvelope<BranchInventoryDto>> adjustBranchInventory(
    AdjustBranchInventoryReq request,
  );

  Future<ApiEnvelope<List<RemnantDto>>> listRemnants({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    String? status,
  });

  Future<ApiEnvelope<RemnantDto>> getRemnantById(String id);

  Future<ApiEnvelope<RemnantDto>> scrapRemnant(
    String id,
    ScrapRemnantReq request,
  );

  Future<ApiEnvelope<TransferStockReceipt>> transferInventory(
    TransferStockReq request,
  );

  Future<ApiEnvelope<List<ReorderLevelDto>>> listReorderLevels({
    PageFilterQuery? page,
    String? branchId,
    String? catalogItemId,
  });

  Future<ApiEnvelope<ReorderLevelDto>> getReorderLevelById(String id);

  Future<ApiEnvelope<ReorderLevelDto>> upsertReorderLevel(
    UpsertReorderLevelReq request,
  );

  Future<ApiEnvelope<DeletedEntityDto>> deleteReorderLevel(String id);

  Future<ApiEnvelope<List<ReorderAlertDto>>> getReorderAlerts([
    PageFilterQuery? page,
  ]);
}

class _BranchInventoryApiService implements BranchInventoryApiService {
  final Dio _dio;
  final String? baseUrl;
  _BranchInventoryApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<List<BranchInventoryDto>>> listBranchInventory({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    String? catalogItemId,
    bool? includeZero,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'material_id': materialId,
      'catalog_item_id': catalogItemId,
      if (includeZero != null) 'include_zero': includeZero,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/branch-inventory',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(BranchInventoryDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<BranchInventoryDto>> getBranchInventoryById(
    String id,
  ) async {
    final resp =
        await _dio.get<Map<String, dynamic>>('/api/branch-inventory/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          BranchInventoryDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<List<CostLayerDto>>> listCostLayers(String id) async {
    final resp = await _dio
        .get<Map<String, dynamic>>('/api/branch-inventory/$id/cost-layers');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CostLayerDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<BranchInventoryDto>> adjustBranchInventory(
    AdjustBranchInventoryReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/branch-inventory/adjust',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          BranchInventoryDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<List<RemnantDto>>> listRemnants({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'material_id': materialId,
      'status': status,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/remnants',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(RemnantDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<RemnantDto>> getRemnantById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/remnants/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => RemnantDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<RemnantDto>> scrapRemnant(
    String id,
    ScrapRemnantReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/remnants/$id/scrap',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => RemnantDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<TransferStockReceipt>> transferInventory(
    TransferStockReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/inventory/transfers',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          TransferStockReceipt.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<List<ReorderLevelDto>>> listReorderLevels({
    PageFilterQuery? page,
    String? branchId,
    String? catalogItemId,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'catalog_item_id': catalogItemId,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/inventory/reorder-levels',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ReorderLevelDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<ReorderLevelDto>> getReorderLevelById(String id) async {
    final resp = await _dio
        .get<Map<String, dynamic>>('/api/inventory/reorder-levels/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          ReorderLevelDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<ReorderLevelDto>> upsertReorderLevel(
    UpsertReorderLevelReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/inventory/reorder-levels',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          ReorderLevelDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<DeletedEntityDto>> deleteReorderLevel(String id) async {
    final resp = await _dio
        .delete<Map<String, dynamic>>('/api/inventory/reorder-levels/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          DeletedEntityDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<List<ReorderAlertDto>>> getReorderAlerts([
    PageFilterQuery? page,
  ]) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/inventory/reorder-alerts',
      queryParameters: page?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ReorderAlertDto.fromJson)
          .toList(),
    );
  }
}
