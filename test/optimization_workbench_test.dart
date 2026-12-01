import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_alu_api_client/glass_alu_api_client.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/view/optimization_page.dart';
import 'package:glass_alu_workshop_flutter/theme/app_theme.dart';

class _FakeCuttingShopfloorApiService implements CuttingShopfloorApiService {
  _FakeCuttingShopfloorApiService({
    required this.jobDetail,
    this.optimizeResponse,
  });

  final CuttingJobDetailDto jobDetail;
  final OptimizeJobResponse? optimizeResponse;
  int optimizeCallCount = 0;

  @override
  Future<ApiEnvelope<CuttingJobDetailDto>> getCuttingJobById(
    String jobId,
  ) async {
    return ApiEnvelope<CuttingJobDetailDto>(
      success: true,
      data: jobDetail,
      message: 'ok',
    );
  }

  @override
  Future<ApiEnvelope<OptimizeJobResponse>> optimizeCuttingJob(
    String jobId,
    OptimizeJobRequest request,
  ) async {
    optimizeCallCount++;
    return ApiEnvelope<OptimizeJobResponse>(
      success: true,
      data: optimizeResponse ??
          OptimizeJobResponse(
            jobId: jobId,
            branchId: 'b1',
            elapsedMs: 42,
            generationsExecuted: 120,
            totalSheetCost: 150.0,
            overallUtilizationPct: 88.0,
            totalReusableAreaM2: 0.9,
            unplacedPartIds: const [],
            layouts: jobDetail.layouts,
          ),
      message: 'ok',
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

SheetPlanDto _makeSheetDto({
  required int seq,
  required String sku,
  required double widthMm,
  required double heightMm,
  required double utilPct,
  required List<Map<String, dynamic>> parts,
  List<Map<String, dynamic>> cutLines = const [],
  String gcode = '',
}) {
  final raw = <String, dynamic>{
    'sequence_num': seq,
    'stock_item_id': 'stock-$seq',
    'sheet_sku': sku,
    'is_remnant': false,
    'raw_width_mm': widthMm,
    'raw_height_mm': heightMm,
    'raw_width_units': (widthMm * 100).round(),
    'raw_height_units': (heightMm * 100).round(),
    'utilization_pct': utilPct,
    'sheet_cost': 120.0,
    'placed_parts': parts,
    'cut_lines': cutLines,
    'reusable_offcuts': const [],
    'guillotine_tree_json': const {'strips': []},
    'cnc_gcode': gcode,
    'svg_diagram': '',
  };
  return SheetPlanDto.fromJson(raw);
}

Widget _wrapWithApp({
  required Size size,
  Locale locale = const Locale('en'),
  String? jobId,
  CuttingShopfloorApiService? cuttingApi,
}) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: OptimizationPage(
        jobId: jobId,
        cuttingApi: cuttingApi,
      ),
    ),
  );
}

