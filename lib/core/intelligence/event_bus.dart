import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Base class for all event payloads transiting through Savaan's Event Bus.
abstract class SavaanEvent {
  DateTime get timestamp;
}

// ============================================================================
// CONCRETE EVENTS
// ============================================================================

class UserLoggedInEvent extends SavaanEvent {
  final String userId;
  UserLoggedInEvent(this.userId);
  @override
  final DateTime timestamp = DateTime.now();
}

class VoiceStartedEvent extends SavaanEvent {
  @override
  final DateTime timestamp = DateTime.now();
}

class VoiceStoppedEvent extends SavaanEvent {
  @override
  final DateTime timestamp = DateTime.now();
}

class MemoryCreatedEvent extends SavaanEvent {
  final String memoryId;
  MemoryCreatedEvent(this.memoryId);
  @override
  final DateTime timestamp = DateTime.now();
}

class ReminderTriggeredEvent extends SavaanEvent {
  final String reminderId;
  ReminderTriggeredEvent(this.reminderId);
  @override
  final DateTime timestamp = DateTime.now();
}

class NotificationReceivedEvent extends SavaanEvent {
  final String notificationId;
  NotificationReceivedEvent(this.notificationId);
  @override
  final DateTime timestamp = DateTime.now();
}

class CameraOpenedEvent extends SavaanEvent {
  @override
  final DateTime timestamp = DateTime.now();
}

class AutomationStartedEvent extends SavaanEvent {
  final String automationId;
  AutomationStartedEvent(this.automationId);
  @override
  final DateTime timestamp = DateTime.now();
}

class ProjectOpenedEvent extends SavaanEvent {
  final String projectId;
  ProjectOpenedEvent(this.projectId);
  @override
  final DateTime timestamp = DateTime.now();
}

// ============================================================================
// EVENT BUS CONTROLLER
// ============================================================================

/// Reactive Event Bus providing decoupled pub/sub communication channels.
class EventBus {
  final StreamController<SavaanEvent> _controller =
      StreamController<SavaanEvent>.broadcast();

  /// Publish a new event to the bus.
  void publish(SavaanEvent event) {
    _controller.add(event);
  }

  /// Listen to all events transiting through the bus.
  Stream<SavaanEvent> get onAny => _controller.stream;

  /// Listen to events of a specific type [T].
  Stream<T> on<T extends SavaanEvent>() {
    return _controller.stream.where((event) => event is T).cast<T>();
  }

  /// Clean up stream controllers.
  void dispose() {
    _controller.close();
  }
}

/// Provider to access the [EventBus] globally.
final eventBusProvider = Provider<EventBus>((ref) {
  final bus = EventBus();
  ref.onDispose(() => bus.dispose());
  return bus;
});
