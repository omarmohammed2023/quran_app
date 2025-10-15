class SubscriptionModel {
  final String id;
  final String schoolId;
  final String startDate;
  final String endDate;
  final String amount;
  final String paymentDate;
  final String statusPayment;
  final String status;
  final String notes;

  SubscriptionModel({
    required this.id,
    required this.schoolId,
    required this.startDate,
    required this.endDate,
    required this.amount,
    required this.paymentDate,
    required this.statusPayment,
    required this.status,
    required this.notes,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['id'].toString(),
      schoolId: json['school_id'].toString(),
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      amount: json['amount'].toString(),
      paymentDate: json['payment_date'] ?? '',
      statusPayment: json['status_payment'] ?? '',
      status: json['status'].toString(),
      notes: json['notes'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'school_id': schoolId,
      'start_date': startDate,
      'end_date': endDate,
      'amount': amount,
      'payment_date': paymentDate,
      'status_payment': statusPayment,
      'status': status,
      'notes': notes,
    };
  }
}
