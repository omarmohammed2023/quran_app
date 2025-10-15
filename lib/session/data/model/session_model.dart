class SessionModel {
  final String sessionId;
  final String sessionName;
  final String sessionDataCreate;
  final String sessionLocation;
  final String sessionDataStudy;
  final String sessionType;
  final String sessionTypeCat;
  final String? sessionNote;
  final String schoolID;

  SessionModel({
    required this.sessionId,
    required this.sessionName,
    required this.sessionDataCreate,
    required this.sessionLocation,
    required this.sessionDataStudy,
    required this.sessionType,
    required this.sessionTypeCat,
    this.sessionNote,
    required this.schoolID,
  });

  factory SessionModel.fromJson(Map<dynamic, dynamic> json) {
    return SessionModel(
      sessionId: json['session_id']?.toString() ?? '',
      sessionName: json['session_name']?.toString() ?? '',
      sessionDataCreate: json['session_data_create']?.toString() ?? '',
      sessionLocation: json['session_location']?.toString() ?? '',
      sessionDataStudy: json['session_data_study']?.toString() ?? '',
      sessionType: json['session_type']?.toString() ?? '',
      sessionTypeCat: json['session_type_cat']?.toString() ?? '',
      sessionNote: json['session_note']?.toString(),
      schoolID: json['school_id']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'session_id': sessionId,
      'session_name': sessionName,
      'session_data_create': sessionDataCreate,
      'session_location': sessionLocation,
      'session_data_study': sessionDataStudy,
      'session_type': sessionType,
      'session_type_cat': sessionTypeCat,
      'session_note': sessionNote,
      'school_id': schoolID,
    };
  }
}
