class IdentityTypeModel {
  final String id;
  final String name;

  IdentityTypeModel({
    required this.id,
    required this.name,
  });

  factory IdentityTypeModel.fromJson(Map<String, dynamic> json) {
    return IdentityTypeModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
