class SessionTeacherModel {
  final String sessionTeacherId;
  final String sessionId;
  final String teacherId;
  final String schoolId;
  final String dateAdded;

  SessionTeacherModel({
    required this.sessionTeacherId,
    required this.sessionId,
    required this.teacherId,
    required this.schoolId,
    required this.dateAdded,
  });

  factory SessionTeacherModel.fromJson(Map<String, dynamic> json) {
    return SessionTeacherModel(
        sessionTeacherId: json['id'].toString(),
        sessionId: json['session_id'].toString(),
        teacherId: json['teacher_id'].toString(),
        schoolId: json['school_id'].toString(),
        dateAdded: json['date_added'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {
      'id': sessionTeacherId,
      'session_id': sessionId,
      'teacher_id': teacherId,
      'school_id': schoolId,
      'date_added': dateAdded,
    };
  }
}
