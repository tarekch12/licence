import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/notification_item.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.notifications,
    required this.onMarkAsRead,
    required this.onDelete,
  });

  final List<AppNotificationItem> notifications;
  final ValueChanged<String> onMarkAsRead;
  final ValueChanged<String> onDelete;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<AppNotificationItem> _items;

  @override
  void initState() {
    super.initState();
    _items = List<AppNotificationItem>.from(widget.notifications);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: Stack(
        children: [
          const DzBackground(),
          _items.isEmpty
              ? const Center(
                  child: Text(
                    'No notifications yet.',
                    style: TextStyle(
                      color: DzColors.muted,
                      fontSize: 14,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = _items[index];
                    return NotificationItem(
                      item: item,
                      onMarkAsRead: () {
                        setState(() {
                          _items = _items.map((entry) {
                            return entry.id == item.id
                                ? entry.copyWith(isRead: true)
                                : entry;
                          }).toList();
                        });
                        widget.onMarkAsRead(item.id);
                      },
                      onDelete: () {
                        setState(() {
                          _items = _items.where((entry) => entry.id != item.id).toList();
                        });
                        widget.onDelete(item.id);
                      },
                    );
                  },
                ),
        ],
      ),
    );
  }
}
