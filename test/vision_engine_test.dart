import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:savaan_mobile/core/vision/vision_engine.dart';
import 'package:savaan_mobile/core/vision/models.dart';
import 'package:savaan_mobile/core/services/permission_service.dart';
import 'package:savaan_mobile/core/services/logging_service.dart';
import 'package:savaan_mobile/core/services/haptic_service.dart';
import 'package:savaan_mobile/core/services/sound_service.dart';

// Mock Permission Service for vision tests
class MockPermissionServiceForVisionTest extends PermissionService {
  MockPermissionServiceForVisionTest() : super(AppLoggingService());

  @override
  Future<bool> isGranted(AppPermission appPerm) async => true;

  @override
  Future<bool> request(AppPermission appPerm) async => true;
}

// Mock Haptic Service to avoid native MethodChannel platform calls
class MockHapticServiceForVisionTest extends HapticService {
  MockHapticServiceForVisionTest() : super(AppLoggingService());

  @override
  Future<void> selection() async {}

  @override
  Future<void> light() async {}

  @override
  Future<void> medium() async {}

  @override
  Future<void> heavy() async {}
}

// Mock Sound Service to avoid native system sound platform calls
class MockSoundServiceForVisionTest extends SoundService {
  MockSoundServiceForVisionTest() : super(AppLoggingService());

  @override
  Future<void> playListening() async {}

  @override
  Future<void> playConfirmation() async {}

  @override
  Future<void> playSuccess() async {}
}

void main() {
  group('VisionEngine Unit Tests', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          permissionServiceProvider.overrideWithValue(
            MockPermissionServiceForVisionTest(),
          ),
          hapticServiceProvider.overrideWithValue(
            MockHapticServiceForVisionTest(),
          ),
          soundServiceProvider.overrideWithValue(
            MockSoundServiceForVisionTest(),
          ),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('Initializes with default offline state', () {
      final state = container.read(visionEngineProvider);

      expect(state.isActive, isFalse);
      expect(state.currentMode, equals(VisionMode.explain));
      expect(state.zoomLevel, equals(1.0));
      expect(state.isFlashOn, isFalse);
      expect(state.isFrontCamera, isFalse);
      expect(state.isRecording, isFalse);
      expect(state.gallery.isEmpty, isTrue);
      expect(state.detectedObjects.isEmpty, isTrue);
      expect(state.annotations.isEmpty, isTrue);
    });

    test('Starts and stops simulated camera feed correctly', () async {
      final notifier = container.read(visionEngineProvider.notifier);

      final started = await notifier.startVisionFeed();
      expect(started, isTrue);

      var state = container.read(visionEngineProvider);
      expect(state.isActive, isTrue);

      notifier.stopVisionFeed();
      state = container.read(visionEngineProvider);
      expect(state.isActive, isFalse);
      expect(state.detectedObjects.isEmpty, isTrue);
    });

    test('Toggles flash and camera lens configurations', () {
      final notifier = container.read(visionEngineProvider.notifier);

      expect(container.read(visionEngineProvider).isFlashOn, isFalse);
      notifier.toggleFlash();
      expect(container.read(visionEngineProvider).isFlashOn, isTrue);

      expect(container.read(visionEngineProvider).isFrontCamera, isFalse);
      notifier.flipCamera();
      expect(container.read(visionEngineProvider).isFrontCamera, isTrue);
    });

    test('Adjusts zoom level within valid bounds', () {
      final notifier = container.read(visionEngineProvider.notifier);

      notifier.setZoom(2.5);
      expect(container.read(visionEngineProvider).zoomLevel, equals(2.5));

      notifier.setZoom(10.0); // clamped to 4.0
      expect(container.read(visionEngineProvider).zoomLevel, equals(4.0));

      notifier.setZoom(-1.0); // clamped to 1.0
      expect(container.read(visionEngineProvider).zoomLevel, equals(1.0));
    });

    test('Captures mock photos and inserts into gallery', () async {
      final notifier = container.read(visionEngineProvider.notifier);
      await notifier.startVisionFeed();

      final photo = await notifier.capturePhoto();
      expect(photo.type, equals(MediaType.photo));
      expect(photo.path, contains('mock_vision_'));

      final state = container.read(visionEngineProvider);
      expect(state.gallery.length, equals(1));
      expect(state.gallery.first.id, equals(photo.id));
    });

    test('Starts and stops mock video recording correctly', () async {
      final notifier = container.read(visionEngineProvider.notifier);
      await notifier.startVisionFeed();

      expect(container.read(visionEngineProvider).isRecording, isFalse);
      notifier.startVideoRecording();
      expect(container.read(visionEngineProvider).isRecording, isTrue);

      notifier.stopVideoRecording();
      final state = container.read(visionEngineProvider);
      expect(state.isRecording, isFalse);
      expect(state.gallery.length, equals(1));
      expect(state.gallery.first.type, equals(MediaType.video));
    });

    test('Simulates document scanner progress', () async {
      final notifier = container.read(visionEngineProvider.notifier);
      await notifier.startVisionFeed();

      final scanFuture = notifier.simulateDocumentCapture();

      expect(container.read(visionEngineProvider).isScanningDoc, isTrue);

      await scanFuture;

      expect(container.read(visionEngineProvider).isScanningDoc, isFalse);
      expect(
        container.read(visionEngineProvider).documentScanProgress,
        equals(1.0),
      );
    });

    test('Adds and clears canvas annotation coordinates', () {
      final notifier = container.read(visionEngineProvider.notifier);

      notifier.addAnnotation(const Offset(100.0, 150.0));
      notifier.addAnnotation(const Offset(200.0, 250.0));

      var state = container.read(visionEngineProvider);
      expect(state.annotations.length, equals(2));
      expect(state.annotations.first, equals(const Offset(100.0, 150.0)));

      notifier.clearAnnotations();
      state = container.read(visionEngineProvider);
      expect(state.annotations.isEmpty, isTrue);
    });
  });
}
