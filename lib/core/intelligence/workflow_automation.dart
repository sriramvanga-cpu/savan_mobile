import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ============================================================================
// 1. WORKFLOW ENGINE
// ============================================================================

enum ActiveWorkflowMode {
  morningRoutine,
  drivingMode,
  officeMode,
  meetingMode,
  nightMode,
  travelMode,
}

abstract class WorkflowEngine {
  Future<void> triggerMode(ActiveWorkflowMode mode);
  ActiveWorkflowMode? get activeMode;
}

class SavaanWorkflowEngine extends StateNotifier<ActiveWorkflowMode?>
    implements WorkflowEngine {
  SavaanWorkflowEngine() : super(null);

  @override
  Future<void> triggerMode(ActiveWorkflowMode mode) async {
    state = mode;
  }

  @override
  ActiveWorkflowMode? get activeMode => state;
}

// ============================================================================
// 2. AUTOMATION ENGINE MODELS
// ============================================================================

class AutomationTrigger {
  final String id;
  final String triggerType; // e.g., 'time', 'location', 'sensor'
  final Map<String, dynamic> conditions;

  const AutomationTrigger({
    required this.id,
    required this.triggerType,
    required this.conditions,
  });
}

class AutomationAction {
  final String id;
  final String targetCapability; // e.g., 'sendEmail', 'triggerAlarm'
  final Map<String, dynamic> parameters;

  const AutomationAction({
    required this.id,
    required this.targetCapability,
    required this.parameters,
  });
}

class AutomationHistoryEntry {
  final String id;
  final DateTime executedAt;
  final String status; // 'Success' or 'Failed'
  final String logMessage;

  const AutomationHistoryEntry({
    required this.id,
    required this.executedAt,
    required this.status,
    required this.logMessage,
  });
}

class AutomationRule {
  final String id;
  final String name;
  final String description;
  final bool isActive;
  final String trigger; // e.g., "07:30 AM", "Enter Location"
  final List<String> conditions; // e.g., ["Day is Workday"]
  final List<String> actions; // e.g., ["Mute Phone"]
  final List<AutomationHistoryEntry> history;
  final bool isTemplate;

  const AutomationRule({
    required this.id,
    required this.name,
    required this.description,
    required this.isActive,
    required this.trigger,
    required this.conditions,
    required this.actions,
    required this.history,
    this.isTemplate = false,
  });

  AutomationRule copyWith({
    String? id,
    String? name,
    String? description,
    bool? isActive,
    String? trigger,
    List<String>? conditions,
    List<String>? actions,
    List<AutomationHistoryEntry>? history,
    bool? isTemplate,
  }) {
    return AutomationRule(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      trigger: trigger ?? this.trigger,
      conditions: conditions ?? this.conditions,
      actions: actions ?? this.actions,
      history: history ?? this.history,
      isTemplate: isTemplate ?? this.isTemplate,
    );
  }
}

// ============================================================================
// 3. AUTOMATION STATE NOTIFIER
// ============================================================================

class AutomationState {
  final List<AutomationRule> rules;
  final List<AutomationHistoryEntry> globalHistory;

  const AutomationState({required this.rules, required this.globalHistory});

  AutomationState copyWith({
    List<AutomationRule>? rules,
    List<AutomationHistoryEntry>? globalHistory,
  }) {
    return AutomationState(
      rules: rules ?? this.rules,
      globalHistory: globalHistory ?? this.globalHistory,
    );
  }
}

class AutomationNotifier extends StateNotifier<AutomationState> {
  AutomationNotifier()
    : super(const AutomationState(rules: [], globalHistory: [])) {
    _loadTemplatesAndDefaults();
  }

