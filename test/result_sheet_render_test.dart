import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartschool_app/pages/result_sheet_page.dart';

void main() {
  testWidgets('ResultSheetDisplay builds without layout exceptions', (WidgetTester tester) async {
    // Provide a fixed-size parent so Expanded/Flexible can layout.
    // Render the full screen widget (it wraps the display in a scrollable
    // and constrained container) which mirrors how the app uses it.
    await tester.pumpWidget(
      MaterialApp(
        home: ResultSheetScreen(studentName: 'Test Student', className: 'SS1A'),
      ),
    );

    await tester.pumpAndSettle(const Duration(seconds: 1));

    // Basic expectations: student name appears and table header exists
    expect(find.text('Test Student'), findsOneWidget);
    expect(find.textContaining('SUBJECTS'), findsWidgets);
  });
}
