import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/widgets/page_shell.dart';
import 'package:licence/widgets/type_option_card.dart';

class AccountTypeScreen extends StatelessWidget {
  const AccountTypeScreen({
    super.key,
    required this.mode,
  });

  final AuthMode mode;

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Select Type',
      headline: 'Choose the side of the hiring process for this account.',
      description:
          'After authentication, the app routes to a dedicated setup screen for the selected type.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${mode.title} completed',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D2A30),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Now select whether the account is for a candidate searching jobs or a poster publishing offers.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF55646C),
            ),
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final vertical = constraints.maxWidth < 700;
              final children = [
                Expanded(
                  child: TypeOptionCard(
                    title: 'User',
                    subtitle:
                        'The job seeker adds CV, name, specialties, experience, and domain.',
                    icon: Icons.person_search_outlined,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.candidateProfile,
                        arguments: mode,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16, height: 16),
                Expanded(
                  child: TypeOptionCard(
                    title: 'Poster',
                    subtitle:
                        'The offer poster adds place, company name, domain, and role details.',
                    icon: Icons.apartment_outlined,
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.posterProfile,
                        arguments: mode,
                      );
                    },
                  ),
                ),
              ];

              return vertical ? Column(children: children) : Row(children: children);
            },
          ),
        ],
      ),
    );
  }
}
