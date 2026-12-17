import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aqaid_e_ahle_sunnat/core/constants/app_strings.dart';
import 'package:aqaid_e_ahle_sunnat/core/router/app_router.dart';
import 'package:aqaid_e_ahle_sunnat/features/settings/settings_provider.dart';
import 'package:aqaid_e_ahle_sunnat/features/splash/splash_screen.dart';
import 'package:aqaid_e_ahle_sunnat/main.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpApp(WidgetTester tester, SharedPreferences prefs) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const AqaidApp(),
    ),
  );
}

void main() {
  testWidgets('Splash shows app name and moves to Home after delay',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    appRouter.go('/');

    await _pumpApp(tester, prefs);

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.appNameUrdu), findsOneWidget);
    expect(find.text(AppStrings.tagline), findsOneWidget);
    expect(find.text('Quran Pak'), findsNothing);

    await tester.pump(SplashScreen.displayDuration);
    await tester.pump();

    expect(find.text('Quran Pak'), findsOneWidget);
    expect(find.text('Aaj ki Ayat'), findsOneWidget);
  });

  testWidgets('Bottom tabs switch between modules', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    appRouter.go('/home');

    await _pumpApp(tester, prefs);
    await tester.pump();

    await tester.tap(find.text('Quran'));
    await tester.pump();
    expect(find.textContaining('114 Surah'), findsOneWidget);

    await tester.tap(find.text('Hadith'));
    await tester.pump();
    expect(find.textContaining('Mishkat-ul-Masabih'), findsOneWidget);

    await tester.tap(find.text('Masail'));
    await tester.pump();
    expect(find.text('Aqaid-e-Ahle Sunnat ke Masail'), findsOneWidget);

    await tester.tap(find.text('Search'));
    await tester.pump();
    expect(find.textContaining('Roman Urdu, Urdu ya Arabic'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pump();
    expect(find.text('Aaj ki Ayat'), findsOneWidget);
  });

  testWidgets('Settings gear on Home opens Settings and dark mode changes theme',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    appRouter.go('/home');

    await _pumpApp(tester, prefs);
    await tester.pump();

    MaterialApp app() =>
        tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app().themeMode, ThemeMode.light);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Font Settings'), findsOneWidget);

    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(app().themeMode, ThemeMode.dark);
    expect(prefs.getBool('dark_mode'), isTrue);

    await tester.tap(find.byType(Switch));
    await tester.pump();

    expect(app().themeMode, ThemeMode.light);
    expect(prefs.getBool('dark_mode'), isFalse);
  });
}
