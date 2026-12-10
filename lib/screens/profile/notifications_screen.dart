import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../utils/app_strings.dart';
import '../../utils/app_theme.dart';
import '../../utils/date_formatter.dart';
import '../../widgets/app_background.dart';
import '../../widgets/screen_header.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      final user = context.read<AuthProvider>().currentUser!;
      context.read<NotificationProvider>().markAllRead(user.id!);
    });
  }

  IconData _iconFor(String title) {
    switch (title) {
      case 'Booking confirmed':
        return Icons.event_available;
      case 'Appointment cancelled':
        return Icons.event_busy;
      case 'Appointment rescheduled':
        return Icons.update;
      case 'New message':
        return Icons.mail_outline;
      default:
        return Icons.notifications_none;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();
    final list = provider.notifications;

    return Scaffold(
      body: AppBackground(
        child: Column(
          children: [
            ScreenHeader(
              title: tr('Notifications'),
              action: list.isEmpty
                  ? null
                  : TextButton(
                      onPressed: () {
                        final user = context.read<AuthProvider>().currentUser!;
                        provider.clearAll(user.id!);
                      },
                      child: Text(tr('Clear all'),
                          style: TextStyle(color: AppColors.danger)),
                    ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(
                      child: Text(tr('No notifications'),
                          style: TextStyle(color: AppColors.textGrey)),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                      itemCount: list.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final n = list[index];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: AppStyles.cardDecoration,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor: AppColors.primaryLight,
                                child: Icon(_iconFor(n.title),
                                    size: 18, color: AppColors.primary),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tr(n.title),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      n.body,
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textGrey),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      DateFormatter.messageTime(n.createdAt),
                                      style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.textGrey),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
