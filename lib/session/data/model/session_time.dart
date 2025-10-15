class SessionTimeModel {
  final String id;
  final String name;

  SessionTimeModel({
    required this.id,
    required this.name,
  });

  factory SessionTimeModel.fromJson(Map<String, dynamic> json) {
    return SessionTimeModel(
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
