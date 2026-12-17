import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glass_alu_workshop_flutter/theme/app_theme.dart';

void main() {
  testWidgets(
    'Generic DropdownButtonFormField uses 14px regular typography for value and menu items',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 280,
                child: DropdownButtonFormField<String>(
                  initialValue: 'OPT_A',
                  items: const [
                    DropdownMenuItem(
                      value: 'OPT_A',
                      child: Text('Option A'),
                    ),
                    DropdownMenuItem(
                      value: 'OPT_B',
                      child: Text('Option B'),
                    ),
                  ],
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
        ),
      );

      // Selected item renders with body-scaled 14px regular style, not 22px heading.
      final selectedRichText = tester.widget<RichText>(
        find.descendant(
          of: find.byType(DropdownButtonFormField<String>),
          matching: find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText() == 'Option A',
          ),
        ).first,
      );
      expect(selectedRichText.text.style?.fontSize, 14.0);
      expect(selectedRichText.text.style?.fontWeight, FontWeight.w400);

      // Open the dropdown popup and verify menu items inherit the same style.
      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();

      final menuItemB = tester.widget<RichText>(
        find
            .byWidgetPredicate(
              (w) => w is RichText && w.text.toPlainText() == 'Option B',
            )
            .last,
      );
      expect(menuItemB.text.style?.fontSize, 14.0);
      expect(menuItemB.text.style?.fontWeight, FontWeight.w400);
    },
  );
}
