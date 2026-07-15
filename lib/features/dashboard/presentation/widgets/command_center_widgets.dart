import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/design_system/widget_library.dart';
import '../../../../shared/widgets/conversation_sheet.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/routing/app_router.dart';
import '../providers/dashboard_providers.dart';

/// Non-const helper: converts a runtime int code-point to an [IconData].
/// Required because [IconData]'s constructor is const, which means
/// passing a runtime variable directly triggers the
/// non_const_argument_for_const_parameter lint.
IconData _iconData(int codePoint) =>
    // ignore: non_const_argument_for_const_parameter
    IconData(codePoint, fontFamily: 'MaterialIcons');

// ============================================================================
// 1. COMMAND CENTER TOP BAR
// ============================================================================

/// Floating glass top bar showing time, greeting, weather, battery, location.
/// The clock ticks live via the [clockProvider] stream.
class CommandCenterTopBar extends ConsumerWidget {
  const CommandCenterTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final clockAsync = ref.watch(clockProvider);
    final batteryAsync = ref.watch(batteryProvider);
    final weatherAsync = ref.watch(initialWeatherProvider);
    final isDark = theme.brightness == Brightness.dark;

    final now = clockAsync.valueOrNull ?? DateTime.now();
    final hour = now.hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
        ? 'Good Afternoon'
        : 'Good Evening';
    final timeStr =
        '${hour % 12 == 0 ? 12 : hour % 12}:${now.minute.toString().padLeft(2, '0')} ${hour < 12 ? 'AM' : 'PM'}';
    final battery = batteryAsync.valueOrNull ?? 84;
    final temp = weatherAsync.valueOrNull?['temperature'];
    final tempStr = temp != null ? '${temp.toStringAsFixed(0)}°C' : '27°C';

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.9)
            : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar + greeting
          _TopBarAvatar(greeting: greeting),
          const SizedBox(width: 12),

          // Time + date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  timeStr,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  _formatDate(now),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),

          // Status icons row
          Row(
            children: [
              _StatusPill(
                icon: Icons.wb_sunny_rounded,
                label: tempStr,
                color: Colors.orange,
              ),
              const SizedBox(width: 8),
              _BatteryPill(level: battery),
              const SizedBox(width: 8),
              const _StatusPill(
                icon: Icons.wifi_rounded,
                label: 'Online',
                color: AppColors.darkSuccess,
              ),
            ],
          ),

          const SizedBox(width: 12),
          // Notification badge
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined, size: 22),
                onPressed: () {},
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.nothingRed,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.nothingRed.withValues(alpha: 0.5),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }
}

