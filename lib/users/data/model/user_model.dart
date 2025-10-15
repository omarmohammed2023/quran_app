class UserModel {
  final String userId; // ID المستخدم
  final String username; // اسم المستخدم
  final String name; // اسم المستخدم
  final String password; // كلمة المرور

  final String role; // الدور (مثل admin, teacher, parent, manager)
  final String linkId; // الدور (مثل admin, teacher, parent, manager)

  final String status;
  final String? createdAt; // تاريخ الإنشاء

  UserModel({
    required this.userId,
    required this.username,
    required this.name,
    required this.password,
    required this.role,
    required this.status,
    required this.linkId,
    this.createdAt,
  });

  // تحويل JSON إلى كائن Dart
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['user_id'].toString(),
      username: json['username'] ?? '',
      name: json['name'] ?? '',
      password: json['password'] ?? '',
      role: json['role'] ?? 'parent',
      status: json['status'].toString(),
      createdAt: json['created_at'],
      linkId: json['link_id'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'username': username,
      'name': name,
      'password': password,
      'role': role,
      'status': status,
      'created_at': createdAt,
      'link_id': linkId,
    };
  }
}
