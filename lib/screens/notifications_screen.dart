import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/providers/language_providers.dart';
import 'package:licence/theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.notifications,
  });

  final List<AppNotificationItem> notifications;

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.notificationsTitle)),
      body: Stack(
        children: [
          const DzBackground(),
          notifications.isEmpty
              ? Center(
                  child: Text(
                    strings.noNotificationsYet,
                    style: const TextStyle(
                      color: DzColors.muted,
                      fontSize: 14,
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = notifications[index];
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: item.isRead
                            ? Colors.white.withOpacity(0.88)
                            : const Color(0x142563EB),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: DzColors.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(MockSocialData.notificationIcon(item.type)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.translateNotificationTitle(item.title),
                                  style: const TextStyle(
                                    color: DzColors.text,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  strings.translateNotificationSubtitle(
                                    item.subtitle,
                                  ),
                                  style: const TextStyle(
                                    color: DzColors.muted,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            strings.translateTimeLabel(item.timeLabel),
                            style: const TextStyle(
                              color: DzColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
