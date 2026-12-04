import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/api_error_mapper.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/bloc/owner_command_center_event.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/bloc/owner_command_center_state.dart';

/// BLoC coordinating all 9 endpoints of [OwnerReportsApiService] across
/// the 5 tabs of `OwnerCommandCenterPage` with RBAC-aware loading and
/// independent pagination controls.
class OwnerCommandCenterBloc
    extends Bloc<OwnerCommandCenterEvent, OwnerCommandCenterState> {
  OwnerCommandCenterBloc(this._client)
      : super(const OwnerCommandCenterState()) {
    on<OwnerCommandCenterStarted>(_onStarted);
    on<OwnerCommandCenterRefreshed>(_onRefreshed);
    on<OwnerCommandCenterBranchChanged>(_onBranchChanged);
    on<OwnerCommandCenterPeriodChanged>(_onPeriodChanged);
    on<OwnerCommandCenterMinAgeDaysChanged>(_onMinAgeDaysChanged);
    on<OwnerCommandCenterAgingPageChanged>(_onAgingPageChanged);
    on<OwnerCommandCenterAtRiskPageChanged>(_onAtRiskPageChanged);
    on<OwnerCommandCenterSupplierPageChanged>(_onSupplierPageChanged);
    on<OwnerCommandCenterAuditEventTypeChanged>(_onAuditEventTypeChanged);
    on<OwnerCommandCenterAuditPageChanged>(_onAuditPageChanged);
    on<OwnerCommandCenterErrorCleared>(_onErrorCleared);
  }

  final GlassAluApiClient _client;

  Future<void> _onStarted(
    OwnerCommandCenterStarted event,
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    emit(
      state.copyWith(
        branchId: event.branchId,
        clearBranchId: event.branchId == null,
        isSupervisor: event.isSupervisor,
        isLoading: true,
        clearError: true,
      ),
    );
    await _loadAllReports(emit);
  }

  Future<void> _onRefreshed(
    OwnerCommandCenterRefreshed event,
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    emit(state.copyWith(isRefreshing: true, clearError: true));
    await _loadAllReports(emit);
  }

  Future<void> _onBranchChanged(
    OwnerCommandCenterBranchChanged event,
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    emit(
      state.copyWith(
        branchId: event.branchId,
        clearBranchId: event.branchId == null,
        agingPage: 1,
        atRiskPage: 1,
        supplierPage: 1,
        auditPage: 1,
        isRefreshing: true,
        clearError: true,
      ),
    );
    await _loadAllReports(emit);
  }

  Future<void> _onPeriodChanged(
    OwnerCommandCenterPeriodChanged event,
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    final isCustom = event.period == 'CUSTOM';
    emit(
      state.copyWith(
        period: event.period,
        startDate: isCustom ? event.startDate : null,
        endDate: isCustom ? event.endDate : null,
        clearDateRange: !isCustom,
        agingPage: 1,
        atRiskPage: 1,
        supplierPage: 1,
        auditPage: 1,
        isRefreshing: true,
        clearError: true,
      ),
    );
    await _loadAllReports(emit);
  }

  Future<void> _onMinAgeDaysChanged(
    OwnerCommandCenterMinAgeDaysChanged event,
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    emit(
      state.copyWith(
        minAgeDays: event.minAgeDays,
        agingPage: 1,
        isRefreshing: true,
        clearError: true,
      ),
    );
    await _reloadAgingRemnants(emit);
  }

  Future<void> _onAgingPageChanged(
    OwnerCommandCenterAgingPageChanged event,
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    emit(
      state.copyWith(
        agingPage: event.page,
        isRefreshing: true,
        clearError: true,
      ),
    );
    await _reloadAgingRemnants(emit);
  }

  Future<void> _onAtRiskPageChanged(
    OwnerCommandCenterAtRiskPageChanged event,
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    emit(
      state.copyWith(
        atRiskPage: event.page,
        isRefreshing: true,
        clearError: true,
      ),
    );
    await _reloadAtRiskOrders(emit);
  }

  Future<void> _onSupplierPageChanged(
    OwnerCommandCenterSupplierPageChanged event,
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    emit(
      state.copyWith(
        supplierPage: event.page,
        isRefreshing: true,
        clearError: true,
      ),
    );
    await _reloadSupplierScorecard(emit);
  }

  Future<void> _onAuditEventTypeChanged(
    OwnerCommandCenterAuditEventTypeChanged event,
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    emit(
      state.copyWith(
        auditEventType: event.eventType,
        clearAuditEventType: event.eventType == null,
        auditPage: 1,
        isRefreshing: true,
        clearError: true,
      ),
    );
    await _reloadAuditLedger(emit);
  }

  Future<void> _onAuditPageChanged(
    OwnerCommandCenterAuditPageChanged event,
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    emit(
      state.copyWith(
        auditPage: event.page,
        isRefreshing: true,
        clearError: true,
      ),
    );
    await _reloadAuditLedger(emit);
  }

  void _onErrorCleared(
    OwnerCommandCenterErrorCleared event,
    Emitter<OwnerCommandCenterState> emit,
  ) {
    emit(state.copyWith(clearError: true));
  }

  String? get _customStart =>
      state.period == 'CUSTOM' ? state.startDate : null;
  String? get _customEnd => state.period == 'CUSTOM' ? state.endDate : null;

  Future<void> _loadAllReports(Emitter<OwnerCommandCenterState> emit) async {
    try {
      final api = _client.ownerReports;
      final futures = <Future<dynamic>>[
        api.getExecutiveDashboard(
          branchId: state.branchId,
          period: state.period,
          startDate: _customStart,
          endDate: _customEnd,
        ),
        api.getYieldAndScrap(
          branchId: state.branchId,
          period: state.period,
          startDate: _customStart,
          endDate: _customEnd,
        ),
        api.listAgingRemnants(
          branchId: state.branchId,
          minAgeDays: state.minAgeDays,
          page: PageFilterQuery(page: state.agingPage, limit: 10),
        ),
        api.getBreakageAndRemakes(
          branchId: state.branchId,
          period: state.period,
          startDate: _customStart,
          endDate: _customEnd,
        ),
        api.getLeadTimesAndSla(
          branchId: state.branchId,
          period: state.period,
          startDate: _customStart,
          endDate: _customEnd,
        ),
        api.listAtRiskOrders(
          branchId: state.branchId,
          page: PageFilterQuery(page: state.atRiskPage, limit: 10),
        ),
        api.listSupplierScorecard(
          branchId: state.branchId,
          period: state.period,
          page: PageFilterQuery(
            page: state.supplierPage,
            limit: 10,
            startDate: _customStart,
            endDate: _customEnd,
          ),
        ),
        if (state.isSupervisor)
          api.getCashflowAndAp(
            branchId: state.branchId,
            period: state.period,
            startDate: _customStart,
            endDate: _customEnd,
          ),
        if (state.isSupervisor)
          api.listAuditLedger(
            branchId: state.branchId,
            eventType: state.auditEventType,
            page: PageFilterQuery(
              page: state.auditPage,
              limit: 15,
              startDate: _customStart,
              endDate: _customEnd,
            ),
          ),
      ];

      final results = await Future.wait(futures);
      final dashEnv = results[0] as ApiEnvelope<OwnerExecutiveDashboardDto>;
      final yieldEnv = results[1] as ApiEnvelope<YieldAndScrapReportDto>;
      final agingEnv = results[2] as ApiEnvelope<List<AgingRemnantItemDto>>;
      final brkEnv = results[3] as ApiEnvelope<BreakageAndRemakesReportDto>;
      final slaEnv = results[4] as ApiEnvelope<LeadTimesAndSlaReportDto>;
      final riskEnv = results[5] as ApiEnvelope<List<AtRiskOrderDto>>;
      final supEnv = results[6] as ApiEnvelope<List<SupplierScorecardRow>>;

      ApiEnvelope<CashflowAndApReportDto>? cfEnv;
      ApiEnvelope<List<AuditLedgerEntryDto>>? auditEnv;
      if (state.isSupervisor && results.length >= 9) {
        cfEnv = results[7] as ApiEnvelope<CashflowAndApReportDto>;
        auditEnv = results[8] as ApiEnvelope<List<AuditLedgerEntryDto>>;
      }

      emit(
        state.copyWith(
          dashboard: dashEnv.data,
          yieldReport: yieldEnv.data,
          agingRemnants: agingEnv.data,
          agingMeta: agingEnv.pagination,
          breakageReport: brkEnv.data,
          slaReport: slaEnv.data,
          atRiskOrders: riskEnv.data,
          atRiskMeta: riskEnv.pagination,
          supplierScorecard: supEnv.data,
          supplierMeta: supEnv.pagination,
          cashflowReport: cfEnv?.data,
          clearCashflow: !state.isSupervisor,
          auditLedger: auditEnv?.data ?? const [],
          auditMeta: auditEnv?.pagination,
          fromCache: dashEnv.fromCache || yieldEnv.fromCache,
          isLoading: false,
          isRefreshing: false,
        ),
      );
    } catch (err) {
      _emitError(emit, err);
    }
  }

  Future<void> _reloadAgingRemnants(
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    try {
      final env = await _client.ownerReports.listAgingRemnants(
        branchId: state.branchId,
        minAgeDays: state.minAgeDays,
        page: PageFilterQuery(page: state.agingPage, limit: 10),
      );
      emit(
        state.copyWith(
          agingRemnants: env.data,
          agingMeta: env.pagination,
          fromCache: env.fromCache,
          isRefreshing: false,
        ),
      );
    } catch (err) {
      _emitError(emit, err);
    }
  }

  Future<void> _reloadAtRiskOrders(
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    try {
      final env = await _client.ownerReports.listAtRiskOrders(
        branchId: state.branchId,
        page: PageFilterQuery(page: state.atRiskPage, limit: 10),
      );
      emit(
        state.copyWith(
          atRiskOrders: env.data,
          atRiskMeta: env.pagination,
          fromCache: env.fromCache,
          isRefreshing: false,
        ),
      );
    } catch (err) {
      _emitError(emit, err);
    }
  }

  Future<void> _reloadSupplierScorecard(
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    try {
      final env = await _client.ownerReports.listSupplierScorecard(
        branchId: state.branchId,
        period: state.period,
        page: PageFilterQuery(
          page: state.supplierPage,
          limit: 10,
          startDate: _customStart,
          endDate: _customEnd,
        ),
      );
      emit(
        state.copyWith(
          supplierScorecard: env.data,
          supplierMeta: env.pagination,
          fromCache: env.fromCache,
          isRefreshing: false,
        ),
      );
    } catch (err) {
      _emitError(emit, err);
    }
  }

  Future<void> _reloadAuditLedger(
    Emitter<OwnerCommandCenterState> emit,
  ) async {
    if (!state.isSupervisor) {
      emit(state.copyWith(isRefreshing: false));
      return;
    }
    try {
      final env = await _client.ownerReports.listAuditLedger(
        branchId: state.branchId,
        eventType: state.auditEventType,
        page: PageFilterQuery(
          page: state.auditPage,
          limit: 15,
          startDate: _customStart,
          endDate: _customEnd,
        ),
      );
      emit(
        state.copyWith(
          auditLedger: env.data,
          auditMeta: env.pagination,
          fromCache: env.fromCache,
          isRefreshing: false,
        ),
      );
    } catch (err) {
      _emitError(emit, err);
    }
  }

  void _emitError(Emitter<OwnerCommandCenterState> emit, Object err) {
    final (sev, msg, _) = ApiErrorMapper.map(err);
    emit(
      state.copyWith(
        isLoading: false,
        isRefreshing: false,
        errorMessage: msg,
        errorSeverity: sev,
      ),
    );
  }
}
