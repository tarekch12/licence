import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/app_scaffold.dart';
import 'package:licence/widgets/profile_header.dart';

class PublicProfileScreen extends StatelessWidget {
  const PublicProfileScreen({
    super.key,
    required this.user,
    required this.posts,
    required this.reviews,
    required this.onMessageTap,
  });

  final AppUser user;
  final List<JobPost> posts;
  final List<RatingReview> reviews;
  final VoidCallback onMessageTap;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: user.name,
      subtitle: user.role.name == 'poster' ? 'Employer profile' : 'Worker profile',
      actions: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.96),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: DzColors.border),
          ),
          child: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ),
      ],
      body: ListView(
        children: [
          ProfileHeader(user: user, onMessageTap: onMessageTap),
          const SizedBox(height: 16),
          _PublicSectionTitle(title: user.role.name == 'poster' ? 'Posts' : 'Work'),
          const SizedBox(height: 10),
          if (posts.isEmpty)
            const _PublicEmptyCard(message: 'No posts to show yet.')
          else
            ...posts.take(4).map((post) => _PublicPostPreview(post: post)),
          const SizedBox(height: 16),
          const _PublicSectionTitle(title: 'Reviews'),
          const SizedBox(height: 10),
          ...reviews.take(3).map((review) => _PublicReviewCard(review: review)),
          const SizedBox(height: 24),
        ],
      ),
    );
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
                label: Text(post.location),
              ),
              if (post.salary != null)
                Chip(
                  avatar: const Icon(Icons.payments_outlined, size: 16),
                  label: Text(post.salary!),
                ),
              ...post.skills.take(2).map(
                    (skill) => Chip(
                      avatar: const Icon(Icons.category_outlined, size: 16),
                      label: Text(skill),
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
                review.dateLabel,
                style: const TextStyle(color: DzColors.muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.comment,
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
