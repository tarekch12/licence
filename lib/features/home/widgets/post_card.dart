import 'package:flutter/material.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/job_application.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/theme/app_theme.dart';
import 'package:khadamati/features/home/widgets/image_carousel.dart';
import 'package:khadamati/features/location/widgets/map_location_link.dart';

class PostCard extends StatelessWidget {
  const PostCard({
    super.key,
    required this.post,
    required this.viewerId,
    required this.viewerRole,
    this.viewerApplicationStatus,
    required this.onLike,
    required this.onSave,
    required this.onApplyTap,
    required this.onCommentTap,
    required this.onMessageTap,
    required this.onEmployerTap,
    this.onEditTap,
    this.onDeleteTap,
  });

  final JobPost post;
  final String viewerId;
  final AccountType viewerRole;
  final ApplicationStatus? viewerApplicationStatus;
  final VoidCallback onLike;
  final VoidCallback onSave;
  final VoidCallback onApplyTap;
  final VoidCallback onCommentTap;
  final VoidCallback onMessageTap;
  final VoidCallback onEmployerTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;

  Future<void> _showMenu(
    BuildContext context, {
    required bool canMessage,
    required bool canSave,
    required bool canLike,
    required bool canEdit,
    required bool canDelete,
  }) async {
    if (!canMessage && !canSave && !canLike && !canEdit && !canDelete) {
      return;
    }

    final strings = appStringsOf(context);
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final sheetTheme = Theme.of(context);
        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: sheetTheme.cardColor,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (canMessage)
                ListTile(
                  leading: const Icon(Icons.send_rounded),
                  title: Text(
                    strings.sendMessage,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, 'message'),
                ),
              if (canSave)
                ListTile(
                  leading: Icon(
                    post.isSaved
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                  ),
                  title: Text(
                    post.isSaved ? strings.saved : strings.savePost,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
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
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, 'like'),
                ),
              if (canEdit)
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(
                    strings.editPost,
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  onTap: () => Navigator.pop(context, 'edit'),
                ),
              if (canDelete)
                ListTile(
                  leading: const Icon(
                    Icons.delete_outline_rounded,
                    color: DzColors.danger,
                  ),
                  title: Text(
                    strings.deletePost,
                    style: const TextStyle(color: DzColors.danger),
                  ),
                  onTap: () => Navigator.pop(context, 'delete'),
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
    } else if (action == 'edit') {
      onEditTap?.call();
    } else if (action == 'delete') {
      onDeleteTap?.call();
    }
  }

