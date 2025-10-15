//
class Student2Model {
  final String studentId;
  final String studentName;

  Student2Model({
    required this.studentId,
    required this.studentName,
  });

  factory Student2Model.fromJson(Map<String, dynamic> json) {
    return Student2Model(
        studentId: json['student_id'], studentName: json['student_name']);
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'student_name': studentName,
    };
  }
}

class StudentModel {
  final String studentId;
  final String studentName;
  final String dateOfBirth;
  final String gender; // يمكن تعديل هذا ليكون نوع بيانات أفضل، مثل enum
  final String classId;
  String? studentImage; // قد تكون هذه القيمة غير موجودة
  final String isActive;
  final String isGenitive;

  final String parentId; // معرف ولي الأمر
  final String typeOfRelation;
  final String schoolId;
  final String schoolName;

  StudentModel({
    required this.studentId,
    required this.studentName,
    required this.dateOfBirth,
    required this.gender,
    required this.classId,
    this.studentImage, // لا نحتاج `required` هنا لأن هذه القيمة اختيارية
    required this.isActive,
    required this.isGenitive,
    required this.schoolName,
    required this.parentId,
    required this.typeOfRelation,
    required this.schoolId,
  });

  factory StudentModel.fromJson(Map<String, dynamic> json) {
    return StudentModel(
      studentId: json['student_id']
          .toString(), // تحويل إلى String مع تعيين قيمة افتراضية
      studentName: json['student_name'] ?? '',
      dateOfBirth: json['Date_Of_Birth'] ?? '',
      gender: json['student_algans'].toString(),
      classId: json['class_id']?.toString() ?? '',
      studentImage: json['student_image'], // يمكن أن تكون null
      isActive:
          json['is_active']?.toString() ?? '0', // التأكد من أن القيمة هي String
      isGenitive: json['is_genitive']?.toString() ??
          '0', // التأكد من أن القيمة هي String
      schoolName: json['school_name'] ?? '',
      parentId: json['PARENT_ID']?.toString() ?? '',
      typeOfRelation: json['Type_of_relation'].toString(),
      schoolId: json['school_id']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_id': studentId,
      'student_name': studentName,
      'Date_Of_Birth': dateOfBirth,
      'student_algans': gender,
      'class_id': classId,
      'school_name': schoolName,
      'student_image': studentImage,
      'is_active': isActive,
      'is_genitive': isGenitive,
      'PARENT_ID': parentId,
      'Type_of_relation': typeOfRelation,
      'school_id': schoolId,
    };
  }
}
