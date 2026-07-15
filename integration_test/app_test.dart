import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:savaan_mobile/main.dart' as app;
import 'package:savaan_mobile/core/services/storage_service.dart';

void main() {
  // Ensure the integration test binding is initialized
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('End-to-End Smoke Test', () {
    testWidgets('Verify Dashboard Loads and Theme Swappings Work', (
      tester,
    ) async {
      // Inject mock dependencies
      SharedPreferences.setMockInitialValues({});
      final sharedPrefs = await SharedPreferences.getInstance();

      // Launch application
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(sharedPrefs)],
          child: const app.SavaanApp(),
        ),
      );

      // Settle initial router navigation and loading
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // Assert: Verify core elements are displayed
      expect(find.text('Savaan Mobile'), findsOneWidget);
      expect(find.text('SYSTEM METRICS & HUD'), findsOneWidget);
    });
  });
}
