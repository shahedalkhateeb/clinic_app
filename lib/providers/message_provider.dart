import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/doctor_model.dart';
import '../models/message_model.dart';
import '../utils/app_strings.dart';

class MessageProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<ConversationModel> _conversations = [];
  List<MessageModel> _messages = [];
  int? _openDoctorId;

  List<ConversationModel> get conversations => _conversations;
  List<MessageModel> get messages => _messages;

  int get unreadCount =>
      _conversations.fold(0, (sum, c) => sum + c.unread);

  static const List<String> _autoReplies = [
    'Hello! Thank you for your message. I will check it and get back to you soon.',
    'Please come 10 minutes before your appointment time.',
    'Noted. If the symptoms get worse, please visit the clinic.',
  ];

  Future<void> loadConversations(int userId) async {
    _conversations = await _db.getConversations(userId);
    notifyListeners();
  }

  Future<void> openChat(int userId, int doctorId) async {
    _openDoctorId = doctorId;
    _messages = [];
    await _db.markMessagesRead(userId, doctorId);
    _messages = await _db.getMessages(userId, doctorId);
    await loadConversations(userId);
  }

  bool isChatOpen(int doctorId) => _openDoctorId == doctorId;

  void closeChat() {
    _openDoctorId = null;
  }

  Future<void> sendMessage({
    required int userId,
    required DoctorModel doctor,
    required String text,
    void Function(String reply)? onDoctorReply,
  }) async {
    if (text.trim().isEmpty) return;

    await _db.insertMessage(MessageModel(
      userId: userId,
      doctorId: doctor.id!,
      sender: MessageModel.senderUser,
      text: text.trim(),
      createdAt: DateTime.now().toIso8601String(),
      isRead: true,
    ));
    _messages = await _db.getMessages(userId, doctor.id!);
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));
    final count = _messages.length;
    final reply = tr(_autoReplies[count % _autoReplies.length]);
    final chatIsOpen = _openDoctorId == doctor.id;

    await _db.insertMessage(MessageModel(
      userId: userId,
      doctorId: doctor.id!,
      sender: MessageModel.senderDoctor,
      text: reply,
      createdAt: DateTime.now().toIso8601String(),
      isRead: chatIsOpen,
    ));

    if (chatIsOpen) {
      _messages = await _db.getMessages(userId, doctor.id!);
    }
    await loadConversations(userId);
    onDoctorReply?.call(reply);
  }

  void clear() {
    _conversations = [];
    _messages = [];
    _openDoctorId = null;
    notifyListeners();
  }
}
