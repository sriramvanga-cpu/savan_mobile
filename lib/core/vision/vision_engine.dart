import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/haptic_service.dart';
import '../services/sound_service.dart';
import '../services/permission_service.dart';
import 'models.dart';

// ============================================================================
// VISION ENGINE STATE
// ============================================================================
class VisionEngineState {
  final bool isActive;
  final VisionMode currentMode;
  final double zoomLevel;
  final bool isFlashOn;
  final bool isFrontCamera;
  final bool isRecording;
  final Duration recordingDuration;
  final List<CapturedMedia> gallery;
  final List<DetectedObject> detectedObjects;
  final ScanResult? latestScanResult;
  final String? ocrText;
  final bool isScanningDoc;
  final double documentScanProgress;
  final List<Offset> annotations;
  final String? statusMessage;

  const VisionEngineState({
    required this.isActive,
    required this.currentMode,
    required this.zoomLevel,
    required this.isFlashOn,
    required this.isFrontCamera,
    required this.isRecording,
    required this.recordingDuration,
    required this.gallery,
    required this.detectedObjects,
    this.latestScanResult,
    this.ocrText,
    required this.isScanningDoc,
    required this.documentScanProgress,
    required this.annotations,
    this.statusMessage,
  });

  factory VisionEngineState.initial() {
    return const VisionEngineState(
      isActive: false,
      currentMode: VisionMode.explain,
      zoomLevel: 1.0,
      isFlashOn: false,
      isFrontCamera: false,
      isRecording: false,
      recordingDuration: Duration.zero,
      gallery: [],
      detectedObjects: [],
      isScanningDoc: false,
      documentScanProgress: 0.0,
      annotations: [],
    );
  }

  VisionEngineState copyWith({
    bool? isActive,
    VisionMode? currentMode,
    double? zoomLevel,
    bool? isFlashOn,
    bool? isFrontCamera,
    bool? isRecording,
    Duration? recordingDuration,
    List<CapturedMedia>? gallery,
    List<DetectedObject>? detectedObjects,
    ScanResult? latestScanResult,
    String? ocrText,
    bool? isScanningDoc,
    double? documentScanProgress,
    List<Offset>? annotations,
    String? statusMessage,
  }) {
    return VisionEngineState(
      isActive: isActive ?? this.isActive,
      currentMode: currentMode ?? this.currentMode,
      zoomLevel: zoomLevel ?? this.zoomLevel,
      isFlashOn: isFlashOn ?? this.isFlashOn,
      isFrontCamera: isFrontCamera ?? this.isFrontCamera,
      isRecording: isRecording ?? this.isRecording,
      recordingDuration: recordingDuration ?? this.recordingDuration,
      gallery: gallery ?? this.gallery,
      detectedObjects: detectedObjects ?? this.detectedObjects,
      latestScanResult: latestScanResult ?? this.latestScanResult,
      ocrText: ocrText ?? this.ocrText,
      isScanningDoc: isScanningDoc ?? this.isScanningDoc,
      documentScanProgress: documentScanProgress ?? this.documentScanProgress,
      annotations: annotations ?? this.annotations,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }
}

// ============================================================================
// VISION ENGINE NOTIFIER
// ============================================================================
class VisionEngine extends StateNotifier<VisionEngineState> {
  final Ref _ref;
  final bool enableTimer;
  final _random = Random();

  Timer? _detectionTimer;
  Timer? _recordingTimer;
  Timer? _docScanTimer;

  VisionEngine(this._ref, {this.enableTimer = true}) : super(VisionEngineState.initial());

  // ============================================================================
  // CAMERA CONTROLS
  // ============================================================================

  /// Initializes camera feed and requests permission if required.
  Future<bool> startVisionFeed() async {
    if (state.isActive) return true;

    final permissionSvc = _ref.read(permissionServiceProvider);
    final granted =
        await permissionSvc.isGranted(AppPermission.camera) ||
        await permissionSvc.request(AppPermission.camera);

    if (!granted) {
      state = state.copyWith(statusMessage: 'Camera permission denied.');
      return false;
    }

    state = state.copyWith(
      isActive: true,
      statusMessage: 'Camera viewport initialized.',
    );

    _startTelemetryLoop();
    unawaited(_ref.read(hapticServiceProvider).selection());
    return true;
  }

