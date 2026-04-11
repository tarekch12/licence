import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/apply_button.dart';
import 'package:licence/widgets/image_carousel.dart';
import 'package:licence/widgets/post_actions.dart';

class PostCard extends StatefulWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.viewerType,
    required this.onLike,
    required this.onSave,
    required this.onCommentTap,
    required this.onMessageTap,
    required this.onEmployerTap,
    required this.onShare,
    required this.onReport,
    required this.onApply,
  });

  final JobPost post;
  final AccountType viewerType;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onCommentTap;
  final VoidCallback onMessageTap;
  final VoidCallback onEmployerTap;
  final VoidCallback onShare;
  final VoidCallback onReport;
  final VoidCallback onApply;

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

  Future<void> _showMenu() async {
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
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.send_rounded),
                title: const Text('Send Message'),
                onTap: () => Navigator.pop(context, 'message'),
              ),
              ListTile(
                leading: Icon(
                  widget.post.isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
                title: const Text('Save Post'),
                onTap: () => Navigator.pop(context, 'save'),
              ),
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text('Report Post'),
                onTap: () => Navigator.pop(context, 'report'),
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
    } else if (action == 'report') {
      widget.onReport();
    }
  }

  @override
  Widget build(BuildContext context) {
    final post = widget.post;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: DzColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140F172A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: widget.onEmployerTap,
                child: CircleAvatar(
                  radius: 22,
                  backgroundImage: NetworkImage(post.employer.avatarUrl),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: widget.onEmployerTap,
                  borderRadius: BorderRadius.circular(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.employer.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: DzColors.text,
                        ),
                      ),
                      Text(
                        '${post.location} / ${post.postedAtLabel}',
                        style: const TextStyle(
                          color: DzColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                onPressed: _showMenu,
                icon: const Icon(Icons.more_horiz_rounded),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            post.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: DzColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            post.description,
            style: const TextStyle(
              fontSize: 14,
              height: 1.45,
              color: DzColors.text,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...post.skills.map((skill) => Chip(label: Text(skill))),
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
            const SizedBox(height: 14),
            ImageCarousel(imageUrls: post.imageUrls),
          ],
          const SizedBox(height: 12),
          PostActions(
            isLiked: post.isLiked,
            isSaved: post.isSaved,
            likeCount: post.likeCount,
            commentCount: post.commentCount,
            onLike: widget.onLike,
            onComment: widget.onCommentTap,
            onSave: widget.onSave,
            onShare: widget.onShare,
            likeAnimation: _likeController,
          ),
          if (widget.viewerType == AccountType.candidate) ...[
            const SizedBox(height: 8),
            ApplyButton(
              isApplied: post.isApplied,
              onPressed: widget.onApply,
            ),
          ],
        ],
      ),
    );
  }
}
