import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/notification_model.dart';
import 'notifications_store.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  final notification = message.notification;
  if (notification == null) return;
  NotificationsStore.add(NotificationModel(
    id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
    title: notification.title ?? 'PlantX',
    body: notification.body ?? '',
    type: NotificationService._inferType(message.data['type']),
    createdAt: DateTime.now(),
  ));
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final _messaging = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();

  static const _channelId = 'plantx_channel';
  static const _channelName = 'PlantX Notifications';

  Future<void> initialize() async {
    tz.initializeTimeZones();
    // Set device local timezone so scheduled notifications fire at correct time
    try {
      final String timezoneName = DateTime.now().timeZoneName;
      // Try to map system timezone — fallback to UTC+2 (Cairo) if not found
      final location = tz.timeZoneDatabase.locations.containsKey(timezoneName)
          ? tz.getLocation(timezoneName)
          : tz.getLocation('Africa/Cairo');
      tz.setLocalLocation(location);
    } catch (_) {
      try {
        tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
      } catch (_) {}
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    await _local.initialize(
      const InitializationSettings(android: androidSettings),
    );

    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: 'Plant care reminders and alerts',
          importance: Importance.high,
        ));

    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleForegroundMessage);

    _seedDefaultNotifications();
  }

  void _handleForegroundMessage(RemoteMessage message) {
    final notification = message.notification;
    if (notification == null) return;

    final model = NotificationModel(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: notification.title ?? 'PlantX',
      body: notification.body ?? '',
      type: _inferType(message.data['type']),
      createdAt: DateTime.now(),
    );
    NotificationsStore.add(model);

    _showImmediate(
      id: message.hashCode,
      title: model.title,
      body: model.body,
    );
  }

  static NotificationType _inferType(String? t) {
    switch (t) {
      case 'watering':
        return NotificationType.watering;
      case 'disease':
        return NotificationType.disease;
      case 'community':
        return NotificationType.community;
      default:
        return NotificationType.reminder;
    }
  }

  Future<void> _showImmediate({
    required int id,
    required String title,
    required String body,
  }) async {
    await _local.show(
      id,
      title,
      body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }

  Future<void> scheduleWateringReminder({
    required int id,
    required String plantName,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _local.zonedSchedule(
      id,
      'Watering Reminder',
      'Time to water your $plantName!',
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    NotificationsStore.add(NotificationModel(
      id: 'watering_${id}_scheduled',
      title: 'Watering Reminder Set',
      body: 'Daily reminder for $plantName at ${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}',
      type: NotificationType.watering,
      createdAt: DateTime.now(),
    ));
  }

  Future<void> cancelReminder(int id) async {
    await _local.cancel(id);
  }

  Future<void> scheduleMorningSummary({
    required int plantsNeedingWater,
    required int plantsNeedingFertilizer,
  }) async {
    await _local.cancel(9999);
    if (plantsNeedingWater == 0 && plantsNeedingFertilizer == 0) return;

    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, 8, 0);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    final parts = <String>[];
    if (plantsNeedingWater > 0) {
      parts.add('$plantsNeedingWater plant${plantsNeedingWater > 1 ? 's' : ''} need water');
    }
    if (plantsNeedingFertilizer > 0) {
      parts.add('$plantsNeedingFertilizer need fertilizer');
    }

    await _local.zonedSchedule(
      9999,
      'Good morning! 🌿 Plant care tasks',
      parts.join(' • '),
      scheduled,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> showImmediateWateringAlert(String plantName) async {
    await _showImmediate(
      id: plantName.hashCode,
      title: '💧 Watering Reminder',
      body: 'Your $plantName needs water today!',
    );
  }

  Future<void> showImmediateFertilizerAlert(String plantName) async {
    await _showImmediate(
      id: plantName.hashCode + 1000,
      title: '🌱 Fertilizer Reminder',
      body: 'Time to fertilize your $plantName!',
    );
  }

  void addDiseaseAlert(String plantName, String disease) {
    NotificationsStore.add(NotificationModel(
      id: 'disease_${DateTime.now().millisecondsSinceEpoch}',
      title: 'Disease Detected',
      body: '$disease detected on $plantName. Check the diagnosis result.',
      type: NotificationType.disease,
      createdAt: DateTime.now(),
    ));
  }

  void _seedDefaultNotifications() {
    if (NotificationsStore.notifications.value.isNotEmpty) return;

    final now = DateTime.now();
    NotificationsStore.addAll([
      NotificationModel(
        id: 'seed_1',
        title: 'Watering Reminder',
        body: 'Your Tomato plant needs watering today!',
        type: NotificationType.watering,
        createdAt: now.subtract(const Duration(minutes: 20)),
      ),
      NotificationModel(
        id: 'seed_2',
        title: 'Plant Care Tip',
        body: 'Check for signs of disease after rainy days.',
        type: NotificationType.reminder,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      NotificationModel(
        id: 'seed_3',
        title: 'Community Update',
        body: 'Someone reacted to your plant post!',
        type: NotificationType.community,
        createdAt: now.subtract(const Duration(hours: 6)),
      ),
      NotificationModel(
        id: 'seed_4',
        title: 'Weekly Care Reminder',
        body: 'Time to fertilize your plants this week.',
        type: NotificationType.reminder,
        createdAt: now.subtract(const Duration(days: 1)),
        isRead: true,
      ),
    ]);
  }
}
