import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/mock/mock_services.dart';
import '../../../../core/ambient/ambient_engine.dart';
import '../../../../core/ambient/models.dart';

// ============================================================================
// SERVICE SINGLETON PROVIDERS
// ============================================================================

final mockWeatherServiceProvider = Provider<MockWeatherService>(
  (_) => MockWeatherService(),
);
final mockCalendarServiceProvider = Provider<MockCalendarService>(
  (_) => MockCalendarService(),
);
final mockNotificationServiceProvider = Provider<MockNotificationService>(
  (_) => MockNotificationService(),
);
final mockMemoryServiceProvider = Provider<MockMemoryService>(
  (_) => MockMemoryService(),
);
final mockTaskServiceProvider = Provider<MockTaskService>(
  (_) => MockTaskService(),
);
final mockProjectServiceProvider = Provider<MockProjectService>(
  (_) => MockProjectService(),
);
final mockDeviceServiceProvider = Provider<MockDeviceService>(
  (_) => MockDeviceService(),
);

// ============================================================================
// CLOCK PROVIDER — updates every second for live clock in the top bar
// ============================================================================

final clockProvider = StreamProvider.autoDispose<DateTime>((ref) {
  return Stream.periodic(const Duration(seconds: 1), (_) => DateTime.now());
});

// ============================================================================
// WEATHER PROVIDER — refreshes from mock service every 5 seconds
// ============================================================================

final weatherProvider = StreamProvider.autoDispose<Map<String, dynamic>>((ref) {
  final svc = ref.watch(mockWeatherServiceProvider);
  return svc.streamWeather();
});

final initialWeatherProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) async {
    final svc = ref.watch(mockWeatherServiceProvider);
    return svc.fetchWeather(34.0259, -118.7798);
  },
);

// ============================================================================
// CALENDAR EVENTS PROVIDER — mock events for today
// ============================================================================

final calendarProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) async {
    final svc = ref.watch(mockCalendarServiceProvider);
    return svc.fetchEvents();
  },
);

// ============================================================================
// NOTIFICATION SUMMARY PROVIDER
// ============================================================================

final notificationsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
      final svc = ref.watch(mockNotificationServiceProvider);
      return svc.fetchNotifications();
    });

// ============================================================================
// MEMORY TIMELINE PROVIDER
// ============================================================================

final memoriesProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) async {
    final svc = ref.watch(mockMemoryServiceProvider);
    return svc.fetchMemories();
  },
);

// ============================================================================
// TASKS PROVIDER
// ============================================================================

final tasksProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((
  ref,
) async {
  final svc = ref.watch(mockTaskServiceProvider);
  return svc.fetchTasks();
});

// ============================================================================
// PROJECTS PROVIDER — Active projects with rich mock detail
// ============================================================================

final projectsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) async {
    return [
      {
        'id': 'p1',
        'name': 'Savaan Mobile',
        'description': 'Flutter ambient AI interface',
        'progress': 0.72,
        'status': 'ACTIVE',
        'lastActivity': '2 hours ago',
        'nextAction': 'Build Phase 3 Command Center',
        'color': 0xFF5E5CE6,
      },
      {
        'id': 'p2',
        'name': 'Revue Platform',
        'description': 'AI-powered content curation',
        'progress': 0.45,
        'status': 'IN PROGRESS',
        'lastActivity': 'Yesterday',
        'nextAction': 'Design recommendation engine',
        'color': 0xFF00F0FF,
      },
      {
        'id': 'p3',
        'name': 'DRDO Research',
        'description': 'Defence AI systems integration',
        'progress': 0.88,
        'status': 'REVIEW',
        'lastActivity': '3 days ago',
        'nextAction': 'Submit final report',
        'color': 0xFF30D158,
      },
    ];
  },
);

// ============================================================================
// DEVICE BATTERY STREAM PROVIDER
// ============================================================================

final batteryProvider = StreamProvider.autoDispose<int>((ref) {
  final svc = ref.watch(mockDeviceServiceProvider);
  return svc.streamBattery();
});

// ============================================================================
// ACTIVE INSIGHTS PROVIDER — exposes the InsightCards from Ambient Engine
// ============================================================================

final activeInsightsProvider = Provider<List<InsightCard>>((ref) {
  final ambientState = ref.watch(ambientEngineProvider);
  return ambientState.insights;
});

// ============================================================================
// SMART SUGGESTIONS PROVIDER — AI-generated contextual tips from Ambient Engine
// ============================================================================

final suggestionsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final ambientState = ref.watch(ambientEngineProvider);
  if (ambientState.suggestions.isEmpty) {
    return [];
  }
  return ambientState.suggestions.map((item) {
    String priorityStr = 'LOW';
    if (item.priority == SmartPriority.critical) {
      priorityStr = 'HIGH';
    } else if (item.priority == SmartPriority.important) {
      priorityStr = 'MEDIUM';
    }
    return {
      'icon': item.icon.codePoint,
      'text': item.text,
      'category': item.category,
      'priority': priorityStr,
    };
  }).toList();
});

