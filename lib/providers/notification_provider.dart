import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  List<NotificationModel> _notifications = [];

  List<NotificationModel> get notifications => _notifications;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> loadNotifications(int userId) async {
    _notifications = await _db.getNotifications(userId);
    notifyListeners();
  }

  Future<void> addNotification({
    required int userId,
    required String title,
    required String body,
    required bool enabled,
  }) async {
    if (!enabled) return;
    await _db.insertNotification(NotificationModel(
      userId: userId,
      title: title,
      body: body,
      createdAt: DateTime.now().toIso8601String(),
    ));
    await loadNotifications(userId);
  }

  Future<void> markAllRead(int userId) async {
    await _db.markNotificationsRead(userId);
    await loadNotifications(userId);
  }

  Future<void> clearAll(int userId) async {
    await _db.clearNotifications(userId);
    await loadNotifications(userId);
  }

  void clear() {
    _notifications = [];
    notifyListeners();
  }
}
