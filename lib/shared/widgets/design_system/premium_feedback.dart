import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/design_system_tokens.dart';
import 'glass_widgets.dart';

// ============================================================================
// 1. PREMIUM DIALOG
// ============================================================================

/// Floating glass dialog with action triggers.
class PremiumDialog extends StatelessWidget {
  final String title;
  final String content;
  final Widget? customContent;
  final List<Widget> actions;

  const PremiumDialog({
    super.key,
    required this.title,
    required this.content,
    this.customContent,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xl,
      ),
      child: GlassContainer(
        borderRadius: AppRadius.xl,
        padding: const EdgeInsets.all(AppSpacing.lg),
        opacity: 0.1,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title.toUpperCase(),
              style: AppTypography.telemetry(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.jarvisCyan
                    : AppColors.lightSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (customContent != null)
              customContent!
            else
              Text(
                content,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.8),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: actions),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 2. PREMIUM BOTTOM SHEET
// ============================================================================

/// Frosted glass bottom drawer.
class PremiumBottomSheet extends StatelessWidget {
  final Widget child;
  final double? height;

  const PremiumBottomSheet({super.key, required this.child, this.height});

  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    double? height,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) => PremiumBottomSheet(height: height, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(bottom: mq.viewInsets.bottom),
      child: GlassContainer(
        height: height ?? (mq.size.height * 0.45),
        borderRadius: AppRadius.xxl,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        opacity: 0.12,
        child: Column(
          children: [
            // Slide indicator handle
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.circular),
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 3. PREMIUM SNACKBAR
// ============================================================================

/// Custom floating snackbar banner.
class PremiumSnackbar {
  PremiumSnackbar._();

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final borderColor = isError
        ? (isDark ? AppColors.darkError : AppColors.lightError)
        : (isDark ? AppColors.jarvisCyan : AppColors.lightSecondary);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
        padding: EdgeInsets.zero,
        margin: const EdgeInsets.all(AppSpacing.lg),
        content: GlassContainer(
          borderRadius: AppRadius.md,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          opacity: 0.15,
          child: Row(
            children: [
              Container(width: 3, height: 24, color: borderColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// 4. PREMIUM LOADING INDICATOR
// ============================================================================

/// J.A.R.V.I.S. style spinning ring loader.
class PremiumLoadingIndicator extends StatefulWidget {
  final double size;

  const PremiumLoadingIndicator({super.key, this.size = 40.0});

  @override
  State<PremiumLoadingIndicator> createState() =>
      _PremiumLoadingIndicatorState();
}

class _PremiumLoadingIndicatorState extends State<PremiumLoadingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final loaderColor = isDark
        ? AppColors.jarvisCyan
        : AppColors.lightSecondary;

    return RotationTransition(
      turns: _controller,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: CustomPaint(painter: _TelemetryRingPainter(color: loaderColor)),
      ),
    );
  }
}

class _TelemetryRingPainter extends CustomPainter {
  final Color color;

  _TelemetryRingPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addArc(
        Rect.fromLTWH(0, 0, size.width, size.height),
        0.0,
        4.8, // Partial circle ring Arc
      );

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ============================================================================
// 5. SHIMMER SKELETON SCREEN
// ============================================================================

/// Custom shimmer card block that uses simple timing to shift gradients.
class SkeletonScreen extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonScreen({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = AppRadius.md,
  });

  @override
  State<SkeletonScreen> createState() => _SkeletonScreenState();
}

class _SkeletonScreenState extends State<SkeletonScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _shimmerAnim = Tween<double>(begin: -1.5, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseBg = isDark ? const Color(0xFF1E1E22) : const Color(0xFFE5E5EA);
    final shineColor = isDark
        ? const Color(0xFF2C2C2F)
        : const Color(0xFFF2F2F7);

    return AnimatedBuilder(
      animation: _shimmerAnim,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              colors: [baseBg, shineColor, baseBg],
              stops: const [0.35, 0.5, 0.65],
              begin: Alignment(_shimmerAnim.value, -0.3),
              end: Alignment(_shimmerAnim.value + 1.0, 0.3),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// 6. TELEMETRY PROGRESS INDICATOR
// ============================================================================

/// Futuristic telemetry indicator.
class TelemetryProgressIndicator extends StatelessWidget {
  final double progress; // 0.0 to 1.0

  const TelemetryProgressIndicator({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = isDark ? AppColors.jarvisCyan : AppColors.lightSecondary;
    final trackColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'SYSTEM LOAD',
              style: AppTypography.telemetry(
                color: barColor.withValues(alpha: 0.8),
                fontSize: 8,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: AppTypography.telemetry(color: barColor, fontSize: 8),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          height: 3,
          decoration: BoxDecoration(
            color: trackColor,
            borderRadius: BorderRadius.circular(AppRadius.circular),
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progress.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: barColor,
                borderRadius: BorderRadius.circular(AppRadius.circular),
                boxShadow: AppElevation.ambientGlow,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 7. ERROR COMPONENT
// ============================================================================

/// Telemetry style error widget with reload callback trigger.
class ErrorComponent extends StatelessWidget {
  final String errorMessage;
  final VoidCallback onRetry;

  const ErrorComponent({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final errorColor = isDark ? AppColors.darkError : AppColors.lightError;

    return GlassContainer(
      borderRadius: AppRadius.lg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      opacity: 0.08,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.report_problem_outlined, color: errorColor, size: 24),
              const SizedBox(width: 12),
              Text(
                'CRITICAL ERROR',
                style: AppTypography.telemetry(color: errorColor, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            errorMessage,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: onRetry,
              icon: Icon(Icons.refresh_rounded, color: errorColor, size: 16),
              label: Text(
                'RELOAD',
                style: AppTypography.telemetry(color: errorColor, fontSize: 10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 8. EMPTY STATE COMPONENT
// ============================================================================

/// Sleek minimal empty view.
class EmptyStateComponent extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const EmptyStateComponent({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 48,
              color: colors.onSurface.withValues(alpha: 0.25),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title.toUpperCase(),
              style: AppTypography.telemetry(
                color: colors.onSurface.withValues(alpha: 0.6),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              description,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurface.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
