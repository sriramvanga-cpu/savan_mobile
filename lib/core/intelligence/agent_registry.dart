import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Base interface for all future intelligence agents in Savaan.
abstract class AIAgent {
  /// Unique identifier of the agent.
  String get id;

  /// Purpose or role statement of the agent.
  String get role;

  /// Executes an input command and returns structured results.
  Future<Map<String, dynamic>> execute(
    Map<String, dynamic> context,
    String prompt,
  );
}

// ============================================================================
// INDIVIDUAL AGENT INTERFACES
// ============================================================================

abstract class CodingAgent implements AIAgent {}

abstract class VisionAgent implements AIAgent {}

abstract class PlannerAgent implements AIAgent {}

abstract class MemoryAgent implements AIAgent {}

abstract class AutomationAgent implements AIAgent {}

abstract class CalendarAgent implements AIAgent {}

abstract class TravelAgent implements AIAgent {}

abstract class HealthAgent implements AIAgent {}

abstract class ResearchAgent implements AIAgent {}

abstract class SearchAgent implements AIAgent {}

abstract class ConversationAgent implements AIAgent {}

abstract class NotificationAgent implements AIAgent {}

abstract class VoiceAgent implements AIAgent {}

abstract class NavigationAgent implements AIAgent {}

// ============================================================================
// AGENT REGISTRY MANAGER
// ============================================================================

/// Registry holding all active AI agents.
class AgentRegistry {
  final Map<String, AIAgent> _agents = {};

  /// Registers an agent into the runtime environment.
  void registerAgent(AIAgent agent) {
    _agents[agent.id] = agent;
  }

  /// Retrieves a registered agent by ID.
  AIAgent? getAgent(String id) {
    return _agents[id];
  }

  /// Lists all registered agents.
  List<AIAgent> listAgents() => _agents.values.toList();
}

/// Provider to access the [AgentRegistry].
final agentRegistryProvider = Provider<AgentRegistry>((ref) {
  return AgentRegistry();
});
