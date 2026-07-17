import 'dart:async';
import 'repository_interfaces.dart';

// ============================================================================
// WEBSOCKET (STREAM-BASED) REPOSITORY TEMPLATES
// ============================================================================

class WebSocketWeatherRepository implements WeatherRepository {
  final WeatherRepository? _fallbackRepository;
  Map<String, dynamic>? _lastCachedWeather;

  WebSocketWeatherRepository([this._fallbackRepository]);

  @override
  Future<Map<String, dynamic>> getWeather(double lat, double lng) async {
    if (_fallbackRepository != null) {
      return _fallbackRepository.getWeather(lat, lng);
    }
    return _lastCachedWeather ?? {
      'location': 'Malibu, CA (Live WS Fallback)',
      'temperature': 24.0,
      'condition': 'Clear Weather',
    };
  }

  @override
  Stream<Map<String, dynamic>> watchWeather(double lat, double lng) {
    // Under WebSockets, this yields stream payloads periodically
    return Stream.periodic(const Duration(seconds: 4), (count) {
      final data = {
        'location': 'Malibu, CA (Live WS)',
        'temperature': 24.0,
        'condition': 'Clear Weather',
      };
      _lastCachedWeather = data;
      return data;
    });
  }
}

class WebSocketVoiceRepository implements VoiceRepository {
  final VoiceRepository? _fallbackRepository;

  WebSocketVoiceRepository([this._fallbackRepository]);

  @override
  Future<Map<String, dynamic>> transcribeAudio(List<int> bytes) async {
    if (_fallbackRepository != null) {
      return _fallbackRepository.transcribeAudio(bytes);
    }
    return {
      'text': 'Simulated transcription fallback from WebSocket Voice Repository.',
      'confidence': 0.95,
    };
  }

  @override
  Stream<String> watchConversationResponse(String inputPrompt) async* {
    // Yields streaming text responses token-by-token from an AI assistant backend socket
    final tokens = 'This is a real-time response from Savaan AI via WebSockets.'
        .split(' ');
    for (final token in tokens) {
      await Future.delayed(const Duration(milliseconds: 100));
      yield '$token ';
    }
  }
}
