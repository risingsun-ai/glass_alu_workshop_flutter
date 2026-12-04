import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_alu_workshop_flutter/core/app_feedback.dart';
import 'package:glass_alu_workshop_flutter/l10n/gen/app_localizations.dart';
import 'package:glass_alu_workshop_flutter/theme/app_palette.dart';
import 'package:glass_alu_workshop_flutter/theme/app_theme.dart';

void main() {
  testWidgets('AppTheme.dark provides Obsidian Neon dark theme',
      (WidgetTester tester) async {
    final theme = AppTheme.dark();
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppPalette.obsidianBase);
  });

  testWidgets('AppLocalizations loads EN and AM locales and resolves feedback',
      (WidgetTester tester) async {
    for (final locale in const [Locale('en'), Locale('am')]) {
      late AppLocalizations l10n;
      late String resolvedFeedback;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              l10n = AppLocalizations.of(context);
              resolvedFeedback =
                  AppFeedback.resolve(context, AppFeedback.poApproved);
              return Scaffold(body: Text(l10n.appTitle));
            },
          ),
        ),
      );

      expect(find.text(l10n.appTitle), findsOneWidget);
      expect(resolvedFeedback, equals(l10n.fbPoApproved));
      expect(resolvedFeedback, isNot(startsWith(AppFeedback.prefix)));
    }
  });
}
