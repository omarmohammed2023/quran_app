class SurahModel {
  final int surahId; // رقم السورة
  final String name; // اسم السورة
  final int totalAyat; // عدد الآيات في السورة

  SurahModel({
    required this.surahId,
    required this.name,
    required this.totalAyat,
  });

  // دالة لإنشاء الكائن من JSON
  factory SurahModel.fromJson(Map<String, dynamic> json) {
    return SurahModel(
      surahId: json['surah_id'] ?? 0,
      name: json['name'] ?? '',
      totalAyat: json['total_ayat'] ?? 0,
    );
  }

  // دالة لتحويل الكائن إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'surah_id': surahId,
      'name': name,
      'total_ayat': totalAyat,
    };
  }
}
