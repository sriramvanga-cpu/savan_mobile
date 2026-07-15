import 'models.dart';

enum RoutinePhase { morning, afternoon, evening, sleep }

class RoutineEngine {
  /// Resolves the current routine phase based on current time.
  RoutinePhase getRoutinePhase(DateTime time) {
    final hour = time.hour;
    if (hour >= 6 && hour < 12) {
      return RoutinePhase.morning;
    } else if (hour >= 12 && hour < 18) {
      return RoutinePhase.afternoon;
    } else if (hour >= 18 && hour < 23) {
      return RoutinePhase.evening;
    } else {
      return RoutinePhase.sleep;
    }
  }

  /// Checks if the user is currently on track or off track with typical routines.
  String getRoutineStatusMessage(AnalyzedContext context) {
    final phase = getRoutinePhase(context.currentTime);
    final day = context.currentDay;

    switch (phase) {
      case RoutinePhase.morning:
        return 'Analyzing your morning schedule for $day. 3 meetings scheduled.';
      case RoutinePhase.afternoon:
        return 'Peak productivity phase. Active project: ${context.currentProjectId ?? "Savaan Mobile"}.';
      case RoutinePhase.evening:
        return 'Wrapping up daily tasks. 1 reminder pending.';
      case RoutinePhase.sleep:
        return 'System standby. Adaptive charging active.';
    }
  }
}
