import 'package:flutter/material.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/routes/app_routes.dart';
import 'package:khadamati/features/auth/services/auth_service.dart';
import 'package:khadamati/features/profile/services/storage_service.dart';
import 'package:khadamati/features/profile/services/user_profile_service.dart';
import 'package:khadamati/features/location/widgets/location_autocomplete_field.dart';

class CandidateProfileScreen extends StatefulWidget {
  const CandidateProfileScreen({super.key, required this.flowData});

  final OnboardingFlowData flowData;

  @override
  State<CandidateProfileScreen> createState() => _CandidateProfileScreenState();
}

class _CandidateProfileScreenState extends State<CandidateProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _ageController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _locationController;
  late final TextEditingController _avatarUrlController;
  bool _isUploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.flowData.name);
    _ageController = TextEditingController(text: widget.flowData.age);
    _phoneController = TextEditingController(text: widget.flowData.phone);
    _emailController = TextEditingController(text: widget.flowData.email);
    _locationController = TextEditingController(text: widget.flowData.location);
    _avatarUrlController = TextEditingController(
      text: widget.flowData.avatarUrl.isNotEmpty
          ? widget.flowData.avatarUrl
          : (AuthService.instance.currentUser?.photoURL ?? ''),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _locationController.dispose();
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
        folder: 'worker_avatars',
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

  void _continue() {
    final strings = appStringsOf(context);
    final nextFlowData = widget.flowData.copyWith(
      avatarUrl: _avatarUrlController.text.trim(),
      name: _nameController.text.trim(),
      age: _ageController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      location: _locationController.text.trim(),
    );

    try {
      UserProfileService.instance.validateCandidateDraft(nextFlowData);
      Navigator.pushNamed(context, AppRoutes.workerCv, arguments: nextFlowData);
    } on ProfileValidationException catch (error) {
      _showMessage(strings.translateProfileValidationMessage(error.message));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final strings = appStringsOf(context);
    final colorScheme = ColorScheme.of(context);

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomInset + 20),
          child: Stack(
            children: [
              Container(
                height: 222,
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF155DE8), Color(0xFF24B5EB)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(
                              Icons.arrow_back_ios_new_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Expanded(
                            child: Text(
                              strings.completeProfile,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                          const SizedBox(width: 46),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Center(
                        child: Container(
                          width: 88,
                          height: 88,
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0x1FFFFFFF),
                            borderRadius: BorderRadius.circular(28),
                            border: Border.all(color: const Color(0x33FFFFFF)),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.asset(
                              'assets/logo/image.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 168, 20, 0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x12091A35),
                        blurRadius: 24,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.addYourInformation,
                        style: TextStyle(
                          color: colorScheme.onSurface,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        strings.fillBasicDetails,
                        style: TextStyle(
                          color: colorScheme.onSurfaceVariant,
                          fontSize: 15,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 18),
                      _CandidateAvatarField(
                        controller: _avatarUrlController,
                        onPickTap: _pickAndUploadAvatar,
                        isUploading: _isUploadingAvatar,
                      ),
                      const SizedBox(height: 14),
                      _ProfileInputField(
                        controller: _nameController,
                        label: strings.fullName,
                        hint: strings.enterYourFullName,
                        icon: Icons.person_rounded,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _ProfileInputField(
                              controller: _ageController,
                              label: strings.age,
                              hint: strings.enterYourAgeExample,
                              icon: Icons.cake_rounded,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ProfileInputField(
                              controller: _phoneController,
                              label: strings.contact,
                              hint: strings.contactExample,
                              icon: Icons.call_rounded,
                              keyboardType: TextInputType.phone,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _ProfileInputField(
                        controller: _emailController,
                        label: strings.emailAddress,
                        hint: strings.authEmailHint,
                        icon: Icons.mail_rounded,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 14),
                      LocationAutocompleteField(
                        controller: _locationController,
                        label: strings.place,
                        hint: strings.placeExample,
                        icon: Icons.location_on_rounded,
                      ),
                      const SizedBox(height: 22),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          borderRadius: BorderRadius.circular(22),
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
                          onPressed: _continue,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            minimumSize: const Size(double.infinity, 58),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(22),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                strings.continueToCv,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(width: 10),
                              Icon(
                                Icons.arrow_forward_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ],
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

class _CandidateAvatarField extends StatelessWidget {
  const _CandidateAvatarField({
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
                    child: imageUrl.isNotEmpty
                        ? Image.network(
                            imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.add_a_photo_outlined,
                              color: colorScheme.onSurfaceVariant,
                              size: 24,
                            ),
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

class _ProfileInputField extends StatelessWidget {
  const _ProfileInputField({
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
