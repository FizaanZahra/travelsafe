import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_application_1/app/app.dart';
import 'package:flutter_application_1/core/services/services.dart';

void main() {
  setUp(() {
    initializeBackend(useFirebase: false);
  });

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

    // Valid input logs in with the demo backend and opens the dashboard.
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'aarohi@example.com');
    await tester.enterText(fields.at(1), 'demo1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Hello, Aarohi'), findsOneWidget);
    expect(find.text('Emergency SOS'), findsOneWidget);
  });

  testWidgets('Guardian setup shows and adds guardians', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TravelSafeApp());
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Test User');
    await tester.enterText(fields.at(1), 'test@example.com');
    await tester.enterText(fields.at(2), '+91 90000 12345');
    await tester.enterText(fields.at(3), 'secret123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Choose your trusted guardians'), findsOneWidget);

    await tester.tap(find.text('Add Guardian'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'Sunita');
    await tester.enterText(find.byType(TextField).at(1), '+91 98765 11111');
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    expect(find.text('Sunita'), findsOneWidget);
  });
}
