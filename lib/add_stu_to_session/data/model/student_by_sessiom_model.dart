class StudentBySession {
  final String studentId;
  final String studentName;

  StudentBySession({
    required this.studentId,
    required this.studentName,
  });

  factory StudentBySession.fromJson(Map<String, dynamic> json) {
    return StudentBySession(
        studentId: json['student_id'].toString(),
        studentName: json['student_name']);
  }
}
