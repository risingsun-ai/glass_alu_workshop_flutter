import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/auth_bloc.dart';
import 'package:glass_alu_workshop_flutter/core/cubits/branch_context_cubit.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/inventory/widgets/vitreous_kpi_grid.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/bloc/owner_command_center_bloc.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/bloc/owner_command_center_event.dart';
import 'package:glass_alu_workshop_flutter/pages/reports/view/owner_command_center_page.dart';
import 'package:glass_alu_workshop_flutter/theme/app_theme.dart';
import 'package:glass_alu_workshop_flutter/widgets/workbench_loading_view.dart';

class _FakeOwnerReportsApiService implements OwnerReportsApiService {
  int executiveCalls = 0;
  int cashflowCalls = 0;
  int auditCalls = 0;
  int agingMinAgeDays = 30;
  String? lastAuditEventType;
  Completer<void>? executiveGate;

  static const _meta = {
    'page': 1,
    'limit': 10,
    'total': 1,
    'totalPages': 1,
    'hasNextPage': false,
    'hasPrevPage': false,
  };

  @override
  Future<ApiEnvelope<OwnerExecutiveDashboardDto>> getExecutiveDashboard({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    executiveCalls++;
    if (executiveGate != null && !executiveGate!.isCompleted) {
      await executiveGate!.future;
    }
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      data: OwnerExecutiveDashboardDto(
        period: 'MONTHLY',
        windowStart: '2026-11-01',
        windowEnd: '2026-11-30',
        netRevenue: KpiComparisonMetric(
          currentValue: 120000,
          previousValue: 100000,
          deltaPct: 20,
        ),
        grossProfit: KpiComparisonMetric(
          currentValue: 45000,
          previousValue: 38000,
          deltaPct: 18.4,
        ),
        grossMarginPct: 37.5,
        netCashFlow: KpiComparisonMetric(
          currentValue: 28000,
          previousValue: 21000,
          deltaPct: 33.3,
        ),
        cashInflows: 80000,
        cashOutflows: 52000,
        avgCuttingYieldPct: KpiComparisonMetric(
          currentValue: 86.4,
          previousValue: 84.0,
          deltaPct: 2.9,
        ),
        breakageRatePct: KpiComparisonMetric(
          currentValue: 1.4,
          previousValue: 2.1,
          deltaPct: -33.3,
        ),
        remakeCostLoss: 650,
        onTimeDeliveryPct: 94.2,
        openWipJobs: 7,
        openArReceivables: 19500,
        openApPayables: 8400,
        liveInventoryValuation: 210000,
        lowStockAlertCount: 2,
      ),
    );
  }

  @override
  Future<ApiEnvelope<YieldAndScrapReportDto>> getYieldAndScrap({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      data: YieldAndScrapReportDto(
        period: 'MONTHLY',
        windowStart: '2026-11-01',
        windowEnd: '2026-11-30',
        totalSheetsConsumed: 42,
        totalRawAreaM2: 310.5,
        totalReusableOffcutsProducedM2: 41.2,
        totalDeadScrapAreaM2: 18.4,
        overallYieldPct: 86.4,
        totalDeadScrapCost: 920.0,
        remnantsProducedCount: 18,
        remnantsConsumedCount: 9,
        remnantReuseRatioPct: 50.0,
        byMaterial: [
          MaterialYieldScrapRow(
            materialCode: 'GL-6MM-CLR',
            materialName: '6mm Clear Float',
            category: 'GLASS',
            jobsExecuted: 14,
            sheetsConsumed: 28,
            rawAreaM2: 200,
            reusableOffcutAreaM2: 26,
            deadScrapAreaM2: 11,
            avgUtilizationPct: 87.5,
            totalSheetCost: 4800,
            estimatedDeadScrapCost: 520,
          ),
        ],
      ),
    );
  }

