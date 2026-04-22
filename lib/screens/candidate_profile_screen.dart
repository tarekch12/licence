import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/widgets/app_text_field.dart';
import 'package:licence/widgets/page_shell.dart';

class CandidateProfileScreen extends StatefulWidget {
  const CandidateProfileScreen({
    super.key,
    required this.flowData,
  });

  final OnboardingFlowData flowData;

  @override
  State<CandidateProfileScreen> createState() => _CandidateProfileScreenState();
}

class _CandidateProfileScreenState extends State<CandidateProfileScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _cvController;
  late final TextEditingController _specialtiesController;
  late final TextEditingController _experienceController;
  late final TextEditingController _domainController;
  late final TextEditingController _locationController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.flowData.name);
    _cvController = TextEditingController();
    _specialtiesController = TextEditingController();
    _experienceController = TextEditingController();
    _domainController = TextEditingController();
    _locationController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cvController.dispose();
    _specialtiesController.dispose();
    _experienceController.dispose();
    _domainController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.appShell,
      (route) => false,
      arguments: AccountType.candidate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'User Profile',
      headline: 'Complete your profile.',
      description: 'Add CV and core info.',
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
              'Build a strong worker profile so employers can understand your experience faster.',
              style: TextStyle(
                color: Color(0xFF1A1A1A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            widget.flowData.mode == AuthMode.signUp
                ? 'Candidate profile'
                : 'Edit profile',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Finish your worker information before entering the app.',
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: _nameController,
            label: 'Full name',
            hint: 'Aboubakr Boulahya',
            icon: Icons.badge_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _cvController,
            label: 'CV file',
            hint: 'Resume_2026.pdf',
            icon: Icons.description_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _specialtiesController,
            label: 'Specialties',
            hint: 'Flutter, UI Design',
            icon: Icons.workspace_premium_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _experienceController,
            label: 'Experience',
            hint: 'Junior / Mid / Senior',
            icon: Icons.trending_up,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _domainController,
            label: 'Preferred domain',
            hint: 'Mobile development',
            icon: Icons.cases_outlined,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _locationController,
            label: 'Location',
            hint: 'Algiers, Algeria',
            icon: Icons.location_on_outlined,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _saveProfile,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Save profile'),
          ),
        ],
      ),
    );
  }
}
