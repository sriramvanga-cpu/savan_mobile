import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

// ============================================================================
// 1. FADE AND SLIDE ANIMATION
// ============================================================================

/// Fades and slides the child widget up asynchronously when it is first mounted.
class FadeAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double delay; // delay factor in seconds

  const FadeAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 600),
    this.delay = 0.0,
  });

  @override
  State<FadeAnimation> createState() => _FadeAnimationState();
}

class _FadeAnimationState extends State<FadeAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _timer = Timer(Duration(milliseconds: (widget.delay * 1000).toInt()), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Transform.translate(
            offset: Offset(0, _slideAnimation.value),
            child: widget.child,
          ),
        );
      },
    );
  }
}

// ============================================================================
// 2. SCALE ANIMATION
// ============================================================================

/// Scales up the child widget when mounted.
class ScaleAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;
  final double delay;

  const ScaleAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 500),
    this.delay = 0.0,
  });

  @override
  State<ScaleAnimation> createState() => _ScaleAnimationState();
}

class _SkeletonScaleState extends State<ScaleAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ), // spring bounce-out effect
    );

    Future.delayed(Duration(milliseconds: (widget.delay * 1000).toInt()), () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(scale: _scaleAnimation, child: widget.child);
  }
}

// Re-map name mapping to match State naming standard
class _ScaleAnimationState extends _SkeletonScaleState {}

// ============================================================================
// 3. FLOATING CARD ANIMATION
// ============================================================================

/// Infinite vertical floating animation, making elements feel weightless.
class FloatingCardAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const FloatingCardAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<FloatingCardAnimation> createState() => _FloatingCardAnimationState();
}

class _FloatingCardAnimationState extends State<FloatingCardAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _translationAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat(reverse: true);
    _translationAnim = Tween<double>(begin: -6.0, end: 6.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _translationAnim,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _translationAnim.value),
          child: widget.child,
        );
      },
    );
  }
}

// ============================================================================
// 4. GRADIENT SHIFT ANIMATION
// ============================================================================

/// Moves linear gradient angles continuously to create a glowing wave feel.
class GradientShiftAnimation extends StatefulWidget {
  final Widget child;
  final Duration duration;

  const GradientShiftAnimation({
    super.key,
    required this.child,
    this.duration = const Duration(seconds: 6),
  });

  @override
  State<GradientShiftAnimation> createState() => _GradientShiftAnimationState();
}

class _GradientShiftAnimationState extends State<GradientShiftAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            final double rotateVal = _controller.value * 2 * math.pi;
            return LinearGradient(
              colors: const [
                Color(0xFF00F0FF),
                Color(0xFF5E5CE6),
                Color(0xFFFF2D55),
                Color(0xFF00F0FF),
              ],
              stops: const [0.0, 0.33, 0.66, 1.0],
              begin: Alignment(math.cos(rotateVal), math.sin(rotateVal)),
              end: Alignment(
                math.cos(rotateVal + math.pi),
                math.sin(rotateVal + math.pi),
              ),
            ).createShader(bounds);
          },
          child: widget.child,
        );
      },
    );
  }
}
