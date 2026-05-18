import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/providers/language_providers.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/map_location_link.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.viewerId,
    required this.viewerRole,
    required this.onLike,
    required this.onSave,
    required this.onApplyTap,
    required this.onCommentTap,
    required this.onMessageTap,
    required this.onEmployerTap,
  });

  final JobPost post;
  final String viewerId;
  final AccountType viewerRole;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onApplyTap;
  final VoidCallback onCommentTap;
  final VoidCallback onMessageTap;
  final VoidCallback onEmployerTap;

  Future<void> _showMenu(
    BuildContext context, {
    required bool canMessage,
    required bool canSave,
    required bool canLike,
  }) async {
    if (!canMessage && !canSave && !canLike) {
      return;
    }

    final strings = appStringsOf(context);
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
              if (canMessage)
                ListTile(
                  leading: const Icon(Icons.send_rounded),
                  title: Text(strings.sendMessage),
                  onTap: () => Navigator.pop(context, 'message'),
                ),
              if (canSave)
                ListTile(
                  leading: Icon(
                    post.isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                  ),
                  title: Text(post.isSaved ? strings.saved : strings.savePost),
                  onTap: () => Navigator.pop(context, 'save'),
                ),
              if (canLike)
                ListTile(
                  leading: Icon(
                    post.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: post.isLiked ? DzColors.danger : null,
                  ),
                  title: Text(
                    post.isLiked ? strings.interested : strings.markInterested,
                  ),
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

  bool get _isUrgent {
    return post.postedAtLabel == 'Now' ||
        post.postedAtLabel.contains('m') ||
        post.postedAtLabel.contains('h');
  }

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final displayTags = post.skills.take(4).toList(growable: false);
    final isOwnPost = viewerId.trim().isNotEmpty && viewerId == post.employer.id;
    final canMessage = viewerRole == AccountType.candidate && !isOwnPost;
    final canApply = viewerRole == AccountType.candidate && !isOwnPost;
    final canSave = viewerRole == AccountType.candidate && !isOwnPost;
    final canLike = viewerRole == AccountType.candidate && !isOwnPost;
    final canOpenComments = isOwnPost;
    final hasMenuActions = canMessage || canSave || canLike;
    final badgeLabel = strings.urgent;
    final badgeBackground = const Color(0xFFEAF2FF);
    final badgeColor = DzColors.primary;
    final primaryTag = post.skills.isNotEmpty
        ? strings.translateCanonicalValue(post.skills.first)
        : strings.service;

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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          MapLocationLink(
                            location: post.location,
                            mainAxisSize: MainAxisSize.max,
                            maxWidth: double.infinity,
                          ),
                          const SizedBox(height: 4),
                          _MetaText(
                            icon: Icons.schedule_rounded,
                            text: strings.translateTimeLabel(post.postedAtLabel),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              if (_isUrgent)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.bolt_rounded,
                        size: 16,
                        color: badgeColor,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        badgeLabel,
                        style: TextStyle(
                          color: badgeColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              if (hasMenuActions) ...[
                const SizedBox(width: 6),
                IconButton(
                  onPressed: () => _showMenu(
                    context,
                    canMessage: canMessage,
                    canSave: canSave,
                    canLike: canLike,
                  ),
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: Color(0xFF596172),
                  ),
                ),
              ],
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
                    label: strings.category,
                    value: primaryTag,
                    showDivider: true,
                  ),
                ),
                Expanded(
                  child: _InfoCell(
                    icon: Icons.payments_outlined,
                    label: strings.budget,
                    value: post.salary ?? strings.negotiable,
                    showDivider: true,
                  ),
                ),
                Expanded(
                  child: _InfoCell(
                    icon: Icons.location_on_outlined,
                    label: strings.location,
                    value: post.location,
                    showDivider: false,
                    locationValue: post.location,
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
                        strings.translateCanonicalValue(tag),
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
          if (canMessage || canApply || canOpenComments) ...[
            const SizedBox(height: 16),
            if (canOpenComments && !canMessage && !canApply)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onCommentTap,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    side: const BorderSide(color: Color(0xFFBEC7D6)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: const Icon(
                    Icons.mode_comment_outlined,
                    color: Color(0xFF3F4859),
                  ),
                  label: Text(
                    strings.comments,
                    style: const TextStyle(
                      color: Color(0xFF232936),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              )
            else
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
                      label: Text(
                        strings.sendMessage,
                        style: const TextStyle(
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
                      onPressed: onApplyTap,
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
                      label: Text(
                        strings.applyNow,
                        style: const TextStyle(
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
    this.locationValue,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;
  final String? locationValue;

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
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
                  maxLines: isArabic ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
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
          if (locationValue != null)
            MapLocationLink(
              location: locationValue!,
              icon: null,
              mainAxisSize: MainAxisSize.max,
              maxWidth: double.infinity,
              maxLines: isArabic ? 3 : 2,
              textStyle: const TextStyle(
                color: Color(0xFF171C23),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            )
          else
            Text(
              value,
              maxLines: isArabic ? 2 : 1,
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
