import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/haptic_service.dart';
import '../../../core/services/sound_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/design_system_tokens.dart';
import 'glass_widgets.dart';

/// Base button wrapper that provides interactive scale animations (spring scale-down) on press.
class InteractiveScaleBounce extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const InteractiveScaleBounce({super.key, required this.child, this.onTap});

  @override
  State<InteractiveScaleBounce> createState() => _InteractiveScaleBounceState();
}

class _InteractiveScaleBounceState extends State<InteractiveScaleBounce>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.96,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => widget.onTap != null ? _controller.forward() : null,
      onTapUp: (_) {
        if (widget.onTap != null) {
          _controller.reverse();
          widget.onTap!();
        }
      },
      onTapCancel: () => widget.onTap != null ? _controller.reverse() : null,
      child: ScaleTransition(scale: _scaleAnimation, child: widget.child),
    );
  }
}

/// A premium action button that glows with the Apple Intelligence "Aura" gradient.
class GlowingActionButton extends ConsumerWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool isLoading;

  const GlowingActionButton({
    super.key,
    required this.text,
    this.onTap,
    this.icon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InteractiveScaleBounce(
      onTap: onTap != null
          ? () {
              ref.read(hapticServiceProvider).heavy();
              ref.read(soundServiceProvider).playConfirmation();
              onTap!();
            }
          : null,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          gradient: AppColors.auraGradient,
          boxShadow: AppElevation.intenseGlow,
        ),
        padding: const EdgeInsets.all(1.2), // fine border outline spacing
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg - 1.2),
            color: Colors.black.withValues(
              alpha: 0.9,
            ), // Keep internal fill dark for premium glow contrast
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isLoading)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              else ...[
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    text.toUpperCase(),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.telemetry(
                      color: Colors.white,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A glass-textured button ideal for secondary control prompts.
class GlassButton extends ConsumerWidget {
  final String text;
  final VoidCallback? onTap;
  final IconData? icon;

  const GlassButton({super.key, required this.text, this.onTap, this.icon});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;

    return InteractiveScaleBounce(
      onTap: onTap != null
          ? () {
              ref.read(hapticServiceProvider).medium();
              ref.read(soundServiceProvider).playConfirmation();
              onTap!();
            }
          : null,
      child: GlassContainer(
        borderRadius: AppRadius.md,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        opacity: 0.12,
        shadow: AppElevation.softShadow,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: colors.onSurface, size: 18),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                text,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Circular Voice Activator styled after Apple Intelligence and J.A.R.V.I.S.
class VoiceButton extends ConsumerStatefulWidget {
  final VoidCallback? onTap;
  final bool isListening;

  const VoiceButton({super.key, this.onTap, this.isListening = false});

  @override
  ConsumerState<VoiceButton> createState() => _VoiceButtonState();
}

class _VoiceButtonState extends ConsumerState<VoiceButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        final scale = 1.0 + (_pulseController.value * 0.15);
        final opacity = 0.4 * (1.0 - _pulseController.value);

        return InteractiveScaleBounce(
          onTap: () {
            if (widget.isListening) {
              ref.read(hapticServiceProvider).voiceStop();
              ref.read(soundServiceProvider).playConfirmation();
            } else {
              ref.read(hapticServiceProvider).voiceStart();
              ref.read(soundServiceProvider).playWakeSound();
            }
            if (widget.onTap != null) widget.onTap!();
          },
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Pulse Ring (Only visible during listening phase)
              if (widget.isListening)
                Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.jarvisCyan.withValues(alpha: opacity),
                    ),
                  ),
                ),
              // Inner glowing voice orb
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppColors.auraGradient,
                  boxShadow: widget.isListening
                      ? AppElevation.intenseGlow
                      : AppElevation.ambientGlow,
                ),
                child: const Icon(
                  Icons.mic_none_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Circular Camera Activator with J.A.R.V.I.S. style thin line telemetry indicators.
class CameraButton extends ConsumerWidget {
  final VoidCallback? onTap;

  const CameraButton({super.key, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark
        ? AppColors.jarvisCyan
        : AppColors.lightSecondary;

    return InteractiveScaleBounce(
      onTap: onTap != null
          ? () {
              ref.read(hapticServiceProvider).light();
              ref.read(soundServiceProvider).playConfirmation();
              onTap!();
            }
          : null,
      child: GlassContainer(
        width: 56,
        height: 56,
        borderRadius: AppRadius.circular,
        padding: EdgeInsets.zero,
        opacity: 0.1,
        child: Container(
          margin: const EdgeInsets.all(4.0),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: accentColor.withValues(alpha: 0.4),
              width: 1.0,
            ),
          ),
          child: Icon(
            Icons.camera_alt_outlined,
            color: isDark ? Colors.white : Colors.black,
            size: 20,
          ),
        ),
      ),
    );
  }
}

/// A compact quick-access widget with Nothing OS grid characteristics.
class QuickActionButton extends ConsumerWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;

  const QuickActionButton({
    super.key,
    required this.label,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InteractiveScaleBounce(
      onTap: onTap != null
          ? () {
              ref.read(hapticServiceProvider).light();
              onTap!();
            }
          : null,
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 0.8,
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: colors.onSurface, size: 22),
            Text(
              label.toUpperCase(),
              style: AppTypography.telemetry(
                color: colors.onSurface.withValues(alpha: 0.7),
                fontSize: 8,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
