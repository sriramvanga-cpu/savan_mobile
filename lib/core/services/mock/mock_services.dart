import 'dart:math';

// ============================================================================
// 1. MOCK WEATHER SERVICE
// ============================================================================
class MockWeatherService {
  Future<Map<String, dynamic>> fetchWeather(double lat, double lng) async {
    return {
      'location': 'Malibu, CA',
      'temperature': 72.5 + Random().nextDouble() * 4,
      'condition': 'Clear Ambient',
      'humidity': 62.0,
      'wind_speed': 8.4,
    };
  }

  Stream<Map<String, dynamic>> streamWeather() async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 5));
      yield await fetchWeather(34.0259, -118.7798);
    }
  }
}

// ============================================================================
// 2. MOCK CALENDAR SERVICE
// ============================================================================
class MockCalendarService {
  final List<Map<String, dynamic>> _events = [
    {
      'id': 'e1',
      'title': 'Savaan Brand Identity Sync',
      'time': '10:00 AM',
      'date': '2026-07-14',
      'duration': '45m',
    },
    {
      'id': 'e2',
      'title': 'FastAPI Endpoint Integration',
      'time': '02:00 PM',
      'date': '2026-07-14',
      'duration': '1h 30m',
    },
    {
      'id': 'e3',
      'title': 'UX Haptic Calibration Review',
      'time': '04:30 PM',
      'date': '2026-07-14',
      'duration': '30m',
    },
  ];

  Future<List<Map<String, dynamic>>> fetchEvents() async => _events;

  Stream<List<Map<String, dynamic>>> streamEvents() async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 10));
      yield _events;
    }
  }
}

// ============================================================================
// 3. MOCK NOTIFICATION SERVICE
// ============================================================================
class MockNotificationService {
  final List<Map<String, dynamic>> _notifications = [
    {
      'id': 'n1',
      'title': 'Core System Calibrated',
      'body': 'J.A.R.V.I.S. matrix index optimized by 12%.',
      'timestamp': '5m ago',
    },
    {
      'id': 'n2',
      'title': 'Haptic Module Restored',
      'body': 'System haptic click latency reduced to 2.4ms.',
      'timestamp': '2h ago',
    },
  ];

  Future<List<Map<String, dynamic>>> fetchNotifications() async =>
      _notifications;

  Stream<List<Map<String, dynamic>>> streamNotifications() async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 15));
      yield _notifications;
    }
  }

  Future<void> removeNotification(String id) async {
    _notifications.removeWhere((e) => e['id'] == id);
  }
}

// ============================================================================
// 4. MOCK MEMORY SERVICE
// ============================================================================
class MockMemoryService {
  final List<Map<String, dynamic>> _memories = [
    {
      'id': 'm1',
      'timestamp': '2026-07-14T12:00:00',
      'caption': 'Design System Bootstrap',
      'summary': 'Completed the Apple Intelligence glowing orb layout assets.',
    },
    {
      'id': 'm2',
      'timestamp': '2026-07-13T18:30:00',
      'caption': 'Dependency Injection Complete',
      'summary': 'Wired secure storage credentials and DOTENV parameters.',
    },
  ];

  Future<List<Map<String, dynamic>>> fetchMemories() async => _memories;

  Stream<List<Map<String, dynamic>>> streamMemories() async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 8));
      yield _memories;
    }
  }

  Future<void> addMemory(String caption, String summary) async {
    _memories.insert(0, {
      'id': 'm_${DateTime.now().millisecondsSinceEpoch}',
      'timestamp': DateTime.now().toIso8601String(),
      'caption': caption,
      'summary': summary,
    });
  }
}

// ============================================================================
// 5. MOCK TASK SERVICE
// ============================================================================
class MockTaskService {
  final List<Map<String, dynamic>> _tasks = [
    {'id': 't1', 'title': 'Implement Rive animations', 'completed': false},
    {'id': 't2', 'title': 'Setup FastAPI deployment script', 'completed': true},
    {
      'id': 't3',
      'title': 'Optimize loading skeleton overlays',
      'completed': false,
    },
  ];

  Future<List<Map<String, dynamic>>> fetchTasks() async => _tasks;

  Stream<List<Map<String, dynamic>>> streamTasks() async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 12));
      yield _tasks;
    }
  }

  Future<void> toggle(String id, bool completed) async {
    final idx = _tasks.indexWhere((e) => e['id'] == id);
    if (idx != -1) {
      _tasks[idx]['completed'] = completed;
    }
  }
}

// ============================================================================
// 6. MOCK PROJECT SERVICE
// ============================================================================
class MockProjectService {
  final List<Map<String, dynamic>> _projects = [
    {
      'id': 'p1',
      'name': 'Savaan Mobile HUD',
      'description': 'Flutter adaptive dashboard UI',
    },
    {
      'id': 'p2',
      'name': 'Savaan Core Inference',
      'description': 'FastAPI orchestrator engine',
    },
  ];

  final Map<String, List<Map<String, dynamic>>> _repos = {
    'p1': [
      {'name': 'savaan_mobile_hud', 'branch': 'main', 'status': 'clean'},
    ],
    'p2': [
      {'name': 'savaan_core', 'branch': 'dev', 'status': 'compiling'},
      {
        'name': 'savaan_fastapi_plugin',
        'branch': 'main',
        'status': 'deprecated',
      },
    ],
  };

