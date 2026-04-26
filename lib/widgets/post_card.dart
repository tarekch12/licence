import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';

class PostCard extends StatelessWidget {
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

  Future<void> _showMenu(BuildContext context) async {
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
                title: const Text('Send message'),
                onTap: () => Navigator.pop(context, 'message'),
              ),
              ListTile(
                leading: Icon(
                  post.isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
                title: Text(post.isSaved ? 'Saved' : 'Save post'),
                onTap: () => Navigator.pop(context, 'save'),
              ),
              ListTile(
                leading: Icon(
                  post.isLiked
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: post.isLiked ? DzColors.danger : null,
                ),
                title: Text(post.isLiked ? 'Interested' : 'Mark interested'),
                onTap: () => Navigator.pop(context, 'like'),
              ),
            ],
          ),
        );
      },
    );

    if (action == 'message') {
      onMessageTap();
    } else if (action == 'save') {
      onSave();
    } else if (action == 'like') {
      onLike();
    }
  }

  String get _badgeLabel {
    if (post.postedAtLabel == 'Now') {
      return 'Urgent';
    }
    if (post.postedAtLabel.contains('m') || post.postedAtLabel.contains('h')) {
      return 'Urgent';
    }
    return 'New';
  }

  Color get _badgeBackground {
    return _badgeLabel == 'Urgent'
        ? const Color(0xFFEAF2FF)
        : const Color(0xFFE8FAEE);
  }

  Color get _badgeColor {
    return _badgeLabel == 'Urgent'
        ? DzColors.primary
        : const Color(0xFF28A164);
  }

  String get _primaryTag {
    return post.skills.isNotEmpty ? post.skills.first : 'Service';
  }

  @override
  Widget build(BuildContext context) {
    final displayTags = post.skills.take(4).toList(growable: false);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120F172A),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: onEmployerTap,
                child: CircleAvatar(
                  radius: 24,
                  backgroundImage: NetworkImage(post.employer.avatarUrl),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: onEmployerTap,
                  borderRadius: BorderRadius.circular(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.employer.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF171C23),
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MetaText(
                            icon: Icons.location_on_outlined,
                            text: post.location,
                          ),
                          _MetaText(
                            icon: Icons.schedule_rounded,
                            text: post.postedAtLabel,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _badgeBackground,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _badgeLabel == 'Urgent'
                          ? Icons.bolt_rounded
                          : Icons.auto_awesome_rounded,
                      size: 16,
                      color: _badgeColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _badgeLabel,
                      style: TextStyle(
                        color: _badgeColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: () => _showMenu(context),
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: Color(0xFF596172),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            post.title,
            style: const TextStyle(
              color: Color(0xFF161B24),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            post.description,
            style: const TextStyle(
              color: Color(0xFF4E5667),
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE6EAF1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _InfoCell(
                    icon: Icons.category_outlined,
                    label: 'Category',
                    value: _primaryTag,
                    showDivider: true,
                  ),
                ),
                Expanded(
                  child: _InfoCell(
                    icon: Icons.payments_outlined,
                    label: 'Budget',
                    value: post.salary ?? 'Negotiable',
                    showDivider: true,
                  ),
                ),
                Expanded(
                  child: _InfoCell(
                    icon: Icons.location_on_outlined,
                    label: 'Location',
                    value: post.location,
                    showDivider: false,
                  ),
                ),
              ],
            ),
          ),
          if (displayTags.isNotEmpty) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: displayTags
                  .map(
                    (tag) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F5FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          color: DzColors.primary,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
          if (post.imageUrls.isNotEmpty) ...[
            const SizedBox(height: 14),
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: AspectRatio(
                    aspectRatio: 1.9,
                    child: Image.network(
                      post.imageUrls.first,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: const Color(0xFFE9EEF7),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.image_outlined,
                            color: Color(0xFF7A8395),
                            size: 34,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                if (post.imageUrls.length > 1)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x800F172A),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '1/${post.imageUrls.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onMessageTap,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    side: const BorderSide(color: Color(0xFFBEC7D6)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    color: Color(0xFF3F4859),
                  ),
                  label: const Text(
                    'Message',
                    style: TextStyle(
                      color: Color(0xFF232936),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onCommentTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: DzColors.primary,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(
                    Icons.send_rounded,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'Apply Now',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: const Color(0xFF7A8395),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            color: Color(0xFF7A8395),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _InfoCell extends StatelessWidget {
  const _InfoCell({
    required this.icon,
    required this.label,
    required this.value,
    required this.showDivider,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: showDivider
            ? const Border(
                right: BorderSide(color: Color(0xFFE6EAF1)),
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 18,
                color: DzColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF7A8395),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF171C23),
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
