import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/screens/app_shell_screen.dart';
import 'package:licence/screens/account_type_screen.dart';
import 'package:licence/screens/auth_choice_screen.dart';
import 'package:licence/screens/auth_form_screen.dart';
import 'package:licence/screens/candidate_profile_screen.dart';
import 'package:licence/screens/poster_profile_screen.dart';
import 'package:licence/theme/dz_theme.dart';

class JobConnectApp extends StatelessWidget {
  const JobConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DZ Service',
      theme: buildDzTheme(),
      initialRoute: AppRoutes.authChoice,
      onGenerateRoute: (settings) {
        switch (settings.name) {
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
          case AppRoutes.accountType:
            final mode = settings.arguments as AuthMode? ?? AuthMode.signUp;
            return MaterialPageRoute<void>(
              builder: (_) => AccountTypeScreen(mode: mode),
              settings: settings,
            );
          case AppRoutes.candidateProfile:
            final mode = settings.arguments as AuthMode? ?? AuthMode.signUp;
            return MaterialPageRoute<void>(
              builder: (_) => CandidateProfileScreen(mode: mode),
              settings: settings,
            );
          case AppRoutes.posterProfile:
            final mode = settings.arguments as AuthMode? ?? AuthMode.signUp;
            return MaterialPageRoute<void>(
              builder: (_) => PosterProfileScreen(mode: mode),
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
          builder: (_) => const AuthChoiceScreen(),
          settings: settings,
        );
      },
    );
  }
}
