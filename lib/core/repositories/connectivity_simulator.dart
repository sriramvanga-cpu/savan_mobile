import 'dart:math';
import '../services/connectivity_service.dart';

/// Exceptions matching standard network failure scenarios.
class NetworkTimeoutException implements Exception {
  final String message;
  NetworkTimeoutException(this.message);
  @override
  String toString() => 'NetworkTimeoutException: $message';
}

class ServerException implements Exception {
  final int statusCode;
  final String message;
  ServerException(this.statusCode, this.message);
  @override
  String toString() => 'ServerException ($statusCode): $message';
}

class UnauthorizedException implements Exception {
  final String message;
  UnauthorizedException(this.message);
  @override
  String toString() => 'UnauthorizedException: $message';
}

/// Simulated gateway for REST and socket data latency/anomalies.
class NetworkSimulator {
  NetworkSimulator._();

  static final _random = Random();

  /// Simulates latency, timeouts, offlines, or server errors based on current connectivity status
  /// and custom error settings.
  static Future<void> simulate({
    required ConnectivityStatus connectionStatus,
    double failureRate = 0.0, // 0.0 to 1.0
  }) async {
    // 1. Simulate Latency (between 100ms and 600ms)
    final delayMs = 100 + _random.nextInt(500);
    await Future.delayed(Duration(milliseconds: delayMs));

    // 2. Handle Offline Mode
    if (connectionStatus == ConnectivityStatus.offline) {
      throw ServerException(503, 'Service unavailable (Offline mode active).');
    }

    // 3. Handle Slow Connection Latency Additions
    if (connectionStatus == ConnectivityStatus.slowConnection) {
      await Future.delayed(const Duration(milliseconds: 1500));
    }

    // 4. Simulate Failure Rate
    if (failureRate > 0 && _random.nextDouble() < failureRate) {
      final errorType = _random.nextInt(4);
      switch (errorType) {
        case 0:
          throw NetworkTimeoutException('Connection timed out after 30000ms.');
        case 1:
          throw ServerException(500, 'Internal Server Error (Simulated 500).');
        case 2:
          throw UnauthorizedException(
            'Authentication token expired (Simulated 401).',
          );
        case 3:
          throw ServerException(
            404,
            'Requested telemetry node not found (Simulated 404).',
          );
      }
    }
  }
}
