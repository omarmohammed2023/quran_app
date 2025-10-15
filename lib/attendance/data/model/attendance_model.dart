class AttendanceModel {
  final String id; // رقم الحضور
  final String studentId; // رقم الطالب
  final String state; // حالة الحضور (حاضر، غائب، متأخر)
  final String dateDay; // تاريخ الحضور
  final String schoolId; // رقم المدرسة
  final String sessionId; // رقم المدرسة
  final String notes; // ملاحظات

  AttendanceModel({
    required this.id,
    required this.studentId,
    required this.state,
    required this.dateDay,
    required this.schoolId,
    required this.sessionId,
    required this.notes,
  });

  factory AttendanceModel.fromJson(Map<dynamic, dynamic> json) {
    return AttendanceModel(
      id: json['id']?.toString() ?? '',
      studentId: json['student_id']?.toString() ?? '',
      state: json['state']?.toString() ?? '', // حالة الحضور
      dateDay: json['date_day']?.toString() ?? '', // تاريخ الحضور
      schoolId: json['school_id']?.toString() ?? '', // رقم المدرسة
      sessionId: json['session_id']?.toString() ?? '', // رقم المدرسة
      notes: json['notes'] ?? '', // ملاحظات
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'state': state, // حالة الحضور
      'date_day': dateDay, // تاريخ الحضور
      'school_id': schoolId, // رقم المدرسة
      'session_id': sessionId, // رقم المدرسة
      'notes': notes, // ملاحظات
    };
  }
}
