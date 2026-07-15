import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'capability_registry.dart';
import 'intelligence_errors.dart';

/// Lifecycle states of a plugin.
enum PluginState { unloaded, loading, active, error }

/// Abstract representation of a third-party plugin extending Savaan's capabilities.
abstract class SavaanPlugin {
  String get id;
  String get name;
  String get version;
  List<AppCapability> get requiredCapabilities;

  Future<void> onLoad();
  Future<void> onUnload();
}

/// Dynamic plugin loader registry.
abstract class PluginManager {
  Future<void> register(SavaanPlugin plugin);
  Future<void> load(String pluginId);
  Future<void> unload(String pluginId);
  PluginState getPluginState(String pluginId);
}

/// Concrete implementation of [PluginManager].
class SavaanPluginManager implements PluginManager {
  final CapabilityRegistry _capabilityRegistry;
  final Map<String, SavaanPlugin> _plugins = {};
  final Map<String, PluginState> _states = {};

  SavaanPluginManager(this._capabilityRegistry);

  @override
  Future<void> register(SavaanPlugin plugin) async {
    _plugins[plugin.id] = plugin;
    _states[plugin.id] = PluginState.unloaded;
  }

  @override
  Future<void> load(String pluginId) async {
    final plugin = _plugins[pluginId];
    if (plugin == null) {
      throw APIException('Plugin $pluginId is not registered.');
    }

    _states[pluginId] = PluginState.loading;

    // Verify all required capabilities are active
    for (final capability in plugin.requiredCapabilities) {
      if (!_capabilityRegistry.isSupported(capability)) {
        _states[pluginId] = PluginState.error;
        throw PermissionException(
          'Plugin load failed: missing capability $capability',
        );
      }
    }

    try {
      await plugin.onLoad();
      _states[pluginId] = PluginState.active;
    } catch (e) {
      _states[pluginId] = PluginState.error;
      rethrow;
    }
  }

  @override
  Future<void> unload(String pluginId) async {
    final plugin = _plugins[pluginId];
    if (plugin == null) return;

    await plugin.onUnload();
    _states[pluginId] = PluginState.unloaded;
  }

  @override
  PluginState getPluginState(String pluginId) {
    return _states[pluginId] ?? PluginState.unloaded;
  }
}

/// Provider to access the [PluginManager].
final pluginManagerProvider = Provider<PluginManager>((ref) {
  final capabilityRegistry = ref.watch(capabilityRegistryProvider);
  return SavaanPluginManager(capabilityRegistry);
});
