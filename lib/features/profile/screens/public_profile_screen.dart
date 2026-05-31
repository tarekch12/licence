import 'package:flutter/material.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/theme/app_theme.dart';
import 'package:khadamati/features/location/widgets/map_location_link.dart';
import 'package:khadamati/features/signal/widgets/signal_button.dart';
import 'package:url_launcher/url_launcher.dart';

class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({
    super.key,
    required this.user,
    required this.posts,
    required this.reviews,
    this.onMessageTap,
  });

  final AppUser user;
  final List<JobPost> posts;
  final List<RatingReview> reviews;
  final VoidCallback? onMessageTap;

  List<String> get _profileTags {
    final source = user.role == AccountType.poster
        ? (user.domain.trim().isEmpty ? user.skills : <String>[user.domain])
        : (user.categories.isNotEmpty ? user.categories : user.skills);
    return source
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  String _cvFileLabel(String? value) {
    final normalizedValue = value?.trim() ?? '';
    if (normalizedValue.isEmpty) {
      return '';
    }
    final rawPath = normalizedValue.split('?').first;
    final lastSegment = rawPath.split('/').last;
    final decoded = _safeDecodeUriComponent(
      lastSegment,
    ).replaceAll('%2F', '/').replaceAll('%2f', '/').split('/').last;
    final parts = decoded.split('_');
    if (parts.length > 1 && RegExp(r'^\d+$').hasMatch(parts.first)) {
      return parts.sublist(1).join('_');
    }
    return decoded;
  }

  String _safeDecodeUriComponent(String value) {
    try {
      return Uri.decodeComponent(value);
    } on FormatException {
      return value;
    }
  }

  Future<void> _openCv(BuildContext context) async {
    final cvValue = user.cvFile?.trim() ?? '';
    if (cvValue.isEmpty) {
      return;
    }

    final uri = Uri.tryParse(cvValue);
    if (uri == null) {
      return;
    }

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!context.mounted || opened) {
      return;
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(appStringsOf(context).unableOpenMapsNow)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final surfaceColor = theme.cardColor;
    final softFillColor = colorScheme.surfaceContainerHighest;
    final borderColor = theme.dividerColor;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final visiblePosts = posts
        .where((post) => post.employer.id == user.id)
        .take(3)
        .toList(growable: false);
    final profileTags = _profileTags;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: DzColors.primary,
            expandedHeight: MediaQuery.of(context).size.height * 0.38,
            pinned: true,
            leading: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
            ),
            actions: [
              if (onMessageTap != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: IconButton(
                    onPressed: onMessageTap,
                    icon: const Icon(Icons.send_rounded),
                  ),
                ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 26, 24, 32),
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _AvatarBadge(user: user),

                        const SizedBox(height: 14),

                        Text(
                          user.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),

                        const SizedBox(height: 8),

                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 280),
                          child: Text(
                            user.role == AccountType.poster
                                ? strings.employerProfileSubtitle
                                : strings.workerProfileSubtitle,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xDDE8F0FF),
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        SizedBox(
                          width: double.infinity,
                          child: MapLocationLink(
                            location: user.location,
                            mainAxisSize: MainAxisSize.max,
                            maxWidth: MediaQuery.of(context).size.width * 0.7,
                            maxLines: 2,
                            textStyle: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            iconColor: Colors.white,
                          ),
                        ),

                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Transform.translate(
              offset: const Offset(0, -22),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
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
                          if (isArabic)
                            Column(
                              children: [
                                _MetricTile(
                                  label: strings.age,
                                  value: '${user.age}',
                                ),
                                const SizedBox(height: 12),
                                _MetricTile(
                                  label: strings.experience,
                                  value: user.experience.trim().isEmpty
                                      ? '--'
                                      : strings.translateExperience(
                                          user.experience,
                                        ),
                                ),
                              ],
                            )
                          else
                            Row(
                              children: [
                                Expanded(
                                  child: _MetricTile(
                                    label: strings.age,
                                    value: '${user.age}',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _MetricTile(
                                    label: strings.experience,
                                    value: user.experience.trim().isEmpty
                                        ? '--'
                                        : strings.translateExperience(
                                            user.experience,
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          if (profileTags.isNotEmpty) ...[
                            const SizedBox(height: 22),
                            _SectionTitle(title: strings.skills),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: profileTags
                                  .map(
                                    (tag) => _TagChip(
                                      label: strings.translateCanonicalValue(
                                        tag,
                                      ),
                                    ),
                                  )
                                  .toList(growable: false),
                            ),
                          ],
                          const SizedBox(height: 22),
                          _SectionTitle(title: strings.contact),
                          const SizedBox(height: 12),
                          _InfoCard(
                            icon: Icons.alternate_email_rounded,
                            label: strings.emailAddress,
                            value: user.email.trim().isEmpty
                                ? '--'
                                : user.email.trim(),
                          ),
                          const SizedBox(height: 10),
                          _InfoCard(
                            icon: Icons.call_outlined,
                            label: strings.contact,
                            value: user.phone.trim().isEmpty
                                ? '--'
                                : user.phone.trim(),
                          ),
                          if (user.role == AccountType.poster &&
                              user.companyName.trim().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _InfoCard(
                              icon: Icons.business_outlined,
                              label: strings.companyName,
                              value: user.companyName.trim(),
                            ),
                          ],
                          if (user.role == AccountType.poster &&
                              user.domain.trim().isNotEmpty) ...[
                            const SizedBox(height: 10),
                            _InfoCard(
                              icon: Icons.apartment_outlined,
                              label: strings.domain,
                              value: strings.translateCanonicalValue(
                                user.domain,
                              ),
                            ),
                          ],
                          if (user.cvFile?.trim().isNotEmpty ?? false) ...[
                            const SizedBox(height: 22),
                            _SectionTitle(title: strings.workerCv),
                            const SizedBox(height: 12),
                            _InfoActionCard(
                              icon: Icons.picture_as_pdf_rounded,
                              label: strings.workerCv,
                              value: _cvFileLabel(user.cvFile),
                              actionLabel: strings.viewProfile,
                              onTap: () => _openCv(context),
                            ),
                          ],
                          if (user.role == AccountType.poster &&
                              visiblePosts.isNotEmpty) ...[
                            const SizedBox(height: 22),
                            _SectionTitle(title: strings.activePosts),
                            const SizedBox(height: 12),
                            ...visiblePosts.map(
                              (post) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _PublicPostCard(post: post),
                              ),
                            ),
                          ],
                          if (onMessageTap != null) ...[
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: onMessageTap,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: DzColors.primary,
                                      minimumSize: const Size(
                                        double.infinity,
                                        54,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(18),
                                      ),
                                    ),
                                    icon: const Icon(Icons.send_rounded),
                                    label: Text(strings.sendMessage),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SignalButton(targetUser: user, showLabel: true),
                              ],
                            ),
                          ] else ...[
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: SignalButton(
                                targetUser: user,
                                showLabel: true,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarBadge extends StatelessWidget {
  const _AvatarBadge({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatarUrl = user.avatarUrl.trim();
    final hasValidAvatar =
        avatarUrl.isNotEmpty &&
        Uri.tryParse(avatarUrl)?.hasAbsolutePath == true;

    return Container(
      width: 110,
      height: 110,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: theme.colorScheme.onPrimary.withOpacity(0.24),
          width: 2,
        ),
      ),
      child: CircleAvatar(
        backgroundColor: theme.colorScheme.surface,
        foregroundImage: hasValidAvatar ? NetworkImage(avatarUrl) : null,
        onForegroundImageError: (exception, stackTrace) {},
        child: !hasValidAvatar
            ? const Icon(
                Icons.person_rounded,
                size: 48,
                color: DzColors.primary,
              )
            : null,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF171C23),
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style:
                textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ) ??
                TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Color(0xFF171C23),
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: DzColors.primary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: DzColors.primary.withOpacity(0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: DzColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style:
                      textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ) ??
                      TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      textTheme.bodyLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ) ??
                      TextStyle(
                        color: colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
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

class _InfoActionCard extends StatelessWidget {
  const _InfoActionCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: DzColors.primary.withOpacity(0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: DzColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        color: Color(0xFF7A8395),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      value,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF171C23),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                actionLabel,
                style:
                    textTheme.bodySmall?.copyWith(
                      color: DzColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ) ??
                    const TextStyle(
                      color: DzColors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PublicPostCard extends StatelessWidget {
  const _PublicPostCard({required this.post});

  final JobPost post;

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            post.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style:
                textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ) ??
                TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          MapLocationLink(
            location: post.location,
            mainAxisSize: MainAxisSize.max,
            maxWidth: double.infinity,
            textStyle:
                textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ) ??
                TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
          ),
          if (post.skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: post.skills
                  .take(3)
                  .map(
                    (skill) =>
                        _TagChip(label: strings.translateCanonicalValue(skill)),
                  )
                  .toList(growable: false),
            ),
          ],
        ],
      ),
    );
  }
}
