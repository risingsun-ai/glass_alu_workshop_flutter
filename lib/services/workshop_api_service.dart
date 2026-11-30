import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/optimization_models.dart';
import '../models/workshop_models.dart';

class WorkshopApiException implements Exception {
  final int statusCode;
  final String message;
  WorkshopApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class WorkshopApiService {
  final String baseUrl;
  WorkshopApiService({this.baseUrl = 'http://localhost:8080'});

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = {'Content-Type': 'application/json'};
    late http.Response res;

    switch (method) {
      case 'GET':
        res = await http.get(uri, headers: headers);
        break;
      case 'POST':
        res = await http.post(uri, headers: headers, body: jsonEncode(body ?? {}));
        break;
      case 'PUT':
        res = await http.put(uri, headers: headers, body: jsonEncode(body ?? {}));
        break;
      case 'DELETE':
        res = await http.delete(uri, headers: headers);
        break;
      default:
        throw UnsupportedError('Unsupported HTTP method: $method');
    }

    if (res.statusCode == 204 || res.body.isEmpty) {
      if (res.statusCode >= 400) {
        throw WorkshopApiException(res.statusCode, 'HTTP ${res.statusCode}');
      }
      return null;
    }

    final decoded = jsonDecode(res.body);
    if (res.statusCode >= 400) {
      final msg = (decoded is Map && decoded['error'] != null)
          ? decoded['error']['message']?.toString() ?? 'Request failed'
          : 'HTTP ${res.statusCode}';
      throw WorkshopApiException(res.statusCode, msg);
    }
    return decoded;
  }

  // --- Health ---
  Future<bool> checkHealth() async {
    try {
      final res = await _send('GET', '/api/health');
      return res is Map && res['status'] == 'ok';
    } catch (_) {
      return false;
    }
  }

  // --- Materials CRUD ---
  Future<List<MaterialModel>> listMaterials() async {
    final list = await _send('GET', '/api/materials') as List<dynamic>;
    return list
        .map((e) => MaterialModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<MaterialModel> createMaterial(MaterialModel m) async {
    final res = await _send('POST', '/api/materials', body: m.toUpsertJson());
    return MaterialModel.fromJson(res as Map<String, dynamic>);
  }

  Future<MaterialModel> updateMaterial(String id, MaterialModel m) async {
    final res = await _send('PUT', '/api/materials/$id', body: m.toUpsertJson());
    return MaterialModel.fromJson(res as Map<String, dynamic>);
  }

  Future<void> deleteMaterial(String id) async {
    await _send('DELETE', '/api/materials/$id');
  }

  // --- Stock & Remnants CRUD ---
  Future<List<StockItemModel>> listStock({String? materialId}) async {
    final qs = materialId != null ? '?material_id=$materialId' : '';
    final list = await _send('GET', '/api/stock$qs') as List<dynamic>;
    return list
        .map((e) => StockItemModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createStockItem(Map<String, dynamic> payload) async {
    await _send('POST', '/api/stock', body: payload);
  }

  Future<void> updateStockItem(String id, Map<String, dynamic> payload) async {
    await _send('PUT', '/api/stock/$id', body: payload);
  }

  Future<void> deleteStockItem(String id) async {
    await _send('DELETE', '/api/stock/$id');
  }

  // --- Cutting Jobs Lifecycle ---
  Future<List<CuttingJobSummary>> listJobs() async {
    final list = await _send('GET', '/api/jobs') as List<dynamic>;
    return list
        .map((e) => CuttingJobSummary.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<String> createJob({
    required String jobNumber,
    String? customerName,
    required String materialId,
    required List<JobPartInput> parts,
    double? kerfMm,
    double? bMinMm,
    double minReusableWidthMm = 300,
    double minReusableHeightMm = 300,
  }) async {
    final res = await _send('POST', '/api/jobs', body: {
      'job_number': jobNumber,
      'customer_name': customerName,
      'material_id': materialId,
      'parts': parts.map((p) => p.toJson()).toList(),
      if (kerfMm != null) 'kerf_mm': kerfMm,
      if (bMinMm != null) 'b_min_mm': bMinMm,
      'min_reusable_width_mm': minReusableWidthMm,
      'min_reusable_height_mm': minReusableHeightMm,
    }) as Map<String, dynamic>;
    return res['job_id'] as String;
  }

  /// Calls `POST /api/jobs/{job_id}/optimize` and preserves raw layout JSON for floor release
  Future<({OptimizeJobResponseModel parsed, List<dynamic> rawLayouts})>
      optimizeJob(String jobId, {String mode = 'production'}) async {
    final res = await _send('POST', '/api/jobs/$jobId/optimize', body: {
      'mode': mode,
    }) as Map<String, dynamic>;
    return (
      parsed: OptimizeJobResponseModel.fromJson(res),
      rawLayouts: res['layouts'] as List<dynamic>? ?? [],
    );
  }

  Future<ReleaseJobReceiptModel> releaseJob({
    required String jobId,
    required String operatorId,
    required List<dynamic> approvedRawLayouts,
  }) async {
    final res = await _send('POST', '/api/jobs/$jobId/release', body: {
      'operator_id': operatorId,
      'approved_layouts': approvedRawLayouts,
    }) as Map<String, dynamic>;
    return ReleaseJobReceiptModel.fromJson(res);
  }

  Future<Map<String, dynamic>> cancelJob({
    required String jobId,
    required String operatorId,
    required String reason,
    bool forceOverride = false,
  }) async {
    final res = await _send('POST', '/api/jobs/$jobId/cancel', body: {
      'operator_id': operatorId,
      'reason': reason,
      'force_override': forceOverride,
    }) as Map<String, dynamic>;
    return res;
  }
}
