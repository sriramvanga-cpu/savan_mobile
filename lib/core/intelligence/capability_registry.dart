import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Supported hardware/software capabilities in Savaan.
enum AppCapability {
  canCall,
  canSendEmail,
  canReadCalendar,
  canNavigate,
  canRecordAudio,
  canAnalyzeImages,
  canScanQR,
  canOpenCamera,
  canCreateNotes,
  canAccessContacts,
  canControlSmartHome,
}

/// Abstract contract governing features capabilities registrations.
abstract class CapabilityRegistry {
  /// Check if a capability is supported and authorized by the device profile.
  bool isSupported(AppCapability capability);

  /// Register or override support for a capability at runtime.
  void register(AppCapability capability, {required bool supported});

  /// List all currently supported capabilities.
  List<AppCapability> getSupportedCapabilities();
}

/// Concrete implementation of the [CapabilityRegistry].
class SavaanCapabilityRegistry implements CapabilityRegistry {
  final Map<AppCapability, bool> _capabilities = {};

  SavaanCapabilityRegistry() {
    // Enable core capabilities by default
    _capabilities[AppCapability.canRecordAudio] = true;
    _capabilities[AppCapability.canCreateNotes] = true;
    _capabilities[AppCapability.canReadCalendar] = true;
    _capabilities[AppCapability.canNavigate] = true;
    _capabilities[AppCapability.canOpenCamera] = true;
  }

  @override
  bool isSupported(AppCapability capability) {
    return _capabilities[capability] ?? false;
  }

  @override
  void register(AppCapability capability, {required bool supported}) {
    _capabilities[capability] = supported;
  }

  @override
  List<AppCapability> getSupportedCapabilities() {
    return _capabilities.entries
        .where((e) => e.value == true)
        .map((e) => e.key)
        .toList();
  }
}

/// Riverpod provider to access the [CapabilityRegistry].
final capabilityRegistryProvider = Provider<CapabilityRegistry>((ref) {
  return SavaanCapabilityRegistry();
});
