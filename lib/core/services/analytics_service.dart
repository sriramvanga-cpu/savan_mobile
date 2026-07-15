import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/env_config.dart';
import 'logging_service.dart';

/// Abstract interface for analytics following the Dependency Inversion Principle.
abstract class AnalyticsService {
  Future<void> logEvent(String name, {Map<String, dynamic>? parameters});
  Future<void> setUserProperty(String name, String value);
  Future<void> setUserId(String? id);
  Future<void> reset();
}

/// Concrete implementation of [AnalyticsService] that outputs analytics data
/// to the logging console, ideal for local development, testing, and debugging.
class MockAnalyticsService implements AnalyticsService {
  final LoggingService _logger;

  MockAnalyticsService(this._logger);

  @override
  Future<void> logEvent(String name, {Map<String, dynamic>? parameters}) async {
    _logger.info('Analytics Event: $name | Parameters: $parameters');
  }

  @override
  Future<void> setUserProperty(String name, String value) async {
    _logger.info('Analytics User Property: $name = $value');
  }

  @override
  Future<void> setUserId(String? id) async {
    _logger.info('Analytics User ID set to: $id');
  }

  @override
  Future<void> reset() async {
    _logger.info('Analytics reset session');
  }
}

/// Provider that returns the configured analytics service.
final analyticsServiceProvider = Provider<AnalyticsService>((ref) {
  final logger = ref.watch(loggingServiceProvider);
  final isEnabled = EnvConfig.analyticsEnabled;

  if (!isEnabled) {
    // If disabled, we still return the mock to prevent null-checks in UI,
    // but the actual production implementation would just ignore events or we can return a no-op service.
    return NoOpAnalyticsService();
  }

  // Choose the analytics provider based on config
  switch (EnvConfig.analyticsProvider) {
    case 'mock':
    default:
      return MockAnalyticsService(logger);
  }
});

/// A No-Operation implementation of [AnalyticsService] to discard events when analytics are disabled.
class NoOpAnalyticsService implements AnalyticsService {
  @override
  Future<void> logEvent(
    String name, {
    Map<String, dynamic>? parameters,
  }) async {}

  @override
  Future<void> setUserProperty(String name, String value) async {}

  @override
  Future<void> setUserId(String? id) async {}

  @override
  Future<void> reset() async {}
}