  void _loadTemplatesAndDefaults() {
    const defaultRules = [
      AutomationRule(
        id: 'rule_morning',
        name: 'Morning Routine',
        description:
            'Prepare your day with calendar updates and weather feeds.',
        isActive: true,
        trigger: 'Time is 07:00 AM',
        conditions: ['Day is Weekday'],
        actions: [
          'Fetch Daily Brief',
          'Read Calendar events',
          'Stream morning news',
        ],
        history: [],
        isTemplate: true,
      ),
      AutomationRule(
        id: 'rule_driving',
        name: 'Driving Routine',
        description: 'Auto-enable focus mode and load navigations inside car.',
        isActive: false,
        trigger: 'Bluetooth connected to Tesla',
        conditions: ['Device speed > 10 km/h'],
        actions: [
          'Enable Driving Focus',
          'Open Maps to Office',
          'Read incoming SMS',
        ],
        history: [],
        isTemplate: true,
      ),
      AutomationRule(
        id: 'rule_meeting',
        name: 'Meeting Routine',
        description:
            'Silence notifications and prepare workspace automatically.',
        isActive: true,
        trigger: 'Calendar Event Starts',
        conditions: ['Event matches "Meeting"'],
        actions: [
          'Mute media sound',
          'Auto-reply: In a meeting',
          'Record audio notes',
        ],
        history: [],
        isTemplate: true,
      ),
      AutomationRule(
        id: 'rule_gym',
        name: 'Gym Routine',
        description: 'Auto-track workout statistics and launch audio beats.',
        isActive: false,
        trigger: 'Enter Gym Geofence',
        conditions: ['Time is between 5 PM and 8 PM'],
        actions: [
          'Launch Health app',
          'Activate workout focus',
          'Play Gym Beats playlist',
        ],
        history: [],
        isTemplate: true,
      ),
      AutomationRule(
        id: 'rule_study',
        name: 'Study Routine',
        description: 'Disable distractions and schedule deep workspace timers.',
        isActive: false,
        trigger: 'Focus mode toggled',
        conditions: ['Placed face down'],
        actions: [
          'Mute all socials',
          'Start pomodoro: 45m',
          'Play white noise sound',
        ],
        history: [],
        isTemplate: true,
      ),
      AutomationRule(
        id: 'rule_office',
        name: 'Office Routine',
        description: 'Connect project resources and sync desktop modules.',
        isActive: true,
        trigger: 'Connect to Office WiFi',
        conditions: ['SSID is "Office_Secure"'],
        actions: [
          'Sync Desktop repository',
          'Mount remote file servers',
          'Set status: Working',
        ],
        history: [],
        isTemplate: true,
      ),
      AutomationRule(
        id: 'rule_travel',
        name: 'Travel Routine',
        description: 'Pre-cache routing metrics and save device telemetry.',
        isActive: false,
        trigger: 'Roaming network active',
        conditions: ['Battery below 50%'],
        actions: [
          'Enable battery saver',
          'Pre-download local maps',
          'Sync travel itinerary',
        ],
        history: [],
        isTemplate: true,
      ),
      AutomationRule(
        id: 'rule_night',
        name: 'Night Routine',
        description:
            'Deactivate smart light rings and calibrate bedtime audio.',
        isActive: true,
        trigger: 'Time is 10:30 PM',
        conditions: ['Charging status is active'],
        actions: [
          'Turn off bedroom lights',
          'Enable bedtime focus',
          'Arm home security system',
        ],
        history: [],
        isTemplate: true,
      ),
    ];

    state = AutomationState(
      rules: defaultRules,
      globalHistory: [
        AutomationHistoryEntry(
          id: 'hist_init_1',
          executedAt: DateTime.now().subtract(const Duration(hours: 3)),
          status: 'Success',
          logMessage:
              'Morning Routine triggered automatically. 3 actions completed.',
        ),
        AutomationHistoryEntry(
          id: 'hist_init_2',
          executedAt: DateTime.now().subtract(const Duration(hours: 1)),
          status: 'Success',
          logMessage:
              'Meeting Routine triggered. Notifications muted successfully.',
        ),
      ],
    );
  }

  void toggleRule(String id) {
    state = state.copyWith(
      rules: state.rules.map((rule) {
        if (rule.id == id) {
          return rule.copyWith(isActive: !rule.isActive);
        }
        return rule;
      }).toList(),
    );
  }

