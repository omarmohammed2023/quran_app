class CenterModel {
  final String id; // معرف المركز
  final String name; // اسم المركز
  final String phone; // رقم الهاتف
  final String address; // عنوان المركز
  final String email; // البريد الإلكتروني
  final String dateAdding; // البريد الإلكتروني

  CenterModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.address,
    required this.email,
    required this.dateAdding,
  });

  factory CenterModel.fromJson(Map<String, dynamic> json) {
    return CenterModel(
      id: json['center_id'].toString(),
      name: json['center_name'],
      phone: json['center_phone'],
      address: json['center_address'],
      email: json['center_email'],
      dateAdding: json['center_date_adding'],
    );
  }

  // دالة لتحويل كائن Center إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'center_id': id,
      'center_name': name,
      'center_phone': phone,
      'center_address': address,
      'center_email': email,
      'center_date_adding': dateAdding,
    };
  }
}
