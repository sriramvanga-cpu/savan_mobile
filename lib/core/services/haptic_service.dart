import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'logging_service.dart';

/// Semantic haptic vibration profiles matching SAUI interaction cues.
class HapticService {
  final LoggingService _logger;

  HapticService(this._logger);

  /// Low-amplitude click for simple checkbox/button tap selections.
  Future<void> selection() async {
    _logger.trace('HAPTIC: Triggered Selection Click');
    await HapticFeedback.selectionClick();
  }

  /// Light mechanical snap for active sliders, switches, and input toggles.
  Future<void> light() async {
    _logger.trace('HAPTIC: Triggered Light Impact');
    await HapticFeedback.lightImpact();
  }

  /// Medium mechanical click for card hovers and expandable sheets.
  Future<void> medium() async {
    _logger.trace('HAPTIC: Triggered Medium Impact');
    await HapticFeedback.mediumImpact();
  }

  /// Heavy impact for critical action button confirmations.
  Future<void> heavy() async {
    _logger.trace('HAPTIC: Triggered Heavy Impact');
    await HapticFeedback.heavyImpact();
  }

  /// Success pattern (light double tap click).
  Future<void> success() async {
    _logger.trace('HAPTIC: Triggered Success');
    await HapticFeedback.lightImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.lightImpact();
  }

  /// Warning pattern (medium double click).
  Future<void> warning() async {
    _logger.trace('HAPTIC: Triggered Warning');
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 100));
    await HapticFeedback.mediumImpact();
  }

  /// Error pattern (heavy rapid triple click).
  Future<void> error() async {
    _logger.trace('HAPTIC: Triggered Error');
    await HapticFeedback.heavyImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.mediumImpact();
    await Future.delayed(const Duration(milliseconds: 80));
    await HapticFeedback.lightImpact();
  }

  /// Voice recognition activation pulse (glowing snap).
  Future<void> voiceStart() async {
    _logger.trace('HAPTIC: Triggered Voice Start');
    await HapticFeedback.mediumImpact();
  }

  /// Voice recognition stop confirmation (decay pulse).
  Future<void> voiceStop() async {
    _logger.trace('HAPTIC: Triggered Voice Stop');
    await HapticFeedback.lightImpact();
  }
}

/// Provider to access the [HapticService] throughout the application.
final hapticServiceProvider = Provider<HapticService>((ref) {
  final logger = ref.watch(loggingServiceProvider);
  return HapticService(logger);
});
