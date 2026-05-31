import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khadamati/app/session_gate.dart';
import 'package:khadamati/core/models/app_flow.dart';
import 'package:khadamati/core/providers/language_providers.dart';
import 'package:khadamati/core/providers/theme_providers.dart';
import 'package:khadamati/core/routes/app_routes.dart';
import 'package:khadamati/features/auth/screens/account_type_screen.dart';
import 'package:khadamati/features/shell/screens/app_shell_screen.dart';
import 'package:khadamati/features/auth/screens/auth_choice_screen.dart';
import 'package:khadamati/features/auth/screens/auth_form_screen.dart';
import 'package:khadamati/features/profile/screens/candidate_profile_screen.dart';
import 'package:khadamati/features/profile/screens/poster_profile_screen.dart';
import 'package:khadamati/features/auth/screens/verify_email_screen.dart';
import 'package:khadamati/features/profile/screens/worker_category_selection_screen.dart';
import 'package:khadamati/features/profile/screens/worker_cv_screen.dart';
import 'package:khadamati/core/theme/app_theme.dart';

class JobConnectApp extends ConsumerWidget {
  const JobConnectApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(appLocaleProvider);
    final strings = ref.watch(appStringsProvider);
    final themeMode = ref.watch(appThemeModeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: strings.appName,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildDzTheme(locale: locale),
      darkTheme: buildDzTheme(locale: locale, brightness: Brightness.dark),
      themeMode: themeMode,
      initialRoute: AppRoutes.sessionGate,
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case AppRoutes.sessionGate:
            return MaterialPageRoute<void>(
              builder: (_) => const SessionGate(),
              settings: settings,
            );
          case AppRoutes.authChoice:
            return MaterialPageRoute<void>(
              builder: (_) => const AuthChoiceScreen(),
              settings: settings,
            );
          case AppRoutes.authForm:
            return MaterialPageRoute<void>(
              builder: (_) => const AuthFormScreen(),
              settings: settings,
            );
          case AppRoutes.verifyEmail:
            return MaterialPageRoute<void>(
              builder: (_) => const VerifyEmailScreen(),
              settings: settings,
            );
          case AppRoutes.accountType:
            final flowData =
                settings.arguments as OnboardingFlowData? ??
                const OnboardingFlowData(mode: AuthMode.signUp);
            return MaterialPageRoute<void>(
              builder: (_) => AccountTypeScreen(flowData: flowData),
              settings: settings,
            );
          case AppRoutes.candidateProfile:
            final flowData =
                settings.arguments as OnboardingFlowData? ??
                const OnboardingFlowData(
                  mode: AuthMode.signUp,
                  accountType: AccountType.candidate,
                );
            return MaterialPageRoute<void>(
              builder: (_) => CandidateProfileScreen(flowData: flowData),
              settings: settings,
            );
          case AppRoutes.workerCategories:
            final flowData =
                settings.arguments as OnboardingFlowData? ??
                const OnboardingFlowData(
                  mode: AuthMode.signUp,
                  accountType: AccountType.candidate,
                );
            return MaterialPageRoute<void>(
              builder: (_) => WorkerCategorySelectionScreen(flowData: flowData),
              settings: settings,
            );
          case AppRoutes.workerCv:
            final flowData =
                settings.arguments as OnboardingFlowData? ??
                const OnboardingFlowData(
                  mode: AuthMode.signUp,
                  accountType: AccountType.candidate,
                );
            return MaterialPageRoute<void>(
              builder: (_) => WorkerCvScreen(flowData: flowData),
              settings: settings,
            );
          case AppRoutes.posterProfile:
            final flowData =
                settings.arguments as OnboardingFlowData? ??
                const OnboardingFlowData(
                  mode: AuthMode.signUp,
                  accountType: AccountType.poster,
                );
            return MaterialPageRoute<void>(
              builder: (_) => PosterProfileScreen(flowData: flowData),
              settings: settings,
            );
          case AppRoutes.appShell:
            final accountType =
                settings.arguments as AccountType? ?? AccountType.candidate;
            return MaterialPageRoute<void>(
              builder: (_) => AppShellScreen(accountType: accountType),
              settings: settings,
            );
        }

        return MaterialPageRoute<void>(
          builder: (_) => const SessionGate(),
          settings: settings,
        );
      },
    );
  }
}
