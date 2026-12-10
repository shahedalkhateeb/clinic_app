import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/doctor_model.dart';
import '../../models/message_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/message_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/settings_provider.dart';
import '../../utils/app_globals.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/app_image.dart';

class ChatScreen extends StatefulWidget {
  final DoctorModel doctor;

  const ChatScreen({super.key, required this.doctor});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _textController = TextEditingController();
  late final MessageProvider _messageProvider;

  @override
  void initState() {
    super.initState();
    _messageProvider = context.read<MessageProvider>();
    final user = context.read<AuthProvider>().currentUser!;
    Future.microtask(
        () => _messageProvider.openChat(user.id!, widget.doctor.id!));
  }

  @override
  void dispose() {
    _messageProvider.closeChat();
    _textController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();

    final user = context.read<AuthProvider>().currentUser!;
    final settings = context.read<SettingsProvider>();
    final notifications = context.read<NotificationProvider>();
    final messages = _messageProvider;
    final doctor = widget.doctor;

    messages.sendMessage(
      userId: user.id!,
      doctor: doctor,
      text: text,
      onDoctorReply: (reply) {
        if (!messages.isChatOpen(doctor.id!)) {
          if (settings.messageAlertsOn) {
            showMessage(
                tr('New message from {doctor}', {'doctor': tr(doctor.name)}));
          }
          notifications.addNotification(
            userId: user.id!,
            title: 'New message',
            body: '${tr(doctor.name)}: $reply',
            enabled: settings.notificationsOn,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final messages = context.watch<MessageProvider>().messages;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(4, 12, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back_ios_new,
                        size: 18, color: AppColors.textDark),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  AppImage(path: widget.doctor.image, size: 40),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tr(widget.doctor.name),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                        Text(
                          tr(widget.doctor.specialty ?? ''),
                          style: TextStyle(
                              fontSize: 11, color: AppColors.textGrey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: messages.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          tr('Send your first message to the doctor'),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textGrey),
                        ),
                      ),
                    )
                  : ListView.builder(
                      reverse: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: messages.length,
                      itemBuilder: (context, index) =>
                          _buildBubble(messages[messages.length - 1 - index]),
                    ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              decoration: BoxDecoration(
                color: AppColors.card,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      style: TextStyle(color: AppColors.textDark),
                      decoration: AppStyles.inputDecoration(
                          hint: tr('Write a message...')),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    onPressed: _send,
                    icon: Icon(Icons.send, color: AppColors.primary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBubble(MessageModel message) {
    final mine = message.isMine;
    return Align(
      alignment:
          mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.75),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : AppColors.primaryLight,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              message.text,
              style: TextStyle(
                fontSize: 13,
                color: mine ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormatter.messageTime(message.createdAt),
              style: TextStyle(
                fontSize: 9,
                color: mine ? Colors.white70 : AppColors.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
