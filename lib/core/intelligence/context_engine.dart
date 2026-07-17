import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/repository_providers.dart';
import '../services/connectivity_service.dart';
import 'session_manager.dart';

/// Global data snapshot of all environmental and application context states.
class SavaanContext {
  final String currentRoute;
  final String currentUser;
  final String? currentProjectId;
  final ConnectivityStatus networkStatus;
  final int batteryLevel;
  final bool isCharging;
  final DateTime timestamp;
  final Map<String, double> coordinates;
  final List<String> runningSessionIds;
  final String? activeCalendarEvent;

  const SavaanContext({
    required this.currentRoute,
    required this.currentUser,
    this.currentProjectId,
    required this.networkStatus,
    required this.batteryLevel,
    required this.isCharging,
    required this.timestamp,
    required this.coordinates,
    required this.runningSessionIds,
    this.activeCalendarEvent,
  });
}

/// Aggregates system metrics, router locations, and local sensor streams.
class ContextEngine extends StateNotifier<SavaanContext> {
  final Ref _ref;

  ContextEngine(this._ref)
    : super(
        SavaanContext(
          currentRoute: '/',
          currentUser: 'Tony Stark',
          networkStatus: ConnectivityStatus.connected,
          batteryLevel: 100,
          isCharging: false,
          timestamp: DateTime.now(),
          coordinates: {'lat': 34.0259, 'lng': -118.7798},
          runningSessionIds: [],
        ),
      ) {
    _startObservers();
  }

  void _startObservers() {
    // 1. Observe network changes
    _ref.listen(connectivityProvider, (prev, next) {
      state = _updateWith(network: next);
    });

    // 2. Observe active sessions
    _ref.listen(sessionManagerProvider, (prev, next) {
      final ids = next.values.map((s) => s.sessionId).toList();
      state = _updateWith(sessions: ids);
    });

    // 3. Observe device battery level streams
    _ref.read(deviceRepositoryProvider).watchBatteryLevel().listen((level) {
      state = _updateWith(battery: level);
    });

    // Observe device charging stream
    _ref.read(deviceRepositoryProvider).watchIsCharging().listen((charging) {
      state = _updateWith(charging: charging);
    });

    // 4. Observe geographic coordinates streams
    _ref.read(locationRepositoryProvider).watchLocation().listen((loc) {
      final lat = (loc['latitude'] as num?)?.toDouble() ?? 34.0259;
      final lng = (loc['longitude'] as num?)?.toDouble() ?? -118.7798;
      state = _updateWith(coords: {'lat': lat, 'lng': lng});
    });
  }

  SavaanContext _updateWith({
    String? route,
    String? project,
    ConnectivityStatus? network,
    int? battery,
    bool? charging,
    List<String>? sessions,
    Map<String, double>? coords,
    String? calendarEvent,
  }) {
    return SavaanContext(
      currentRoute: route ?? state.currentRoute,
      currentUser: state.currentUser,
      currentProjectId: project ?? state.currentProjectId,
      networkStatus: network ?? state.networkStatus,
      batteryLevel: battery ?? state.batteryLevel,
      isCharging: charging ?? state.isCharging,
      timestamp: DateTime.now(),
      coordinates: coords ?? state.coordinates,
      runningSessionIds: sessions ?? state.runningSessionIds,
      activeCalendarEvent: calendarEvent ?? state.activeCalendarEvent,
    );
  }

  /// Explicitly updates the router path within the Context Engine (e.g. from GoRouter navigation observers)
  void updateRoute(String route) {
    state = _updateWith(route: route);
  }

  /// Explicitly sets the active project coordinate
  void updateProject(String? projectId) {
    state = _updateWith(project: projectId);
  }
}

/// Provider to access the [ContextEngine].
final contextEngineProvider =
    StateNotifierProvider<ContextEngine, SavaanContext>((ref) {
      return ContextEngine(ref);
    });
