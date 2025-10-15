class SubjectBookModel {
  final String id;
  final String subjectId;
  final String title;
  final String author;
  final String level;
  final String notes;

  SubjectBookModel({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.author,
    required this.level,
    required this.notes,
  });

  factory SubjectBookModel.fromJson(Map<String, dynamic> json) {
    return SubjectBookModel(
      id: json['id'].toString(),
      subjectId: json['subject_id'].toString(),
      title: json['title'],
      author: json['author'],
      level: json['level'],
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'subject_id': subjectId,
      'title': title,
      'author': author,
      'level': level,
      'notes': notes,
    };
  }
}
