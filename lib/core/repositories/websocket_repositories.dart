import 'dart:async';
import 'repository_interfaces.dart';

// ============================================================================
// WEBSOCKET (STREAM-BASED) REPOSITORY TEMPLATES
// ============================================================================

class WebSocketWeatherRepository implements WeatherRepository {
  @override
  Future<Map<String, dynamic>> getWeather(double lat, double lng) {
    throw UnimplementedError(
      'HTTP queries should route through REST Repository.',
    );
  }

  @override
  Stream<Map<String, dynamic>> watchWeather(double lat, double lng) {
    // Under WebSockets, this yields stream payloads periodically
    return Stream.periodic(const Duration(seconds: 4), (count) {
      return {
        'location': 'Malibu, CA (Live WS)',
        'temperature': 74.0,
        'condition': 'Clear Weather',
      };
    });
  }
}

class WebSocketVoiceRepository implements VoiceRepository {
  @override
  Future<Map<String, dynamic>> transcribeAudio(List<int> bytes) {
    throw UnimplementedError('Binary file upload should route through REST.');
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
