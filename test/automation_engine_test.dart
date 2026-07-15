import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:savaan_mobile/core/intelligence/workflow_automation.dart';

void main() {
  group('Automation Engine and Notifier Unit Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test(
      'Initializes with 8 default rules (templates) and global history logs',
      () {
        final state = container.read(automationNotifierProvider);

        expect(state.rules.length, equals(8));
        expect(state.globalHistory.length, equals(2));

        final morningRule = state.rules.firstWhere(
          (r) => r.id == 'rule_morning',
        );
        expect(morningRule.name, equals('Morning Routine'));
        expect(morningRule.isTemplate, isTrue);
        expect(morningRule.isActive, isTrue);
        expect(morningRule.trigger, equals('Time is 07:00 AM'));
        expect(morningRule.actions, contains('Fetch Daily Brief'));
      },
    );

    test('Toggles rule active status correctly', () {
      final notifier = container.read(automationNotifierProvider.notifier);

      // Verify rule_morning starts active
      expect(
        container
            .read(automationNotifierProvider)
            .rules
            .firstWhere((r) => r.id == 'rule_morning')
            .isActive,
        isTrue,
      );

      // Toggle it to inactive
      notifier.toggleRule('rule_morning');
      expect(
        container
            .read(automationNotifierProvider)
            .rules
            .firstWhere((r) => r.id == 'rule_morning')
            .isActive,
        isFalse,
      );

      // Toggle it back to active
      notifier.toggleRule('rule_morning');
      expect(
        container
            .read(automationNotifierProvider)
            .rules
            .firstWhere((r) => r.id == 'rule_morning')
            .isActive,
        isTrue,
      );
    });

    test(
      'Triggering a rule manually creates local and global history log entries',
      () {
        final notifier = container.read(automationNotifierProvider.notifier);

        // Initial checks
        final initialGlobalHistoryCount = container
            .read(automationNotifierProvider)
            .globalHistory
            .length;
        final morningRule = container
            .read(automationNotifierProvider)
            .rules
            .firstWhere((r) => r.id == 'rule_morning');
        expect(morningRule.history.length, equals(0));

        // Trigger rule manually
        notifier.triggerRuleManually('rule_morning');

        final updatedState = container.read(automationNotifierProvider);
        final updatedMorningRule = updatedState.rules.firstWhere(
          (r) => r.id == 'rule_morning',
        );

        // Local history of rule updated
        expect(updatedMorningRule.history.length, equals(1));
        expect(updatedMorningRule.history.first.status, equals('Success'));
        expect(
          updatedMorningRule.history.first.logMessage,
          contains('Manual run of "Morning Routine" triggered'),
        );

        // Global history updated
        expect(
          updatedState.globalHistory.length,
          equals(initialGlobalHistoryCount + 1),
        );
        expect(updatedState.globalHistory.first.status, equals('Success'));
      },
    );

    test('Adds a custom automation rule successfully', () {
      final notifier = container.read(automationNotifierProvider.notifier);

      final initialRulesCount = container
          .read(automationNotifierProvider)
          .rules
          .length;

      notifier.addCustomRule(
        name: 'Gym Beats Focus',
        description: 'Enables workout profile inside the fitness club.',
        trigger: 'Enter location Gym',
        conditions: ['Time is between 6 PM and 8 PM'],
        actions: ['Launch Health app', 'Play Gym Beats playlist'],
      );

      final updatedState = container.read(automationNotifierProvider);
      expect(updatedState.rules.length, equals(initialRulesCount + 1));

      final customRule = updatedState.rules.firstWhere(
        (r) => r.name == 'Gym Beats Focus',
      );
      expect(customRule.isTemplate, isFalse);
      expect(customRule.isActive, isTrue);
      expect(customRule.trigger, equals('Enter location Gym'));
      expect(customRule.conditions, contains('Time is between 6 PM and 8 PM'));
      expect(customRule.actions, contains('Launch Health app'));
    });

    test('Deletes a rule successfully', () {
      final notifier = container.read(automationNotifierProvider.notifier);

      // Verify it exists first
      expect(
        container
            .read(automationNotifierProvider)
            .rules
            .any((r) => r.id == 'rule_study'),
        isTrue,
      );

      notifier.deleteRule('rule_study');

      expect(
        container
            .read(automationNotifierProvider)
            .rules
            .any((r) => r.id == 'rule_study'),
        isFalse,
      );
    });
  });
}
