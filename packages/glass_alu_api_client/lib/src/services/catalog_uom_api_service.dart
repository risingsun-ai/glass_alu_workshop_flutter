import 'package:dio/dio.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/inventory_models.dart';

/// API Service for OpenAPI Tag: `Catalog & UoM`.
abstract class CatalogUomApiService {
  factory CatalogUomApiService(Dio dio, {String? baseUrl}) =
      _CatalogUomApiService;

  Future<ApiEnvelope<List<CatalogItemDto>>> listCatalogItems({
    PageFilterQuery? page,
    String? materialId,
    bool? isActive,
  });

  Future<ApiEnvelope<CatalogItemDto>> getCatalogItemById(String id);

  Future<ApiEnvelope<CatalogItemDto>> createCatalogItem(
    CreateCatalogItemReq request,
  );

  Future<ApiEnvelope<CatalogItemDto>> updateCatalogItem(
    String id,
    UpdateCatalogItemReq request,
  );

  Future<ApiEnvelope<CatalogSupplierDto>> upsertCatalogSupplier(
    String catalogItemId,
    UpsertCatalogSupplierReq request,
  );

  Future<ApiEnvelope<List<UomConversionDto>>> listUomConversions({
    PageFilterQuery? page,
    String? materialId,
    String? catalogItemId,
    bool? isActive,
  });

  Future<ApiEnvelope<UomConversionDto>> upsertUomConversion(
    UpsertUomConversionReq request,
  );

  Future<ApiEnvelope<ConvertUomPreviewDto>> convertUomPreview(
    ConvertUomPreviewReq request,
  );
}

class _CatalogUomApiService implements CatalogUomApiService {
  final Dio _dio;
  final String? baseUrl;
  _CatalogUomApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<List<CatalogItemDto>>> listCatalogItems({
    PageFilterQuery? page,
    String? materialId,
    bool? isActive,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'material_id': materialId,
      if (isActive != null) 'is_active': isActive,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/catalog-items',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CatalogItemDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<CatalogItemDto>> getCatalogItemById(String id) async {
    final resp =
        await _dio.get<Map<String, dynamic>>('/api/catalog-items/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CatalogItemDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<CatalogItemDto>> createCatalogItem(
    CreateCatalogItemReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/catalog-items',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CatalogItemDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<CatalogItemDto>> updateCatalogItem(
    String id,
    UpdateCatalogItemReq request,
  ) async {
    final resp = await _dio.put<Map<String, dynamic>>(
      '/api/catalog-items/$id',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CatalogItemDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<CatalogSupplierDto>> upsertCatalogSupplier(
    String catalogItemId,
    UpsertCatalogSupplierReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/catalog-items/$catalogItemId/suppliers',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          CatalogSupplierDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<List<UomConversionDto>>> listUomConversions({
    PageFilterQuery? page,
    String? materialId,
    String? catalogItemId,
    bool? isActive,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'material_id': materialId,
      'catalog_item_id': catalogItemId,
      if (isActive != null) 'is_active': isActive,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/uom-conversions',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(UomConversionDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<UomConversionDto>> upsertUomConversion(
    UpsertUomConversionReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/uom-conversions',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) =>
          UomConversionDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<ConvertUomPreviewDto>> convertUomPreview(
    ConvertUomPreviewReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/uom-conversions/convert',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ConvertUomPreviewDto.fromJson(
        (raw as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}
