import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthStatus { unauthenticated, authenticated, loading, restoring, locked }

class AuthUser {
  final String id;
  final String name;
  final String email;
  final String token;
  final String refreshToken;
  final bool isBiometricEnabled;

  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.token,
    required this.refreshToken,
    required this.isBiometricEnabled,
  });

  AuthUser copyWith({
    String? id,
    String? name,
    String? email,
    String? token,
    String? refreshToken,
    bool? isBiometricEnabled,
  }) {
    return AuthUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      isBiometricEnabled: isBiometricEnabled ?? this.isBiometricEnabled,
    );
  }
}

class AuthState {
  final AuthUser? user;
  final AuthStatus status;
  final String? errorMessage;
  final bool telemetryEnabled;
  final bool shareAnalytics;

  const AuthState({
    this.user,
    required this.status,
    this.errorMessage,
    this.telemetryEnabled = true,
    this.shareAnalytics = false,
  });

  AuthState copyWith({
    AuthUser? user,
    AuthStatus? status,
    String? errorMessage,
    bool? telemetryEnabled,
    bool? shareAnalytics,
  }) {
    return AuthState(
      user: user ?? this.user,
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      telemetryEnabled: telemetryEnabled ?? this.telemetryEnabled,
      shareAnalytics: shareAnalytics ?? this.shareAnalytics,
    );
  }
}

// Simulated Secure Storage key-value map
class MockSecureStorage {
  static final Map<String, String> _storage = {};

