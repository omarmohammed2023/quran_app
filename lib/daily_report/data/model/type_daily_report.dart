class TypeDailyReportModel {
  final String id; // رقم التسميع
  final String type; // نوع التسميع (حفظ أو مراجعة)

  TypeDailyReportModel({
    required this.id,
    required this.type,
  });

  // تحويل من JSON إلى RecitationTypeModel
  factory TypeDailyReportModel.fromJson(Map<String, dynamic> json) {
    return TypeDailyReportModel(
      id: json['id'] ?? '',
      type: json['type'] ?? '',
    );
  }

  // تحويل من RecitationTypeModel إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
    };
  }
}
