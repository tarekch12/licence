import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/models/social_models.dart';
import 'package:khadamati/features/auth/providers/auth_providers.dart';
import 'package:khadamati/features/auth/screens/account_type_screen.dart';
import 'package:khadamati/features/shell/screens/app_shell_screen.dart';
import 'package:khadamati/features/auth/screens/auth_choice_screen.dart';
import 'package:khadamati/features/auth/screens/verify_email_screen.dart';

class SessionGate extends ConsumerWidget {
  const SessionGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateChangesProvider);

    return authState.when(
      loading: () => const _SessionLoadingScreen(),
      error: (_, __) => const _SessionLoadingScreen(),
      data: (user) {
        if (user == null) {
          return const AuthChoiceScreen();
        }

        if (!user.emailVerified) {
          return const VerifyEmailScreen();
        }

        final profileState = ref.watch(userProfileProvider(user.uid));

        return profileState.when(
          loading: () => const _SessionLoadingScreen(),
          error: (_, __) => const _SessionLoadingScreen(),
          data: (profile) {
            if (profile == null || !profile.onboardingComplete) {
              return AccountTypeScreen(
                flowData: OnboardingFlowData(
                  mode: AuthMode.signUp,
                  accountType: profile?.accountType,
                  avatarUrl: profile?.avatarUrl.isNotEmpty == true
                      ? profile!.avatarUrl
                      : (user.photoURL ?? ''),
                  name: profile?.displayName.isNotEmpty == true
                      ? profile!.displayName
                      : (user.displayName ?? ''),
                  age: profile?.age?.toString() ?? '',
                  phone: profile?.phone ?? '',
                  email: user.email ?? '',
                  location: profile?.location ?? '',
                  selectedCategories: profile?.categories ?? const [],
                  cvFile: profile?.cvFile ?? '',
                ),
              );
            }

            MockSocialData.syncFromFirebaseProfile(
              profile,
              fallbackAvatarUrl: user.photoURL ?? '',
            );
            return AppShellScreen(accountType: profile.accountType);
          },
        );
      },
    );
  }
}

class _SessionLoadingScreen extends StatelessWidget {
  const _SessionLoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF2F5FB),
      body: Center(child: CircularProgressIndicator()),
    );
  }
}