  @override
  Future<ApiEnvelope<List<AgingRemnantItemDto>>> listAgingRemnants({
    PageFilterQuery? page,
    String? branchId,
    String? materialId,
    int minAgeDays = 30,
  }) async {
    agingMinAgeDays = minAgeDays;
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      meta: _meta,
      data: [
        AgingRemnantItemDto(
          id: 'rem-1',
          branchCode: 'MAIN',
          materialCode: 'GL-6MM-CLR',
          skuOrQr: 'REM-0042',
          widthMm: 1200,
          heightMm: 800,
          areaM2: 0.96,
          valuationCost: 42.5,
          rackLocation: 'RACK-A2',
          ageDays: 45,
          createdAt: '2026-10-15T10:00:00Z',
        ),
      ],
    );
  }

  @override
  Future<ApiEnvelope<BreakageAndRemakesReportDto>> getBreakageAndRemakes({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      data: BreakageAndRemakesReportDto(
        period: 'MONTHLY',
        windowStart: '2026-11-01',
        windowEnd: '2026-11-30',
        totalPiecesProcessed: 500,
        totalBrokenPieces: 7,
        overallBreakageRatePct: 1.4,
        remakeJobsSpawned: 3,
        directRemakeMaterialCost: 650,
        byMaterial: [],
        byOperator: [
          BreakageByDimensionRow(
            key: 'op-1',
            label: 'Abebe K.',
            totalPieces: 250,
            brokenPieces: 2,
            breakageRatePct: 0.8,
          ),
        ],
      ),
    );
  }

  @override
  Future<ApiEnvelope<LeadTimesAndSlaReportDto>> getLeadTimesAndSla({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      data: LeadTimesAndSlaReportDto(
        period: 'MONTHLY',
        windowStart: '2026-11-01',
        windowEnd: '2026-11-30',
        avgQuoteToOrderHours: 4.5,
        avgJobQueueToReleaseHours: 2.1,
        avgFloorCutToCompleteHours: 6.3,
        avgOrderToDeliveryHours: 28.0,
        deliveredOrdersCount: 36,
        onTimeDeliveriesCount: 34,
        onTimeDeliveryPct: 94.4,
        wipDraftJobs: 2,
        wipReservedJobs: 3,
        wipReleasedJobs: 2,
        wipPendingPieces: 64,
      ),
    );
  }

  @override
  Future<ApiEnvelope<List<AtRiskOrderDto>>> listAtRiskOrders({
    PageFilterQuery? page,
    String? branchId,
  }) async {
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      meta: _meta,
      data: [
        AtRiskOrderDto(
          orderId: 'ord-1',
          orderNumber: 'SO-2026-091',
          branchCode: 'MAIN',
          customerName: 'Addis Tower Glass Co.',
          status: 'IN_PRODUCTION',
          totalAmount: 14500,
          requestedDeliveryDate: '2026-12-02',
          daysUntilDue: -2,
          isOverdue: true,
        ),
      ],
    );
  }

  @override
  Future<ApiEnvelope<CashflowAndApReportDto>> getCashflowAndAp({
    String? branchId,
    String period = 'MONTHLY',
    String? startDate,
    String? endDate,
  }) async {
    cashflowCalls++;
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      data: CashflowAndApReportDto(
        period: 'MONTHLY',
        windowStart: '2026-11-01',
        windowEnd: '2026-11-30',
        customerCashInflows: 80000,
        supplierInvoiceOutflows: 42000,
        cashAndCarryOutflows: 10000,
        totalCashOutflows: 52000,
        netOperatingCashFlow: 28000,
        totalOpenAr: 19500,
        totalOpenAp: 8400,
        apAging: [
          ApAgingBucketRow(
            supplierId: 'sup-1',
            supplierCode: 'SUP-PILK',
            supplierName: 'Pilkington Glass',
            currentNotDue: 5000,
            days1To30Overdue: 3400,
            days31To60Overdue: 0,
            days60PlusOverdue: 0,
            totalPayable: 8400,
          ),
        ],
      ),
    );
  }

  @override
  Future<ApiEnvelope<List<SupplierScorecardRow>>> listSupplierScorecard({
    PageFilterQuery? page,
    String? branchId,
    String period = 'MONTHLY',
  }) async {
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      meta: _meta,
      data: [
        SupplierScorecardRow(
          supplierId: 'sup-1',
          supplierCode: 'SUP-PILK',
          supplierName: 'Pilkington Glass',
          poCount: 6,
          grnCount: 6,
          cashAndCarryCount: 1,
          totalSpend: 38000,
          acceptedUnits: 198,
          rejectedUnits: 2,
          rejectionRatePct: 1.0,
          avgDeliveryLeadDays: 3.5,
        ),
      ],
    );
  }

  @override
  Future<ApiEnvelope<List<AuditLedgerEntryDto>>> listAuditLedger({
    PageFilterQuery? page,
    String? branchId,
    String? eventType,
    String? operatorId,
  }) async {
    auditCalls++;
    lastAuditEventType = eventType;
    return const ApiEnvelope(
      success: true,
      message: 'OK',
      meta: _meta,
      data: [
        AuditLedgerEntryDto(
          id: 'aud-1',
          branchCode: 'MAIN',
          skuOrQr: 'SHT-6MM-001',
          materialCode: 'GL-6MM-CLR',
          eventType: 'CONSUME_SHEET',
          quantityDelta: -1,
          unitCost: 120,
          totalValueDelta: -120,
          referenceDoc: 'JOB-1048',
          operatorId: 'op-1',
          createdAt: '2026-12-01T09:15:00Z',
        ),
      ],
    );
  }
}

class _FakeApiClient implements GlassAluApiClient {
  _FakeApiClient(this.fakeOwnerReports);

