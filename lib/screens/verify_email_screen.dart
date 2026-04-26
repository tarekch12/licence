import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licence/providers/auth_providers.dart';
import 'package:licence/providers/language_providers.dart';
import 'package:licence/routes/app_routes.dart';

class VerifyEmailScreen extends ConsumerWidget {
  const VerifyEmailScreen({super.key});

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _refreshVerification(
    BuildContext context,
    WidgetRef ref,
  ) async {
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
        _showMessage(
          context,
          strings.translateAuthMessage(message),
        );
      }
    } finally {
      actionNotifier.state = null;
    }
  }

  Future<void> _resendVerification(
    BuildContext context,
    WidgetRef ref,
  ) async {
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
        _showMessage(
          context,
          strings.translateAuthMessage(message),
        );
      }
    } finally {
      actionNotifier.state = null;
    }
  }

  Future<void> _signOut(
    BuildContext context,
    WidgetRef ref,
  ) async {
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
        _showMessage(
          context,
          strings.translateAuthMessage(message),
        );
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

    return Scaffold(
      backgroundColor: const Color(0xFFF2F5FB),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF155DE8),
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        title: Text(
          strings.verifyEmail,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          TextButton(
            onPressed: isSigningOut ? null : () => _signOut(context, ref),
            child: Text(
              isSigningOut ? '...' : strings.signOut,
              style: const TextStyle(
                color: Colors.white,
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
                color: Colors.white,
                borderRadius: BorderRadius.circular(28),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x120B1E44),
                    blurRadius: 24,
                    offset: Offset(0, 12),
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
                      color: const Color(0xFFE8F0FF),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(
                      Icons.mark_email_unread_rounded,
                      color: Color(0xFF155DE8),
                      size: 36,
                    ),
                  ),
                  Text(
                    strings.checkInbox,
                    style: TextStyle(
                      color: Color(0xFF171C23),
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    strings.verificationLinkSentTo(currentUser?.email),
                    style: const TextStyle(
                      color: Color(0xFF545E73),
                      fontSize: 15,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 22),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFF175BEA),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x26175BEA),
                          blurRadius: 20,
                          offset: Offset(0, 10),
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
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              strings.verifiedMyEmail,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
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
                      side: const BorderSide(
                        color: Color(0xFFD0DAEF),
                      ),
                    ),
                    child: isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            strings.resendVerificationEmail,
                            style: TextStyle(
                              color: Color(0xFF175BEA),
                              fontSize: 15,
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
