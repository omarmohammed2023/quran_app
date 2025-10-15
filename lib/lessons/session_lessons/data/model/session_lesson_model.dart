class SessionLessonModel {
  final String id;
  final String sessionId;
  final String bookId;
  final String lessonDate;
  final String lessonTitle;
  final String content;
  final String notes;
  final String schoolId;

  SessionLessonModel({
    required this.id,
    required this.sessionId,
    required this.bookId,
    required this.lessonDate,
    required this.lessonTitle,
    required this.content,
    required this.notes,
    required this.schoolId,
  });

  factory SessionLessonModel.fromJson(Map<String, dynamic> json) {
    return SessionLessonModel(
      id: json['id'].toString(),
      sessionId: json['session_id'].toString(),
      bookId: json['book_id'].toString(),
      lessonDate: json['lesson_date'],
      lessonTitle: json['lesson_title'],
      content: json['content'],
      notes: json['notes'] ?? '',
      schoolId: json['school_id'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session_id': sessionId,
      'book_id': bookId,
      'lesson_date': lessonDate,
      'lesson_title': lessonTitle,
      'content': content,
      'notes': notes,
      'school_id': schoolId,
    };
  }
}
