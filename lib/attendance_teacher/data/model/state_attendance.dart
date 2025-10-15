class StateAttendanceModel {
  final String id; // رقم الحضور
  final String state; // رقم الطالب

  StateAttendanceModel({
    required this.id,
    required this.state,
  });

  factory StateAttendanceModel.fromJson(Map<String, dynamic> json) {
    return StateAttendanceModel(
      id: json['id'] ?? '',
      state: json['state'] ?? '', // حالة الحضور
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'state': state,
    };
  }
}