  String _applicationStatusLabel(BuildContext context) {
    final strings = appStringsOf(context);
    switch (viewerApplicationStatus) {
      case ApplicationStatus.accepted:
        return strings.acceptedStatus;
      case ApplicationStatus.completed:
        return strings.completedStatus;
      case ApplicationStatus.pending:
        return strings.pendingStatus;
      case null:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = theme.cardColor;
    final textColor =
        theme.textTheme.bodyLarge?.color ??
        (isDark ? DzColors.textDark : DzColors.text);
    final mutedColor =
        theme.textTheme.bodyMedium?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
    final secondaryTextColor =
        theme.textTheme.bodySmall?.color ??
        (isDark ? DzColors.mutedDark : DzColors.muted);
    final accentTagColor = theme.colorScheme.primary.withOpacity(0.16);
    final infoBorderColor = theme.dividerColor;
    final actionDisabledColor = theme.colorScheme.onSurface.withOpacity(0.12);
    final displayTags = post.skills.take(4).toList(growable: false);
    final isOwnPost =
        viewerId.trim().isNotEmpty && viewerId == post.employer.id;
    final canMessage = viewerRole == AccountType.candidate && !isOwnPost;
    final hasApplicationStatus = viewerApplicationStatus != null;
    final canApply =
        viewerRole == AccountType.candidate &&
        !isOwnPost &&
        !hasApplicationStatus;
    final canSave = viewerRole == AccountType.candidate && !isOwnPost;
    final canLike = viewerRole == AccountType.candidate && !isOwnPost;
    final canEdit = viewerRole == AccountType.poster && isOwnPost;
    final canDelete = viewerRole == AccountType.poster && isOwnPost;
    final canOpenComments = isOwnPost;
    final hasMenuActions =
        canMessage || canSave || canLike || canEdit || canDelete;
    final primaryTag = post.skills.isNotEmpty
        ? strings.translateCanonicalValue(post.skills.first)
        : strings.service;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: surfaceColor,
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
                        style: TextStyle(
                          color: textColor,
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
                            text: strings.translateTimeLabel(
                              post.postedAtLabel,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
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
                    canEdit: canEdit,
                    canDelete: canDelete,
                  ),
                  icon: Icon(Icons.more_vert_rounded, color: mutedColor),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Text(
            post.title,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            post.description,
            style: TextStyle(color: mutedColor, fontSize: 15, height: 1.45),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: infoBorderColor),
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
                        color: accentTagColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        strings.translateCanonicalValue(tag),
                        style: TextStyle(
                          color: theme.colorScheme.primary,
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
            ImageCarousel(imageUrls: post.imageUrls, height: 220),
          ],
          if (hasApplicationStatus) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.colorScheme.primary.withOpacity(0.24),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.verified_outlined,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      strings.applicationStatusLine(
                        _applicationStatusLabel(context),
                      ),
                      style: TextStyle(
                        color: theme.colorScheme.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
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
                    side: BorderSide(color: infoBorderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: Icon(Icons.mode_comment_outlined, color: mutedColor),
                  label: Text(
                    strings.comments,
                    style: TextStyle(
                      color: textColor,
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
                        side: BorderSide(color: infoBorderColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: Icon(
                        Icons.chat_bubble_outline_rounded,
                        color: mutedColor,
                      ),
                      label: Text(
                        strings.sendMessage,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: canApply ? onApplyTap : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: canApply
                            ? DzColors.primary
                            : actionDisabledColor,
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: Icon(
                        Icons.send_rounded,
                        color: theme.colorScheme.onPrimary,
                      ),
                      label: Text(
                        hasApplicationStatus
                            ? _applicationStatusLabel(context)
                            : strings.applyNow,
                        style: TextStyle(
                          color: theme.colorScheme.onPrimary,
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
  const _MetaText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final secondaryTextColor =
        theme.textTheme.bodySmall?.color ??
        (theme.brightness == Brightness.dark
            ? DzColors.mutedDark
            : DzColors.muted);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: secondaryTextColor),
        const SizedBox(width: 4),
        Text(
          text,
          style:
              theme.textTheme.bodySmall?.copyWith(
                color: secondaryTextColor,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ) ??
              TextStyle(
                color: secondaryTextColor,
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
    final theme = Theme.of(context);
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final textTheme = theme.textTheme;
    final borderColor = theme.dividerColor;
    final secondaryTextColor =
        textTheme.bodySmall?.color ??
        (theme.brightness == Brightness.dark
            ? DzColors.mutedDark
            : DzColors.muted);
    final primaryTextColor =
        textTheme.bodyLarge?.color ??
        (theme.brightness == Brightness.dark
            ? DzColors.textDark
            : DzColors.text);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: showDivider
            ? Border(right: BorderSide(color: borderColor))
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  maxLines: isArabic ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      textTheme.bodySmall?.copyWith(
                        color: secondaryTextColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ) ??
                      TextStyle(
                        color: secondaryTextColor,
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
              textStyle:
                  textTheme.bodyLarge?.copyWith(
                    color: primaryTextColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ) ??
                  TextStyle(
                    color: primaryTextColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
            )
          else
            Text(
              value,
              maxLines: isArabic ? 2 : 1,
              overflow: TextOverflow.ellipsis,
              style:
                  textTheme.bodyLarge?.copyWith(
                    color: primaryTextColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ) ??
                  TextStyle(
                    color: primaryTextColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
            ),
        ],
      ),
    );
  }
}
