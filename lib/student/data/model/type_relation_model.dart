class RelationTypeModel {
  final String id;
  final String name;

  RelationTypeModel({
    required this.id,
    required this.name,
  });

  factory RelationTypeModel.fromJson(Map<String, dynamic> json) {
    return RelationTypeModel(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}
