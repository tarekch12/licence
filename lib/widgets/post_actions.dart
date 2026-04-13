import 'package:flutter/material.dart';
import 'package:licence/theme/dz_theme.dart';

class PostActions extends StatelessWidget {
  const PostActions({
    super.key,
    required this.isLiked,
    required this.isSaved,
    required this.likeCount,
    required this.commentCount,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    required this.onSave,
  });

  final bool isLiked;
  final bool isSaved;
  final int likeCount;
  final int commentCount;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _ActionButton(
          icon: isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          color: isLiked ? DzColors.danger : DzColors.text,
          label: '$likeCount',
          onTap: onLike,
          animate: isLiked,
        ),
        const SizedBox(width: 6),
        _ActionButton(
          icon: Icons.mode_comment_outlined,
          label: '$commentCount',
          onTap: onComment,
        ),
        const Spacer(),
        _ActionButton(
          icon: Icons.share_outlined,
          onTap: onShare,
        ),
        const SizedBox(width: 6),
        _ActionButton(
          icon: isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          onTap: onSave,
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.onTap,
    this.label,
    this.color,
    this.animate = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? label;
  final Color? color;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final iconWidget = AnimatedScale(
      scale: animate ? 1.08 : 1,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: Icon(icon, size: 20, color: color ?? DzColors.text),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              iconWidget,
              if (label != null) ...[
                const SizedBox(width: 6),
                Text(
                  label!,
                  style: const TextStyle(
                    color: DzColors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
