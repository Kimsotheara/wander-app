import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wander/app.dart';
import 'package:wander/state/providers.dart';

void main() {
  testWidgets('boots from splash to the permission screen', (tester) async {
    SharedPreferences.setMockInitialValues(const {});
    final prefs = await SharedPreferences.getInstance();

    // Simulate a device with Location Services switched off.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('flutter.baseflow.com/geolocator'),
      (call) async => call.method == 'isLocationServiceEnabled' ? false : null,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const WanderApp(),
      ),
    );

    // Splash branding is visible while startup resolves.
    expect(find.text('Wander'), findsOneWidget);
    expect(find.text("Finding what's around you…"), findsOneWidget);

    // After the branding delay the app lands on the location ask, phrased
    // for the "services disabled" case.
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Turn on Location'), findsOneWidget);
    expect(find.text('Open Location Settings'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  });
}