class _TopBarAvatar extends StatelessWidget {
  final String greeting;
  const _TopBarAvatar({required this.greeting});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: AppColors.auraGradient,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.primary.withValues(alpha: 0.3),
              blurRadius: 8,
            ),
          ],
        ),
        child: const Center(
          child: Text(
            'S',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _StatusPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: AppTypography.telemetry(color: color, fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _BatteryPill extends StatelessWidget {
  final int level;
  const _BatteryPill({required this.level});

  @override
  Widget build(BuildContext context) {
    final color = level > 50
        ? AppColors.darkSuccess
        : level > 20
        ? Colors.orange
        : AppColors.nothingRed;
    return _StatusPill(
      icon: Icons.battery_5_bar_rounded,
      label: '$level%',
      color: color,
    );
  }
}

// ============================================================================
// 2. HERO ORB SECTION
// ============================================================================

/// The central AI Orb with breathing glow, telemetry rings, and state label.
/// Orb state is passed in from the parent so it can be toggled by voice/tap.
class HeroOrbSection extends StatefulWidget {
  final AIOrbState orbState;
  final VoidCallback onTap;

  const HeroOrbSection({
    super.key,
    required this.orbState,
    required this.onTap,
  });

  @override
  State<HeroOrbSection> createState() => _HeroOrbSectionState();
}

class _HeroOrbSectionState extends State<HeroOrbSection>
    with SingleTickerProviderStateMixin {
  late AnimationController _ringController;
  late Animation<double> _ringAnimation;

  @override
  void initState() {
    super.initState();
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _ringAnimation = Tween<double>(begin: 0.85, end: 1.05).animate(
      CurvedAnimation(parent: _ringController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ringController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final orbColor = _getOrbColor(theme);
    final stateLabel = widget.orbState.name.toUpperCase();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      child: Column(
        children: [
          // Telemetry label
          Text(
            'SAVAAN AMBIENT INTELLIGENCE',
            style: AppTypography.telemetry(
              color: theme.colorScheme.primary.withValues(alpha: 0.4),
              fontSize: 9,
            ),
          ),
          const SizedBox(height: 24),

          // Orb + pulsing rings
          GestureDetector(
            onTap: widget.onTap,
            child: AnimatedBuilder(
              animation: _ringAnimation,
              builder: (context, child) {
                return SizedBox(
                  width: 220,
                  height: 220,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Outer ambient glow ring
                      Transform.scale(
                        scale: _ringAnimation.value,
                        child: Container(
                          width: 200,
                          height: 200,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: orbColor.withValues(alpha: 0.08),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                      // Mid telemetry ring
                      Transform.scale(
                        scale: 2.0 - _ringAnimation.value,
                        child: Container(
                          width: 180,
                          height: 180,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: orbColor.withValues(alpha: 0.12),
                              width: 0.5,
                            ),
                          ),
                        ),
                      ),
                      // Glow bloom
                      Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: orbColor.withValues(alpha: 0.2),
                              blurRadius: 60,
                              spreadRadius: 20,
                            ),
                          ],
                        ),
                      ),
                      // The actual orb
                      AIOrbComponent(state: widget.orbState, size: 140),
                    ],
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // State label + telemetry bars
          Column(
            children: [
              Text(
                stateLabel,
                style: AppTypography.telemetry(color: orbColor, fontSize: 11),
              ),
              const SizedBox(height: 4),
              Text(
                'TAP TO INVOKE · HOLD TO LISTEN',
                style: AppTypography.telemetry(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  fontSize: 8,
                ),
              ),
              const SizedBox(height: 16),
              // Mini telemetry scanline bars
              _TelemetryBars(color: orbColor),
            ],
          ),
        ],
      ),
    );
  }

  Color _getOrbColor(ThemeData theme) {
    switch (widget.orbState) {
      case AIOrbState.listening:
        return Colors.teal;
      case AIOrbState.thinking:
        return Colors.indigo;
      case AIOrbState.speaking:
        return AppColors.jarvisCyan;
      case AIOrbState.error:
        return AppColors.darkError;
      case AIOrbState.offline:
        return Colors.grey;
      case AIOrbState.generating:
        return Colors.amber;
      default:
        return theme.colorScheme.primary;
    }
  }
}

class _TelemetryBars extends StatefulWidget {
  final Color color;
  const _TelemetryBars({required this.color});

  @override
  State<_TelemetryBars> createState() => _TelemetryBarsState();
}

class _TelemetryBarsState extends State<_TelemetryBars>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(18, (i) {
            final h = 2.0 + _rng.nextDouble() * 10 * _ctrl.value;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              width: 2,
              height: h.clamp(2.0, 12.0),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(1),
              ),
            );
          }),
        );
      },
    );
  }
}

// ============================================================================
// 3. TODAY'S BRIEF CARD
// ============================================================================

/// Intelligent morning briefing pulled from mock context services.
/// Each bullet animates in on first paint via staggered FadeAnimation.
class TodayBriefCard extends ConsumerWidget {
  const TodayBriefCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(todayBriefProvider);

    return _SectionWrapper(
      label: 'TODAY\'S BRIEF',
      child: GlassCard(
        borderRadius: AppRadius.xl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int i = 0; i < items.length; i++)
              FadeAnimation(
                delay: i * 0.06,
                child: _BriefItem(
                  item: items[i],
                  isHeader: items[i]['isHeader'] as bool,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BriefItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool isHeader;
  const _BriefItem({required this.item, required this.isHeader});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (isHeader) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          item['text'] as String,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.2,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            _iconData(item['icon'] as int),
            size: 15,
            color: theme.colorScheme.primary.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              item['text'] as String,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 4. QUICK ACTIONS GRID
// ============================================================================

/// 2-column grid of animated quick-action cards with gradient icons.
class QuickActionsGrid extends ConsumerWidget {
  const QuickActionsGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actions = ref.watch(quickActionsProvider);

    return _SectionWrapper(
      label: 'QUICK ACTIONS',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.85,
        ),
        itemCount: actions.length,
        itemBuilder: (context, i) {
          return FadeAnimation(
            delay: i * 0.04,
            child: _QuickActionCard(action: actions[i]),
          );
        },
      ),
    );
  }
}

class _QuickActionCard extends ConsumerStatefulWidget {
  final Map<String, dynamic> action;
  const _QuickActionCard({required this.action});

