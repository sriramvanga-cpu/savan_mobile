import 'dart:async';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:savaan_mobile/features/settings/presentation/screens/settings_screen.dart';
import 'package:savaan_mobile/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:savaan_mobile/features/vision/presentation/screens/vision_screen.dart';
import 'package:savaan_mobile/core/repositories/rest_repositories.dart';
import 'package:savaan_mobile/core/repositories/websocket_repositories.dart';
import 'package:savaan_mobile/core/services/network_service.dart';
import 'package:savaan_mobile/core/repositories/repository_providers.dart';
import 'package:savaan_mobile/core/services/storage_service.dart';
import 'package:savaan_mobile/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:savaan_mobile/core/ambient/ambient_engine.dart';
import 'package:savaan_mobile/core/vision/vision_engine.dart';
import 'widget_test.dart';

class MockNetworkServiceForTest implements NetworkService {
  @override
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
      statusCode: 200,
    );
  }

  @override
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
      statusCode: 200,
    );
  }

  @override
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
      statusCode: 200,
    );
  }

  @override
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return Response<T>(
      requestOptions: RequestOptions(path: path),
      data: <String, dynamic>{} as T,
      statusCode: 200,
    );
  }
}

void main() {
  group('Comprehensive Features Verification Test Suite', () {
    late SharedPreferences sharedPrefs;

    setUpAll(() async {
      SharedPreferences.setMockInitialValues({
        'user_theme_preference': 'ThemeMode.light',
      });
      sharedPrefs = await SharedPreferences.getInstance();
    });

    List<Override> getCommonOverrides() => [
          sharedPreferencesProvider.overrideWithValue(sharedPrefs),
          deviceRepositoryProvider.overrideWithValue(MockDeviceRepositoryForTest()),
          locationRepositoryProvider.overrideWithValue(MockLocationRepositoryForTest()),
          batteryProvider.overrideWith((ref) => Stream.value(84)),
          weatherProvider.overrideWith(
            (ref) => Stream.value(<String, dynamic>{
              'location': 'Malibu, CA',
              'temperature': 27.0,
              'condition': 'Clear Ambient',
              'humidity': 62.0,
              'wind_speed': 8.4,
            }),
          ),
          clockProvider.overrideWith(
            (ref) => Stream.value(DateTime(2026, 7, 14, 16, 0, 0)),
          ),
          ambientEngineProvider.overrideWith(
            (ref) => AmbientEngine(ref, enableTimer: false),
          ),
          visionEngineProvider.overrideWith(
            (ref) => VisionEngine(ref, enableTimer: false),
          ),
        ];

    // 1. Settings Row Overflow Protection & System Telemetry Panel
    testWidgets(
      'SettingsScreen renders without overflow on high textScaleFactor (settings-overflow-fix) and displays Telemetry Panel (system-telemetry-collector)',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(360, 800));
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() async {
          await tester.binding.setSurfaceSize(null);
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: getCommonOverrides(),
            child: MediaQuery(
              data: const MediaQueryData(
                textScaler: TextScaler.linear(1.8), // High text scale factor
              ),
              child: const MaterialApp(
                home: SettingsScreen(),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Verify System Diagnostics Panel is displayed at top (system-telemetry-collector)
        expect(find.textContaining('SYSTEM DIAGNOSTICS'), findsOneWidget);
        expect(find.textContaining('macOS 14.0'), findsOneWidget);

        // Scroll down ListView to bring visual customization items onto screen
        await tester.drag(find.byType(ListView), const Offset(0, -600));
        await tester.pump(const Duration(milliseconds: 200));

        // Verify config rows wrap cleanly without RenderFlex overflow (settings-overflow-fix)
        expect(find.text('DARK DESIGN PROTOCOL'), findsOneWidget);
        expect(find.text('HIGH CONTRAST INTERFACE'), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Clean unmount without pumpAndSettle to avoid hanging on any remaining background timers
        await tester.pumpWidget(Container());
        await tester.pump(const Duration(milliseconds: 100));
      },
    );

    // 2. Dashboard Safe-Area & Notch Clearance
    testWidgets(
      'DashboardScreen renders cleanly with bottom notch safe-area padding without overflow (dashboard-safe-area)',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: getCommonOverrides(),
            child: const MediaQuery(
              data: MediaQueryData(
                padding: EdgeInsets.only(bottom: 34.0), // Simulated iOS home indicator notch
              ),
              child: MaterialApp(
                home: DashboardScreen(),
              ),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Verify screen built cleanly without layout errors or overlap exceptions
        expect(tester.takeException(), isNull);

        // Clean unmount without pumpAndSettle to avoid hanging on any remaining background timers
        await tester.pumpWidget(Container());
        await tester.pump(const Duration(milliseconds: 100));
      },
    );

    // 3. Vision Screen Responsive Aspect Ratio
    testWidgets(
      'VisionScreen constrains aspect ratio properly on wide desktop viewports (vision-desktop-aspect-ratio)',
      (WidgetTester tester) async {
        await tester.binding.setSurfaceSize(const Size(1600, 900));
        tester.view.physicalSize = const Size(1600, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() async {
          await tester.binding.setSurfaceSize(null);
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ProviderScope(
            overrides: getCommonOverrides(),
            child: const MaterialApp(
              home: VisionScreen(),
            ),
          ),
        );

        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Verify wide viewport layout bounds (ConstrainedBox & AspectRatio) are applied cleanly without layout errors
        expect(find.byType(ConstrainedBox), findsWidgets);
        expect(find.byType(AspectRatio), findsWidgets);
        expect(find.byType(ClipRect), findsWidgets);
        expect(tester.takeException(), isNull);

        // Clean unmount without pumpAndSettle to avoid hanging on any remaining background timers
        await tester.pumpWidget(Container());
        await tester.pump(const Duration(milliseconds: 100));
      },
    );

    // 4. REST & WebSocket Repository Bridge Fallback
    test('REST & WebSocket Repositories do NOT throw UnimplementedError across transport boundaries (repository-bridge-fallback)', () async {
      final network = MockNetworkServiceForTest();

      final restWeather = RestWeatherRepository(network);
      final restVoice = RestVoiceRepository(network);
      final restMemory = RestMemoryRepository(network);
      final restDevice = RestDeviceRepository(network);
      final restLocation = RestLocationRepository(network);

      final wsWeather = WebSocketWeatherRepository(restWeather);
      final wsVoice = WebSocketVoiceRepository(restVoice);

      // Verify watch* on RestRepositories return valid fallback streams (not UnimplementedError)
      expect(() => restWeather.watchWeather(34.0, -118.0), returnsNormally);
      expect(() => restVoice.watchConversationResponse('hello'), returnsNormally);
      expect(() => restMemory.watchMemories(), returnsNormally);
      expect(() => restDevice.watchBatteryLevel(), returnsNormally);
      expect(() => restDevice.watchIsCharging(), returnsNormally);
      expect(() => restLocation.watchLocation(), returnsNormally);

      // Verify get* on WebSocketRepositories return valid fallback futures (not UnimplementedError)
      expect(() => wsWeather.getWeather(34.0, -118.0), returnsNormally);
      expect(() => wsVoice.transcribeAudio([1, 2, 3]), returnsNormally);
    });
  });
}
