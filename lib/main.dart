import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n/app_localizations.dart';

import 'core/config/env_config.dart';
import 'core/routing/app_router.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';

void main() async {
  // Ensure Flutter engine bindings are initialized prior to storage/config setups
  WidgetsFlutterBinding.ensureInitialized();

  // Load environmental settings from .env file
  await EnvConfig.initialize();

  // Initialize standard shared preferences cache
  final sharedPrefs = await SharedPreferences.getInstance();

  // Create temporary container to initialize Hive database service
  final container = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(sharedPrefs)],
  );

  // Initialize encrypted/decrypted offline Hive database storage
  final hiveService = container.read(hiveServiceProvider);
  await hiveService.initialize();

  runApp(
    UncontrolledProviderScope(container: container, child: const SavaanApp()),
  );
}

/// The root widget of the Savaan application.
/// Manages theme state, localization delegates, and GoRouter navigation routes.
class SavaanApp extends ConsumerWidget {
  const SavaanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);
    final highContrast = ref.watch(highContrastProvider);

    return MaterialApp.router(
      title: 'Savaan Mobile',
      debugShowCheckedModeBanner: false,

      // Theme settings
      theme: AppTheme.buildTheme(
        brightness: Brightness.light,
        highContrast: highContrast,
      ),
      darkTheme: AppTheme.buildTheme(
        brightness: Brightness.dark,
        highContrast: highContrast,
      ),
      themeMode: themeMode,

      // GoRouter navigation system
      routerConfig: router,

      // Localization config
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'), // English
        Locale('es'), // Spanish
      ],
    );
  }
}
