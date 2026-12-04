import 'package:equatable/equatable.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/widgets/app_snack.dart';

/// Immutable state for [OwnerCommandCenterBloc].
class OwnerCommandCenterState extends Equatable {
  const OwnerCommandCenterState({
    this.branchId,
    this.period = 'MONTHLY',
    this.startDate,
    this.endDate,
    this.isSupervisor = false,
    this.isLoading = true,
    this.isRefreshing = false,
    this.fromCache = false,
    this.errorMessage,
    this.errorSeverity,
    this.dashboard,
    this.yieldReport,
    this.breakageReport,
    this.slaReport,
    this.cashflowReport,
    this.agingRemnants = const [],
    this.agingMeta,
    this.agingPage = 1,
    this.minAgeDays = 30,
    this.atRiskOrders = const [],
    this.atRiskMeta,
    this.atRiskPage = 1,
    this.supplierScorecard = const [],
    this.supplierMeta,
    this.supplierPage = 1,
    this.auditLedger = const [],
    this.auditMeta,
    this.auditPage = 1,
    this.auditEventType,
  });

  final String? branchId;
  final String period;
  final String? startDate;
  final String? endDate;
  final bool isSupervisor;

  final bool isLoading;
  final bool isRefreshing;
  final bool fromCache;
  final String? errorMessage;
  final AppSnackSeverity? errorSeverity;

  final OwnerExecutiveDashboardDto? dashboard;
  final YieldAndScrapReportDto? yieldReport;
  final BreakageAndRemakesReportDto? breakageReport;
  final LeadTimesAndSlaReportDto? slaReport;
  final CashflowAndApReportDto? cashflowReport;

  final List<AgingRemnantItemDto> agingRemnants;
  final PaginationMeta? agingMeta;
  final int agingPage;
  final int minAgeDays;

  final List<AtRiskOrderDto> atRiskOrders;
  final PaginationMeta? atRiskMeta;
  final int atRiskPage;

  final List<SupplierScorecardRow> supplierScorecard;
  final PaginationMeta? supplierMeta;
  final int supplierPage;

  final List<AuditLedgerEntryDto> auditLedger;
  final PaginationMeta? auditMeta;
  final int auditPage;
  final String? auditEventType;

  OwnerCommandCenterState copyWith({
    String? branchId,
    bool clearBranchId = false,
    String? period,
    String? startDate,
    String? endDate,
    bool clearDateRange = false,
    bool? isSupervisor,
    bool? isLoading,
    bool? isRefreshing,
    bool? fromCache,
    String? errorMessage,
    AppSnackSeverity? errorSeverity,
    bool clearError = false,
    OwnerExecutiveDashboardDto? dashboard,
    YieldAndScrapReportDto? yieldReport,
    BreakageAndRemakesReportDto? breakageReport,
    LeadTimesAndSlaReportDto? slaReport,
    CashflowAndApReportDto? cashflowReport,
    bool clearCashflow = false,
    List<AgingRemnantItemDto>? agingRemnants,
    PaginationMeta? agingMeta,
    int? agingPage,
    int? minAgeDays,
    List<AtRiskOrderDto>? atRiskOrders,
    PaginationMeta? atRiskMeta,
    int? atRiskPage,
    List<SupplierScorecardRow>? supplierScorecard,
    PaginationMeta? supplierMeta,
    int? supplierPage,
    List<AuditLedgerEntryDto>? auditLedger,
    PaginationMeta? auditMeta,
    int? auditPage,
    String? auditEventType,
    bool clearAuditEventType = false,
  }) {
    return OwnerCommandCenterState(
      branchId: clearBranchId ? null : (branchId ?? this.branchId),
      period: period ?? this.period,
      startDate: clearDateRange ? null : (startDate ?? this.startDate),
      endDate: clearDateRange ? null : (endDate ?? this.endDate),
      isSupervisor: isSupervisor ?? this.isSupervisor,
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      fromCache: fromCache ?? this.fromCache,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorSeverity: clearError ? null : (errorSeverity ?? this.errorSeverity),
      dashboard: dashboard ?? this.dashboard,
      yieldReport: yieldReport ?? this.yieldReport,
      breakageReport: breakageReport ?? this.breakageReport,
      slaReport: slaReport ?? this.slaReport,
      cashflowReport:
          clearCashflow ? null : (cashflowReport ?? this.cashflowReport),
      agingRemnants: agingRemnants ?? this.agingRemnants,
      agingMeta: agingMeta ?? this.agingMeta,
      agingPage: agingPage ?? this.agingPage,
      minAgeDays: minAgeDays ?? this.minAgeDays,
      atRiskOrders: atRiskOrders ?? this.atRiskOrders,
      atRiskMeta: atRiskMeta ?? this.atRiskMeta,
      atRiskPage: atRiskPage ?? this.atRiskPage,
      supplierScorecard: supplierScorecard ?? this.supplierScorecard,
      supplierMeta: supplierMeta ?? this.supplierMeta,
      supplierPage: supplierPage ?? this.supplierPage,
      auditLedger: auditLedger ?? this.auditLedger,
      auditMeta: auditMeta ?? this.auditMeta,
      auditPage: auditPage ?? this.auditPage,
      auditEventType: clearAuditEventType
          ? null
          : (auditEventType ?? this.auditEventType),
    );
  }

  @override
  List<Object?> get props => [
        branchId,
        period,
        startDate,
        endDate,
        isSupervisor,
        isLoading,
        isRefreshing,
        fromCache,
        errorMessage,
        errorSeverity,
        dashboard,
        yieldReport,
        breakageReport,
        slaReport,
        cashflowReport,
        agingRemnants,
        agingMeta,
        agingPage,
        minAgeDays,
        atRiskOrders,
        atRiskMeta,
        atRiskPage,
        supplierScorecard,
        supplierMeta,
        supplierPage,
        auditLedger,
        auditMeta,
        auditPage,
        auditEventType,
      ];
}
