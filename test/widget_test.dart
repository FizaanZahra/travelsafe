import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/app/app.dart';

void main() {
  testWidgets('Splash page opens the login page', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TravelSafeApp());

    expect(find.text('TravelSafe'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('Login validates input and opens the home dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TravelSafeApp());
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // Empty fields show errors.
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();
    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    // Valid input logs in with the mock service and opens the dashboard.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'aarohi@example.com');
    await tester.enterText(fields.at(1), 'demo1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Aarohi'), findsOneWidget);
    expect(find.text('Emergency SOS'), findsOneWidget);
  });
}
