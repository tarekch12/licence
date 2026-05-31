import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/features/profile/screens/profile_settings_screen.dart';
import 'package:khadamati/features/auth/services/auth_service.dart';
import 'package:khadamati/features/profile/services/storage_service.dart';
import 'package:khadamati/features/profile/services/user_profile_service.dart';
import 'package:khadamati/core/theme/app_theme.dart';
import 'package:khadamati/shared/widgets/app_text_field.dart';
import 'package:khadamati/features/location/widgets/location_autocomplete_field.dart';
import 'package:khadamati/features/location/widgets/map_location_link.dart';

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
    required this.onSavedPostTap,
  });

  final AppUser user;
  final bool isEmployer;
  final List<JobPost> posts;
  final List<JobPost> savedPosts;
  final List<RatingReview> reviews;
  final ValueChanged<AppUser> onUserChanged;
  final VoidCallback onLogoutTap;
  final ValueChanged<JobPost> onSavedPostTap;

  @override
  ConsumerState<CurrentUserProfileScreen> createState() =>
      _CurrentUserProfileScreenState();
}

class _CurrentUserProfileScreenState
    extends ConsumerState<CurrentUserProfileScreen> {
  static const List<String> _candidateSkillOptions = [
    'Restauration',
    'Commerce',
    'Artisanat',
    'Livraison',
    'Nettoyage',
    'Securite',
    'Construction',
    'Agriculture',
    'Transport',
    'Maintenance',
    'Cuisine',
    'Vente',
    'Service client',
    'Informatique',
    'Design',
    'Marketing',
    'Comptabilite',
    'Enseignement',
    'Sante',
    'Autre',
  ];

  static const List<String> _candidateExperienceOptions = [
    '1+ years experience',
    '2+ years experience',
    '3+ years experience',
    '4+ years experience',
    '5+ years experience',
    '6+ years experience',
    '8+ years experience',
    '10+ years experience',
  ];

  static const List<String> _employerDomainOptions = [
    'Technology',
    'Construction',
    'Services',
    'Retail',
    'Hospitality',
    'Healthcare',
    'Education',
    'Logistics',
    'Other',
  ];

  bool _notificationsEnabled = true;
  bool _profileVisible = false;
  bool _availableNow = true;
  bool _isUploadingCv = false;
  bool _isDeletingCv = false;

  List<String> get _candidateCategories {
    final source = widget.user.categories.isNotEmpty
        ? widget.user.categories
        : widget.user.skills;
    return source
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
  }

  List<String> get _profileTags {
    final source = widget.isEmployer
        ? (widget.user.domain.isNotEmpty
              ? <String>[widget.user.domain]
              : widget.user.skills)
        : (_candidateCategories.isNotEmpty
              ? _candidateCategories
              : widget.user.skills);
    return source
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  String get _subtitle {
    final strings = ref.read(appStringsProvider);
    if (widget.isEmployer) {
      return strings.employerAccount(widget.user.age);
    }
    final label = _profileTags.isNotEmpty
        ? strings.translateCanonicalValue(_profileTags.first)
        : strings.professional;
    return strings.profileSubtitle(label: label, age: widget.user.age);
  }

  String get _experienceYears {
    final match = RegExp(r'\d+').firstMatch(widget.user.experience);
    return match == null ? '--' : '${match.group(0)}+';
  }

  String get _ratingValue => widget.user.averageRating.toStringAsFixed(1);

  String _cvFileLabel(String? value) {
    final normalizedValue = value?.trim() ?? '';
    if (normalizedValue.isEmpty) {
      return ref.read(appStringsProvider).noCvUploadedYet;
    }

    final rawPath = normalizedValue.split('?').first;
    final lastSegment = rawPath.split('/').last;
    final decodedPath = _safeDecodeUriComponent(lastSegment);
    final fileName = decodedPath
        .replaceAll('%2F', '/')
        .replaceAll('%2f', '/')
        .split('/')
        .last;
    final parts = fileName.split('_');
    if (parts.length > 1 && RegExp(r'^\d+$').hasMatch(parts.first)) {
      return parts.sublist(1).join('_');
    }
    return fileName;
  }

  String _safeDecodeUriComponent(String value) {
    try {
      return Uri.decodeComponent(value);
    } on FormatException {
      return value;
    }
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _uploadOrReplaceCv() async {
    final strings = ref.read(appStringsProvider);
    if (_isUploadingCv || _isDeletingCv || widget.isEmployer) {
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage(strings.sessionExpired);
      return;
    }

    setState(() => _isUploadingCv = true);

    try {
      final uploadedCv = await StorageService.instance.pickAndUploadPdf(
        userId: user.uid,
        folder: 'worker_cvs',
      );

      if (!mounted || uploadedCv == null) {
        return;
      }

      final previousCv = widget.user.cvFile?.trim() ?? '';
      await UserProfileService.instance.updateCandidateCv(
        uid: user.uid,
        cvFile: uploadedCv,
      );

      if (previousCv.isNotEmpty && previousCv != uploadedCv) {
        try {
          await StorageService.instance.deleteFileByUrl(previousCv);
        } catch (_) {}
      }

      widget.onUserChanged(widget.user.copyWith(cvFile: uploadedCv));
      _showMessage(strings.cvUploadedToStorage);
    } on StorageUploadException catch (error) {
      _showMessage(strings.translateStorageMessage(error.message));
    } catch (_) {
      _showMessage(strings.unableUploadCvNow);
    } finally {
      if (mounted) {
        setState(() => _isUploadingCv = false);
      }
    }
  }

  Future<void> _deleteCv() async {
    final strings = ref.read(appStringsProvider);
    final currentCv = widget.user.cvFile?.trim() ?? '';
    if (_isDeletingCv ||
        _isUploadingCv ||
        currentCv.isEmpty ||
        widget.isEmployer) {
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage(strings.sessionExpired);
      return;
    }

    setState(() => _isDeletingCv = true);

    try {
      try {
        await StorageService.instance.deleteFileByUrl(currentCv);
      } catch (_) {}

      await UserProfileService.instance.updateCandidateCv(
        uid: user.uid,
        cvFile: '',
      );
      widget.onUserChanged(widget.user.copyWith(cvFile: ''));
    } catch (_) {
      _showMessage(strings.unableSaveProfileNow);
    } finally {
      if (mounted) {
        setState(() => _isDeletingCv = false);
      }
    }
  }

  Future<void> _uploadProfilePicture() async {
    final strings = ref.read(appStringsProvider);
    if (_isUploadingCv || _isDeletingCv) {
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage(strings.sessionExpired);
      return;
    }

    setState(() => _isUploadingCv = true);

    try {
      final uploadedUrls = await StorageService.instance.pickAndUploadImages(
        userId: user.uid,
        folder: widget.isEmployer ? 'employer_avatars' : 'worker_avatars',
      );

      if (!mounted || uploadedUrls.isEmpty) {
        return;
      }

      final avatarUrl = uploadedUrls.first;
      await UserProfileService.instance.updateAvatar(
        user: user,
        accountType: widget.isEmployer
            ? AccountType.poster
            : AccountType.candidate,
        avatarUrl: avatarUrl,
      );

      widget.onUserChanged(widget.user.copyWith(avatarUrl: avatarUrl));
     // _showMessage(strings.imageUploadedToStorage);
    } on StorageUploadException catch (error) {
      _showMessage(strings.translateStorageMessage(error.message));
    } catch (_) {
      _showMessage(strings.unableUploadProfilePictureNow);
    } finally {
      if (mounted) {
        setState(() => _isUploadingCv = false);
      }
    }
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
    final phone = TextEditingController(text: widget.user.phone);
    final email = TextEditingController(text: widget.user.email);
    final companyName = TextEditingController(
      text: widget.user.companyName.isEmpty
          ? widget.user.name
          : widget.user.companyName,
    );
    final contactName = TextEditingController(
      text: widget.user.contactName.isEmpty
          ? widget.user.name
          : widget.user.contactName,
    );
    final initialExperience = widget.user.experience.trim();
    final workerExperienceOptions =
        initialExperience.isNotEmpty &&
            !_candidateExperienceOptions.contains(initialExperience)
        ? <String>[initialExperience, ..._candidateExperienceOptions]
        : _candidateExperienceOptions;
    String selectedExperience = initialExperience.isNotEmpty
        ? initialExperience
        : workerExperienceOptions.first;
    final selectedSkills = <String>{..._candidateCategories};
    String? selectedDomain = widget.user.domain.isEmpty
        ? null
        : widget.user.domain;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.editProfile,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (widget.isEmployer) ...[
                    AppTextField(
                      controller: companyName,
                      label: strings.companyName,
                      hint: strings.legalEntityName,
                      icon: Icons.business_outlined,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: contactName,
                      label: strings.employerName,
                      hint: strings.yourName,
                      icon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: email,
                      label: strings.contactEmail,
                      hint: strings.authWorkEmailHint,
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    LocationAutocompleteField(
                      controller: location,
                      label: strings.location,
                      hint: strings.cityCountry,
                      icon: Icons.location_on_outlined,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedDomain,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: strings.domain,
                        prefixIcon: const Icon(Icons.category_outlined),
                      ),
                      items: _employerDomainOptions
                          .map(
                            (item) => DropdownMenuItem<String>(
                              value: item,
                              child: Text(strings.translateDomain(item)),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        setSheetState(() => selectedDomain = value);
                      },
                    ),
                  ] else ...[
                    AppTextField(
                      controller: name,
                      label: strings.fullName,
                      hint: strings.yourName,
                      icon: Icons.badge_outlined,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: email,
                      label: strings.emailAddress,
                      hint: strings.authEmailHint,
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(
                      controller: phone,
                      label: strings.contact,
                      hint: strings.contactExample,
                      icon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 12),
                    LocationAutocompleteField(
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
                    DropdownButtonFormField<String>(
                      initialValue: selectedExperience,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: strings.experience,
                        prefixIcon: const Icon(Icons.work_history_outlined),
                      ),
                      items: workerExperienceOptions
                          .map(
                            (item) => DropdownMenuItem<String>(
                              value: item,
                              child: Text(
                                strings.translateCanonicalValue(item),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => selectedExperience = value);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Text(
                      strings.skills,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      strings.selectedCountLabel(selectedSkills.length, 5),
                      style: const TextStyle(
                        color: DzColors.muted,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: _candidateSkillOptions.map((skill) {
                        final isSelected = selectedSkills.contains(skill);
                        return FilterChip(
                          label: Text(strings.translateCanonicalValue(skill)),
                          selected: isSelected,
                          onSelected: (selected) {
                            setSheetState(() {
                              if (selected) {
                                if (selectedSkills.length >= 5) {
                                  _showMessage(strings.selectUpToFiveOnly);
                                  return;
                                }
                                selectedSkills.add(skill);
                                return;
                              }
                              selectedSkills.remove(skill);
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () async {
                      final user = AuthService.instance.currentUser;
                      if (user == null) {
                        _showMessage(strings.sessionExpired);
                        return;
                      }

                      try {
                        if (widget.isEmployer) {
                          await UserProfileService.instance.saveEmployerProfile(
                            user: user,
                            employerName: contactName.text.trim().isEmpty
                                ? widget.user.contactName
                                : contactName.text.trim(),
                            companyName: companyName.text.trim().isEmpty
                                ? widget.user.companyName
                                : companyName.text.trim(),
                            email: email.text.trim().isEmpty
                                ? widget.user.email
                                : email.text.trim(),
                            place: location.text.trim().isEmpty
                                ? widget.user.location
                                : location.text.trim(),
                            domain: (selectedDomain ?? '').trim().isEmpty
                                ? widget.user.domain
                                : (selectedDomain ?? '').trim(),
                            avatarUrl: widget.user.avatarUrl,
                          );
                          widget.onUserChanged(
                            widget.user.copyWith(
                              name: companyName.text.trim().isEmpty
                                  ? widget.user.name
                                  : companyName.text.trim(),
                              location: location.text.trim().isEmpty
                                  ? widget.user.location
                                  : location.text.trim(),
                              email: email.text.trim().isEmpty
                                  ? widget.user.email
                                  : email.text.trim(),
                              companyName: companyName.text.trim().isEmpty
                                  ? widget.user.companyName
                                  : companyName.text.trim(),
                              contactName: contactName.text.trim().isEmpty
                                  ? widget.user.contactName
                                  : contactName.text.trim(),
                              domain: (selectedDomain ?? '').trim().isEmpty
                                  ? widget.user.domain
                                  : (selectedDomain ?? '').trim(),
                              skills: (selectedDomain ?? '').trim().isEmpty
                                  ? widget.user.skills
                                  : <String>[(selectedDomain ?? '').trim()],
                            ),
                          );
                        } else {
                          final normalizedSkills = selectedSkills.toList(
                            growable: false,
                          );
                          await UserProfileService.instance
                              .updateCandidateProfile(
                                user: user,
                                name: name.text.trim().isEmpty
                                    ? widget.user.name
                                    : name.text.trim(),
                                age: age.text.trim().isEmpty
                                    ? '${widget.user.age}'
                                    : age.text.trim(),
                                phone: phone.text.trim().isEmpty
                                    ? widget.user.phone
                                    : phone.text.trim(),
                                email: email.text.trim().isEmpty
                                    ? widget.user.email
                                    : email.text.trim(),
                                location: location.text.trim().isEmpty
                                    ? widget.user.location
                                    : location.text.trim(),
                                categories: normalizedSkills,
                                experience: selectedExperience,
                                cvFile: widget.user.cvFile,
                              );
                          widget.onUserChanged(
                            widget.user.copyWith(
                              name: name.text.trim().isEmpty
                                  ? widget.user.name
                                  : name.text.trim(),
                              location: location.text.trim().isEmpty
                                  ? widget.user.location
                                  : location.text.trim(),
                              age:
                                  int.tryParse(age.text.trim()) ??
                                  widget.user.age,
                              email: email.text.trim().isEmpty
                                  ? widget.user.email
                                  : email.text.trim(),
                              phone: phone.text.trim().isEmpty
                                  ? widget.user.phone
                                  : phone.text.trim(),
                              experience: selectedExperience,
                              skills: normalizedSkills.isEmpty
                                  ? widget.user.skills
                                  : normalizedSkills,
                              categories: normalizedSkills.isEmpty
                                  ? widget.user.categories
                                  : normalizedSkills,
                            ),
                          );
                        }

                        if (!mounted) {
                          return;
                        }
                        Navigator.of(context).pop();
                      } on ProfileValidationException catch (error) {
                        _showMessage(
                          strings.translateProfileValidationMessage(
                            error.message,
                          ),
                        );
                      } catch (_) {
                        _showMessage(strings.unableSaveProfileNow);
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: DzColors.primary,
                    ),
                    child: Text(strings.saveChanges),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    name.dispose();
    location.dispose();
    age.dispose();
    phone.dispose();
    email.dispose();
    companyName.dispose();
    contactName.dispose();
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProfileSettingsScreen(
          user: widget.user,
          notificationsEnabled: _notificationsEnabled,
          profileVisible: _profileVisible,
          availableNow: _availableNow,
          onNotificationsChanged: (value) =>
              setState(() => _notificationsEnabled = value),
          onProfileVisibleChanged: (value) =>
              setState(() => _profileVisible = value),
          onAvailableNowChanged: (value) =>
              setState(() => _availableNow = value),
          onLogoutTap: widget.onLogoutTap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final bottom = MediaQuery.of(context).padding.bottom + 108;
    final tags = _profileTags;
    final surfaceColor = theme.cardColor;
    final softFillColor = colorScheme.surfaceContainerHighest;
    final topControlBackground = colorScheme.onPrimary.withOpacity(0.18);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SingleChildScrollView(
        key: const PageStorageKey<String>('current-user-profile'),
        padding: EdgeInsets.only(bottom: bottom),
        child: Stack(
          children: [
            Container(
              height: 380,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF155DE9), Color(0xFF1263E7)],
                ),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            strings.appName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: const Color(0x1FFFFFFF),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: IconButton(
                            onPressed: _openSettings,
                            icon: const Icon(
                              Icons.settings_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 34),
                    _Avatar(
                      imageUrl: widget.user.avatarUrl,
                      onTap: _uploadProfilePicture,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      widget.user.name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFD8E5FF),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 300, 20, 0),
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
                decoration: BoxDecoration(
                  color: surfaceColor,
                  borderRadius: BorderRadius.circular(36),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x140F172A),
                      blurRadius: 28,
                      offset: Offset(0, 14),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _Metric(
                            value: widget.isEmployer
                                ? (widget.user.domain.trim().isEmpty
                                      ? '--'
                                      : strings.translateDomain(
                                          widget.user.domain,
                                        ))
                                : _ratingValue,
                            label: widget.isEmployer
                                ? strings.domain
                                : strings.ratingMetric,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _Metric(
                            value: widget.isEmployer
                                ? '${widget.posts.length}'
                                : '${widget.user.completedJobs}',
                            label: widget.isEmployer
                                ? strings.activePosts
                                : strings.jobsDoneMetric,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    Text(
                      strings.location,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: softFillColor,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: MapLocationLink(
                        location: widget.user.location,
                        icon: Icons.location_on_rounded,
                        iconColor: DzColors.primary,
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF171C23),
                        ),
                        padding: EdgeInsets.zero,
                        mainAxisSize: MainAxisSize.max,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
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
                      ],
                    ),
                    Wrap(
                      spacing: 10,
                      runSpacing: 12,
                      children: tags
                          .map(
                            (tag) => _Skill(
                              label: strings.translateCanonicalValue(tag),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      strings.savedJobs,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (widget.savedPosts.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: softFillColor,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          strings.noPostsToShowYet,
                          style:
                              textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 14,
                              ) ??
                              TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 14,
                              ),
                        ),
                      )
                    else
                      Column(
                        children: widget.savedPosts
                            .map(
                              (post) => _SavedJobTile(
                                post: post,
                                onTap: () => widget.onSavedPostTap(post),
                              ),
                            )
                            .toList(),
                      ),
                    if (!widget.isEmployer) ...[
                      const SizedBox(height: 24),
                      Text(
                        strings.manageCv,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: softFillColor,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.picture_as_pdf_rounded,
                                  color: DzColors.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _cvFileLabel(widget.user.cvFile),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton(
                                    onPressed: _isUploadingCv || _isDeletingCv
                                        ? null
                                        : _uploadOrReplaceCv,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: DzColors.primary,
                                      minimumSize: const Size.fromHeight(48),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: _isUploadingCv
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Colors.white,
                                                  ),
                                            ),
                                          )
                                        : Text(
                                            (widget.user.cvFile
                                                        ?.trim()
                                                        .isEmpty ??
                                                    true)
                                                ? strings.uploadCv
                                                : strings.replaceCv,
                                          ),
                                  ),
                                ),
                                if (!(widget.user.cvFile?.trim().isEmpty ??
                                    true)) ...[
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: _isUploadingCv || _isDeletingCv
                                          ? null
                                          : _deleteCv,
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size.fromHeight(48),
                                        side: const BorderSide(
                                          color: Color(0xFFEDC6C6),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                      ),
                                      child: _isDeletingCv
                                          ? const SizedBox(
                                              width: 20,
                                              height: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : Text(
                                              strings.deleteCv,
                                              style: const TextStyle(
                                                color: Color(0xFFD21B1B),
                                              ),
                                            ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 34),
                    FilledButton.icon(
                      onPressed: _editProfile,
                      style: FilledButton.styleFrom(
                        backgroundColor: DzColors.primary,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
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
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 56),
                        side: const BorderSide(color: Color(0xFFEDC6C6)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Color(0xFFD21B1B),
                      ),
                      label: Text(
                        strings.signOut,
                        style: const TextStyle(
                          color: Color(0xFFD21B1B),
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.imageUrl, required this.onTap});
  final String imageUrl;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Container(
            width: 116,
            height: 116,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x448DB7FF), width: 4),
            ),
            child: ClipOval(
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFFE7EDFA),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 52,
                    color: Color(0xFF7B879A),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFF1BC2F0),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF155DE9), width: 4),
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                color: Color(0xFF0B4D69),
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: DzColors.primary,
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style:
                textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ) ??
                TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

class _Skill extends StatelessWidget {
  const _Skill({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: DzColors.primary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SavedJobTile extends StatelessWidget {
  const _SavedJobTile({required this.post, required this.onTap});

  final JobPost post;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              post.title,
              style: const TextStyle(
                color: Color(0xFF171C23),
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              post.employer.name,
              style:
                  textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 14,
                  ) ??
                  TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              post.location,
              style:
                  textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontSize: 13,
                  ) ??
                  TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}
