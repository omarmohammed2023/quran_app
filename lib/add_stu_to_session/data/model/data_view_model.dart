class ViewStudentSessionModel {
  final String studentId;
  final String studentName;
  final String dateAdded;
  final String sessionName;
  final String sessionId;
  final String teacherName;

  // Constructor
  ViewStudentSessionModel({
    required this.studentId,
    required this.studentName,
    required this.dateAdded,
    required this.sessionName,
    required this.sessionId,
    required this.teacherName,
  });

  // Factory method to create an instance from a JSON map
  factory ViewStudentSessionModel.fromJson(Map<String, dynamic> json) {
    return ViewStudentSessionModel(
      studentId: json['student_id'].toString(),
      studentName: json['student_name'] ?? '',
      dateAdded: json['date_added'] ?? '',
      sessionName: json['session_name'] ?? '',
      sessionId: json['session_id'].toString(),
      teacherName: json['teacher_name'] ?? '',
    );
  }

  // Method to convert an instance to a JSON map
  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'student_name': studentName,
      'date_added': dateAdded,
      'session_name': sessionName,
      'session_id': sessionId,
      'teacher_name': teacherName,
    };
  }
}
