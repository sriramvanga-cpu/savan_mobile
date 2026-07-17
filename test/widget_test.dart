// ignore_for_file: unused_import
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:savaan_mobile/main.dart';
import 'package:savaan_mobile/core/services/storage_service.dart';
import 'package:savaan_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:savaan_mobile/core/ambient/ambient_engine.dart';
import 'package:savaan_mobile/core/repositories/repository_interfaces.dart';
import 'package:savaan_mobile/core/repositories/repository_providers.dart';

// Lightweight finite-stream repository mocks to prevent orphaned timers in tests
class MockDeviceRepositoryForTest implements DeviceRepository {
  @override
  Future<List<Map<String, dynamic>>> getConnectedDevices() async => [];

  @override
  Stream<int> watchBatteryLevel() => Stream.value(84);

  @override
  Stream<bool> watchIsCharging() => Stream.value(false);

  @override
  Future<Map<String, dynamic>> getHardwareInfo() async => {
        'osVersion': 'macOS 14.0',
        'deviceModel': 'MacBook Pro',
        'screenWidth': 2560,
        'screenHeight': 1600,
        'devicePixelRatio': 2.0,
        'storageCapacity': '512 GB',
        'memoryLimit': '16 GB',
      };
}

class MockLocationRepositoryForTest implements LocationRepository {
  @override
  Future<Map<String, dynamic>> getTrafficConditions(
    double lat,
    double lng,
  ) async => {};

  @override
  Stream<Map<String, dynamic>> watchLocation() =>
      Stream.value({'latitude': 34.0259, 'longitude': -118.7798});
}

void main() {
  testWidgets('App dashboard smoke test', (WidgetTester tester) async {
    // 1. Load mock environment configurations for the test run
    dotenv.testLoad(
      fileInput: '''
APP_ENV=development
API_BASE_URL=https://api.savaan.dev/v1
API_TIMEOUT_CONNECT=30000
API_TIMEOUT_RECEIVE=30000
ANALYTICS_ENABLED=false
ANALYTICS_PROVIDER=mock
SECURE_STORAGE_KEY=test_secure_key
''',
    );

    // 2. Inject mock SharedPreferences values prior to mounting the widget tree
    SharedPreferences.setMockInitialValues({
      'user_theme_preference': 'ThemeMode.light',
    });
    final sharedPrefs = await SharedPreferences.getInstance();

    // 3. Pump the root widget wrapped with Riverpod ProviderScope.
    //    Override all infinite-stream and timer providers with finite test doubles so
    //    the test framework does not fail with "Timer is still pending".
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(sharedPrefs),

          // Override the repositories directly to bypass mock service infinite timers
          deviceRepositoryProvider.overrideWithValue(
            MockDeviceRepositoryForTest(),
          ),
          locationRepositoryProvider.overrideWithValue(
            MockLocationRepositoryForTest(),
          ),

          // Replace the live-battery stream with a finite single-value stream
          batteryProvider.overrideWith((ref) => Stream.value(84)),
          // Replace the live-weather stream with a finite single-value stream
          weatherProvider.overrideWith(
            (ref) => Stream.value(<String, dynamic>{
              'location': 'Malibu, CA',
              'temperature': 27.0,
              'condition': 'Clear Ambient',
              'humidity': 62.0,
              'wind_speed': 8.4,
            }),
          ),
          // Replace the live-clock stream with a finite single-value stream
          clockProvider.overrideWith(
            (ref) => Stream.value(DateTime(2026, 7, 14, 16, 0, 0)),
          ),
          // Override the AmbientEngine to disable the 10-second periodic timer in tests
          ambientEngineProvider.overrideWith(
            (ref) => AmbientEngine(ref, enableTimer: false),
          ),
        ],
        child: const SavaanApp(),
      ),
    );

    // 4. Allow async providers to resolve and first-frame animations to render.
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    // 5. Verify the Command Center renders its telemetry label.
    //    The Phase 3 dashboard shows 'SAVAAN AMBIENT INTELLIGENCE'
    //    inside the HeroOrbSection telemetry header.
    expect(find.text('SAVAAN AMBIENT INTELLIGENCE'), findsOneWidget);

    // 6. Explicitly unmount and dispose the widget tree to cancel subscriptions and timers
    await tester.pumpWidget(Container());
    await tester.pumpAndSettle();
  }, timeout: const Timeout(Duration(seconds: 30)));
}
