import 'package:flutter/foundation.dart';
import '../models/notification_model.dart';

class NotificationsStore {
  NotificationsStore._();

  static final ValueNotifier<List<NotificationModel>> notifications =
      ValueNotifier([]);

  static void add(NotificationModel notification) {
    notifications.value = [notification, ...notifications.value];
  }

  static void addAll(List<NotificationModel> list) {
    notifications.value = [...list, ...notifications.value];
  }

  static void markAllRead() {
    for (final n in notifications.value) {
      n.isRead = true;
    }
    notifications.value = List.from(notifications.value);
  }

  static int get unreadCount =>
      notifications.value.where((n) => !n.isRead).length;
}
