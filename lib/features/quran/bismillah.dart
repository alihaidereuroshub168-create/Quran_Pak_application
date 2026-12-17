/// Bismillah presentation helpers.
/// The dataset has Bismillah joined to the first ayah of every surah
/// except Surah 9. These helpers only decide what to show; they never
/// change the loaded Arabic text.
const String bismillahArabic = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

/// Surah 1 has Bismillah as its first ayah, and Surah 9 has none.
/// Every other surah gets a separate Bismillah header.
bool showsBismillahHeader(int surahId) => surahId != 1 && surahId != 9;

/// Matches the joined Bismillah at the start of a first ayah.
/// The Surah 95 and 97 text has a shadda on the ba (`بِّسْمِ`).
final RegExp _bismillahPrefix = RegExp(
  r'^بِّ?سْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ\s*',
);

/// Arabic text for display. For surahs with a separate Bismillah header,
/// the joined Bismillah prefix is removed from the first ayah for display
/// only. The original data in the model stays unchanged.
String displayArabic(int surahId, String arabic) {
  if (!showsBismillahHeader(surahId)) return arabic;
  final match = _bismillahPrefix.firstMatch(arabic);
  if (match == null) return arabic;
  return arabic.substring(match.end);
}
