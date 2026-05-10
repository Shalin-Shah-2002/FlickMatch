// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.


import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flickmatch/app.dart';
import 'package:flickmatch/core/theme/app_theme.dart';
import 'package:flickmatch/views/screens/login_screen.dart';
import 'package:flickmatch/views/screens/register_screen.dart';

void main() {
  testWidgets('FlickMatch app renders title', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const ProviderScope(child: FlickMatchApp()));

    expect(find.text('FlickMatch'), findsOneWidget);
  });

  testWidgets('Login screen does not scroll', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: LoginScreen(onShowRegister: () {})),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('FlickMatch'), findsOneWidget);
  });

  testWidgets('Register screen does not scroll', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SafeArea(child: RegisterScreen(onShowLogin: () {})),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('Create Account'), findsOneWidget);
  });

  test('FlickMatch app theme uses the onboarding font family', () {
    final theme = AppTheme.light();

    expect(theme.textTheme.bodyMedium?.fontFamily, 'Georgia');
  });
}
