import 'package:flutter_test/flutter_test.dart';
import 'package:savaan_mobile/core/services/connectivity_service.dart';
import 'package:savaan_mobile/core/services/mock/mock_services.dart';
import 'package:savaan_mobile/core/repositories/mock_repositories.dart';
import 'package:savaan_mobile/core/repositories/connectivity_simulator.dart';

void main() {
  group('Mock Repository Telemetry Tests', () {
    late MockWeatherService weatherService;
    late MockTaskService taskService;

    setUp(() {
      weatherService = MockWeatherService();
      taskService = MockTaskService();
    });

    test(
      'MockWeatherRepository returns valid weather data when connected',
      () async {
        final repository = MockWeatherRepository(
          weatherService,
          () => ConnectivityStatus.connected,
        );
        final result = await repository.getWeather(34.0259, -118.7798);

        expect(result['location'], equals('Malibu, CA'));
        expect(result['temperature'], isA<double>());
        expect(result['condition'], equals('Clear Ambient'));
      },
    );

    test('MockWeatherRepository throws ServerException when offline', () async {
      final repository = MockWeatherRepository(
        weatherService,
        () => ConnectivityStatus.offline,
      );

      expect(
        () => repository.getWeather(34.0259, -118.7798),
        throwsA(isA<ServerException>()),
      );
    });

    test(
      'MockTaskRepository correctly returns initial mock tasks list',
      () async {
        final repository = MockTaskRepository(
          taskService,
          () => ConnectivityStatus.connected,
        );
        final tasks = await repository.getTasks();

        expect(tasks.length, equals(3));
        expect(tasks[0]['title'], contains('Implement Rive'));
        expect(tasks[1]['completed'], isTrue);
      },
    );
  });
}
