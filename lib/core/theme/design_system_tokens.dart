import 'package:flutter/material.dart';

/// Spacing layout tokens following a strict mathematical grid system.
/// Encourages clean, consistent spacing across all features.
class AppSpacing {
  AppSpacing._();

  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double xxxl = 64.0;
}

/// Border radius tokens for modern rounded layouts.
/// Provides Apple-like squircle corner smoothness.
class AppRadius {
  AppRadius._();

  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double circular = 999.0;
}

/// Elevation and shadow styles.
/// Follows Nothing OS/Tesla style: flat or minimal ambient glows instead of heavy blurred shadows.
class AppElevation {
  AppElevation._();

  static List<BoxShadow> get ambientGlow => [
    BoxShadow(
      color: const Color(0xFF007AFF).withValues(alpha: 0.15),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get glassShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.1),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get intenseGlow => [
    BoxShadow(
      color: const Color(0xFF5E5CE6).withValues(alpha: 0.3),
      blurRadius: 30,
      offset: Offset.zero,
    ),
  ];
}
