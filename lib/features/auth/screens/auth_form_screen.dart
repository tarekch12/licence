import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khadamati/features/auth/providers/auth_providers.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/routes/app_routes.dart';
import 'package:khadamati/features/auth/widgets/auth_shell.dart';
import 'package:khadamati/shared/widgets/language_toggle_button.dart';

class AuthFormScreen extends ConsumerStatefulWidget {
  const AuthFormScreen({super.key});

  @override
  ConsumerState<AuthFormScreen> createState() => _AuthFormScreenState();
}

class _AuthFormScreenState extends ConsumerState<AuthFormScreen> {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _confirmPasswordController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _validateForm() {
    final strings = ref.read(appStringsProvider);
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (email.isEmpty) {
      return strings.enterEmailAddress;
    }
    if (!_emailPattern.hasMatch(email)) {
      return strings.enterValidEmailAddress;
    }
    if (password.isEmpty) {
      return strings.enterPassword;
    }
    if (password.length < 6) {
      return strings.passwordTooShort;
    }
    if (confirmPassword.isEmpty) {
      return strings.confirmYourPassword;
    }
    if (password != confirmPassword) {
      return strings.passwordsDoNotMatch;
    }
    return null;
  }

  Future<void> _signUp() async {
    final strings = ref.read(appStringsProvider);
    final validationMessage = _validateForm();
    if (validationMessage != null) {
      _showMessage(validationMessage);
      return;
    }

    try {
      final verificationWarning = await ref
          .read(authControllerProvider.notifier)
          .signUp(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          );

      if (!mounted) {
        return;
      }

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.verifyEmail,
        (route) => false,
      );

      if (verificationWarning != null && verificationWarning.isNotEmpty) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) {
            return;
          }
          _showMessage(
            '${strings.translateAuthMessage(verificationWarning)} ${strings.resendFromNextScreen}',
          );
        });
      }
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
      description: strings.signUpDescription,
      fields: [
        AuthInputField(
          controller: _emailController,
          label: strings.workEmail,
          hint: strings.authWorkEmailHint,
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
        ),
        AuthInputField(
          controller: _confirmPasswordController,
          label: strings.confirmPassword,
          hint: strings.hiddenPasswordHint,
          leading: Icons.verified_user_rounded,
          obscureText: true,
        ),
      ],
      primaryActionLabel: strings.createAccount,
      onPrimaryAction: _signUp,
      isPrimaryActionLoading: isSubmitting,
      dividerLabel: strings.orLabel,
      googleActionLabel: strings.continueWithGoogle,
      switchPrompt: strings.alreadyHaveAccount,
      switchActionLabel: strings.logIn,
      onSwitchTap: () => Navigator.pop(context),
      onGoogleAction: _signInWithGoogle,
      footerNote: strings.signUpFooter,
    );
  }
}