  /// Stops camera feed and cleans up timers.
  void stopVisionFeed() {
    _detectionTimer?.cancel();
    _recordingTimer?.cancel();
    _docScanTimer?.cancel();

    state = state.copyWith(
      isActive: false,
      isRecording: false,
      recordingDuration: Duration.zero,
      isScanningDoc: false,
      documentScanProgress: 0.0,
      detectedObjects: [],
      statusMessage: 'Camera feed terminated.',
    );
  }

  /// Toggle flash.
  void toggleFlash() {
    state = state.copyWith(isFlashOn: !state.isFlashOn);
    _ref.read(hapticServiceProvider).light();
  }

  /// Flip front/back lens.
  void flipCamera() {
    state = state.copyWith(isFrontCamera: !state.isFrontCamera);
    _ref.read(hapticServiceProvider).medium();
  }

  /// Set zoom factor.
  void setZoom(double zoom) {
    state = state.copyWith(zoomLevel: zoom.clamp(1.0, 4.0));
    _ref.read(hapticServiceProvider).light();
  }

  // ============================================================================
  // VISION MODES
  // ============================================================================

  /// Change active mode and reset dependencies.
  void changeMode(VisionMode mode) {
    state = state.copyWith(
      currentMode: mode,
      detectedObjects: [],
      latestScanResult: null,
      ocrText: null,
    );
    _ref.read(hapticServiceProvider).selection();
    _triggerTelemetryRefresh();
  }

  // ============================================================================
  // TELEMETRY SIMULATIONS
  // ============================================================================

  void _startTelemetryLoop() {
    _detectionTimer?.cancel();
    if (!enableTimer) return;
    _detectionTimer = Timer.periodic(const Duration(milliseconds: 1500), (
      timer,
    ) {
      if (!state.isActive || state.isRecording) return;
      _triggerTelemetryRefresh();
    });
  }

  void _triggerTelemetryRefresh() {
    if (!state.isActive) return;

    final mode = state.currentMode;
    if (mode == VisionMode.scan) {
      // Simulating a document/QR telemetry alignment
      final isDocumentInFrame = _random.nextBool();
      if (isDocumentInFrame) {
        state = state.copyWith(
          detectedObjects: [],
          latestScanResult: ScanResult(
            data: 'https://savaan.ai/specifications/telemetry_flow',
            type: ScanType.qr,
            timestamp: DateTime.now(),
          ),
          ocrText: 'QR Code Detected: Telemetry Protocol Specs',
        );
      } else {
        // Doc corners guide
        state = state.copyWith(
          detectedObjects: [],
          latestScanResult: ScanResult(
            data: 'Invoice Document Draft',
            type: ScanType.document,
            timestamp: DateTime.now(),
            documentCorners: const [
              Offset(0.15, 0.25),
              Offset(0.85, 0.22),
              Offset(0.88, 0.78),
              Offset(0.12, 0.75),
            ],
          ),
          ocrText: 'Document alignment bounds detected.',
        );
      }
    } else {
      // General object detection bounding box simulation
      final mockLabels = [
        'Laptop',
        'Coffee Cup',
        'Desk Plant',
        'Wireless Mouse',
        'Keyboard',
      ];
      final chosenLabels = mockLabels.toList()..shuffle();

      final count = 1 + _random.nextInt(3);
      final objects = List.generate(count, (index) {
        final label = chosenLabels[index];
        final conf = 0.75 + _random.nextDouble() * 0.22;

        // Random box in 0.1-0.9 viewport bounds
        final w = 0.2 + _random.nextDouble() * 0.3;
        final h = 0.2 + _random.nextDouble() * 0.3;
        final x = 0.1 + _random.nextDouble() * (0.8 - w);
        final y = 0.1 + _random.nextDouble() * (0.8 - h);

        return DetectedObject(
          label: label,
          confidence: conf,
          boundingBox: Rect.fromLTWH(x, y, w, h),
        );
      });

      // Simulating mode-specific OCR output
      String? ocrOutput;
      switch (mode) {
        case VisionMode.translate:
          ocrOutput =
              'Original: "Bienvenue sur Savaan."\nTranslated: "Welcome to Savaan."';
          break;
        case VisionMode.read:
          ocrOutput =
              'Read: "Tony, the energy calibrations are complete. Savaan is operating at 100% efficiency."';
          break;
        case VisionMode.extract:
          ocrOutput =
              'Extracted:\nEmail: Tony@savaan.ai\nPhone: +1 (555) 824-7389\nKey: 8F24-B972-DA84';
          break;
        case VisionMode.summarize:
          ocrOutput =
              'Summary:\nSavaan is a high-fidelity ambient voice and vision workspace helper designed to perform physical and digital tasks seamlessly.';
          break;
        default:
          ocrOutput = null;
      }

      state = state.copyWith(
        detectedObjects: objects,
        latestScanResult: null,
        ocrText: ocrOutput,
      );
    }
  }

