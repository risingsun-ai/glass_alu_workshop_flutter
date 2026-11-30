import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/inventory_models.dart';

/// Retrofit API Service for OpenAPI Tag: `Multi-Branch Inventory & Procurement`.
@RestApi()
abstract class InventoryProcurementApiService {
  factory InventoryProcurementApiService(Dio dio, {String? baseUrl}) =
      _InventoryProcurementApiService;

  // Branches Full CRUD
  @GET('/api/branches')
  Future<ApiEnvelope<List<BranchDto>>> listBranches([PageFilterQuery? page]);

  @GET('/api/branches/{id}')
  Future<ApiEnvelope<BranchDto>> getBranchById(@Path('id') String id);

  @POST('/api/branches')
  Future<ApiEnvelope<BranchDto>> createBranch(@Body() Map<String, dynamic> body);

  @PUT('/api/branches/{id}')
  Future<ApiEnvelope<BranchDto>> updateBranch(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/branches/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> deleteBranch(@Path('id') String id);

  // Materials Full CRUD
  @GET('/api/materials')
  Future<ApiEnvelope<List<MaterialDto>>> listMaterials({
    PageFilterQuery? page,
    String? category,
    String? stockUnitType,
  });

  @GET('/api/materials/{id}')
  Future<ApiEnvelope<MaterialDto>> getMaterialById(@Path('id') String id);

  @POST('/api/materials')
  Future<ApiEnvelope<MaterialDto>> createMaterial(@Body() Map<String, dynamic> body);

  @PUT('/api/materials/{id}')
  Future<ApiEnvelope<MaterialDto>> updateMaterial(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/materials/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> deleteMaterial(@Path('id') String id);

  // Inter-Branch Transfer & Par/Reorder Levels
  @POST('/api/stock/transfer')
  Future<ApiEnvelope<Map<String, dynamic>>> transferStock(@Body() Map<String, dynamic> body);

  @GET('/api/inventory/reorder-levels')
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listReorderLevels({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
  });

  @GET('/api/inventory/reorder-levels/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> getReorderLevelById(@Path('id') String id);

  @POST('/api/inventory/reorder-levels')
  Future<ApiEnvelope<Map<String, dynamic>>> upsertReorderLevel(@Body() Map<String, dynamic> body);

  @DELETE('/api/inventory/reorder-levels/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> deleteReorderLevel(@Path('id') String id);

  @GET('/api/inventory/reorder-alerts')
  Future<ApiEnvelope<List<ReorderAlertDto>>> getReorderAlerts([PageFilterQuery? page]);

  // Suppliers Full CRUD
  @GET('/api/suppliers')
  Future<ApiEnvelope<List<SupplierDto>>> listSuppliers([PageFilterQuery? page]);

  @GET('/api/suppliers/{id}')
  Future<ApiEnvelope<SupplierDto>> getSupplierById(@Path('id') String id);

  @POST('/api/suppliers')
  Future<ApiEnvelope<SupplierDto>> createSupplier(@Body() Map<String, dynamic> body);

  @PUT('/api/suppliers/{id}')
  Future<ApiEnvelope<SupplierDto>> updateSupplier(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/suppliers/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> deleteSupplier(@Path('id') String id);

  // Purchase Orders, GRNs & Cash-and-Carry Tender
  @GET('/api/procurement/purchase-orders')
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listPurchaseOrders({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? status,
  });

  @GET('/api/procurement/purchase-orders/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> getPurchaseOrderById(@Path('id') String id);

  @POST('/api/procurement/purchase-orders')
  Future<ApiEnvelope<Map<String, dynamic>>> createPurchaseOrder(@Body() Map<String, dynamic> body);

  @PUT('/api/procurement/purchase-orders/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> updatePurchaseOrder(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/procurement/purchase-orders/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> cancelPurchaseOrder(@Path('id') String id);

  @GET('/api/procurement/grn')
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listGrns({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? poId,
  });

  @GET('/api/procurement/grn/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> getGrnById(@Path('id') String id);

  @POST('/api/procurement/grn')
  Future<ApiEnvelope<Map<String, dynamic>>> receiveGoodsGrn(@Body() Map<String, dynamic> body);

  @POST('/api/procurement/cash-and-carry')
  Future<ApiEnvelope<Map<String, dynamic>>> processCashAndCarryTender(
    @Body() Map<String, dynamic> body,
  );

  // Supplier Invoices Workflow
  @GET('/api/invoices')
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listSupplierInvoices({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? status,
  });

  @GET('/api/invoices/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> getSupplierInvoiceById(@Path('id') String id);

  @POST('/api/invoices')
  Future<ApiEnvelope<Map<String, dynamic>>> createSupplierInvoice(@Body() Map<String, dynamic> body);

  @DELETE('/api/invoices/{id}')
  Future<ApiEnvelope<Map<String, dynamic>>> voidSupplierInvoice(@Path('id') String id);

  @POST('/api/invoices/{invoiceId}/approve')
  Future<ApiEnvelope<Map<String, dynamic>>> approveSupplierInvoice(
    @Path('invoiceId') String invoiceId,
    @Body() Map<String, dynamic> body,
  );

  @POST('/api/invoices/{invoiceId}/pay')
  Future<ApiEnvelope<Map<String, dynamic>>> paySupplierInvoice(
    @Path('invoiceId') String invoiceId,
    @Body() Map<String, dynamic> body,
  );
}

class _InventoryProcurementApiService implements InventoryProcurementApiService {
  final Dio _dio;
  final String? baseUrl;
  _InventoryProcurementApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<List<BranchDto>>> listBranches([PageFilterQuery? page]) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/branches',
      queryParameters: page?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(BranchDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<BranchDto>> getBranchById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/branches/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => BranchDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<BranchDto>> createBranch(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/branches', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => BranchDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<BranchDto>> updateBranch(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/branches/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => BranchDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deleteBranch(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/branches/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<MaterialDto>>> listMaterials({
    PageFilterQuery? page,
    String? category,
    String? stockUnitType,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'category': category,
      'stock_unit_type': stockUnitType,
    });
    final resp = await _dio.get<Map<String, dynamic>>('/api/materials', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(MaterialDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<MaterialDto>> getMaterialById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/materials/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => MaterialDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<MaterialDto>> createMaterial(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/materials', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => MaterialDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<MaterialDto>> updateMaterial(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/materials/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => MaterialDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deleteMaterial(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/materials/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> transferStock(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/stock/transfer', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listReorderLevels({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'material_id': materialId,
    });
    final resp = await _dio.get<Map<String, dynamic>>('/api/inventory/reorder-levels', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType<Map<String, dynamic>>().toList(),
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> getReorderLevelById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/inventory/reorder-levels/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> upsertReorderLevel(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/inventory/reorder-levels', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deleteReorderLevel(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/inventory/reorder-levels/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<ReorderAlertDto>>> getReorderAlerts([PageFilterQuery? page]) async {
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

  @override
  Future<ApiEnvelope<List<SupplierDto>>> listSuppliers([PageFilterQuery? page]) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/suppliers',
      queryParameters: page?.toQueryParameters(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SupplierDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<SupplierDto>> getSupplierById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/suppliers/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => SupplierDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SupplierDto>> createSupplier(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/suppliers', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => SupplierDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SupplierDto>> updateSupplier(String id, Map<String, dynamic> body) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/suppliers/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => SupplierDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deleteSupplier(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/suppliers/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listPurchaseOrders({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'supplier_id': supplierId,
      'status': status,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/procurement/purchase-orders',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType<Map<String, dynamic>>().toList(),
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> getPurchaseOrderById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/procurement/purchase-orders/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> createPurchaseOrder(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/procurement/purchase-orders', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> updatePurchaseOrder(
    String id,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/procurement/purchase-orders/$id', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> cancelPurchaseOrder(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/procurement/purchase-orders/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listGrns({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? poId,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'supplier_id': supplierId,
      'po_id': poId,
    });
    final resp = await _dio.get<Map<String, dynamic>>('/api/procurement/grn', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType<Map<String, dynamic>>().toList(),
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> getGrnById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/procurement/grn/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> receiveGoodsGrn(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/procurement/grn', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> processCashAndCarryTender(
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/procurement/cash-and-carry', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<Map<String, dynamic>>>> listSupplierInvoices({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'supplier_id': supplierId,
      'status': status,
    });
    final resp = await _dio.get<Map<String, dynamic>>('/api/invoices', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const []).whereType<Map<String, dynamic>>().toList(),
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> getSupplierInvoiceById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/invoices/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> createSupplierInvoice(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/invoices', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> voidSupplierInvoice(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/invoices/$id');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> approveSupplierInvoice(
    String invoiceId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/invoices/$invoiceId/approve', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> paySupplierInvoice(
    String invoiceId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/invoices/$invoiceId/pay', data: body);
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }
}
