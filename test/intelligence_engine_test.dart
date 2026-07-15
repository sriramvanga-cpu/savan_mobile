import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:savaan_mobile/core/intelligence/command_processor.dart';
import 'package:savaan_mobile/core/intelligence/intelligence_errors.dart';
import 'package:savaan_mobile/core/intelligence/intent_parser.dart';
import 'package:savaan_mobile/core/services/logging_service.dart';
import 'package:savaan_mobile/core/services/permission_service.dart';
import 'package:savaan_mobile/core/services/sound_service.dart';

// Mock Services for testing
class FakeLoggingService extends Fake implements LoggingService {
  @override
  void trace(String message, [dynamic error, StackTrace? stackTrace]) {}
  @override
  void debug(String message, [dynamic error, StackTrace? stackTrace]) {}
  @override
  void info(String message, [dynamic error, StackTrace? stackTrace]) {}
  @override
  void warning(String message, [dynamic error, StackTrace? stackTrace]) {}
  @override
  void error(String message, [dynamic error, StackTrace? stackTrace]) {}
  @override
  void fatal(String message, [dynamic error, StackTrace? stackTrace]) {}
}

class FakeSoundService extends Fake implements SoundService {
  @override
  Future<void> playError() async {}
  @override
  Future<void> playWarning() async {}
  @override
  Future<void> playConfirmation() async {}
}

class FakePermissionService extends Fake implements PermissionService {
  final bool mockGranted;
  FakePermissionService({this.mockGranted = true});

  @override
  Future<bool> isGranted(AppPermission appPerm) async => mockGranted;
}

void main() {
  group('Savaan Intent Parser Tests', () {
    late IntentParser parser;

    setUp(() {
      parser = IntentParser();
    });

    test('Parses "Call Dad" correctly to CallIntent', () {
      final intent = parser.parse('Call Dad');
      expect(intent, isA<CallIntent>());
      expect((intent as CallIntent).contactName, equals('Dad'));
    });

    test('Parses "Open Calendar" correctly to OpenCalendarIntent', () {
      final intent = parser.parse('Open Calendar');
      expect(intent, isA<OpenCalendarIntent>());
    });

    test('Parses "Navigate Home" correctly to NavigateIntent', () {
      final intent = parser.parse('Navigate Home');
      expect(intent, isA<NavigateIntent>());
      expect((intent as NavigateIntent).destination, equals('Home'));
    });

    test('Parses "Start recording" correctly to StartRecordingIntent', () {
      final intent = parser.parse('Start recording');
      expect(intent, isA<StartRecordingIntent>());
    });

    test('Parses unknown text to UnknownIntent', () {
      final intent = parser.parse('Savaan, make me a cup of coffee');
      expect(intent, isA<UnknownIntent>());
    });
  });

  group('Savaan Command Processor Pipeline Tests', () {
    test('Throws AIException for UnknownIntents', () async {
      final container = ProviderContainer(
        overrides: [
          loggingServiceProvider.overrideWithValue(FakeLoggingService()),
          soundServiceProvider.overrideWithValue(FakeSoundService()),
        ],
      );

      final processor = container.read(commandProcessorProvider);

      expect(
        () => processor.process('Make me coffee'),
        throwsA(isA<AIException>()),
      );
    });

    test(
      'Throws PermissionException when platform permissions are not authorized',
      () async {
        final container = ProviderContainer(
          overrides: [
            loggingServiceProvider.overrideWithValue(FakeLoggingService()),
            soundServiceProvider.overrideWithValue(FakeSoundService()),
            permissionServiceProvider.overrideWithValue(
              FakePermissionService(mockGranted: false),
            ),
          ],
        );

        final processor = container.read(commandProcessorProvider);

        expect(
          () => processor.process('Call Dad'),
          throwsA(isA<PermissionException>()),
        );
      },
    );
  });
}
