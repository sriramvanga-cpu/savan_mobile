import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/widgets/root_scaffold.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/memory/presentation/screens/memory_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/vision/presentation/screens/vision_screen.dart';
import '../../features/automation/presentation/screens/automation_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../auth/auth_service.dart';

/// Routes constants to avoid hardcoding paths throughout the app.
class AppRoutes {
  AppRoutes._();

  static const String dashboard = '/';
  static const String memory = '/memory';
  static const String settings = '/settings';
  static const String onboarding = '/onboarding';
  static const String vision = '/vision';
  static const String automation = '/automation';
  static const String login = '/login';
}

/// Helper class to refresh GoRouter whenever auth state changes.
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

/// Router configurations using GoRouter.
final routerProvider = Provider<GoRouter>((ref) {
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);

      if (authState.status == AuthStatus.restoring) {
        return null; // Let the restore animation/spinner stay on screen
      }

      final isLoggingIn = state.uri.path == AppRoutes.login;
      final isLoggedIn =
          authState.status == AuthStatus.authenticated ||
          authState.status == AuthStatus.locked;

      if (!isLoggedIn) {
        return isLoggingIn ? null : AppRoutes.login;
      }

      // If logged in and hitting login screen, send them back to home
      if (isLoggingIn && authState.status == AuthStatus.authenticated) {
        return AppRoutes.dashboard;
      }

      return null;
    },
    refreshListenable: GoRouterRefreshStream(
      ref.watch(authNotifierProvider.notifier).stream,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.vision,
        builder: (context, state) => const VisionScreen(),
      ),
      GoRoute(
        path: AppRoutes.automation,
        builder: (context, state) => const AutomationScreen(),
      ),
      ShellRoute(
        navigatorKey: shellNavigatorKey,
        builder: (context, state, child) {
          return RootScaffold(child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: DashboardScreen()),
          ),
          GoRoute(
            path: AppRoutes.memory,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: MemoryScreen()),
          ),
          GoRoute(
            path: AppRoutes.settings,
            pageBuilder: (context, state) =>
                const NoTransitionPage(child: SettingsScreen()),
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text(
          'Error: Route ${state.uri} not found.',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    ),
  );
});
