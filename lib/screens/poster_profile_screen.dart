import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/widgets/app_text_field.dart';
import 'package:licence/widgets/page_shell.dart';

class PosterProfileScreen extends StatefulWidget {
  const PosterProfileScreen({
    super.key,
    required this.mode,
  });

  final AuthMode mode;

  @override
  State<PosterProfileScreen> createState() => _PosterProfileScreenState();
}

class _PosterProfileScreenState extends State<PosterProfileScreen> {
  late final TextEditingController _companyController;
  late final TextEditingController _placeController;
  late final TextEditingController _domainController;
  late final TextEditingController _jobTitleController;
  late final TextEditingController _contractController;
  late final TextEditingController _summaryController;

  @override
  void initState() {
    super.initState();
    _companyController = TextEditingController();
    _placeController = TextEditingController();
    _domainController = TextEditingController();
    _jobTitleController = TextEditingController();
    _contractController = TextEditingController();
    _summaryController = TextEditingController();
  }

  @override
  void dispose() {
    _companyController.dispose();
    _placeController.dispose();
    _domainController.dispose();
    _jobTitleController.dispose();
    _contractController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Poster Profile',
      headline: 'Create your offer profile.',
      description: 'Add company and job details.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.mode == AuthMode.signUp ? 'Poster profile' : 'Edit poster profile',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Use real fields for company and offer data.',
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 20),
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
            onPressed: () {},
            icon: const Icon(Icons.campaign_outlined),
            label: const Text('Publish profile'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 54),
              backgroundColor: const Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }
}
