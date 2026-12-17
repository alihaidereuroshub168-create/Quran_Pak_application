import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aqaid_e_ahle_sunnat/core/constants/app_strings.dart';
import 'package:aqaid_e_ahle_sunnat/core/theme/app_theme.dart';
import 'package:aqaid_e_ahle_sunnat/features/home/home_screen.dart';
import 'package:aqaid_e_ahle_sunnat/features/settings/settings_provider.dart';

void main() {
  testWidgets('Home screen shows app name, sections and Aaj ki Ayat card',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );

    expect(find.text(AppStrings.appName), findsOneWidget);
    expect(find.text(AppStrings.appNameUrdu), findsOneWidget);
    expect(find.text('Aaj ki Ayat'), findsOneWidget);
    expect(find.text('Quran Pak'), findsOneWidget);
    expect(find.text('Hadith Books'), findsOneWidget);
    expect(find.text('Aqaid / Masail'), findsOneWidget);
    expect(find.text('Bookmarks'), findsOneWidget);

    // Removed from Home to keep it short.
    expect(find.text('Mashhoor Masail'), findsNothing);
    expect(find.text('Settings'), findsNothing);
    expect(find.textContaining('Masla search karo'), findsNothing);
  });
}
