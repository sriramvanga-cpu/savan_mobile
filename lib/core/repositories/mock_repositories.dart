import '../services/connectivity_service.dart';
import '../services/mock/mock_services.dart';
import 'connectivity_simulator.dart';
import 'repository_interfaces.dart';

// ============================================================================
// CONCRETE MOCK REPOSITORIES
// ============================================================================

/// 1. MOCK WEATHER REPOSITORY
class MockWeatherRepository implements WeatherRepository {
  final MockWeatherService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockWeatherRepository(this._service, this._connectionStatus);

  @override
  Future<Map<String, dynamic>> getWeather(double lat, double lng) async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchWeather(lat, lng);
  }

  @override
  Stream<Map<String, dynamic>> watchWeather(double lat, double lng) {
    return _service.streamWeather();
  }
}

/// 2. MOCK CALENDAR REPOSITORY
class MockCalendarRepository implements CalendarRepository {
  final MockCalendarService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockCalendarRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> getEvents() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchEvents();
  }

  @override
  Stream<List<Map<String, dynamic>>> watchEvents() {
    return _service.streamEvents();
  }
}

/// 3. MOCK NOTIFICATION REPOSITORY
class MockNotificationRepository implements NotificationRepository {
  final MockNotificationService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockNotificationRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> getNotifications() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchNotifications();
  }

  @override
  Stream<List<Map<String, dynamic>>> watchNotifications() {
    return _service.streamNotifications();
  }

  @override
  Future<void> clearNotification(String id) async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    await _service.removeNotification(id);
  }
}

/// 4. MOCK MEMORY REPOSITORY
class MockMemoryRepository implements MemoryRepository {
  final MockMemoryService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockMemoryRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> getMemories() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchMemories();
  }

  @override
  Stream<List<Map<String, dynamic>>> watchMemories() {
    return _service.streamMemories();
  }

  @override
  Future<void> saveMemory(String caption, String summary) async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    await _service.addMemory(caption, summary);
  }
}

/// 5. MOCK TASK REPOSITORY
class MockTaskRepository implements TaskRepository {
  final MockTaskService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockTaskRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> getTasks() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchTasks();
  }

  @override
  Stream<List<Map<String, dynamic>>> watchTasks() {
    return _service.streamTasks();
  }

  @override
  Future<void> toggleTask(String id, bool completed) async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    await _service.toggle(id, completed);
  }
}

/// 6. MOCK PROJECT REPOSITORY
class MockProjectRepository implements ProjectRepository {
  final MockProjectService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockProjectRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> getProjects() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchProjects();
  }

  @override
  Future<List<Map<String, dynamic>>> getCodeRepositories(
    String projectId,
  ) async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchRepos(projectId);
  }
}

/// 7. MOCK EMAIL REPOSITORY
class MockEmailRepository implements EmailRepository {
  final MockEmailService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockEmailRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> getEmails() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchEmails();
  }
}

/// 8. MOCK REMINDER REPOSITORY
class MockReminderRepository implements ReminderRepository {
  final MockReminderService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockReminderRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> getReminders() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchReminders();
  }
}

/// 9. MOCK AUTOMATION REPOSITORY
class MockAutomationRepository implements AutomationRepository {
  final MockAutomationService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockAutomationRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> getAutomations() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchAutomations();
  }

  @override
  Future<void> triggerAutomation(String id) async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    await _service.runAutomation(id);
  }
}

/// 10. MOCK DEVICE REPOSITORY
class MockDeviceRepository implements DeviceRepository {
  final MockDeviceService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockDeviceRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> getConnectedDevices() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchDevices();
  }

  @override
  Stream<int> watchBatteryLevel() {
    return _service.streamBattery();
  }

  @override
  Stream<bool> watchIsCharging() {
    return _service.streamIsCharging();
  }

  @override
  Future<Map<String, dynamic>> getHardwareInfo() {
    return _service.getHardwareInfo();
  }
}

/// 11. MOCK USER REPOSITORY
class MockUserRepository implements UserRepository {
  final MockUserService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockUserRepository(this._service, this._connectionStatus);

  @override
  Future<Map<String, dynamic>> getUserProfile() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchProfile();
  }
}

/// 12. MOCK SEARCH REPOSITORY
class MockSearchRepository implements SearchRepository {
  final MockSearchService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockSearchRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> searchTelemetry(String query) async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.query(query);
  }
}

/// 13. MOCK VOICE REPOSITORY
class MockVoiceRepository implements VoiceRepository {
  final MockConversationService _convService;
  final MockVoiceService _voiceService;
  final ConnectivityStatus Function() _connectionStatus;

  MockVoiceRepository(
    this._convService,
    this._voiceService,
    this._connectionStatus,
  );

  @override
  Future<Map<String, dynamic>> transcribeAudio(List<int> bytes) async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _voiceService.transcribe(bytes);
  }

  @override
  Stream<String> watchConversationResponse(String inputPrompt) {
    return _convService.streamResponse(inputPrompt);
  }
}

/// 14. MOCK VISION REPOSITORY
class MockVisionRepository implements VisionRepository {
  final MockVisionService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockVisionRepository(this._service, this._connectionStatus);

  @override
  Future<Map<String, dynamic>> analyzeImage(List<int> bytes) async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.analyze(bytes);
  }
}

/// 15. MOCK LOCATION REPOSITORY
class MockLocationRepository implements LocationRepository {
  final MockLocationService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockLocationRepository(this._service, this._connectionStatus);

  @override
  Future<Map<String, dynamic>> getTrafficConditions(
    double lat,
    double lng,
  ) async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchTraffic(lat, lng);
  }

  @override
  Stream<Map<String, dynamic>> watchLocation() {
    return _service.streamLocation();
  }
}

/// 16. MOCK FILE REPOSITORY
class MockFileRepository implements FileRepository {
  final MockFileService _service;
  final ConnectivityStatus Function() _connectionStatus;

  MockFileRepository(this._service, this._connectionStatus);

  @override
  Future<List<Map<String, dynamic>>> getSystemFiles() async {
    await NetworkSimulator.simulate(connectionStatus: _connectionStatus());
    return _service.fetchFiles();
  }
}
