import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../core/api_envelope.dart';
import '../models/reports_models.dart';

/// Retrofit API Service for OpenAPI Tags:
/// - `Reports`
/// - `Full-Spectrum Sales Reporting`
@RestApi()
abstract class ReportsApiService {
  factory ReportsApiService(Dio dio, {String? baseUrl}) = _ReportsApiService;

  @GET('/api/reports/valuation')
  Future<ApiEnvelope<ValuationReportDto>> getStockValuation({
    String? branchId,
    String? period,
    String? startDate,
    String? endDate,
  });

  @GET('/api/reports/movements')
  Future<ApiEnvelope<InventoryMovementReportDto>> getInventoryMovements({
    String? branchId,
    String period = 'DAILY',
    String? startDate,
    String? endDate,
  });

  @GET('/api/reports/sales/summary')
  Future<ApiEnvelope<SalesExecutiveSummaryDto>> getSalesExecutiveSummary({
    String? branchId,
    String? customerId,
    String? salespersonId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  });

  @GET('/api/reports/sales/full-spectrum')
  Future<ApiEnvelope<FullSpectrumSalesReportDto>> getSalesFullSpectrum({
    String? branchId,
    String? customerId,
    String? salespersonId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  });

  @GET('/api/reports/sales/ar-aging')
  Future<ApiEnvelope<List<ArAgingRow>>> getCustomerArAging({
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? period,
    String? startDate,
    String? endDate,
  });
}

class _ReportsApiService implements ReportsApiService {
  final Dio _dio;
  final String? baseUrl;
  _ReportsApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<ValuationReportDto>> getStockValuation({
    String? branchId,
    String? period,
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/valuation',
      queryParameters: {
        if (branchId != null) 'branch_id': branchId,
        if (period != null) 'period': period,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ValuationReportDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<InventoryMovementReportDto>> getInventoryMovements({
    String? branchId,
    String period = 'DAILY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/movements',
      queryParameters: {
        if (branchId != null) 'branch_id': branchId,
        'period': period,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => InventoryMovementReportDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<SalesExecutiveSummaryDto>> getSalesExecutiveSummary({
    String? branchId,
    String? customerId,
    String? salespersonId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/sales/summary',
      queryParameters: {
        if (branchId != null) 'branch_id': branchId,
        if (customerId != null) 'customer_id': customerId,
        if (salespersonId != null) 'salesperson_id': salespersonId,
        'period': period,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => SalesExecutiveSummaryDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<FullSpectrumSalesReportDto>> getSalesFullSpectrum({
    String? branchId,
    String? customerId,
    String? salespersonId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/sales/full-spectrum',
      queryParameters: {
        if (branchId != null) 'branch_id': branchId,
        if (customerId != null) 'customer_id': customerId,
        if (salespersonId != null) 'salesperson_id': salespersonId,
        'period': period,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => FullSpectrumSalesReportDto.fromJson((raw as Map<String, dynamic>?) ?? const {}),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<List<ArAgingRow>>> getCustomerArAging({
    String? branchId,
    String? customerId,
    String? salespersonId,
    String? period,
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/sales/ar-aging',
      queryParameters: {
        if (branchId != null) 'branch_id': branchId,
        if (customerId != null) 'customer_id': customerId,
        if (salespersonId != null) 'salesperson_id': salespersonId,
        if (period != null) 'period': period,
        if (startDate != null) 'startDate': startDate,
        if (endDate != null) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(ArAgingRow.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }
}
