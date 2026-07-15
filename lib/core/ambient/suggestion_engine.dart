import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'models.dart';
import 'priority_engine.dart';

class SuggestionEngine {
  final PriorityEngine _priorityEngine;

  SuggestionEngine(this._priorityEngine);

  /// Generates context-aware proactive suggestions.
  List<SuggestionItem> generateSuggestions(AnalyzedContext context) {
    final suggestions = <SuggestionItem>[];

    // 1. Check Battery status
    if (context.batteryLevel < 35 && !context.isCharging) {
      final text = context.batteryLevel < 15
          ? 'Critical: Charge your phone'
          : 'Charge your phone soon';
      suggestions.add(
        SuggestionItem(
          id: 's_charge_phone',
          text: text,
          category: 'DEVICE',
          priority: _priorityEngine.determineSuggestionPriority(
            text,
            'DEVICE',
            context,
          ),
          icon: Icons.battery_charging_full_rounded,
        ),
      );
    }

    // 2. Check active projects
    final activeProj = context.currentProjectId;
    if (activeProj != null && activeProj.isNotEmpty) {
      final text = 'Continue coding on project $activeProj';
      suggestions.add(
        SuggestionItem(
          id: 's_continue_coding',
          text: text,
          category: 'PROJECT',
          priority: _priorityEngine.determineSuggestionPriority(
            text,
            'PROJECT',
            context,
          ),
          icon: Icons.code_rounded,
        ),
      );
    } else {
      // Default suggestion if no active project
      const text = 'Resume Savaan Mobile development';
      suggestions.add(
        SuggestionItem(
          id: 's_resume_savaan',
          text: text,
          category: 'PROJECT',
          priority: _priorityEngine.determineSuggestionPriority(
            text,
            'PROJECT',
            context,
          ),
          icon: Icons.developer_board_rounded,
        ),
      );
    }

    // 3. Calendar Meetings
    if (context.calendarEvents.isNotEmpty) {
      // Find meetings starting soon
      for (final event in context.calendarEvents) {
        final title = event['title'] as String;
        final time = event['time'] as String;

        final text = 'Prepare for meeting: $title at $time';
        suggestions.add(
          SuggestionItem(
            id: 's_prep_meeting_${event['id']}',
            text: text,
            category: 'WORK',
            priority: _priorityEngine.determineSuggestionPriority(
              text,
              'WORK',
              context,
            ),
            icon: Icons.group_work_rounded,
          ),
        );
      }
    }

    // 4. Tasks and Deadlines
    final pendingTasks = context.tasks
        .where((t) => !(t['completed'] as bool? ?? false))
        .toList();
    if (pendingTasks.isNotEmpty) {
      final firstTask = pendingTasks.first;
      final title = firstTask['title'] as String;
      final text = 'Complete task: $title';
      suggestions.add(
        SuggestionItem(
          id: 's_task_${firstTask['id']}',
          text: text,
          category: 'WORK',
          priority: _priorityEngine.determineSuggestionPriority(
            text,
            'WORK',
            context,
          ),
          icon: Icons.check_circle_outline_rounded,
        ),
      );
    }

    // 5. Wellness Routine (Drink water, stretch, etc.)
    final hour = context.currentTime.hour;
    if (hour >= 9 && hour <= 21) {
      // Proactively suggest wellness during active hours
      final text = hour % 3 == 0
          ? 'Stretch and take a short walk'
          : 'Drink water and stay hydrated';
      suggestions.add(
        SuggestionItem(
          id: 's_wellness_${hour % 3}',
          text: text,
          category: 'HEALTH',
          priority: SmartPriority.useful,
          icon: Icons.local_drink_rounded,
        ),
      );
    }

    // 6. Communication (Emails and notifications)
    final unreadNotifs = context.notifications;
    if (unreadNotifs.isNotEmpty) {
      final text =
          'Reply to recent notifications (${unreadNotifs.length} items)';
      suggestions.add(
        SuggestionItem(
          id: 's_reply_notifs',
          text: text,
          category: 'COMMUNICATION',
          priority: SmartPriority.useful,
          icon: Icons.reply_rounded,
        ),
      );
    }

    // 7. System tasks (Backup)
    if (context.currentTime.weekday == DateTime.sunday || hour == 22) {
      suggestions.add(
        const SuggestionItem(
          id: 's_system_backup',
          text: 'Backup system files and sync memories',
          category: 'SYSTEM',
          priority: SmartPriority.useful,
          icon: Icons.backup_rounded,
        ),
      );
    }

    // Sort suggestions using the PriorityEngine before returning
    return _priorityEngine.sortSuggestions(suggestions);
  }
}

/// Provider to access the [SuggestionEngine].
final suggestionEngineProvider = Provider<SuggestionEngine>((ref) {
  return SuggestionEngine(PriorityEngine());
});
