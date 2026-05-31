import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khadamati/features/auth/providers/auth_providers.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/routes/app_routes.dart';
import 'package:khadamati/features/auth/widgets/auth_shell.dart';
import 'package:khadamati/shared/widgets/language_toggle_button.dart';

class AuthChoiceScreen extends ConsumerStatefulWidget {
  const AuthChoiceScreen({super.key});

  @override
  ConsumerState<AuthChoiceScreen> createState() => _AuthChoiceScreenState();
}

class _AuthChoiceScreenState extends ConsumerState<AuthChoiceScreen> {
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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signIn() async {
    try {
      await ref
          .read(authControllerProvider.notifier)
          .signIn(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );
      if (!mounted) {
        return;
      }
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.sessionGate,
        (route) => false,
      );
    } catch (error) {
      final message = ref.read(authServiceProvider).mapException(error);
      _showMessage(ref.read(appStringsProvider).translateAuthMessage(message));
    }
  }

  Future<void> _sendPasswordReset() async {
    final strings = ref.read(appStringsProvider);
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      _showMessage(strings.enterEmailFirstForReset);
      return;
    }

    try {
      await ref.read(authControllerProvider.notifier).sendPasswordReset(email);
      if (!mounted) {
        return;
      }
      _showMessage(strings.passwordResetSent);
    } catch (error) {
      final message = ref.read(authServiceProvider).mapException(error);
      _showMessage(strings.translateAuthMessage(message));
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      await ref.read(authControllerProvider.notifier).signInWithGoogle();
      if (!mounted) {
        return;
      }
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.sessionGate,
        (route) => false,
      );
    } catch (error) {
      final rawMessage = ref.read(authServiceProvider).mapException(error);
      if (rawMessage != 'Google sign-in was canceled.') {
        _showMessage(
          ref.read(appStringsProvider).translateAuthMessage(rawMessage),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSubmitting = ref.watch(authControllerProvider).isLoading;
    final strings = ref.watch(appStringsProvider);

    return AuthScreenScaffold(
      headerAction: const LanguageToggleButton(onDarkBackground: true),
      cardTitle: strings.appName,
      headline: strings.signInHeadline,
      description: strings.signInDescription,
      fields: [
        AuthInputField(
          controller: _emailController,
          label: strings.emailAddress,
          hint: strings.authEmailHint,
          leading: Icons.email_rounded,
          keyboardType: TextInputType.emailAddress,
        ),
        AuthInputField(
          controller: _passwordController,
          label: strings.password,
          hint: strings.hiddenPasswordHint,
          leading: Icons.lock_rounded,
          obscureText: true,
          showVisibilityToggle: true,
          labelActionText: strings.forgotPassword,
          onLabelActionTap: _sendPasswordReset,
        ),
      ],
      primaryActionLabel: strings.signIn,
      onPrimaryAction: _signIn,
      isPrimaryActionLoading: isSubmitting,
      dividerLabel: strings.orContinueWith,
      googleActionLabel: strings.continueWithGoogle,
      switchPrompt: strings.noAccountPrompt,
      switchActionLabel: strings.createAccount,
      onSwitchTap: () => Navigator.pushNamed(context, AppRoutes.authForm),
      onGoogleAction: _signInWithGoogle,
    );
  }
}
