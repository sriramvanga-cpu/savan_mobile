import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/design_system_tokens.dart';

/// A primitive layout container implementing high-end glassmorphism.
/// Leverages native OS backdrop filters for heavy hardware-accelerated blur.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final List<BoxShadow>? shadow;
  final double? width;
  final double? height;

  const GlassContainer({
    super.key,
    required this.child,
    this.blur = 20.0,
    this.opacity = 0.08,
    this.borderRadius = AppRadius.lg,
    this.padding,
    this.margin,
    this.shadow,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Adapt base glass fill color dynamically
    final baseColor = isDark
        ? Colors.black.withValues(alpha: opacity)
        : Colors.white.withValues(alpha: opacity);

    // Adapt metallic border gradient
    final borderGradient = isDark
        ? AppColors.darkGlassBorderGradient
        : AppColors.lightGlassBorderGradient;

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: shadow ?? AppElevation.glassShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: CustomPaint(
            painter: _GlassBorderPainter(
              borderRadius: borderRadius,
              borderGradient: borderGradient,
            ),
            child: Container(
              padding: padding ?? const EdgeInsets.all(AppSpacing.md),
              color: baseColor,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom painter to draw fine border lines with gradient highlights,
/// mimicking the metallic light reflection seen on high-end glass.
class _GlassBorderPainter extends CustomPainter {
  final double borderRadius;
  final Gradient borderGradient;

  _GlassBorderPainter({
    required this.borderRadius,
    required this.borderGradient,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));

    final paint = Paint()
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke
      ..shader = borderGradient.createShader(rect);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GlassBorderPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.borderGradient != borderGradient;
  }
}

/// Pre-configured card style using the glass container.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final List<BoxShadow>? shadow;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = AppRadius.xl,
    this.shadow,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      borderRadius: borderRadius,
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      margin: margin,
      shadow: shadow ?? AppElevation.glassShadow,
      opacity: 0.05,
      blur: 25.0,
      child: child,
    );
  }
}
