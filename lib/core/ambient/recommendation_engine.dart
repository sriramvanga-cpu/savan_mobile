import 'models.dart';

class RecommendationEngine {
  /// Resolves personalized task, repository, or music recommendations.
  List<Map<String, dynamic>> getRecommendations(AnalyzedContext context) {
    final recommendations = <Map<String, dynamic>>[];
    final now = context.currentTime;

    // 1. Project recommendations
    if (context.currentProjectId != null) {
      recommendations.add({
        'type': 'project',
        'title': 'Resume Phase 3.5 development',
        'subtitle': 'Build Ambient Intelligence Engine modules',
        'actionRoute': '/dashboard',
        'importance': 0.9,
      });
    }

    // 2. Focus Music recommendations
    final hour = now.hour;
    if (hour >= 9 && hour <= 17) {
      recommendations.add({
        'type': 'music',
        'title': 'Hans Zimmer: Interstellar OST',
        'subtitle': 'Recommended playlist for deep work focus',
        'actionRoute': '/music',
        'importance': 0.7,
      });
    } else {
      recommendations.add({
        'type': 'music',
        'title': 'Chill Lofi Beats',
        'subtitle': 'Relaxing soundtrack for winding down',
        'actionRoute': '/music',
        'importance': 0.6,
      });
    }

    // 3. Task Recommendations
    final pendingTasks = context.tasks
        .where((t) => !(t['completed'] as bool? ?? false))
        .toList();
    if (pendingTasks.isNotEmpty) {
      recommendations.add({
        'type': 'task',
        'title': 'Execute Task: ${pendingTasks.first['title']}',
        'subtitle': 'Finish this task to hit today\'s daily targets',
        'actionRoute': '/tasks',
        'importance': 0.8,
      });
    }

    return recommendations;
  }
}
