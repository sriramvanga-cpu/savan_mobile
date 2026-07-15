import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'logging_service.dart';

// ============================================================================
// 1. SHARED PREFERENCES SERVICE
// ============================================================================

/// Service managing simple key-value preferences like themes and locale settings.
class SharedPreferencesService {
  final SharedPreferences _prefs;

  SharedPreferencesService(this._prefs);

  Future<bool> setString(String key, String value) async =>
      _prefs.setString(key, value);
  String? getString(String key) => _prefs.getString(key);

  Future<bool> setBool(String key, bool value) async =>
      _prefs.setBool(key, value);
  bool? getBool(String key) => _prefs.getBool(key);

  Future<bool> setInt(String key, int value) async => _prefs.setInt(key, value);
  int? getInt(String key) => _prefs.getInt(key);

  Future<bool> remove(String key) async => _prefs.remove(key);
  Future<bool> clear() async => _prefs.clear();
}

// ============================================================================
// 2. SECURE STORAGE SERVICE
// ============================================================================

/// Service managing secure, keychain/keystore-backed encrypted storage for tokens and credentials.
class SecureStorageService {
  final FlutterSecureStorage _secureStorage;

  SecureStorageService(this._secureStorage);

  Future<void> write(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  Future<String?> read(String key) async {
    return await _secureStorage.read(key: key);
  }

  Future<void> delete(String key) async {
    await _secureStorage.delete(key: key);
  }

  Future<void> deleteAll() async {
    await _secureStorage.deleteAll();
  }
}

// ============================================================================
// 3. HIVE DATABASE SERVICE
// ============================================================================

/// Service managing Hive NoSQL databases for storing heavy caches, offline documents, etc.
class HiveService {
  final LoggingService _logger;
  final SecureStorageService _secureStorage;
  List<int>? _encryptionKey;

  HiveService(this._logger, this._secureStorage);

  /// Initializes Hive database and sets up encryption keys.
  Future<void> initialize() async {
    await Hive.initFlutter();

    try {
      // Setup or retrieve Hive encryption key from secure storage to protect local offline databases
      String? key = await _secureStorage.read('hive_db_encryption_key');
      if (key == null) {
        final newKey = Hive.generateSecureKey();
        key = base64UrlEncode(newKey);
        await _secureStorage.write('hive_db_encryption_key', key);
      }
      _encryptionKey = base64Url.decode(key);
      _logger.info('Hive database encryption key loaded successfully.');
    } catch (e, stack) {
      _logger.error(
        'Failed to initialize Hive database encryption key, falling back to plaintext cache.',
        e,
        stack,
      );
      _encryptionKey = null;
    }
  }

  /// Opens an encrypted box for the specified box name.
  Future<Box<T>> openBox<T>(String boxName) async {
    if (_encryptionKey != null) {
      return await Hive.openBox<T>(
        boxName,
        encryptionCipher: HiveAesCipher(_encryptionKey!),
      );
    } else {
      return await Hive.openBox<T>(boxName);
    }
  }

  /// Opens a standard plaintext box for data that doesn't need security encryption.
  Future<Box<T>> openPlainBox<T>(String boxName) async {
    return await Hive.openBox<T>(boxName);
  }

  /// Clears all Hive boxes.
  Future<void> clearAll() async {
    await Hive.deleteFromDisk();
  }
}

// ============================================================================
// RIVERPOD PROVIDERS
// ============================================================================

/// Provider for SharedPreferences instance. Must be overridden in main.dart after initialization.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'SharedPreferences has not been initialized. Override in ProviderScope.',
  );
});

/// Provider for [SharedPreferencesService].
final sharedPreferencesServiceProvider = Provider<SharedPreferencesService>((
  ref,
) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return SharedPreferencesService(prefs);
});

/// Provider for [SecureStorageService].
final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );
  return SecureStorageService(secureStorage);
});

/// Provider for [HiveService].
final hiveServiceProvider = Provider<HiveService>((ref) {
  final logger = ref.watch(loggingServiceProvider);
  final secureStorage = ref.watch(secureStorageServiceProvider);
  return HiveService(logger, secureStorage);
});
