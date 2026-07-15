import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/env_config.dart';
import '../services/connectivity_service.dart';
import '../services/network_service.dart';
import '../services/mock/mock_services.dart';
import 'mock_repositories.dart';
import 'repository_interfaces.dart';
import 'rest_repositories.dart';

// ============================================================================
// MOCK SERVICES DI PROVIDERS
// ============================================================================

final mockWeatherServiceProvider = Provider((ref) => MockWeatherService());
final mockCalendarServiceProvider = Provider((ref) => MockCalendarService());
final mockNotificationServiceProvider = Provider(
  (ref) => MockNotificationService(),
);
final mockMemoryServiceProvider = Provider((ref) => MockMemoryService());
final mockTaskServiceProvider = Provider((ref) => MockTaskService());
final mockProjectServiceProvider = Provider((ref) => MockProjectService());
final mockEmailServiceProvider = Provider((ref) => MockEmailService());
final mockReminderServiceProvider = Provider((ref) => MockReminderService());
final mockAutomationServiceProvider = Provider(
  (ref) => MockAutomationService(),
);
final mockDeviceServiceProvider = Provider((ref) => MockDeviceService());
final mockUserServiceProvider = Provider((ref) => MockUserService());
final mockSearchServiceProvider = Provider((ref) => MockSearchService());
final mockConversationServiceProvider = Provider(
  (ref) => MockConversationService(),
);
final mockVoiceServiceProvider = Provider((ref) => MockVoiceService());
final mockVisionServiceProvider = Provider((ref) => MockVisionService());
final mockLocationServiceProvider = Provider((ref) => MockLocationService());
final mockFileServiceProvider = Provider((ref) => MockFileService());

// ============================================================================
// SWAPPABLE REPOSITORY DI PROVIDERS
// ============================================================================

/// 1. WEATHER REPOSITORY PROVIDER
final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockWeatherRepository(
      ref.watch(mockWeatherServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestWeatherRepository(ref.watch(networkServiceProvider));
  }
});

/// 2. CALENDAR REPOSITORY PROVIDER
final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockCalendarRepository(
      ref.watch(mockCalendarServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestCalendarRepository(ref.watch(networkServiceProvider));
  }
});

/// 3. NOTIFICATION REPOSITORY PROVIDER
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockNotificationRepository(
      ref.watch(mockNotificationServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestNotificationRepository(ref.watch(networkServiceProvider));
  }
});

/// 4. MEMORY REPOSITORY PROVIDER
final memoryRepositoryProvider = Provider<MemoryRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockMemoryRepository(
      ref.watch(mockMemoryServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestMemoryRepository(ref.watch(networkServiceProvider));
  }
});

/// 5. TASK REPOSITORY PROVIDER
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockTaskRepository(
      ref.watch(mockTaskServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestTaskRepository(ref.watch(networkServiceProvider));
  }
});

/// 6. PROJECT REPOSITORY PROVIDER
final projectRepositoryProvider = Provider<ProjectRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockProjectRepository(
      ref.watch(mockProjectServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestProjectRepository(ref.watch(networkServiceProvider));
  }
});

/// 7. EMAIL REPOSITORY PROVIDER
final emailRepositoryProvider = Provider<EmailRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockEmailRepository(
      ref.watch(mockEmailServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestEmailRepository(ref.watch(networkServiceProvider));
  }
});

/// 8. REMINDER REPOSITORY PROVIDER
final reminderRepositoryProvider = Provider<ReminderRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockReminderRepository(
      ref.watch(mockReminderServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestReminderRepository(ref.watch(networkServiceProvider));
  }
});

/// 9. AUTOMATION REPOSITORY PROVIDER
final automationRepositoryProvider = Provider<AutomationRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockAutomationRepository(
      ref.watch(mockAutomationServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestAutomationRepository(ref.watch(networkServiceProvider));
  }
});

/// 10. DEVICE REPOSITORY PROVIDER
final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockDeviceRepository(
      ref.watch(mockDeviceServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestDeviceRepository(ref.watch(networkServiceProvider));
  }
});

/// 11. USER REPOSITORY PROVIDER
final userRepositoryProvider = Provider<UserRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockUserRepository(
      ref.watch(mockUserServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestUserRepository(ref.watch(networkServiceProvider));
  }
});

/// 12. SEARCH REPOSITORY PROVIDER
final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockSearchRepository(
      ref.watch(mockSearchServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestSearchRepository(ref.watch(networkServiceProvider));
  }
});

/// 13. VOICE REPOSITORY PROVIDER
final voiceRepositoryProvider = Provider<VoiceRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockVoiceRepository(
      ref.watch(mockConversationServiceProvider),
      ref.watch(mockVoiceServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestVoiceRepository(ref.watch(networkServiceProvider));
  }
});

/// 14. VISION REPOSITORY PROVIDER
final visionRepositoryProvider = Provider<VisionRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockVisionRepository(
      ref.watch(mockVisionServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestVisionRepository(ref.watch(networkServiceProvider));
  }
});

/// 15. LOCATION REPOSITORY PROVIDER
final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockLocationRepository(
      ref.watch(mockLocationServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestLocationRepository(ref.watch(networkServiceProvider));
  }
});

/// 16. FILE REPOSITORY PROVIDER
final fileRepositoryProvider = Provider<FileRepository>((ref) {
  if (EnvConfig.useMockData) {
    return MockFileRepository(
      ref.watch(mockFileServiceProvider),
      () => ref.read(connectivityProvider),
    );
  } else {
    return RestFileRepository(ref.watch(networkServiceProvider));
  }
});
