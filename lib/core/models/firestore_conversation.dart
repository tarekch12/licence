import 'package:flutter/material.dart';
import 'package:khadamati/core/models/social_models.dart';

class FirestoreConversation {
  const FirestoreConversation({
    required this.id,
    required this.peer,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
    this.isPeerOnline = false,
  });

  final String id;
  final AppUser peer;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final int unreadCount;
  final bool isPeerOnline;

  String get timeLabel {
    final value = lastMessageAt;
    if (value == null) {
      return '';
    }

    final now = DateTime.now();
    if (DateUtils.isSameDay(now, value)) {
      final hour = value.hour.toString().padLeft(2, '0');
      final minute = value.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }

    final yesterday = now.subtract(const Duration(days: 1));
    if (DateUtils.isSameDay(yesterday, value)) {
      return 'Yesterday';
    }

    final difference = now.difference(value).inDays;
    if (difference < 7) {
      const weekdays = <String>[
        'Mon',
        'Tue',
        'Wed',
        'Thu',
        'Fri',
        'Sat',
        'Sun',
      ];
      return weekdays[value.weekday - 1];
    }

    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[value.month - 1]} ${value.day}';
  }
}
