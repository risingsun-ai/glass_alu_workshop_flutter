import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/inventory_models.dart';

/// Retrofit API Service for OpenAPI Tags:
/// - `Branches`
/// - `Materials`
/// - `Stock`
/// - `Procurement`
/// - `Invoices`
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
  Future<ApiEnvelope<BranchDto>> createBranch(@Body() CreateBranchReq request);

  @PUT('/api/branches/{id}')
  Future<ApiEnvelope<BranchDto>> updateBranch(
    @Path('id') String id,
    @Body() UpdateBranchReq request,
  );

  @DELETE('/api/branches/{id}')
  Future<ApiEnvelope<DeactivatedEntityDto>> deleteBranch(@Path('id') String id);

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
  Future<ApiEnvelope<MaterialDto>> createMaterial(@Body() CreateMaterialReq request);

  @PUT('/api/materials/{id}')
  Future<ApiEnvelope<MaterialDto>> updateMaterial(
    @Path('id') String id,
    @Body() UpdateMaterialReq request,
  );

  @DELETE('/api/materials/{id}')
  Future<ApiEnvelope<DeletedEntityDto>> deleteMaterial(@Path('id') String id);

  // Inter-Branch Transfer & Par/Reorder Levels
  @POST('/api/stock/transfer')
  Future<ApiEnvelope<TransferStockReceipt>> transferStock(@Body() TransferStockReq request);

  @GET('/api/inventory/reorder-levels')
  Future<ApiEnvelope<List<ReorderLevelDto>>> listReorderLevels({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
  });

  @GET('/api/inventory/reorder-levels/{id}')
  Future<ApiEnvelope<ReorderLevelDto>> getReorderLevelById(@Path('id') String id);

  @POST('/api/inventory/reorder-levels')
  Future<ApiEnvelope<ReorderLevelDto>> upsertReorderLevel(@Body() UpsertReorderLevelReq request);

  @DELETE('/api/inventory/reorder-levels/{id}')
  Future<ApiEnvelope<DeletedEntityDto>> deleteReorderLevel(@Path('id') String id);

  @GET('/api/inventory/reorder-alerts')
  Future<ApiEnvelope<List<ReorderAlertDto>>> getReorderAlerts([PageFilterQuery? page]);

  // Suppliers Full CRUD
  @GET('/api/suppliers')
  Future<ApiEnvelope<List<SupplierDto>>> listSuppliers([PageFilterQuery? page]);

  @GET('/api/suppliers/{id}')
  Future<ApiEnvelope<SupplierDto>> getSupplierById(@Path('id') String id);

  @POST('/api/suppliers')
  Future<ApiEnvelope<SupplierDto>> createSupplier(@Body() CreateSupplierReq request);

  @PUT('/api/suppliers/{id}')
  Future<ApiEnvelope<SupplierDto>> updateSupplier(
    @Path('id') String id,
    @Body() UpdateSupplierReq request,
  );

  @DELETE('/api/suppliers/{id}')
  Future<ApiEnvelope<DeactivatedEntityDto>> deleteSupplier(@Path('id') String id);

  // Purchase Orders, GRNs & Cash-and-Carry Tender
  @GET('/api/procurement/purchase-orders')
  Future<ApiEnvelope<List<PurchaseOrderSummaryDto>>> listPurchaseOrders({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? status,
  });

  @GET('/api/procurement/purchase-orders/{id}')
  Future<ApiEnvelope<PurchaseOrderDetailDto>> getPurchaseOrderById(@Path('id') String id);

  @POST('/api/procurement/purchase-orders')
  Future<ApiEnvelope<CreatedPurchaseOrderDto>> createPurchaseOrder(
    @Body() CreatePurchaseOrderReq request,
  );

  @PUT('/api/procurement/purchase-orders/{id}')
  Future<ApiEnvelope<UpdatedPurchaseOrderDto>> updatePurchaseOrder(
    @Path('id') String id,
    @Body() UpdatePurchaseOrderReq request,
  );

  @DELETE('/api/procurement/purchase-orders/{id}')
  Future<ApiEnvelope<EntityStatusResponseDto>> cancelPurchaseOrder(@Path('id') String id);

  @GET('/api/procurement/grn')
  Future<ApiEnvelope<List<GrnSummaryDto>>> listGrns({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? poId,
  });

  @GET('/api/procurement/grn/{id}')
  Future<ApiEnvelope<GrnDetailDto>> getGrnById(@Path('id') String id);

  @POST('/api/procurement/grn')
  Future<ApiEnvelope<GrnReceiptDto>> receiveGoodsGrn(@Body() ReceiveGrnReq request);

  @POST('/api/procurement/cash-and-carry')
  Future<ApiEnvelope<GrnReceiptDto>> processCashAndCarryTender(
    @Body() CashAndCarryTenderReq request,
  );

  // Supplier Invoices Workflow
  @GET('/api/invoices')
  Future<ApiEnvelope<List<InvoiceDto>>> listSupplierInvoices({
    PageFilterQuery? page,
    String? branchId,
    String? supplierId,
    String? status,
  });

  @GET('/api/invoices/{id}')
  Future<ApiEnvelope<InvoiceDto>> getSupplierInvoiceById(@Path('id') String id);

  @POST('/api/invoices')
  Future<ApiEnvelope<InvoiceDto>> createSupplierInvoice(@Body() CreateInvoiceReq request);

  @DELETE('/api/invoices/{id}')
  Future<ApiEnvelope<EntityStatusResponseDto>> voidSupplierInvoice(@Path('id') String id);

  @POST('/api/invoices/{invoiceId}/approve')
  Future<ApiEnvelope<ApprovedSupplierInvoiceDto>> approveSupplierInvoice(
    @Path('invoiceId') String invoiceId,
  );

  @POST('/api/invoices/{invoiceId}/pay')
  Future<ApiEnvelope<InvoiceDto>> paySupplierInvoice(
    @Path('invoiceId') String invoiceId,
    @Body() SettleInvoiceReq request,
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
  Future<ApiEnvelope<BranchDto>> createBranch(CreateBranchReq request) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/branches', data: request.toJson());
    return ApiEnvelope.fromJson(resp.data!, (raw) => BranchDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<BranchDto>> updateBranch(String id, UpdateBranchReq request) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/branches/$id', data: request.toJson());
    return ApiEnvelope.fromJson(resp.data!, (raw) => BranchDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<DeactivatedEntityDto>> deleteBranch(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/branches/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => DeactivatedEntityDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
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
  Future<ApiEnvelope<MaterialDto>> createMaterial(CreateMaterialReq request) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/materials', data: request.toJson());
    return ApiEnvelope.fromJson(resp.data!, (raw) => MaterialDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<MaterialDto>> updateMaterial(String id, UpdateMaterialReq request) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/materials/$id', data: request.toJson());
    return ApiEnvelope.fromJson(resp.data!, (raw) => MaterialDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<DeletedEntityDto>> deleteMaterial(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/materials/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => DeletedEntityDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<TransferStockReceipt>> transferStock(TransferStockReq request) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/stock/transfer', data: request.toJson());
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => TransferStockReceipt.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<List<ReorderLevelDto>>> listReorderLevels({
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
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ReorderLevelDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<ReorderLevelDto>> getReorderLevelById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/inventory/reorder-levels/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ReorderLevelDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<ReorderLevelDto>> upsertReorderLevel(UpsertReorderLevelReq request) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/inventory/reorder-levels',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ReorderLevelDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<DeletedEntityDto>> deleteReorderLevel(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/inventory/reorder-levels/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => DeletedEntityDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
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
  Future<ApiEnvelope<SupplierDto>> createSupplier(CreateSupplierReq request) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/suppliers', data: request.toJson());
    return ApiEnvelope.fromJson(resp.data!, (raw) => SupplierDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<SupplierDto>> updateSupplier(String id, UpdateSupplierReq request) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/suppliers/$id', data: request.toJson());
    return ApiEnvelope.fromJson(resp.data!, (raw) => SupplierDto.fromJson(raw as Map<String, dynamic>));
  }

  @override
  Future<ApiEnvelope<DeactivatedEntityDto>> deleteSupplier(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/suppliers/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => DeactivatedEntityDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<List<PurchaseOrderSummaryDto>>> listPurchaseOrders({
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
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(PurchaseOrderSummaryDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<PurchaseOrderDetailDto>> getPurchaseOrderById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/procurement/purchase-orders/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => PurchaseOrderDetailDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<CreatedPurchaseOrderDto>> createPurchaseOrder(
    CreatePurchaseOrderReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/procurement/purchase-orders',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CreatedPurchaseOrderDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<UpdatedPurchaseOrderDto>> updatePurchaseOrder(
    String id,
    UpdatePurchaseOrderReq request,
  ) async {
    final resp = await _dio.put<Map<String, dynamic>>(
      '/api/procurement/purchase-orders/$id',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => UpdatedPurchaseOrderDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<EntityStatusResponseDto>> cancelPurchaseOrder(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/procurement/purchase-orders/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => EntityStatusResponseDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<List<GrnSummaryDto>>> listGrns({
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
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(GrnSummaryDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<GrnDetailDto>> getGrnById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/procurement/grn/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => GrnDetailDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<GrnReceiptDto>> receiveGoodsGrn(ReceiveGrnReq request) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/procurement/grn',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => GrnReceiptDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<GrnReceiptDto>> processCashAndCarryTender(
    CashAndCarryTenderReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/procurement/cash-and-carry',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => GrnReceiptDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<List<InvoiceDto>>> listSupplierInvoices({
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
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(InvoiceDto.fromJson)
          .toList(),
    );
  }

  @override
  Future<ApiEnvelope<InvoiceDto>> getSupplierInvoiceById(String id) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/invoices/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => InvoiceDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<InvoiceDto>> createSupplierInvoice(CreateInvoiceReq request) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/invoices', data: request.toJson());
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => InvoiceDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<EntityStatusResponseDto>> voidSupplierInvoice(String id) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/invoices/$id');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => EntityStatusResponseDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<ApprovedSupplierInvoiceDto>> approveSupplierInvoice(String invoiceId) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/invoices/$invoiceId/approve');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ApprovedSupplierInvoiceDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<InvoiceDto>> paySupplierInvoice(
    String invoiceId,
    SettleInvoiceReq request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/invoices/$invoiceId/pay',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => InvoiceDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }
}
