import 'package:flutter_test/flutter_test.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:day1connect/features/home/home_page.dart';
import 'package:day1connect/features/auth/login_page.dart';
import 'package:day1connect/features/auth/register_page.dart';

void main() {
  testWidgets('basic widget smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());

    expect(find.byType(SizedBox), findsOneWidget);
  });

  testWidgets('Find your mentor opens sign in', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    await tester.tap(find.text('Find your mentor').first);
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
  });

  testWidgets('Become a mentor opens registration', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    final mentorButton = find.text('Become a mentor');
    await tester.ensureVisible(mentorButton);
    await tester.pumpAndSettle();
    await tester.tap(mentorButton);
    await tester.pumpAndSettle();

    expect(find.byType(RegisterPage), findsOneWidget);
  });

  testWidgets('mobile navigation scrolls to the requested section', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: HomePage()));

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How it works'));
    await tester.pumpAndSettle();

    expect(
      find.text('Good guidance starts with a conversation.'),
      findsOneWidget,
    );
  });

  testWidgets('homepage fits a narrow mobile viewport', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: HomePage()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
