import 'models.dart';

class PriorityEngine {
  /// Assigns a [SmartPriority] to a suggestion based on the active [AnalyzedContext].
  SmartPriority determineSuggestionPriority(
    String text,
    String category,
    AnalyzedContext context,
  ) {
    final cleanText = text.toLowerCase();

    // 1. Critical cases (Low Battery warning, Extreme Weather, Emergency safety alerts)
    if (category == 'DEVICE' &&
        context.batteryLevel < 15 &&
        !context.isCharging) {
      return SmartPriority.critical;
    }
    if (category == 'SYSTEM' && context.networkStatus == 'none') {
      return SmartPriority.critical;
    }

    // 2. Important cases (Calendar meetings starting soon, assignment deadlines, low battery > 15)
    if (cleanText.contains('meeting') || cleanText.contains('calendar')) {
      // Check if there is an event soon
      for (final event in context.calendarEvents) {
        final timeStr = (event['time'] as String).toLowerCase();
        if (timeStr.contains('am') || timeStr.contains('pm')) {
          // Simplistic mock time parsing check: if calendar event title matches context
          return SmartPriority.important;
        }
      }
    }
    if (cleanText.contains('charge') &&
        context.batteryLevel < 35 &&
        !context.isCharging) {
      return SmartPriority.important;
    }
    if (cleanText.contains('assignment') ||
        cleanText.contains('deadline') ||
        cleanText.contains('task')) {
      return SmartPriority.important;
    }

    // 3. Useful cases (Normal reminders, productivity reminders, wellness)
    if (cleanText.contains('water') ||
        cleanText.contains('walk') ||
        cleanText.contains('backup')) {
      return SmartPriority.useful;
    }
    if (category == 'COMMUNICATION' || category == 'WORK') {
      return SmartPriority.useful;
    }

    return SmartPriority.useful;
  }

  /// Sorts a list of [SuggestionItem]s descending by priority level.
  List<SuggestionItem> sortSuggestions(List<SuggestionItem> items) {
    final sorted = List<SuggestionItem>.from(items);
    sorted.sort((a, b) => a.priority.index.compareTo(b.priority.index));
    return sorted;
  }

  /// Sorts a list of [InsightCard]s descending by priority level.
  List<InsightCard> sortInsights(List<InsightCard> items) {
    final sorted = List<InsightCard>.from(items);
    sorted.sort((a, b) => a.priority.index.compareTo(b.priority.index));
    return sorted;
  }
}
