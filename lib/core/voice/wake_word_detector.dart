import 'dart:async';

class WakeWordDetector {
  StreamController<String>? _detectorController;
  Timer? _detectionTimer;
  bool _isListening = false;

  /// Exposes a stream that fires whenever the wake word "Savaan" is detected.
  Stream<String> get onWakeWordDetected {
    _detectorController ??= StreamController<String>.broadcast();
    return _detectorController!.stream;
  }

  /// Starts background monitoring for the wake word.
  void startMonitoring() {
    if (_isListening) return;
    _isListening = true;

    _detectorController ??= StreamController<String>.broadcast();
    _detectionTimer?.cancel();

    // Simulate background wake word triggering (e.g. every 50 seconds user says "Savaan")
    _detectionTimer = Timer.periodic(const Duration(seconds: 50), (timer) {
      if (_isListening) {
        _detectorController?.add('Savaan');
      }
    });
  }

  /// Temporarily pauses wake word detection (e.g., when active session is running).
  void stopMonitoring() {
    _isListening = false;
    _detectionTimer?.cancel();
    _detectionTimer = null;
  }

  /// Manually trigger a wake word detection event (useful for voice shortcut beeps).
  void triggerManualWake() {
    if (_detectorController != null && !_detectorController!.isClosed) {
      _detectorController!.add('Savaan');
    }
  }

  void dispose() {
    stopMonitoring();
    _detectorController?.close();
    _detectorController = null;
  }
}
