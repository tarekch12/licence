import 'package:flutter/material.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/theme/app_theme.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key, this.notifications = const []});

  final List<AppNotificationItem> notifications;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardColor;
    final borderColor = isDark ? DzColors.borderDark : DzColors.border;
    final mutedColor =
        theme.textTheme.bodyMedium?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
    final textColor =
        theme.textTheme.bodyLarge?.color ??
        (isDark ? DzColors.textDark : DzColors.text);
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
                    style: TextStyle(color: mutedColor, fontSize: 14),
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
                            ? surfaceColor
                            : DzColors.primary.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              MockSocialData.notificationIcon(item.type),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  strings.translateNotificationTitle(
                                    item.title,
                                  ),
                                  style: TextStyle(
                                    color: textColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  strings.translateNotificationSubtitle(
                                    item.subtitle,
                                  ),
                                  style: TextStyle(
                                    color: mutedColor,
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
                            style: TextStyle(color: mutedColor, fontSize: 12),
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
