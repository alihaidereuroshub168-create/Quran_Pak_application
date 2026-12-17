import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/ayah.dart';
import '../../data/models/surah.dart';
import '../../data/repositories/quran_repository.dart';
import '../settings/settings_provider.dart';
import 'bismillah.dart';
import 'quran_storage.dart';

/// Surah reader: every ayah in a card with Arabic (Amiri, RTL, big) on top
/// and Kanzul Iman Urdu tarjuma (Noto Nastaliq Urdu) below.
/// Font size from Settings applies here. Bookmarks and last-read position
/// are saved in shared_preferences.
class SurahReaderScreen extends ConsumerStatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.surahId,
    this.initialAyah,
  });

  final int surahId;
  final int? initialAyah;

  @override
  ConsumerState<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends ConsumerState<SurahReaderScreen> {
  final ScrollController _scrollController = ScrollController();
  final Map<int, GlobalKey> _ayahKeys = {};

  late final QuranRepository _repository;
  late final QuranStorage _storage;

  Surah? _surah;
  List<AyahRef> _bookmarks = const [];
  bool _loading = true;
  bool _error = false;
  int _currentAyah = 1;
  Timer? _saveDebounce;

  @override
  void initState() {
    super.initState();
    _repository = ref.read(quranRepositoryProvider);
    _storage = ref.read(quranStorageProvider);
    _scrollController.addListener(_onScroll);
    _load();
  }

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    final surah = _surah;
    if (surah != null) {
      _storage.saveLastRead(AyahRef(surah.id, _currentAyah));
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final surah = await _repository.getSurah(widget.surahId);
      if (!mounted) return;
      if (surah == null) {
        setState(() {
          _loading = false;
          _error = true;
        });
        return;
      }
      final requested = widget.initialAyah;
      final start = (requested != null &&
              requested >= 1 &&
              requested <= surah.verses.length)
          ? requested
          : 1;
      setState(() {
        _surah = surah;
        _bookmarks = _storage.getBookmarks();
        _currentAyah = start;
        _loading = false;
      });
      _storage.saveLastRead(AyahRef(surah.id, start));
      if (start > 1) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _jumpToAyah(start);
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  void _jumpToAyah(int ayahId) {
    final context = _ayahKeys[ayahId]?.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      alignment: 0.02,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _onScroll() {
    final surah = _surah;
    if (surah == null) return;
    int? visible;
    for (final ayah in surah.verses) {
      final context = _ayahKeys[ayah.id]?.currentContext;
      if (context == null) continue;
      final box = context.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      final bottom = top + box.size.height;
      if (bottom > 150) {
        visible = ayah.id;
        break;
      }
    }
    if (visible != null && visible != _currentAyah) {
      _currentAyah = visible;
      _saveDebounce?.cancel();
      _saveDebounce = Timer(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        _storage.saveLastRead(AyahRef(widget.surahId, _currentAyah));
      });
    }
  }

  Future<void> _toggleBookmark(int ayahId) async {
    final ref = AyahRef(widget.surahId, ayahId);
    await _storage.toggleBookmark(ref);
    if (!mounted) return;
    setState(() {
      _bookmarks = _storage.getBookmarks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final settings = ref.watch(settingsProvider);
    final surah = _surah;
    final fontFamilyArabic = settings.font.family;
    final fontFamilyUrdu = AppStrings.fontUrdu;
    final fontWeightArabic = settings.fontWeight;
    final fontWeightUrdu = settings.fontWeight;

    return Scaffold(
      appBar: AppBar(
        title: Text(surah == null ? 'Quran Pak' : surah.nameRoman),
      ),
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
        child: _loading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              )
            : _error || surah == null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Surah load nahi hui. Dobara koshish karein.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  )
                : SingleChildScrollView(
                    key: const Key('reader-scroll'),
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _SurahHeader(surah: surah),
                        if (showsBismillahHeader(surah.id)) ...[
                          const SizedBox(height: 14),
                          _BismillahHeader(
                            key: const Key('bismillah-header'),
                            fontSize: settings.fontSize + 6,
                            fontFamily: fontFamilyArabic,
                          ),
                        ],
                        const SizedBox(height: 14),
                        for (final ayah in surah.verses) ...[
                          KeyedSubtree(
                            key: _ayahKeys.putIfAbsent(
                              ayah.id,
                              () => GlobalKey(),
                            ),
                            child: _AyahCard(
                              key: Key('ayah-card-${ayah.id}'),
                              ayah: ayah,
                              surahId: surah.id,
                              isDark: isDark,
                              fontSize: settings.fontSize,
                              fontFamilyArabic: fontFamilyArabic,
                              fontFamilyUrdu: fontFamilyUrdu,
                              fontWeightArabic: fontWeightArabic,
                              fontWeightUrdu: fontWeightUrdu,
                              bookmarked: _bookmarks.contains(
                                AyahRef(surah.id, ayah.id),
                              ),
                              onBookmarkTap: () => _toggleBookmark(ayah.id),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                      ],
                    ),
        ),
      ),
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.surah});

  final Surah surah;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1A8A5F),
            AppColors.primary,
            AppColors.primaryDark,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent, width: 1.4),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.14),
              border: Border.all(color: AppColors.accent, width: 1.4),
            ),
            child: Text(
              '${surah.id}',
              style: const TextStyle(
                fontFamily: AppStrings.fontRoman,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.accentLight,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            surah.nameArabic,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: const TextStyle(
              fontFamily: AppStrings.fontArabic,
              fontSize: 32,
              fontWeight: FontWeight.w700,
              height: 1.5,
              color: AppColors.accentLight,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            surah.nameRoman,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppStrings.fontRoman,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            surah.meaningEnglish,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppStrings.fontRoman,
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.82),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _HeaderChip(label: surah.typeLabel),
              const SizedBox(width: 8),
              _HeaderChip(label: '${surah.totalVerses} Ayat'),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.accentLight.withValues(alpha: 0.7),
        ),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: AppStrings.fontRoman,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: AppColors.accentLight,
        ),
      ),
    );
  }
}