  void triggerRuleManually(String id) {
    final ruleIndex = state.rules.indexWhere((r) => r.id == id);
    if (ruleIndex == -1) return;

    final rule = state.rules[ruleIndex];
    final historyId = 'hist_${DateTime.now().millisecondsSinceEpoch}';
    final entry = AutomationHistoryEntry(
      id: historyId,
      executedAt: DateTime.now(),
      status: 'Success',
      logMessage:
          'Manual run of "${rule.name}" triggered. ${rule.actions.length} actions executed successfully.',
    );

    final updatedHistory = List<AutomationHistoryEntry>.from(rule.history)
      ..insert(0, entry);
    final updatedRule = rule.copyWith(history: updatedHistory);

    state = state.copyWith(
      rules: state.rules.map((r) => r.id == id ? updatedRule : r).toList(),
      globalHistory: List<AutomationHistoryEntry>.from(state.globalHistory)
        ..insert(0, entry),
    );
  }

  void addCustomRule({
    required String name,
    required String description,
    required String trigger,
    required List<String> conditions,
    required List<String> actions,
  }) {
    final newId = 'rule_custom_${DateTime.now().millisecondsSinceEpoch}';
    final newRule = AutomationRule(
      id: newId,
      name: name,
      description: description,
      isActive: true,
      trigger: trigger,
      conditions: conditions,
      actions: actions,
      history: [],
      isTemplate: false,
    );

    state = state.copyWith(
      rules: List<AutomationRule>.from(state.rules)..add(newRule),
    );
  }

  void deleteRule(String id) {
    state = state.copyWith(
      rules: state.rules.where((r) => r.id != id).toList(),
    );
  }
}

// ============================================================================
// 4. OLD INTERFACE COMPATIBILITY (PRESERVED)
// ============================================================================

abstract class AutomationEngine {
  Future<void> executeAutomation(String id, List<AutomationAction> actions);
  Future<List<Map<String, dynamic>>> getExecutionHistory();
}

class SavaanAutomationEngine implements AutomationEngine {
  final List<Map<String, dynamic>> _history = [];

  @override
  Future<void> executeAutomation(
    String id,
    List<AutomationAction> actions,
  ) async {
    _history.add({
      'automationId': id,
      'executedAt': DateTime.now().toIso8601String(),
      'status': 'success',
      'action_count': actions.length,
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getExecutionHistory() async => _history;
}

// ============================================================================
// 5. SCHEDULER
// ============================================================================

abstract class IntelligenceScheduler {
  void scheduleTask(
    String taskId,
    DateTime executionTime,
    Future<void> Function() callback,
  );
  void cancelTask(String taskId);
}

class SavaanIntelligenceScheduler implements IntelligenceScheduler {
  final Map<String, Timer> _activeTimers = {};

  @override
  void scheduleTask(
    String taskId,
    DateTime executionTime,
    Future<void> Function() callback,
  ) {
    final delay = executionTime.difference(DateTime.now());
    if (delay.isNegative) return;

    final timer = Timer(delay, () async {
      await callback();
      cancelTask(taskId);
    });

    _activeTimers[taskId] = timer;
  }

  @override
  void cancelTask(String taskId) {
    _activeTimers.remove(taskId)?.cancel();
  }
}

// ============================================================================
// 6. RIVERPOD DI PROVIDERS
// ============================================================================

final workflowEngineProvider =
    StateNotifierProvider<SavaanWorkflowEngine, ActiveWorkflowMode?>((ref) {
      return SavaanWorkflowEngine();
    });

final automationEngineProvider = Provider<AutomationEngine>((ref) {
  return SavaanAutomationEngine();
});

final intelligenceSchedulerProvider = Provider<IntelligenceScheduler>((ref) {
  return SavaanIntelligenceScheduler();
});

final automationNotifierProvider =
    StateNotifierProvider<AutomationNotifier, AutomationState>((ref) {
      return AutomationNotifier();
    });