  @override
  ConsumerState<_QuickActionCard> createState() => _QuickActionCardState();
}

class _QuickActionCardState extends ConsumerState<_QuickActionCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.93,
      upperBound: 1.0,
    )..value = 1.0;
    _scale = _ctrl;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = Color(widget.action['color'] as int);
    final icon = _iconData(widget.action['icon'] as int);
    final label = widget.action['label'] as String;

    return GestureDetector(
      onTapDown: (_) => _ctrl.reverse(),
      onTapUp: (_) => _ctrl.forward(),
      onTapCancel: () => _ctrl.forward(),
      onTap: () {
        ref.read(hapticServiceProvider).selection();
        if (label.contains('Automations')) {
          context.push(AppRoutes.automation);
        } else if (label.contains('Camera') || label.contains('Scan')) {
          context.push(AppRoutes.vision);
        } else if (label.contains('Talk')) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => const ConversationSheet(),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Triggered Action: ${label.replaceAll('\n', ' ')}'),
              duration: const Duration(seconds: 1),
            ),
          );
        }
      },
      child: ScaleTransition(
        scale: _scale,
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurface.withValues(alpha: 0.8)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.2)),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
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
// 5. ACTIVE PROJECTS CAROUSEL
// ============================================================================

class ActiveProjectsSection extends ConsumerWidget {
  const ActiveProjectsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final projectsAsync = ref.watch(projectsProvider);