  static Future<void> write(String key, String value) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _storage[key] = value;
  }

  static Future<String?> read(String key) async {
    await Future.delayed(const Duration(milliseconds: 50));
    return _storage[key];
  }

  static Future<void> delete(String key) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _storage.remove(key);
  }

  static Future<void> clearAll() async {
    await Future.delayed(const Duration(milliseconds: 50));
    _storage.clear();
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  Timer? _tokenRefreshTimer;

  AuthNotifier() : super(const AuthState(status: AuthStatus.restoring)) {
    restoreSession();
  }

  /// Restores previous session and handles secure storage decoding
  Future<void> restoreSession() async {
    state = state.copyWith(status: AuthStatus.restoring);
    try {
      final token = await MockSecureStorage.read('jwt_access_token');
      final refreshToken = await MockSecureStorage.read('jwt_refresh_token');
      final name = await MockSecureStorage.read('user_name') ?? 'Tony Stark';
      final email =
          await MockSecureStorage.read('user_email') ?? 'tony@stark.com';
      final bioEnabledStr = await MockSecureStorage.read('biometric_enabled');
      final bioEnabled = bioEnabledStr == 'true';

      if (!mounted) return;
      if (token != null && refreshToken != null) {
        final user = AuthUser(
          id: 'USER_STARK_007',
          name: name,
          email: email,
          token: token,
          refreshToken: refreshToken,
          isBiometricEnabled: bioEnabled,
        );

        if (bioEnabled) {
          // Locked behind biometric check
          state = AuthState(user: user, status: AuthStatus.locked);
        } else {
          state = AuthState(user: user, status: AuthStatus.authenticated);
          _startTokenAutoRefresh();
        }
      } else {
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      if (!mounted) return;
      state = AuthState(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Session restoration aborted: ${e.toString()}',
      );
    }
  }

  /// Mock Google OAuth Flow
  Future<void> loginWithGoogle() async {
    state = state.copyWith(status: AuthStatus.loading);
    await Future.delayed(
      const Duration(seconds: 1),
    ); // Simulating OAuth redirects
    final accessToken =
        'mock_google_jwt_access_${DateTime.now().millisecondsSinceEpoch}';
    final refreshToken =
        'mock_google_jwt_refresh_${DateTime.now().millisecondsSinceEpoch}';

    await _writeSessionToSecureStorage(
      name: 'Tony Stark',
      email: 'tony@stark.com',
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    state = AuthState(
      user: AuthUser(
        id: 'USER_STARK_007',
        name: 'Tony Stark',
        email: 'tony@stark.com',
        token: accessToken,
        refreshToken: refreshToken,
        isBiometricEnabled: false,
      ),
      status: AuthStatus.authenticated,
    );
    _startTokenAutoRefresh();
  }

  /// Mock Apple Sign-In
  Future<void> loginWithApple() async {
    state = state.copyWith(status: AuthStatus.loading);
    await Future.delayed(const Duration(seconds: 1));
    final accessToken =
        'mock_apple_jwt_access_${DateTime.now().millisecondsSinceEpoch}';
    final refreshToken =
        'mock_apple_jwt_refresh_${DateTime.now().millisecondsSinceEpoch}';

    await _writeSessionToSecureStorage(
      name: 'Tony Stark (Apple)',
      email: 'tony.apple@stark.com',
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    state = AuthState(
      user: AuthUser(
        id: 'USER_STARK_007',
        name: 'Tony Stark (Apple)',
        email: 'tony.apple@stark.com',
        token: accessToken,
        refreshToken: refreshToken,
        isBiometricEnabled: false,
      ),
      status: AuthStatus.authenticated,
    );
    _startTokenAutoRefresh();
  }

  /// Mock Email and Password Login with simulated JWT validation
  Future<void> loginWithEmail(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Invalid email or password parameters.',
      );
      return;
    }
    state = state.copyWith(status: AuthStatus.loading);
    await Future.delayed(const Duration(milliseconds: 800));

    final dbPassword = await MockSecureStorage.read('db_user_${email}_password');
    String name = 'Tony Stark';
    if (dbPassword != null) {
      if (dbPassword != password) {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: 'Incorrect password.',
        );
        return;
      }
      name = await MockSecureStorage.read('db_user_${email}_name') ?? 'Tony Stark';
    }

    final accessToken =
        'mock_email_jwt_access_${DateTime.now().millisecondsSinceEpoch}';
    final refreshToken =
        'mock_email_jwt_refresh_${DateTime.now().millisecondsSinceEpoch}';

    await _writeSessionToSecureStorage(
      name: name,
      email: email,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    state = AuthState(
      user: AuthUser(
        id: 'USER_STARK_007',
        name: name,
        email: email,
        token: accessToken,
        refreshToken: refreshToken,
        isBiometricEnabled: false,
      ),
      status: AuthStatus.authenticated,
    );
    _startTokenAutoRefresh();
  }

  /// Mock Email and Password Registration and Sign-Up
  Future<void> signUpWithEmail(
    String name,
    String email,
    String password,
    String phone,
  ) async {
    if (name.isEmpty || email.isEmpty || password.isEmpty || phone.isEmpty) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: 'All fields are required for sign up.',
      );
      return;
    }
    state = state.copyWith(status: AuthStatus.loading);
    await Future.delayed(const Duration(milliseconds: 800));

    await MockSecureStorage.write('db_user_${email}_password', password);
    await MockSecureStorage.write('db_user_${email}_name', name);
    await MockSecureStorage.write('db_user_${email}_phone', phone);

    final accessToken =
        'mock_email_jwt_access_${DateTime.now().millisecondsSinceEpoch}';
    final refreshToken =
        'mock_email_jwt_refresh_${DateTime.now().millisecondsSinceEpoch}';

    await _writeSessionToSecureStorage(
      name: name,
      email: email,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    state = AuthState(
      user: AuthUser(
        id: 'USER_${email.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '_')}_${DateTime.now().millisecondsSinceEpoch % 1000}',
        name: name,
        email: email,
        token: accessToken,
        refreshToken: refreshToken,
        isBiometricEnabled: false,
      ),
      status: AuthStatus.authenticated,
    );
    _startTokenAutoRefresh();
  }

  /// Mock Phone Authentication Flow
  Future<void> loginWithPhone(String phone, String verificationCode) async {
    if (phone.isEmpty || verificationCode.isEmpty) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: 'Invalid phone credentials.',
      );
      return;
    }
    state = state.copyWith(status: AuthStatus.loading);
    await Future.delayed(const Duration(milliseconds: 800));

    final accessToken =
        'mock_phone_jwt_access_${DateTime.now().millisecondsSinceEpoch}';
    final refreshToken =
        'mock_phone_jwt_refresh_${DateTime.now().millisecondsSinceEpoch}';

    await _writeSessionToSecureStorage(
      name: 'Tony Stark',
      email: 'phone@stark.com',
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    state = AuthState(
      user: AuthUser(
        id: 'USER_STARK_007',
        name: 'Tony Stark',
        email: 'phone@stark.com',
        token: accessToken,
        refreshToken: refreshToken,
        isBiometricEnabled: false,
      ),
      status: AuthStatus.authenticated,
    );
    _startTokenAutoRefresh();
  }

  /// Restores access if biometric lock is verified successfully
  Future<bool> authenticateWithBiometrics() async {
    if (state.status != AuthStatus.locked) return false;
    state = state.copyWith(status: AuthStatus.loading);
    await Future.delayed(
      const Duration(milliseconds: 600),
    ); // Simulate scanner latency
    if (state.user != null) {
      state = state.copyWith(status: AuthStatus.authenticated);
      _startTokenAutoRefresh();
      return true;
    }
    state = state.copyWith(status: AuthStatus.unauthenticated);
    return false;
  }

  /// Toggle Biometrics usage inside privacy settings
  Future<void> setBiometricsEnabled(bool enabled) async {
    if (state.user == null) return;
    await MockSecureStorage.write(
      'biometric_enabled',
      enabled ? 'true' : 'false',
    );
    state = state.copyWith(
      user: state.user!.copyWith(isBiometricEnabled: enabled),
    );
  }

  /// Updates privacy controls and telemetry states
  void setTelemetryEnabled(bool enabled) {
    state = state.copyWith(telemetryEnabled: enabled);
  }

  void setShareAnalytics(bool enabled) {
    state = state.copyWith(shareAnalytics: enabled);
  }

  /// Simulates JWT Refresh Token Exchange
  Future<void> forceRefreshTokenExchange() async {
    if (state.user == null) return;
    final oldUser = state.user!;
    final newAccessToken =
        'refreshed_jwt_access_${DateTime.now().millisecondsSinceEpoch}';
    final newRefreshToken =
        'refreshed_jwt_refresh_${DateTime.now().millisecondsSinceEpoch}';

    await MockSecureStorage.write('jwt_access_token', newAccessToken);
    await MockSecureStorage.write('jwt_refresh_token', newRefreshToken);

    state = state.copyWith(
      user: oldUser.copyWith(
        token: newAccessToken,
        refreshToken: newRefreshToken,
      ),
    );
  }

  /// Clears secure storage credentials and locks session status
  Future<void> logout() async {
    _tokenRefreshTimer?.cancel();
    _tokenRefreshTimer = null;
    await MockSecureStorage.delete('jwt_access_token');
    await MockSecureStorage.delete('jwt_refresh_token');
    await MockSecureStorage.delete('user_name');
    await MockSecureStorage.delete('user_email');
    await MockSecureStorage.delete('user_phone');
    await MockSecureStorage.delete('biometric_enabled');
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> _writeSessionToSecureStorage({
    required String name,
    required String email,
    required String accessToken,
    required String refreshToken,
  }) async {
    await MockSecureStorage.write('jwt_access_token', accessToken);
    await MockSecureStorage.write('jwt_refresh_token', refreshToken);
    await MockSecureStorage.write('user_name', name);
    await MockSecureStorage.write('user_email', email);
  }

  void _startTokenAutoRefresh() {
    _tokenRefreshTimer?.cancel();
    // Simulate token refresh every 60 seconds automatically
    _tokenRefreshTimer = Timer.periodic(const Duration(seconds: 60), (_) {
      forceRefreshTokenExchange();
    });
  }

  @override
  void dispose() {
    _tokenRefreshTimer?.cancel();
    super.dispose();
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((
  ref,
) {
  return AuthNotifier();
});
