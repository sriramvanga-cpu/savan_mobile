import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/permission_service.dart';

/// State model representing all active global overlay layers in the application shell.
class GlobalOverlayState {
  final bool isLoading;
  final String? loadingMessage;
  final String? errorMessage;
  final String? toastMessage;
  final bool isMaintenanceActive;
  final bool isPermissionOverlayActive;
  final AppPermission? pendingPermission;

  GlobalOverlayState({
    this.isLoading = false,
    this.loadingMessage,
    this.errorMessage,
    this.toastMessage,
    this.isMaintenanceActive = false,
    this.isPermissionOverlayActive = false,
    this.pendingPermission,
  });

  GlobalOverlayState copyWith({
    bool? isLoading,
    String? loadingMessage,
    String? errorMessage,
    String? toastMessage,
    bool? isMaintenanceActive,
    bool? isPermissionOverlayActive,
    AppPermission? pendingPermission,
  }) {
    return GlobalOverlayState(
      isLoading: isLoading ?? this.isLoading,
      loadingMessage: loadingMessage ?? this.loadingMessage,
      errorMessage: errorMessage ?? this.errorMessage,
      toastMessage: toastMessage ?? this.toastMessage,
      isMaintenanceActive: isMaintenanceActive ?? this.isMaintenanceActive,
      isPermissionOverlayActive:
          isPermissionOverlayActive ?? this.isPermissionOverlayActive,
      pendingPermission: pendingPermission ?? this.pendingPermission,
    );
  }
}

/// Notifier handling insertion and dismissal of global visual overlays in Savaan.
class GlobalOverlayNotifier extends StateNotifier<GlobalOverlayState> {
  GlobalOverlayNotifier() : super(GlobalOverlayState());

  /// Triggers global loading veil
  void showLoading({String? message}) {
    state = state.copyWith(isLoading: true, loadingMessage: message);
  }

  /// Dismisses loading veil
  void hideLoading() {
    state = state.copyWith(isLoading: false, loadingMessage: null);
  }

  /// Triggers full-screen block error panel
  void showError(String message) {
    state = state.copyWith(errorMessage: message);
  }

  /// Clears error panel
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  /// Pushes a global brief toast message
  void showToast(String message) {
    state = state.copyWith(toastMessage: message);
  }

  /// Dismisses toast message
  void clearToast() {
    state = state.copyWith(toastMessage: null);
  }

  /// Sets global maintenance overlay state
  void setMaintenance(bool active) {
    state = state.copyWith(isMaintenanceActive: active);
  }

  /// Pushes custom permission overlay dialog
  void showPermissionRequest(AppPermission permission) {
    state = state.copyWith(
      isPermissionOverlayActive: true,
      pendingPermission: permission,
    );
  }

  /// Clears permission dialog overlay
  void clearPermissionRequest() {
    state = state.copyWith(
      isPermissionOverlayActive: false,
      pendingPermission: null,
    );
  }
}

/// Provider managing active global overlay configurations.
final globalOverlayProvider =
    StateNotifierProvider<GlobalOverlayNotifier, GlobalOverlayState>((ref) {
      return GlobalOverlayNotifier();
    });
