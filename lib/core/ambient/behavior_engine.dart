import 'models.dart';

class BehaviorEngine {
  /// Analyzes the user's habits and recommends adjustments to the AI agent's behavior.
  Map<String, dynamic> analyzeBehaviorHabits(AnalyzedContext context) {
    final habits = <String, dynamic>{};
    final now = context.currentTime;

    // 1. Silent mode habit (late night)
    habits['prefersSilentNotifications'] = now.hour >= 22 || now.hour < 7;

    // 2. Low energy mode constraint
    habits['optimizeAnimations'] =
        context.batteryLevel < 20 && !context.isCharging;

    // 3. Connectivity behavior adjustments
    habits['offlineSyncQueued'] = context.networkStatus == 'none';

    // 4. Focus session habit
    final isWorkingHours = now.hour >= 9 && now.hour <= 17 && now.weekday <= 5;
    habits['isFocusWindow'] =
        isWorkingHours && context.currentProjectId != null;

    // 5. Wellness recommendations
    habits['needsHydrationReminder'] = now.hour % 2 == 0;

    return habits;
  }
}
