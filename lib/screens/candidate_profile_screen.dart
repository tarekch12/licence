import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/widgets/field_preview_tile.dart';
import 'package:licence/widgets/page_shell.dart';

class CandidateProfileScreen extends StatelessWidget {
  const CandidateProfileScreen({
    super.key,
    required this.mode,
  });

  final AuthMode mode;

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'User Profile',
      headline: 'Candidate setup for searching jobs and presenting a clear CV.',
      description:
          'This screen is dedicated to the user profile after authentication and type selection.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mode == AuthMode.signUp ? 'Complete candidate profile' : 'Update candidate profile',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D2A30),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Recommended fields for the user: CV, name, specialties, phone, preferred domain, and experience.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF55646C),
            ),
          ),
          const SizedBox(height: 24),
          const Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              FieldPreviewTile(
                label: 'Full name',
                hint: 'Aboubakr Boulahya',
                icon: Icons.badge_outlined,
              ),
              FieldPreviewTile(
                label: 'CV file',
                hint: 'Resume_2026.pdf',
                icon: Icons.description_outlined,
              ),
              FieldPreviewTile(
                label: 'Specialties',
                hint: 'Flutter, UI Design, Firebase',
                icon: Icons.workspace_premium_outlined,
              ),
              FieldPreviewTile(
                label: 'Experience',
                hint: 'Junior / Mid / Senior',
                icon: Icons.trending_up,
              ),
              FieldPreviewTile(
                label: 'Preferred domain',
                hint: 'Mobile development',
                icon: Icons.cases_outlined,
              ),
              FieldPreviewTile(
                label: 'Location',
                hint: 'Algiers, Algeria',
                icon: Icons.location_on_outlined,
              ),
            ],
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Save candidate profile'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }
}
