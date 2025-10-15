class MonthlyReportModel {
  final String? studentId;
  final String? studentName;
  final String? reportType; // 1 = حفظ، 2 = مراجعة
  final String? startSurahId;
  final String? startAyah;
  final String? endSurahId;
  final String? endAyah;
  final String? reviewStartSurahId;
  final String? reviewStartAyah;
  final String? reviewEndSurahId;
  final String? reviewEndAyah;

  // Constructor
  MonthlyReportModel({
    this.studentId,
    this.studentName,
    this.reportType,
    this.startSurahId,
    this.startAyah,
    this.endSurahId,
    this.endAyah,
    this.reviewStartSurahId,
    this.reviewStartAyah,
    this.reviewEndSurahId,
    this.reviewEndAyah,
  });

  // Factory for creating model from JSON (Map)
  factory MonthlyReportModel.fromJson(Map<String, dynamic> json) {
    return MonthlyReportModel(
        studentId: json['student_id']?.toString(),
        studentName: json['student_name']?.toString(),
        reportType: json['type']?.toString(),
        startSurahId: json['start_surah_id']?.toString(),
        startAyah: json['start_ayah'].toString(),
        endSurahId: json['end_surah_id']?.toString(),
        endAyah: json['end_ayah'].toString(),
        reviewStartSurahId: json['review_start_surah_id']?.toString(),
        reviewStartAyah: json['review_start_ayah'].toString(),
        reviewEndSurahId: json['review_end_surah_id']?.toString(),
        reviewEndAyah: json['review_end_ayah'].toString());
  }

  // Method to convert model to JSON
  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'student_name': studentName,
      'type': reportType,
      'start_surah_id': startSurahId,
      'start_ayah': startAyah,
      'end_surah_id': endSurahId,
      'end_ayah': endAyah,
      'review_start_surah_id': reviewStartSurahId,
      'review_start_ayah': reviewStartAyah,
      'review_end_surah_id': reviewEndSurahId,
      'review_end_ayah': reviewEndAyah,
    };
  }
}
