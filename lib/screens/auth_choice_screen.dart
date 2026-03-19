import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/widgets/feature_badge.dart';
import 'package:licence/widgets/page_shell.dart';

class AuthChoiceScreen extends StatelessWidget {
  const AuthChoiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PageShell(
      title: 'Job Connect',
      headline: 'A job app built for both candidates and offer posters.',
      description:
          'Start with authentication, then choose the type of account and complete the right profile flow.',
      sideContent: const [
        FeatureBadge(
          value: '2',
          label: 'Account roles',
          icon: Icons.people_alt_outlined,
        ),
        FeatureBadge(
          value: 'Flow',
          label: 'Auth to profile',
          icon: Icons.route_outlined,
        ),
        FeatureBadge(
          value: 'Fast',
          label: 'Simple onboarding',
          icon: Icons.bolt_outlined,
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Choose how the user enters the app',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D2A30),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Keep sign up and sign in as separate routes, then move to type selection.',
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF55646C),
            ),
          ),
          const SizedBox(height: 24),
          _ActionCard(
            title: 'Sign up',
            subtitle: 'Create a new account and continue to the type selection.',
            icon: Icons.app_registration,
            buttonLabel: 'Open sign up',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.authForm,
                arguments: AuthMode.signUp,
              );
            },
          ),
          const SizedBox(height: 16),
          _ActionCard(
            title: 'Sign in',
            subtitle: 'Log in first, then choose whether this is a user or poster account.',
            icon: Icons.login,
            buttonLabel: 'Open sign in',
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.authForm,
                arguments: AuthMode.signIn,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F5EF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE6E0D5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE2F1EC),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(icon, color: const Color(0xFF0F766E)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A252B),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xFF66747C),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            ),
            child: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}
