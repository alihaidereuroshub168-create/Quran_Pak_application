import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aqaid_e_ahle_sunnat/core/theme/app_theme.dart';
import 'package:aqaid_e_ahle_sunnat/features/settings/settings_model.dart';
import 'package:aqaid_e_ahle_sunnat/features/settings/settings_provider.dart';
import 'package:aqaid_e_ahle_sunnat/features/settings/settings_screen.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpSettings(
  WidgetTester tester,
  SharedPreferences prefs,
) async {
  tester.view.physicalSize = const Size(800, 1800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const SettingsScreen(),
      ),
    ),
  );
}

void main() {
  group('AppSettings', () {
    test('uses defaults when nothing is saved', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settings = AppSettings.fromPrefs(prefs);

      expect(settings.fontSize, AppSettings.defaultFontSize);
      expect(settings.font, ReadingFont.poppins);
      expect(settings.fontWeight, 400);
      expect(settings.darkMode, isFalse);
    });

    test('reads saved values and clamps font size', () async {
      SharedPreferences.setMockInitialValues({
        'font_size': 99.0,
        'font_family': 'nastaliq',
        'font_weight': 600,
        'dark_mode': true,
      });
      final prefs = await SharedPreferences.getInstance();
      final settings = AppSettings.fromPrefs(prefs);

      expect(settings.fontSize, AppSettings.maxFontSize);
      expect(settings.font, ReadingFont.nastaliq);
      expect(settings.fontWeight, 600);
      expect(settings.darkMode, isTrue);
    });
  });

  testWidgets('Settings screen shows saved values', (tester) async {
    SharedPreferences.setMockInitialValues({
      'font_size': 28.0,
      'font_family': 'nastaliq',
      'font_weight': 600,
      'dark_mode': true,
    });
    final prefs = await SharedPreferences.getInstance();

    await _pumpSettings(tester, prefs);

    expect(find.text('28 pt'), findsWidgets);
    expect(find.text('Nastaliq — Urdu'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
  });

  testWidgets('Settings screen saves font family, weight and dark mode',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await _pumpSettings(tester, prefs);

    await tester.tap(find.text('Amiri'));
    await tester.pump();
    expect(prefs.getString('font_family'), 'amiri');
    expect(find.text('Amiri — Arabic'), findsOneWidget);

    await tester.tap(find.text('Bold'));
    await tester.pump();
    expect(prefs.getInt('font_weight'), 700);

    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(prefs.getBool('dark_mode'), isTrue);
  });
}
