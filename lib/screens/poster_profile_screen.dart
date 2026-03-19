import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/widgets/field_preview_tile.dart';
import 'package:licence/widgets/page_shell.dart';

class PosterProfileScreen extends StatelessWidget {
  const PosterProfileScreen({
    super.key,
    required this.mode,
  });

  final AuthMode mode;

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Poster Profile',
      headline: 'Poster setup for publishing offers and presenting company identity.',
      description:
          'This route is separated from candidate onboarding and focuses on offer creation details.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            mode == AuthMode.signUp ? 'Complete poster profile' : 'Update poster profile',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D2A30),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Recommended fields for the poster: place, company name, domain, job title, contract type, and offer summary.',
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
                label: 'Company / poster name',
                hint: 'North Gate Studio',
                icon: Icons.business_outlined,
              ),
              FieldPreviewTile(
                label: 'Place',
                hint: 'Algiers, Algeria',
                icon: Icons.location_on_outlined,
              ),
              FieldPreviewTile(
                label: 'Domain',
                hint: 'Technology / Healthcare / Finance',
                icon: Icons.domain_verification_outlined,
              ),
              FieldPreviewTile(
                label: 'Job title',
                hint: 'Flutter Developer',
                icon: Icons.work_outline,
              ),
              FieldPreviewTile(
                label: 'Contract type',
                hint: 'Full time / Remote / Internship',
                icon: Icons.schedule_outlined,
              ),
              FieldPreviewTile(
                label: 'Offer summary',
                hint: 'Describe the position and requirements',
                icon: Icons.edit_note,
              ),
            ],
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.campaign_outlined),
            label: const Text('Publish poster profile'),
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
