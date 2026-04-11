enum AuthMode { signIn, signUp }

enum AccountType { candidate, poster }

class OnboardingFlowData {
  const OnboardingFlowData({
    required this.mode,
    this.accountType,
    this.name = '',
    this.email = '',
    this.password = '',
  });

  final AuthMode mode;
  final AccountType? accountType;
  final String name;
  final String email;
  final String password;

  OnboardingFlowData copyWith({
    AuthMode? mode,
    AccountType? accountType,
    String? name,
    String? email,
    String? password,
  }) {
    return OnboardingFlowData(
      mode: mode ?? this.mode,
      accountType: accountType ?? this.accountType,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
    );
  }
}

extension AuthModeLabel on AuthMode {
  String get title {
    switch (this) {
      case AuthMode.signIn:
        return 'Sign in';
      case AuthMode.signUp:
        return 'Sign up';
    }
  }

  String get actionLabel {
    switch (this) {
      case AuthMode.signIn:
        return 'Continue';
      case AuthMode.signUp:
        return 'Create account';
    }
  }
}
