import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/message_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/app_background.dart';
import '../../widgets/app_image.dart';
import '../../widgets/screen_header.dart';
import 'chat_screen.dart';

class MessagesScreen extends StatelessWidget {
  final VoidCallback? onBack;

  const MessagesScreen({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MessageProvider>();
    final conversations = provider.conversations;

    return AppBackground(
      child: Column(
        children: [
          ScreenHeader(title: tr('Messages'), onBack: onBack),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                final user = context.read<AuthProvider>().currentUser;
                if (user != null) await provider.loadConversations(user.id!);
              },
              child: conversations.isEmpty
                  ? ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      children: [
                        const SizedBox(height: 120),
                        Icon(Icons.mail_outline,
                            size: 60, color: AppColors.border),
                        const SizedBox(height: 12),
                        Text(
                          tr('Book an appointment, then you can message your doctor here'),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textGrey),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      itemCount: conversations.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final c = conversations[index];
                        return InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(doctor: c.doctor),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: AppStyles.cardDecoration,
                            child: Row(
                              children: [
                                AppImage(path: c.doctor.image, size: 48),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tr(c.doctor.name),
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        c.lastMessage ??
                                            tr('Start a conversation'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: c.unread > 0
                                              ? AppColors.textDark
                                              : AppColors.textGrey,
                                          fontWeight: c.unread > 0
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (c.lastTime != null)
                                      Text(
                                        DateFormatter.messageTime(c.lastTime!),
                                        style: TextStyle(
                                            fontSize: 10,
                                            color: AppColors.textGrey),
                                      ),
                                    const SizedBox(height: 6),
                                    if (c.unread > 0)
                                      CircleAvatar(
                                        radius: 10,
                                        backgroundColor: AppColors.primary,
                                        child: Text(
                                          '${c.unread}',
                                          style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.white),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
