import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/design_system_tokens.dart';
import 'glass_widgets.dart';
import 'premium_buttons.dart';
import 'premium_feedback.dart';
import 'premium_inputs.dart';

// ============================================================================
// 1. TELEMETRY STATUS CARD
// ============================================================================

/// J.A.R.V.I.S. style diagnostic status dashboard card.
class TelemetryStatusCard extends StatelessWidget {
  final String title;
  final String statusValue;
  final double loadFactor; // 0.0 to 1.0

  const TelemetryStatusCard({
    super.key,
    required this.title,
    required this.statusValue,
    required this.loadFactor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title.toUpperCase(),
                style: AppTypography.telemetry(
                  color: colors.onSurface.withValues(alpha: 0.5),
                  fontSize: 10,
                ),
              ),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: loadFactor > 0.8 ? Colors.red : AppColors.lightSuccess,
                  boxShadow: AppElevation.ambientGlow,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            statusValue,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TelemetryProgressIndicator(progress: loadFactor),
        ],
      ),
    );
  }
}

// ============================================================================
// 2. CONTEXT CARD
// ============================================================================

/// Clean context wrapper highlighting localized details.
class ContextCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const ContextCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      borderRadius: AppRadius.md,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      opacity: 0.04,
      child: Row(
        children: [
          Icon(icon, color: colors.primary, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: AppTypography.telemetry(
                  color: colors.onSurface.withValues(alpha: 0.4),
                  fontSize: 8,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 3. NOTIFICATION CARD
// ============================================================================

/// Glowing notification banner featuring inline action commands.
class NotificationCard extends StatelessWidget {
  final String source;
  final String title;
  final String body;
  final VoidCallback? onDismiss;

  const NotificationCard({
    super.key,
    required this.source,
    required this.title,
    required this.body,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cyanGlow = isDark ? AppColors.jarvisCyan : AppColors.lightSecondary;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppElevation.softShadow,
      ),
      child: GlassContainer(
        borderRadius: AppRadius.lg,
        padding: const EdgeInsets.all(AppSpacing.md),
        opacity: 0.1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: cyanGlow,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      source.toUpperCase(),
                      style: AppTypography.telemetry(
                        color: colors.onSurface.withValues(alpha: 0.5),
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
                if (onDismiss != null)
                  GestureDetector(
                    onTap: onDismiss,
                    child: Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: colors.onSurface.withValues(alpha: 0.4),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              body,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 4. TIMELINE CARD
// ============================================================================

/// Flow scheduler item with vertical tracker indicators.
class TimelineCard extends StatelessWidget {
  final String time;
  final String title;
  final String subtitle;
  final bool isLast;
  final bool isActive;

  const TimelineCard({
    super.key,
    required this.time,
    required this.title,
    required this.subtitle,
    this.isLast = false,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark
        ? AppColors.jarvisCyan
        : AppColors.lightSecondary;
    final inactiveColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Step timeline indicators
          Column(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isActive ? activeColor : Colors.transparent,
                  border: Border.all(
                    color: isActive
                        ? activeColor
                        : colors.onSurface.withValues(alpha: 0.3),
                    width: 1.5,
                  ),
                  boxShadow: isActive ? AppElevation.ambientGlow : null,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 1,
                    color: isActive
                        ? activeColor.withValues(alpha: 0.5)
                        : inactiveColor,
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          // Info Block
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.lg),
              child: GlassContainer(
                borderRadius: AppRadius.md,
                padding: const EdgeInsets.all(AppSpacing.md),
                opacity: isActive ? 0.08 : 0.03,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      time,
                      style: AppTypography.telemetry(
                        color: isActive
                            ? activeColor
                            : colors.onSurface.withValues(alpha: 0.5),
                        fontSize: 8,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 5. PROJECT CARD
// ============================================================================

/// Glass card showing project metrics and loading ratios.
class ProjectCard extends StatelessWidget {
  final String title;
  final String tag;
  final double progress;
  final VoidCallback? onTap;

  const ProjectCard({
    super.key,
    required this.title,
    required this.tag,
    required this.progress,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GlassCard(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xxs,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.xs),
                color: colors.primary.withValues(alpha: 0.05),
              ),
              child: Text(
                tag.toUpperCase(),
                style: AppTypography.telemetry(
                  color: colors.primary,
                  fontSize: 8,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: AppSpacing.lg),
            TelemetryProgressIndicator(progress: progress),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 6. MEMORY CARD
// ============================================================================

/// Glass container representing organic system logs/memories.
class MemoryCard extends StatelessWidget {
  final String timestamp;
  final String caption;
  final String summary;

  const MemoryCard({
    super.key,
    required this.timestamp,
    required this.caption,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.memory_rounded,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.jarvisCyan
                    : AppColors.lightSecondary,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                timestamp.toUpperCase(),
                style: AppTypography.telemetry(
                  color: colors.onSurface.withValues(alpha: 0.4),
                  fontSize: 8,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            caption,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            summary,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 7. WEATHER CARD
// ============================================================================

/// Translucent weather snapshot dashboard card.
class WeatherCard extends StatelessWidget {
  final String location;
  final double temperature;
  final String condition;
  final IconData weatherIcon;

  const WeatherCard({
    super.key,
    required this.location,
    required this.temperature,
    required this.condition,
    required this.weatherIcon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GlassCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                location.toUpperCase(),
                style: AppTypography.telemetry(
                  color: colors.onSurface.withValues(alpha: 0.5),
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${temperature.toInt()}°',
                style: Theme.of(
                  context,
                ).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                condition,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
          Icon(
            weatherIcon,
            size: 56,
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.jarvisCyan
                : AppColors.lightSecondary,
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 8. TASK CARD
// ============================================================================

/// Interactive checklist items card featuring checkbox state.
class TaskCard extends StatelessWidget {
  final String label;
  final bool isCompleted;
  final ValueChanged<bool?> onChanged;

  const TaskCard({
    super.key,
    required this.label,
    required this.isCompleted,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      borderRadius: AppRadius.md,
      opacity: 0.05,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          PremiumCheckbox(value: isCompleted, onChanged: onChanged),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                decoration: isCompleted ? TextDecoration.lineThrough : null,
                color: isCompleted
                    ? colors.onSurface.withValues(alpha: 0.4)
                    : colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 9. CALENDAR CARD
// ============================================================================

/// Flat date micro-display layout.
class CalendarCard extends StatelessWidget {
  final String dayName;
  final int dateNumber;
  final String month;
  final bool isSelected;
  final VoidCallback? onTap;

  const CalendarCard({
    super.key,
    required this.dayName,
    required this.dateNumber,
    required this.month,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark
        ? AppColors.jarvisCyan
        : AppColors.lightSecondary;
    final colors = Theme.of(context).colorScheme;

    return InteractiveScaleBounce(
      onTap: onTap,
      child: GlassContainer(
        borderRadius: AppRadius.md,
        width: 60,
        height: 80,
        opacity: isSelected ? 0.12 : 0.04,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              dayName.toUpperCase(),
              style: AppTypography.telemetry(
                color: isSelected
                    ? activeColor
                    : colors.onSurface.withValues(alpha: 0.4),
                fontSize: 8,
              ),
            ),
            Text(
              '$dateNumber',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected ? activeColor : colors.onSurface,
              ),
            ),
            Text(
              month.toUpperCase(),
              style: AppTypography.telemetry(
                color: isSelected
                    ? activeColor
                    : colors.onSurface.withValues(alpha: 0.4),
                fontSize: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
