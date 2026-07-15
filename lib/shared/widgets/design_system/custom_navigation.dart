import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/design_system_tokens.dart';
import 'glass_widgets.dart';

// ============================================================================
// 1. PREMIUM FLOATING NAVIGATION BAR
// ============================================================================

/// Floating capsule navigation bar.
/// Sits above bottom edges of screen, matching Arc Browser style layouts.
class PremiumNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<PremiumNavigationBarItem> items;

  const PremiumNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark
        ? AppColors.jarvisCyan
        : AppColors.lightSecondary;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: GlassContainer(
        borderRadius: AppRadius.xxl,
        padding: const EdgeInsets.symmetric(vertical: 10),
        opacity: 0.12,
        shadow: AppElevation.glassShadow,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = index == currentIndex;

            return GestureDetector(
              onTap: () => onTap(index),
              behavior: HitTestBehavior.opaque,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  color: isSelected
                      ? activeColor.withValues(alpha: 0.08)
                      : Colors.transparent,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isSelected ? item.activeIcon ?? item.icon : item.icon,
                      color: isSelected
                          ? activeColor
                          : colors.onSurface.withValues(alpha: 0.4),
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.label.toUpperCase(),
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
          }),
        ),
      ),
    );
  }
}

class PremiumNavigationBarItem {
  final IconData icon;
  final IconData? activeIcon;
  final String label;

  const PremiumNavigationBarItem({
    required this.icon,
    this.activeIcon,
    required this.label,
  });
}

// ============================================================================
// 2. PREMIUM NAVIGATION RAIL
// ============================================================================

/// Vertical navigation rail for wide-screen devices.
class PremiumNavigationRail extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<PremiumNavigationBarItem> items;
  final Widget? header;
  final Widget? footer;

  const PremiumNavigationRail({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.header,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark
        ? AppColors.jarvisCyan
        : AppColors.lightSecondary;

    return GlassContainer(
      width: 88,
      borderRadius: 0, // Fits edge-to-edge vertically
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      opacity: 0.08,
      shadow: const [],
      child: Column(
        children: [
          if (header != null) ...[
            header!,
            const SizedBox(height: AppSpacing.xl),
          ],
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isSelected = index == currentIndex;

                return GestureDetector(
                  onTap: () => onTap(index),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        color: isSelected
                            ? activeColor.withValues(alpha: 0.08)
                            : Colors.transparent,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSelected
                                ? item.activeIcon ?? item.icon
                                : item.icon,
                            color: isSelected
                                ? activeColor
                                : colors.onSurface.withValues(alpha: 0.4),
                            size: 24,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.label.toUpperCase(),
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
                  ),
                );
              }),
            ),
          ),
          if (footer != null) footer as Widget,
        ],
      ),
    );
  }
}

// ============================================================================
// 3. PREMIUM APP BAR
// ============================================================================

/// Frosted transparent AppBar.
class PremiumAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;
  final Widget? leading;

  const PremiumAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: AppBar(
          backgroundColor: isDark
              ? Colors.black.withValues(alpha: 0.15)
              : Colors.white.withValues(alpha: 0.15),
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: leading,
          title: title,
          actions: actions,
          shape: Border(
            bottom: BorderSide(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
              width: 0.5,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
