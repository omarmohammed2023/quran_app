class ReportModel {
  final String sessionId;
  final String studentId;
  final String studentName; // اسم الطالب
  final String type;
  final String typeName; // اسم نوع التقرير
  final String startSurahId;
  final String startSurahName; // اسم السورة (من)
  final String endSurahId;
  final String endSurahName; // اسم السورة (إلى)
  final String startAyah;
  final String endAyah;
  final String evaluation; // تقييم الجلسة
  final String? notes;
  final String? memorizationAmount;

  ReportModel({
    required this.sessionId,
    required this.studentId,
    required this.studentName,
    required this.type,
    required this.typeName,
    required this.startSurahId,
    required this.startSurahName,
    required this.endSurahId,
    required this.endSurahName,
    required this.startAyah,
    required this.endAyah,
    required this.evaluation,
    this.notes,
    this.memorizationAmount,
  });

  // دالة لتحليل JSON إلى كائن ReportModel
  factory ReportModel.fromJson(Map<dynamic, dynamic> json) {
    return ReportModel(
      sessionId: json['session_id'] ?? '',
      studentId: json['student_id'] ?? '',
      studentName: json['student_name'] ?? '',
      type: json['type'] ?? '',
      typeName: json['type_name'] ?? '',
      startSurahId: json['start_surah_id'] ?? '',
      startSurahName: json['start_surah_name'] ?? '',
      endSurahId: json['end_surah_id'] ?? '',
      endSurahName: json['end_surah_name'] ?? '',
      startAyah: json['start_ayah'] ?? '',
      endAyah: json['end_ayah'] ?? '',
      evaluation: json['evaluation'] ?? '',
      notes: json['notes'],
      memorizationAmount: json['memorizationAmount'],
    );
  }

  // دالة لتحويل كائن ReportModel إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'student_id': studentId,
      'student_name': studentName,
      'type': type,
      'type_name': typeName,
      'start_surah_id': startSurahId,
      'start_surah_name': startSurahName,
      'end_surah_id': endSurahId,
      'end_surah_name': endSurahName,
      'start_ayah': startAyah,
      'end_ayah': endAyah,
      'evaluation': evaluation,
      'notes': notes,
      'memorizationAmount': memorizationAmount,
    };
  }
}