  final _FakeOwnerReportsApiService fakeOwnerReports;

  @override
  OwnerReportsApiService get ownerReports => fakeOwnerReports;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthBloc extends Bloc<AuthEvent, AuthState> implements AuthBloc {
  _FakeAuthBloc(super.initial);
}

class _FakeBranchContextCubit extends Cubit<BranchContextState>
    implements BranchContextCubit {
  _FakeBranchContextCubit() : super(const BranchContextState());

  @override
  Future<void> loadBranches({UserProfileDto? user}) async {}

  @override
  void selectBranch(String? branchId) {}
}

void main() {
  group('OwnerCommandCenterBloc', () {
    test('loads all 9 endpoints for supervisor and skips 2 for viewer',
        () async {
      final fakeReports = _FakeOwnerReportsApiService();
      final client = _FakeApiClient(fakeReports);

      final viewerBloc = OwnerCommandCenterBloc(client)
        ..add(const OwnerCommandCenterStarted(isSupervisor: false));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(fakeReports.executiveCalls, 1);
      expect(fakeReports.cashflowCalls, 0);
      expect(fakeReports.auditCalls, 0);
      expect(viewerBloc.state.dashboard, isNotNull);
      expect(viewerBloc.state.cashflowReport, isNull);
      await viewerBloc.close();

      final supBloc = OwnerCommandCenterBloc(client)
        ..add(const OwnerCommandCenterStarted(isSupervisor: true));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(fakeReports.executiveCalls, 2);
      expect(fakeReports.cashflowCalls, 1);
      expect(fakeReports.auditCalls, 1);
      expect(supBloc.state.cashflowReport, isNotNull);
      expect(supBloc.state.auditLedger, hasLength(1));

      supBloc.add(const OwnerCommandCenterMinAgeDaysChanged(60));
      supBloc.add(const OwnerCommandCenterAuditEventTypeChanged('GRN_RECEIPT'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(fakeReports.agingMinAgeDays, 60);
      expect(fakeReports.lastAuditEventType, 'GRN_RECEIPT');
      await supBloc.close();
    });
  });

  group('OwnerCommandCenterPage', () {
    testWidgets('renders WorkbenchLoadingView, VitreousKpiGrid, and all 5 tabs',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final fakeReports = _FakeOwnerReportsApiService()
        ..executiveGate = Completer<void>();
      final client = _FakeApiClient(fakeReports);

      const adminUser = UserProfileDto(
        id: 'u1',
        username: 'owner',
        email: 'owner@glassalu.io',
        fullName: 'Plant Owner',
        role: WorkshopRole.admin,
        roles: ['ADMIN'],
        permissions: [],
      );

      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(
              value: _FakeAuthBloc(
                const AuthAuthenticated(
                  user: adminUser,
                  primaryRole: WorkshopRole.admin,
                  permissions: [],
                ),
              ),
            ),
            BlocProvider<BranchContextCubit>.value(
              value: _FakeBranchContextCubit(),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: OwnerCommandCenterPage(client: client),
            ),
          ),
        ),
      );

      // Initially shows WorkbenchLoadingView before futures resolve.
      expect(find.byType(WorkbenchLoadingView), findsOneWidget);

      fakeReports.executiveGate!.complete();
      await tester.pumpAndSettle();

      // Tab 1: Executive Pulse with VitreousKpiGrid + Financial & Ops panels
      expect(find.byType(VitreousKpiGrid), findsOneWidget);
      expect(find.text('NET REVENUE (EX-TAX)'), findsOneWidget);
      expect(find.text('FINANCIAL & CASHFLOW PULSE'), findsOneWidget);
      expect(find.text('OPERATIONS & AT-RISK ORDERS'), findsOneWidget);

      // Tab 2: Yield & Scrap
      await tester.tap(find.text('Yield & Scrap'));
      await tester.pumpAndSettle();
      expect(find.byType(VitreousKpiGrid), findsOneWidget);
      expect(find.text('REM-0042'), findsOneWidget);

      // Tab 3: Quality & SLA
      await tester.tap(find.text('Quality & SLA'));
      await tester.pumpAndSettle();
      expect(find.byType(VitreousKpiGrid), findsOneWidget);
      expect(find.text('SO-2026-091'), findsOneWidget);

      // Tab 4: Cash & Vendors
      await tester.tap(find.text('Cash & Vendors'));
      await tester.pumpAndSettle();
      expect(find.byType(VitreousKpiGrid), findsOneWidget);
      expect(find.textContaining('SUP-PILK'), findsWidgets);

      // Tab 5: Audit Trail
      await tester.tap(find.text('Audit Trail'));
      await tester.pumpAndSettle();
      expect(find.text('SHT-6MM-001'), findsOneWidget);
    });
  });
}
