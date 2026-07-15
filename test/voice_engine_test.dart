import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:savaan_mobile/core/voice/voice_engine.dart';
import 'package:savaan_mobile/core/voice/models.dart';
import 'package:savaan_mobile/core/services/permission_service.dart';
import 'package:savaan_mobile/core/services/logging_service.dart';
import 'package:savaan_mobile/core/services/haptic_service.dart';
import 'package:savaan_mobile/core/services/sound_service.dart';
import 'package:savaan_mobile/core/services/connectivity_service.dart';
import 'package:savaan_mobile/core/repositories/repository_providers.dart';
import 'package:savaan_mobile/core/repositories/mock_repositories.dart';

// Lightweight mock permission service for unit testing VoiceEngine
class MockPermissionServiceForVoiceTest extends PermissionService {
  MockPermissionServiceForVoiceTest() : super(AppLoggingService());

  @override
  Future<bool> isGranted(AppPermission appPerm) async => true;

  @override
  Future<bool> request(AppPermission appPerm) async => true;
}

// Mock Haptic Service to avoid native MethodChannel platform calls
class MockHapticServiceForVoiceTest extends HapticService {
  MockHapticServiceForVoiceTest() : super(AppLoggingService());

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
class MockSoundServiceForVoiceTest extends SoundService {
  MockSoundServiceForVoiceTest() : super(AppLoggingService());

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
  group('VoiceEngine State Machine and Flows Unit Tests', () {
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
            MockPermissionServiceForVoiceTest(),
          ),
          hapticServiceProvider.overrideWithValue(
            MockHapticServiceForVoiceTest(),
          ),
          soundServiceProvider.overrideWithValue(
            MockSoundServiceForVoiceTest(),
          ),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test(
      'Initializes with default idle state and initial assistant message',
      () {
        final state = container.read(voiceEngineProvider);

        expect(state.voiceState, equals(VoiceState.idle));
        expect(state.isContinuousMode, isFalse);
        expect(state.isHoldToTalk, isFalse);
        expect(state.messages.length, equals(1));
        expect(state.messages.first.sender, equals('assistant'));
        expect(
          state.messages.first.text,
          contains('Ready for prompt calibration'),
        );
      },
    );

    test('Toggles continuous listening mode correctly', () {
      final notifier = container.read(voiceEngineProvider.notifier);

      expect(container.read(voiceEngineProvider).isContinuousMode, isFalse);
      notifier.toggleContinuousMode();
      expect(container.read(voiceEngineProvider).isContinuousMode, isTrue);
      notifier.toggleContinuousMode();
      expect(container.read(voiceEngineProvider).isContinuousMode, isFalse);
    });

    test('Transitions state correctly during a listening flow', () async {
      final notifier = container.read(voiceEngineProvider.notifier);

      expect(
        container.read(voiceEngineProvider).voiceState,
        equals(VoiceState.idle),
      );

      // Start listening
      await notifier.startListening();

      var state = container.read(voiceEngineProvider);
      expect(state.voiceState, equals(VoiceState.listening));
      expect(state.activeSession, isNotNull);

      // Stop listening manually
      await notifier.stopListening();

      state = container.read(voiceEngineProvider);
      expect(
        state.voiceState,
        anyOf(
          equals(VoiceState.thinking),
          equals(VoiceState.searching),
          equals(VoiceState.speaking),
        ),
      );
    });

    test('Interrupts speaking assistant and sets correct state', () async {
      final notifier = container.read(voiceEngineProvider.notifier);

      // Force Speaking state for unit testing interruption
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      notifier.state = notifier.state.copyWith(
        voiceState: VoiceState.speaking,
        messages: [
          ...notifier.state.messages,
          const VoiceMessage(
            id: 'test_streaming',
            sender: 'assistant',
            text: 'I am speaking...',
            isStreaming: true,
          ),
        ],
      );

      expect(
        container.read(voiceEngineProvider).voiceState,
        equals(VoiceState.speaking),
      );

      notifier.interruptSpeech();

      final state = container.read(voiceEngineProvider);
      expect(state.voiceState, equals(VoiceState.idle));

      final lastMsg = state.messages.last;
      expect(lastMsg.isStreaming, isFalse);
      expect(lastMsg.text, contains('[Interrupted]'));
    });

    test('Clears timeline logs and conversation history correctly', () {
      final notifier = container.read(voiceEngineProvider.notifier);

      notifier.clearHistory();

      final state = container.read(voiceEngineProvider);
      expect(state.messages.length, equals(1));
      // After history cleared, one timeline event is added tracking this change
      expect(state.timeline.length, equals(1));
      expect(state.timeline.first.eventType, equals('CONFIG_CHANGE'));
    });
  });
}
