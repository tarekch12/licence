enum AuthMode { signIn, signUp }

enum AccountType { candidate, poster }

class OnboardingFlowData {
  const OnboardingFlowData({
    required this.mode,
    this.accountType,
    this.name = '',
    this.email = '',
    this.password = '',
    this.selectedCategories = const [],
    this.cvFile = '',
  });

  final AuthMode mode;
  final AccountType? accountType;
  final String name;
  final String email;
  final String password;
  final List<String> selectedCategories;
  final String cvFile;

  OnboardingFlowData copyWith({
    AuthMode? mode,
    AccountType? accountType,
    String? name,
    String? email,
    String? password,
    List<String>? selectedCategories,
    String? cvFile,
  }) {
    return OnboardingFlowData(
      mode: mode ?? this.mode,
      accountType: accountType ?? this.accountType,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      cvFile: cvFile ?? this.cvFile,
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
