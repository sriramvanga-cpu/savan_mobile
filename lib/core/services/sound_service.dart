import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'logging_service.dart';

/// Semantic brand sound hooks for Savaan.
/// Maps interaction sounds to system feedback beeps and console debug tracers.
class SoundService {
  final LoggingService _logger;

  SoundService(this._logger);

  /// Helper to trigger a native platform feedback sound
  Future<void> _playSystemSound() async {
    await SystemSound.play(SystemSoundType.click);
  }

  /// Triggered when the AI Orb is awoken (magnetic chime hook)
  Future<void> playWakeSound() async {
    _logger.info('AUDIO: Playing brand Wake Sound [Chime/Frequency Sweep]');
    await _playSystemSound();
  }

  /// Triggered upon command entry confirmation
  Future<void> playConfirmation() async {
    _logger.info(
      'AUDIO: Playing brand Confirmation Sound [Short telemetry blip]',
    );
    await _playSystemSound();
  }

  /// Triggered when a background task or flow completes successfully
  Future<void> playSuccess() async {
    _logger.info('AUDIO: Playing brand Success Sound [Double tone ascending]');
    await _playSystemSound();
  }

  /// Triggered when a task or flow fails
  Future<void> playFailure() async {
    _logger.info(
      'AUDIO: Playing brand Failure Sound [Single low tone descending]',
    );
    await _playSystemSound();
  }

  /// Playing continuous pulse sound during active microphone recording
  Future<void> playListening() async {
    _logger.info(
      'AUDIO: Playing brand Listening loop [Soft atmospheric drone]',
    );
  }

  /// Playing audio trace while AI is resolving details
  Future<void> playThinking() async {
    _logger.info(
      'AUDIO: Playing brand Thinking sound [Subtle clock ticking frequency]',
    );
  }

  /// Playing active synthesized speech feedback chime
  Future<void> playSpeaking() async {
    _logger.info(
      'AUDIO: Playing brand Speaking sound [Vocal wave synthesis hum]',
    );
  }

  /// Playing ambient alert sound for system notifications
  Future<void> playNotification() async {
    _logger.info('AUDIO: Playing brand Notification Sound [Glass bell chime]');
    await _playSystemSound();
  }

  /// Playing notification sound for task reminders
  Future<void> playReminder() async {
    _logger.info(
      'AUDIO: Playing brand Reminder Sound [Soft double bell chime]',
    );
    await _playSystemSound();
  }

  /// Playing warning prompt sound
  Future<void> playWarning() async {
    _logger.info('AUDIO: Playing brand Warning Sound [Medium alert beep]');
    await _playSystemSound();
  }

  /// Playing error status sound
  Future<void> playError() async {
    _logger.info(
      'AUDIO: Playing brand Error Sound [Rapid double warning beep]',
    );
    await _playSystemSound();
  }
}

/// Provider to access the [SoundService] throughout the application.
final soundServiceProvider = Provider<SoundService>((ref) {
  final logger = ref.watch(loggingServiceProvider);
  return SoundService(logger);
});
