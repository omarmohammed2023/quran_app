class SchoolModel {
  final String id; // معرف المدرسة
  final String name; // اسم المدرسة
  final String nameEn; // اسم المدرسة باللغة الإنجليزية
  final String phone; // رقم الهاتف
  final String email; // البريد الإلكتروني
  final String address; // عنوان المدرسة
  final String centerId; // معرف المركز المرتبط
  final String dateAdding; // تاريخ إضافة المدرسة
  final String isBoy; // تاريخ إضافة المدرسة
  final String status; // حالة المدرسة (مفعل / غير مفعل)
  final String studentCount; // عدد الطلاب
  final String teacherCount; // عدد المعلمين
  final String notes; // ملاحظات المدرسة
  final String classroomCount; // عدد الفصول الدراسية
  final String images; // عدد الفصول الدراسية

  SchoolModel({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.phone,
    required this.email,
    required this.address,
    required this.centerId,
    required this.isBoy,
    required this.dateAdding,
    required this.status,
    required this.studentCount,
    required this.teacherCount,
    required this.notes,
    required this.classroomCount,
    required this.images,
  });

  factory SchoolModel.fromJson(Map<String, dynamic> json) {
    return SchoolModel(
      id: json['school_id'].toString(),
      name: json['school_name'],
      nameEn: json['school_name_en'],
      phone: json['school_phone'],
      email: json['school_email'],
      address: json['school_address'],
      centerId: json['center_id'].toString(),
      isBoy: json['isBoy'].toString(),
      dateAdding: json['school_date_adding'],
      status: json['school_status'].toString(),
      studentCount: json['student_count'].toString(),
      teacherCount: json['teacher_count'].toString(),
      notes: json['school_notes'] ?? '',
      classroomCount: json['classroom_count'].toString(),
      images: json['school_image'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'school_id': id,
      'school_name': name,
      'school_name_en': nameEn,
      'school_phone': phone,
      'school_email': email,
      'school_address': address,
      'center_id': centerId,
      'school_date_adding': dateAdding,
      'school_status': status,
      'student_count': studentCount,
      'teacher_count': teacherCount,
      'school_notes': notes,
      'classroom_count': classroomCount,
      'school_image': images,
    };
  }
}
