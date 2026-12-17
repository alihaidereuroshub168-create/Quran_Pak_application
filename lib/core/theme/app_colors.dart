import 'package:material_ui/material_ui.dart';

/// Design tokens from Prototype v18 (TRD section 3).
/// Theme: emerald green + gold, light green-cream background.
class AppColors {
  AppColors._();

  // Brand colors
  static const Color primary = Color(0xFF0E5C3F); // Sabz (emerald green)
  static const Color primaryMid = Color(0xFF14754F);
  static const Color primaryDark = Color(0xFF083D29);
  static const Color primaryDeep = Color(0xFF06281C); // dark mode background
  static const Color deepGreen = Color(0xFF052E1F);
  static const Color accent = Color(0xFFC9A227); // Sunehra (gold)
  static const Color accentLight = Color(0xFFF0D47E);

  // Light theme
  static const Color lightBackgroundStart = Color(0xFFF8FCF5);
  static const Color lightBackgroundEnd = Color(0xFFEDF6E8);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF143326);
  static const Color lightTextSecondary = Color(0xFF557066);
  static const Color lightDivider = Color(0xFFDCE9DD);

  // Dark theme
  static const Color darkBackgroundStart = Color(0xFF06281C);
  static const Color darkBackgroundEnd = Color(0xFF083D29);
  static const Color darkCard = Color(0xFF0C3527);
  static const Color darkTextPrimary = Color(0xFFF4F1E4);
  static const Color darkTextSecondary = Color(0xFFB7C9BC);
  static const Color darkDivider = Color(0xFF1B4A38);

  // Shared
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onAccent = Color(0xFF06281C);
}
