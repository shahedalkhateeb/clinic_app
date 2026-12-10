class NotificationModel {
  final int? id;
  final int userId;
  final String title;
  final String body;
  final String createdAt;
  final bool isRead;

  NotificationModel({
    this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.createdAt,
    this.isRead = false,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      title: map['title'] as String,
      body: map['body'] as String,
      createdAt: map['created_at'] as String,
      isRead: (map['is_read'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'user_id': userId,
      'title': title,
      'body': body,
      'created_at': createdAt,
      'is_read': isRead ? 1 : 0,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}
