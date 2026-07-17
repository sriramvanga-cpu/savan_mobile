import 'dart:async';
import '../services/network_service.dart';
import 'repository_interfaces.dart';

// ============================================================================
// REST REPOSITORY PLACEHOLDERS (READY FOR FASTAPI CONNECTIVITY)
// ============================================================================

class RestWeatherRepository implements WeatherRepository {
  final NetworkService _network;
  RestWeatherRepository(this._network);

  @override
  Future<Map<String, dynamic>> getWeather(double lat, double lng) async {
    final response = await _network.get('/weather?lat=$lat&lng=$lng');
    return response.data as Map<String, dynamic>;
  }

  @override
  Stream<Map<String, dynamic>> watchWeather(double lat, double lng) async* {
    while (true) {
      yield await getWeather(lat, lng);
      await Future.delayed(const Duration(seconds: 5));
    }
  }
}

class RestCalendarRepository implements CalendarRepository {
  final NetworkService _network;
  RestCalendarRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> getEvents() async {
    final response = await _network.get('/calendar/events');
    return (response.data as List).cast<Map<String, dynamic>>();
  }

  @override
  Stream<List<Map<String, dynamic>>> watchEvents() async* {
    while (true) {
      yield await getEvents();
      await Future.delayed(const Duration(seconds: 5));
    }
  }
}

class RestNotificationRepository implements NotificationRepository {
  final NetworkService _network;
  RestNotificationRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> getNotifications() async {
    final response = await _network.get('/notifications');
    return (response.data as List).cast<Map<String, dynamic>>();
  }

  @override
  Stream<List<Map<String, dynamic>>> watchNotifications() async* {
    while (true) {
      yield await getNotifications();
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  @override
  Future<void> clearNotification(String id) async {
    await _network.delete('/notifications/$id');
  }
}

class RestMemoryRepository implements MemoryRepository {
  final NetworkService _network;
  RestMemoryRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> getMemories() async {
    final response = await _network.get('/memories');
    return (response.data as List).cast<Map<String, dynamic>>();
  }

  @override
  Stream<List<Map<String, dynamic>>> watchMemories() async* {
    while (true) {
      yield await getMemories();
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  @override
  Future<void> saveMemory(String caption, String summary) async {
    await _network.post(
      '/memories',
      data: {'caption': caption, 'summary': summary},
    );
  }
}

class RestTaskRepository implements TaskRepository {
  final NetworkService _network;
  RestTaskRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> getTasks() async {
    final response = await _network.get('/tasks');
    return (response.data as List).cast<Map<String, dynamic>>();
  }

  @override
  Stream<List<Map<String, dynamic>>> watchTasks() async* {
    while (true) {
      yield await getTasks();
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  @override
  Future<void> toggleTask(String id, bool completed) async {
    await _network.put('/tasks/$id', data: {'completed': completed});
  }
}

class RestProjectRepository implements ProjectRepository {
  final NetworkService _network;
  RestProjectRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> getProjects() async {
    final response = await _network.get('/projects');
    return (response.data as List).cast<Map<String, dynamic>>();
  }

  @override
  Future<List<Map<String, dynamic>>> getCodeRepositories(
    String projectId,
  ) async {
    final response = await _network.get('/projects/$projectId/repos');
    return (response.data as List).cast<Map<String, dynamic>>();
  }
}

class RestEmailRepository implements EmailRepository {
  final NetworkService _network;
  RestEmailRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> getEmails() async {
    final response = await _network.get('/emails');
    return (response.data as List).cast<Map<String, dynamic>>();
  }
}

class RestReminderRepository implements ReminderRepository {
  final NetworkService _network;
  RestReminderRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> getReminders() async {
    final response = await _network.get('/reminders');
    return (response.data as List).cast<Map<String, dynamic>>();
  }
}

class RestAutomationRepository implements AutomationRepository {
  final NetworkService _network;
  RestAutomationRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> getAutomations() async {
    final response = await _network.get('/automations');
    return (response.data as List).cast<Map<String, dynamic>>();
  }

  @override
  Future<void> triggerAutomation(String id) async {
    await _network.post('/automations/$id/trigger');
  }
}

class RestDeviceRepository implements DeviceRepository {
  final NetworkService _network;
  RestDeviceRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> getConnectedDevices() async {
    final response = await _network.get('/devices');
    return (response.data as List).cast<Map<String, dynamic>>();
  }

  @override
  Stream<int> watchBatteryLevel() async* {
    while (true) {
      final devices = await getConnectedDevices();
      int? battery;
      for (final device in devices) {
        if (device.containsKey('battery')) {
          battery = device['battery'] as int?;
          break;
        } else if (device.containsKey('batteryLevel')) {
          battery = device['batteryLevel'] as int?;
          break;
        }
      }
      yield battery ?? 87;
      await Future.delayed(const Duration(seconds: 5));
    }
  }
}

class RestUserRepository implements UserRepository {
  final NetworkService _network;
  RestUserRepository(this._network);

  @override
  Future<Map<String, dynamic>> getUserProfile() async {
    final response = await _network.get('/user/profile');
    return response.data as Map<String, dynamic>;
  }
}

class RestSearchRepository implements SearchRepository {
  final NetworkService _network;
  RestSearchRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> searchTelemetry(String query) async {
    final response = await _network.get('/search?q=$query');
    return (response.data as List).cast<Map<String, dynamic>>();
  }
}

class RestVoiceRepository implements VoiceRepository {
  final NetworkService _network;
  RestVoiceRepository(this._network);

  @override
  Future<Map<String, dynamic>> transcribeAudio(List<int> bytes) async {
    final response = await _network.post(
      '/voice/transcribe',
      data: {'bytes': bytes},
    );
    return response.data as Map<String, dynamic>;
  }

  @override
  Stream<String> watchConversationResponse(String inputPrompt) async* {
    yield 'REST conversation fallback: Processing voice input prompt: "$inputPrompt"';
  }
}

class RestVisionRepository implements VisionRepository {
  final NetworkService _network;
  RestVisionRepository(this._network);

  @override
  Future<Map<String, dynamic>> analyzeImage(List<int> bytes) async {
    final response = await _network.post(
      '/vision/analyze',
      data: {'bytes': bytes},
    );
    return response.data as Map<String, dynamic>;
  }
}

class RestLocationRepository implements LocationRepository {
  final NetworkService _network;
  RestLocationRepository(this._network);

  @override
  Future<Map<String, dynamic>> getTrafficConditions(
    double lat,
    double lng,
  ) async {
    final response = await _network.get('/traffic?lat=$lat&lng=$lng');
    return response.data as Map<String, dynamic>;
  }

  @override
  Stream<Map<String, dynamic>> watchLocation() async* {
    while (true) {
      yield {
        'latitude': 34.0194,
        'longitude': -118.4912,
        'timestamp': DateTime.now().toIso8601String(),
      };
      await Future.delayed(const Duration(seconds: 5));
    }
  }
}

class RestFileRepository implements FileRepository {
  final NetworkService _network;
  RestFileRepository(this._network);

  @override
  Future<List<Map<String, dynamic>>> getSystemFiles() async {
    final response = await _network.get('/files');
    return (response.data as List).cast<Map<String, dynamic>>();
  }
}
