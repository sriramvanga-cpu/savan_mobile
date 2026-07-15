import 'package:flutter/material.dart';

// ============================================================================
// SMART PRIORITY
// ============================================================================
enum SmartPriority {
  critical, // Red glow, urgent attention needed (e.g., Battery Alert < 15%, Weather Alert)
  important, // Orange/yellow glow, high priority (e.g., Meeting Alert starting in 10m, Deadline)
  useful, // Blue/teal, ambient utility (e.g., Morning Brief, Travel Alert, drink water)
  ignore, // Hidden or minimized
}

// ============================================================================
// SUGGESTION ITEM
// ============================================================================
class SuggestionItem {
  final String id;
  final String text;
  final String category; // e.g. "HEALTH", "SYSTEM", "WORK", "COMMUNICATION"
  final SmartPriority priority;
  final IconData icon;
  final String? actionRoute;
  final Map<String, dynamic>? metadata;

  const SuggestionItem({
    required this.id,
    required this.text,
    required this.category,
    required this.priority,
    required this.icon,
    this.actionRoute,
    this.metadata,
  });

  SuggestionItem copyWith({
    String? id,
    String? text,
    String? category,
    SmartPriority? priority,
    IconData? icon,
    String? actionRoute,
    Map<String, dynamic>? metadata,
  }) {
    return SuggestionItem(
      id: id ?? this.id,
      text: text ?? this.text,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      icon: icon ?? this.icon,
      actionRoute: actionRoute ?? this.actionRoute,
      metadata: metadata ?? this.metadata,
    );
  }
}

// ============================================================================
// INSIGHT CARD TYPE
// ============================================================================
enum InsightCardType {
  morningBrief,
  afternoonBrief,
  eveningSummary,
  travelAlert,
  weatherAlert,
  meetingAlert,
  deadlineAlert,
  batteryAlert,
}

// ============================================================================
// INSIGHT CARD
// ============================================================================
class InsightCard {
  final String id;
  final String title;
  final String subtitle;
  final List<String> details;
  final InsightCardType type;
  final SmartPriority priority;
  final IconData icon;
  final DateTime timestamp;
  final String? actionLabel;
  final Map<String, dynamic>? metadata;

  const InsightCard({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.details,
    required this.type,
    required this.priority,
    required this.icon,
    required this.timestamp,
    this.actionLabel,
    this.metadata,
  });
}

// ============================================================================
// ANALYZED CONTEXT
// ============================================================================
class AnalyzedContext {
  final DateTime currentTime;
  final String currentDay;
  final Map<String, dynamic> weather;
  final Map<String, dynamic> location;
  final int batteryLevel;
  final bool isCharging;
  final String networkStatus;
  final String? currentProjectId;
  final List<Map<String, dynamic>> calendarEvents;
  final List<Map<String, dynamic>> tasks;
  final List<Map<String, dynamic>> recentConversations;
  final List<Map<String, dynamic>> notifications;
  final List<Map<String, dynamic>> memories;
  final Map<String, dynamic> deviceState;

  const AnalyzedContext({
    required this.currentTime,
    required this.currentDay,
    required this.weather,
    required this.location,
    required this.batteryLevel,
    required this.isCharging,
    required this.networkStatus,
    this.currentProjectId,
    required this.calendarEvents,
    required this.tasks,
    required this.recentConversations,
    required this.notifications,
    required this.memories,
    required this.deviceState,
  });

  factory AnalyzedContext.empty() {
    return AnalyzedContext(
      currentTime: DateTime.now(),
      currentDay: 'Monday',
      weather: {},
      location: {},
      batteryLevel: 100,
      isCharging: false,
      networkStatus: 'connected',
      calendarEvents: [],
      tasks: [],
      recentConversations: [],
      notifications: [],
      memories: [],
      deviceState: {},
    );
  }

  AnalyzedContext copyWith({
    DateTime? currentTime,
    String? currentDay,
    Map<String, dynamic>? weather,
    Map<String, dynamic>? location,
    int? batteryLevel,
    bool? isCharging,
    String? networkStatus,
    String? currentProjectId,
    List<Map<String, dynamic>>? calendarEvents,
    List<Map<String, dynamic>>? tasks,
    List<Map<String, dynamic>>? recentConversations,
    List<Map<String, dynamic>>? notifications,
    List<Map<String, dynamic>>? memories,
    Map<String, dynamic>? deviceState,
  }) {
    return AnalyzedContext(
      currentTime: currentTime ?? this.currentTime,
      currentDay: currentDay ?? this.currentDay,
      weather: weather ?? this.weather,
      location: location ?? this.location,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      isCharging: isCharging ?? this.isCharging,
      networkStatus: networkStatus ?? this.networkStatus,
      currentProjectId: currentProjectId ?? this.currentProjectId,
      calendarEvents: calendarEvents ?? this.calendarEvents,
      tasks: tasks ?? this.tasks,
      recentConversations: recentConversations ?? this.recentConversations,
      notifications: notifications ?? this.notifications,
      memories: memories ?? this.memories,
      deviceState: deviceState ?? this.deviceState,
    );
  }
}
