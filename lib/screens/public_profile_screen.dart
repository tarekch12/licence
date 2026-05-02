import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/providers/language_providers.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/app_scaffold.dart';
import 'package:licence/widgets/map_location_link.dart';
import 'package:licence/widgets/profile_header.dart';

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

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    return AppScaffold(
      title: user.name,
      subtitle: user.role == AccountType.poster
          ? strings.employerProfileSubtitle
          : strings.workerProfileSubtitle,
      actions: [
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close_rounded),
        ),
      ],
      body: ListView(
        children: [
          ProfileHeader(user: user, onMessageTap: onMessageTap),
          const SizedBox(height: 16),
          if (user.cvFile?.trim().isNotEmpty ?? false) ...[
            _PublicSectionTitle(title: strings.workerCv),
            const SizedBox(height: 10),
            DzSurfaceCard(
              margin: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: DzColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _cvFileLabel(user.cvFile),
                      style: const TextStyle(
                        color: DzColors.text,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          _PublicSectionTitle(
            title: user.role == AccountType.poster
                ? strings.posts
                : strings.work,
          ),
          const SizedBox(height: 10),
          if (posts.isEmpty)
            _PublicEmptyCard(message: strings.noPostsToShowYet)
          else
            ...posts.take(4).map((post) => _PublicPostPreview(post: post)),
          const SizedBox(height: 16),
          _PublicSectionTitle(title: strings.reviews),
          const SizedBox(height: 10),
          ...reviews.take(3).map((review) => _PublicReviewCard(review: review)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  String _cvFileLabel(String? value) {
    final normalizedValue = value?.trim() ?? '';
    if (normalizedValue.isEmpty) {
      return '';
    }
    final rawPath = normalizedValue.split('?').first;
    final lastSegment = rawPath.split('/').last;
    final decoded = _safeDecodeUriComponent(lastSegment)
        .replaceAll('%2F', '/')
        .replaceAll('%2f', '/')
        .split('/')
        .last;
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
}

class _PublicSectionTitle extends StatelessWidget {
  const _PublicSectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: DzColors.text,
        fontSize: 18,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _PublicPostPreview extends StatelessWidget {
  const _PublicPostPreview({required this.post});

  final JobPost post;

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    return DzSurfaceCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            post.title,
            style: const TextStyle(
              color: DzColors.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.location_on_outlined, size: 16),
                label: MapLocationLink(
                  location: post.location,
                  icon: null,
                  textStyle: const TextStyle(fontSize: 14),
                ),
              ),
              if (post.salary != null)
                Chip(
                  avatar: const Icon(Icons.payments_outlined, size: 16),
                  label: Text(post.salary!),
                ),
              ...post.skills.take(2).map(
                    (skill) => Chip(
                      avatar: const Icon(Icons.category_outlined, size: 16),
                      label: Text(strings.translateCanonicalValue(skill)),
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PublicReviewCard extends StatelessWidget {
  const _PublicReviewCard({required this.review});

  final RatingReview review;

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    return DzSurfaceCard(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                review.author,
                style: const TextStyle(
                  color: DzColors.text,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Spacer(),
              Text(
                strings.translateTimeLabel(review.dateLabel),
                style: const TextStyle(color: DzColors.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            strings.translateReviewComment(review.comment),
            style: const TextStyle(color: DzColors.muted, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _PublicEmptyCard extends StatelessWidget {
  const _PublicEmptyCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DzSurfaceCard(
      child: Text(
        message,
        style: const TextStyle(color: DzColors.muted),
      ),
    );
  }
}
