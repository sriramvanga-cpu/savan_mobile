import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'logging_service.dart';

/// Semantic network connection states.
enum ConnectivityStatus { connected, offline, slowConnection }

/// Listens to network connectivity changes using connectivity_plus.
class ConnectivityNotifier extends StateNotifier<ConnectivityStatus> {
  final LoggingService _logger;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final Connectivity _connectivity = Connectivity();

  ConnectivityNotifier(this._logger) : super(ConnectivityStatus.connected) {
    _initConnectivity();
  }

  Future<void> _initConnectivity() async {
    try {
      // Check current connection status
      final results = await _connectivity.checkConnectivity();
      _updateState(results);
    } catch (e, stack) {
      _logger.error(
        'CONNECTIVITY: Failed to initialize check status',
        e,
        stack,
      );
    }

    // Subscribe to network changes stream
    _subscription = _connectivity.onConnectivityChanged.listen((
      List<ConnectivityResult> results,
    ) {
      _updateState(results);
    });
  }

  void _updateState(List<ConnectivityResult> results) {
    // If the list is empty or contains only none, we are offline
    if (results.isEmpty || results.contains(ConnectivityResult.none)) {
      _logger.warning('CONNECTIVITY: Platform reported offline status');
      state = ConnectivityStatus.offline;
    } else {
      _logger.info('CONNECTIVITY: Connection restored: $results');
      state = ConnectivityStatus.connected;
    }
  }

  /// Explicit trigger to force connection health checks (reconnect simulation)
  Future<void> retryConnectionCheck() async {
    _logger.info('CONNECTIVITY: Manually triggering connection check');
    final results = await _connectivity.checkConnectivity();
    _updateState(results);
  }

  /// Simulates a slow connection state for testing UI overlays
  void simulateSlowConnection(bool active) {
    if (active) {
      _logger.warning('CONNECTIVITY: Simulating SLOW NETWORK connection');
      state = ConnectivityStatus.slowConnection;
    } else {
      retryConnectionCheck();
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// Provider managing active network connectivity state.
final connectivityProvider =
    StateNotifierProvider<ConnectivityNotifier, ConnectivityStatus>((ref) {
      final logger = ref.watch(loggingServiceProvider);
      return ConnectivityNotifier(logger);
    });
