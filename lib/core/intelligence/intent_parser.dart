import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Base class representing structured intent classifications.
abstract class UserIntent {
  final String rawPrompt;
  const UserIntent(this.rawPrompt);
}

// ============================================================================
// CONCRETE COMMAND INTENTS
// ============================================================================

class CallIntent extends UserIntent {
  final String contactName;
  CallIntent({required String rawPrompt, required this.contactName})
    : super(rawPrompt);
}

class OpenCalendarIntent extends UserIntent {
  OpenCalendarIntent({required String rawPrompt}) : super(rawPrompt);
}

class NavigateIntent extends UserIntent {
  final String destination;
  NavigateIntent({required String rawPrompt, required this.destination})
    : super(rawPrompt);
}

class StartRecordingIntent extends UserIntent {
  StartRecordingIntent({required String rawPrompt}) : super(rawPrompt);
}

class ResumeProjectIntent extends UserIntent {
  final String? projectId;
  ResumeProjectIntent({required String rawPrompt, this.projectId})
    : super(rawPrompt);
}

class ReadNotificationsIntent extends UserIntent {
  ReadNotificationsIntent({required String rawPrompt}) : super(rawPrompt);
}

class UnknownIntent extends UserIntent {
  UnknownIntent({required String rawPrompt}) : super(rawPrompt);
}

// ============================================================================
// INTENT PARSER GATEWAY
// ============================================================================

class IntentParser {
  /// Parses raw text strings into structured intent configurations using pattern matching.
  UserIntent parse(String text) {
    final cleanText = text.trim().toLowerCase();

    if (cleanText.startsWith('call ')) {
      final contact = text.substring(5).trim();
      return CallIntent(rawPrompt: text, contactName: contact);
    } else if (cleanText == 'open calendar' || cleanText == 'show calendar') {
      return OpenCalendarIntent(rawPrompt: text);
    } else if (cleanText.startsWith('navigate ')) {
      final destination = text.substring(9).trim();
      return NavigateIntent(rawPrompt: text, destination: destination);
    } else if (cleanText == 'start recording' || cleanText == 'record audio') {
      return StartRecordingIntent(rawPrompt: text);
    } else if (cleanText.contains('continue my project') ||
        cleanText.contains('continue project') ||
        cleanText.startsWith('resume project')) {
      return ResumeProjectIntent(rawPrompt: text);
    } else if (cleanText.contains('read notification') ||
        cleanText == 'notifications') {
      return ReadNotificationsIntent(rawPrompt: text);
    }

    return UnknownIntent(rawPrompt: text);
  }
}

/// Provider to access the [IntentParser].
final intentParserProvider = Provider((ref) => IntentParser());
