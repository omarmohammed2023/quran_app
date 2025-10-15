class NotificationModel {
  final String title;
  final String body;
  final String? targetScreen;
  final DateTime receivedAt;

  NotificationModel({
    required this.title,
    required this.body,
    required this.receivedAt,
    this.targetScreen,
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'body': body,
        'receivedAt': receivedAt.toIso8601String(),
        'targetScreen': targetScreen,
      };

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      targetScreen: map['targetScreen'],
      receivedAt: DateTime.tryParse(map['receivedAt'] ?? '') ?? DateTime.now(),
    );
  }
}
