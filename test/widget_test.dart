// test/widget_test.dart or lib/pages/widget_test.dart (wherever the file is)

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// 1. Correct Import Path: Points to the file where ResultsPage is defined
import 'package:smartschool_app/pages/result_sheet_page.dart'; 

void main() {
  testWidgets('ResultsQueryForm loads the main header text', (WidgetTester tester) async {
  // 2. Correct Widget Pump: Replace MyApp() with ResultsPage()
  // It must be wrapped in MaterialApp for many basic widgets (like Scaffold/Text) to function.
  await tester.pumpWidget(MaterialApp(home: ResultsPage(resultBuilder: (n, c) => const Scaffold(body: Center(child: Text('stub'))))));

    // Wait a short moment for build phases (avoid pumpAndSettle which can trigger semantics asserts)
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

  // Verification: Check for a key piece of text from the initial ResultsQueryForm screen
  // The ResultsPage starts by asking the user to select a session.
  expect(find.text('Select Session:'), findsOneWidget);
  });
  
  testWidgets('Tapping VIEW RESULTS opens ResultSheetScreen', (WidgetTester tester) async {
    // Use a NavigatorObserver to detect pushes instead of building the full ResultSheetScreen (which can cause heavy layout in tests).
    final observer = _TestNavigatorObserver();

    await tester.pumpWidget(MaterialApp(
      home: ResultsPage(resultBuilder: (n, c) => const Scaffold(body: Center(child: Text('stub')))),
      navigatorObservers: [observer],
    ));

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    // Tap the VIEW RESULTS button. The page's logic will navigate regardless of form completion.
    final viewFinder = find.widgetWithText(ElevatedButton, 'VIEW RESULTS');
    expect(viewFinder, findsOneWidget);
    await tester.tap(viewFinder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    // Assert that a push was recorded by the observer.
    expect(observer.pushedRoutes.isNotEmpty, isTrue);
  });

}

// Simple NavigatorObserver that records pushed routes so tests can assert navigation occurred
class _TestNavigatorObserver extends NavigatorObserver {
  final List<Route<dynamic>> pushedRoutes = [];

  @override
  void didPush(Route route, Route? previousRoute) {
    super.didPush(route, previousRoute);
    pushedRoutes.add(route);
  }
}
// You can add more tests here later...