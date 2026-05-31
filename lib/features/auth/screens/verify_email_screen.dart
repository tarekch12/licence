import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khadamati/features/auth/providers/auth_providers.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/routes/app_routes.dart';

class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _refreshVerification(BuildContext context, WidgetRef ref) async {
    final strings = ref.read(appStringsProvider);
    final actionNotifier = ref.read(verifyEmailActionProvider.notifier);
    if (ref.read(verifyEmailActionProvider) != null) {
      return;
    }

    actionNotifier.state = VerifyEmailAction.refresh;

    try {
      final isVerified = await ref
          .read(authControllerProvider.notifier)
          .refreshCurrentUserVerification();

      if (!context.mounted) {
        return;
      }

      if (isVerified) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.sessionGate,
          (route) => false,
        );
        return;
      }

      _showMessage(context, strings.emailNotVerifiedYet);
    } catch (error) {
      if (context.mounted) {
        final message = ref.read(authServiceProvider).mapException(error);
        _showMessage(context, strings.translateAuthMessage(message));
      }
    } finally {
      actionNotifier.state = null;
    }
  }

  Future<void> _resendVerification(BuildContext context, WidgetRef ref) async {
    final strings = ref.read(appStringsProvider);
    final actionNotifier = ref.read(verifyEmailActionProvider.notifier);
    if (ref.read(verifyEmailActionProvider) != null) {
      return;
    }

    actionNotifier.state = VerifyEmailAction.resend;

    try {
      await ref.read(authControllerProvider.notifier).resendEmailVerification();
      if (context.mounted) {
        _showMessage(context, strings.verificationEmailSent);
      }
    } catch (error) {
      if (context.mounted) {
        final message = ref.read(authServiceProvider).mapException(error);
        _showMessage(context, strings.translateAuthMessage(message));
      }
    } finally {
      actionNotifier.state = null;
    }
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final strings = ref.read(appStringsProvider);
    final actionNotifier = ref.read(verifyEmailActionProvider.notifier);
    if (ref.read(verifyEmailActionProvider) != null) {
      return;
    }

    actionNotifier.state = VerifyEmailAction.signOut;

    try {
      await ref.read(authControllerProvider.notifier).signOut();
      if (!context.mounted) {
        return;
      }
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.sessionGate,
        (route) => false,
      );
    } catch (error) {
      if (context.mounted) {
        final message = ref.read(authServiceProvider).mapException(error);
        _showMessage(context, strings.translateAuthMessage(message));
      }
    } finally {
      actionNotifier.state = null;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final currentUser = ref.watch(currentUserProvider);
    final currentAction = ref.watch(verifyEmailActionProvider);
    final isRefreshing = currentAction == VerifyEmailAction.refresh;
    final isSending = currentAction == VerifyEmailAction.resend;
    final isSigningOut = currentAction == VerifyEmailAction.signOut;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          strings.verifyEmail,
          style: theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: isSigningOut ? null : () => _signOut(context, ref),
            child: Text(
              isSigningOut ? '...' : strings.signOut,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Container(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: theme.shadowColor.withOpacity(0.12),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    margin: const EdgeInsets.only(bottom: 18),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Icon(
                      Icons.mark_email_unread_rounded,
                      color: colorScheme.primary,
                      size: 36,
                    ),
                  ),
                  Text(
                    strings.checkInbox,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.textTheme.headlineSmall?.color,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    strings.verificationLinkSentTo(currentUser?.email),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.textTheme.bodyMedium?.color,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 22),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withOpacity(0.16),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: FilledButton(
                      onPressed: currentAction == null
                          ? () => _refreshVerification(context, ref)
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        minimumSize: const Size(double.infinity, 54),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(22),
                        ),
                      ),
                      child: isRefreshing
                          ? SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  colorScheme.onPrimary,
                                ),
                              ),
                            )
                          : Text(
                              strings.verifiedMyEmail,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: currentAction == null
                        ? () => _resendVerification(context, ref)
                        : null,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      side: BorderSide(color: theme.dividerColor),
                    ),
                    child: isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            strings.resendVerificationEmail,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
