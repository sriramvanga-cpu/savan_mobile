import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../services/permission_service.dart';

class MicrophoneSimulator {
  final PermissionService _permissionService;
  final _random = Random();

  StreamController<double>? _volumeController;
  Timer? _simulationTimer;
  Timer? _silenceTimer;
  bool _isRecording = false;

  MicrophoneSimulator(this._permissionService);

  /// Requests permission to use the microphone.
  Future<bool> checkAndRequestPermission() async {
    if (kIsWeb) return true;
    try {
      final granted = await _permissionService.isGranted(
        AppPermission.microphone,
      );
      if (granted) return true;
      return await _permissionService.request(AppPermission.microphone);
    } catch (_) {
      return true;
    }
  }

  /// Exposes the live volume stream (0.0 to 1.0 amplitude).
  Stream<double> get volumeStream {
    _volumeController ??= StreamController<double>.broadcast();
    return _volumeController!.stream;
  }

  /// Starts simulating microphone capture.
  Future<bool> startCapture({
    required VoidCallback onSilenceDetected,
    double silenceThreshold =
        0.05, // Threshold below which is considered silent
    Duration silenceTimeout = const Duration(seconds: 2), // Auto stop duration
  }) async {
    final hasPermission = await checkAndRequestPermission();
    if (!hasPermission) {
      return false;
    }

    _isRecording = true;
    _volumeController ??= StreamController<double>.broadcast();

    // Reset timers
    _simulationTimer?.cancel();
    _silenceTimer?.cancel();

    // Start generating noise/voice volume waves
    _simulationTimer = Timer.periodic(const Duration(milliseconds: 100), (
      timer,
    ) {
      if (!_isRecording) return;

      // Noise detection: base atmospheric noise (e.g. 0.01 - 0.04)
      final ambientNoise = 0.01 + _random.nextDouble() * 0.03;

      // Speech simulation: cyclical human voice bursts
      final speechActive = (timer.tick % 40) < 15; // User speaks in bursts
      final amplitude = speechActive
          ? ambientNoise + 0.3 + _random.nextDouble() * 0.6
          : ambientNoise;

      _volumeController?.add(amplitude);

      // Silence detection logic
      if (amplitude <= silenceThreshold) {
        _silenceTimer ??= Timer(silenceTimeout, () {
          if (_isRecording) {
            onSilenceDetected();
          }
        });
      } else {
        _silenceTimer?.cancel();
        _silenceTimer = null;
      }
    });

    return true;
  }

  /// Stops simulating microphone capture.
  void stopCapture() {
    _isRecording = false;
    _simulationTimer?.cancel();
    _silenceTimer?.cancel();
    _simulationTimer = null;
    _silenceTimer = null;
  }

  void dispose() {
    stopCapture();
    _volumeController?.close();
    _volumeController = null;
  }
}