// ============================================================================
// MOCK NOW PLAYING PROVIDER — simulates music data
// ============================================================================

final nowPlayingProvider = Provider<Map<String, dynamic>>((ref) {
  return {
    'title': 'Interstellar Theme',
    'artist': 'Hans Zimmer',
    'album': 'Interstellar OST',
    'isPlaying': true,
    'progress': 0.42,
    'duration': '5:42',
    'position': '2:23',
  };
});

// ============================================================================
// TODAY BRIEF PROVIDER — AI-generated morning briefing items from Ambient Engine
// ============================================================================

final todayBriefProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final ambientState = ref.watch(ambientEngineProvider);
  final contextVal = ambientState.context;

  final now = DateTime.now();
  final hour = now.hour;
  String greeting = 'Good evening';
  if (hour < 12) greeting = 'Good morning';
  if (hour >= 12 && hour < 17) greeting = 'Good afternoon';

  final list = <Map<String, dynamic>>[
    {'icon': 0xE25A, 'text': '$greeting, Saatwik.', 'isHeader': true},
  ];

  if (ambientState.isLoading) {
    list.add({
      'icon': 0xE0B2,
      'text': 'Synchronizing system matrices...',
      'isHeader': false,
    });
    return list;
  }

  // Populate dynamic brief details from analyzed context
  list.addAll([
    {
      'icon': 0xE0B2,
      'text': 'Daily routine: ${ambientState.routineStatus}',
      'isHeader': false,
    },
    {
      'icon': 0xEBD4,
      'text':
          'Malibu weather: ${(contextVal.weather['temperature'] as double? ?? 27.0).toStringAsFixed(0)}°C, ${contextVal.weather['condition'] ?? 'Clear'}.',
      'isHeader': false,
    },
    {
      'icon': 0xE0D0,
      'text':
          '${contextVal.calendarEvents.length} calendar event${contextVal.calendarEvents.length == 1 ? '' : 's'} scheduled for today.',
      'isHeader': false,
    },
    {
      'icon': 0xE06B,
      'text':
          '${contextVal.tasks.where((t) => !(t['completed'] as bool? ?? false)).length} tasks pending completion.',
      'isHeader': false,
    },
    {
      'icon': 0xEBA1,
      'text':
          '${contextVal.memories.length} memories logged in local vector storage.',
      'isHeader': false,
    },
    {
      'icon': 0xE1A3,
      'text':
          'Phone battery: ${contextVal.batteryLevel}% (${contextVal.isCharging ? 'Charging' : 'Discharging'}).',
      'isHeader': false,
    },
  ]);

  return list;
});

// ============================================================================
// QUICK ACTIONS PROVIDER
// ============================================================================

final quickActionsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  return [
    {'icon': 0xE31D, 'label': 'Talk to\nSavaan', 'color': 0xFF5E5CE6},
    {'icon': 0xE3AF, 'label': 'Open\nCamera', 'color': 0xFF00F0FF},
    {'icon': 0xE0BE, 'label': 'Navigate', 'color': 0xFF30D158},
    {'icon': 0xE0CD, 'label': 'Call\nSomeone', 'color': 0xFFFF9500},
    {'icon': 0xE7F5, 'label': 'Reminder', 'color': 0xFFFF2D55},
    {'icon': 0xE2C7, 'label': 'Search\nFiles', 'color': 0xFF5E5CE6},
    {'icon': 0xE1BC, 'label': 'Continue\nProject', 'color': 0xFF00F0FF},
    {'icon': 0xE065, 'label': 'Scan Doc', 'color': 0xFF30D158},
    {'icon': 0xF5D0, 'label': 'Automations', 'color': 0xFFFF9500},
    {'icon': 0xE0B2, 'label': 'Summarize', 'color': 0xFF5E5CE6},
    {'icon': 0xE935, 'label': 'Calendar', 'color': 0xFFFF2D55},
    {'icon': 0xE8B5, 'label': 'Create\nTask', 'color': 0xFF00F0FF},
  ];
});

// ============================================================================
// DEVICES STATUS PROVIDER
// ============================================================================

final devicesProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final rng = Random();
  return [
    {
      'name': 'iPhone 16 Pro',
      'type': 'phone',
      'icon': 0xE32C,
      'battery': 84,
      'status': 'connected',
      'lastSync': 'Just now',
    },
    {
      'name': 'MacBook Pro M4',
      'type': 'laptop',
      'icon': 0xE1BC,
      'battery': 67,
      'status': 'syncing',
      'lastSync': '2 min ago',
    },
    {
      'name': 'Apple Watch Ultra 4',
      'type': 'watch',
      'icon': 0xE8D5,
      'battery': 91 - rng.nextInt(3),
      'status': 'connected',
      'lastSync': 'Just now',
    },
  ];
});
