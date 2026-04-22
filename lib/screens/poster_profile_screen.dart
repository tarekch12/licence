import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/widgets/app_text_field.dart';
import 'package:licence/widgets/page_shell.dart';

class PosterProfileScreen extends StatefulWidget {
  const PosterProfileScreen({
    super.key,
    required this.flowData,
  });

  final OnboardingFlowData flowData;

  @override
  State<PosterProfileScreen> createState() => _PosterProfileScreenState();
}

class _PosterProfileScreenState extends State<PosterProfileScreen> {
  late final TextEditingController _employerNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _companyController;
  late final TextEditingController _placeController;
  late final TextEditingController _domainController;
  late final TextEditingController _jobTitleController;
  late final TextEditingController _contractController;
  late final TextEditingController _summaryController;

  @override
  void initState() {
    super.initState();
    _employerNameController = TextEditingController(text: widget.flowData.name);
    _emailController = TextEditingController(text: widget.flowData.email);
    _companyController = TextEditingController();
    _placeController = TextEditingController();
    _domainController = TextEditingController();
    _jobTitleController = TextEditingController();
    _contractController = TextEditingController();
    _summaryController = TextEditingController();
  }

  @override
  void dispose() {
    _employerNameController.dispose();
    _emailController.dispose();
    _companyController.dispose();
    _placeController.dispose();
    _domainController.dispose();
    _jobTitleController.dispose();
    _contractController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.appShell,
      (route) => false,
      arguments: AccountType.poster,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Employer Profile',
      headline: 'Add employer information.',
      description: 'Complete the employer setup after sign up.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0x143B82F6), Color(0x148B5CF6)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Create a polished employer profile before publishing opportunities.',
              style: TextStyle(
                color: Color(0xFF1A1A1A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.flowData.mode == AuthMode.signUp
                ? 'Employer profile'
                : 'Edit employer profile',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add the employer information before entering the app.',
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: _employerNameController,
            label: 'Employer name',
            hint: 'Your full name',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _emailController,
            label: 'Contact email',
            hint: 'hr@company.com',
            icon: Icons.alternate_email,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _companyController,
            label: 'Company name',
            hint: 'North Gate Studio',
            icon: Icons.business_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _placeController,
            label: 'Place',
            hint: 'Algiers, Algeria',
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _domainController,
            label: 'Domain',
            hint: 'Technology',
            icon: Icons.domain_verification_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _jobTitleController,
            label: 'Job title',
            hint: 'Flutter Developer',
            icon: Icons.work_outline,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _contractController,
            label: 'Contract type',
            hint: 'Full time / Remote',
            icon: Icons.schedule_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _summaryController,
            label: 'Offer summary',
            hint: 'Describe the role',
            icon: Icons.edit_note,
            maxLines: 3,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saveProfile,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Save employer profile'),
          ),
        ],
      ),
    );
  }
}
