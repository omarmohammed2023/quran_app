class DailyReportModel {
  final String id; // رقم التقرير
  final String studentId; // رقم الطالب
  final String date; // تاريخ التقرير
  final String type; // نوع التسميع: "حفظ" أو "مراجعة"
  final String startSurahId; // رقم السورة التي يبدأ عندها التسميع
  final String startAyah; // رقم الآية التي يبدأ عندها التسميع
  final String endSurahId; // رقم السورة التي ينتهي عندها التسميع
  final String endAyah; // رقم الآية التي ينتهي عندها التسميع
  final String evaluation; // رقم الآية التي ينتهي عندها التسميع
  final String? notes; // ملاحظات إضافية

  // Constructor
  DailyReportModel({
    required this.id,
    required this.studentId,
    required this.date,
    required this.type,
    required this.startSurahId,
    required this.startAyah,
    required this.endSurahId,
    required this.endAyah,
    required this.evaluation,
    this.notes,
  });

  // دالة لإنشاء الكائن من JSON
  factory DailyReportModel.fromJson(Map<dynamic, dynamic> json) {
    return DailyReportModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      date: json['date']?.toString() ?? "",
      type: json['type']?.toString() ?? '',
      startSurahId: json['start_surah_id']?.toString() ?? '',
      startAyah: json['start_ayah']?.toString() ?? '',
      endSurahId: json['end_surah_id']?.toString() ?? '',
      endAyah: json['end_ayah']?.toString() ?? '',
      evaluation: json['evaluation']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'date': date,
      'type': type,
      'start_surah_id': startSurahId,
      'start_ayah': startAyah,
      'end_surah_id': endSurahId,
      'end_ayah': endAyah,
      'evaluation': evaluation,
      'notes': notes,
    };
  }
}
