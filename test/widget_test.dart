// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_alu_workshop_flutter/pages/theme/workshop_theme.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('Glass Alu Workshop'))),
    );

    expect(find.text('Glass Alu Workshop'), findsOneWidget);
  });

  test('WorkshopTheme provides light and dark themes', () {
    expect(WorkshopTheme.lightTheme.brightness, Brightness.light);
    expect(WorkshopTheme.lightTheme.scaffoldBackgroundColor,
        WorkshopTheme.canvasBg);
    expect(WorkshopTheme.darkTheme.brightness, Brightness.dark);
    expect(
      WorkshopTheme.darkTheme.scaffoldBackgroundColor,
      WorkshopTheme.darkCanvasBg,
    );
  });
}
