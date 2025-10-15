class SliderImageModel {
  final int id;
  final String imageUrl;
  final String? title;
  final String? description;
  final int displayOrder;

  final DateTime? createdAt;

  SliderImageModel({
    required this.id,
    required this.imageUrl,
    this.title,
    this.description,
    required this.displayOrder,
    this.createdAt,
  });

  factory SliderImageModel.fromJson(Map<String, dynamic> json) {
    return SliderImageModel(
      id: json['id'] ?? 0,
      imageUrl: json['image_url'] ?? '',
      title: json['title'],
      description: json['description'],
      displayOrder: json['display_order'] ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'image_url': imageUrl,
      'title': title,
      'description': description,
      'display_order': displayOrder,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  // يمكنك إضافة نسخة من الكائن لتسهيل التعديلات
  SliderImageModel copyWith({
    int? id,
    String? imageUrl,
    String? title,
    String? description,
    int? displayOrder,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return SliderImageModel(
      id: id ?? this.id,
      imageUrl: imageUrl ?? this.imageUrl,
      title: title ?? this.title,
      description: description ?? this.description,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
