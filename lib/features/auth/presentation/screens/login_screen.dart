import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/auth_service.dart';
import '../../../../core/services/haptic_service.dart';
import '../../../../core/services/sound_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/design_system/widget_library.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailKey = GlobalKey<FormState>();
  final _phoneKey = GlobalKey<FormState>();
  final _signUpKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();

  final _signUpNameController = TextEditingController();
  final _signUpEmailController = TextEditingController();
  final _signUpPhoneController = TextEditingController();
  final _signUpPasswordController = TextEditingController();

  bool _isPhoneMode = false;
  bool _isSignUpMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _codeController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPhoneController.dispose();
    _signUpPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final authState = ref.watch(authNotifierProvider);
    final notifier = ref.read(authNotifierProvider.notifier);

    // If already logged in, navigate to dashboard immediately
    if (authState.status == AuthStatus.authenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          try {
            context.go('/');
          } catch (_) {
            // Ignore GoRouter missing error in widget tests
          }
        }
      });
    }

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightBackground,
      body: Stack(
        children: [
          // Ambient background gradients
          Positioned(
            top: -100,
            left: -100,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.jarvisCyan.withValues(
                  alpha: isDark ? 0.08 : 0.04,
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -150,
            right: -100,
            child: Container(
              width: 450,
              height: 450,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.purple.withValues(alpha: isDark ? 0.06 : 0.03),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // SAVAAN LOGO & HEADLINE
                    FadeAnimation(
                      delay: 0.0,
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [
                                  AppColors.jarvisCyan,
                                  Colors.purpleAccent,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.jarvisCyan.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.blur_on_rounded,
                                size: 36,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'SAVAAN',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 4.0,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Ambient Intelligence System',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(
                                alpha: 0.5,
                              ),
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 36),

                    // MAIN LOGIN GLASS PANEL
                    FadeAnimation(
                      delay: 0.1,
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.darkSurface.withValues(alpha: 0.8)
                              : Colors.white.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(32),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkBorder
                                : AppColors.lightBorder,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // MODE SELECTOR (SIGN IN VS SIGN UP)
                            Row(
                              children: [
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Center(child: Text('Login')),
                                    selected: !_isSignUpMode,
                                    selectedColor: AppColors.jarvisCyan
                                        .withValues(alpha: 0.2),
                                    onSelected: (selected) {
                                      if (selected) {
                                        ref
                                            .read(hapticServiceProvider)
                                            .selection();
                                        setState(() => _isSignUpMode = false);
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Center(child: Text('Sign Up')),
                                    selected: _isSignUpMode,
                                    selectedColor: AppColors.jarvisCyan
                                        .withValues(alpha: 0.2),
                                    onSelected: (selected) {
                                      if (selected) {
                                        ref
                                            .read(hapticServiceProvider)
                                            .selection();
                                        setState(() => _isSignUpMode = true);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 400),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (Widget child, Animation<double> animation) {
                                final isSignUpWidget = child.key == const ValueKey('signup_form');
                                final beginOffset = isSignUpWidget
                                    ? const Offset(1.0, 0.0)
                                    : const Offset(-1.0, 0.0);
                                final offsetAnimation = Tween<Offset>(
                                  begin: beginOffset,
                                  end: Offset.zero,
                                ).animate(animation);

                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: offsetAnimation,
                                    child: child,
                                  ),
                                );
                              },
                              child: _isSignUpMode
                                  ? _buildSignUpForm(theme, notifier)
                                  : Column(
                                      key: const ValueKey('signin_container'),
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        // SOCIAL BUTTONS
                                        _buildGoogleButton(theme, notifier, isDark),
                                        const SizedBox(height: 12),
                                        _buildAppleButton(theme, notifier, isDark),
                                        const SizedBox(height: 20),

                                        // DIVIDER WITH TEXT OR
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Divider(color: theme.dividerColor),
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 16,
                                              ),
                                              child: Text(
                                                'OR',
                                                style: theme.textTheme.labelSmall?.copyWith(
                                                  color: theme.colorScheme.onSurface
                                                      .withValues(alpha: 0.4),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: Divider(color: theme.dividerColor),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),

                                        // LOGIN MODE SELECTOR (EMAIL OR PHONE)
                                        Row(
                                          children: [
                                            Expanded(
                                              child: ChoiceChip(
                                                label: const Center(child: Text('Email')),
                                                selected: !_isPhoneMode,
                                                selectedColor: AppColors.jarvisCyan
                                                    .withValues(alpha: 0.2),
                                                onSelected: (selected) {
                                                  if (selected) {
                                                    ref
                                                        .read(hapticServiceProvider)
                                                        .selection();
                                                    setState(() => _isPhoneMode = false);
                                                  }
                                                },
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: ChoiceChip(
                                                label: const Center(child: Text('Phone')),
                                                selected: _isPhoneMode,
                                                selectedColor: AppColors.jarvisCyan
                                                    .withValues(alpha: 0.2),
                                                onSelected: (selected) {
                                                  if (selected) {
                                                    ref
                                                        .read(hapticServiceProvider)
                                                        .selection();
                                                    setState(() => _isPhoneMode = true);
                                                  }
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 20),

                                        // DYNAMIC FORM (EMAIL OR PHONE)
                                        AnimatedSwitcher(
                                          duration: const Duration(milliseconds: 300),
                                          switchInCurve: Curves.easeOutCubic,
                                          switchOutCurve: Curves.easeInCubic,
                                          transitionBuilder: (Widget child, Animation<double> animation) {
                                            final isPhoneWidget = child.key == const ValueKey('phone_form');
                                            final beginOffset = isPhoneWidget
                                                ? const Offset(0.0, 0.1)
                                                : const Offset(0.0, -0.1);
                                            final offsetAnimation = Tween<Offset>(
                                              begin: beginOffset,
                                              end: Offset.zero,
                                            ).animate(animation);

                                            return FadeTransition(
                                              opacity: animation,
                                              child: SlideTransition(
                                                position: offsetAnimation,
                                                child: child,
                                              ),
                                            );
                                          },
                                          child: !_isPhoneMode
                                              ? _buildEmailForm(theme, notifier)
                                              : _buildPhoneForm(theme, notifier),
                                        ),
                                      ],
                                    ),
                            ),

                            if (authState.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                authState.errorMessage!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ─── BIOMETRIC LOCK OVERLAY ───
          if (authState.status == AuthStatus.locked)
            _buildBiometricLockOverlay(theme, notifier, isDark),

          // ─── AUTHENTICATING SPINNER OVERLAY ───
          if (authState.status == AuthStatus.loading ||
              authState.status == AuthStatus.restoring)
            _buildLoadingOverlay(theme, isDark, authState.status),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────
  // GOOGLE LOGIN BUTTON
  // ──────────────────────────────────────────
  Widget _buildGoogleButton(
    ThemeData theme,
    AuthNotifier notifier,
    bool isDark,
  ) {
    return ElevatedButton(
      onPressed: () {
        ref.read(hapticServiceProvider).selection();
        notifier.loginWithGoogle();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isDark ? Colors.white12 : Colors.grey[100],
        foregroundColor: theme.colorScheme.onSurface,
        shadowColor: Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: isDark
                ? Colors.white10
                : Colors.black.withValues(alpha: 0.05),
          ),
        ),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.g_mobiledata_rounded,
            size: 24,
            color: AppColors.jarvisCyan,
          ),
          SizedBox(width: 8),
          Text(
            'Continue with Google',
            style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────
  // APPLE LOGIN BUTTON
  // ──────────────────────────────────────────
  Widget _buildAppleButton(
    ThemeData theme,
    AuthNotifier notifier,
    bool isDark,
  ) {
    return ElevatedButton(
      onPressed: () {
        ref.read(hapticServiceProvider).selection();
        notifier.loginWithApple();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isDark ? Colors.white : Colors.black,
        foregroundColor: isDark ? Colors.black : Colors.white,
        shadowColor: Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.apple_rounded, size: 20),
          SizedBox(width: 10),
          Text(
            'Sign In with Apple',
            style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────
  // EMAIL FORM
  // ──────────────────────────────────────────
  Widget _buildEmailForm(ThemeData theme, AuthNotifier notifier) {
    return Form(
      key: _emailKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              hintText: 'tony@stark.com',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Enter your email address';
              final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
              if (!emailRegex.hasMatch(val.trim())) return 'Enter a valid email address';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock_outline_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Enter your password';
              if (val.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              if (_emailKey.currentState?.validate() ?? false) {
                await ref.read(hapticServiceProvider).selection();
                await notifier.loginWithEmail(
                  _emailController.text.trim(),
                  _passwordController.text.trim(),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.jarvisCyan,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Sign In',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Don't have an account?",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              TextButton(
                onPressed: () {
                  ref.read(hapticServiceProvider).selection();
                  setState(() => _isSignUpMode = true);
                },
                child: const Text(
                  'Sign Up',
                  style: TextStyle(
                    color: AppColors.jarvisCyan,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────
  // PHONE FORM
  // ──────────────────────────────────────────
  Widget _buildPhoneForm(ThemeData theme, AuthNotifier notifier) {
    return Form(
      key: _phoneKey,
      child: Column(
        key: const ValueKey('phone_form'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '+1 (555) 019-2831',
              prefixIcon: Icon(Icons.phone_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Enter phone number';
              final phoneRegex = RegExp(r'^\+?[0-9\s\-()]{7,15}$');
              if (!phoneRegex.hasMatch(val.trim())) return 'Enter a valid phone number';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _codeController,
            decoration: const InputDecoration(
              labelText: 'Verification SMS Code',
              hintText: 'e.g. 883192',
              prefixIcon: Icon(Icons.sms_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Enter verification code';
              return null;
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              if (_phoneKey.currentState?.validate() ?? false) {
                await ref.read(hapticServiceProvider).selection();
                await notifier.loginWithPhone(
                  _phoneController.text.trim(),
                  _codeController.text.trim(),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.jarvisCyan,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Verify Code',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────
  // SIGN UP FORM
  // ──────────────────────────────────────────
  Widget _buildSignUpForm(ThemeData theme, AuthNotifier notifier) {
    return Form(
      key: _signUpKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _signUpNameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'John Doe',
              prefixIcon: Icon(Icons.person_outline_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
            validator: (val) {
              if (val == null || val.trim().isEmpty) return 'Name is required';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signUpEmailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              hintText: 'john@example.com',
              prefixIcon: Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Enter your email address';
              final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
              if (!emailRegex.hasMatch(val.trim())) return 'Enter a valid email address';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signUpPhoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '+1 (555) 019-2831',
              prefixIcon: Icon(Icons.phone_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Enter phone number';
              final phoneRegex = RegExp(r'^\+?[0-9\s\-()]{7,15}$');
              if (!phoneRegex.hasMatch(val.trim())) return 'Enter a valid phone number';
              return null;
            },
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _signUpPasswordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock_outline_rounded),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
            ),
            validator: (val) {
              if (val == null || val.isEmpty) return 'Enter your password';
              if (val.length < 6) return 'Password must be at least 6 characters';
              return null;
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
              if (_signUpKey.currentState?.validate() ?? false) {
                await ref.read(hapticServiceProvider).selection();
                await notifier.signUpWithEmail(
                  _signUpNameController.text.trim(),
                  _signUpEmailController.text.trim(),
                  _signUpPasswordController.text.trim(),
                  _signUpPhoneController.text.trim(),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.jarvisCyan,
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Sign Up',
              style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Already have an account?',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              TextButton(
                onPressed: () {
                  ref.read(hapticServiceProvider).selection();
                  setState(() => _isSignUpMode = false);
                },
                child: const Text(
                  'Sign In',
                  style: TextStyle(
                    color: AppColors.jarvisCyan,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ──────────────────────────────────────────
  // BIOMETRIC LOCK OVERLAY
  // ──────────────────────────────────────────
  Widget _buildBiometricLockOverlay(
    ThemeData theme,
    AuthNotifier notifier,
    bool isDark,
  ) {
    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          color: isDark
              ? Colors.black.withValues(alpha: 0.8)
              : Colors.white.withValues(alpha: 0.8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.fingerprint_rounded,
                size: 72,
                color: AppColors.jarvisCyan,
              ),
              const SizedBox(height: 24),
              Text(
                'Savaan Locked',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  'Verify FaceID or fingerprint biometrics to unlock local workspace configurations.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: () async {
                  await ref.read(hapticServiceProvider).selection();
                  final success = await notifier.authenticateWithBiometrics();
                  if (success) {
                    await ref.read(hapticServiceProvider).success();
                    await ref.read(soundServiceProvider).playConfirmation();
                  } else {
                    await ref.read(hapticServiceProvider).error();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.jarvisCyan,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.lock_open_rounded, size: 20),
                label: const Text(
                  'Verify Identity',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  ref.read(hapticServiceProvider).warning();
                  notifier.logout();
                },
                child: const Text(
                  'Log out user',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────────────────────────
  // LOADING / RESTORING OVERLAY
  // ──────────────────────────────────────────
  Widget _buildLoadingOverlay(ThemeData theme, bool isDark, AuthStatus status) {
    return Positioned.fill(
      child: Container(
        color: isDark
            ? Colors.black.withValues(alpha: 0.45)
            : Colors.white.withValues(alpha: 0.45),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(AppColors.jarvisCyan),
                ),
                const SizedBox(height: 16),
                Text(
                  status == AuthStatus.restoring
                      ? 'Restoring session...'
                      : 'Authenticating...',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
