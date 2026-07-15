class NotificationSummarizer {
  /// Compiles a list of raw notification maps into a structured list of bullet points.
  List<String> summarize(List<Map<String, dynamic>> notifications) {
    if (notifications.isEmpty) {
      return ['No active notifications. System state normal.'];
    }

    final summaries = <String>[];

    // Group notifications by source/category or parse content
    int systemAlerts = 0;
    int communicationAlerts = 0;
    int generalAlerts = 0;

    for (final notif in notifications) {
      final title = (notif['title'] as String? ?? '').toLowerCase();
      final body = (notif['body'] as String? ?? '').toLowerCase();

      if (title.contains('failed') ||
          title.contains('error') ||
          title.contains('critical') ||
          title.contains('system') ||
          body.contains('failed') ||
          body.contains('error')) {
        systemAlerts++;
      } else if (title.contains('email') ||
          title.contains('message') ||
          title.contains('chat') ||
          title.contains('reply')) {
        communicationAlerts++;
      } else {
        generalAlerts++;
      }
    }

    // Proactively generate high-quality summary bullet points
    if (systemAlerts > 0) {
      summaries.add(
        '⚠️ $systemAlerts system alert${systemAlerts > 1 ? 's require' : ' requires'} diagnostic review.',
      );
    }
    if (communicationAlerts > 0) {
      summaries.add(
        '✉️ You have $communicationAlerts communication updates pending response.',
      );
    }
    if (generalAlerts > 0) {
      summaries.add('🔔 $generalAlerts ambient updates summarized.');
    }

    // Add specific highlights if present
    for (final notif in notifications) {
      final title = notif['title'] as String? ?? '';
      final body = notif['body'] as String? ?? '';

      if (title.contains('Calibration') ||
          title.contains('Restored') ||
          title.contains('build')) {
        summaries.add(
          '• $title: ${body.substring(0, body.length > 40 ? 40 : body.length)}...',
        );
      }
    }

    return summaries;
  }
}
