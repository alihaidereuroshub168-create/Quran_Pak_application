import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import 'settings_model.dart';
import 'settings_provider.dart';

/// Font Settings + Dark Mode. Every change is saved to shared_preferences.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const List<int> _weights = [400, 500, 600, 700];

  static String _weightLabel(int weight) {
    switch (weight) {
      case 500:
        return 'Medium';
      case 600:
        return 'SemiBold';
      case 700:
        return 'Bold';
      default:
        return 'Regular';
    }
  }

  static String _previewText(ReadingFont font) {
    switch (font) {
      case ReadingFont.amiri:
        return 'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';
      case ReadingFont.nastaliq:
        return 'عقائد اہل سنت والجماعت';
      case ReadingFont.poppins:
        return 'Har masla, ek jagah, mukammal dalail ke sath.';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    final isRtl = settings.font != ReadingFont.poppins;
    final previewFont = FontWeight.values.firstWhere(
      (w) => w.value == settings.fontWeight,
      orElse: () => FontWeight.w400,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark
                ? const [
                    AppColors.darkBackgroundStart,
                    AppColors.darkBackgroundEnd,
                  ]
                : const [
                    AppColors.lightBackgroundStart,
                    AppColors.lightBackgroundEnd,
                  ],
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // ---------- Live preview ----------
            Text(
              'Font Settings',
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Live Preview', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 96),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.07),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _previewText(settings.font),
                        textAlign: TextAlign.center,
                        textDirection:
                            isRtl ? TextDirection.rtl : TextDirection.ltr,
                        style: TextStyle(
                          fontFamily: settings.font.family,
                          fontSize: settings.fontSize,
                          fontWeight: previewFont,
                          height: settings.font == ReadingFont.nastaliq
                              ? 2.1
                              : settings.font == ReadingFont.amiri
                                  ? 1.9
                                  : 1.5,
                          color: theme.textTheme.bodyLarge?.color,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Font options ----------
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Font family
                    Text('Font Family', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final font in ReadingFont.values)
                          ChoiceChip(
                            label: Text(font.label),
                            selected: settings.font == font,
                            onSelected: (_) => notifier.setFont(font),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${settings.font.label} — ${settings.font.subtitle}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Font size
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Font Size',
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          '${settings.fontSize.round()} pt',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: settings.fontSize,
                      min: AppSettings.minFontSize,
                      max: AppSettings.maxFontSize,
                      divisions:
                          (AppSettings.maxFontSize - AppSettings.minFontSize)
                              .round(),
                      label: '${settings.fontSize.round()} pt',
                      onChanged: (value) => notifier.setFontSize(value),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Chhota', style: theme.textTheme.bodyMedium),
                        Text('Bara', style: theme.textTheme.bodyMedium),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 12),

                    // Font weight
                    Text('Font Weight', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final weight in _weights)
                          ChoiceChip(
                            label: Text(_weightLabel(weight)),
                            selected: settings.fontWeight == weight,
                            onSelected: (_) => notifier.setFontWeight(weight),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ---------- Dark mode ----------
            Card(
              child: SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 4,
                ),
                secondary: Icon(
                  settings.darkMode
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text('Dark Mode', style: theme.textTheme.titleMedium),
                subtitle: Text(
                  'Dark theme on ya off karein',
                  style: theme.textTheme.bodyMedium,
                ),
                value: settings.darkMode,
                onChanged: (value) => notifier.setDarkMode(value),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Ye settings aap ke phone me save rehti hain aur app band karne ke baad bhi yaad rehti hain.',
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
