class TeacherAttendanceModel {
  final String id; // رقم الحضور
  final String teacherId; // رقم المدرس
  final String state; // حالة الحضور (حاضر، غائب، متأخر)
  final String dateDay; // تاريخ الحضور
  final String schoolId; // رقم المدرسة
  final String notes; // ملاحظات

  TeacherAttendanceModel({
    required this.id,
    required this.teacherId,
    required this.state,
    required this.dateDay,
    required this.schoolId,
    required this.notes,
  });

  factory TeacherAttendanceModel.fromJson(Map<dynamic, dynamic> json) {
    return TeacherAttendanceModel(
      id: json['id']?.toString() ?? '',
      teacherId: json['teacher_id']?.toString() ?? '',
      state: json['state']?.toString() ?? '', // حالة الحضور
      dateDay: json['date_day']?.toString() ?? '', // تاريخ الحضور
      schoolId: json['school_id']?.toString() ?? '', // رقم المدرسة
      notes: json['notes'] ?? '', // ملاحظات
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'state': state, // حالة الحضور
      'date_day': dateDay, // تاريخ الحضور
      'school_id': schoolId, // رقم المدرسة
      'notes': notes, // ملاحظات
    };
  }
}
