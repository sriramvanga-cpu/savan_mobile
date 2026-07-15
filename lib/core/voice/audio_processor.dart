import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';

class AudioProcessor {
  final _random = Random();

  StreamController<List<double>>? _waveformController;
  StreamController<List<double>>? _spectrumController;
  Timer? _animTimer;

  bool _isPlaying = false;
  Completer<void>? _playbackCompleter;
  final List<String> _playbackQueue = [];

  /// Exposes the live waveform values (typically 15-20 elements) for UI animations.
  Stream<List<double>> get waveformStream {
    _waveformController ??= StreamController<List<double>>.broadcast();
    return _waveformController!.stream;
  }

  /// Exposes spectrum bin levels (frequencies) for advanced telemetry visuals.
  Stream<List<double>> get spectrumStream {
    _spectrumController ??= StreamController<List<double>>.broadcast();
    return _spectrumController!.stream;
  }

  /// Starts simulating visualization data for either recording (listening) or playback (speaking).
  void startVisualization(bool isSpeaking) {
    _waveformController ??= StreamController<List<double>>.broadcast();
    _spectrumController ??= StreamController<List<double>>.broadcast();

    _animTimer?.cancel();
    _animTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      // 1. Generate Waveform (15 bars)
      final waveform = List.generate(15, (index) {
        // Create center-heavy bell shape
        final distanceFromCenter = (7 - index).abs();
        final maxVal = 24.0 - (distanceFromCenter * 2.5);
        final multiplier = isSpeaking
            ? 0.3 + 0.7 * sin(timer.tick / 3.0 + index)
            : 0.2 + 0.8 * _random.nextDouble();
        return (maxVal * multiplier).clamp(4.0, 24.0);
      });

      // 2. Generate Spectrum Bins (8 frequency bars)
      final spectrum = List.generate(8, (index) {
        return 5.0 + _random.nextDouble() * 30.0 * (1.0 - (index / 8.0));
      });

      _waveformController?.add(waveform);
      _spectrumController?.add(spectrum);
    });
  }

  /// Stops simulating visualization data and returns all signals to default idle state.
  void stopVisualization() {
    _animTimer?.cancel();
    _animTimer = null;

    // Output flat default lines
    _waveformController?.add(List.generate(15, (_) => 4.0));
    _spectrumController?.add(List.generate(8, (_) => 5.0));
  }

  /// Adds a synthesized text response to the playback queue.
  void enqueuePlayback(String text) {
    _playbackQueue.add(text);
  }

  /// Simulates playing synthesized voice/speech, completing after a duration proportional to text length.
  Future<void> playVoiceResponse(
    String text, {
    required VoidCallback onWordSpoken,
  }) async {
    cancelPlayback();

    _isPlaying = true;
    _playbackCompleter = Completer<void>();
    startVisualization(true);

    final words = text.split(' ');
    int currentWord = 0;

    // Speak word-by-word at human speech pace (approx 200-300ms per word)
    Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (!_isPlaying) {
        timer.cancel();
        return;
      }

      if (currentWord < words.length) {
        onWordSpoken();
        currentWord++;
      } else {
        timer.cancel();
        _playbackCompleter?.complete();
        _isPlaying = false;
        stopVisualization();
      }
    });

    return _playbackCompleter!.future;
  }

  /// Immediately stops current playback, clearing the queue and completing the completer.
  void cancelPlayback() {
    _isPlaying = false;
    _playbackQueue.clear();
    stopVisualization();
    if (_playbackCompleter != null && !_playbackCompleter!.isCompleted) {
      _playbackCompleter!.complete();
    }
  }

  void dispose() {
    cancelPlayback();
    _waveformController?.close();
    _spectrumController?.close();
    _waveformController = null;
    _spectrumController = null;
  }
}
