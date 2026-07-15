import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';
import 'priority_engine.dart';
import 'notification_summarizer.dart';

class InsightEngine {
  final PriorityEngine _priorityEngine;
  final NotificationSummarizer _notificationSummarizer;

  InsightEngine(this._priorityEngine, this._notificationSummarizer);

  /// Analyzes context and compiles all relevant insight card entities.
  List<InsightCard> generateInsights(AnalyzedContext context) {
    final insights = <InsightCard>[];
    final now = context.currentTime;

    // 1. BATTERY ALERT (Critical when level < 20 and not charging)
    if (context.batteryLevel < 20) {
      final isCritical = !context.isCharging;
      insights.add(
        InsightCard(
          id: 'card_battery_alert',
          title: isCritical ? 'Critical Battery Alert' : 'Battery Alert',
          subtitle: isCritical
              ? 'Charge immediately to avoid system shutdown'
              : 'Battery level low',
          details: [
            'Current Battery: ${context.batteryLevel}%',
            if (isCritical)
              'Device is discharging rapidly.'
            else
              'Device is charging.',
            'Background refresh processes throttled.',
          ],
          type: InsightCardType.batteryAlert,
          priority: isCritical
              ? SmartPriority.critical
              : SmartPriority.important,
          icon: Icons.battery_alert_rounded,
          timestamp: now,
          actionLabel: isCritical ? 'Power Saver Options' : null,
        ),
      );
    }

    // 2. WEATHER ALERT (Critical/Important if storm/rain or temperature extreme)
    final condition = (context.weather['condition'] as String? ?? '')
        .toLowerCase();
    final temp = context.weather['temperature'] as double? ?? 27.0;
    if (condition.contains('storm') ||
        condition.contains('rain') ||
        temp > 38.0 ||
        temp < 5.0) {
      insights.add(
        InsightCard(
          id: 'card_weather_alert',
          title: 'Extreme Weather Alert',
          subtitle: 'Outdoor operations hazard warning',
          details: [
            'Condition: ${context.weather['condition'] ?? 'Unstable'}',
            'Temperature: ${temp.toStringAsFixed(1)}°C',
            'Recommendation: Stay indoors and secure sensitive devices.',
          ],
          type: InsightCardType.weatherAlert,
          priority: SmartPriority.critical,
          icon: Icons.thunderstorm_rounded,
          timestamp: now,
          actionLabel: 'View Full Forecast',
        ),
      );
    }

    // 3. MEETING ALERT (Important if calendar meeting starting soon)
    if (context.calendarEvents.isNotEmpty) {
      for (final event in context.calendarEvents) {
        final title = event['title'] as String? ?? 'Meeting';
        final time = event['time'] as String? ?? '';
        final duration = event['duration'] as String? ?? '';

        // Mock check: if event is upcoming (say, title matches next meeting)
        insights.add(
          InsightCard(
            id: 'card_meeting_${event['id']}',
            title: 'Upcoming Meeting: $title',
            subtitle: 'Starts today at $time',
            details: [
              'Duration: $duration',
              'Location: Virtual Conference / Workspace',
              'Savaan has prepared your files and notes.',
            ],
            type: InsightCardType.meetingAlert,
            priority: SmartPriority.important,
            icon: Icons.event_note_rounded,
            timestamp: now,
            actionLabel: 'Join Meeting',
          ),
        );
      }
    }

    // 4. DEADLINE ALERT (Important if task is due soon)
    final pendingTasks = context.tasks
        .where((t) => !(t['completed'] as bool? ?? false))
        .toList();
    if (pendingTasks.isNotEmpty) {
      insights.add(
        InsightCard(
          id: 'card_deadline_alert',
          title: 'Upcoming Project Deadlines',
          subtitle: '${pendingTasks.length} pending milestones require focus',
          details: [
            'Priority Task: "${pendingTasks.first['title'] ?? ''}"',
            'Active Environment: Savaan Core Intelligence',
            'Status: Open and waiting for repository commits.',
          ],
          type: InsightCardType.deadlineAlert,
          priority: SmartPriority.important,
          icon: Icons.alarm_rounded,
          timestamp: now,
          actionLabel: 'View Task List',
        ),
      );
    }

    // 5. ROUTINE BRIEFS (Morning Brief, Afternoon Brief, Evening Summary)
    final hour = now.hour;
    if (hour >= 6 && hour < 12) {
      insights.add(
        InsightCard(
          id: 'card_morning_brief',
          title: 'Good Morning Briefing',
          subtitle: 'Your daily context layout is prepared',
          details: [
            'Weather: ${temp.toStringAsFixed(0)}°C, ${context.weather['condition'] ?? 'Clear'}',
            'Schedule: ${context.calendarEvents.length} meetings today.',
            'Task list: ${pendingTasks.length} pending items to resolve.',
          ],
          type: InsightCardType.morningBrief,
          priority: SmartPriority.useful,
          icon: Icons.wb_twilight_rounded,
          timestamp: now,
          actionLabel: 'Start Briefing',
        ),
      );
    } else if (hour >= 12 && hour < 18) {
      insights.add(
        InsightCard(
          id: 'card_afternoon_brief',
          title: 'Afternoon Operations Update',
          subtitle: 'Reviewing progress & workspace load',
          details: [
            'Current Project: ${context.currentProjectId ?? 'Savaan Mobile'}',
            'Completed tasks: ${context.tasks.where((t) => t['completed'] as bool? ?? false).length} done.',
            'Recommended action: 5-minute stretch or break.',
          ],
          type: InsightCardType.afternoonBrief,
          priority: SmartPriority.useful,
          icon: Icons.light_mode_rounded,
          timestamp: now,
          actionLabel: 'Optimize Focus Workspace',
        ),
      );
    } else if (hour >= 18 && hour < 24) {
      final summarizedNotifs = _notificationSummarizer.summarize(
        context.notifications,
      );
      insights.add(
        InsightCard(
          id: 'card_evening_summary',
          title: 'Daily Operations Summary',
          subtitle: 'Here is what Savaan did for you today',
          details: [
            'Tasks remaining: ${pendingTasks.length} items.',
            'Notifications processed: ${context.notifications.length} notifications.',
            ...summarizedNotifs,
          ],
          type: InsightCardType.eveningSummary,
          priority: SmartPriority.useful,
          icon: Icons.nights_stay_rounded,
          timestamp: now,
          actionLabel: 'Review Archive',
        ),
      );
    }

    // 6. TRAVEL ALERT (Useful/Important based on traffic or location)
    final locationName = context.location['name'] as String? ?? 'Malibu, CA';
    insights.add(
      InsightCard(
        id: 'card_travel_alert',
        title: 'Travel & Traffic Update',
        subtitle: 'Optimal route to campus / headquarters',
        details: [
          'Current Location: $locationName',
          'Traffic Status: Moderate congestion detected.',
          'Expected transit time: 22 mins via highway.',
        ],
        type: InsightCardType.travelAlert,
        priority: SmartPriority.useful,
        icon: Icons.directions_car_rounded,
        timestamp: now,
        actionLabel: 'Start Navigation',
      ),
    );

    // Sort active insights descending by priority level using PriorityEngine
    return _priorityEngine.sortInsights(insights);
  }
}

/// Provider to access the [InsightEngine].
final insightEngineProvider = Provider<InsightEngine>((ref) {
  return InsightEngine(PriorityEngine(), NotificationSummarizer());
});
