import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/widgets/app_text_field.dart';
import 'package:licence/widgets/google_icon.dart';
import 'package:licence/widgets/page_shell.dart';

class AuthChoiceScreen extends StatefulWidget {
  const AuthChoiceScreen({super.key});

  @override
  State<AuthChoiceScreen> createState() => _AuthChoiceScreenState();
}

class _AuthChoiceScreenState extends State<AuthChoiceScreen> {
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return PageShell(
      title: 'DZ Service',
      headline: 'Welcome back.',
      description: 'Sign in to manage jobs, messages, and your service profile.',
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
            child: Text(
              'Access your DZ Service workspace with a cleaner, faster sign-in flow.',
              style: theme.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 18),
          AppTextField(
            controller: _emailController,
            label: 'Email',
            hint: 'name@email.com',
            icon: Icons.alternate_email,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Password',
            icon: Icons.lock_outline,
            obscureText: true,
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.accountType,
                arguments: const OnboardingFlowData(mode: AuthMode.signIn),
              );
            },
            child: const Text('Sign in'),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.authForm),
              child: const Text('No account? Sign up'),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'or continue with',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 16),
          Center(
            child: InkWell(
              onTap: () {},
              borderRadius: BorderRadius.circular(30),
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x080C1B33),
                      blurRadius: 16,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: const Center(child: GoogleIcon(size: 15)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
