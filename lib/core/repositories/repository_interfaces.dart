// ============================================================================
// ABSTRACT REPOSITORY CONTRACTS
// ============================================================================

/// 1. WEATHER REPOSITORY
abstract class WeatherRepository {
  Future<Map<String, dynamic>> getWeather(double lat, double lng);
  Stream<Map<String, dynamic>> watchWeather(double lat, double lng);
}

/// 2. CALENDAR REPOSITORY
abstract class CalendarRepository {
  Future<List<Map<String, dynamic>>> getEvents();
  Stream<List<Map<String, dynamic>>> watchEvents();
}

/// 3. NOTIFICATION REPOSITORY
abstract class NotificationRepository {
  Future<List<Map<String, dynamic>>> getNotifications();
  Stream<List<Map<String, dynamic>>> watchNotifications();
  Future<void> clearNotification(String id);
}

/// 4. MEMORY REPOSITORY
abstract class MemoryRepository {
  Future<List<Map<String, dynamic>>> getMemories();
  Stream<List<Map<String, dynamic>>> watchMemories();
  Future<void> saveMemory(String caption, String summary);
}

/// 5. TASK REPOSITORY
abstract class TaskRepository {
  Future<List<Map<String, dynamic>>> getTasks();
  Stream<List<Map<String, dynamic>>> watchTasks();
  Future<void> toggleTask(String id, bool completed);
}

/// 6. PROJECT REPOSITORY
abstract class ProjectRepository {
  Future<List<Map<String, dynamic>>> getProjects();
  Future<List<Map<String, dynamic>>> getCodeRepositories(String projectId);
}

/// 7. EMAIL REPOSITORY
abstract class EmailRepository {
  Future<List<Map<String, dynamic>>> getEmails();
}

/// 8. REMINDER REPOSITORY
abstract class ReminderRepository {
  Future<List<Map<String, dynamic>>> getReminders();
}

/// 9. AUTOMATION REPOSITORY
abstract class AutomationRepository {
  Future<List<Map<String, dynamic>>> getAutomations();
  Future<void> triggerAutomation(String id);
}

/// 10. DEVICE REPOSITORY
abstract class DeviceRepository {
  Future<List<Map<String, dynamic>>> getConnectedDevices();
  Stream<int> watchBatteryLevel();
  Stream<bool> watchIsCharging();
  Future<Map<String, dynamic>> getHardwareInfo();
}

/// 11. USER REPOSITORY
abstract class UserRepository {
  Future<Map<String, dynamic>> getUserProfile();
}

/// 12. SEARCH REPOSITORY
abstract class SearchRepository {
  Future<List<Map<String, dynamic>>> searchTelemetry(String query);
}

/// 13. VOICE & CONVERSATION REPOSITORY
abstract class VoiceRepository {
  Future<Map<String, dynamic>> transcribeAudio(List<int> bytes);
  Stream<String> watchConversationResponse(String inputPrompt);
}

/// 14. VISION REPOSITORY
abstract class VisionRepository {
  Future<Map<String, dynamic>> analyzeImage(List<int> bytes);
}

/// 15. MAPS & LOCATION REPOSITORY
abstract class LocationRepository {
  Future<Map<String, dynamic>> getTrafficConditions(double lat, double lng);
  Stream<Map<String, dynamic>> watchLocation();
}

/// 16. FILE REPOSITORY
abstract class FileRepository {
  Future<List<Map<String, dynamic>>> getSystemFiles();
}