class _BismillahHeader extends StatelessWidget {
  const _BismillahHeader({super.key, required this.fontSize, this.fontFamily});

  final double fontSize;
  final String? fontFamily;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final family = fontFamily ?? AppStrings.fontArabic;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.accent.withValues(alpha: 0.65),
          width: 1.4,
        ),
      ),
      child: Text(
        bismillahArabic,
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: family,
          fontSize: fontSize,
          height: 2.0,
          color: isDark ? AppColors.accentLight : AppColors.primary,
        ),
      ),
    );
  }
}

class _AyahCard extends StatelessWidget {
  const _AyahCard({
    super.key,
    required this.ayah,
    required this.surahId,
    required this.isDark,
    required this.fontSize,
    required this.fontFamilyArabic,
    required this.fontFamilyUrdu,
    required this.fontWeightArabic,
    required this.fontWeightUrdu,
    required this.bookmarked,
    required this.onBookmarkTap,
  });

  final Ayah ayah;
  final int surahId;
  final bool isDark;
  final double fontSize;
  final String fontFamilyArabic;
  final String fontFamilyUrdu;
  final int fontWeightArabic;
  final int fontWeightUrdu;
  final bool bookmarked;
  final VoidCallback onBookmarkTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final divider = isDark ? AppColors.darkDivider : AppColors.lightDivider;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: divider),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.accent.withValues(alpha: 0.18),
                  border: Border.all(color: AppColors.accent, width: 1.3),
                ),
                child: Text(
                  '${ayah.id}',
                  style: TextStyle(
                    fontFamily: AppStrings.fontRoman,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isDark ? AppColors.accentLight : AppColors.primary,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                key: Key('bookmark-${ayah.id}'),
                tooltip: bookmarked
                    ? 'Bookmark hatayein'
                    : 'Ayat bookmark karein',
                visualDensity: VisualDensity.compact,
                onPressed: onBookmarkTap,
                icon: Icon(
                  bookmarked
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: bookmarked
                      ? AppColors.accent
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            displayArabic(surahId, ayah.arabic),
            key: Key('ayah-arabic-${ayah.id}'),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: fontFamilyArabic.isNotEmpty ? fontFamilyArabic : AppStrings.fontArabic,
              fontSize: fontSize + 6,
              fontWeight: FontWeight.w400,
              height: 2.0,
              color: isDark ? AppColors.accentLight : AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 10),
          Divider(color: divider, height: 1, thickness: 1),
          const SizedBox(height: 10),
          Text(
            ayah.kanzulImanUrdu,
            key: Key('ayah-urdu-${ayah.id}'),
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontFamily: fontFamilyUrdu.isNotEmpty ? fontFamilyUrdu : AppStrings.fontUrdu,
              fontSize: fontSize,
              fontWeight: FontWeight.w400,
              height: 2.2,
              color: isDark ? AppColors.darkTextPrimary : primaryText,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${AppStrings.appName} • ${ayah.id}',
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }
}
