import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/image_carousel.dart';

class PostCard extends StatefulWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.onLike,
    required this.onSave,
    required this.onCommentTap,
    required this.onMessageTap,
    required this.onEmployerTap,
  });

  final JobPost post;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onCommentTap;
  final VoidCallback onMessageTap;
  final VoidCallback onEmployerTap;

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> with SingleTickerProviderStateMixin {
  late final AnimationController _likeController;

  @override
  void initState() {
    super.initState();
    _likeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      lowerBound: 0.92,
      upperBound: 1.18,
      value: 1,
    );
  }

  @override
  void didUpdateWidget(covariant PostCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.post.isLiked && widget.post.isLiked) {
      _likeController.forward().then((_) => _likeController.reverse());
    }
  }

  @override
  void dispose() {
    _likeController.dispose();
    super.dispose();
  }

  void _showMenu() async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: DzShadows.floating,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.send_rounded),
                title: const Text('Send message'),
                onTap: () => Navigator.pop(context, 'message'),
              ),
              ListTile(
                leading: Icon(
                  widget.post.isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
                title: Text(widget.post.isSaved ? 'Saved' : 'Save post'),
                onTap: () => Navigator.pop(context, 'save'),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) {
      return;
    }

    if (action == 'message') {
      widget.onMessageTap();
    } else if (action == 'save') {
      widget.onSave();
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.97),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: DzColors.border),
        boxShadow: DzShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: widget.onEmployerTap,
                child: Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    gradient: DzGradients.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: CircleAvatar(
                    radius: 22,
                    backgroundImage: NetworkImage(post.employer.avatarUrl),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: widget.onEmployerTap,
                  borderRadius: BorderRadius.circular(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.employer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${post.location} / ${post.postedAtLabel}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: _showMenu,
                style: IconButton.styleFrom(
                  backgroundColor: DzColors.softFill,
                ),
                icon: const Icon(Icons.more_horiz_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              gradient: DzGradients.soft,
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Featured opportunity',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: DzColors.primaryDark,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            post.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(fontSize: 22),
          ),
          const SizedBox(height: 8),
          Text(
            post.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...post.skills
                  .take(3)
                  .map((skill) => Chip(label: Text(skill))),
              Chip(
                avatar: const Icon(Icons.location_on_outlined, size: 16),
                label: Text(post.location),
              ),
              if (post.salary != null)
                Chip(
                  avatar: const Icon(Icons.payments_outlined, size: 16),
                  label: Text(post.salary!),
                ),
            ],
          ),
          if (post.imageUrls.isNotEmpty) ...[
            const SizedBox(height: 16),
            ImageCarousel(imageUrls: post.imageUrls),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: DzColors.softFill,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                ScaleTransition(
                  scale: _likeController,
                  child: IconButton(
                    onPressed: widget.onLike,
                    icon: Icon(
                      post.isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: post.isLiked ? DzColors.danger : DzColors.text,
                    ),
                  ),
                ),
                Text(
                  '${post.likeCount}',
                  style: const TextStyle(
                    color: DzColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: widget.onCommentTap,
                  icon: const Icon(Icons.mode_comment_outlined),
                ),
                Text(
                  '${post.commentCount}',
                  style: const TextStyle(
                    color: DzColors.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                FilledButton.tonalIcon(
                  onPressed: widget.onMessageTap,
                  icon: const Icon(Icons.send_rounded, size: 18),
                  label: const Text('Message'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0x153B82F6),
                    foregroundColor: DzColors.primaryDark,
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: widget.onSave,
                  icon: Icon(
                    post.isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
