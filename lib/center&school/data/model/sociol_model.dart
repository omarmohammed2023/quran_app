class SocialStatusModel {
  final String id;
  final String status;

  SocialStatusModel({
    required this.id,
    required this.status,
  });

  factory SocialStatusModel.fromJson(Map<String, dynamic> json) {
    return SocialStatusModel(
      id: json['id'] ?? '',
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'status': status,
    };
  }
}
