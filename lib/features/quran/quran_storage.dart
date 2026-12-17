import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../settings/settings_provider.dart';

/// Points to one ayah: surah number + ayah number inside that surah.
class AyahRef {
  const AyahRef(this.surahId, this.ayahId);

  final int surahId;
  final int ayahId;

  /// Stored form: `surahId:ayahId`.
  String get key => '$surahId:$ayahId';

  static AyahRef? tryParse(String value) {
    final parts = value.split(':');
    if (parts.length != 2) return null;
    final surah = int.tryParse(parts[0]);
    final ayah = int.tryParse(parts[1]);
    if (surah == null || ayah == null) return null;
    return AyahRef(surah, ayah);
  }

  @override
  bool operator ==(Object other) =>
      other is AyahRef && other.surahId == surahId && other.ayahId == ayahId;

  @override
  int get hashCode => Object.hash(surahId, ayahId);

  @override
  String toString() => key;
}

/// Saves Quran bookmarks and the last-read position in shared_preferences.
class QuranStorage {
  QuranStorage(this._prefs);

  final SharedPreferences _prefs;

  static const String bookmarksKey = 'quran_bookmarks';
  static const String lastSurahKey = 'quran_last_surah';
  static const String lastAyahKey = 'quran_last_ayah';

  List<AyahRef> getBookmarks() {
    final raw = _prefs.getStringList(bookmarksKey) ?? const [];
    final refs = <AyahRef>[];
    for (final value in raw) {
      final ref = AyahRef.tryParse(value);
      if (ref != null && !refs.contains(ref)) refs.add(ref);
    }
    return refs;
  }

  bool isBookmarked(AyahRef ref) => getBookmarks().contains(ref);

  /// Adds the bookmark if missing, removes it if present.
  /// Returns true when the ayah is bookmarked after the call.
  Future<bool> toggleBookmark(AyahRef ref) async {
    final refs = getBookmarks();
    final exists = refs.contains(ref);
    if (exists) {
      refs.remove(ref);
    } else {
      refs.add(ref);
    }
    await _prefs.setStringList(
      bookmarksKey,
      refs.map((r) => r.key).toList(growable: false),
    );
    return !exists;
  }

  Future<void> saveLastRead(AyahRef ref) async {
    await _prefs.setInt(lastSurahKey, ref.surahId);
    await _prefs.setInt(lastAyahKey, ref.ayahId);
  }

  AyahRef? getLastRead() {
    final surah = _prefs.getInt(lastSurahKey);
    final ayah = _prefs.getInt(lastAyahKey);
    if (surah == null || ayah == null) return null;
    return AyahRef(surah, ayah);
  }
}

final quranStorageProvider = Provider<QuranStorage>((ref) {
  return QuranStorage(ref.watch(sharedPreferencesProvider));
});
