import 'package:dio/dio.dart';
import '../core/api_envelope.dart';
import '../core/page_filter_query.dart';
import '../models/owner_reports_models.dart';

/// Manual implementation of the Owner & Operations Analytics API service.
/// Matches OpenAPI tag: `Owner & Operations Analytics`.
abstract class OwnerReportsApiService {
  factory OwnerReportsApiService(Dio dio, {String? baseUrl}) =
      _OwnerReportsApiService;

  Future<ApiEnvelope<OwnerExecutiveDashboardDto>> getExecutiveDashboard({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  });

  Future<ApiEnvelope<YieldAndScrapReportDto>> getYieldAndScrap({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  });

  Future<ApiEnvelope<List<AgingRemnantItemDto>>> listAgingRemnants({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    int minAgeDays = 30,
  });

  Future<ApiEnvelope<BreakageAndRemakesReportDto>> getBreakageAndRemakes({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  });

  Future<ApiEnvelope<LeadTimesAndSlaReportDto>> getLeadTimesAndSla({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  });

  Future<ApiEnvelope<List<AtRiskOrderDto>>> listAtRiskOrders({
    PageFilterQuery? page,
    String? branchId,
  });

  Future<ApiEnvelope<CashflowAndApReportDto>> getCashflowAndAp({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  });

  Future<ApiEnvelope<List<SupplierScorecardRow>>> listSupplierScorecard({
    PageFilterQuery? page,
    String? branchId,
    String period = 'MONTHLY',
  });

  Future<ApiEnvelope<List<AuditLedgerEntryDto>>> listAuditLedger({
    PageFilterQuery? page,
    String? branchId,
    String? eventType,
    String? operatorId,
  });
}

// ─── Implementation ──────────────────────────────────────────────────────────

class _OwnerReportsApiService implements OwnerReportsApiService {
  final Dio _dio;
  final String? baseUrl;
  _OwnerReportsApiService(this._dio, {this.baseUrl});

  @override
  Future<ApiEnvelope<OwnerExecutiveDashboardDto>> getExecutiveDashboard({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/owner/executive-dashboard',
      queryParameters: {
        if (branchId != null && branchId.isNotEmpty) 'branch_id': branchId,
        'period': period,
        if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
        if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => OwnerExecutiveDashboardDto.fromJson(
        (raw as Map<String, dynamic>?) ?? const {},
      ),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<YieldAndScrapReportDto>> getYieldAndScrap({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/operations/yield-and-scrap',
      queryParameters: {
        if (branchId != null && branchId.isNotEmpty) 'branch_id': branchId,
        'period': period,
        if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
        if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => YieldAndScrapReportDto.fromJson(
        (raw as Map<String, dynamic>?) ?? const {},
      ),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<List<AgingRemnantItemDto>>> listAgingRemnants({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    int minAgeDays = 30,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'material_id': materialId,
      'min_age_days': minAgeDays,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/operations/aging-remnants',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AgingRemnantItemDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<BreakageAndRemakesReportDto>> getBreakageAndRemakes({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/operations/breakage-and-remakes',
      queryParameters: {
        if (branchId != null && branchId.isNotEmpty) 'branch_id': branchId,
        'period': period,
        if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
        if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => BreakageAndRemakesReportDto.fromJson(
        (raw as Map<String, dynamic>?) ?? const {},
      ),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<LeadTimesAndSlaReportDto>> getLeadTimesAndSla({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/operations/lead-times-and-sla',
      queryParameters: {
        if (branchId != null && branchId.isNotEmpty) 'branch_id': branchId,
        'period': period,
        if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
        if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => LeadTimesAndSlaReportDto.fromJson(
        (raw as Map<String, dynamic>?) ?? const {},
      ),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<List<AtRiskOrderDto>>> listAtRiskOrders({
    PageFilterQuery? page,
    String? branchId,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/operations/at-risk-orders',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AtRiskOrderDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<CashflowAndApReportDto>> getCashflowAndAp({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/finance/cashflow-and-ap',
      queryParameters: {
        if (branchId != null && branchId.isNotEmpty) 'branch_id': branchId,
        'period': period,
        if (startDate != null && startDate.isNotEmpty) 'startDate': startDate,
        if (endDate != null && endDate.isNotEmpty) 'endDate': endDate,
      },
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => CashflowAndApReportDto.fromJson(
        (raw as Map<String, dynamic>?) ?? const {},
      ),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<List<SupplierScorecardRow>>> listSupplierScorecard({
    PageFilterQuery? page,
    String? branchId,
    String period = 'MONTHLY',
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'period': period,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/procurement/supplier-scorecard',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(SupplierScorecardRow.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }

  @override
  Future<ApiEnvelope<List<AuditLedgerEntryDto>>> listAuditLedger({
    PageFilterQuery? page,
    String? branchId,
    String? eventType,
    String? operatorId,
  }) async {
    final qp = (page ?? const PageFilterQuery()).toQueryParameters({
      'branch_id': branchId,
      'event_type': eventType,
      'operator_id': operatorId,
    });
    final resp = await _dio.get<Map<String, dynamic>>(
      '/api/reports/audit/ledger',
      queryParameters: qp,
    );
    return ApiEnvelope.fromJson(
      resp.data!,
      (raw) => ((raw as List<dynamic>?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(AuditLedgerEntryDto.fromJson)
          .toList(),
      fromCache: resp.headers.value('x-offline-cache') == 'HIT',
    );
  }
}