void main() {
  group('OptimizationPage (Screen 3.2) Responsive & Localization', () {
    testWidgets('renders Desktop (1440x900) with docked inspector and panes',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapWithApp(size: const Size(1440, 900)));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('2D Vitreous Workbench'), findsOneWidget);
      expect(find.text('PANE_A1 (1180×1480)'), findsOneWidget);
      expect(find.text('PANE_A2 (1180×1480)'), findsOneWidget);
      expect(find.text('PANE_B1 (1180×1480)'), findsOneWidget);
      expect(find.text('PANE_B2 (1180×1480)'), findsOneWidget);
      expect(find.text('REUSABLE STOCK OFF-CUT'), findsOneWidget);
      expect(find.text('INSPECTOR TELEMETRY'), findsOneWidget);
      expect(find.text('Feed Rate'), findsOneWidget);
    });

    testWidgets('renders Tablet Landscape (1024x768) without overflow',
        (tester) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapWithApp(size: const Size(1024, 768)));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('INSPECTOR TELEMETRY'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders Tablet Narrow (768x1024) with collapsed inspector tab',
        (tester) async {
      tester.view.physicalSize = const Size(768, 1024);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapWithApp(size: const Size(768, 1024)));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('SOLVER PARAMETERS'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders Phone (390x844) without overflow', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapWithApp(size: const Size(390, 844)));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('2D Vitreous Workbench'), findsOneWidget);
      expect(find.text('SOLVER PARAMETERS'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders Amharic (am_ET) localization', (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _wrapWithApp(
          size: const Size(1440, 900),
          locale: const Locale('am'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('2D ቪትሪየስ ዎርክቤንች'), findsOneWidget);
      expect(find.text('ማመቻቸትን አሂድ'), findsOneWidget);
    });

    testWidgets('switches inspector tabs and triggers AppSnack on optimize',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapWithApp(size: const Size(1440, 900)));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.tap(find.text('Cut Tree'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('STAGE 1: Primary Rip Cut'), findsOneWidget);

      await tester.tap(find.text('Solver'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Target Volume Reduction (%)'), findsOneWidget);

      await tester.tap(find.text('Run Optimization'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('BRKGA 2D Guillotine solver running...'), findsOneWidget);

      // Let solver timer complete cleanly
      await tester.pump(const Duration(milliseconds: 900));
      expect(
        find.text('Optimization converged at 2,000 iterations (97.2% yield).'),
        findsOneWidget,
      );
    });

    testWidgets('measure tool places caliper points and shaded mode works',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_wrapWithApp(size: const Size(1440, 900)));
      await tester.pump(const Duration(milliseconds: 100));

      // Switch to Shaded mode
      await tester.tap(find.text('Shaded'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);

      // Initially no Caliper Measure card is shown when there is no measurement
      expect(find.text('ΔL: 0.0 mm'), findsNothing);

      // Arm Measure tool, then tap inside PANE_A1 area to place first caliper point (ΔL: 0.0 mm)
      await tester.tap(find.byIcon(Icons.straighten).first);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(
        find.text('PANE_A1 (1180×1480)'),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('ΔL: 0.0 mm'), findsOneWidget);

      await tester.tap(
        find.text('PANE_B2 (1180×1480)'),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('ΔL: 0.0 mm'), findsNothing);

      // Esc clears measurement and hides the Caliper Measure card
      await tester.tap(find.text('Esc'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('CALIPER MEASURE'), findsNothing);
    });

    testWidgets(
        'COMPLETED job fetches GET /api/jobs/{id}, disables optimize, and switches sheets',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final sheet1 = _makeSheetDto(
        seq: 1,
        sku: 'JUMBO-6MM',
        widthMm: 3210,
        heightMm: 2250,
        utilPct: 82.5,
        parts: [
          {
            'part_id': 'PART-101',
            'x': 0,
            'y': 0,
            'width': 120000,
            'height': 100000,
            'rotated': false,
            'stage1_strip_idx': 0,
            'stage2_block_idx': 0,
          },
        ],
        cutLines: [
          {
            'stage': 'Stage1VerticalRip',
            'x1': 120000,
            'y1': 0,
            'x2': 120000,
            'y2': 225000,
          },
          {
            'stage': 'Stage2HorizontalCrosscut',
            'x1': 0,
            'y1': 100000,
            'x2': 120000,
            'y2': 100000,
          },
        ],
        gcode: 'N10 G00 X0.0 Y0.0\nN20 G01 X1200.0 Y0.0 F42500\nN30 G01 X1200.0 Y1000.0',
      );
      final sheet2 = _makeSheetDto(
        seq: 2,
        sku: 'REM-6MM',
        widthMm: 1600,
        heightMm: 1200,
        utilPct: 64.0,
        parts: [
          {
            'part_id': 'PART-201',
            'x': 0,
            'y': 0,
            'width': 80000,
            'height': 60000,
            'rotated': false,
            'stage1_strip_idx': 0,
            'stage2_block_idx': 0,
          },
        ],
      );

      final api = _FakeCuttingShopfloorApiService(
        jobDetail: CuttingJobDetailDto(
          id: 'job-completed-1',
          jobNumber: 'CJ-100',
          materialId: 'mat-1',
          branchId: 'br-1',
          status: 'COMPLETED',
          priority: 50,
          totalSheetCost: 240.0,
          totalReusableAreaM2: 0.5,
          overallUtilizationPct: 75.0,
          layouts: [sheet1, sheet2],
          createdAt: '2026-01-01T00:00:00Z',
        ),
      );

      await tester.pumpWidget(
        _wrapWithApp(
          size: const Size(1440, 900),
          jobId: 'job-completed-1',
          cuttingApi: api,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('SYNCHRONIZING 2D WORKBENCH'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('COMPLETED'), findsOneWidget);
      expect(find.text('CJ-100'), findsOneWidget);
      expect(find.text('SHEET: JUMBO-6MM (3210 × 2250 mm)'), findsOneWidget);
      expect(find.text('SHEET: REM-6MM (1600 × 1200 mm)'), findsOneWidget);
      expect(find.text('Yield: 82.50%'), findsOneWidget);
      expect(find.text('Cuts: 2'), findsOneWidget);
      expect(find.text('PART-101'), findsOneWidget);

      // Trying to tap Run Optimization does not trigger POST /optimize
      await tester.tap(find.text('Run Optimization'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(api.optimizeCallCount, 0);

      // Switch to Sheet #2
      await tester.tap(find.text('SHEET: REM-6MM (1600 × 1200 mm)'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('PART-201'), findsOneWidget);
      expect(find.text('PART-101'), findsNothing);

      // Switch back to Sheet #1 and test G-Code + Cut Tree stage click
      await tester.tap(find.text('SHEET: JUMBO-6MM (3210 × 2250 mm)'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('LINE 1 / 3'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.skip_next).first);
      await tester.pump();
      expect(find.text('LINE 2 / 3'), findsOneWidget);

      // Tap PART-101 to show floating Part Inspection Card (wait > kDoubleTapTimeout)
      await tester.tap(find.text('PART-101'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('STRIP #1 → BLK #1'), findsOneWidget);

      // Switch to Cut Tree and verify HTML-drafted stage cards + Stage click
      await tester.tap(find.text('Cut Tree'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('STAGE 1: Primary Rip Cut'), findsOneWidget);
      await tester.tap(find.text('STAGE 1: Primary Rip Cut'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('ACTIVE CUT'), findsOneWidget);
    });

    testWidgets('DRAFT job calls POST /api/jobs/{id}/optimize on Run Optimization',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final optSheet = _makeSheetDto(
        seq: 1,
        sku: 'OPT-SHEET',
        widthMm: 2440,
        heightMm: 1220,
        utilPct: 91.2,
        parts: [
          {
            'part_id': 'OPT-PART-1',
            'x': 0,
            'y': 0,
            'width': 100000,
            'height': 80000,
            'rotated': false,
            'stage1_strip_idx': 0,
            'stage2_block_idx': 0,
          },
        ],
      );

      final api = _FakeCuttingShopfloorApiService(
        jobDetail: const CuttingJobDetailDto(
          id: 'job-draft-1',
          jobNumber: 'CJ-101',
          materialId: 'mat-1',
          branchId: 'br-1',
          status: 'DRAFT',
          priority: 50,
          totalSheetCost: 0.0,
          totalReusableAreaM2: 0.0,
          overallUtilizationPct: 0.0,
          layouts: [],
          createdAt: '2026-01-01T00:00:00Z',
        ),
        optimizeResponse: OptimizeJobResponse(
          jobId: 'job-draft-1',
          branchId: 'br-1',
          elapsedMs: 35,
          generationsExecuted: 100,
          totalSheetCost: 120.0,
          overallUtilizationPct: 91.2,
          totalReusableAreaM2: 0.3,
          unplacedPartIds: const [],
          layouts: [optSheet],
        ),
      );

      await tester.pumpWidget(
        _wrapWithApp(
          size: const Size(1440, 900),
          jobId: 'job-draft-1',
          cuttingApi: api,
        ),
      );
      await tester.pump(const Duration(milliseconds: 900));

      await tester.tap(find.text('Run Optimization'));
      await tester.pump(const Duration(milliseconds: 900));

      expect(api.optimizeCallCount, 1);
      expect(find.text('SHEET: OPT-SHEET (2440 × 1220 mm)'), findsOneWidget);
      expect(find.text('OPT-PART-1'), findsOneWidget);
    });
  });
}
