class TypeCatStudentModel {
  final String id;
  final String name;

  TypeCatStudentModel({
    required this.id,
    required this.name,
  });

  factory TypeCatStudentModel.fromJson(Map<String, dynamic> json) {
    return TypeCatStudentModel(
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
