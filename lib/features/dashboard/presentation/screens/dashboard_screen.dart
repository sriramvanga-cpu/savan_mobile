import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/design_system/widget_library.dart';
import '../../../../shared/widgets/conversation_sheet.dart';
import '../widgets/command_center_widgets.dart';
import '../../../../core/voice/voice_engine.dart';
import '../../../../core/voice/models.dart';
import '../../../../core/routing/app_router.dart';

/// ─────────────────────────────────────────────────────────────────────────────
/// SAVAAN COMMAND CENTER — Phase 3
///
/// Architecture:
///   • ConsumerStatefulWidget so we can hold local state (orb, scroll, etc.)
///   • All data is driven through Riverpod providers in dashboard_providers.dart
///   • All section widgets live in command_center_widgets.dart
///   • The screen itself is a thin orchestrator: it owns no data logic.
///
/// Scroll structure:
///   CustomScrollView → SliverPadding → SliverList
///   Each section is a separate SliverList delegate for lazy rendering.
///
/// Animation strategy:
///   • FadeAnimation wraps every card — staggered delay per section
///   • HeroOrbSection owns its own pulsing ring AnimationController
///   • NowPlayingCard owns its spinning disk AnimationController
///   • TelemetryBars (inside HeroOrb) own a looping random bar controller
///   • WeatherIcon has a gentle float animation
///   • _SectionSkeleton has a shimmer pulse animation
///   • Background gradient shifts via a slow AnimationController
/// ─────────────────────────────────────────────────────────────────────────────
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen>
    with TickerProviderStateMixin {
  // ──────── Background gradient shift ────────
  late AnimationController _bgCtrl;
  late Animation<double> _bgAnimation;

  @override
  void initState() {
    super.initState();
    _bgCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);
    _bgAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _bgCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _bgCtrl.dispose();
    super.dispose();
  }

  AIOrbState _mapVoiceStateToOrbState(VoiceState voiceState) {
    switch (voiceState) {
      case VoiceState.idle:
        return AIOrbState.idle;
      case VoiceState.listening:
        return AIOrbState.listening;
      case VoiceState.thinking:
        return AIOrbState.thinking;
      case VoiceState.speaking:
        return AIOrbState.speaking;
      case VoiceState.searching:
        return AIOrbState.generating;
      case VoiceState.paused:
        return AIOrbState.breathing;
      case VoiceState.offline:
        return AIOrbState.offline;
      case VoiceState.error:
        return AIOrbState.error;
    }
  }

  // ──────── Voice orb tap ────────
  void _toggleListening() {
    final engine = ref.read(voiceEngineProvider.notifier);
    final voiceState = ref.read(voiceEngineProvider).voiceState;

    if (voiceState == VoiceState.listening) {
      engine.stopListening();
    } else {
      engine.startListening();
    }
  }

  // ──────── Open conversation sheet ────────
  void _openConversation() {
    unawaited(ref.read(hapticServiceProvider).light());
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ConversationSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Watch Voice Engine state
    final voiceState = ref.watch(voiceEngineProvider);
    final currentOrbState = _mapVoiceStateToOrbState(voiceState.voiceState);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      body: Stack(
        children: [
          // ─── Animated ambient background gradient ───
          _AnimatedBackground(animation: _bgAnimation, isDark: isDark),

          // ─── Main scroll content ───
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // Top bar
                const SliverToBoxAdapter(
                  child: FadeAnimation(
                    delay: 0.0,
                    child: CommandCenterTopBar(),
                  ),
                ),

                // Hero orb section
                SliverToBoxAdapter(
                  child: FadeAnimation(
                    delay: 0.1,
                    child: HeroOrbSection(
                      orbState: currentOrbState,
                      onTap: _toggleListening,
                    ),
                  ),
                ),

                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      // Today's Brief
                      const FadeAnimation(delay: 0.15, child: TodayBriefCard()),

                      // Ambient Insights
                      const FadeAnimation(
                        delay: 0.18,
                        child: AmbientInsightsSection(),
                      ),

                      // Quick Actions
                      const FadeAnimation(
                        delay: 0.2,
                        child: QuickActionsGrid(),
                      ),

                      // Active Projects
                      const FadeAnimation(
                        delay: 0.25,
                        child: ActiveProjectsSection(),
                      ),

                      // Smart Suggestions
                      const FadeAnimation(
                        delay: 0.3,
                        child: SmartSuggestionsSection(),
                      ),

                      // Calendar
                      const FadeAnimation(
                        delay: 0.35,
                        child: CalendarEventsSection(),
                      ),

                      // Tasks
                      const FadeAnimation(delay: 0.4, child: TasksSection()),

                      // Weather
                      const FadeAnimation(delay: 0.45, child: WeatherSection()),

                      // Now Playing
                      const FadeAnimation(delay: 0.5, child: NowPlayingCard()),

                      // Notification Summary
                      const FadeAnimation(
                        delay: 0.55,
                        child: NotificationSummarySection(),
                      ),

                      // Memory Timeline
                      const FadeAnimation(
                        delay: 0.6,
                        child: MemoryTimelineSection(),
                      ),

                      // Devices
                      const FadeAnimation(
                        delay: 0.65,
                        child: DeviceStatusSection(),
                      ),

                      // Bottom padding for nav bar and floating bar
                      SizedBox(height: 140 + MediaQuery.of(context).padding.bottom),
                    ]),
                  ),
                ),
              ],
            ),
          ),

          // ─── Floating Voice Bar ───
          Positioned(
            bottom: 24 + MediaQuery.of(context).padding.bottom,
            left: 16,
            right: 16,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: _FloatingVoiceBar(
                  isListening: voiceState.voiceState == VoiceState.listening,
                  onVoiceTap: _toggleListening,
                  onConversationTap: _openConversation,
                  onCameraTap: () {
                    ref.read(hapticServiceProvider).light();
                    context.push(AppRoutes.vision);
                  },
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
// ANIMATED BACKGROUND
// ============================================================================

/// Slowly shifts a radial glow to create a living ambient background.
/// The glow origin drifts subtly with the animation value.
class _AnimatedBackground extends StatelessWidget {
  final Animation<double> animation;
  final bool isDark;
  const _AnimatedBackground({required this.animation, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        return Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(-0.6 + 1.2 * t, -0.8 + 0.4 * t),
              radius: 1.2,
              colors: isDark
                  ? [
                      theme.colorScheme.primary.withValues(alpha: 0.07),
                      AppColors.darkBackground,
                    ]
                  : [
                      theme.colorScheme.primary.withValues(alpha: 0.04),
                      AppColors.lightBackground,
                    ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================================
// FLOATING VOICE BAR
// ============================================================================

/// The floating bottom voice control bar.
/// Tap = invoke Savaan conversation sheet.
/// Long press = start listening (orb switches to listening state).
/// The mic button glows and pulses when [isListening] is true.
class _FloatingVoiceBar extends StatefulWidget {
  final bool isListening;
  final VoidCallback onVoiceTap;
  final VoidCallback onConversationTap;
  final VoidCallback onCameraTap;

  const _FloatingVoiceBar({
    required this.isListening,
    required this.onVoiceTap,
    required this.onConversationTap,
    required this.onCameraTap,
  });

  @override
  State<_FloatingVoiceBar> createState() => _FloatingVoiceBarState();
}

class _FloatingVoiceBarState extends State<_FloatingVoiceBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _pulse = Tween<double>(
      begin: 1.0,
      end: 1.18,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(_FloatingVoiceBar old) {
    super.didUpdateWidget(old);
    if (widget.isListening && !old.isListening) {
      _pulseCtrl.repeat(reverse: true);
    } else if (!widget.isListening && old.isListening) {
      _pulseCtrl.stop();
      _pulseCtrl.reset();
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: FadeAnimation(
        delay: 0.7,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 32),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: isDark
                ? AppColors.darkSurface.withValues(alpha: 0.95)
                : Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: widget.isListening
                  ? AppColors.jarvisCyan.withValues(alpha: 0.5)
                  : isDark
                  ? AppColors.darkBorder
                  : AppColors.lightBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: widget.isListening
                    ? AppColors.jarvisCyan.withValues(alpha: 0.2)
                    : theme.colorScheme.primary.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Camera shortcut
              GestureDetector(
                onTap: widget.onCameraTap,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.jarvisCyan.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppColors.jarvisCyan,
                    size: 20,
                  ),
                ),
              ),

              // Centre: prompt text + main voice mic
              Expanded(
                child: GestureDetector(
                  onTap: widget.onConversationTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: Text(
                        widget.isListening
                            ? 'Listening...'
                            : 'Ask Savaan anything...',
                        key: ValueKey(widget.isListening),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: widget.isListening
                              ? AppColors.jarvisCyan
                              : theme.colorScheme.onSurface.withValues(
                                  alpha: 0.4,
                                ),
                          fontWeight: widget.isListening
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Mic button (animated when listening)
              GestureDetector(
                onTap: widget.onVoiceTap,
                onLongPress: widget.onVoiceTap,
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: widget.isListening ? _pulse.value : 1.0,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: widget.isListening
                              ? const LinearGradient(
                                  colors: [
                                    AppColors.jarvisCyan,
                                    Color(0xFF5E5CE6),
                                  ],
                                )
                              : null,
                          color: widget.isListening
                              ? null
                              : theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: widget.isListening
                              ? [
                                  BoxShadow(
                                    color: AppColors.jarvisCyan.withValues(
                                      alpha: 0.4,
                                    ),
                                    blurRadius: 16,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: Icon(
                          widget.isListening
                              ? Icons.graphic_eq_rounded
                              : Icons.mic_rounded,
                          color: isDark || widget.isListening
                              ? Colors.black
                              : Colors.white,
                          size: 20,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
