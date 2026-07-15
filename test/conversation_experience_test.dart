import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:savaan_mobile/core/voice/voice_engine.dart';
import 'package:savaan_mobile/core/services/permission_service.dart';
import 'package:savaan_mobile/core/services/logging_service.dart';
import 'package:savaan_mobile/core/services/haptic_service.dart';
import 'package:savaan_mobile/core/services/sound_service.dart';
import 'package:savaan_mobile/core/services/connectivity_service.dart';
import 'package:savaan_mobile/core/repositories/repository_providers.dart';
import 'package:savaan_mobile/core/repositories/mock_repositories.dart';

class MockPermissionServiceForConvTest extends PermissionService {
  MockPermissionServiceForConvTest() : super(AppLoggingService());

  @override
  Future<bool> isGranted(AppPermission appPerm) async => true;

  @override
  Future<bool> request(AppPermission appPerm) async => true;
}

// Mock Haptic Service to avoid native MethodChannel platform calls
class MockHapticServiceForConvTest extends HapticService {
  MockHapticServiceForConvTest() : super(AppLoggingService());

  @override
  Future<void> voiceStart() async {}

  @override
  Future<void> voiceStop() async {}

  @override
  Future<void> selection() async {}

  @override
  Future<void> success() async {}

  @override
  Future<void> error() async {}

  @override
  Future<void> light() async {}

  @override
  Future<void> medium() async {}

  @override
  Future<void> heavy() async {}
}

// Mock Sound Service to avoid native system sound platform calls
class MockSoundServiceForConvTest extends SoundService {
  MockSoundServiceForConvTest() : super(AppLoggingService());

  @override
  Future<void> playWakeSound() async {}

  @override
  Future<void> playListening() async {}

  @override
  Future<void> playConfirmation() async {}

  @override
  Future<void> playSpeaking() async {}

  @override
  Future<void> playSuccess() async {}

  @override
  Future<void> playError() async {}
}

void main() {
  group('Conversation Experience Unit Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          calendarRepositoryProvider.overrideWith((ref) {
            return MockCalendarRepository(
              ref.read(mockCalendarServiceProvider),
              () => ConnectivityStatus.connected,
            );
          }),
          projectRepositoryProvider.overrideWith((ref) {
            return MockProjectRepository(
              ref.read(mockProjectServiceProvider),
              () => ConnectivityStatus.connected,
            );
          }),
          permissionServiceProvider.overrideWithValue(
            MockPermissionServiceForConvTest(),
          ),
          hapticServiceProvider.overrideWithValue(
            MockHapticServiceForConvTest(),
          ),
          soundServiceProvider.overrideWithValue(MockSoundServiceForConvTest()),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test(
      'Initializes with enriched default assistant message containing reasoning and context chips',
      () {
        final state = container.read(voiceEngineProvider);

        expect(state.messages.length, equals(1));
        final initMsg = state.messages.first;

        expect(initMsg.sender, equals('assistant'));
        expect(initMsg.contextChips, contains('SYS_STABLE'));
        expect(initMsg.reasoning, contains('Calibrating local SQLite indexes'));
      },
    );

    test('User utterance appends context chips', () async {
      final notifier = container.read(voiceEngineProvider.notifier);

      await notifier.handleUserUtterance('Test query input');

      final messages = container.read(voiceEngineProvider).messages;
      final userMsg = messages.firstWhere((m) => m.sender == 'user');

      expect(userMsg.text, equals('Test query input'));
      expect(userMsg.contextChips, contains('BATTERY_84%'));
      expect(userMsg.contextChips, contains('GPS_MALIBU'));
    });

    Future<void> awaitAssistantMessage(ProviderContainer container) async {
      int attempts = 0;
      while (container.read(voiceEngineProvider).messages.length < 3 &&
          attempts < 1000) {
        await Future.delayed(const Duration(milliseconds: 5));
        attempts++;
      }
    }

    test(
      'Calendar queries generate reasoning, file attachments, and isCard = true flags',
      () async {
        final notifier = container.read(voiceEngineProvider.notifier);

        await notifier.handleUserUtterance('open calendar');
        await awaitAssistantMessage(container);

        final messages = container.read(voiceEngineProvider).messages;
        final assistantMsg = messages.lastWhere((m) => m.sender == 'assistant');

        expect(assistantMsg.reasoning, contains('Scanning calendar database'));
        expect(assistantMsg.attachments, contains('file:weekly_review.json'));
        expect(assistantMsg.isCard, isTrue);
      },
    );

    test(
      'Recording queries generate reasoning and audio attachments',
      () async {
        final notifier = container.read(voiceEngineProvider.notifier);

        await notifier.handleUserUtterance('start recording');
        await awaitAssistantMessage(container);

        final messages = container.read(voiceEngineProvider).messages;
        final assistantMsg = messages.lastWhere((m) => m.sender == 'assistant');

        expect(
          assistantMsg.reasoning,
          contains('Initializing hardware audio driver'),
        );
        expect(
          assistantMsg.attachments,
          contains('audio:voice_audio_record.wav'),
        );
        expect(assistantMsg.isCard, isFalse);
      },
    );

    test(
      'Project queries generate reasoning, image and file attachments',
      () async {
        final notifier = container.read(voiceEngineProvider.notifier);

        await notifier.handleUserUtterance('continue my project');
        await awaitAssistantMessage(container);

        final messages = container.read(voiceEngineProvider).messages;
        final assistantMsg = messages.lastWhere((m) => m.sender == 'assistant');

        expect(assistantMsg.reasoning, contains('Parsing directory structure'));
        expect(
          assistantMsg.attachments,
          contains('image:assets/images/mock_vision_1.jpg'),
        );
        expect(assistantMsg.attachments, contains('file:main.dart'));
        expect(assistantMsg.isCard, isFalse);
      },
    );
  });
}
