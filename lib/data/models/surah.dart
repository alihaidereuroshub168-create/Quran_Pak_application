import 'ayah.dart';

/// One surah of the Quran with its ayat.
class Surah {
  const Surah({
    required this.id,
    required this.nameArabic,
    required this.nameRoman,
    required this.meaningEnglish,
    required this.type,
    required this.totalVerses,
    required this.verses,
  });

  final int id;
  final String nameArabic;
  final String nameRoman;
  final String meaningEnglish;

  /// Raw value from the dataset: `meccan` or `medinan`.
  final String type;
  final int totalVerses;
  final List<Ayah> verses;

  bool get isMeccan => type == 'meccan';

  /// Urdu label used in the UI: Makki (meccan) or Madani (medinan).
  String get typeLabel => isMeccan ? 'Makki' : 'Madani';

  factory Surah.fromJson(Map<String, dynamic> json) {
    final rawVerses = json['verses'] as List<dynamic>? ?? const [];
    return Surah(
      id: json['id'] as int,
      nameArabic: json['name_arabic'] as String,
      nameRoman: json['name_roman'] as String,
      meaningEnglish: json['meaning_english'] as String,
      type: json['type'] as String,
      totalVerses: json['total_verses'] as int,
      verses: rawVerses
          .map((v) => Ayah.fromJson(v as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}
