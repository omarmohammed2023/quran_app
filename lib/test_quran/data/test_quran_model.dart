class QuranAyah {
  final int surahNumber;
  final String surahName;
  final int ayahNumber;
  final String ayahText;
  final int pageNumber;
  final bool isMemorized;

  QuranAyah({
    required this.surahNumber,
    required this.surahName,
    required this.ayahNumber,
    required this.ayahText,
    required this.pageNumber,
    this.isMemorized = false,
  });

  factory QuranAyah.fromJson(Map<String, dynamic> json) {
    return QuranAyah(
      surahNumber: json['surah_number'],
      surahName: json['surah_name'],
      ayahNumber: json['ayah_number'],
      ayahText: json['ayah_text'],
      pageNumber: json['page_number'],
      isMemorized: json['is_memorized'] ?? false,
    );
  }
}
