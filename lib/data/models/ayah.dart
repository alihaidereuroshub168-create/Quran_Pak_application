/// One ayah of the Quran with its Kanzul Iman Urdu translation.
/// Text values are kept exactly as they come from the dataset.
class Ayah {
  const Ayah({
    required this.id,
    required this.arabic,
    required this.kanzulImanUrdu,
  });

  final int id;
  final String arabic;
  final String kanzulImanUrdu;

  factory Ayah.fromJson(Map<String, dynamic> json) {
    return Ayah(
      id: json['id'] as int,
      arabic: json['arabic'] as String,
      kanzulImanUrdu: json['kanzul_iman_urdu'] as String,
    );
  }
}
