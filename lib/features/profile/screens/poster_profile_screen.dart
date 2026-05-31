import 'package:flutter/material.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/routes/app_routes.dart';
import 'package:khadamati/features/auth/services/auth_service.dart';
import 'package:khadamati/features/location/widgets/location_autocomplete_field.dart';
import 'package:khadamati/features/profile/services/storage_service.dart';
import 'package:khadamati/features/profile/services/user_profile_service.dart';

class PosterProfileScreen extends StatefulWidget {
  const PosterProfileScreen({super.key, required this.flowData});

  final OnboardingFlowData flowData;

  @override
  State<PosterProfileScreen> createState() => _PosterProfileScreenState();
}

class _PosterProfileScreenState extends State<PosterProfileScreen> {
  static const List<String> _domains = [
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

  late final TextEditingController _employerNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _companyController;
  late final TextEditingController _placeController;
  late final TextEditingController _avatarUrlController;
  String? _selectedDomain;
  bool _isSaving = false;
  bool _isUploadingAvatar = false;

  bool get _isSignUp => widget.flowData.mode == AuthMode.signUp;

  @override
  void initState() {
    super.initState();
    _employerNameController = TextEditingController(text: widget.flowData.name);
    _emailController = TextEditingController(text: widget.flowData.email);
    _companyController = TextEditingController();
    _placeController = TextEditingController();
    _avatarUrlController = TextEditingController(
      text: widget.flowData.avatarUrl.isNotEmpty
          ? widget.flowData.avatarUrl
          : (_isSignUp ? '' : MockSocialData.currentEmployer.avatarUrl),
    );
  }

  @override
  void dispose() {
    _employerNameController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    _placeController.dispose();
    _avatarUrlController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickAndUploadAvatar() async {
    final strings = appStringsOf(context);
    if (_isUploadingAvatar) {
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage(strings.sessionExpired);
      return;
    }

    setState(() => _isUploadingAvatar = true);

    try {
      final uploadedUrls = await StorageService.instance.pickAndUploadImages(
        userId: user.uid,
        folder: 'employer_avatars',
      );

      if (!mounted || uploadedUrls.isEmpty) {
        return;
      }

      setState(() {
        _avatarUrlController.text = uploadedUrls.first;
      });
    } on StorageUploadException catch (error) {
      _showMessage(strings.translateStorageMessage(error.message));
    } catch (_) {
      _showMessage(strings.unableUploadProfilePictureNow);
    } finally {
      if (mounted) {
        setState(() => _isUploadingAvatar = false);
      }
    }
  }

  Future<void> _saveProfile() async {
    final strings = appStringsOf(context);
    if (_isSaving || _isUploadingAvatar) {
      return;
    }

    try {
      UserProfileService.instance.validateEmployerDraft(
        employerName: _employerNameController.text,
        companyName: _companyController.text,
        email: _emailController.text,
        place: _placeController.text,
        domain: _selectedDomain ?? '',
        avatarUrl: _avatarUrlController.text,
      );
    } on ProfileValidationException catch (error) {
      _showMessage(strings.translateProfileValidationMessage(error.message));
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage(strings.sessionExpired);
      return;
    }

    setState(() => _isSaving = true);

    try {
      await UserProfileService.instance.saveEmployerProfile(
        user: user,
        employerName: _employerNameController.text,
        companyName: _companyController.text,
        email: _emailController.text,
        place: _placeController.text,
        domain: _selectedDomain ?? '',
        avatarUrl: _avatarUrlController.text,
      );

      MockSocialData.saveEmployerOnboardingProfile(
        name: _companyController.text.trim().isEmpty
            ? _employerNameController.text
            : _companyController.text,
        location: _placeController.text,
        domain: _selectedDomain ?? '',
        avatarUrl: _avatarUrlController.text,
      );

      if (!mounted) {
        return;
      }

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.sessionGate,
        (route) => false,
      );
    } on ProfileValidationException catch (error) {
      _showMessage(strings.translateProfileValidationMessage(error.message));
    } catch (_) {
      _showMessage(strings.unableSaveEmployerInfoNow);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final strings = appStringsOf(context);
    final colorScheme = ColorScheme.of(context);
    final headerTitle = _isSignUp
        ? strings.setupProfile
        : strings.employerProfileTitle;
    final cardTitle = _isSignUp
        ? strings.addEmployerInformation
        : strings.updateEmployerInformation;
    final buttonLabel = _isSignUp ? strings.continueLabel : strings.saveChanges;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomInset + 20),
          child: Stack(
            children: [
              Container(
                height: 164,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1560E8), Color(0xFF24B7EB)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.maybePop(context),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0x26FFFFFF),
                                borderRadius: BorderRadius.circular(21),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              headerTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 108, 20, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x120B1F44),
                        blurRadius: 24,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cardTitle,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        strings.tellUsAboutCompany,
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 15,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _EmployerAvatarField(
                        controller: _avatarUrlController,
                        onPickTap: _pickAndUploadAvatar,
                        isUploading: _isUploadingAvatar,
                      ),
                      const SizedBox(height: 14),
                      _EmployerTextField(
                        controller: _employerNameController,
                        label: strings.employerName,
                        hint: strings.enterYourFullName,
                        icon: Icons.person_rounded,
                      ),
                      const SizedBox(height: 14),
                      _EmployerTextField(
                        controller: _emailController,
                        label: strings.contactEmail,
                        hint: strings.authWorkEmailHint,
                        icon: Icons.mail_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      _EmployerTextField(
                        controller: _companyController,
                        label: strings.companyName,
                        hint: strings.legalEntityName,
                        icon: Icons.business_rounded,
                      ),
                      const SizedBox(height: 14),
                      _EmployerDropdownField(
                        label: strings.domain,
                        icon: Icons.category_rounded,
                        hint: strings.selectIndustry,
                        value: _selectedDomain,
                        items: _domains,
                        onChanged: (value) {
                          setState(() {
                            _selectedDomain = value;
                          });
                        },
                      ),
                      const SizedBox(height: 14),
                      LocationAutocompleteField(
                        controller: _placeController,
                        label: strings.place,
                        hint: strings.cityCountry,
                        icon: Icons.location_on_rounded,
                      ),
                      const SizedBox(height: 22),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withValues(
                                alpha: 0.15,
                              ),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: FilledButton(
                          onPressed: _isSaving ? null : _saveProfile,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            minimumSize: const Size(double.infinity, 56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: _isSaving
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      buttonLabel,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          strings.updateLater,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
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
      ),
    );
  }
}

class _EmployerAvatarField extends StatelessWidget {
  const _EmployerAvatarField({
    required this.controller,
    required this.onPickTap,
    required this.isUploading,
  });

  final TextEditingController controller;
  final VoidCallback onPickTap;
  final bool isUploading;

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final colorScheme = ColorScheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.profilePicture,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, _) {
                final imageUrl = value.text.trim();
                final hasPreview = _isSupportedImageUrl(imageUrl);
                final colorScheme = ColorScheme.of(context);

                return Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: hasPreview
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Icon(
                                Icons.add_a_photo_outlined,
                                color: colorScheme.onSurfaceVariant,
                                size: 24,
                              );
                            },
                          )
                        : Icon(
                            Icons.add_a_photo_outlined,
                            color: colorScheme.onSurfaceVariant,
                            size: 24,
                          ),
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FilledButton.icon(
                    onPressed: isUploading ? null : onPickTap,
                    style: FilledButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    icon: isUploading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Icon(Icons.upload_rounded),
                    label: Text(
                      isUploading ? strings.uploading : strings.chooseImage,
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Text(
                  //   controller.text.trim().isEmpty
                  //       ? strings.openFilesUploadProfilePhoto
                  //       : strings.imageUploadedToStorage,
                  //   style: TextStyle(
                  //     color: colorScheme.onSurfaceVariant,
                  //     fontSize: 13,
                  //     height: 1.35,
                  //   ),
                  // ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EmployerTextField extends StatelessWidget {
  const _EmployerTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.suffixIcon,
    this.onSuffixTap,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              color: colorScheme.onSurfaceVariant,
              size: 22,
            ),
            suffixIcon: suffixIcon == null
                ? null
                : IconButton(
                    onPressed: onSuffixTap,
                    icon: Icon(
                      suffixIcon,
                      color: colorScheme.primary,
                      size: 22,
                    ),
                  ),
            filled: true,
            fillColor: colorScheme.surfaceContainerHighest,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
            ),
            hintStyle: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 15,
            ),
          ),
        ),
      ],
    );
  }
}

bool _isSupportedImageUrl(String value) {
  final uri = Uri.tryParse(value);
  if (uri == null || !uri.hasAbsolutePath) {
    return false;
  }
  return uri.scheme == 'http' || uri.scheme == 'https';
}

class _EmployerDropdownField extends StatelessWidget {
  const _EmployerDropdownField({
    required this.label,
    required this.icon,
    required this.hint,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final String hint;
  final String? value;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final colorScheme = ColorScheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: value,
          isExpanded: true,
          hint: Text(
            hint,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 15),
          ),
          onChanged: onChanged,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: colorScheme.onSurfaceVariant,
          ),
          dropdownColor: colorScheme.surfaceContainerHighest,
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              color: colorScheme.onSurfaceVariant,
              size: 22,
            ),
            filled: true,
            fillColor: colorScheme.surfaceContainerHighest,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
            ),
            hintStyle: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 15,
            ),
          ),
          items: items
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(strings.translateDomain(item)),
                ),
              )
              .toList(),
        ),
      ],
    );
  }
}
