import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_frontend/features/auth/presentation/screens/login_screen.dart';

void main() {
  testWidgets('LoginScreen renders email form by default and switches to phone form', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: LoginScreen(),
        ),
      ),
    );

    // 1. Verify default Email tab rendering
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Log In'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);

    // 2. Switch to Phone tab
    await tester.tap(find.text('Phone'));
    await tester.pumpAndSettle();

    // 3. Verify Phone tab rendering
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Send Verification Code'), findsOneWidget);
  });
}
