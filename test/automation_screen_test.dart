import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:savaan_mobile/features/automation/presentation/screens/automation_screen.dart';

void main() {
  testWidgets(
    'AutomationScreen renders all tabs and opens custom builder dialog',
    (WidgetTester tester) async {
      // Pump widget tree
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: AutomationScreen())),
      );

      // Initial load settle
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Verify Title and Tabs
      expect(find.text('Automation Engine'), findsOneWidget);
      expect(find.text('Routines'), findsOneWidget);
      expect(find.text('Templates'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);

      // Verify Default Routines are listed (e.g. Morning Routine)
      expect(find.text('Morning Routine'), findsOneWidget);
      expect(find.text('Meeting Routine'), findsOneWidget);

      // Switch to Templates tab
      await tester.tap(find.text('Templates'));
      await tester.pumpAndSettle();

      // Verify templates are listed
      expect(find.text('Gym Routine'), findsOneWidget);
      expect(find.text('Driving Routine'), findsOneWidget);

      // Switch back to Routines and click Custom Rule FAB
      await tester.tap(find.text('Routines'));
      await tester.pumpAndSettle();

      final customRuleFab = find.text('Custom Rule');
      expect(customRuleFab, findsOneWidget);

      await tester.tap(customRuleFab);
      await tester.pumpAndSettle();

      // Verify Custom Rule builder dialog opens
      expect(find.text('Custom Automation'), findsOneWidget);
      expect(find.text('Name'), findsOneWidget);
      expect(find.text('Description'), findsOneWidget);
      expect(find.text('Trigger'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    },
  );
}
