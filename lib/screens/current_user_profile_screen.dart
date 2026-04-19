import 'package:flutter/material.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/app_text_field.dart';
import 'package:licence/widgets/rating_stars.dart';

class CurrentUserProfileScreen extends StatefulWidget {
  const CurrentUserProfileScreen({
    super.key,
    required this.user,
    required this.isEmployer,
    required this.posts,
    required this.savedPosts,
    required this.reviews,
    required this.onUserChanged,
    required this.onLogoutTap,
  });

  final AppUser user;
  final bool isEmployer;
  final List<JobPost> posts;
  final List<JobPost> savedPosts;
  final List<RatingReview> reviews;
  final ValueChanged<AppUser> onUserChanged;
  final VoidCallback onLogoutTap;

  @override
  State<CurrentUserProfileScreen> createState() =>
      _CurrentUserProfileScreenState();
}

class _CurrentUserProfileScreenState extends State<CurrentUserProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _ageController;
  late final TextEditingController _experienceController;
  late final TextEditingController _skillsController;

  bool _isEditing = false;
  bool _notificationsEnabled = true;
  bool _profileVisible = true;
  bool _availableNow = true;
  bool _darkMode = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _locationController = TextEditingController(text: widget.user.location);
    _ageController = TextEditingController(text: '${widget.user.age}');
    _experienceController =
        TextEditingController(text: widget.user.experience);
    _skillsController =
        TextEditingController(text: widget.user.skills.join(', '));
  }

  @override
  void didUpdateWidget(covariant CurrentUserProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.id != widget.user.id || oldWidget.user != widget.user) {
      _syncControllers();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _ageController.dispose();
    _experienceController.dispose();
    _skillsController.dispose();
    super.dispose();
  }

  void _syncControllers() {
    _nameController.text = widget.user.name;
    _locationController.text = widget.user.location;
    _ageController.text = '${widget.user.age}';
    _experienceController.text = widget.user.experience;
    _skillsController.text = widget.user.skills.join(', ');
  }

  void _saveProfile() {
    final skills = _skillsController.text
        .split(',')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    widget.onUserChanged(
      widget.user.copyWith(
        name: _nameController.text.trim().isEmpty
            ? widget.user.name
            : _nameController.text.trim(),
        location: _locationController.text.trim().isEmpty
            ? widget.user.location
            : _locationController.text.trim(),
        age: int.tryParse(_ageController.text.trim()) ?? widget.user.age,
        experience: _experienceController.text.trim().isEmpty
            ? widget.user.experience
            : _experienceController.text.trim(),
        skills: skills.isEmpty ? widget.user.skills : skills,
      ),
    );

    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const PageStorageKey<String>('current-user-profile'),
      children: [
        _ProfileHero(
          user: widget.user,
          isEditing: _isEditing,
          onEditTap: _isEditing
              ? _saveProfile
              : () => setState(() => _isEditing = true),
          onCancelTap: _isEditing
              ? () {
                  _syncControllers();
                  setState(() => _isEditing = false);
                }
              : null,
        ),
        const SizedBox(height: 16),
        if (_isEditing)
          _EditProfileCard(
            nameController: _nameController,
            locationController: _locationController,
            ageController: _ageController,
            experienceController: _experienceController,
            skillsController: _skillsController,
          )
        else
          _ProfileStatsCard(user: widget.user),
        const SizedBox(height: 16),
        const _SectionTitle(title: 'App Settings'),
        const SizedBox(height: 10),
        _SettingsCard(
          children: [
            _SettingSwitch(
              icon: Icons.notifications_active_outlined,
              title: 'Notifications',
              subtitle: 'Messages, ratings, and job alerts',
              value: _notificationsEnabled,
              onChanged: (value) => setState(() => _notificationsEnabled = value),
            ),
            _SettingSwitch(
              icon: Icons.visibility_outlined,
              title: 'Public profile',
              subtitle: 'Let people see your work profile',
              value: _profileVisible,
              onChanged: (value) => setState(() => _profileVisible = value),
            ),
            _SettingSwitch(
              icon: Icons.event_available_outlined,
              title: 'Available now',
              subtitle: 'Show that you can accept new jobs',
              value: _availableNow,
              onChanged: (value) => setState(() => _availableNow = value),
            ),
            _SettingSwitch(
              icon: Icons.dark_mode_outlined,
              title: 'Dark mode',
              subtitle: 'Keep the app appearance comfortable',
              value: _darkMode,
              onChanged: (value) => setState(() => _darkMode = value),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const _SectionTitle(title: 'Account'),
        const SizedBox(height: 10),
        _SettingsCard(
          children: [
            _SettingsTile(
              icon: Icons.lock_outline_rounded,
              title: 'Privacy and security',
              subtitle: 'Password, visibility, and trusted devices',
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.payments_outlined,
              title: 'Payments',
              subtitle: 'Payout methods and billing history',
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.language_rounded,
              title: 'Language',
              subtitle: 'App language and region',
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.help_outline_rounded,
              title: 'Help center',
              subtitle: 'Support, reports, and feedback',
              onTap: () {},
            ),
            _SettingsTile(
              icon: Icons.logout_rounded,
              title: 'Logout',
              subtitle: 'Return to the sign-up screen',
              onTap: widget.onLogoutTap,
              isDestructive: true,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (widget.isEmployer) ...[
          const _SectionTitle(title: 'Your Posts'),
          const SizedBox(height: 10),
          if (widget.posts.isEmpty)
            const _EmptyCard(message: 'No posts published yet.')
          else
            ...widget.posts.take(3).map((post) => _MiniPostCard(post: post)),
          const SizedBox(height: 16),
        ],
        const _SectionTitle(title: 'Saved Posts'),
        const SizedBox(height: 10),
        if (widget.savedPosts.isEmpty)
          const _EmptyCard(message: 'No saved posts yet.')
        else
          ...widget.savedPosts.take(3).map((post) => _MiniPostCard(post: post)),
        const SizedBox(height: 16),
        const _SectionTitle(title: 'Reviews'),
        const SizedBox(height: 10),
        ...widget.reviews.map((review) => _ReviewCard(review: review)),
        const SizedBox(height: 24),
      ],
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.user,
    required this.isEditing,
    required this.onEditTap,
    required this.onCancelTap,
  });

  final AppUser user;
  final bool isEditing;
  final VoidCallback onEditTap;
  final VoidCallback? onCancelTap;

  @override
  Widget build(BuildContext context) {
    return DzSurfaceCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          CircleAvatar(
            radius: 36,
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
                    color: DzColors.text,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${user.age} yrs - ${user.location}',
                  style: const TextStyle(color: DzColors.muted, fontSize: 13),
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            onPressed: onEditTap,
            icon: Icon(isEditing ? Icons.check_rounded : Icons.edit_rounded),
          ),
          if (onCancelTap != null)
            IconButton(
              onPressed: onCancelTap,
              icon: const Icon(Icons.close_rounded),
            ),
        ],
      ),
    );
  }
}

class _ProfileStatsCard extends StatelessWidget {
  const _ProfileStatsCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return DzSurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _MetricCard(
                  label: 'Experience',
                  value: user.experience,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricCard(
                  label: 'Completed jobs',
                  value: '${user.completedJobs}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ...user.skills.map(
                (skill) => Chip(
                  avatar:
                      const Icon(Icons.workspace_premium_outlined, size: 16),
                  label: Text(skill),
                ),
              ),
              ...user.categories.map(
                (category) => Chip(
                  avatar: const Icon(Icons.category_outlined, size: 16),
                  label: Text(category),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditProfileCard extends StatelessWidget {
  const _EditProfileCard({
    required this.nameController,
    required this.locationController,
    required this.ageController,
    required this.experienceController,
    required this.skillsController,
  });

  final TextEditingController nameController;
  final TextEditingController locationController;
  final TextEditingController ageController;
  final TextEditingController experienceController;
  final TextEditingController skillsController;

  @override
  Widget build(BuildContext context) {
    return DzSurfaceCard(
      child: Column(
        children: [
          AppTextField(
            controller: nameController,
            label: 'Full name',
            hint: 'Your name',
            icon: Icons.badge_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: locationController,
            label: 'Place',
            hint: 'City, country',
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: ageController,
            label: 'Age',
            hint: '25',
            icon: Icons.cake_outlined,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: experienceController,
            label: 'Experience',
            hint: '4 years experience',
            icon: Icons.work_history_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: skillsController,
            label: 'Skills',
            hint: 'Electrical, Maintenance',
            icon: Icons.category_outlined,
          ),
        ],
      ),
    );
  }
}

class _SettingSwitch extends StatelessWidget {
  const _SettingSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile.adaptive(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? DzColors.danger : DzColors.text;

    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DzSurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(children: children),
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
          Text(label, style: const TextStyle(color: DzColors.muted, fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: DzColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPostCard extends StatelessWidget {
  const _MiniPostCard({required this.post});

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
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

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
          RatingStars(value: review.rating.toDouble()),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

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

class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.message});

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
