import 'package:flutter_test/flutter_test.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:day1connect/features/learner/learner_dashboard.dart';
import 'package:day1connect/features/role_selection/role_selection_page.dart';

void main() {
  testWidgets('selecting Learner opens the learner dashboard', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: RoleSelectionPage()),
    );

    expect(find.text('Learner'), findsOneWidget);
    expect(find.text('Mentor'), findsOneWidget);

    await tester.tap(find.text('Learner'));
    await tester.pumpAndSettle();

    expect(find.byType(LearnerDashboard), findsOneWidget);
  });
}
