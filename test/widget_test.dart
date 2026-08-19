// This is a basic Flutter widget test for Saleem Grocer app.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package.

import 'package:flutter_test/flutter_test.dart';

import 'package:groccery/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp(isOnboardingCompleted: false));

    // Verify that app renders without errors
    await tester.pumpAndSettle();
  });
}
