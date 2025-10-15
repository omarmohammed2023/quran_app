class TeacherModel {
  final String id;
  final String name;
  final String gender;
  final String dateOfBirth;
  final String identityId;
  final String identityNum;
  final String qualification;
  final String qualificationDate;
  final String scoilState;
  final int childrenCount;
  final String lastJob;
  final String workAddress;
  final String homeAddress;
  final String phone;
  final String schoolId;
  final String teacherImage;

  /// ✅ الحقل الجديد
  final String canAddStudents;

  TeacherModel({
    required this.id,
    required this.name,
    required this.gender,
    required this.dateOfBirth,
    required this.identityId,
    required this.identityNum,
    required this.qualification,
    required this.qualificationDate,
    required this.scoilState,
    required this.childrenCount,
    required this.lastJob,
    required this.workAddress,
    required this.homeAddress,
    required this.phone,
    required this.teacherImage,
    required this.schoolId,
    required this.canAddStudents, // ✅ أضف هنا أيضاً
  });

  factory TeacherModel.fromJson(Map<String, dynamic> json) {
    return TeacherModel(
      id: json['id']?.toString() ?? '',
      name: json['tech_name']?.toString() ?? '',
      gender: json['algans']?.toString() ?? '',
      dateOfBirth: json['date_of_birth']?.toString() ?? '',
      identityId: json['identity_type']?.toString() ?? '',
      identityNum: json['identity_num']?.toString() ?? '',
      qualification: json['almuhal']?.toString() ?? '',
      qualificationDate: json['almuhal_date']?.toString() ?? '',
      scoilState: json['scoil_state']?.toString() ?? '',
      childrenCount: int.tryParse(json['child_num'].toString()) ?? 0,
      lastJob: json['work_other']?.toString() ?? '',
      workAddress: json['address_work']?.toString() ?? '',
      homeAddress: json['address_home']?.toString() ?? '',
      phone: json['tel']?.toString() ?? '',
      teacherImage: json['image_Name']?.toString() ?? '',
      schoolId: json['school_id']?.toString() ?? '',

      /// ✅ قراءة القيمة من الـ JSON (نتوقع 0 أو 1)
      canAddStudents: json['can_add_students'].toString() ?? "0",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tech_name': name,
      'algans': gender,
      'date_of_birth': dateOfBirth,
      'identity_type': identityId,
      'identity_num': identityNum,
      'almuhal': qualification,
      'almuhal_date': qualificationDate,
      'scoil_state': scoilState,
      'child_num': childrenCount,
      'work_other': lastJob,
      'address_work': workAddress,
      'address_home': homeAddress,
      'tel': phone,
      'image_name': teacherImage,
      'school_id': schoolId,

      /// ✅ إرسال القيمة كبولين إلى السيرفر (0 أو 1)
      'can_add_students': canAddStudents,
    };
  }
}
