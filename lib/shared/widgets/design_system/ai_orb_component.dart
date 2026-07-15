import 'dart:math' as math;
import 'package:flutter/material.dart';

/// The active states of the Artificial Intelligence Orb.
enum AIOrbState {
  /// Slowly breathing, standby mode
  idle,

  /// Soft cyclic fade
  breathing,

  /// Spinning telemetry gears
  thinking,

  /// Listening voice input mode
  listening,

  /// Speaking feedback loop
  speaking,

  /// Rapid rotating loading arc
  loading,

  /// Static diagnostic alert
  error,

  /// Ambient successful link mode
  connected,

  /// Danger disconnected alert
  offline,

  /// Dual-energy matrix sweep
  generating,

  /// Large energetic concentric wave
  voiceWave,
}

/// The signature Savaan AI Orb widget.
/// Rotates, breathes, and morphs gradients based on the current [AIOrbState].
class AIOrbComponent extends StatefulWidget {
  final AIOrbState state;
  final double size;

  const AIOrbComponent({super.key, required this.state, this.size = 140});

  @override
  State<AIOrbComponent> createState() => _AIOrbComponentState();
}

class _AIOrbComponentState extends State<AIOrbComponent>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    // Infinite rotation for ticks
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();

    // Constant breathing/pulse loop
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);

    // Wave oscillator for liquid blob shifts
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _rotationController,
        _pulseController,
        _waveController,
      ]),
      builder: (context, child) {
        final double pulseVal = _pulseController.value;
        final double waveVal = _waveController.value;

        // Dynamic scale & glow mapping based on active Orb status
        double scale = 1.0;
        double glowRadius = 15.0;
        List<Color> gradientColors = [
          const Color(0xFF00F0FF), // Cyan
          const Color(0xFF5E5CE6), // Indigo
          const Color(0xFFFF2D55), // Pink
        ];

        switch (widget.state) {
          case AIOrbState.idle:
          case AIOrbState.breathing:
          case AIOrbState.connected:
            scale = 1.0 + (pulseVal * 0.04);
            glowRadius = 10.0 + (pulseVal * 6.0);
            gradientColors = [
              const Color(0xFF00F0FF),
              const Color(0xFF5E5CE6),
              const Color(0xFF00F0FF),
            ];
            break;
          case AIOrbState.thinking:
            scale = 0.98 + (pulseVal * 0.02);
            glowRadius = 12.0;
            gradientColors = [
              const Color(0xFF5E5CE6),
              const Color(0xFFBF5AF2), // Violet
              const Color(0xFF5E5CE6),
            ];
            break;
          case AIOrbState.listening:
          case AIOrbState.voiceWave:
            scale = 1.05 + (waveVal * 0.08);
            glowRadius = 15.0 + (waveVal * 12.0);
            gradientColors = [
              const Color(0xFF00F0FF),
              const Color(0xFF30D158), // Green
              const Color(0xFF00F0FF),
            ];
            break;
          case AIOrbState.speaking:
            scale = 1.02 + (waveVal * 0.06);
            glowRadius = 14.0 + (pulseVal * 8.0);
            gradientColors = [
              const Color(0xFFFF2D55),
              const Color(0xFFBF5AF2),
              const Color(0xFFFF2D55),
            ];
            break;
          case AIOrbState.loading:
            scale = 0.95 + (pulseVal * 0.02);
            glowRadius = 8.0;
            gradientColors = [
              const Color(0xFF5E5CE6),
              const Color(0xFFE5E5EA),
              const Color(0xFF5E5CE6),
            ];
            break;
          case AIOrbState.error:
          case AIOrbState.offline:
            scale = 1.0 + (pulseVal * 0.03);
            glowRadius = 12.0 + (pulseVal * 8.0);
            gradientColors = [
              const Color(0xFFFF453A), // Red
              const Color(0xFFFF9F0A), // Orange
              const Color(0xFFFF453A),
            ];
            break;
          case AIOrbState.generating:
            scale = 1.02 + (pulseVal * 0.05);
            glowRadius = 18.0;
            gradientColors = [
              const Color(0xFF00F0FF),
              const Color(0xFFFF2D55),
              const Color(0xFFBF5AF2),
            ];
            break;
        }

        return Transform.scale(
          scale: scale,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: gradientColors[0].withValues(alpha: 0.35),
                  blurRadius: glowRadius * 1.5,
                  spreadRadius: 1.0,
                ),
                BoxShadow(
                  color: gradientColors[1].withValues(alpha: 0.15),
                  blurRadius: glowRadius * 3.0,
                  spreadRadius: 2.0,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Outer rotating J.A.R.V.I.S. ticks
                RotationTransition(
                  turns: _rotationController,
                  child: CustomPaint(
                    size: Size(widget.size, widget.size),
                    painter: _OrbRingTicksPainter(
                      color: gradientColors[0].withValues(alpha: 0.5),
                    ),
                  ),
                ),

                // Liquid glowing core
                CustomPaint(
                  size: Size(widget.size * 0.8, widget.size * 0.8),
                  painter: _OrbCorePainter(
                    gradientColors: gradientColors,
                    waveOffset: _waveController.value,
                    state: widget.state,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Draws J.A.R.V.I.S. ticks along the telemetry ring.
class _OrbRingTicksPainter extends CustomPainter {
  final Color color;

  _OrbRingTicksPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw 4 diagnostic ticks on the outer perimeter
    for (int i = 0; i < 4; i++) {
      final double angle = i * math.pi / 2;
      final double startX = center.dx + (radius - 6) * math.cos(angle);
      final double startY = center.dy + (radius - 6) * math.sin(angle);
      final double endX = center.dx + radius * math.cos(angle);
      final double endY = center.dy + radius * math.sin(angle);

      canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Paints the animated fluid light core inside the orb.
class _OrbCorePainter extends CustomPainter {
  final List<Color> gradientColors;
  final double waveOffset;
  final AIOrbState state;

  _OrbCorePainter({
    required this.gradientColors,
    required this.waveOffset,
    required this.state,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final center = Offset(size.width / 2, size.height / 2);

    // Render multiple overlapping glowing blobs to simulate energy liquid/fluidity
    final double baseRadius = size.width * 0.38;

    // Blob 1
    final path1 = Path();
    final double offset1 =
        (state == AIOrbState.idle || state == AIOrbState.breathing)
        ? 3.0
        : 8.0 * math.sin(waveOffset * math.pi);
    path1.addOval(
      Rect.fromCircle(
        center: Offset(center.dx + offset1, center.dy - offset1),
        radius: baseRadius,
      ),
    );
    paint.shader = RadialGradient(
      colors: [gradientColors[0].withValues(alpha: 0.8), Colors.transparent],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path1, paint);

    // Blob 2
    final path2 = Path();
    final double offset2 =
        (state == AIOrbState.idle || state == AIOrbState.breathing)
        ? -2.0
        : -6.0 * math.cos(waveOffset * math.pi);
    path2.addOval(
      Rect.fromCircle(
        center: Offset(center.dx - offset2, center.dy + offset2),
        radius: baseRadius * 0.9,
      ),
    );
    paint.shader = RadialGradient(
      colors: [gradientColors[1].withValues(alpha: 0.7), Colors.transparent],
    ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(path2, paint);

    // Blob 3 (Accents)
    if (state == AIOrbState.speaking ||
        state == AIOrbState.listening ||
        state == AIOrbState.generating) {
      final path3 = Path();
      final double offset3 = 10.0 * math.sin(waveOffset * 2 * math.pi);
      path3.addOval(
        Rect.fromCircle(
          center: Offset(center.dx + offset3, center.dy + offset3),
          radius: baseRadius * 0.75,
        ),
      );
      paint.shader = RadialGradient(
        colors: [gradientColors[2].withValues(alpha: 0.65), Colors.transparent],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
      canvas.drawPath(path3, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _OrbCorePainter oldDelegate) {
    return oldDelegate.waveOffset != waveOffset || oldDelegate.state != state;
  }
}
