import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/global_overlay_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/auth/auth_service.dart';
import '../../../../shared/widgets/design_system/widget_library.dart';

/// Features tab screen representing configuration parameters and diagnostic controls.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final highContrast = ref.watch(highContrastProvider);
    final connectivityNotifier = ref.watch(connectivityProvider.notifier);

    return Scaffold(
      appBar: PremiumAppBar(
        title: Text(
          'DIAGNOSTICS & CONFIG',
          style: AppTypography.telemetry(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 14,
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // 1. THEME CONFIG SECTION
            Text(
              'VISUAL CUSTOMIZATION',
              style: AppTypography.telemetry(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'DARK DESIGN PROTOCOL',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      PremiumSwitch(
                        value: ref.watch(themeModeProvider) == ThemeMode.dark,
                        onChanged: (val) {
                          ref
                              .read(themeModeProvider.notifier)
                              .setThemeMode(
                                val ? ThemeMode.dark : ThemeMode.light,
                              );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'HIGH CONTRAST INTERFACE',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      PremiumSwitch(
                        value: highContrast,
                        onChanged: (val) {
                          ref
                              .read(highContrastProvider.notifier)
                              .setHighContrast(val);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 2. SHELL GLOBAL OVERLAYS TESTING SECTION
            Text(
              'GLOBAL OVERLAY DIAGNOSTIC VEILS',
              style: AppTypography.telemetry(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GlassButton(
                    text: 'Veiled Synchronizer (2s)',
                    icon: Icons.sync_rounded,
                    onTap: () {
                      ref
                          .read(globalOverlayProvider.notifier)
                          .showLoading(message: 'Calibrating neural matrix');
                      Future.delayed(const Duration(seconds: 2), () {
                        ref.read(globalOverlayProvider.notifier).hideLoading();
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  GlassButton(
                    text: 'Simulate Telemetry Failure',
                    icon: Icons.error_outline_rounded,
                    onTap: () {
                      ref
                          .read(globalOverlayProvider.notifier)
                          .showError(
                            'Diagnostic loop detected invalid core registry parameters.',
                          );
                    },
                  ),
                  const SizedBox(height: 12),
                  GlassButton(
                    text: 'Calibrate Maintenance Mode (3s)',
                    icon: Icons.construction_rounded,
                    onTap: () {
                      ref
                          .read(globalOverlayProvider.notifier)
                          .setMaintenance(true);
                      Future.delayed(const Duration(seconds: 3), () {
                        ref
                            .read(globalOverlayProvider.notifier)
                            .setMaintenance(false);
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'SLOW CONNECTION SIMULATION',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      PremiumSwitch(
                        value:
                            ref.watch(connectivityProvider) ==
                            ConnectivityStatus.slowConnection,
                        onChanged: (val) {
                          connectivityNotifier.simulateSlowConnection(val);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 3. CENTRAL PERMISSIONS REQUEST SECTION
            Text(
              'HARDWARE AUTHORIZATIONS',
              style: AppTypography.telemetry(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GlassButton(
                    text: 'Request Camera Authorization',
                    icon: Icons.camera_alt_outlined,
                    onTap: () {
                      ref
                          .read(globalOverlayProvider.notifier)
                          .showPermissionRequest(AppPermission.camera);
                    },
                  ),
                  const SizedBox(height: 12),
                  GlassButton(
                    text: 'Request Voice Microphone',
                    icon: Icons.mic_none_rounded,
                    onTap: () {
                      ref
                          .read(globalOverlayProvider.notifier)
                          .showPermissionRequest(AppPermission.microphone);
                    },
                  ),
                  const SizedBox(height: 12),
                  GlassButton(
                    text: 'Request GPS Location',
                    icon: Icons.location_on_outlined,
                    onTap: () {
                      ref
                          .read(globalOverlayProvider.notifier)
                          .showPermissionRequest(AppPermission.location);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 4. PRIVACY & SESSION CONTROLS
            Text(
              'PRIVACY & SESSION CONTROLS',
              style: AppTypography.telemetry(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'BIOMETRIC ID UNLOCK',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      PremiumSwitch(
                        value:
                            ref
                                .watch(authNotifierProvider)
                                .user
                                ?.isBiometricEnabled ??
                            false,
                        onChanged: (val) {
                          ref
                              .read(authNotifierProvider.notifier)
                              .setBiometricsEnabled(val);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'TELEMETRY DATA PIPELINES',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      PremiumSwitch(
                        value: ref.watch(authNotifierProvider).telemetryEnabled,
                        onChanged: (val) {
                          ref
                              .read(authNotifierProvider.notifier)
                              .setTelemetryEnabled(val);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'SHARE ANALYTICS CHANNELS',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      PremiumSwitch(
                        value: ref.watch(authNotifierProvider).shareAnalytics,
                        onChanged: (val) {
                          ref
                              .read(authNotifierProvider.notifier)
                              .setShareAnalytics(val);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GlassButton(
                    text: 'De-authorize Session (Log Out)',
                    icon: Icons.logout_rounded,
                    onTap: () async {
                      await ref.read(authNotifierProvider.notifier).logout();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
