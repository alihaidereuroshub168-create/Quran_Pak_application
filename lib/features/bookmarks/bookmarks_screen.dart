import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/ayah.dart';
import '../../data/models/surah.dart';
import '../../data/repositories/quran_repository.dart';
import '../quran/bismillah.dart';
import '../quran/quran_storage.dart';

/// Bookmarks screen: shows saved Quran ayat.
/// Tapping a saved ayah opens the reader at that ayah.
class BookmarksScreen extends ConsumerStatefulWidget {
  const BookmarksScreen({super.key});

  @override
  ConsumerState<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarkEntry {
  const _BookmarkEntry({
    required this.surah,
    required this.ayah,
  });

  final Surah surah;
  final Ayah ayah;
}

class _BookmarksScreenState extends ConsumerState<BookmarksScreen> {
  late Future<List<_BookmarkEntry>> _entriesFuture;

  @override
  void initState() {
    super.initState();
    _entriesFuture = _loadEntries();
  }

  Future<List<_BookmarkEntry>> _loadEntries() async {
    final storage = ref.read(quranStorageProvider);
    final refs = storage.getBookmarks();
    if (refs.isEmpty) return const [];
    final repository = ref.read(quranRepositoryProvider);
    final surahs = await repository.getAllSurahs();
    final entries = <_BookmarkEntry>[];
    for (final bookmark in refs) {
      Surah? surah;
      for (final s in surahs) {
        if (s.id == bookmark.surahId) {
          surah = s;
          break;
        }
      }
      if (surah == null) continue;
      Ayah? ayah;
      for (final a in surah.verses) {
        if (a.id == bookmark.ayahId) {
          ayah = a;
          break;
        }
      }
      if (ayah == null) continue;
      entries.add(_BookmarkEntry(surah: surah, ayah: ayah));
    }
    return entries;
  }

  void _reload() {
    setState(() {
      _entriesFuture = _loadEntries();
    });
  }

  Future<void> _openEntry(_BookmarkEntry entry) async {
    await context.push('/quran/${entry.surah.id}', extra: entry.ayah.id);
    if (!mounted) return;
    _reload();
  }

  Future<void> _removeBookmark(_BookmarkEntry entry) async {
    await ref
        .read(quranStorageProvider)
        .toggleBookmark(AyahRef(entry.surah.id, entry.ayah.id));
    if (!mounted) return;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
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
        child: FutureBuilder<List<_BookmarkEntry>>(
          future: _entriesFuture,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Bookmarks load nahi hue. Dobara koshish karein.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              );
            }
            final entries = snapshot.data;
            if (entries == null) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              );
            }
            if (entries.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bookmark_border_rounded,
                        size: 56,
                        color: isDark
                            ? AppColors.accentLight
                            : AppColors.accent,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Abhi koi ayat bookmark nahi',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Quran padhte waqt ayat par bookmark icon dabayein.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: entries.length,
              separatorBuilder: (__, ___) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final entry = entries[index];
                final divider =
                    isDark ? AppColors.darkDivider : AppColors.lightDivider;
                return Container(
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkCard : AppColors.lightCard,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: divider),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _openEntry(entry),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 8, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${entry.surah.nameRoman} • Ayat ${entry.ayah.id}',
                                  style: TextStyle(
                                    fontFamily: AppStrings.fontRoman,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: isDark
                                        ? AppColors.accentLight
                                        : AppColors.primary,
                                  ),
                                ),
                              ),
                              IconButton(
                                key: Key(
                                  'remove-bookmark-${entry.surah.id}-${entry.ayah.id}',
                                ),
                                tooltip: 'Bookmark hatayein',
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _removeBookmark(entry),
                                icon: const Icon(
                                  Icons.bookmark_rounded,
                                  color: AppColors.accent,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            displayArabic(
                              entry.surah.id,
                              entry.ayah.arabic,
                            ),
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppStrings.fontArabic,
                              fontSize: 22,
                              height: 1.9,
                              color: isDark
                                  ? AppColors.accentLight
                                  : AppColors.primaryDark,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            entry.ayah.kanzulImanUrdu,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.right,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppStrings.fontUrdu,
                              fontSize: 16,
                              height: 2.1,
                              color: isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
