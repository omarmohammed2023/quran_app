class ManagerModel {
  final String id; // معرف المدير
  final String name; // اسم المدير
  final String schoolId; // معرف المدرسة
  final String? phone; // رقم الهاتف (اختياري)
  final String email; // البريد الإلكتروني
  final String isActive; // حالة النشاط
  final String date; // تاريخ الإنشاء
  final String isCenterManager; // هل هو مدير مركز؟

  ManagerModel({
    required this.id,
    required this.name,
    required this.schoolId,
    this.phone,
    required this.email,
    required this.isActive,
    required this.date,
    required this.isCenterManager, // الحقل الجديد
  });

  // مصنع لتحويل JSON إلى كائن ManagerModel
  factory ManagerModel.fromJson(Map<String, dynamic> json) {
    return ManagerModel(
      id: json['id']?.toString() ?? '0',
      name: json['name'] ?? 'غير معروف',
      schoolId: json['school_id']?.toString() ?? '0',
      phone: json['phone'],
      email: json['email'] ?? 'غير متوفر',
      isActive: json['isActive']?.toString() ?? '0',
      date: json['created_at'] ?? '',
      isCenterManager: json['is_center_manager'].toString(), // تحويل القيمة
    );
  }

  // دالة لتحويل كائن ManagerModel إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'school_id': schoolId,
      'phone': phone,
      'email': email,
      'isActive': isActive,
      'created_at': date,
      'is_center_manager': isCenterManager, // تحويل القيمة
    };
  }
}
