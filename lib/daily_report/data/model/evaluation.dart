class EvaluationReportModel {
  final String id; // رقم التسميع
  final String value; // نوع التسميع (حفظ أو مراجعة)

  EvaluationReportModel({
    required this.id,
    required this.value,
  });

  // تحويل من JSON إلى RecitationvalueModel
  factory EvaluationReportModel.fromJson(Map<String, dynamic> json) {
    return EvaluationReportModel(
      id: json['id'] ?? '',
      value: json['value'] ?? '',
    );
  }

  // تحويل من RecitationvalueModel إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'value': value,
    };
  }
}
