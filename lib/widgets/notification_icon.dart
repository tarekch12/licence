import 'package:flutter/material.dart';
import 'package:licence/theme/dz_theme.dart';

class NotificationIcon extends StatelessWidget {
  const NotificationIcon({
    super.key,
    required this.unreadCount,
    required this.onTap,
  });

  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 48,
          height: 48,
          margin: const EdgeInsets.only(left: 8),
          decoration: BoxDecoration(
            gradient: DzGradients.soft,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DzColors.border),
            boxShadow: DzShadows.card,
          ),
          child: IconButton(
            onPressed: onTap,
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: DzColors.primaryDark,
            ),
          ),
        ),
        if (unreadCount > 0)
          Positioned(
            top: -2,
            right: -2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: DzColors.danger,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Text(
                unreadCount > 9 ? '9+' : '$unreadCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
