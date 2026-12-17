import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/cutting_models.dart';

/// Retrofit API Service for OpenAPI Tag: `2D Cutting & Shop Floor`.
@RestApi()
abstract class CuttingShopfloorApiService {
  factory CuttingShopfloorApiService(Dio dio, {String? baseUrl}) = _CuttingShopfloorApiService;

  @GET('/api/health')
  Future<ApiEnvelope<HealthCheckDto>> healthCheck();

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
  Future<ApiEnvelope<CuttingJobDetailDto>> getCuttingJobById(@Path('jobId') String jobId);

  @POST('/api/jobs')
  Future<ApiEnvelope<CreateJobResponse>> createCuttingJob(@Body() CreateJobRequest request);

  @PUT('/api/jobs/{jobId}')
  Future<ApiEnvelope<UpdatedCuttingJobDto>> updateCuttingJob(
    @Path('jobId') String jobId,
    @Body() UpdateJobRequest request,
  );

  @DELETE('/api/jobs/{jobId}')
  Future<ApiEnvelope<DeletedJobDto>> deleteDraftCuttingJob(@Path('jobId') String jobId);

  @POST('/api/jobs/{jobId}/optimize')
  Future<ApiEnvelope<OptimizeJobResponse>> optimizeCuttingJob(
    @Path('jobId') String jobId,
    @Body() OptimizeJobRequest request,
  );

  @POST('/api/jobs/{jobId}/reserve')
  Future<ApiEnvelope<ReserveJobReceipt>> reserveCuttingJob(
    @Path('jobId') String jobId,
    @Body() ReserveJobRequest request,
  );

  @POST('/api/jobs/{jobId}/release')
  Future<ApiEnvelope<ReleaseJobResponse>> releaseCuttingJob(
    @Path('jobId') String jobId,
    @Body() ReleaseJobRequest request,
  );

  @POST('/api/jobs/{jobId}/cancel')
  Future<ApiEnvelope<CancelJobReceipt>> cancelCuttingJob(
    @Path('jobId') String jobId,
    @Body() CancelJobRequest request,
  );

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
  Future<ApiEnvelope<HealthCheckDto>> healthCheck() async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/health');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => HealthCheckDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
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
  Future<ApiEnvelope<CuttingJobDetailDto>> getCuttingJobById(String jobId) async {
    final resp = await _dio.get<Map<String, dynamic>>('/api/jobs/$jobId');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CuttingJobDetailDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<CreateJobResponse>> createCuttingJob(CreateJobRequest request) async {
    final resp = await _dio.post<Map<String, dynamic>>('/api/jobs', data: request.toJson());
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CreateJobResponse.fromJson((raw as Map<String, dynamic>?) ?? const {}),
      queuedOffline: resp.headers.value('x-offline-queued') == 'TRUE',
    );
  }

  @override
  Future<ApiEnvelope<UpdatedCuttingJobDto>> updateCuttingJob(
    String jobId,
    UpdateJobRequest request,
  ) async {
    final resp = await _dio.put<Map<String, dynamic>>('/api/jobs/$jobId', data: request.toJson());
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => UpdatedCuttingJobDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<DeletedJobDto>> deleteDraftCuttingJob(String jobId) async {
    final resp = await _dio.delete<Map<String, dynamic>>('/api/jobs/$jobId');
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => DeletedJobDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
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
  Future<ApiEnvelope<ReserveJobReceipt>> reserveCuttingJob(
    String jobId,
    ReserveJobRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/jobs/$jobId/reserve',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ReserveJobReceipt.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<ReleaseJobResponse>> releaseCuttingJob(
    String jobId,
    ReleaseJobRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/jobs/$jobId/release',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ReleaseJobResponse.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
  }

  @override
  Future<ApiEnvelope<CancelJobReceipt>> cancelCuttingJob(
    String jobId,
    CancelJobRequest request,
  ) async {
    final resp = await _dio.post<Map<String, dynamic>>(
      '/api/jobs/$jobId/cancel',
      data: request.toJson(),
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CancelJobReceipt.fromJson((raw as Map<String, dynamic>?) ?? const {}),
    );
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
