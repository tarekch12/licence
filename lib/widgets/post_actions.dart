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
    required this.onSave,
    required this.onShare,
    required this.likeAnimation,
  });

  final bool isLiked;
  final bool isSaved;
  final int likeCount;
  final int commentCount;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onSave;
  final VoidCallback onShare;
  final Animation<double> likeAnimation;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ScaleTransition(
          scale: likeAnimation,
          child: IconButton(
            onPressed: onLike,
            icon: Icon(
              isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isLiked ? DzColors.danger : DzColors.text,
            ),
          ),
        ),
        Text(
          '$likeCount',
          style: const TextStyle(
            color: DzColors.text,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: onComment,
          icon: const Icon(Icons.mode_comment_outlined),
        ),
        Text(
          '$commentCount',
          style: const TextStyle(
            color: DzColors.text,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: onShare,
          icon: const Icon(Icons.outbox_outlined),
        ),
        IconButton(
          onPressed: onSave,
          icon: Icon(
            isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          ),
        ),
      ],
    );
  }
}
