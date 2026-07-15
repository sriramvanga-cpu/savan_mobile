import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/global_overlay_provider.dart';
import '../../core/routing/app_router.dart';
import '../../core/services/connectivity_service.dart';
import '../../core/services/haptic_service.dart';
import '../../core/services/permission_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import 'design_system/widget_library.dart';
import 'conversation_sheet.dart';

/// The master application shell housing adaptive layout and all global overlay layers.
class RootScaffold extends ConsumerWidget {
  final Widget child;

  const RootScaffold({super.key, required this.child});

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.path;
    if (location.startsWith(AppRoutes.settings)) return 2;
    if (location.startsWith(AppRoutes.memory)) return 1;
    return 0; // dashboard
  }

  void _onItemTapped(int index, BuildContext context, WidgetRef ref) {
    ref.read(hapticServiceProvider).selection();
    switch (index) {
      case 0:
        context.go(AppRoutes.dashboard);
        break;
      case 1:
        context.go(AppRoutes.memory);
        break;
      case 2:
        context.go(AppRoutes.settings);
        break;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connectionStatus = ref.watch(connectivityProvider);
    final overlayState = ref.watch(globalOverlayProvider);
    final selectedIndex = _calculateSelectedIndex(context);
    final mediaQuery = MediaQuery.of(context);
    final isWide =
        mediaQuery.size.width >= 600 ||
        mediaQuery.orientation == Orientation.landscape;

    return Scaffold(
      body: Stack(
        children: [
          // 1. MAIN APPLICATION CONTENT & SHELL ROUTE
          Row(
            children: [
              // Navigation Rail for tablet/landscape layouts
              if (isWide)
                PremiumNavigationRail(
                  currentIndex: selectedIndex,
                  onTap: (index) => _onItemTapped(index, context, ref),
                  items: const [
                    PremiumNavigationBarItem(
                      icon: Icons.dashboard_outlined,
                      activeIcon: Icons.dashboard,
                      label: 'Core',
                    ),
                    PremiumNavigationBarItem(
                      icon: Icons.memory_rounded,
                      label: 'Memory',
                    ),
                    PremiumNavigationBarItem(
                      icon: Icons.settings_outlined,
                      label: 'Config',
                    ),
                  ],
                ),
              // Inner page view child
              Expanded(
                child: Column(
                  children: [
                    // Network Connectivity Status Banner (animates down if offline/slow)
                    _buildConnectivityBanner(connectionStatus),
                    Expanded(child: child),
                  ],
                ),
              ),
            ],
          ),

          // 2. ADAPTIVE FLOATING AI ORB/MIC OVERLAY (Floating in bottom center for mobile)
          if (!isWide &&
              overlayState.isPermissionOverlayActive == false &&
              overlayState.isLoading == false)
            Positioned(
              bottom: 84,
              left: 0,
              right: 0,
              child: Center(
                child: FloatingCardAnimation(
                  child: GlassContainer(
                    borderRadius: AppRadius.circular,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    opacity: 0.1,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CameraButton(
                          onTap: () {
                            ref.read(hapticServiceProvider).light();
                            context.push(AppRoutes.vision);
                          },
                        ),
                        const SizedBox(width: 16),
                        VoiceButton(
                          isListening: false,
                          onTap: () {
                            ref.read(hapticServiceProvider).voiceStart();
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => const ConversationSheet(),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

          // 3. GLOBAL TOAST LAYER
          if (overlayState.toastMessage != null)
            _buildGlobalToast(context, ref, overlayState.toastMessage!),

          // 4. GLOBAL LOADING LAYER
          if (overlayState.isLoading)
            _buildGlobalLoading(context, overlayState.loadingMessage),

          // 5. GLOBAL FULL SCREEN ERROR LAYER
          if (overlayState.errorMessage != null)
            _buildGlobalError(context, ref, overlayState.errorMessage!),

          // 6. GLOBAL SERVER MAINTENANCE LAYER
          if (overlayState.isMaintenanceActive)
            _buildMaintenanceOverlay(context),

          // 7. GLOBAL PERMISSION OVERLAY
          if (overlayState.isPermissionOverlayActive &&
              overlayState.pendingPermission != null)
            _buildPermissionRequestOverlay(
              context,
              ref,
              overlayState.pendingPermission!,
            ),
        ],
      ),
      // Mobile-only capsule navigation bottom bar
      bottomNavigationBar: !isWide
          ? PremiumNavigationBar(
              currentIndex: selectedIndex,
              onTap: (index) => _onItemTapped(index, context, ref),
              items: const [
                PremiumNavigationBarItem(
                  icon: Icons.dashboard_outlined,
                  activeIcon: Icons.dashboard,
                  label: 'Core',
                ),
                PremiumNavigationBarItem(
                  icon: Icons.memory_rounded,
                  label: 'Memory',
                ),
                PremiumNavigationBarItem(
                  icon: Icons.settings_outlined,
                  label: 'Config',
                ),
              ],
            )
          : null,
    );
  }

  // Connectivity Warning banner builder
  Widget _buildConnectivityBanner(ConnectivityStatus status) {
    if (status == ConnectivityStatus.connected) return const SizedBox.shrink();

    final isOffline = status == ConnectivityStatus.offline;
    final text = isOffline
        ? 'OFFLINE MODE — Telemetry Cache active'
        : 'SLOW NETWORK — Adaptive sync active';
    final bgColor = isOffline
        ? AppColors.darkError.withValues(alpha: 0.8)
        : const Color(0xFFFF9500).withValues(alpha: 0.8);

    return Container(
      width: double.infinity,
      color: bgColor,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: Center(
        child: Text(
          text.toUpperCase(),
          style: AppTypography.telemetry(color: Colors.white, fontSize: 10),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  // Global Toast component builder
  Widget _buildGlobalToast(BuildContext context, WidgetRef ref, String msg) {
    // Automatically clear toast after 3 seconds
    Future.delayed(const Duration(seconds: 3), () {
      ref.read(globalOverlayProvider.notifier).clearToast();
    });

    return Positioned(
      top: 60,
      left: 24,
      right: 24,
      child: Center(
        child: FadeAnimation(
          child: GlassContainer(
            borderRadius: AppRadius.circular,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            opacity: 0.16,
            shadow: AppElevation.ambientGlow,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.jarvisCyan,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    msg,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Loading Veil builder
  Widget _buildGlobalLoading(BuildContext context, String? message) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: ScaleAnimation(
          child: GlassCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PremiumLoadingIndicator(),
                  const SizedBox(height: 20),
                  Text(
                    (message ?? 'SYNCHRONIZING').toUpperCase(),
                    style: AppTypography.telemetry(
                      color: Theme.of(context).colorScheme.primary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Global block error overlay builder
  Widget _buildGlobalError(
    BuildContext context,
    WidgetRef ref,
    String errorMsg,
  ) {
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.all(32),
      child: Center(
        child: ScaleAnimation(
          child: GlassCard(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.darkError,
                    size: 48,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'SYSTEM ANOMALY DETECTED',
                    style: AppTypography.telemetry(
                      color: AppColors.darkError,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Opacity(
                    opacity: 0.8,
                    child: Text(
                      errorMsg,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GlowingActionButton(
                    text: 'Re-Initialize',
                    onTap: () {
                      ref.read(globalOverlayProvider.notifier).clearError();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Maintenance screen builder
  Widget _buildMaintenanceOverlay(BuildContext context) {
    return Container(
      color: Colors.black.withValues(alpha: 0.9),
      padding: const EdgeInsets.all(32),
      child: Center(
        child: GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.build_circle_outlined,
                  color: Colors.orange,
                  size: 54,
                ),
                const SizedBox(height: 20),
                Text(
                  'SYSTEM CALIBRATION IN PROGRESS',
                  style: AppTypography.telemetry(
                    color: Colors.orange,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 12),
                Opacity(
                  opacity: 0.7,
                  child: Text(
                    'Savaan services are temporarily offline for scheduled diagnostic calibrations. Normal operations will resume shortly.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Custom permission alert sheet builder
  Widget _buildPermissionRequestOverlay(
    BuildContext context,
    WidgetRef ref,
    AppPermission permission,
  ) {
    return Container(
      color: Colors.black.withValues(alpha: 0.6),
      child: Center(
        child: ScaleAnimation(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: GlassCard(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _getPermissionIcon(permission),
                      color: AppColors.jarvisCyan,
                      size: 44,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'AUTHORIZATION REQUIREMENT',
                      style: AppTypography.telemetry(
                        color: AppColors.jarvisCyan,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Opacity(
                      opacity: 0.8,
                      child: Text(
                        _getPermissionDescription(permission),
                        style: Theme.of(context).textTheme.bodyMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () {
                            ref.read(hapticServiceProvider).light();
                            ref
                                .read(globalOverlayProvider.notifier)
                                .clearPermissionRequest();
                          },
                          child: Text(
                            'DENY',
                            style: AppTypography.telemetry(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        GlowingActionButton(
                          text: 'Authorize',
                          onTap: () async {
                            final success = await ref
                                .read(permissionServiceProvider)
                                .request(permission);
                            ref
                                .read(globalOverlayProvider.notifier)
                                .clearPermissionRequest();
                            ref
                                .read(globalOverlayProvider.notifier)
                                .showToast(
                                  success
                                      ? 'Authorization granted.'
                                      : 'Authorization suspended.',
                                );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getPermissionIcon(AppPermission perm) {
    switch (perm) {
      case AppPermission.camera:
        return Icons.camera_alt_outlined;
      case AppPermission.microphone:
        return Icons.mic_none_rounded;
      case AppPermission.location:
        return Icons.location_on_outlined;
      case AppPermission.notifications:
        return Icons.notifications_none_rounded;
      case AppPermission.contacts:
        return Icons.contacts_outlined;
      case AppPermission.bluetooth:
        return Icons.bluetooth_audio_rounded;
      case AppPermission.storage:
      case AppPermission.photos:
        return Icons.folder_open_rounded;
      case AppPermission.calendar:
        return Icons.calendar_month_outlined;
      case AppPermission.biometrics:
        return Icons.fingerprint_rounded;
    }
  }

  String _getPermissionDescription(AppPermission perm) {
    switch (perm) {
      case AppPermission.camera:
        return 'Savaan requests camera access to scan physical telemetry cues, project objects in augmented viewports, and enable optical lens controls.';
      case AppPermission.microphone:
        return 'Savaan requests voice recorder/microphone access to stream ambient speech commands and trigger continuous voice synthesis.';
      case AppPermission.location:
        return 'Savaan requires geographic location mapping to synchronize ambient context feeds based on local weather and regional time nodes.';
      case AppPermission.notifications:
        return 'Savaan requests permission to dispatch critical alert indicators and push telemetry reminders to your lock screen.';
      default:
        return 'Savaan requests system authorization for this module to sync configurations and keep services running securely.';
    }
  }
}
