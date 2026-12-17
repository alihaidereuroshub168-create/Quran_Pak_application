import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_strings.dart';

/// Font choices for reading text (Font Settings).
enum ReadingFont {
  poppins('poppins', 'Poppins', 'Roman / English', AppStrings.fontRoman),
  amiri('amiri', 'Amiri', 'Arabic', AppStrings.fontArabic),
  nastaliq('nastaliq', 'Nastaliq', 'Urdu', AppStrings.fontUrdu);

  const ReadingFont(this.key, this.label, this.subtitle, this.family);

  final String key;
  final String label;
  final String subtitle;
  final String family;

  static ReadingFont fromKey(String? key) {
    for (final value in ReadingFont.values) {
      if (value.key == key) return value;
    }
    return ReadingFont.poppins;
  }
}

/// User preferences saved in shared_preferences.
class AppSettings {
  const AppSettings({
    this.fontSize = defaultFontSize,
    this.font = ReadingFont.poppins,
    this.fontWeight = 400,
    this.darkMode = false,
  });

  static const double minFontSize = 16;
  static const double maxFontSize = 32;
  static const double defaultFontSize = 20;

  static const String keyFontSize = 'font_size';
  static const String keyFontFamily = 'font_family';
  static const String keyFontWeight = 'font_weight';
  static const String keyDarkMode = 'dark_mode';

  final double fontSize;
  final ReadingFont font;
  final int fontWeight;
  final bool darkMode;

  AppSettings copyWith({
    double? fontSize,
    ReadingFont? font,
    int? fontWeight,
    bool? darkMode,
  }) {
    return AppSettings(
      fontSize: fontSize ?? this.fontSize,
      font: font ?? this.font,
      fontWeight: fontWeight ?? this.fontWeight,
      darkMode: darkMode ?? this.darkMode,
    );
  }

  factory AppSettings.fromPrefs(SharedPreferences prefs) {
    final rawSize = prefs.getDouble(keyFontSize) ?? defaultFontSize;
    return AppSettings(
      fontSize: rawSize.clamp(minFontSize, maxFontSize).toDouble(),
      font: ReadingFont.fromKey(prefs.getString(keyFontFamily)),
      fontWeight: prefs.getInt(keyFontWeight) ?? 400,
      darkMode: prefs.getBool(keyDarkMode) ?? false,
    );
  }
}
