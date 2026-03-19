import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/widgets/field_preview_tile.dart';
import 'package:licence/widgets/page_shell.dart';

class AuthFormScreen extends StatelessWidget {
  const AuthFormScreen({
    super.key,
    required this.mode,
  });

  final AuthMode mode;

  @override
  Widget build(BuildContext context) {
    final isSignUp = mode == AuthMode.signUp;

    return PageShell(
      title: mode.title,
      headline: isSignUp
          ? 'Create the account first, then choose if this is a user or a poster.'
          : 'Sign in before selecting the user type.',
      description: isSignUp
          ? 'This route keeps authentication isolated from the rest of the onboarding.'
          : 'After authentication, route the person to the type selection step.',
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isSignUp ? 'Account registration' : 'Account access',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1D2A30),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isSignUp
                ? 'Collect the basic credentials here only.'
                : 'Keep the login page focused on credentials.',
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: Color(0xFF55646C),
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              if (isSignUp)
                const FieldPreviewTile(
                  label: 'Full name',
                  hint: 'Your complete name',
                  icon: Icons.badge_outlined,
                ),
              const FieldPreviewTile(
                label: 'Email',
                hint: 'name@email.com',
                icon: Icons.alternate_email,
              ),
              const FieldPreviewTile(
                label: 'Password',
                hint: 'Enter your password',
                icon: Icons.lock_outline,
              ),
              if (isSignUp)
                const FieldPreviewTile(
                  label: 'Phone number',
                  hint: '+213 555 12 34 56',
                  icon: Icons.phone_outlined,
                ),
            ],
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.accountType,
                    arguments: mode,
                  );
                },
                icon: const Icon(Icons.arrow_forward),
                label: Text('${mode.actionLabel} and select type'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
