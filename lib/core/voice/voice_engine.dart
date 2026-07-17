import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/repository_providers.dart';
import '../intelligence/command_processor.dart';
import '../services/haptic_service.dart';
import '../services/sound_service.dart';
import '../services/permission_service.dart';
import 'models.dart';
import 'microphone_simulator.dart';
import 'audio_processor.dart';
import 'wake_word_detector.dart';

// ============================================================================
// VOICE ENGINE STATE
// ============================================================================
class VoiceEngineState {
  final VoiceState voiceState;
  final VoiceSession? activeSession;
  final List<VoiceMessage> messages;
  final List<SpeechTimelineItem> timeline;
  final List<double> waveform;
  final double liveVolume;
  final bool isContinuousMode;
  final bool isHoldToTalk;
  final String? errorMessage;

  const VoiceEngineState({
    required this.voiceState,
    this.activeSession,
    required this.messages,
    required this.timeline,
    required this.waveform,
    required this.liveVolume,
    required this.isContinuousMode,
    required this.isHoldToTalk,
    this.errorMessage,
  });

  factory VoiceEngineState.initial() {
    return VoiceEngineState(
      voiceState: VoiceState.idle,
      messages: const [
        VoiceMessage(
          id: 'v_init',
          sender: 'assistant',
          text: 'Ready for prompt calibration, Tony.',
          contextChips: ['SYS_STABLE', 'MALIBU_BASE'],
          reasoning:
              'Calibrating local SQLite indexes... Done. Memory nodes pre-cached. Ambient streams verified.',
        ),
      ],
      timeline: [],
      waveform: List.generate(15, (_) => 4.0),
      liveVolume: 0.0,
      isContinuousMode: false,
      isHoldToTalk: false,
    );
  }

