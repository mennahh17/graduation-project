import 'package:flutter/material.dart';
import 'package:grad_project/core/theme/app_theme.dart';
import '../../data/models/notification_model.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/notifications_store.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  String _timeAgo(DateTime dt) {
    final d = DateTime.now().difference(dt);
    if (d.inMinutes < 1) return 'Just now';
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    return '${d.inDays}d ago';
  }

  IconData _iconFor(NotificationType t) {
    switch (t) {
      case NotificationType.watering:  return Icons.water_drop_rounded;
      case NotificationType.disease:   return Icons.bug_report_rounded;
      case NotificationType.community: return Icons.forum_rounded;
      case NotificationType.reminder:  return Icons.eco_rounded;
    }
  }

  Color _colorFor(NotificationType t) {
    switch (t) {
      case NotificationType.watering:  return const Color(0xFF3A9EDD);
      case NotificationType.disease:   return kDanger;
      case NotificationType.community: return const Color(0xFF9B59B6);
      case NotificationType.reminder:  return kMedGreen;
    }
  }

  void _showReminderSheet(BuildContext context) {
    final plantCtrl = TextEditingController();
    TimeOfDay selectedTime = const TimeOfDay(hour: 8, minute: 0);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) => Padding(
          padding: EdgeInsets.fromLTRB(24, 16, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(10)))),
              SizedBox(height: 20),
              Row(children: [
                Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFF3A9EDD).withOpacity(0.15), shape: BoxShape.circle),
                    child: Icon(Icons.water_drop_rounded, color: Color(0xFF3A9EDD), size: 22)),
                SizedBox(width: 12),
                Text('Set Watering Reminder', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: context.appTextDark)),
              ]),
              SizedBox(height: 20),
              TextField(
                controller: plantCtrl,
                decoration: kInputDecoration('Plant name', icon: Icons.local_florist_outlined),
              ),
              SizedBox(height: 12),
              GestureDetector(
                onTap: () async {
                  final p = await showTimePicker(context: ctx, initialTime: selectedTime,
                      builder: (ctx, child) => Theme(
                        data: ThemeData.light().copyWith(colorScheme: const ColorScheme.light(primary: kDarkGreen)),
                        child: child!,
                      ));
                  if (p != null) setModal(() => selectedTime = p);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [
                    Icon(Icons.access_time_rounded, color: kDarkGreen, size: 20),
                    SizedBox(width: 12),
                    Text('Daily at ${selectedTime.format(ctx)}', style: TextStyle(fontSize: 14, color: context.appTextDark, fontWeight: FontWeight.w500)),
                    Spacer(),
                    Icon(Icons.edit_rounded, color: kMedGreen, size: 16),
                  ]),
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    final name = plantCtrl.text.trim();
                    if (name.isEmpty) return;
                    NotificationService().scheduleWateringReminder(
                      id: DateTime.now().millisecondsSinceEpoch % 100000,
                      plantName: name,
                      hour: selectedTime.hour,
                      minute: selectedTime.minute,
                    );
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Reminder set for $name at ${selectedTime.format(context)}'), backgroundColor: kDarkGreen));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: kDarkGreen, foregroundColor: Colors.white, elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                  child: Text('Set Reminder', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
            // ── Header ───────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 52, 16, 24),
              decoration: const BoxDecoration(
                gradient: kMainGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
              ),
              child: Stack(
                children: [
                  Positioned(right: -10, top: -5,
                      child: Icon(Icons.notifications_active_rounded, size: 100,
                          color: Colors.white.withOpacity(0.09))),
                  Positioned(left: -15, bottom: -10,
                      child: Icon(Icons.eco_rounded, size: 80,
                          color: Colors.white.withOpacity(0.07))),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
                              child: Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                            ),
                          ),
                          Spacer(),
                          ValueListenableBuilder<List<NotificationModel>>(
                            valueListenable: NotificationsStore.notifications,
                            builder: (_, list, __) {
                              if (list.isEmpty) return const SizedBox.shrink();
                              return GestureDetector(
                                onTap: NotificationsStore.markAllRead,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                                  child: Text('Mark all read', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(Icons.notifications_active_rounded, color: Colors.white, size: 30),
                      ),
                      SizedBox(height: 10),
                      Text('Notifications 🔔',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                      SizedBox(height: 2),
                      Text('Stay updated on your plants',
                          style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),

            // ── Body ─────────────────────────────────────────────────────
            Expanded(
              child: ValueListenableBuilder<List<NotificationModel>>(
                valueListenable: NotificationsStore.notifications,
                builder: (context, notifications, _) {
                  if (notifications.isEmpty) {
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(color: kLightGreen, shape: BoxShape.circle),
                          child: Icon(Icons.notifications_none_rounded, size: 52, color: kDarkGreen),
                        ),
                        SizedBox(height: 20),
                        Text('No notifications yet', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: context.appTextDark)),
                        SizedBox(height: 8),
                        Text('Watering reminders & alerts\nwill appear here', textAlign: TextAlign.center,
                            style: TextStyle(color: context.appTextGrey, height: 1.5)),
                        SizedBox(height: 28),
                        ElevatedButton.icon(
                          onPressed: () => _showReminderSheet(context),
                          icon: Icon(Icons.add_alert_outlined, size: 18),
                          label: Text('Add Reminder'),
                          style: ElevatedButton.styleFrom(backgroundColor: kDarkGreen, foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                        ),
                      ],
                    );
                  }

                  final unread = notifications.where((n) => !n.isRead).toList();
                  final read   = notifications.where((n) => n.isRead).toList();

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (unread.isNotEmpty) ...[
                        _SectionHeader(label: 'New', count: unread.length),
                        SizedBox(height: 10),
                        ...unread.map((n) => _NotifCard(n: n, icon: _iconFor(n.type), color: _colorFor(n.type), time: _timeAgo(n.createdAt))),
                      ],
                      if (read.isNotEmpty) ...[
                        SizedBox(height: 16),
                        const _SectionHeader(label: 'Earlier'),
                        SizedBox(height: 10),
                        ...read.map((n) => _NotifCard(n: n, icon: _iconFor(n.type), color: _colorFor(n.type), time: _timeAgo(n.createdAt))),
                      ],
                      SizedBox(height: 80),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showReminderSheet(context),
        backgroundColor: kDarkGreen,
        foregroundColor: Colors.white,
        elevation: 4,
        child: Icon(Icons.add_alert_outlined),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final int? count;
  const _SectionHeader({required this.label, this.count});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: context.appTextDark)),
      if (count != null) ...[
        SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: kDarkGreen, borderRadius: BorderRadius.circular(20)),
          child: Text('$count', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
        ),
      ],
    ]);
  }
}

class _NotifCard extends StatelessWidget {
  final NotificationModel n;
  final IconData icon;
  final Color color;
  final String time;
  const _NotifCard({required this.n, required this.icon, required this.color, required this.time});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GestureDetector(
        onTap: () {
          n.isRead = true;
          NotificationsStore.notifications.value = List.from(NotificationsStore.notifications.value);
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: n.isRead ? Colors.white : kLightGreen.withOpacity(0.5),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: n.isRead ? Colors.grey.shade100 : kMedGreen.withOpacity(0.3)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 3))],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(shape: BoxShape.circle, color: color.withOpacity(0.15)),
                child: Icon(icon, color: color, size: 22),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(n.title, style: TextStyle(fontWeight: n.isRead ? FontWeight.w600 : FontWeight.bold, color: context.appTextDark, fontSize: 14)),
                    SizedBox(height: 3),
                    Text(n.body, style: TextStyle(fontSize: 12, color: context.appTextGrey, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
              SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(time, style: TextStyle(fontSize: 11, color: context.appTextGrey)),
                  if (!n.isRead) ...[
                    SizedBox(height: 6),
                    Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: kDarkGreen)),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
