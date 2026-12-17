# Aqaid-e-Ahle Sunnat

Flutter app for Aqaid-e-Ahle Sunnat: Quran, Hadith, Masail aur Dalail — ek jagah.

## What is in Phase 1

- Splash screen with mosque logo and app name.
- Light and dark theme (emerald green + gold).
- Home screen: hero, search bar, Aaj ki Ayat placeholder, section cards
  (Quran, Hadith, Masail, Bookmarks), Mashhoor Masail placeholder and settings tools.
- Bottom navigation with 5 tabs: Home, Quran, Hadith, Masail, Search.
- Floating AI button that opens the AI Assistant screen.
- Settings screen: font family, font size, font weight and dark mode.
  All settings are saved with `shared_preferences`.
- Placeholder screens for modules built in later phases:
  Quran, Hadith, Masail, Search, Bookmarks and AI Assistant.
- Custom fonts: Amiri (Arabic), Noto Nastaliq Urdu (Urdu), Poppins (Roman).

## What is in Phase 2

- AI Assistant chat UI (demo mode): text input, send button, suggested
  questions, typing indicator, demo replies and a clear-chat button.
- Replies are local demo text only. Real AI comes after launch.

## Run

```bash
flutter pub get
flutter run
```

## Check

```bash
flutter analyze
flutter test
```

## Project structure

```
lib/
  core/
    constants/   app text and font names
    router/      GoRouter routes
    theme/       colors and light/dark themes
  features/
    splash/      splash screen
    home/        app shell (bottom nav) and home screen
    settings/    settings model, provider and screen
    quran/       Quran placeholder
    hadith/      Hadith placeholder
    masail/      Masail placeholder
    search/      Search placeholder
    bookmarks/   Bookmarks placeholder
    ai/          AI Assistant placeholder
  widgets/       shared widgets (mosque logo, pattern, skyline, section card, AI button)
assets/
  fonts/         app fonts with their license files
```
