class DataStudentModel {
  final String studentId;
  final String studentName;
  final String dateOfBirth;
  final String studentAlgans;
  final String classId;
  final String studentImage;
  final bool isActive;
  final bool isGenitive;
  final String schoolName;
  final String parentId;
  final String typeOfRelation;
  final String schoolId;
  final String parentName;
  final String work;
  final String addressWork;
  final String addressHome;
  final String tel;
  final String tel2;
  final String dateAdded;
  final String sessionName;
  final String sessionId;

  // Constructor
  DataStudentModel({
    required this.studentId,
    required this.studentName,
    required this.dateOfBirth,
    required this.studentAlgans,
    required this.classId,
    required this.studentImage,
    required this.isActive,
    required this.isGenitive,
    required this.schoolName,
    required this.parentId,
    required this.typeOfRelation,
    required this.schoolId,
    required this.parentName,
    required this.work,
    required this.addressWork,
    required this.addressHome,
    required this.tel,
    required this.tel2,
    required this.dateAdded,
    required this.sessionName,
    required this.sessionId,
  });

  // Factory to parse JSON
  factory DataStudentModel.fromJson(Map<String, dynamic> json) {
    return DataStudentModel(
      studentId: json['student_id'].toString(),
      studentName: json['student_name'],
      dateOfBirth: json['Date_Of_Birth'],
      studentAlgans: json['student_algans'].toString(),
      classId: json['class_id'].toString(),
      studentImage: json['student_image'],
      isActive: json['is_active'] == 1 ? true : false,
      isGenitive: json['is_genitive'] == 1 ? true : false,
      schoolName: json['school_name'],
      parentId: json['PARENT_ID'].toString(),
      typeOfRelation: json['Type_of_relation'].toString(),
      schoolId: json['school_id'].toString(),
      parentName: json['PARENT_NAME'],
      work: json['WORK'],
      addressWork: json['ADDRESS_WORK'],
      addressHome: json['ADDRESS_HOME'],
      tel: json['TEL'].toString(),
      tel2: json['TEL2'].toString(),
      dateAdded: json['date_added'],
      sessionName: json['session_name'],
      sessionId: json['session_id'].toString(),
    );
  }

  // Convert to JSON (optional)
  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'student_name': studentName,
      'Date_Of_Birth': dateOfBirth,
      'student_algans': studentAlgans,
      'class_id': classId,
      'student_image': studentImage,
      'is_active': isActive ? "1" : "0",
      'is_genitive': isGenitive ? "1" : "0",
      'school_name': schoolName,
      'PARENT_ID': parentId,
      'Type_of_relation': typeOfRelation,
      'school_id': schoolId,
      'PARENT_NAME': parentName,
      'WORK': work,
      'ADDRESS_WORK': addressWork,
      'ADDRESS_HOME': addressHome,
      'TEL': tel,
      'TEL2': tel2,
      'date_added': dateAdded,
      'session_name': sessionName,
      'session_id': sessionId,
    };
  }
}
