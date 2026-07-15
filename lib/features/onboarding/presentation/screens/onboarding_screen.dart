import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/sound_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/design_system/widget_library.dart';

/// Active onboarding slide steps.
enum OnboardingStep { welcome, appearance, voiceSetup, privacyPermissions }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  OnboardingStep _currentStep = OnboardingStep.welcome;
  double _voiceCalibrationProgress = 0.0;
  bool _isCalibrating = false;

  // Selected values
  String _selectedLanguage = 'English (US)';
  bool _cameraGranted = false;
  bool _micGranted = false;
  bool _locGranted = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToNext() {
    unawaited(ref.read(hapticServiceProvider).light());
    unawaited(ref.read(soundServiceProvider).playConfirmation());

    if (!mounted) return;

    if (_currentStep == OnboardingStep.privacyPermissions) {
      context.go(AppRoutes.dashboard);
    } else {
      final nextIndex = _currentStep.index + 1;
      setState(() {
        _currentStep = OnboardingStep.values[nextIndex];
      });
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  Future<void> _startVoiceCalibration() async {
    setState(() {
      _isCalibrating = true;
      _voiceCalibrationProgress = 0.0;
    });

    unawaited(ref.read(hapticServiceProvider).light());

    for (int i = 1; i <= 10; i++) {
      await Future.delayed(const Duration(milliseconds: 250));
      if (!mounted) return;
      setState(() {
        _voiceCalibrationProgress = i / 10.0;
      });
      unawaited(ref.read(hapticServiceProvider).selection());
    }

    setState(() {
      _isCalibrating = false;
    });
    unawaited(ref.read(soundServiceProvider).playConfirmation());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // Ambient Glowing Background
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                          AppColors.darkBackground,
                          AppColors.darkSurface,
                          Colors.black,
                        ]
                      : [
                          Colors.white,
                          AppColors.lightBorder,
                          Colors.grey.shade50,
                        ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          // Sliding Pages Content
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 32),
                // Core Brand Monogram Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.3,
                          ),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'S',
                          style: theme.textTheme.displayMedium?.copyWith(
                            color: theme.colorScheme.primary,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'S A V A A N',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    letterSpacing: 6,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                // Main sliding area
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildWelcomeSlide(theme),
                      _buildAppearanceSlide(theme),
                      _buildVoiceSlide(theme),
                      _buildPrivacySlide(theme),
                    ],
                  ),
                ),

                // Footer Actions
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: Column(
                    children: [
                      // Steps Indicator Dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(OnboardingStep.values.length, (
                          index,
                        ) {
                          final active = _currentStep.index == index;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            height: 6,
                            width: active ? 24 : 6,
                            decoration: BoxDecoration(
                              color: active
                                  ? theme.colorScheme.primary
                                  : theme.colorScheme.onSurface.withValues(
                                      alpha: 0.2,
                                    ),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: GlassButton(
                          text:
                              _currentStep == OnboardingStep.privacyPermissions
                              ? 'ENTER INTERFACE'
                              : 'CONTINUE PROTOCOL',
                          onTap: _navigateToNext,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeSlide(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 16),
                const AIOrbComponent(state: AIOrbState.breathing, size: 100),
                const SizedBox(height: 32),
                Text(
                  'CONFIDENT. CALM. AMBIENT.',
                  style: AppTypography.telemetry(
                    color: theme.colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'Savaan is a high-privacy ambient companion configured to '
                  'coordinate your projects, travel, calendar nodes, and local '
                  'data parameters.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppearanceSlide(ThemeData theme) {
    final isHighContrast = ref.watch(highContrastProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '1. SYSTEM CALIBRATION',
                  style: AppTypography.telemetry(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose your preferred telemetry display details:',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 24),

                // Theme Mode Switcher
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Dark Mode Protocol',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Switch(
                      value: theme.brightness == Brightness.dark,
                      onChanged: (val) async {
                        unawaited(ref.read(hapticServiceProvider).light());
                        // System theme is managed via main ThemeProvider
                      },
                      activeThumbColor: theme.colorScheme.primary,
                    ),
                  ],
                ),
                const Divider(),

                // High Contrast Accessibility
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'High Contrast Telemetry',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Switch(
                      value: isHighContrast,
                      onChanged: (val) async {
                        unawaited(ref.read(hapticServiceProvider).light());
                        await ref
                            .read(highContrastProvider.notifier)
                            .setHighContrast(val);
                      },
                      activeThumbColor: theme.colorScheme.primary,
                    ),
                  ],
                ),
                const Divider(),

                // Language Dropdown
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'System Language',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    DropdownButton<String>(
                      value: _selectedLanguage,
                      items: ['English (US)', 'Español (ES)', '日本語 (JP)'].map((
                        l,
                      ) {
                        return DropdownMenuItem(
                          value: l,
                          child: Text(
                            l,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedLanguage = val);
                          unawaited(ref.read(hapticServiceProvider).light());
                        }
                      },
                      underline: Container(),
                      dropdownColor: theme.colorScheme.surface,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceSlide(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '2. VOICE WAKE PROTOCOL',
                  style: AppTypography.telemetry(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Say "Hey Savaan" to calibrate the local wake word pattern.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Calibration Progress visualizer
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: CircularProgressIndicator(
                        value: _voiceCalibrationProgress,
                        color: theme.colorScheme.primary,
                        backgroundColor: theme.colorScheme.onSurface.withValues(
                          alpha: 0.1,
                        ),
                        strokeWidth: 4,
                      ),
                    ),
                    IconButton(
                      iconSize: 64,
                      icon: Icon(
                        _isCalibrating ? Icons.mic : Icons.mic_none,
                        color: _isCalibrating
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                      ),
                      onPressed: _startVoiceCalibration,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  _isCalibrating
                      ? 'Calibrating voice matrix... '
                            '${(_voiceCalibrationProgress * 100).toInt()}%'
                      : 'Tap mic icon to start calibration',
                  style: AppTypography.telemetry(
                    color: _isCalibrating
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacySlide(ThemeData theme) {
    final permissions = ref.watch(permissionServiceProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Center(
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '3. SECURITY & PRIVACY PROTOCOLS',
                  style: AppTypography.telemetry(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Savaan operates strictly on-device. '
                  'Authorize hardware channels below:',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 24),

                // Camera permissions
                CheckboxListTile(
                  title: Text(
                    'Optical Scanner (Camera)',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  value: _cameraGranted,
                  onChanged: (val) async {
                    if (val == true) {
                      final granted = await permissions.request(
                        AppPermission.camera,
                      );
                      setState(() => _cameraGranted = granted);
                    } else {
                      setState(() => _cameraGranted = false);
                    }
                    unawaited(ref.read(hapticServiceProvider).light());
                  },
                  activeColor: theme.colorScheme.primary,
                  controlAffinity: ListTileControlAffinity.leading,
                ),

                // Microphone permissions
                CheckboxListTile(
                  title: Text(
                    'Acoustic Stream (Microphone)',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  value: _micGranted,
                  onChanged: (val) async {
                    if (val == true) {
                      final granted = await permissions.request(
                        AppPermission.microphone,
                      );
                      setState(() => _micGranted = granted);
                    } else {
                      setState(() => _micGranted = false);
                    }
                    unawaited(ref.read(hapticServiceProvider).light());
                  },
                  activeColor: theme.colorScheme.primary,
                  controlAffinity: ListTileControlAffinity.leading,
                ),

                // Location permissions
                CheckboxListTile(
                  title: Text(
                    'Position Coordinates (GPS Location)',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  value: _locGranted,
                  onChanged: (val) async {
                    if (val == true) {
                      final granted = await permissions.request(
                        AppPermission.location,
                      );
                      setState(() => _locGranted = granted);
                    } else {
                      setState(() => _locGranted = false);
                    }
                    unawaited(ref.read(hapticServiceProvider).light());
                  },
                  activeColor: theme.colorScheme.primary,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
