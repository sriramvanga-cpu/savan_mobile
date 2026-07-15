import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'logging_service.dart';

/// Semantic permission types corresponding to application requirements.
enum AppPermission {
  camera,
  microphone,
  location,
  notifications,
  contacts,
  bluetooth,
  storage,
  photos,
  calendar,
  biometrics,
}

/// Centralized permission manager for iOS and Android.
class PermissionService {
  final LoggingService _logger;

  PermissionService(this._logger);

  /// Map AppPermission to the native [Permission] class from permission_handler.
  Permission _mapPermission(AppPermission appPerm) {
    switch (appPerm) {
      case AppPermission.camera:
        return Permission.camera;
      case AppPermission.microphone:
        return Permission.microphone;
      case AppPermission.location:
        return Permission.locationWhenInUse;
      case AppPermission.notifications:
        return Permission.notification;
      case AppPermission.contacts:
        return Permission.contacts;
      case AppPermission.bluetooth:
        return Permission.bluetooth;
      case AppPermission.storage:
        return Permission.storage;
      case AppPermission.photos:
        return Permission.photos;
      case AppPermission.calendar:
        return Permission.calendarFullAccess;
      case AppPermission.biometrics:
        return Permission.sensors;
    }
  }

  /// Check if a specific permission is granted.
  Future<bool> isGranted(AppPermission appPerm) async {
    final nativePerm = _mapPermission(appPerm);
    final status = await nativePerm.status;
    _logger.trace('PERMISSION: Checking $appPerm status: $status');
    return status.isGranted;
  }

  /// Request a specific permission. Returns true if granted.
  Future<bool> request(AppPermission appPerm) async {
    final nativePerm = _mapPermission(appPerm);
    _logger.info('PERMISSION: Requesting permission for $appPerm');
    final status = await nativePerm.request();
    _logger.info('PERMISSION: Result for $appPerm: $status');
    return status.isGranted;
  }

  /// Request multiple permissions sequentially.
  Future<Map<AppPermission, bool>> requestMultiple(
    List<AppPermission> appPerms,
  ) async {
    final Map<AppPermission, bool> results = {};
    for (final perm in appPerms) {
      results[perm] = await request(perm);
    }
    return results;
  }

  /// Open app settings page for manual user override.
  Future<bool> openSettings() async {
    _logger.info('PERMISSION: Directing user to system App Settings page');
    return openAppSettings();
  }
}

/// Provider to access the [PermissionService] throughout the application.
final permissionServiceProvider = Provider<PermissionService>((ref) {
  final logger = ref.watch(loggingServiceProvider);
  return PermissionService(logger);
});
