class ParentModel {
  final String parentId;
  final String parentName;
  final String work;
  final String addressWork;
  final String addressHome;
  final String tel;
  final String? tel2;
  final String? schoolID;

  ParentModel({
    required this.parentId,
    required this.parentName,
    required this.work,
    required this.addressWork,
    required this.addressHome,
    required this.tel,
    this.tel2,
    this.schoolID,
  });

  // تحويل من JSON إلى كائن Parent
  factory ParentModel.fromJson(Map<String, dynamic> json) {
    return ParentModel(
        parentId: json['PARENT_ID'].toString(), // تعيين قيمة افتراضية فارغة
        parentName: json['PARENT_NAME'] ?? '', // تعيين قيمة افتراضية فارغة
        work: json['WORK'] ?? '', // تعيين قيمة افتراضية فارغة
        addressWork: json['ADDRESS_WORK'] ?? '', // تعيين قيمة افتراضية فارغة
        addressHome: json['ADDRESS_HOME'] ?? '', // تعيين قيمة افتراضية فارغة
        tel: json['TEL'].toString(), // تعيين قيمة افتراضية فارغة
        tel2: json['TEL2'].toString(),
        schoolID: json['school_ID'] // يمكن أن يبقى كما هو، لأنه قد يكون فارغًا
        );
  }

  Map<String, dynamic> toJson() {
    return {
      'PARENT_ID': parentId,
      'PARENT_NAME': parentName,
      'WORK': work,
      'ADDRESS_WORK': addressWork,
      'ADDRESS_HOME': addressHome,
      'TEL': tel,
      'TEL2': tel2,
      'school_ID': schoolID,
    };
  }
}
