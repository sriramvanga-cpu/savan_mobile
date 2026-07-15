import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Class containing all configuration variables loaded from the `.env` file.
/// Follows the Single Responsibility Principle by only managing environment loading and retrieval.
class EnvConfig {
  EnvConfig._();

  /// Loads the environmental variables from the `.env` file.
  static Future<void> initialize() async {
    await dotenv.load(fileName: '.env');
  }

  /// App Environment name (e.g., 'development', 'staging', 'production')
  static String get appEnv => dotenv.get('APP_ENV', fallback: 'development');

  /// Base API URL for network requests
  static String get apiBaseUrl =>
      dotenv.get('API_BASE_URL', fallback: 'https://api.savaan.dev/v1');

  /// Connection timeout in milliseconds
  static int get apiTimeoutConnect =>
      int.parse(dotenv.get('API_TIMEOUT_CONNECT', fallback: '30000'));

  /// Response receipt timeout in milliseconds
  static int get apiTimeoutReceive =>
      int.parse(dotenv.get('API_TIMEOUT_RECEIVE', fallback: '30000'));

  /// Flag to enable/disable analytics reporting
  static bool get analyticsEnabled =>
      dotenv.get('ANALYTICS_ENABLED', fallback: 'false').toLowerCase() ==
      'true';

  /// Selected Analytics Provider (e.g., 'mock', 'firebase', 'mixpanel')
  static String get analyticsProvider =>
      dotenv.get('ANALYTICS_PROVIDER', fallback: 'mock');

  /// Local secure storage database key (used for Hive database encryption)
  static String get secureStorageKey =>
      dotenv.get('SECURE_STORAGE_KEY', fallback: '');

  /// Flag to enable/disable mock services layer
  static bool get useMockData =>
      dotenv.get('USE_MOCK_DATA', fallback: 'true').toLowerCase() == 'true';
}
