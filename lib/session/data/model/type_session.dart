class TypeSessionModel {
  final String id;
  final String name;

  TypeSessionModel({
    required this.id,
    required this.name,
  });

  factory TypeSessionModel.fromJson(Map<String, dynamic> json) {
    return TypeSessionModel(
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
