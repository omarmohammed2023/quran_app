class StudentSessionModel {
  final String id;
  final String studentId;
  final String sessionId;
  final String dateAdded;
  final String schoolId;
  final String notes;

  StudentSessionModel({
    required this.id,
    required this.studentId,
    required this.sessionId,
    required this.dateAdded,
    required this.schoolId,
    required this.notes,
  });

  factory StudentSessionModel.fromJson(Map<String, dynamic> json) {
    return StudentSessionModel(
      id: json['id'].toString(),
      studentId: json['student_id'].toString(),
      sessionId: json['session_id'].toString(),
      dateAdded: json['date_added'] ?? '',
      schoolId: json['school_id'].toString(),
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'session_id': sessionId,
      'date_added': dateAdded,
      'school_id': schoolId,
      'notes': notes,
    };
  }
}
