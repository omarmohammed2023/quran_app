class PartModel {
  final int partId;
  final String startSurah;
  final int startAyah;
  final String endSurah;
  final int endAyah;
  final String writtenPart;

  PartModel({
    required this.partId,
    required this.startSurah,
    required this.startAyah,
    required this.endSurah,
    required this.endAyah,
    required this.writtenPart,
  });

  factory PartModel.fromJson(Map<String, dynamic> json) {
    return PartModel(
      partId: json['part_id'] ?? 0,
      startSurah: json['start_surah'] ?? '',
      startAyah: json['start_ayah'] ?? 0,
      endSurah: json['end_surah'] ?? '',
      endAyah: json['end_ayah'] ?? 0,
      writtenPart: json['written_part'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'part_id': partId,
      'start_surah': startSurah,
      'start_ayah': startAyah,
      'end_surah': endSurah,
      'end_ayah': endAyah,
      'written_part': writtenPart,
    };
  }
}
