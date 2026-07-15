// ============================================================================
// VOICE STATES
// ============================================================================
enum VoiceState {
  idle,
  listening,
  thinking,
  speaking,
  searching,
  paused,
  offline,
  error,
}

// ============================================================================
// SPEECH TIMELINE ITEM
// ============================================================================
class SpeechTimelineItem {
  final String id;
  final String description;
  final DateTime timestamp;
  final String
  eventType; // e.g. "WAKE_WORD", "USER_SPEECH", "ASSISTANT_SPEECH", "SESSION_END"

  const SpeechTimelineItem({
    required this.id,
    required this.description,
    required this.timestamp,
    required this.eventType,
  });
}

// ============================================================================
// VOICE SESSION
// ============================================================================
class VoiceSession {
  final String sessionId;
  final DateTime startTime;
  final DateTime? endTime;
  final List<String> transcript;
  final bool isContinuous;

  const VoiceSession({
    required this.sessionId,
    required this.startTime,
    this.endTime,
    required this.transcript,
    required this.isContinuous,
  });

  VoiceSession copyWith({
    String? sessionId,
    DateTime? startTime,
    DateTime? endTime,
    List<String>? transcript,
    bool? isContinuous,
  }) {
    return VoiceSession(
      sessionId: sessionId ?? this.sessionId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      transcript: transcript ?? this.transcript,
      isContinuous: isContinuous ?? this.isContinuous,
    );
  }
}

// ============================================================================
// CONVERSATION MESSAGE
// ============================================================================
class VoiceMessage {
  final String id;
  final String sender; // "user" or "assistant"
  final String text;
  final DateTime? timestamp;
  final bool isStreaming;

  // Rich conversation details (Phase 7)
  final String? reasoning;
  final List<String>?
  attachments; // Formatted as "type:path" (e.g. "image:photo.png", "file:notes.txt")
  final List<String>? contextChips;
  final bool isCard;

  const VoiceMessage({
    required this.id,
    required this.sender,
    required this.text,
    this.timestamp,
    this.isStreaming = false,
    this.reasoning,
    this.attachments,
    this.contextChips,
    this.isCard = false,
  });

  VoiceMessage copyWith({
    String? id,
    String? sender,
    String? text,
    DateTime? timestamp,
    bool? isStreaming,
    String? reasoning,
    List<String>? attachments,
    List<String>? contextChips,
    bool? isCard,
  }) {
    return VoiceMessage(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
      isStreaming: isStreaming ?? this.isStreaming,
      reasoning: reasoning ?? this.reasoning,
      attachments: attachments ?? this.attachments,
      contextChips: contextChips ?? this.contextChips,
      isCard: isCard ?? this.isCard,
    );
  }
}
