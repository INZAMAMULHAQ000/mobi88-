// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:apartment_mgmt/main.dart';

void main() {
  testWidgets('App smoke test - Dashboard loads', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ApartmentMgmtApp());

    // Wait for all animations and timers to complete
    await tester.pumpAndSettle();

    // Verify that the dashboard title is present
    expect(find.text('ZAM - Apps'), findsOneWidget);
  });
}
