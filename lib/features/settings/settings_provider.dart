import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_model.dart';

/// Overridden in main() with the real SharedPreferences instance.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider is not overridden');
});

/// Holds the saved settings and writes every change to shared_preferences.
class SettingsNotifier extends Notifier<AppSettings> {
  late SharedPreferences _prefs;

  @override
  AppSettings build() {
    _prefs = ref.watch(sharedPreferencesProvider);
    return AppSettings.fromPrefs(_prefs);
  }

  Future<void> setFontSize(double size) async {
    final value = size.clamp(
      AppSettings.minFontSize,
      AppSettings.maxFontSize,
    );
    state = state.copyWith(fontSize: value);
    await _prefs.setDouble(AppSettings.keyFontSize, value);
  }

  Future<void> setFont(ReadingFont font) async {
    state = state.copyWith(font: font);
    await _prefs.setString(AppSettings.keyFontFamily, font.key);
  }

  Future<void> setFontWeight(int weight) async {
    state = state.copyWith(fontWeight: weight);
    await _prefs.setInt(AppSettings.keyFontWeight, weight);
  }

  Future<void> setDarkMode(bool enabled) async {
    state = state.copyWith(darkMode: enabled);
    await _prefs.setBool(AppSettings.keyDarkMode, enabled);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);
