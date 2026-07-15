import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:savaan_mobile/core/auth/auth_service.dart';

void main() {
  group('Authentication Service and Notifier Unit Tests', () {
    late ProviderContainer container;

    setUp(() async {
      await MockSecureStorage.clearAll();
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test(
      'Initializes in restoring state and transitions to unauthenticated if no tokens',
      () async {
        expect(
          container.read(authNotifierProvider).status,
          equals(AuthStatus.restoring),
        );

        // Wait for restoreSession async storage reads to complete
        await Future.delayed(const Duration(milliseconds: 350));

        expect(
          container.read(authNotifierProvider).status,
          equals(AuthStatus.unauthenticated),
        );
      },
    );

    test(
      'Google login flow creates a valid authenticated user session and starts JWT auto-refresh',
      () async {
        final notifier = container.read(authNotifierProvider.notifier);

        await notifier.loginWithGoogle();

        final state = container.read(authNotifierProvider);
        expect(state.status, equals(AuthStatus.authenticated));
        expect(state.user, isNotNull);
        expect(state.user!.name, equals('Tony Stark'));
        expect(state.user!.email, equals('tony@stark.com'));
        expect(state.user!.token, startsWith('mock_google_jwt_access_'));

        // Verify written tokens in secure storage
        final storedToken = await MockSecureStorage.read('jwt_access_token');
        expect(storedToken, equals(state.user!.token));
      },
    );

    test(
      'Apple login flow creates a valid authenticated Apple user session',
      () async {
        final notifier = container.read(authNotifierProvider.notifier);

        await notifier.loginWithApple();

        final state = container.read(authNotifierProvider);
        expect(state.status, equals(AuthStatus.authenticated));
        expect(state.user!.name, equals('Tony Stark (Apple)'));
        expect(state.user!.email, equals('tony.apple@stark.com'));
      },
    );

    test(
      'Email and Password authentication validates credentials and signs in',
      () async {
        final notifier = container.read(authNotifierProvider.notifier);

        // Try empty credentials
        await notifier.loginWithEmail('', '');
        expect(
          container.read(authNotifierProvider).errorMessage,
          contains('Invalid email or password parameters'),
        );

        // Proper sign in
        await notifier.loginWithEmail('peter@parker.com', 'spidey123');
        final state = container.read(authNotifierProvider);
        expect(state.status, equals(AuthStatus.authenticated));
        expect(state.user!.email, equals('peter@parker.com'));
      },
    );

    test(
      'Phone and code authentication validates credentials and signs in',
      () async {
        final notifier = container.read(authNotifierProvider.notifier);

        // Try empty
        await notifier.loginWithPhone('', '');
        expect(
          container.read(authNotifierProvider).errorMessage,
          contains('Invalid phone credentials'),
        );

        // Proper sign in
        await notifier.loginWithPhone('+15559871', '123456');
        final state = container.read(authNotifierProvider);
        expect(state.status, equals(AuthStatus.authenticated));
        expect(state.user!.email, equals('phone@stark.com'));
      },
    );

    test(
      'Session restoration detects biometric unlock requirement and transitions to locked',
      () async {
        // 1. Manually write existing session tokens and enable biometrics
        await MockSecureStorage.write('jwt_access_token', 'saved_token');
        await MockSecureStorage.write('jwt_refresh_token', 'saved_refresh');
        await MockSecureStorage.write('biometric_enabled', 'true');

        // 2. Instantiate new provider container to trigger constructor restoreSession
        final localContainer = ProviderContainer();
        addTearDown(localContainer.dispose);

        expect(
          localContainer.read(authNotifierProvider).status,
          equals(AuthStatus.restoring),
        );

        await Future.delayed(const Duration(milliseconds: 350));

        // Should be locked behind biometric ID verification
        final state = localContainer.read(authNotifierProvider);
        expect(state.status, equals(AuthStatus.locked));
        expect(state.user, isNotNull);
        expect(state.user!.token, equals('saved_token'));

        // 3. Perform Biometric authentication unlock
        final notifier = localContainer.read(authNotifierProvider.notifier);
        final unlocked = await notifier.authenticateWithBiometrics();

        expect(unlocked, isTrue);
        expect(
          localContainer.read(authNotifierProvider).status,
          equals(AuthStatus.authenticated),
        );
      },
    );

    test(
      'Toggling biometrics and privacy controls updates state and secure storage',
      () async {
        final notifier = container.read(authNotifierProvider.notifier);

        await notifier.loginWithGoogle();
        expect(
          container.read(authNotifierProvider).user!.isBiometricEnabled,
          isFalse,
        );

        // Enable biometrics
        await notifier.setBiometricsEnabled(true);
        expect(
          container.read(authNotifierProvider).user!.isBiometricEnabled,
          isTrue,
        );
        expect(
          await MockSecureStorage.read('biometric_enabled'),
          equals('true'),
        );

        // Test telemetry settings
        expect(container.read(authNotifierProvider).telemetryEnabled, isTrue);
        notifier.setTelemetryEnabled(false);
        expect(container.read(authNotifierProvider).telemetryEnabled, isFalse);
      },
    );

    test(
      'JWT Refresh Token exchange refreshes the access token correctly',
      () async {
        final notifier = container.read(authNotifierProvider.notifier);

        await notifier.loginWithGoogle();
        final initialToken = container.read(authNotifierProvider).user!.token;

        // Force token refresh exchange
        await notifier.forceRefreshTokenExchange();
        final refreshedToken = container.read(authNotifierProvider).user!.token;

        expect(refreshedToken, isNot(equals(initialToken)));
        expect(refreshedToken, startsWith('refreshed_jwt_access_'));
      },
    );

    test(
      'Logout clears all mock secure storage keys and resets state',
      () async {
        final notifier = container.read(authNotifierProvider.notifier);

        await notifier.loginWithGoogle();
        expect(
          container.read(authNotifierProvider).status,
          equals(AuthStatus.authenticated),
        );

        await notifier.logout();

        expect(
          container.read(authNotifierProvider).status,
          equals(AuthStatus.unauthenticated),
        );
        expect(container.read(authNotifierProvider).user, isNull);
        expect(await MockSecureStorage.read('jwt_access_token'), isNull);
      },
    );
  });
}