  VoiceEngineState copyWith({
    VoiceState? voiceState,
    VoiceSession? activeSession,
    List<VoiceMessage>? messages,
    List<SpeechTimelineItem>? timeline,
    List<double>? waveform,
    double? liveVolume,
    bool? isContinuousMode,
    bool? isHoldToTalk,
    String? errorMessage,
  }) {
    return VoiceEngineState(
      voiceState: voiceState ?? this.voiceState,
      activeSession: activeSession ?? this.activeSession,
      messages: messages ?? this.messages,
      timeline: timeline ?? this.timeline,
      waveform: waveform ?? this.waveform,
      liveVolume: liveVolume ?? this.liveVolume,
      isContinuousMode: isContinuousMode ?? this.isContinuousMode,
      isHoldToTalk: isHoldToTalk ?? this.isHoldToTalk,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

// ============================================================================
// VOICE ENGINE
// ============================================================================
class VoiceEngine extends StateNotifier<VoiceEngineState> {
  final Ref _ref;

  late final MicrophoneSimulator _micSimulator;
  late final AudioProcessor _audioProcessor;
  late final WakeWordDetector _wakeWordDetector;

  StreamSubscription<double>? _volumeSub;
  StreamSubscription<List<double>>? _waveformSub;
  StreamSubscription<String>? _wakeWordSub;
  StreamSubscription<String>? _streamingResponseSub;

  VoiceEngine(this._ref) : super(VoiceEngineState.initial()) {
    final permissionSvc = _ref.read(permissionServiceProvider);
    _micSimulator = MicrophoneSimulator(permissionSvc);
    _audioProcessor = AudioProcessor();
    _wakeWordDetector = WakeWordDetector();

    _setupListeners();
  }

  void _setupListeners() {
    // 1. Listen to microphone volume stream
    _volumeSub = _micSimulator.volumeStream.listen((volume) {
      state = state.copyWith(liveVolume: volume);
    });

    // 2. Listen to audio visualization waveform stream
    _waveformSub = _audioProcessor.waveformStream.listen((waveform) {
      state = state.copyWith(waveform: waveform);
    });

    // 3. Listen to wake word detector
    _wakeWordSub = _wakeWordDetector.onWakeWordDetected.listen((word) {
      unawaited(_handleWakeWordDetected(word));
    });

    // Start background wake-word listening
    _wakeWordDetector.startMonitoring();
    _addTimelineEvent(
      'WAKE_WORD_MONITORING',
      'Wake Word detection engine active.',
    );
  }

  // ============================================================================
  // VOICE COMMAND FLOWS
  // ============================================================================

  /// Triggered when wake word "Savaan" is detected in the background.
  Future<void> _handleWakeWordDetected(String word) async {
    if (state.voiceState != VoiceState.idle) return;

    _addTimelineEvent(
      'WAKE_WORD_DETECTED',
      'Wake word "$word" triggered locally.',
    );
    await _ref.read(soundServiceProvider).playWakeSound();
    await _ref.read(hapticServiceProvider).voiceStart();

    // Auto-start listening in wake-word continuous mode
    unawaited(startListening(continuousMode: true));
  }

  /// Start voice input listening session.
  Future<void> startListening({
    bool holdToTalk = false,
    bool continuousMode = false,
  }) async {
    // Interrupt existing playback if speaking
    if (state.voiceState == VoiceState.speaking) {
      interruptSpeech();
    }

    _addTimelineEvent('SESSION_START', 'Voice capture session initialized.');
    await _ref.read(hapticServiceProvider).voiceStart();
    await _ref.read(soundServiceProvider).playListening();

    state = state.copyWith(
      voiceState: VoiceState.listening,
      errorMessage: null,
      isHoldToTalk: holdToTalk,
      isContinuousMode: continuousMode,
      activeSession: VoiceSession(
        sessionId: 'v_sess_${DateTime.now().millisecondsSinceEpoch}',
        startTime: DateTime.now(),
        transcript: [],
        isContinuous: continuousMode,
      ),
    );

    _audioProcessor.startVisualization(false);

    // Initialize microphone capture
    final success = await _micSimulator.startCapture(
      onSilenceDetected: () {
        // Auto Stop on silence detection
        _addTimelineEvent('AUTO_STOP', 'Silence detected. Auto stopping.');
        stopListening();
      },
    );

    if (!success) {
      _handleError('Microphone permission not granted.');
    }
  }

  /// Stop voice input listening and transition to thinking/processing.
  Future<void> stopListening({bool isCancelled = false}) async {
    if (state.voiceState != VoiceState.listening) return;

    _micSimulator.stopCapture();
    _audioProcessor.stopVisualization();

    if (isCancelled) {
      _addTimelineEvent(
        'SESSION_CANCELLED',
        'Voice session cancelled manually.',
      );
      await _ref.read(hapticServiceProvider).voiceStop();
      if (!mounted) return;
      state = state.copyWith(voiceState: VoiceState.idle);
      return;
    }

    _addTimelineEvent('SPEECH_FINISHED', 'Speech capture complete.');
    await _ref.read(hapticServiceProvider).voiceStop();
    if (!mounted) return;
    await _ref.read(soundServiceProvider).playConfirmation();

    if (!mounted) return;
    // Transition to thinking phase
    state = state.copyWith(voiceState: VoiceState.thinking);

    // Simulate speech transcription completion
    await Future.delayed(const Duration(milliseconds: 1000));

    if (!mounted) return;

    // Simple mock commands database
    final mockUserPhrases = [
      'Open Calendar',
      'Navigate to campus',
      'Start recording',
      'Continue project Savaan Mobile',
      'Read notifications',
    ];
    final selectedPhrase =
        mockUserPhrases[DateTime.now().second % mockUserPhrases.length];

    unawaited(handleUserUtterance(selectedPhrase));
  }

  /// Handles incoming user voice prompt text.
  Future<void> handleUserUtterance(String text) async {
    _addTimelineEvent('USER_SPEECH', 'User said: "$text"');

    // Add user message to conversation list
    final userMessage = VoiceMessage(
      id: 'msg_user_${DateTime.now().millisecondsSinceEpoch}',
      sender: 'user',
      text: text,
      timestamp: DateTime.now(),
      contextChips: const ['BATTERY_84%', 'GPS_MALIBU'],
    );

    final currentMessages = List<VoiceMessage>.from(state.messages)
      ..add(userMessage);
    state = state.copyWith(
      messages: currentMessages,
      voiceState: VoiceState.searching,
    );

    // Trigger Command Processor
    final processor = _ref.read(commandProcessorProvider);
    String resultText = '';
    try {
      await processor.process(text);
      if (!mounted) return;
      resultText =
          'Protocol successfully executed for command: "$text". Systems fully functional.';
    } catch (e) {
      if (!mounted) return;
      resultText = 'Anomaly detected: ${e.toString()}';
      state = state.copyWith(
        voiceState: VoiceState.error,
        errorMessage: resultText,
      );
      await _ref.read(soundServiceProvider).playError();
      await _ref.read(hapticServiceProvider).error();
      return;
    }

    if (!mounted) return;
    unawaited(_streamAssistantResponse(resultText));
  }

  /// Streams the assistant's verbal/text response back.
  Future<void> _streamAssistantResponse(String responseText) async {
    state = state.copyWith(voiceState: VoiceState.speaking);
    _addTimelineEvent('ASSISTANT_SPEECH', 'Streaming voice response.');
    await _ref.read(soundServiceProvider).playSpeaking();

    final assistantMsgId =
        'msg_assistant_${DateTime.now().millisecondsSinceEpoch}';

    // Find the last user prompt to customize attachments and reasoning
    final lastUserMsg = state.messages.lastWhere(
      (m) => m.sender == 'user',
      orElse: () => const VoiceMessage(id: '', sender: '', text: ''),
    );
    final userText = lastUserMsg.text.toLowerCase();

    String? reasoning;
    List<String>? attachments;
    bool isCard = false;

    if (userText.contains('calendar') ||
        userText.contains('meeting') ||
        responseText.contains('Calendar')) {
      reasoning =
          'Scanning calendar database... Found weekly review meeting. Checking conflict indicators... None.';
      isCard = true;
      attachments = const ['file:weekly_review.json'];
    } else if (userText.contains('recording') ||
        responseText.contains('recording')) {
      reasoning =
          'Initializing hardware audio driver... Spawning dynamic visual waveform thread... Capture active.';
      attachments = const ['audio:voice_audio_record.wav'];
    } else if (userText.contains('project') ||
        userText.contains('coding') ||
        responseText.contains('project')) {
      reasoning =
          'Parsing directory structure for "Savaan Mobile"... Scanning main.dart... Tracking 3 context errors... Fixed.';
      attachments = const [
        'image:assets/images/mock_vision_1.jpg',
        'file:main.dart',
      ];
    } else {
      reasoning =
          'Analyzing prompt query against mock database. Command resolved to simple telemetry confirmation.';
    }

    final initialAssistantMessage = VoiceMessage(
      id: assistantMsgId,
      sender: 'assistant',
      text: '',
      timestamp: DateTime.now(),
      isStreaming: true,
      reasoning: reasoning,
      attachments: attachments,
      contextChips: const ['SAVAAN_CORE', 'INTEL_99%'],
      isCard: isCard,
    );

    state = state.copyWith(
      messages: List<VoiceMessage>.from(state.messages)
        ..add(initialAssistantMessage),
    );

    final conversationSvc = _ref.read(mockConversationServiceProvider);

    // Cancel any active streaming response subscription
    await _streamingResponseSub?.cancel();

    // Set up text response streaming
    _streamingResponseSub = conversationSvc
        .streamResponse(responseText)
        .listen(
          (token) {
            state = state.copyWith(
              messages: state.messages.map((msg) {
                if (msg.id == assistantMsgId) {
                  return msg.copyWith(text: msg.text + token);
                }
                return msg;
              }).toList(),
            );
            _ref.read(hapticServiceProvider).selection();
          },
          onDone: () async {
            // Finalize streaming state
            state = state.copyWith(
              messages: state.messages.map((msg) {
                if (msg.id == assistantMsgId) {
                  return msg.copyWith(isStreaming: false);
                }
                return msg;
              }).toList(),
            );

            _addTimelineEvent(
              'SPEECH_COMPLETE',
              'Synthesized vocal response playback finished.',
            );
            await _ref.read(soundServiceProvider).playSuccess();
            await _ref.read(hapticServiceProvider).success();

            // If continuous mode is enabled, immediately start listening again
            if (state.isContinuousMode) {
              unawaited(startListening(continuousMode: true));
            } else {
              state = state.copyWith(voiceState: VoiceState.idle);
            }
          },
        );

    // Simultaneously trigger audio visualization
    _audioProcessor.startVisualization(true);
  }

  /// Interrupts the assistant speaking loop immediately.
  void interruptSpeech() {
    if (state.voiceState != VoiceState.speaking) return;

    _streamingResponseSub?.cancel();
    _audioProcessor.stopVisualization();
    _addTimelineEvent(
      'SPEECH_INTERRUPTED',
      'User interrupted the assistant speech.',
    );

    // Cancel streaming status on last message
    state = state.copyWith(
      voiceState: VoiceState.idle,
      messages: state.messages.map((msg) {
        if (msg.isStreaming) {
          return msg.copyWith(
            isStreaming: false,
            text: '${msg.text} [Interrupted]',
          );
        }
        return msg;
      }).toList(),
    );

    _ref.read(hapticServiceProvider).voiceStop();
  }

  /// Manually toggle continuous listening loop.
  void toggleContinuousMode() {
    final mode = !state.isContinuousMode;
    state = state.copyWith(isContinuousMode: mode);
    _addTimelineEvent(
      'CONFIG_CHANGE',
      'Continuous Voice Mode: ${mode ? 'Enabled' : 'Disabled'}',
    );
  }

  /// Reset history logs.
  void clearHistory() {
    state = state.copyWith(
      messages: [
        const VoiceMessage(
          id: 'v_init',
          sender: 'assistant',
          text: 'Ready for prompt calibration, Tony.',
          timestamp: null,
        ),
      ],
      timeline: [],
    );
    _addTimelineEvent('CONFIG_CHANGE', 'Conversation session history cleared.');
  }

  void triggerManualWake() {
    _wakeWordDetector.triggerManualWake();
  }

  // ============================================================================
  // HELPERS
  // ============================================================================

  void _addTimelineEvent(String type, String desc) {
    final item = SpeechTimelineItem(
      id: 't_event_${DateTime.now().millisecondsSinceEpoch}',
      description: desc,
      timestamp: DateTime.now(),
      eventType: type,
    );
    state = state.copyWith(
      timeline: List<SpeechTimelineItem>.from(state.timeline)..add(item),
    );
  }

  void _handleError(String message) async {
    state = state.copyWith(voiceState: VoiceState.error, errorMessage: message);
    _addTimelineEvent('ERROR_LOGGED', 'Engine error: $message');
    await _ref.read(soundServiceProvider).playError();
    await _ref.read(hapticServiceProvider).error();
  }

  @override
  void dispose() {
    _volumeSub?.cancel();
    _waveformSub?.cancel();
    _wakeWordSub?.cancel();
    _streamingResponseSub?.cancel();

    _micSimulator.dispose();
    _audioProcessor.dispose();
    _wakeWordDetector.dispose();
    super.dispose();
  }
}

/// Provider to access the [VoiceEngine] globally.
final voiceEngineProvider =
    StateNotifierProvider<VoiceEngine, VoiceEngineState>((ref) {
      return VoiceEngine(ref);
    });
