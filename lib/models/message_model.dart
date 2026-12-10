import 'doctor_model.dart';

class MessageModel {
  static const String senderUser = 'user';
  static const String senderDoctor = 'doctor';

  final int? id;
  final int userId;
  final int doctorId;
  final String sender;
  final String text;
  final String createdAt;
  final bool isRead;

  MessageModel({
    this.id,
    required this.userId,
    required this.doctorId,
    required this.sender,
    required this.text,
    required this.createdAt,
    this.isRead = false,
  });

  bool get isMine => sender == senderUser;

  factory MessageModel.fromMap(Map<String, dynamic> map) {
    return MessageModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      doctorId: map['doctor_id'] as int,
      sender: map['sender'] as String,
      text: map['text'] as String,
      createdAt: map['created_at'] as String,
      isRead: (map['is_read'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'user_id': userId,
      'doctor_id': doctorId,
      'sender': sender,
      'text': text,
      'created_at': createdAt,
      'is_read': isRead ? 1 : 0,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}

class ConversationModel {
  final DoctorModel doctor;
  final String? lastMessage;
  final String? lastTime;
  final int unread;

  ConversationModel({
    required this.doctor,
    this.lastMessage,
    this.lastTime,
    this.unread = 0,
  });

  factory ConversationModel.fromMap(Map<String, dynamic> map) {
    return ConversationModel(
      doctor: DoctorModel.fromMap(map),
      lastMessage: map['last_message'] as String?,
      lastTime: map['last_time'] as String?,
      unread: (map['unread'] as num?)?.toInt() ?? 0,
    );
  }
}
