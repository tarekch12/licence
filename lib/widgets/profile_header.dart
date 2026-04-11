import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/rating_stars.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.user,
    required this.onMessageTap,
    required this.onEditProfileTap,
    required this.onShareTap,
    required this.onMenuTap,
    required this.showCvSection,
    required this.canViewCv,
    required this.onCvTap,
  });

  final AppUser user;
  final VoidCallback onMessageTap;
  final VoidCallback onEditProfileTap;
  final VoidCallback onShareTap;
  final VoidCallback onMenuTap;
  final bool showCvSection;
  final bool canViewCv;
  final VoidCallback onCvTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: DzColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundImage: NetworkImage(user.avatarUrl),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: DzColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${user.age} yrs / ${user.location}',
                      style: const TextStyle(
                        color: DzColors.muted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        RatingStars(value: user.averageRating, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '${user.averageRating.toStringAsFixed(1)} (${user.ratingCount})',
                          style: const TextStyle(
                            color: DzColors.text,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onShareTap,
                icon: const Icon(Icons.outbox_outlined),
              ),
              IconButton(
                onPressed: onMenuTap,
                icon: const Icon(Icons.more_horiz_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: user.skills
                .map(
                  (skill) => Chip(
                    label: Text(skill),
                    avatar:
                        const Icon(Icons.workspace_premium_outlined, size: 16),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _MetricCard(label: 'Experience', value: user.experience)),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  label: 'Completed jobs',
                  value: '${user.completedJobs}',
                ),
              ),
            ],
          ),
          if (showCvSection) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: DzColors.softFill,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  const Icon(Icons.receipt_long_outlined, color: DzColors.text),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'CV',
                          style: TextStyle(
                            color: DzColors.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.cvLabel ?? 'No CV uploaded yet',
                          style: const TextStyle(
                            color: DzColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (canViewCv)
                    TextButton(
                      onPressed: onCvTap,
                      child: const Text('View CV'),
                    )
                  else
                    TextButton(
                      onPressed: onCvTap,
                      child: Text(user.cvLabel == null ? 'Upload CV' : 'Update CV'),
                    ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onEditProfileTap,
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Profile'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: onMessageTap,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Message'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: DzColors.softFill,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: DzColors.muted,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: DzColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
