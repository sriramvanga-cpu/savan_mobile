import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:savaan_mobile/core/services/storage_service.dart';
import 'package:savaan_mobile/features/onboarding/presentation/screens/onboarding_screen.dart';

void main() {
  testWidgets('OnboardingScreen renders slides and navigates step-by-step', (
    WidgetTester tester,
  ) async {
    // 1. Mock SharedPreferences values
    SharedPreferences.setMockInitialValues({'user_high_contrast': false});
    final sharedPrefs = await SharedPreferences.getInstance();

    // 2. Pump widget tree with SharedPreferences overridden
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(sharedPrefs)],
        child: const MaterialApp(home: OnboardingScreen()),
      ),
    );

    // Let initial load settle
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    // Slide 1: Welcome page assertions
    expect(find.text('CONFIDENT. CALM. AMBIENT.'), findsOneWidget);
    expect(find.text('CONTINUE PROTOCOL'), findsOneWidget);

    // Click to advance
    await tester.tap(find.text('CONTINUE PROTOCOL'));

    // Pump sequential frames to let asynchronous haptics and PageView animations complete
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    // Slide 2: Appearance page assertions
    expect(find.text('1. SYSTEM CALIBRATION'), findsOneWidget);
    expect(find.text('Dark Mode Protocol'), findsOneWidget);
    expect(find.text('High Contrast Telemetry'), findsOneWidget);
  });
}
