import 'package:flutter/material.dart';
import 'package:licence/models/app_flow.dart';
import 'package:licence/routes/app_routes.dart';
import 'package:licence/screens/account_type_screen.dart';
import 'package:licence/screens/auth_choice_screen.dart';
import 'package:licence/screens/auth_form_screen.dart';
import 'package:licence/screens/candidate_profile_screen.dart';
import 'package:licence/screens/poster_profile_screen.dart';

class JobConnectApp extends StatelessWidget {
  const JobConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Job Connect',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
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
        }

        return MaterialPageRoute<void>(
          builder: (_) => const AuthChoiceScreen(),
          settings: settings,
        );
      },
    );
  }
}
