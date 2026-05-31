import 'package:flutter/material.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/routes/app_routes.dart';
import 'package:khadamati/features/auth/services/auth_service.dart';
import 'package:khadamati/features/profile/services/storage_service.dart';
import 'package:khadamati/features/profile/services/user_profile_service.dart';

class WorkerCvScreen extends StatefulWidget {
  const WorkerCvScreen({super.key, required this.flowData});

  final OnboardingFlowData flowData;

  @override
  State<WorkerCvScreen> createState() => _WorkerCvScreenState();
}

class _WorkerCvScreenState extends State<WorkerCvScreen> {
  String? _selectedCvFile;
  bool _isSaving = false;
  bool _isUploadingCv = false;

  @override
  void initState() {
    super.initState();
    _selectedCvFile = widget.flowData.cvFile.isEmpty
        ? null
        : widget.flowData.cvFile;
  }

  String _cvLabel(String? value) {
    final normalizedValue = value?.trim() ?? '';
    if (normalizedValue.isEmpty) {
      return appStringsOf(context).tapToUploadPdf;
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

  Future<String?> _pickPdf() async {
    final strings = appStringsOf(context);
    if (_isUploadingCv) {
      return null;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage(strings.sessionExpired);
      return null;
    }

    setState(() => _isUploadingCv = true);

    try {
      final selectedFile = await StorageService.instance.pickAndUploadPdf(
        userId: user.uid,
        folder: 'worker_cvs',
      );

      if (!mounted || selectedFile == null) {
        return null;
      }

      setState(() => _selectedCvFile = selectedFile);
      return selectedFile;
    } on StorageUploadException catch (error) {
      _showMessage(strings.translateStorageMessage(error.message));
      return null;
    } catch (_) {
      _showMessage(strings.unableUploadCvNow);
      return null;
    } finally {
      if (mounted) {
        setState(() => _isUploadingCv = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _completeOnboarding({String? cvFile}) async {
    final strings = appStringsOf(context);
    if (_isSaving) {
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage(strings.sessionExpired);
      return;
    }

    setState(() => _isSaving = true);

    try {
      await UserProfileService.instance.saveCandidateProfile(
        user: user,
        flowData: widget.flowData,
        cvFile: cvFile,
      );

      MockSocialData.saveWorkerOnboardingProfile(
        categories: widget.flowData.selectedCategories,
        cvFile: cvFile,
        avatarUrl: widget.flowData.avatarUrl,
        name: widget.flowData.name.trim().isEmpty
            ? null
            : widget.flowData.name.trim(),
        location: widget.flowData.location.trim().isEmpty
            ? null
            : widget.flowData.location.trim(),
        age: int.tryParse(widget.flowData.age.trim()),
        phone: widget.flowData.phone.trim().isEmpty
            ? null
            : widget.flowData.phone.trim(),
        email: widget.flowData.email.trim().isEmpty
            ? null
            : widget.flowData.email.trim(),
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
      _showMessage(strings.unableSaveProfileNow);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handlePrimaryAction() async {
    if (_selectedCvFile != null) {
      await _completeOnboarding(cvFile: _selectedCvFile);
      return;
    }

    final pickedFile = await _pickPdf();
    if (!mounted || pickedFile == null) {
      return;
    }

    await _completeOnboarding(cvFile: pickedFile);
  }

  @override
  Widget build(BuildContext context) {
    final strings = appStringsOf(context);
    final colorScheme = ColorScheme.of(context);
    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: colorScheme.primary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
        toolbarHeight: 64,
        centerTitle: true,
        leadingWidth: 56,
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 22,
          ),
        ),
        title: Text(
          strings.completeProfile,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: const [SizedBox(width: 56)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(28),
            boxShadow: const [
              BoxShadow(
                color: Color(0x120B1E44),
                blurRadius: 24,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            children: [
              Text(
                strings.workerCv,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                strings.addCvOptional,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 15,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              GestureDetector(
                onTap: _pickPdf,
                child: SizedBox(
                  width: 208,
                  height: 208,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 186,
                        height: 186,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerHighest,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                            width: 3,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 74,
                              height: 74,
                              decoration: BoxDecoration(
                                color: colorScheme.surfaceContainer,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.picture_as_pdf_rounded,
                                color: colorScheme.primary,
                                size: 34,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              child: Text(
                                _cvLabel(_selectedCvFile),
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _selectedCvFile == null
                                      ? colorScheme.primary
                                      : colorScheme.onSurface,
                                  fontSize: 14,
                                  fontWeight: _selectedCvFile == null
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 10,
                        bottom: 22,
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: colorScheme.primary.withValues(
                                  alpha: 0.2,
                                ),
                                blurRadius: 18,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: _isUploadingCv
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 30,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withValues(alpha: 0.15),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: FilledButton(
                  onPressed: _isSaving ? null : _handlePrimaryAction,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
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
                      : Text(
                          strings.saveCvAndContinue,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _isSaving ? null : () => _completeOnboarding(),
                child: Text(
                  strings.skip,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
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
