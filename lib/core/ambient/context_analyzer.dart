import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/repository_providers.dart';
import '../intelligence/context_engine.dart';
import '../services/connectivity_service.dart';
import 'models.dart';

class ContextAnalyzer {
  final Ref _ref;

  ContextAnalyzer(this._ref);

  /// Synchronously or asynchronously collects all relevant context parameters
  /// from repositories and engines, and returns a unified [AnalyzedContext].
  Future<AnalyzedContext> analyzeCurrentContext() async {
    final now = DateTime.now();

    // Day of the week
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    final currentDay = days[now.weekday - 1];

    // Read states from ContextEngine
    final contextEngineState = _ref.read(contextEngineProvider);
    final batteryLevel = contextEngineState.batteryLevel;
    final currentProjectId = contextEngineState.currentProjectId;

    // Charging state (simulated based on battery level logic or custom mapping)
    final isCharging = batteryLevel > 90 || (now.minute % 30 < 5);

    // Network status
    final networkStatus = _ref.read(connectivityProvider).name;

    // Fetch async values from repositories
    final weatherRepo = _ref.read(weatherRepositoryProvider);
    final calendarRepo = _ref.read(calendarRepositoryProvider);
    final taskRepo = _ref.read(taskRepositoryProvider);
    final memoryRepo = _ref.read(memoryRepositoryProvider);
    final notificationRepo = _ref.read(notificationRepositoryProvider);
    final deviceRepo = _ref.read(deviceRepositoryProvider);

    // Run in parallel for high performance
    final results = await Future.wait([
      weatherRepo
          .getWeather(
            contextEngineState.coordinates['lat'] ?? 34.0259,
            contextEngineState.coordinates['lng'] ?? -118.7798,
          )
          .catchError(
            (_) => <String, dynamic>{
              'location': 'Malibu, CA',
              'temperature': 27.0,
              'condition': 'Clear Ambient',
              'humidity': 62.0,
              'wind_speed': 8.4,
            },
          ),
      calendarRepo.getEvents().catchError((_) => <Map<String, dynamic>>[]),
      taskRepo.getTasks().catchError((_) => <Map<String, dynamic>>[]),
      memoryRepo.getMemories().catchError((_) => <Map<String, dynamic>>[]),
      notificationRepo.getNotifications().catchError(
        (_) => <Map<String, dynamic>>[],
      ),
      deviceRepo.getConnectedDevices().catchError(
        (_) => <Map<String, dynamic>>[],
      ),
    ]);

    final weather = results[0] as Map<String, dynamic>;
    final calendarEvents = results[1] as List<Map<String, dynamic>>;
    final tasks = results[2] as List<Map<String, dynamic>>;
    final memories = results[3] as List<Map<String, dynamic>>;
    final notifications = results[4] as List<Map<String, dynamic>>;
    final connectedDevices = results[5] as List<Map<String, dynamic>>;

    // Mock recent conversations
    final conversations = <Map<String, dynamic>>[
      {
        'id': 'conv_1',
        'speaker': 'User',
        'message': 'Savaan, optimize background telemetry parameters.',
        'timestamp': now.subtract(const Duration(minutes: 5)).toIso8601String(),
      },
      {
        'id': 'conv_2',
        'speaker': 'Savaan',
        'message':
            'Calibrating J.A.R.V.I.S. matrix index. System optimized by 12%.',
        'timestamp': now
            .subtract(const Duration(minutes: 4, seconds: 50))
            .toIso8601String(),
      },
    ];

    return AnalyzedContext(
      currentTime: now,
      currentDay: currentDay,
      weather: weather,
      location: {
        'coordinates': contextEngineState.coordinates,
        'name': weather['location'] ?? 'Malibu, CA',
      },
      batteryLevel: batteryLevel,
      isCharging: isCharging,
      networkStatus: networkStatus,
      currentProjectId: currentProjectId,
      calendarEvents: calendarEvents,
      tasks: tasks,
      recentConversations: conversations,
      notifications: notifications,
      memories: memories,
      deviceState: {
        'connectedDevices': connectedDevices,
        'isLowPowerMode': batteryLevel < 20,
      },
    );
  }
}

/// Provider to access the [ContextAnalyzer].
final contextAnalyzerProvider = Provider<ContextAnalyzer>((ref) {
  return ContextAnalyzer(ref);
});
