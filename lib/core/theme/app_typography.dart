import 'package:flutter/material.dart';

/// Typography configuration mapping the font weights and sizes.
/// Supports standard accessibility dynamic font sizing natively.
class AppTypography {
  AppTypography._();

  // Helper for generating text styles that support dynamic scaling and Apple/Nothing styling
  static TextStyle _baseStyle({
    required double fontSize,
    required FontWeight fontWeight,
    required double letterSpacing,
    required Color color,
    bool isMonospaced = false,
  }) {
    return TextStyle(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      // Default to monospace for telemetry, otherwise sans-serif
      fontFamily: isMonospaced ? 'Courier New' : '.SF Pro Text',
      height: 1.25,
    );
  }

  /// Futuristic telemetry label styling for tech specs, micro stats, and indicators (J.A.R.V.I.S. inspired).
  static TextStyle telemetry({required Color color, double fontSize = 10}) {
    return _baseStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
      letterSpacing: 2.0,
      color: color,
      isMonospaced: true,
    );
  }

  /// Returns [TextTheme] linked to a specific text color.
  static TextTheme getTextTheme(Color textColor) {
    return TextTheme(
      displayLarge: _baseStyle(
        fontSize: 34,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.37,
        color: textColor,
      ),
      displayMedium: _baseStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.36,
        color: textColor,
      ),
      displaySmall: _baseStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.35,
        color: textColor,
      ),
      titleLarge: _baseStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.38,
        color: textColor,
      ),
      titleMedium: _baseStyle(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.41,
        color: textColor,
      ),
      titleSmall: _baseStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.24,
        color: textColor,
      ),
      bodyLarge: _baseStyle(
        fontSize: 17,
        fontWeight: FontWeight.normal,
        letterSpacing: -0.41,
        color: textColor,
      ),
      bodyMedium: _baseStyle(
        fontSize: 15,
        fontWeight: FontWeight.normal,
        letterSpacing: -0.24,
        color: textColor,
      ),
      bodySmall: _baseStyle(
        fontSize: 13,
        fontWeight: FontWeight.normal,
        letterSpacing: -0.08,
        color: textColor,
      ),
      labelLarge: _baseStyle(
        fontSize: 15,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.24,
        color: textColor,
      ),
      labelSmall: _baseStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.06,
        color: textColor,
      ),
    );
  }
}
