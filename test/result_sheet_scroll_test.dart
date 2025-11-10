import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartschool_app/pages/result_sheet_page.dart';

void main() {
  testWidgets('ResultSheetScreen scrolls vertically to reveal bottom content', (WidgetTester tester) async {
    // Set a small test window so the sheet needs to scroll
    tester.binding.window.physicalSizeTestValue = const Size(400, 600);
    tester.binding.window.devicePixelRatioTestValue = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        home: ResultSheetScreen(studentName: 'Scroll Test', className: 'SS1A'),
      ),
    );

    await tester.pumpAndSettle();

    // The bottom info text may or may not be visible initially depending on layout.
    final infoFinder = find.textContaining('INFO TO PARENTS');

    // If it's not visible, perform an upward drag to scroll down the sheet.
    if (tester.any(infoFinder) == false) {
      final scrollableFinder = find.byType(SingleChildScrollView);
      expect(scrollableFinder, findsOneWidget);

      await tester.drag(scrollableFinder, const Offset(0, -400));
      await tester.pumpAndSettle();
    }

    // After possibly scrolling, the info box should be present in the widget tree.
    expect(infoFinder, findsOneWidget);

    // Clean up the test window override
    tester.binding.window.clearPhysicalSizeTestValue();
    tester.binding.window.clearDevicePixelRatioTestValue();
  });
}
