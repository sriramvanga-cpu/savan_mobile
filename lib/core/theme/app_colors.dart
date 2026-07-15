import 'package:flutter/material.dart';

/// Complete color tokens for the Savaan Ambient UI (SAUI) design system.
/// Combines Nothing OS minimalism, J.A.R.V.I.S. telemetry cyan, and Apple Intelligence glow.
class AppColors {
  AppColors._();

  // ============================================================================
  // BRAND AND TECH SPECIFIC ACCENTS
  // ============================================================================
  static const Color jarvisCyan = Color(
    0xFF00F0FF,
  ); // J.A.R.V.I.S. holographic blue
  static const Color nothingRed = Color(0xFFFF2D55); // Apple/Nothing red accent
  static const Color teslaRed = Color(0xFFE82127); // Tesla active red
  static const Color darkOverlay = Color(0x99000000); // Frosted overlay

  // ============================================================================
  // LIGHT THEME (SAUI Minimal Light)
  // ============================================================================
  static const Color lightBackground = Color(0xFFF4F5F6); // Nothing light grey
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightPrimary = Color(0xFF000000); // Nothing OS true black
  static const Color lightSecondary = Color(0xFF5E5CE6); // Apple dark purple
  static const Color lightTextPrimary = Color(0xFF121212);
  static const Color lightTextSecondary = Color(0xFF6B6E70);
  static const Color lightBorder = Color(0xFFD2D2D7); // Apple border gray
  static const Color lightSuccess = Color(0xFF24B35F);
  static const Color lightWarning = Color(0xFFFF9500);
  static const Color lightError = Color(0xFFFF3B30);

  // ============================================================================
  // DARK THEME (SAUI Telemetry Dark)
  // ============================================================================
  static const Color darkBackground = Color(
    0xFF050505,
  ); // True deep pitch black
  static const Color darkSurface = Color(
    0xFF121214,
  ); // Sleek Nothing slate gray
  static const Color darkPrimary = Color(0xFFFFFFFF); // High-contrast white
  static const Color darkSecondary = Color(0xFF00F0FF); // Cyan active state
  static const Color darkTextPrimary = Color(0xFFF5F5F7);
  static const Color darkTextSecondary = Color(0xFF8E8E93);
  static const Color darkBorder = Color(0xFF1E1E22); // Fine border line
  static const Color darkSuccess = Color(0xFF30D158);
  static const Color darkWarning = Color(0xFFFF9F0A);
  static const Color darkError = Color(0xFFFF453A);

  // ============================================================================
  // ACCESSIBILITY & HIGH CONTRAST MODES
  // ============================================================================
  static const Color highContrastLightBg = Color(0xFFFFFFFF);
  static const Color highContrastLightText = Color(0xFF000000);
  static const Color highContrastDarkBg = Color(0xFF000000);
  static const Color highContrastDarkText = Color(0xFFFFFFFF);

  // ============================================================================
  // PREMIUM GRADIEN STATE SETUPS
  // ============================================================================

  /// Apple Intelligence Aurora Glow Gradient
  static const LinearGradient auraGradient = LinearGradient(
    colors: [
      Color(0xFF00F0FF), // Holographic cyan
      Color(0xFF5E5CE6), // Apple dark indigo
      Color(0xFFFF2D55), // Hot pink
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// J.A.R.V.I.S. Core Energy Pulse Gradient
  static const RadialGradient jarvisPulseGradient = RadialGradient(
    colors: [Color(0x6600F0FF), Color(0x0000F0FF)],
    radius: 0.8,
  );

  /// Sleek Metallic Glass Border Gradient (Light)
  static const LinearGradient lightGlassBorderGradient = LinearGradient(
    colors: [
      Color(0x99FFFFFF),
      Color(0x1AFFFFFF),
      Color(0x1AD2D2D7),
      Color(0x66D2D2D7),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Sleek Metallic Glass Border Gradient (Dark)
  static const LinearGradient darkGlassBorderGradient = LinearGradient(
    colors: [
      Color(0x33FFFFFF),
      Color(0x05FFFFFF),
      Color(0x05000000),
      Color(0x33000000),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
