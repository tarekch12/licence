import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/providers/language_providers.dart';
import 'package:licence/screens/profile_settings_screen.dart';
import 'package:licence/theme/dz_theme.dart';
import 'package:licence/widgets/app_text_field.dart';

class CurrentUserProfileScreen extends ConsumerStatefulWidget {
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
  ConsumerState<CurrentUserProfileScreen> createState() =>
      _CurrentUserProfileScreenState();
}

class _CurrentUserProfileScreenState
    extends ConsumerState<CurrentUserProfileScreen> {
  bool _notificationsEnabled = true;
  bool _profileVisible = false;
  bool _availableNow = true;

  String get _subtitle {
    final strings = ref.read(appStringsProvider);
    if (widget.isEmployer) {
      return strings.employerAccount(widget.user.age);
    }
    final label = widget.user.skills.isNotEmpty
        ? widget.user.skills.first
        : widget.user.categories.isNotEmpty
            ? widget.user.categories.first
            : strings.professional;
    return strings.profileSubtitle(label: label, age: widget.user.age);
  }

  String get _experienceYears {
    final match = RegExp(r'\d+').firstMatch(widget.user.experience);
    return match == null ? '--' : '${match.group(0)}+';
  }

  Future<void> _confirmLogout() async {
    final strings = ref.read(appStringsProvider);
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.signOut),
        content: Text(strings.confirmSignOut),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.signOut),
          ),
        ],
      ),
    );
    if (result == true) widget.onLogoutTap();
  }

  Future<void> _editProfile() async {
    final strings = ref.read(appStringsProvider);
    final name = TextEditingController(text: widget.user.name);
    final location = TextEditingController(text: widget.user.location);
    final age = TextEditingController(text: '${widget.user.age}');
    final experience = TextEditingController(text: widget.user.experience);
    final skills = TextEditingController(text: widget.user.skills.join(', '));

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          24,
          16,
          MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    strings.editProfile,
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: name,
                  label: strings.fullName,
                  hint: strings.yourName,
                  icon: Icons.badge_outlined,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: location,
                  label: strings.location,
                  hint: strings.cityCountry,
                  icon: Icons.location_on_outlined,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: age,
                  label: strings.age,
                  hint: '30',
                  icon: Icons.cake_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: experience,
                  label: strings.experience,
                  hint: strings.experienceHint,
                  icon: Icons.work_history_outlined,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: skills,
                  label: strings.skills,
                  hint: strings.skillsHint,
                  icon: Icons.category_outlined,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    final parsedSkills = skills.text
                        .split(',')
                        .map((item) => item.trim())
                        .where((item) => item.isNotEmpty)
                        .toList();
                    widget.onUserChanged(
                      widget.user.copyWith(
                        name: name.text.trim().isEmpty ? widget.user.name : name.text.trim(),
                        location: location.text.trim().isEmpty ? widget.user.location : location.text.trim(),
                        age: int.tryParse(age.text.trim()) ?? widget.user.age,
                        experience: experience.text.trim().isEmpty ? widget.user.experience : experience.text.trim(),
                        skills: parsedSkills.isEmpty ? widget.user.skills : parsedSkills,
                      ),
                    );
                    Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(backgroundColor: DzColors.primary),
                  child: Text(strings.saveChanges),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    name.dispose();
    location.dispose();
    age.dispose();
    experience.dispose();
    skills.dispose();
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileSettingsScreen(
          user: widget.user,
          notificationsEnabled: _notificationsEnabled,
          profileVisible: _profileVisible,
          availableNow: _availableNow,
          onNotificationsChanged: (value) => setState(() => _notificationsEnabled = value),
          onProfileVisibleChanged: (value) => setState(() => _profileVisible = value),
          onAvailableNowChanged: (value) => setState(() => _availableNow = value),
          onLogoutTap: widget.onLogoutTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final bottom = MediaQuery.of(context).padding.bottom + 108;
    final tags = [
      ...widget.user.skills,
      ...widget.user.categories.where((e) => !widget.user.skills.contains(e)),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      body: SingleChildScrollView(
        key: const PageStorageKey<String>('current-user-profile'),
        padding: EdgeInsets.only(bottom: bottom),
        child: Stack(
          children: [
            Container(height: 380, decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF155DE9), Color(0xFF1263E7)]))),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Column(children: [
                  Row(children: [
                    const Expanded(child: Text('Khadamati', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800))),
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(color: const Color(0x1FFFFFFF), borderRadius: BorderRadius.circular(18)),
                      child: IconButton(onPressed: _openSettings, icon: const Icon(Icons.settings_rounded, color: Colors.white, size: 28)),
                    ),
                  ]),
                  const SizedBox(height: 34),
                  _Avatar(imageUrl: widget.user.avatarUrl),
                  const SizedBox(height: 18),
                  Text(widget.user.name, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(_subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFD8E5FF), fontSize: 14)),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 300, 20, 0),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(36), boxShadow: const [BoxShadow(color: Color(0x140F172A), blurRadius: 28, offset: Offset(0, 14))]),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                      child: _Metric(
                        value: _experienceYears,
                        label: strings.yearsExperienceMetric,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _Metric(
                        value: '${widget.user.completedJobs}',
                        label: strings.jobsDoneMetric,
                      ),
                    ),
                  ]),
                  const SizedBox(height: 22),
                  Text(
                    strings.location,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    decoration: BoxDecoration(color: const Color(0xFFF3F6FB), borderRadius: BorderRadius.circular(18)),
                    child: Row(children: [
                      const Icon(Icons.location_on_rounded, color: DzColors.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(widget.user.location, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500))),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  Row(children: [
                    Expanded(
                      child: Text(
                        strings.skillExpertise,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _editProfile,
                      child: Text(strings.editSkills),
                    ),
                  ]),
                  Wrap(spacing: 10, runSpacing: 12, children: tags.map((tag) => _Skill(label: tag)).toList()),
                  const SizedBox(height: 34),
                  FilledButton.icon(
                    onPressed: _editProfile,
                    style: FilledButton.styleFrom(backgroundColor: DzColors.primary, minimumSize: const Size(double.infinity, 56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                    icon: const Icon(Icons.edit_rounded, color: Colors.white),
                    label: Text(
                      strings.editProfile,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: _confirmLogout,
                    style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 56), side: const BorderSide(color: Color(0xFFEDC6C6)), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                    icon: const Icon(Icons.logout_rounded, color: Color(0xFFD21B1B)),
                    label: Text(
                      strings.signOut,
                      style: const TextStyle(
                        color: Color(0xFFD21B1B),
                        fontSize: 18,
                      ),
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.imageUrl});
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Container(
        width: 116,
        height: 116,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0x448DB7FF), width: 4)),
        child: ClipOval(child: Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(color: const Color(0xFFE7EDFA), child: const Icon(Icons.person_rounded, size: 52, color: Color(0xFF7B879A))))),
      ),
      Positioned(
        right: 4,
        bottom: 4,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(color: const Color(0xFF1BC2F0), shape: BoxShape.circle, border: Border.all(color: const Color(0xFF155DE9), width: 4)),
          child: const Icon(Icons.verified_rounded, color: Color(0xFF0B4D69), size: 18),
        ),
      ),
    ]);
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
      decoration: BoxDecoration(color: const Color(0xFFF2F5FA), borderRadius: BorderRadius.circular(22)),
      child: Column(children: [
        Text(value, style: const TextStyle(color: DzColors.primary, fontSize: 18, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF232936), fontSize: 15, fontWeight: FontWeight.w500)),
      ]),
    );
  }
}

class _Skill extends StatelessWidget {
  const _Skill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(color: const Color(0xFFF2F7FF), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFD2E2FF))),
      child: Text(label, style: const TextStyle(color: DzColors.primary, fontSize: 15, fontWeight: FontWeight.w500)),
    );
  }
}
