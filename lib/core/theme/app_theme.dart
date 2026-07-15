import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// Persistence key definitions.
const String _themeKey = 'user_theme_preference';
const String _highContrastKey = 'user_high_contrast_preference';

/// Theme data factory supplying SAUI styling.
class AppTheme {
  AppTheme._();

  /// Unified factory generating [ThemeData] based on active mode and high-contrast accessibility toggles.
  static ThemeData buildTheme({
    required Brightness brightness,
    bool highContrast = false,
  }) {
    final isDark = brightness == Brightness.dark;

    // Resolve color scheme based on contrast settings
    final primaryColor = isDark
        ? AppColors.darkPrimary
        : AppColors.lightPrimary;

    final bgColor = highContrast
        ? (isDark
              ? AppColors.highContrastDarkBg
              : AppColors.highContrastLightBg)
        : (isDark ? AppColors.darkBackground : AppColors.lightBackground);

    final surfaceColor = isDark
        ? AppColors.darkSurface
        : AppColors.lightSurface;

    final textColor = highContrast
        ? (isDark
              ? AppColors.highContrastDarkText
              : AppColors.highContrastLightText)
        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primaryColor,
      onPrimary: isDark ? Colors.black : Colors.white,
      secondary: isDark ? AppColors.darkSecondary : AppColors.lightSecondary,
      onSecondary: Colors.white,
      error: isDark ? AppColors.darkError : AppColors.lightError,
      onError: isDark ? Colors.black : Colors.white,
      surface: surfaceColor,
      onSurface: textColor,
      outline: borderColor,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bgColor,
      textTheme: AppTypography.getTextTheme(textColor),

      // Flat transparent AppBar mimicking Apple Design specs
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: textColor),
        titleTextStyle: TextStyle(
          color: textColor,
          fontSize: 17,
          fontWeight: FontWeight.w600,
        ),
      ),

      // Frosted rounded card aesthetics
      cardTheme: CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: 0.8),
        ),
      ),

      // Forms styling
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 0.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: isDark ? AppColors.jarvisCyan : AppColors.lightSecondary,
            width: 1.2,
          ),
        ),
      ),

      // Rounded buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: isDark ? Colors.black : Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  static ThemeData get lightTheme => buildTheme(brightness: Brightness.light);
  static ThemeData get darkTheme => buildTheme(brightness: Brightness.dark);
}

// ============================================================================
// RIVERPOD PROVIDERS
// ============================================================================

/// StateNotifier handling active theme mode settings (Light, Dark, System).
class ThemeNotifier extends StateNotifier<ThemeMode> {
  final SharedPreferencesService _prefs;

  ThemeNotifier(this._prefs) : super(ThemeMode.system) {
    _loadTheme();
  }

  void _loadTheme() {
    final savedTheme = _prefs.getString(_themeKey);
    if (savedTheme != null) {
      state = ThemeMode.values.firstWhere(
        (e) => e.toString() == savedTheme,
        orElse: () => ThemeMode.system,
      );
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await _prefs.setString(_themeKey, mode.toString());
  }
}

/// Provider managing [ThemeMode] across the application, allowing UI elements to toggle theme.
final themeModeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((
  ref,
) {
  final prefsService = ref.watch(sharedPreferencesServiceProvider);
  return ThemeNotifier(prefsService);
});

/// StateNotifier handling high contrast accessibility setting.
class HighContrastNotifier extends StateNotifier<bool> {
  final SharedPreferencesService _prefs;

  HighContrastNotifier(this._prefs) : super(false) {
    _loadPreference();
  }

  void _loadPreference() {
    state = _prefs.getBool(_highContrastKey) ?? false;
  }

  Future<void> setHighContrast(bool enabled) async {
    state = enabled;
    await _prefs.setBool(_highContrastKey, enabled);
  }
}

/// Provider managing High Contrast toggle mode.
final highContrastProvider = StateNotifierProvider<HighContrastNotifier, bool>((
  ref,
) {
  final prefsService = ref.watch(sharedPreferencesServiceProvider);
  return HighContrastNotifier(prefsService);
});
