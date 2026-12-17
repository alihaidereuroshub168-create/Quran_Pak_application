import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/surah.dart';
import '../../data/repositories/quran_repository.dart';
import 'quran_storage.dart';

/// Quran module: list of all 114 surahs in a 2-column grid.
/// Reads the offline bundled dataset and shows the last-read card.
class SurahListScreen extends ConsumerStatefulWidget {
  const SurahListScreen({super.key});

  @override
  ConsumerState<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends ConsumerState<SurahListScreen> {
  late Future<List<Surah>> _surahsFuture;
  AyahRef? _lastRead;

  @override
  void initState() {
    super.initState();
    _surahsFuture = ref.read(quranRepositoryProvider).getAllSurahs();
    _lastRead = ref.read(quranStorageProvider).getLastRead();
  }

  Future<void> _openSurah(Surah surah, {int? initialAyah}) async {
    await context.push('/quran/${surah.id}', extra: initialAyah);
    if (!mounted) return;
    setState(() {
      _lastRead = ref.read(quranStorageProvider).getLastRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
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
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Quran Pak', style: theme.textTheme.headlineLarge),
                    const SizedBox(height: 4),
                    Text(
                      '114 Surah • Kanzul Iman tarjuma',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: FutureBuilder<List<Surah>>(
                  future: _surahsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Quran data load nahi hua. Dobara koshish karein.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      );
                    }
                    final surahs = snapshot.data;
                    if (surahs == null) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accent,
                        ),
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_lastRead != null)
                          _buildLastReadCard(theme, isDark,
                              surahs: surahs, ref: _lastRead!),
                        Expanded(
                          child: GridView.builder(
                            key: const Key('surah-grid'),
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              childAspectRatio: 0.86,
                            ),
                            itemCount: surahs.length,
                            itemBuilder: (context, index) {
                              final surah = surahs[index];
                              return _SurahCard(
                                key: Key('surah-card-${surah.id}'),
                                surah: surah,
                                isDark: isDark,
                                onTap: () => _openSurah(surah),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLastReadCard(
    ThemeData theme,
    bool isDark, {
    required List<Surah> surahs,
    required AyahRef ref,
  }) {
    Surah? surah;
    for (final s in surahs) {
      if (s.id == ref.surahId) {
        surah = s;
        break;
      }
    }
    if (surah == null) return const SizedBox.shrink();

    final found = surah;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primaryMid,
                AppColors.primary,
                AppColors.primaryDark,
              ],
            ),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.accent, width: 1.4),
          ),
          child: InkWell(
            key: const Key('continue-reading'),
            onTap: () => _openSurah(found, initialAyah: ref.ayahId),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.bookmark_added_rounded,
                    color: AppColors.accentLight,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Aakhri padhi hui surah',
                          style: TextStyle(
                            fontFamily: AppStrings.fontRoman,
                            fontSize: 10.5,
                            letterSpacing: 0.4,
                            color: AppColors.accentLight,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${found.nameRoman} • Ayat ${ref.ayahId}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppStrings.fontRoman,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.accentLight,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahCard extends StatelessWidget {
  const _SurahCard({
    super.key,
    required this.surah,
    required this.isDark,
    required this.onTap,
  });

  final Surah surah;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final subColor = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Material(
      color: isDark ? AppColors.darkCard : AppColors.lightCard,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark
                ? AppColors.darkDivider
                : const Color(0xFFD8E8D2),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primary,
                        border: Border.all(
                          color: AppColors.accent,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '${surah.id}',
                        style: const TextStyle(
                          fontFamily: AppStrings.fontRoman,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onPrimary,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: 0.55),
                        ),
                      ),
                      child: Text(
                        surah.typeLabel,
                        style: const TextStyle(
                          fontFamily: AppStrings.fontRoman,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF8A6414),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        surah.nameArabic,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          fontFamily: AppStrings.fontArabic,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          height: 1.5,
                          color: isDark
                              ? AppColors.accentLight
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    surah.nameRoman,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppStrings.fontRoman,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    surah.meaningEnglish,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 10.5,
                      color: subColor,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      size: 13,
                      color: isDark ? AppColors.accentLight : AppColors.accent,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '${surah.totalVerses} Ayat',
                      style: TextStyle(
                        fontFamily: AppStrings.fontRoman,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: subColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