  // ============================================================================
  // PHOTOS & VIDEOS
  // ============================================================================

  /// Capture mock photograph.
  Future<CapturedMedia> capturePhoto() async {
    unawaited(_ref.read(hapticServiceProvider).heavy());
    unawaited(_ref.read(soundServiceProvider).playConfirmation());

    // Trigger document scan progress if in scan mode
    if (state.currentMode == VisionMode.scan) {
      await simulateDocumentCapture();
    }

    final id = 'photo_${DateTime.now().millisecondsSinceEpoch}';
    final media = CapturedMedia(
      id: id,
      path: 'assets/images/mock_vision_${_random.nextInt(3) + 1}.jpg',
      type: MediaType.photo,
      timestamp: DateTime.now(),
      recognizedText:
          state.ocrText ??
          'Captured frame containing: ${state.detectedObjects.map((o) => o.label).join(", ")}',
      detectedObjects: state.detectedObjects.map((o) => o.label).toList(),
    );

    state = state.copyWith(
      gallery: List<CapturedMedia>.from(state.gallery)..insert(0, media),
      statusMessage: 'Photo captured successfully.',
    );

    return media;
  }

  /// Start video recording.
  void startVideoRecording() {
    if (state.isRecording) return;

    _ref.read(hapticServiceProvider).heavy();
    _ref.read(soundServiceProvider).playListening();

    state = state.copyWith(
      isRecording: true,
      recordingDuration: Duration.zero,
      statusMessage: 'Recording video...',
    );

    _recordingTimer?.cancel();
    if (!enableTimer) return;
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      state = state.copyWith(recordingDuration: Duration(seconds: timer.tick));
    });
  }

  /// Stop video recording.
  void stopVideoRecording() {
    if (!state.isRecording) return;

    _recordingTimer?.cancel();
    _recordingTimer = null;

    _ref.read(hapticServiceProvider).heavy();
    _ref.read(soundServiceProvider).playSuccess();

    final id = 'video_${DateTime.now().millisecondsSinceEpoch}';
    final media = CapturedMedia(
      id: id,
      path: 'assets/video/mock_video.mp4',
      type: MediaType.video,
      timestamp: DateTime.now(),
      duration: state.recordingDuration,
    );

    state = state.copyWith(
      isRecording: false,
      recordingDuration: Duration.zero,
      gallery: List<CapturedMedia>.from(state.gallery)..insert(0, media),
      statusMessage: 'Video recorded successfully.',
    );
  }

  /// Simulates a document scanner auto-cropping and snapping.
  Future<void> simulateDocumentCapture() async {
    state = state.copyWith(isScanningDoc: true, documentScanProgress: 0.0);

    final completer = Completer<void>();
    _docScanTimer?.cancel();
    if (!enableTimer) {
      completer.complete();
      return;
    }
    _docScanTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final progress = timer.tick / 10.0;
      if (progress >= 1.0) {
        timer.cancel();
        state = state.copyWith(isScanningDoc: false, documentScanProgress: 1.0);
        completer.complete();
      } else {
        state = state.copyWith(documentScanProgress: progress);
      }
    });

    return completer.future;
  }

  // ============================================================================
  // ANNOTATIONS
  // ============================================================================

  /// Adds a physical annotation overlay coordinate in the viewfinder.
  void addAnnotation(Offset point) {
    state = state.copyWith(
      annotations: List<Offset>.from(state.annotations)..add(point),
    );
    _ref.read(hapticServiceProvider).light();
  }

  /// Clears active annotations.
  void clearAnnotations() {
    state = state.copyWith(annotations: []);
    _ref.read(hapticServiceProvider).light();
  }

  @override
  void dispose() {
    _detectionTimer?.cancel();
    _recordingTimer?.cancel();
    _docScanTimer?.cancel();
    super.dispose();
  }
}

/// Provider to access the [VisionEngine] globally.
final visionEngineProvider =
    StateNotifierProvider<VisionEngine, VisionEngineState>((ref) {
      return VisionEngine(ref);
    });
