import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:savaan_mobile/core/auth/auth_service.dart';
import 'package:savaan_mobile/core/services/haptic_service.dart';
import 'package:savaan_mobile/core/services/sound_service.dart';
import 'package:savaan_mobile/core/services/logging_service.dart';
import 'package:savaan_mobile/features/auth/presentation/screens/login_screen.dart';

class MockHapticServiceForAuthTest extends HapticService {
  MockHapticServiceForAuthTest() : super(AppLoggingService());

  @override
  Future<void> selection() async {}

  @override
  Future<void> success() async {}

  @override
  Future<void> warning() async {}

  @override
  Future<void> error() async {}
}

class MockSoundServiceForAuthTest extends SoundService {
  MockSoundServiceForAuthTest() : super(AppLoggingService());

  @override
  Future<void> playConfirmation() async {}

  @override
  Future<void> playError() async {}
}

class MockAuthNotifier extends AuthNotifier {
  MockAuthNotifier(AuthState initialState) {
    state = initialState;
  }

  @override
  Future<void> restoreSession() async {
    // Override to do nothing to prevent secure storage delays
  }

  @override
  Future<void> loginWithGoogle() async {
    state = state.copyWith(status: AuthStatus.loading);
    state = const AuthState(
      user: AuthUser(
        id: 'USER_STARK_007',
        name: 'Tony Stark',
        email: 'tony@stark.com',
        token: 'token',
        refreshToken: 'refresh',
        isBiometricEnabled: false,
      ),
      status: AuthStatus.authenticated,
    );
  }

  @override
  Future<void> loginWithApple() async {
    state = state.copyWith(status: AuthStatus.loading);
    state = const AuthState(
      user: AuthUser(
        id: 'USER_STARK_007',
        name: 'Tony Stark (Apple)',
        email: 'tony.apple@stark.com',
        token: 'token',
        refreshToken: 'refresh',
        isBiometricEnabled: false,
      ),
      status: AuthStatus.authenticated,
    );
  }

  @override
  Future<void> loginWithEmail(String email, String password) async {
    state = state.copyWith(status: AuthStatus.loading);
    state = AuthState(
      user: AuthUser(
        id: 'USER_STARK_007',
        name: 'Tony Stark',
        email: email,
        token: 'token',
        refreshToken: 'refresh',
        isBiometricEnabled: false,
      ),
      status: AuthStatus.authenticated,
    );
  }

  @override
  Future<void> loginWithPhone(String phone, String verificationCode) async {
    state = state.copyWith(status: AuthStatus.loading);
    state = const AuthState(
      user: AuthUser(
        id: 'USER_STARK_007',
        name: 'Tony Stark',
        email: 'phone@stark.com',
        token: 'token',
        refreshToken: 'refresh',
        isBiometricEnabled: false,
      ),
      status: AuthStatus.authenticated,
    );
  }

  @override
  Future<bool> authenticateWithBiometrics() async {
    state = state.copyWith(status: AuthStatus.authenticated);
    return true;
  }
}

void main() {
  group('LoginScreen Widget Tests', () {
    testWidgets('Renders Google, Apple, and Email form elements initially', (
      WidgetTester tester,
    ) async {
      final notifier = MockAuthNotifier(
        const AuthState(status: AuthStatus.unauthenticated),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authNotifierProvider.overrideWith((ref) => notifier),
            hapticServiceProvider.overrideWithValue(
              MockHapticServiceForAuthTest(),
            ),
            soundServiceProvider.overrideWithValue(
              MockSoundServiceForAuthTest(),
            ),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.pump();

      expect(find.text('SAVAAN'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
      expect(find.text('Sign In with Apple'), findsOneWidget);

      // Email forms visible by default
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });

    testWidgets('Toggles between Email and Phone tabs correctly', (
      WidgetTester tester,
    ) async {
      final notifier = MockAuthNotifier(
        const AuthState(status: AuthStatus.unauthenticated),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authNotifierProvider.overrideWith((ref) => notifier),
            hapticServiceProvider.overrideWithValue(
              MockHapticServiceForAuthTest(),
            ),
            soundServiceProvider.overrideWithValue(
              MockSoundServiceForAuthTest(),
            ),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.pump();

      // Initially on Email
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Phone Number'), findsNothing);

      // Click Phone tab
      await tester.tap(find.text('Phone'));
      await tester.pumpAndSettle();

      // Now on Phone
      expect(find.text('Email Address'), findsNothing);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Verification SMS Code'), findsOneWidget);
      expect(find.text('Verify Code'), findsOneWidget);
    });

    testWidgets(
      'Shows Biometric Lock Overlay when status is locked and unlocks on authentication',
      (WidgetTester tester) async {
        final notifier = MockAuthNotifier(
          const AuthState(
            user: AuthUser(
              id: 'STARK_LOCK',
              name: 'Tony Stark',
              email: 'tony@stark.com',
              token: 'token',
              refreshToken: 'refresh',
              isBiometricEnabled: true,
            ),
            status: AuthStatus.locked,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authNotifierProvider.overrideWith((ref) => notifier),
              hapticServiceProvider.overrideWithValue(
                MockHapticServiceForAuthTest(),
              ),
              soundServiceProvider.overrideWithValue(
                MockSoundServiceForAuthTest(),
              ),
            ],
            child: const MaterialApp(home: LoginScreen()),
          ),
        );

        await tester.pump();

        // Locked Screen should be showing FaceID verify options
        expect(find.text('Savaan Locked'), findsOneWidget);
        expect(find.text('Verify Identity'), findsOneWidget);

        // Verify Identity tap triggers biometric unlock
        await tester.tap(find.text('Verify Identity'));
        await tester.pumpAndSettle();

        // Check if unlocked back to Dashboard state
        expect(notifier.state.status, equals(AuthStatus.authenticated));
      },
    );

    testWidgets('Toggles between Login and Sign Up tabs correctly', (
      WidgetTester tester,
    ) async {
      final notifier = MockAuthNotifier(
        const AuthState(status: AuthStatus.unauthenticated),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authNotifierProvider.overrideWith((ref) => notifier),
            hapticServiceProvider.overrideWithValue(
              MockHapticServiceForAuthTest(),
            ),
            soundServiceProvider.overrideWithValue(
              MockSoundServiceForAuthTest(),
            ),
          ],
          child: const MaterialApp(home: LoginScreen()),
        ),
      );

      await tester.pump();

      // Initially on Sign In (Login Mode), so "Full Name" is NOT present on screen
      expect(find.text('Full Name'), findsNothing);
      expect(find.text('Email Address'), findsOneWidget);

      // Tap Sign Up ChoiceChip
      await tester.tap(find.widgetWithText(ChoiceChip, 'Sign Up'));
      await tester.pumpAndSettle();

      // Now on Sign Up Mode, so Name, Email, Phone, Password, and "Sign Up" button are visible
      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('Email Address'), findsOneWidget);
      expect(find.text('Phone Number'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.widgetWithText(ElevatedButton, 'Sign Up'), findsOneWidget);

      // Tap Login ChoiceChip to go back
      await tester.tap(find.widgetWithText(ChoiceChip, 'Login'));
      await tester.pumpAndSettle();

      // Back on Sign In Mode
      expect(find.text('Full Name'), findsNothing);
      expect(find.widgetWithText(ElevatedButton, 'Sign In'), findsOneWidget);
    });
  });
}
