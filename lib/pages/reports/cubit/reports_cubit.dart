import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

class SalesAnalyticsState extends Equatable {
  const SalesAnalyticsState({
    this.period = 'MONTHLY',
    this.report = const {},
    this.executiveSummary = const {},
    this.arAging = const [],
    this.isLoading = false,
    this.errorMessage,
    this.errorSeverity,
  });

  final String period;
  final Map<String, dynamic> report;
  final Map<String, dynamic> executiveSummary;
  final List<Map<String, dynamic>> arAging;
  final bool isLoading;
  final String? errorMessage;
  final AppSnackSeverity? errorSeverity;

  SalesAnalyticsState copyWith({
    String? period,
    Map<String, dynamic>? report,
    Map<String, dynamic>? executiveSummary,
    List<Map<String, dynamic>>? arAging,
    bool? isLoading,
    String? errorMessage,
    AppSnackSeverity? errorSeverity,
    bool clearError = false,
  }) {
    return SalesAnalyticsState(
      period: period ?? this.period,
      report: report ?? this.report,
      executiveSummary: executiveSummary ?? this.executiveSummary,
      arAging: arAging ?? this.arAging,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorSeverity: clearError ? null : (errorSeverity ?? this.errorSeverity),
    );
  }

  @override
  List<Object?> get props => [
        period,
        report,
        executiveSummary,
        arAging,
        isLoading,
        errorMessage,
        errorSeverity,
      ];
}

/// Screen 7.1 Cubit wrapping all 3 Sales Reporting endpoints:
/// `/api/reports/sales/summary`, `/api/reports/sales/full-spectrum`, `/api/reports/sales/ar-aging`.
class SalesAnalyticsCubit extends Cubit<SalesAnalyticsState> {
  SalesAnalyticsCubit(this._client) : super(const SalesAnalyticsState());

  final GlassAluApiClient _client;

  Future<void> load({String? period, String? branchId}) async {
    final nextPeriod = period ?? state.period;
    emit(state.copyWith(period: nextPeriod, isLoading: true, clearError: true));
    try {
      final results = await Future.wait([
        _client.reports.getSalesExecutiveSummary(
          period: nextPeriod,
          branchId: branchId,
        ),
        _client.reports.getSalesFullSpectrum(
          period: nextPeriod,
          branchId: branchId,
        ),
        _client.reports.getCustomerArAging(
          period: nextPeriod,
          branchId: branchId,
        ),
      ]);
      final summaryResp = results[0] as ApiEnvelope<SalesExecutiveSummaryDto>;
      final fullResp = results[1] as ApiEnvelope<FullSpectrumSalesReportDto>;
      final agingResp = results[2] as ApiEnvelope<List<ArAgingRow>>;
      emit(
        state.copyWith(
          executiveSummary: summaryResp.data.toJson(),
          report: fullResp.data.toJson(),
          arAging: agingResp.data.map((e) => e.toJson()).toList(),
          isLoading: false,
        ),
      );
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: msg,
          errorSeverity: sev,
        ),
      );
    }
  }

  void clearError() => emit(state.copyWith(clearError: true));
}

class InventoryAuditState extends Equatable {
  const InventoryAuditState({
    this.valuation = const {},
    this.movements = const {},
    this.isLoading = false,
    this.errorMessage,
    this.errorSeverity,
  });

  final Map<String, dynamic> valuation;
  final Map<String, dynamic> movements;
  final bool isLoading;
  final String? errorMessage;
  final AppSnackSeverity? errorSeverity;

  InventoryAuditState copyWith({
    Map<String, dynamic>? valuation,
    Map<String, dynamic>? movements,
    bool? isLoading,
    String? errorMessage,
    AppSnackSeverity? errorSeverity,
    bool clearError = false,
  }) {
    return InventoryAuditState(
      valuation: valuation ?? this.valuation,
      movements: movements ?? this.movements,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorSeverity: clearError ? null : (errorSeverity ?? this.errorSeverity),
    );
  }

  @override
  List<Object?> get props =>
      [valuation, movements, isLoading, errorMessage, errorSeverity];
}

/// Screen 7.2 Cubit wrapping [GlassAluApiClient.reports.getInventoryValuation]
/// & [GlassAluApiClient.reports.getInventoryMovements].
class InventoryAuditCubit extends Cubit<InventoryAuditState> {
  InventoryAuditCubit(this._client) : super(const InventoryAuditState());

  final GlassAluApiClient _client;

  Future<void> load({String? branchId, String period = 'MONTHLY'}) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final results = await Future.wait([
        _client.reports.getStockValuation(branchId: branchId),
        _client.reports.getInventoryMovements(
          period: period,
          branchId: branchId,
        ),
      ]);
      final valResp = results[0] as ApiEnvelope<ValuationReportDto>;
      final movResp = results[1] as ApiEnvelope<InventoryMovementReportDto>;
      emit(
        state.copyWith(
          valuation: valResp.data.toJson(),
          movements: movResp.data.toJson(),
          isLoading: false,
        ),
      );
    } catch (err) {
      final (sev, msg, _) = ApiErrorMapper.map(err);
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: msg,
          errorSeverity: sev,
        ),
      );
    }
  }

  void clearError() => emit(state.copyWith(clearError: true));
}
