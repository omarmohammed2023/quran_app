class AdminModel {
  final String id; // معرف المدير
  final String name; // اسم المدير
  final String? phone; // رقم الهاتف (اختياري)
  final String email; // البريد الإلكتروني
  final String isActive; // حالة النشاط
  final String date; // تاريخ الإضافة

  AdminModel({
    required this.id,
    required this.name,
    this.phone,
    required this.email,
    required this.isActive,
    required this.date,
  });

  // دالة لإنشاء كائن AdminModel من JSON
  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      id: json['admin_id']?.toString() ??
          '0', // إذا كان null استخدم قيمة افتراضية
      name: json['admin_name'] ?? 'غير معروف', // اسم افتراضي إذا كان null
      phone: json['admin_phone'], // يمكن أن تكون null
      email: json['admin_email'] ?? 'غير متوفر', // بريد افتراضي إذا كان null
      isActive: json['isActive']?.toString() ??
          '0', // إذا كان null استخدم قيمة افتراضية
      date: json['date_added'] ?? '', // إذا كان null استخدم نص فارغ
    );
  }

  // دالة لتحويل كائن AdminModel إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'admin_id': id,
      'admin_name': name,
      'admin_phone': phone,
      'admin_email': email,
      'isActive': isActive,
      'date_added': date,
    };
  }
}
