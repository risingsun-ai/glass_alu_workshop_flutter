import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

/// Retrofit API Service for OpenAPI Tag: `Native Vector PDF Exporters`.
@RestApi()
abstract class PdfExportsApiService {
  factory PdfExportsApiService(Dio dio, {String? baseUrl}) = _PdfExportsApiService;

  @GET('/api/jobs/{jobId}/pdf/traveler')
  Future<Uint8List> downloadJobTravelerPdf(@Path('jobId') String jobId);

  @GET('/api/jobs/{jobId}/sheets/{sequenceNum}/pdf/cut-map')
  Future<Uint8List> downloadSheetCutmapPdf(
    @Path('jobId') String jobId,
    @Path('sequenceNum') int sequenceNum,
  );

  @GET('/api/jobs/{jobId}/pdf/labels')
  Future<Uint8List> downloadPieceLabelsPdf(
    @Path('jobId') String jobId, {
    String format = 'a4', // 'a4' or 'thermal'
  });

  @GET('/api/jobs/{jobId}/layouts/{sequenceNum}/cnc')
  Future<String> downloadLayoutCnc(
    @Path('jobId') String jobId,
    @Path('sequenceNum') int sequenceNum,
  );

  @GET('/api/jobs/{jobId}/layouts/{sequenceNum}/svg')
  Future<String> downloadLayoutSvg(
    @Path('jobId') String jobId,
    @Path('sequenceNum') int sequenceNum,
  );
}

class _PdfExportsApiService implements PdfExportsApiService {
  final Dio _dio;
  final String? baseUrl;
  _PdfExportsApiService(this._dio, {this.baseUrl});

  @override
  Future<Uint8List> downloadJobTravelerPdf(String jobId) async {
    final resp = await _dio.get<List<int>>(
      '/api/jobs/$jobId/pdf/traveler',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(resp.data ?? const []);
  }

  @override
  Future<Uint8List> downloadSheetCutmapPdf(String jobId, int sequenceNum) async {
    final resp = await _dio.get<List<int>>(
      '/api/jobs/$jobId/sheets/$sequenceNum/pdf/cut-map',
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(resp.data ?? const []);
  }

  @override
  Future<Uint8List> downloadPieceLabelsPdf(String jobId, {String format = 'a4'}) async {
    final resp = await _dio.get<List<int>>(
      '/api/jobs/$jobId/pdf/labels',
      queryParameters: {'format': format},
      options: Options(responseType: ResponseType.bytes),
    );
    return Uint8List.fromList(resp.data ?? const []);
  }

  @override
  Future<String> downloadLayoutCnc(String jobId, int sequenceNum) async {
    final resp = await _dio.get<String>(
      '/api/jobs/$jobId/layouts/$sequenceNum/cnc',
      options: Options(responseType: ResponseType.plain),
    );
    return resp.data ?? '';
  }

  @override
  Future<String> downloadLayoutSvg(String jobId, int sequenceNum) async {
    final resp = await _dio.get<String>(
      '/api/jobs/$jobId/layouts/$sequenceNum/svg',
      options: Options(responseType: ResponseType.plain),
    );
    return resp.data ?? '';
  }
}
