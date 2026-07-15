import 'models.dart';

class TimelineEngine {
  /// Collates calendar events and semantic memory logs into a single chronological timeline.
  List<Map<String, dynamic>> buildTimeline(AnalyzedContext context) {
    final timeline = <Map<String, dynamic>>[];

    // 1. Add Calendar events
    for (final event in context.calendarEvents) {
      timeline.add({
        'id': 'event_${event['id']}',
        'title': event['title'] ?? 'Meeting',
        'subtitle': 'Calendar event starting at ${event['time'] ?? ''}',
        'timestamp': DateTime.parse(
          '${event['date'] ?? '2026-07-14'} ${event['time'] == '10:00 AM'
              ? '10:00:00'
              : event['time'] == '02:00 PM'
              ? '14:00:00'
              : '16:30:00'}',
        ),
        'type': 'calendar',
        'metadata': event,
      });
    }

    // 2. Add Memories
    for (final memory in context.memories) {
      final tsStr = memory['timestamp'] as String? ?? '';
      final ts = DateTime.tryParse(tsStr) ?? context.currentTime;
      timeline.add({
        'id': 'memory_${memory['id']}',
        'title': memory['caption'] ?? 'Saved Memory',
        'subtitle': memory['summary'] ?? '',
        'timestamp': ts,
        'type': 'memory',
        'metadata': memory,
      });
    }

    // Sort chronologically descending (newest first)
    timeline.sort(
      (a, b) =>
          (b['timestamp'] as DateTime).compareTo(a['timestamp'] as DateTime),
    );

    return timeline;
  }
}