  Future<List<Map<String, dynamic>>> fetchProjects() async => _projects;
  Future<List<Map<String, dynamic>>> fetchRepos(String projectId) async =>
      _repos[projectId] ?? [];
}

// ============================================================================
// 7. MOCK EMAIL SERVICE
// ============================================================================
class MockEmailService {
  Future<List<Map<String, dynamic>>> fetchEmails() async {
    return [
      {
        'id': 'em1',
        'sender': 'Apple Developer Team',
        'subject': 'Savaan Bundle ID verification complete',
        'snippet':
            'Your iOS App ID has been registered in our central gateway...',
      },
      {
        'id': 'em2',
        'sender': 'Tesla Dev Portal',
        'subject': 'Fleet API tokens renewed',
        'snippet':
            'The vehicle navigation telemetry adapters updated values successfully...',
      },
    ];
  }
}

// ============================================================================
// 8. MOCK REMINDER SERVICE
// ============================================================================
class MockReminderService {
  Future<List<Map<String, dynamic>>> fetchReminders() async {
    return [
      {'time': '09:00 AM', 'title': 'Boot Savaan mobile emulator'},
      {'time': '08:00 PM', 'title': 'Backup secure keystore adaptations'},
    ];
  }
}

// ============================================================================
// 9. MOCK AUTOMATION SERVICE
// ============================================================================
class MockAutomationService {
  final List<Map<String, dynamic>> _automations = [
    {'id': 'a1', 'name': 'Simulate Office Mode config', 'triggered': false},
    {'id': 'a2', 'name': 'Purge local cache repositories', 'triggered': false},
  ];

  Future<List<Map<String, dynamic>>> fetchAutomations() async => _automations;

  Future<void> runAutomation(String id) async {
    final idx = _automations.indexWhere((e) => e['id'] == id);
    if (idx != -1) {
      _automations[idx]['triggered'] = true;
    }
  }
}

// ============================================================================
// 10. MOCK DEVICE SERVICE
// ============================================================================
class MockDeviceService {
  Future<List<Map<String, dynamic>>> fetchDevices() async {
    return [
      {'name': 'Apple Watch Ultra 4', 'status': 'connected'},
      {'name': 'Holographic Projection Unit', 'status': 'standby'},
    ];
  }

  Stream<int> streamBattery() async* {
    int level = 94;
    while (true) {
      await Future.delayed(const Duration(seconds: 4));
      if (level > 20) level -= 1;
      yield level;
    }
  }
}

// ============================================================================
// 11. MOCK USER SERVICE
// ============================================================================
class MockUserService {
  Future<Map<String, dynamic>> fetchProfile() async {
    return {
      'name': 'Tony Stark',
      'title': 'Senior Ambient Architect',
      'id': 'STARK-009',
    };
  }
}

// ============================================================================
// 12. MOCK SEARCH SERVICE
// ============================================================================
class MockSearchService {
  Future<List<Map<String, dynamic>>> query(String queryText) async {
    return [
      {'node': 'Config Node 12', 'file': 'app_theme.dart'},
      {'node': 'Haptic telemetry link', 'file': 'haptic_service.dart'},
    ];
  }
}

// ============================================================================
// 13. MOCK CONVERSATION & VOICE SERVICE
// ============================================================================
class MockConversationService {
  Stream<String> streamResponse(String prompt) async* {
    final responseWords =
        'Greetings, I am Savaan. Your ambient systems are fully calibrated. Network telemetry indicates optimal performance.'
            .split(' ');
    for (final word in responseWords) {
      await Future.delayed(const Duration(milliseconds: 150));
      yield '$word ';
    }
  }
}

class MockVoiceService {
  Future<Map<String, dynamic>> transcribe(List<int> bytes) async {
    return {'text': 'Initiate diagnostic telemetry matrix', 'confidence': 0.98};
  }
}

// ============================================================================
// 14. MOCK VISION SERVICE
// ============================================================================
class MockVisionService {
  Future<Map<String, dynamic>> analyze(List<int> bytes) async {
    return {
      'detected_objects': ['Holographic display', 'Human hands'],
      'lighting_conditions': 'Ambient Neon',
    };
  }
}

// ============================================================================
// 15. MOCK MAPS & LOCATION SERVICE
// ============================================================================
class MockLocationService {
  Future<Map<String, dynamic>> fetchTraffic(double lat, double lng) async {
    return {'traffic_index': 'OPTIMAL', 'average_speed': '54mph'};
  }

  Stream<Map<String, dynamic>> streamLocation() async* {
    while (true) {
      await Future.delayed(const Duration(seconds: 6));
      yield {
        'latitude': 34.0259 + Random().nextDouble() * 0.001,
        'longitude': -118.7798,
      };
    }
  }
}

// ============================================================================
// 16. MOCK FILE SERVICE
// ============================================================================
class MockFileService {
  Future<List<Map<String, dynamic>>> fetchFiles() async {
    return [
      {'name': 'system_config.json', 'size': '2.4kb'},
      {'name': 'keystore_backup.enc', 'size': '512b'},
    ];
  }
}
