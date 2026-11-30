import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/pages/job_optimization/view/optimization_page.dart';
import 'package:glass_alu_workshop_flutter/theme/app_theme.dart';

Widget _wrapWithApp({
  required Size size,
  Locale locale = const Locale('en'),
}) {
  return MediaQuery(
    data: MediaQueryData(size: size),
    child: MaterialApp(
      theme: AppTheme.dark(),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const OptimizationPage(),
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

      // Clear measure with Esc button, then tap inside PANE_A1 area to place point
      await tester.tap(find.text('Esc'));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('ΔL: 0.0 mm'), findsOneWidget);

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
    });
  });
}
