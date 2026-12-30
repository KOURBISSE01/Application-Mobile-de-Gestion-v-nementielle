// Smoke test: the space-selection screen (first screen after the splash)
// renders with both entry points.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:club_attendance/core/constants/app_theme.dart';
import 'package:club_attendance/presentation/screens/auth/login_selection_screen.dart';

void main() {
  testWidgets('Space-selection screen shows both spaces',
      (WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.lightTheme,
      home: const LoginSelectionScreen(),
    ));
    // Let the entrance animations finish.
    await tester.pumpAndSettle();

    expect(find.byType(LoginSelectionScreen), findsOneWidget);
    expect(find.text('club des jeunes Motivés'), findsOneWidget);
    expect(find.text('espace RH'), findsOneWidget);
    expect(find.text('espace membre'), findsOneWidget);
  });
}
