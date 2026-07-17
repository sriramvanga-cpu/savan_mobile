import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/vision/vision_engine.dart';
import '../../../../core/vision/models.dart';
import '../../../../shared/widgets/design_system/widget_library.dart';

class VisionScreen extends ConsumerStatefulWidget {
  const VisionScreen({super.key});

  @override
  ConsumerState<VisionScreen> createState() => _VisionScreenState();
}

class _VisionScreenState extends ConsumerState<VisionScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _shutterCtrl;
  late Animation<double> _shutterScale;

  bool _showAspectMenu = false;
  String _aspectRatio = '4:3';
  bool _showFlashScreen = false;

  @override
  void initState() {
    super.initState();
    _shutterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _shutterScale = Tween<double>(
      begin: 1.0,
      end: 0.85,
    ).animate(CurvedAnimation(parent: _shutterCtrl, curve: Curves.easeInOut));

    // Initialize camera preview feed on enter
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(visionEngineProvider.notifier).startVisionFeed();
    });
  }

  @override
  void dispose() {
    // Terminate camera feed on exit
    try {
      ref.read(visionEngineProvider.notifier).stopVisionFeed();
    } catch (_) {}
    _shutterCtrl.dispose();
    super.dispose();
  }

  void _triggerPhotoCapture() async {
    await _shutterCtrl.forward();
    await _shutterCtrl.reverse();

    // Trigger flash screen animation
    setState(() => _showFlashScreen = true);
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() => _showFlashScreen = false);
      }
    });

    await ref.read(visionEngineProvider.notifier).capturePhoto();
  }

  Color _getModeColor(VisionMode mode) {
    switch (mode) {
      case VisionMode.explain:
        return AppColors.jarvisCyan;
      case VisionMode.translate:
        return Colors.blue;
      case VisionMode.read:
        return Colors.teal;
      case VisionMode.scan:
        return Colors.green;
      case VisionMode.analyze:
        return Colors.amber;
      case VisionMode.search:
        return Colors.orange;
      case VisionMode.extract:
        return Colors.deepPurple;
      case VisionMode.summarize:
        return Colors.pink;
    }
  }

  @override
  Widget build(BuildContext context) {
    final visionState = ref.watch(visionEngineProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = kIsWeb || constraints.maxWidth > 800;

          Widget buildContent(double w, double h) {
            return Stack(
              children: [
                // ─── 1. SIMULATED CAMERA PREVIEW VIEWPORT ───
                Builder(
                  builder: (viewportContext) {
                    Widget buildCameraFeed(double viewportW, double viewportH) {
                      return Builder(
                        builder: (innerViewportContext) {
                          return GestureDetector(
                            onTapUp: (details) {
                              // Add point to annotation layer
                              final box = innerViewportContext.findRenderObject() as RenderBox?;
                              if (box != null) {
                                final localOffset = box.globalToLocal(details.globalPosition);
                                ref
                                    .read(visionEngineProvider.notifier)
                                    .addAnnotation(localOffset);
                              }
                            },
                            child: Container(
                              width: viewportW,
                              height: viewportH,
                              color: Colors.grey.shade900,
                              child: ClipRect(
                                child: Stack(
                                  children: [
                                    // Moving visual noise simulation representing camera live preview
                                    _CameraFeedSimulation(
                                      isFront: visionState.isFrontCamera,
                                      zoom: visionState.zoomLevel,
                                      modeColor: _getModeColor(visionState.currentMode),
                                    ),

                                    // Grid lines (3x3 guidelines overlay)
                                    const _CameraGridOverlay(),

                                    // Viewfinder corner focus frames
                                    _ViewfinderCorners(
                                      viewportWidth: viewportW,
                                      viewportHeight: viewportH,
                                    ),

                                    // ─── 2. OBJECT DETECTION BOUNDING BOXES OVERLAY ───
                                    if (visionState.detectedObjects.isNotEmpty)
                                      ...visionState.detectedObjects.map(
                                        (obj) => _buildBoundingBoxWidget(obj, viewportW, viewportH),
                                      ),

                                    // ─── 3. SCANNING LASER AND DOCUMENT GUIDES ───
                                    if (visionState.currentMode == VisionMode.scan &&
                                        visionState.latestScanResult != null)
                                      _buildScanOverlay(visionState.latestScanResult!, viewportW, viewportH),

                                    // Laser scan bar in Scan mode
                                    if (visionState.currentMode == VisionMode.scan)
                                      _LaserScanBar(viewportHeight: viewportH),

                                    // ─── 4. ANNOTATION LAYER INDICATORS ───
                                    if (visionState.annotations.isNotEmpty)
                                      ...visionState.annotations.map(
                                        (point) => _buildAnnotationPoint(point),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }

                    if (isWide) {
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 800,
                            maxHeight: 600,
                          ),
                          child: AspectRatio(
                            aspectRatio: 4 / 3,
                            child: LayoutBuilder(
                              builder: (context, viewportConstraints) {
                                return buildCameraFeed(
                                  viewportConstraints.maxWidth,
                                  viewportConstraints.maxHeight,
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    } else {
                      return buildCameraFeed(w, h);
                    }
                  },
                ),

                // ─── 5. SHUTTER FLASH SCREEN OVERLAY ───
                if (_showFlashScreen)
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    color: Colors.white,
                  ),

                // ─── 6. DOCUMENT SCANNING HUD OVERLAY ───
                if (visionState.isScanningDoc)
                  Container(
                    color: Colors.black.withValues(alpha: 0.6),
                    child: Center(
                      child: GlassContainer(
                        borderRadius: 24.0,
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              value: visionState.documentScanProgress,
                              color: AppColors.jarvisCyan,
                              strokeWidth: 5,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'CAPTURING DOCUMENT EDGE...',
                              style: AppTypography.telemetry(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Keep device steady',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: Colors.white60,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                // ─── 7. OCR / RECOGNIZED TEXT BANNER ───
                if (visionState.ocrText != null)
                  Positioned(
                    top: 130,
                    left: 20,
                    right: 20,
                    child: GlassContainer(
                      borderRadius: 16.0,
                      padding: const EdgeInsets.all(14),
                      opacity: 0.15,
                      child: Row(
                        children: [
                          Icon(
                            Icons.document_scanner_outlined,
                            color: _getModeColor(visionState.currentMode),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              visionState.ocrText!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ─── 8. ANNOTATION RESET GLASS CONTROLLER ───
                if (visionState.annotations.isNotEmpty)
                  Positioned(
                    top: 190,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: GestureDetector(
                        onTap: () => ref
                            .read(visionEngineProvider.notifier)
                            .clearAnnotations(),
                        child: GlassContainer(
                          borderRadius: 30.0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          opacity: 0.2,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.clear, color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                'CLEAR ANNOTATIONS',
                                style: AppTypography.telemetry(
                                  color: Colors.white,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                // ─── 9. PREMIUM VIEWPORT GLASS CONTROLS (TOP BAR) ───
                Positioned(
                  top: 50,
                  left: 20,
                  right: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Exit button
                      GestureDetector(
                        onTap: () {
                          ref.read(hapticServiceProvider).light();
                          context.pop();
                        },
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, color: Colors.white),
                        ),
                      ),

                      // Interactive configurations row
                      GlassContainer(
                        borderRadius: 30.0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        opacity: 0.1,
                        child: Row(
                          children: [
                            // Flash
                            IconButton(
                              icon: Icon(
                                visionState.isFlashOn
                                    ? Icons.flash_on
                                    : Icons.flash_off,
                                color: visionState.isFlashOn
                                    ? Colors.amber
                                    : Colors.white,
                              ),
                              onPressed: () => ref
                                  .read(visionEngineProvider.notifier)
                                  .toggleFlash(),
                            ),
                            // Aspect ratio selector
                            TextButton(
                              child: Text(
                                _aspectRatio,
                                style: AppTypography.telemetry(
                                  color: Colors.white,
                                  fontSize: 11,
                                ),
                              ),
                              onPressed: () =>
                                  setState(() => _showAspectMenu = !_showAspectMenu),
                            ),
                            // Front/back lens flip
                            IconButton(
                              icon: Icon(
                                visionState.isFrontCamera
                                    ? Icons.camera_front
                                    : Icons.camera_rear,
                                color: Colors.white,
                              ),
                              onPressed: () => ref
                                  .read(visionEngineProvider.notifier)
                                  .flipCamera(),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Aspect ratio drawer
                if (_showAspectMenu)
                  Positioned(
                    top: 105,
                    right: 80,
                    child: GlassContainer(
                      borderRadius: 12.0,
                      padding: const EdgeInsets.all(8),
                      opacity: 0.25,
                      child: Column(
                        children: ['1:1', '4:3', '16:9', 'Full'].map((ratio) {
                          return TextButton(
                            child: Text(
                              ratio,
                              style: AppTypography.telemetry(
                                color: _aspectRatio == ratio
                                    ? AppColors.jarvisCyan
                                    : Colors.white,
                                fontSize: 10,
                              ),
                            ),
                            onPressed: () {
                              setState(() {
                                _aspectRatio = ratio;
                                _showAspectMenu = false;
                              });
                              ref.read(hapticServiceProvider).light();
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                // ─── 10. PRESET ZOOM BUTTONS ───
                Positioned(
                  bottom: 250,
                  right: 20,
                  child: Column(
                    children: [4.0, 2.0, 1.0].map((zoomVal) {
                      final active = visionState.zoomLevel == zoomVal;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: GestureDetector(
                          onTap: () => ref
                              .read(visionEngineProvider.notifier)
                              .setZoom(zoomVal),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: active
                                  ? AppColors.jarvisCyan.withValues(alpha: 0.8)
                                  : Colors.black.withValues(alpha: 0.5),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: active ? AppColors.jarvisCyan : Colors.white30,
                              ),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${zoomVal.toInt()}x',
                              style: AppTypography.telemetry(
                                color: Colors.white,
                                fontSize: 9,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // ─── 11. PRESET VISION MODE SWITCHER (HORIZONTAL SCROLL) ───
                Positioned(
                  bottom: 145,
                  left: 0,
                  right: 0,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: VisionMode.values.map((mode) {
                        final active = visionState.currentMode == mode;
                        final modeColor = _getModeColor(mode);
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: GestureDetector(
                            onTap: () => ref
                                .read(visionEngineProvider.notifier)
                                .changeMode(mode),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: active
                                    ? modeColor.withValues(alpha: 0.25)
                                    : Colors.black.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: active ? modeColor : Colors.white12,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                mode.name.toUpperCase(),
                                style: AppTypography.telemetry(
                                  color: active ? Colors.white : Colors.white54,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // ─── 12. BOTTOM BAR (SHUTTER, GALLERY PREVIEW) ───
                Positioned(
                  bottom: 40,
                  left: 30,
                  right: 30,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Gallery Thumbnail Preview
                      GestureDetector(
                        onTap: () => _showGallerySheet(context, visionState.gallery),
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.white, width: 1.5),
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.grey.shade900,
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: visionState.gallery.isNotEmpty
                              ? const Icon(Icons.photo_library, color: Colors.white)
                              : const Icon(
                                  Icons.photo_library_outlined,
                                  color: Colors.white30,
                                ),
                        ),
                      ),

                      // Animated shutter button for photos (tap) and videos (hold)
                      GestureDetector(
                        onTap: _triggerPhotoCapture,
                        onLongPressStart: (_) => ref
                            .read(visionEngineProvider.notifier)
                            .startVideoRecording(),
                        onLongPressEnd: (_) => ref
                            .read(visionEngineProvider.notifier)
                            .stopVideoRecording(),
                        child: ScaleTransition(
                          scale: _shutterScale,
                          child: _buildPremiumShutterButton(visionState),
                        ),
                      ),

                      // Mock settings icon
                      GestureDetector(
                        onTap: () => ref.read(hapticServiceProvider).light(),
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.tune, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          return buildContent(constraints.maxWidth, constraints.maxHeight);
        },
      ),
    );
  }

  // Bounding box overlay drawing
  Widget _buildBoundingBoxWidget(
    DetectedObject obj,
    double viewportWidth,
    double viewportHeight,
  ) {
    return Positioned(
      left: obj.boundingBox.left * viewportWidth,
      top: obj.boundingBox.top * viewportHeight,
      width: obj.boundingBox.width * viewportWidth,
      height: obj.boundingBox.height * viewportHeight,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: _getModeColor(ref.read(visionEngineProvider).currentMode),
            width: 2.0,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Align(
          alignment: Alignment.topLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.6),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(6),
                bottomRight: Radius.circular(6),
              ),
            ),
            child: Text(
              '${obj.label} ${(obj.confidence * 100).toInt()}%',
              style: AppTypography.telemetry(color: Colors.white, fontSize: 9),
            ),
          ),
        ),
      ),
    );
  }

  // Scanning laser corner frames or document anchors drawing
  Widget _buildScanOverlay(
    ScanResult result,
    double viewportWidth,
    double viewportHeight,
  ) {
    if (result.type == ScanType.document && result.documentCorners != null) {
      // Draw quadrilateral edge overlay representing a scanned paper page
      return CustomPaint(
        painter: _DocumentEdgePainter(
          corners: result.documentCorners!,
          width: viewportWidth,
          height: viewportHeight,
        ),
      );
    } else {
      // Draw target reticle bounding brackets representing QR focus
      return Center(
        child: Container(
          width: 220,
          height: 220,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.green, width: 2),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    }
  }

  // Annotation Touch Circle
  Widget _buildAnnotationPoint(Offset point) {
    return Positioned(
      left: point.dx - 10,
      top: point.dy - 10,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: AppColors.jarvisCyan.withValues(alpha: 0.4),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.jarvisCyan, width: 2),
        ),
      ),
    );
  }

  // Animated shutter button widget
  Widget _buildPremiumShutterButton(VisionEngineState state) {
    if (state.isRecording) {
      return Container(
        width: 80,
        height: 80,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 4),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const _PulsingRedDot(),
                const SizedBox(width: 4),
                Text(
                  '${state.recordingDuration.inSeconds}s',
                  style: AppTypography.telemetry(
                    color: Colors.white,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      width: 80,
      height: 80,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 4),
      ),
      child: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  // Sliding sheet displaying image gallery
  void _showGallerySheet(BuildContext context, List<CapturedMedia> gallery) {
    ref.read(hapticServiceProvider).light();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _GalleryDrawerSheet(gallery: gallery),
    );
  }
}

// ============================================================================
// SIMULATED CAMERA PREVIEW PAINTER / FEED ANIMATIONS
// ============================================================================
class _CameraFeedSimulation extends StatefulWidget {
  final bool isFront;
  final double zoom;
  final Color modeColor;

  const _CameraFeedSimulation({
    required this.isFront,
    required this.zoom,
    required this.modeColor,
  });

  @override
  State<_CameraFeedSimulation> createState() => _CameraFeedSimulationState();
}

class _CameraFeedSimulationState extends State<_CameraFeedSimulation>
    with SingleTickerProviderStateMixin {
  late AnimationController _motionCtrl;

  @override
  void initState() {
    super.initState();
    _motionCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _motionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _motionCtrl,
      builder: (context, child) {
        // Slowly shifting lens flare coordinates
        final xShift = sin(_motionCtrl.value * 2 * pi) * 20;
        final yShift = cos(_motionCtrl.value * 2 * pi) * 20;

        return Transform.scale(
          scale: widget.zoom,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Dark background grid
              CustomPaint(
                painter: _TelemetryNoisePainter(
                  xOffset: xShift,
                  yOffset: yShift,
                  isFront: widget.isFront,
                ),
              ),

              // Mode-specific glowing focus blobs representing mock telemetry feeds
              Positioned(
                left: 100 + xShift,
                top: 150 + yShift,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: widget.modeColor.withValues(alpha: 0.12),
                        blurRadius: 70,
                        spreadRadius: 30,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TelemetryNoisePainter extends CustomPainter {
  final double xOffset;
  final double yOffset;
  final bool isFront;

  _TelemetryNoisePainter({
    required this.xOffset,
    required this.yOffset,
    required this.isFront,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 0.5;

    // Draw lens matrix nodes
    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        // Slight coordinate shift
        final cx = x + (sin(y + xOffset) * 2);
        final cy = y + (cos(x + yOffset) * 2);
        canvas.drawCircle(Offset(cx, cy), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _TelemetryNoisePainter oldDelegate) => true;
}

class _CameraGridOverlay extends StatelessWidget {
  const _CameraGridOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        children: [
          Expanded(child: _buildGridRow()),
          const Divider(height: 1, color: Colors.white24),
          Expanded(child: _buildGridRow()),
          const Divider(height: 1, color: Colors.white24),
          Expanded(child: _buildGridRow()),
        ],
      ),
    );
  }

  Widget _buildGridRow() {
    return const Row(
      children: [
        Expanded(child: SizedBox.shrink()),
        VerticalDivider(width: 1, color: Colors.white24),
        Expanded(child: SizedBox.shrink()),
        VerticalDivider(width: 1, color: Colors.white24),
        Expanded(child: SizedBox.shrink()),
      ],
    );
  }
}

class _ViewfinderCorners extends StatelessWidget {
  final double viewportWidth;
  final double viewportHeight;

  const _ViewfinderCorners({
    required this.viewportWidth,
    required this.viewportHeight,
  });

  @override
  Widget build(BuildContext context) {
    // Proportional offsets based on viewport dimensions
    final topOffset = viewportHeight * 0.15;
    final bottomOffset = viewportHeight * 0.275;
    final horizontalOffset = viewportWidth * 0.1;

    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Corner L-shapes
          Positioned(
            top: topOffset,
            left: horizontalOffset,
            child: _buildCorner(top: true, left: true),
          ),
          Positioned(
            top: topOffset,
            right: horizontalOffset,
            child: _buildCorner(top: true, left: false),
          ),
          Positioned(
            bottom: bottomOffset,
            left: horizontalOffset,
            child: _buildCorner(top: false, left: true),
          ),
          Positioned(
            bottom: bottomOffset,
            right: horizontalOffset,
            child: _buildCorner(top: false, left: false),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner({required bool top, required bool left}) {
    const size = 18.0;
    const thickness = 2.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          Positioned(
            top: top ? 0 : null,
            bottom: top ? null : 0,
            left: 0,
            right: 0,
            child: Container(height: thickness, color: Colors.white70),
          ),
          Positioned(
            top: 0,
            bottom: 0,
            left: left ? 0 : null,
            right: left ? null : 0,
            child: Container(width: thickness, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _LaserScanBar extends StatefulWidget {
  final double viewportHeight;
  const _LaserScanBar({required this.viewportHeight});

  @override
  State<_LaserScanBar> createState() => _LaserScanBarState();
}

class _LaserScanBarState extends State<_LaserScanBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _laserCtrl;
  late Animation<double> _laserPosition;

  @override
  void initState() {
    super.initState();
    _laserCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _laserPosition = Tween<double>(
      begin: 0.22,
      end: 0.70,
    ).animate(CurvedAnimation(parent: _laserCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _laserCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _laserPosition,
      builder: (context, child) {
        return Positioned(
          top: _laserPosition.value * widget.viewportHeight,
          left: 50,
          right: 50,
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.8),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ],
              color: Colors.greenAccent,
            ),
          ),
        );
      },
    );
  }
}

class _DocumentEdgePainter extends CustomPainter {
  final List<Offset> corners;
  final double width;
  final double height;

  _DocumentEdgePainter({
    required this.corners,
    required this.width,
    required this.height,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.blueAccent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path();
    path.moveTo(corners[0].dx * width, corners[0].dy * height);
    path.lineTo(corners[1].dx * width, corners[1].dy * height);
    path.lineTo(corners[2].dx * width, corners[2].dy * height);
    path.lineTo(corners[3].dx * width, corners[3].dy * height);
    path.close();

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);

    // Draw scanning anchors
    final anchorPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (final c in corners) {
      canvas.drawCircle(Offset(c.dx * width, c.dy * height), 6.0, anchorPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DocumentEdgePainter oldDelegate) => true;
}

class _PulsingRedDot extends StatefulWidget {
  const _PulsingRedDot();

  @override
  State<_PulsingRedDot> createState() => _PulsingRedDotState();
}

class _PulsingRedDotState extends State<_PulsingRedDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.7, end: 1.2).animate(_pulseCtrl),
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

// Sliding drawer showing recent vision records
class _GalleryDrawerSheet extends StatelessWidget {
  final List<CapturedMedia> gallery;

  const _GalleryDrawerSheet({required this.gallery});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: MediaQuery.of(context).size.height * 0.70,
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkBackground.withValues(alpha: 0.95)
            : Colors.white.withValues(alpha: 0.95),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Container(
            width: 48,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SAVAAN VISION ARCHIVE',
                  style: AppTypography.telemetry(
                    color: theme.colorScheme.primary,
                    fontSize: 11,
                  ),
                ),
                Text(
                  '${gallery.length} items',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          Expanded(
            child: gallery.isEmpty
                ? Center(
                    child: Text(
                      'No media captures resolved.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.4,
                        ),
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(24),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 0.8,
                        ),
                    itemCount: gallery.length,
                    itemBuilder: (context, index) {
                      final item = gallery[index];
                      final isVideo = item.type == MediaType.video;

                      return Container(
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Container(
                                color: Colors.grey.shade900,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    const Icon(
                                      Icons.image,
                                      color: Colors.white24,
                                      size: 40,
                                    ),
                                    if (isVideo)
                                      Container(
                                        width: 36,
                                        height: 36,
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(
                                            alpha: 0.6,
                                          ),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isVideo
                                        ? 'VIDEO RECORDING'
                                        : 'PHOTO SNAPPING',
                                    style: AppTypography.telemetry(
                                      color: isVideo
                                          ? Colors.red
                                          : AppColors.jarvisCyan,
                                      fontSize: 8,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    item.recognizedText ??
                                        'No telemetry description.',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
