import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Active session classification types.
enum SessionType { user, conversation, voice, camera, automation, desktop }

/// Structured details regarding a running session.
class SavaanSession {
  final String sessionId;
  final SessionType type;
  final DateTime startTime;
  final Map<String, dynamic> metadata;

  const SavaanSession({
    required this.sessionId,
    required this.type,
    required this.startTime,
    required this.metadata,
  });

  SavaanSession copyWith({
    String? sessionId,
    SessionType? type,
    DateTime? startTime,
    Map<String, dynamic>? metadata,
  }) {
    return SavaanSession(
      sessionId: sessionId ?? this.sessionId,
      type: type ?? this.type,
      startTime: startTime ?? this.startTime,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// Manages all running session states within the intelligence engine shell.
class SessionManager extends StateNotifier<Map<SessionType, SavaanSession>> {
  SessionManager() : super({});

  /// Initializes a new session of the designated type
  void startSession(
    SessionType type, {
    Map<String, dynamic> metadata = const {},
  }) {
    final session = SavaanSession(
      sessionId: 'sess_${type.name}_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      startTime: DateTime.now(),
      metadata: metadata,
    );
    state = {...state, type: session};
  }

  /// Closes an active session of the designated type
  void endSession(SessionType type) {
    final updated = Map<SessionType, SavaanSession>.from(state);
    updated.remove(type);
    state = updated;
  }

  /// Checks if a session is currently running
  bool isActive(SessionType type) => state.containsKey(type);

  /// Fetch active session metadata
  SavaanSession? getSession(SessionType type) => state[type];
}

/// Provider to access the [SessionManager].
final sessionManagerProvider =
    StateNotifierProvider<SessionManager, Map<SessionType, SavaanSession>>((
      ref,
    ) {
      return SessionManager();
    });
