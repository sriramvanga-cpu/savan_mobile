import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/global_overlay_provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/services/permission_service.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/auth/auth_service.dart';
import '../../../../core/repositories/repository_providers.dart';
import '../../../../core/intelligence/context_engine.dart';
import '../../../../shared/widgets/design_system/widget_library.dart';

/// Provider to fetch hardware specifications asynchronously.
final hardwareInfoProvider = FutureProvider<Map<String, dynamic>>((ref) {
  final deviceRepo = ref.watch(deviceRepositoryProvider);
  return deviceRepo.getHardwareInfo();
});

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
            // 0. SYSTEM DIAGNOSTICS & TELEMETRY SECTION
            Text(
              'SYSTEM DIAGNOSTICS & TELEMETRY',
              style: AppTypography.telemetry(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 12),
            ref.watch(hardwareInfoProvider).when(
              data: (info) {
                final batteryLevel = ref.watch(contextEngineProvider).batteryLevel;
                final isCharging = ref.watch(contextEngineProvider).isCharging;

                return GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Battery Status Header
                      Row(
                        children: [
                          Icon(
                            isCharging
                                ? Icons.battery_charging_full_rounded
                                : (batteryLevel < 20
                                    ? Icons.battery_alert_rounded
                                    : Icons.battery_std_rounded),
                            color: isCharging
                                ? Colors.greenAccent
                                : (batteryLevel < 20
                                    ? Colors.redAccent
                                    : theme.colorScheme.primary),
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'POWER MATRIX PROTOCOL',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                Text(
                                  isCharging
                                      ? 'AC POWER CONNECTED - CHARGING'
                                      : 'BATTERY DISCHARGING (DISCONNECTED)',
                                  style: AppTypography.telemetry(
                                    color: isCharging
                                        ? Colors.greenAccent
                                        : Colors.orangeAccent,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '$batteryLevel%',
                            style: AppTypography.telemetry(
                              color: batteryLevel < 20
                                  ? Colors.redAccent
                                  : theme.colorScheme.onSurface,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Battery Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: batteryLevel / 100,
                          minHeight: 8,
                          backgroundColor:
                              theme.colorScheme.surface.withValues(alpha: 0.1),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isCharging
                                ? Colors.greenAccent
                                : (batteryLevel < 20
                                    ? Colors.redAccent
                                    : theme.colorScheme.primary),
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(color: Colors.white10),
                      ),
                      // Hardware Specs
                      Text(
                        'HARDWARE METRICS PROTOCOL',
                        style: AppTypography.telemetry(
                          color: theme.colorScheme.secondary,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildTelemetryRow(
                        context,
                        'DEVICE MODEL',
                        info['deviceModel'] ?? 'Unknown',
                      ),
                      _buildTelemetryRow(
                        context,
                        'OPERATING SYSTEM',
                        info['osVersion'] ?? 'Unknown',
                      ),
                      _buildTelemetryRow(
                        context,
                        'SCREEN RESOLUTION',
                        '${info['screenWidth']} x ${info['screenHeight']} @ ${info['devicePixelRatio'].toStringAsFixed(1)}x',
                      ),
                      _buildTelemetryRow(
                        context,
                        'STORAGE CAPACITY',
                        info['storageCapacity'] ?? 'Unknown',
                      ),
                      _buildTelemetryRow(
                        context,
                        'MEMORY LIMITS',
                        info['memoryLimit'] ?? 'Unknown',
                      ),
                    ],
                  ),
                );
              },
              loading: () => const GlassCard(
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                ),
              ),
              error: (err, stack) => GlassCard(
                child: Text(
                  'Failed to load hardware diagnostics: $err',
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ),
            const SizedBox(height: 28),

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

  Widget _buildTelemetryRow(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                fontWeight: FontWeight.w600,
                fontSize: 11,
                letterSpacing: 1.0,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: AppTypography.telemetry(
                color: theme.colorScheme.onSurface,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
