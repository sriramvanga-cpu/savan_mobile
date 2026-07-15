import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/repository_providers.dart';

/// Central gateway contract to dispatch actions to device hardware and features subsystems.
abstract class ActionDispatcher {
  Future<void> dispatchCamera();
  Future<void> dispatchVoice();
  Future<void> dispatchFiles();
  Future<void> dispatchMemory();
  Future<void> dispatchSearch(String query);
  Future<void> dispatchCalendar();
  Future<void> dispatchMaps(String destination);
  Future<void> dispatchWeather();
  Future<void> dispatchBrowser(String url);
  Future<void> dispatchNotifications();
  Future<void> dispatchAutomation(String automationId);
  Future<void> dispatchSettings();
  Future<void> dispatchProjects();
  Future<void> dispatchEmail();
  Future<void> dispatchTasks();
  Future<void> dispatchDesktopSync();
}

/// Concrete dispatcher that hooks up features repositories.
class SavaanActionDispatcher implements ActionDispatcher {
  final Ref _ref;

  SavaanActionDispatcher(this._ref);

  @override
  Future<void> dispatchCamera() async {}

  @override
  Future<void> dispatchVoice() async {}

  @override
  Future<void> dispatchFiles() async {
    await _ref.read(fileRepositoryProvider).getSystemFiles();
  }

  @override
  Future<void> dispatchMemory() async {
    await _ref.read(memoryRepositoryProvider).getMemories();
  }

  @override
  Future<void> dispatchSearch(String query) async {
    await _ref.read(searchRepositoryProvider).searchTelemetry(query);
  }

  @override
  Future<void> dispatchCalendar() async {
    await _ref.read(calendarRepositoryProvider).getEvents();
  }

  @override
  Future<void> dispatchMaps(String destination) async {
    await _ref
        .read(locationRepositoryProvider)
        .getTrafficConditions(34.0259, -118.7798);
  }

  @override
  Future<void> dispatchWeather() async {
    await _ref.read(weatherRepositoryProvider).getWeather(34.0259, -118.7798);
  }

  @override
  Future<void> dispatchBrowser(String url) async {}

  @override
  Future<void> dispatchNotifications() async {
    await _ref.read(notificationRepositoryProvider).getNotifications();
  }

  @override
  Future<void> dispatchAutomation(String automationId) async {
    await _ref
        .read(automationRepositoryProvider)
        .triggerAutomation(automationId);
  }

  @override
  Future<void> dispatchSettings() async {}

  @override
  Future<void> dispatchProjects() async {
    await _ref.read(projectRepositoryProvider).getProjects();
  }

  @override
  Future<void> dispatchEmail() async {
    await _ref.read(emailRepositoryProvider).getEmails();
  }

  @override
  Future<void> dispatchTasks() async {
    await _ref.read(taskRepositoryProvider).getTasks();
  }

  @override
  Future<void> dispatchDesktopSync() async {}
}

/// Provider to access the [ActionDispatcher].
final actionDispatcherProvider = Provider<ActionDispatcher>((ref) {
  return SavaanActionDispatcher(ref);
});
