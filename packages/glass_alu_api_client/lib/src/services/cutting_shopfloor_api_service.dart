import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/cutting_models.dart';
import '../models/inventory_models.dart';

/// Retrofit API Service for OpenAPI Tag: `2D Cutting & Shop Floor`.
@RestApi()
abstract class CuttingShopfloorApiService {
  factory CuttingShopfloorApiService(Dio dio, {String? baseUrl}) = _CuttingShopfloorApiService;

  @GET('/api/health')
  Future<ApiEnvelope<Map<String, dynamic>>> healthCheck();

  // Stock Items Full CRUD
  @GET('/api/stock')
  Future<ApiEnvelope<List<StockItemDto>>> listStockItems({
    PageFilterQuery? page,
    String? materialId,
    String? branchId,
    bool? isRemnant,
    String? status,
  });

  @GET('/api/stock/{stockId}')
  Future<ApiEnvelope<StockItemDto>> getStockItemById(@Path('stockId') String stockId);

  @POST('/api/stock')
  Future<ApiEnvelope<StockItemDto>> createStockItem(@Body() Map<String, dynamic> body);

  @PUT('/api/stock/{stockId}')
  Future<ApiEnvelope<StockItemDto>> updateStockItem(
    @Path('stockId') String stockId,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/api/stock/{stockId}')
  Future<ApiEnvelope<Map<String, dynamic>>> deleteStockItem(@Path('stockId') String stockId);

  // Cutting Jobs Full CRUD & 2D Guillotine Optimization Workflow
  @GET('/api/jobs')
  Future<ApiEnvelope<List<CuttingJobSummaryDto>>> listCuttingJobs({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    String? salesOrderId,
    String? status,
  });

  @GET('/api/jobs/{jobId}')
  Future<ApiEnvelope<Map<String, dynamic>>> getCuttingJobById(@Path('jobId') String jobId);

  @POST('/api/jobs')
  Future<ApiEnvelope<Map<String, dynamic>>> createCuttingJob(@Body() CreateJobRequest request);

  @PUT('/api/jobs/{jobId}')
  Future<ApiEnvelope<Map<String, dynamic>>> updateCuttingJob(
    @Path('jobId') String jobId,
    @Body() UpdateJobRequest request,
  );

  @DELETE('/api/jobs/{jobId}')
  Future<ApiEnvelope<Map<String, dynamic>>> deleteDraftCuttingJob(@Path('jobId') String jobId);

  @POST('/api/jobs/{jobId}/optimize')
  Future<ApiEnvelope<OptimizeJobResponse>> optimizeCuttingJob(
    @Path('jobId') String jobId,
    @Body() OptimizeJobRequest request,
  );

  @POST('/api/jobs/{jobId}/reserve')
  Future<ApiEnvelope<Map<String, dynamic>>> reserveCuttingJob(
    @Path('jobId') String jobId, {
    required String operatorId,
    required List<SheetPlanDto> approvedLayouts,
  });

  @POST('/api/jobs/{jobId}/release')
  Future<ApiEnvelope<Map<String, dynamic>>> releaseCuttingJob(
    @Path('jobId') String jobId, {
    required String operatorId,
    required List<SheetPlanDto> approvedLayouts,
  });

  @POST('/api/jobs/{jobId}/cancel')
  Future<ApiEnvelope<Map<String, dynamic>>> cancelCuttingJob(
    @Path('jobId') String jobId, {
    required String operatorId,
    required String reason,
    bool forceOverride = false,
  });

  // Shop-Floor Barcode Scanning
  @POST('/api/pieces/{barcode}/status')
  Future<ApiEnvelope<PieceScanReceipt>> scanPieceBarcode(
    @Path('barcode') String barcode,
    @Body() PieceScanRequest request,
  );
}

class _CuttingShopfloorApiService implements CuttingShopfloorApiService {
  final Dio _dio;
  final String? baseUrl;
  _CuttingShopfloorApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> healthCheck() async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/health');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<StockItemDto>>> listStockItems({
    PageFilterQuery? page,
    String? materialId,
    String? branchId,
    bool? isRemnant,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'material_id': materialId,
      'branch_id': branchId,
      'is_remnant': isRemnant,
      'status': status,
    });
    final resp = await _dio.get<Map<String, dynamic>>('/api/stock', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(StockItemDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<StockItemDto>> getStockItemById(String stockId) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/stock/$stockId');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => StockItemDto.fromJson(raw as Map<String, dynamic>),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<StockItemDto>> createStockItem(Map<String, dynamic> body) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/stock', data: body);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => StockItemDto.fromJson(raw as Map<String, dynamic>),
      queuedOffline: resp.headers.value('x-offline-queued') == 'TRUE',
    );
  }

  @override
  Future<ApiEnvelope<StockItemDto>> updateStockItem(
    String stockId,
    Map<String, dynamic> body,
  ) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/stock/$stockId', data: body);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => StockItemDto.fromJson(raw as Map<String, dynamic>),
      queuedOffline: resp.headers.value('x-offline-queued') == 'TRUE',
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deleteStockItem(String stockId) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/stock/$stockId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<List<CuttingJobSummaryDto>>> listCuttingJobs({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    String? salesOrderId,
    String? status,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'material_id': materialId,
      'sales_order_id': salesOrderId,
      'status': status,
    });
    final resp = await _dio.get<Map<String, dynamic>>('/api/jobs', queryParameters: qp);
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(CuttingJobSummaryDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> getCuttingJobById(String jobId) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/jobs/$jobId');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => (raw as Map<String, dynamic>?) ?? {},
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> createCuttingJob(CreateJobRequest request) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/jobs', data: request.toJson());
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => (raw as Map<String, dynamic>?) ?? {},
      queuedOffline: resp.headers.value('x-offline-queued') == 'TRUE',
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> updateCuttingJob(
    String jobId,
    UpdateJobRequest request,
  ) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/jobs/$jobId', data: request.toJson());
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> deleteDraftCuttingJob(String jobId) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/jobs/$jobId');
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<OptimizeJobResponse>> optimizeCuttingJob(
    String jobId,
    OptimizeJobRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/jobs/$jobId/optimize',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => OptimizeJobResponse.fromJson(raw as Map<String, dynamic>),
    );
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> reserveCuttingJob(
    String jobId, {
    required String operatorId,
    required List<SheetPlanDto> approvedLayouts,
  }) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/jobs/$jobId/reserve',
      data: {
        'operator_id': operatorId,
        'approved_layouts': approvedLayouts.map((e) => e.toJson()).toList(),
      },
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> releaseCuttingJob(
    String jobId, {
    required String operatorId,
    required List<SheetPlanDto> approvedLayouts,
  }) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/jobs/$jobId/release',
      data: {
        'operator_id': operatorId,
        'approved_layouts': approvedLayouts.map((e) => e.toJson()).toList(),
      },
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<Map<String, dynamic>>> cancelCuttingJob(
    String jobId, {
    required String operatorId,
    required String reason,
    bool forceOverride = false,
  }) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/jobs/$jobId/cancel',
      data: {
        'operator_id': operatorId,
        'reason': reason,
        'force_override': forceOverride,
      },
    );
    return ApiEnvelope.fromJson(resp.data!, (raw) => (raw as Map<String, dynamic>?) ?? {});
  }

  @override
  Future<ApiEnvelope<PieceScanReceipt>> scanPieceBarcode(
    String barcode,
    PieceScanRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/pieces/$barcode/status',
      data: request.toJson(),
    );
    final queued = resp.headers.value('x-offline-queued') == 'TRUE';
    if (queued) {
      return ApiEnvelope.fromJson(
        resp.data!,
        (_) => PieceScanReceipt(
          pieceBarcode: barcode,
          partCode: barcode,
          previousCutStatus: 'PENDING',
          newCutStatus: request.status,
          jobId: '',
          jobNumber: '',
          jobStatus: 'QUEUED_OFFLINE',
          jobPiecesCut: 0,
          jobPiecesTotal: 0,
        ),
        queuedOffline: true,
      );
    }
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => PieceScanReceipt.fromJson(raw as Map<String, dynamic>),
    );
  }
}
