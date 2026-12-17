import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/surah.dart';

/// Reads the bundled Quran + Kanzul Iman dataset from assets.
/// Works offline. Data is loaded once and cached in memory.
class QuranRepository {
  QuranRepository({Future<String> Function(String key)? assetLoader})
      : _assetLoader = assetLoader ?? rootBundle.loadString;

  static const String assetPath = 'assets/data/quran-with-kanzul-iman.json';

  final Future<String> Function(String key) _assetLoader;
  List<Surah>? _cache;
  Future<List<Surah>>? _inFlight;

  /// All 114 surahs, with ayat.
  Future<List<Surah>> getAllSurahs() {
    final cached = _cache;
    if (cached != null) return Future.value(cached);
    return _inFlight ??= _load();
  }

  Future<List<Surah>> _load() async {
    try {
      final raw = await _assetLoader(assetPath);
      final decoded = jsonDecode(raw) as List<dynamic>;
      final surahs = decoded
          .map((e) => Surah.fromJson(e as Map<String, dynamic>))
          .toList(growable: false);
      _cache = surahs;
      return surahs;
    } finally {
      _inFlight = null;
    }
  }

  /// One surah by its number (1..114), or null if not found.
  Future<Surah?> getSurah(int id) async {
    final surahs = await getAllSurahs();
    for (final surah in surahs) {
      if (surah.id == id) return surah;
    }
    return null;
  }

  /// Search by Roman name, Arabic name or English meaning.
  /// Matching is case-insensitive for Roman text.
  Future<List<Surah>> searchSurah(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return const [];
    final lower = trimmed.toLowerCase();
    final surahs = await getAllSurahs();
    return surahs
        .where(
          (s) =>
              s.nameRoman.toLowerCase().contains(lower) ||
              s.nameArabic.contains(trimmed) ||
              s.meaningEnglish.toLowerCase().contains(lower),
        )
        .toList(growable: false);
  }
}

final quranRepositoryProvider = Provider<QuranRepository>((ref) {
  return QuranRepository();
});
