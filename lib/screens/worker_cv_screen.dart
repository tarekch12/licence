import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/models/social_models.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/services/auth_service.dart';
import 'package:licence/services/user_profile_service.dart';

class WorkerCvScreen extends StatefulWidget {
  const WorkerCvScreen({super.key, required this.flowData});

  final OnboardingFlowData flowData;

  @override
  State<WorkerCvScreen> createState() => _WorkerCvScreenState();
}

class _WorkerCvScreenState extends State<WorkerCvScreen> {
  String? _selectedCvFile;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedCvFile = widget.flowData.cvFile.isEmpty
        ? null
        : widget.flowData.cvFile;
  }

  Future<String?> _pickPdf() async {
    final controller = TextEditingController(text: _selectedCvFile ?? '');

    final selectedFile = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Upload PDF'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'PDF file name',
              hintText: 'cv_worker.pdf',
              prefixIcon: Icon(Icons.picture_as_pdf_outlined),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final value = controller.text.trim();
                if (value.isEmpty || !value.toLowerCase().endsWith('.pdf')) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      const SnackBar(
                        content: Text('Please enter a valid PDF file'),
                      ),
                    );
                  return;
                }
                Navigator.of(context).pop(value);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (!mounted || selectedFile == null) {
      return null;
    }

    setState(() => _selectedCvFile = selectedFile);
    return selectedFile;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _completeOnboarding({String? cvFile}) async {
    if (_isSaving) {
      return;
    }

    final user = AuthService.instance.currentUser;
    if (user == null) {
      _showMessage('Your session has expired. Please sign in again.');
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
        name: widget.flowData.name.trim().isEmpty
            ? null
            : widget.flowData.name.trim(),
        location: widget.flowData.location.trim().isEmpty
            ? null
            : widget.flowData.location.trim(),
        age: int.tryParse(widget.flowData.age.trim()),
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
      _showMessage(error.message);
    } catch (_) {
      _showMessage('Unable to save your profile right now.');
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
    return Scaffold(
      backgroundColor: const Color(0xFFF2F5FB),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF155DE8),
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
          'Complete Profile',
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
            color: Colors.white,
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
              const Text(
                'Worker CV',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF171C23),
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add your CV (optional)',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFF545E73),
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
                          color: const Color(0xFFF4F7FF),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFAAC4FA),
                            width: 3,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 74,
                              height: 74,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Color(0x14000000),
                                    blurRadius: 16,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.picture_as_pdf_rounded,
                                color: Color(0xFF175BEA),
                                size: 34,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                              ),
                              child: Text(
                                _selectedCvFile ?? 'Tap to upload PDF',
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _selectedCvFile == null
                                      ? const Color(0xFF175BEA)
                                      : const Color(0xFF171C23),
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
                          decoration: const BoxDecoration(
                            color: Color(0xFF175BEA),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x33175BEA),
                                blurRadius: 18,
                                offset: Offset(0, 10),
                              ),
                            ],
                          ),
                          child: const Icon(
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
                  color: const Color(0xFF175BEA),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x26175BEA),
                      blurRadius: 20,
                      offset: Offset(0, 10),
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
                      : const Text(
                          'Save CV and continue',
                          style: TextStyle(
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
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    color: Color(0xFF175BEA),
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