    return _SectionWrapper(
      label: 'ACTIVE PROJECTS',
      child: projectsAsync.when(
        loading: () => const _SectionSkeleton(),
        error: (e, _) => const SizedBox.shrink(),
        data: (projects) => SizedBox(
          height: 158,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            itemCount: projects.length,
            separatorBuilder: (_, i) => const SizedBox(width: 12),
            itemBuilder: (context, i) => FadeAnimation(
              delay: i * 0.08,
              child: _ProjectCard(project: projects[i]),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProjectCard extends StatelessWidget {
  final Map<String, dynamic> project;
  const _ProjectCard({required this.project});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final color = Color(project['color'] as int);
    final progress = project['progress'] as double;

    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.9)
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              project['status'] as String,
              style: AppTypography.telemetry(color: color, fontSize: 8),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            project['name'] as String,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            project['description'] as String,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const Spacer(),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: color.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(progress * 100).toInt()}%',
                style: AppTypography.telemetry(color: color, fontSize: 9),
              ),
              Text(
                project['lastActivity'] as String,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 6. SMART SUGGESTIONS ROW
// ============================================================================

class SmartSuggestionsSection extends ConsumerWidget {
  const SmartSuggestionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestions = ref.watch(suggestionsProvider);

    return _SectionWrapper(
      label: 'SAVAAN SUGGESTS',
      child: Column(
        children: [
          for (int i = 0; i < suggestions.length; i++)
            FadeAnimation(
              delay: i * 0.05,
              child: _SuggestionRow(suggestion: suggestions[i]),
            ),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  final Map<String, dynamic> suggestion;
  const _SuggestionRow({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final priority = suggestion['priority'] as String;
    final priorityColor = priority == 'HIGH'
        ? AppColors.nothingRed
        : priority == 'MEDIUM'
        ? Colors.orange
        : theme.colorScheme.onSurface.withValues(alpha: 0.3);
    final icon = _iconData(suggestion['icon'] as int);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  suggestion['text'] as String,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  suggestion['category'] as String,
                  style: AppTypography.telemetry(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: priorityColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              priority,
              style: AppTypography.telemetry(color: priorityColor, fontSize: 7),
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            Icons.arrow_forward_ios_rounded,
            size: 12,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 7. CALENDAR EVENTS SECTION
// ============================================================================

class CalendarEventsSection extends ConsumerWidget {
  const CalendarEventsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(calendarProvider);

    return _SectionWrapper(
      label: 'TODAY\'S CALENDAR',
      child: eventsAsync.when(
        loading: () => const _SectionSkeleton(),
        error: (e, _) => const SizedBox.shrink(),
        data: (events) => Column(
          children: [
            for (int i = 0; i < events.length; i++)
              FadeAnimation(
                delay: i * 0.07,
                child: _EventCard(event: events[i]),
              ),
          ],
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final Map<String, dynamic> event;
  const _EventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.7)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          // Time pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              event['time'] as String,
              style: AppTypography.telemetry(
                color: theme.colorScheme.primary,
                fontSize: 9,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event['title'] as String,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  event['duration'] as String,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.45),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 8. TASKS SECTION
// ============================================================================

class TasksSection extends ConsumerStatefulWidget {
  const TasksSection({super.key});

  @override
  ConsumerState<TasksSection> createState() => _TasksSectionState();
}

class _TasksSectionState extends ConsumerState<TasksSection> {
  final Set<String> _completed = {'t2'};

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider);

    return _SectionWrapper(
      label: 'TASKS',
      child: tasksAsync.when(
        loading: () => const _SectionSkeleton(),
        error: (e, _) => const SizedBox.shrink(),
        data: (tasks) => Column(
          children: [
            for (int i = 0; i < tasks.length; i++)
              FadeAnimation(
                delay: i * 0.07,
                child: _TaskRow(
                  task: tasks[i],
                  isCompleted: _completed.contains(tasks[i]['id']),
                  onToggle: (val) {
                    setState(() {
                      if (val) {
                        _completed.add(tasks[i]['id'] as String);
                      } else {
                        _completed.remove(tasks[i]['id'] as String);
                      }
                    });
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  final Map<String, dynamic> task;
  final bool isCompleted;
  final ValueChanged<bool> onToggle;
  const _TaskRow({
    required this.task,
    required this.isCompleted,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isCompleted
            ? AppColors.darkSuccess.withValues(alpha: 0.05)
            : isDark
            ? AppColors.darkSurface.withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isCompleted
              ? AppColors.darkSuccess.withValues(alpha: 0.25)
              : isDark
              ? AppColors.darkBorder
              : AppColors.lightBorder,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => onToggle(!isCompleted),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? AppColors.darkSuccess : Colors.transparent,
                border: Border.all(
                  color: isCompleted
                      ? AppColors.darkSuccess
                      : theme.colorScheme.onSurface.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              child: isCompleted
                  ? const Icon(
                      Icons.check_rounded,
                      size: 13,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              task['title'] as String,
              style: theme.textTheme.bodyMedium?.copyWith(
                decoration: isCompleted ? TextDecoration.lineThrough : null,
                color: isCompleted
                    ? theme.colorScheme.onSurface.withValues(alpha: 0.4)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 9. WEATHER WIDGET
// ============================================================================

class WeatherSection extends ConsumerWidget {
  const WeatherSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final weatherAsync = ref.watch(initialWeatherProvider);

    return _SectionWrapper(
      label: 'WEATHER',
      child: weatherAsync.when(
        loading: () => const _SectionSkeleton(height: 120),
        error: (e, _) => const SizedBox.shrink(),
        data: (w) {
          final temp = (w['temperature'] as double).toStringAsFixed(0);
          return GlassCard(
            borderRadius: AppRadius.xl,
            child: Row(
              children: [
                // Main temp display
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$temp°C',
                        style: theme.textTheme.displayMedium?.copyWith(
                          fontWeight: FontWeight.w300,
                          letterSpacing: -2,
                        ),
                      ),
                      Text(
                        w['condition'] as String,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _WeatherStat(
                            icon: Icons.water_drop_outlined,
                            label: '${w['humidity'].toInt()}%',
                          ),
                          const SizedBox(width: 12),
                          _WeatherStat(
                            icon: Icons.air_rounded,
                            label: '${w['wind_speed']} km/h',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Animated weather icon
                _WeatherIcon(condition: w['condition'] as String),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WeatherStat extends StatelessWidget {
  final IconData icon;
  final String label;
  const _WeatherStat({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          icon,
          size: 13,
          color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

class _WeatherIcon extends StatefulWidget {
  final String condition;
  const _WeatherIcon({required this.condition});

  @override
  State<_WeatherIcon> createState() => _WeatherIconState();
}

class _WeatherIconState extends State<_WeatherIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) => Transform.translate(
        offset: Offset(0, -4 * _ctrl.value),
        child: Icon(
          Icons.wb_sunny_rounded,
          size: 72,
          color: Colors.orange.withValues(alpha: 0.7 + 0.3 * _ctrl.value),
        ),
      ),
    );
  }
}

// ============================================================================
// 10. NOW PLAYING CARD
// ============================================================================

class NowPlayingCard extends ConsumerStatefulWidget {
  const NowPlayingCard({super.key});

  @override
  ConsumerState<NowPlayingCard> createState() => _NowPlayingCardState();
}

class _NowPlayingCardState extends ConsumerState<NowPlayingCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _diskCtrl;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _diskCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _diskCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final track = ref.watch(nowPlayingProvider);
    final progress = track['progress'] as double;

    return _SectionWrapper(
      label: 'NOW PLAYING',
      child: GlassCard(
        borderRadius: AppRadius.xl,
        child: Row(
          children: [
            // Spinning disk art
            AnimatedBuilder(
              animation: _diskCtrl,
              builder: (context, _) => Transform.rotate(
                angle: _isPlaying ? _diskCtrl.value * 2 * math.pi : 0,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const SweepGradient(
                      colors: [
                        Color(0xFF1a1a2e),
                        Color(0xFF16213e),
                        Color(0xFF0f3460),
                        Color(0xFF1a1a2e),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.purple.withValues(alpha: 0.3),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: const Center(
                    child: CircleAvatar(
                      radius: 8,
                      backgroundColor: Colors.white24,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Track info + controls
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track['title'] as String,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    track['artist'] as String,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Progress bar
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: theme.colorScheme.onSurface.withValues(
                        alpha: 0.1,
                      ),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                      minHeight: 2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        track['position'] as String,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                      Text(
                        track['duration'] as String,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Controls
            Column(
              children: [
                IconButton(
                  icon: Icon(
                    _isPlaying
                        ? Icons.pause_circle_rounded
                        : Icons.play_circle_rounded,
                    size: 36,
                    color: theme.colorScheme.primary,
                  ),
                  onPressed: () {
                    setState(() => _isPlaying = !_isPlaying);
                    if (_isPlaying) {
                      _diskCtrl.repeat();
                    } else {
                      _diskCtrl.stop();
                    }
                  },
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// 11. DEVICE STATUS SECTION
// ============================================================================

class DeviceStatusSection extends ConsumerWidget {
  const DeviceStatusSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(devicesProvider);

    return _SectionWrapper(
      label: 'CONNECTED DEVICES',
      child: Column(
        children: [
          for (int i = 0; i < devices.length; i++)
            FadeAnimation(
              delay: i * 0.07,
              child: _DeviceRow(device: devices[i]),
            ),
        ],
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  final Map<String, dynamic> device;
  const _DeviceRow({required this.device});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final status = device['status'] as String;
    final battery = device['battery'] as int;
    final isConnected = status == 'connected';
    final statusColor = isConnected ? AppColors.darkSuccess : Colors.orange;
    final icon = _iconData(device['icon'] as int);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSurface.withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: statusColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device['name'] as String,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  device['lastSync'] as String,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          // Battery indicator
          Row(
            children: [
              Icon(
                Icons.battery_5_bar_rounded,
                size: 14,
                color: battery > 50
                    ? AppColors.darkSuccess
                    : battery > 20
                    ? Colors.orange
                    : AppColors.nothingRed,
              ),
              const SizedBox(width: 2),
              Text(
                '$battery%',
                style: AppTypography.telemetry(color: statusColor, fontSize: 9),
              ),
            ],
          ),
          const SizedBox(width: 8),
          // Status dot
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor,
              boxShadow: [
                BoxShadow(
                  color: statusColor.withValues(alpha: 0.5),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// 12. NOTIFICATION SUMMARY SECTION
// ============================================================================

class NotificationSummarySection extends ConsumerWidget {
  const NotificationSummarySection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(notificationsProvider);
    final theme = Theme.of(context);

    return _SectionWrapper(
      label: 'NOTIFICATION SUMMARY',
      child: notifAsync.when(
        loading: () => const _SectionSkeleton(),
        error: (e, _) => const SizedBox.shrink(),
        data: (notifs) => GlassCard(
          borderRadius: AppRadius.xl,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary headline
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.nothingRed,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${notifs.length} notifications summarized by Savaan',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // Fixed summary items
              for (final item in [
                '📦 Package arriving between 2–4 PM today.',
                '📅 Team meeting moved to 3:30 PM.',
                '🔴 savaan_core repository build failed.',
                '✉️ Important email from Rahul waiting.',
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    item,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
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
// 13. MEMORY TIMELINE SECTION
// ============================================================================

class MemoryTimelineSection extends ConsumerWidget {
  const MemoryTimelineSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memoriesAsync = ref.watch(memoriesProvider);

    return _SectionWrapper(
      label: 'MEMORY TIMELINE',
      child: memoriesAsync.when(
        loading: () => const _SectionSkeleton(),
        error: (e, _) => const SizedBox.shrink(),
        data: (memories) => Column(
          children: [
            for (int i = 0; i < memories.length; i++)
              FadeAnimation(
                delay: i * 0.07,
                child: _MemoryTimelineItem(
                  memory: memories[i],
                  isLast: i == memories.length - 1,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MemoryTimelineItem extends StatelessWidget {
  final Map<String, dynamic> memory;
  final bool isLast;
  const _MemoryTimelineItem({required this.memory, required this.isLast});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final ts = memory['timestamp'] as String;
    final dt = DateTime.tryParse(ts) ?? DateTime.now();
    final timeLabel =
        '${dt.hour}:${dt.minute.toString().padLeft(2, '0')} · ${dt.day} Jul';

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline spine
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary,
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(alpha: 0.4),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 1,
                      color: theme.colorScheme.primary.withValues(alpha: 0.15),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),

          // Memory card
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurface.withValues(alpha: 0.6)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        memory['caption'] as String,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        timeLabel,
                        style: AppTypography.telemetry(
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.35,
                          ),
                          fontSize: 8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    memory['summary'] as String,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// SHARED HELPERS
// ============================================================================

/// Wraps any section with a telemetry label header.
class _SectionWrapper extends StatelessWidget {
  final String label;
  final Widget child;
  const _SectionWrapper({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 3,
              height: 12,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.telemetry(
                color: theme.colorScheme.primary,
                fontSize: 9,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
        const SizedBox(height: 28),
      ],
    );
  }
}

/// Skeleton placeholder shown while async data is loading.
class _SectionSkeleton extends StatefulWidget {
  final double height;
  const _SectionSkeleton({this.height = 80});

  @override
  State<_SectionSkeleton> createState() => _SectionSkeletonState();
}

class _SectionSkeletonState extends State<_SectionSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) => Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: theme.colorScheme.onSurface.withValues(
            alpha: 0.04 + 0.04 * _ctrl.value,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

// ============================================================================
// 14. AMBIENT INSIGHTS SECTION
// ============================================================================

class AmbientInsightsSection extends ConsumerWidget {
  const AmbientInsightsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insights = ref.watch(activeInsightsProvider);

    if (insights.isEmpty) {
      return const SizedBox.shrink();
    }

    return _SectionWrapper(
      label: 'AMBIENT INTELLIGENCE INSIGHTS',
      child: Column(
        children: [
          for (int i = 0; i < insights.length; i++)
            FadeAnimation(
              delay: i * 0.08,
              child: ReusableInsightCard(
                card: insights[i],
                onTapAction: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Executing proactive action: ${insights[i].actionLabel ?? "Open"}',
                      ),
                      behavior: SnackBarBehavior.floating,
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
