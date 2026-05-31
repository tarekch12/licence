enum AuthMode { signIn, signUp }

enum AccountType { candidate, poster }

class OnboardingFlowData {
  const OnboardingFlowData({
    required this.mode,
    this.accountType,
    this.avatarUrl = '',
    this.name = '',
    this.age = '',
    this.phone = '',
    this.email = '',
    this.location = '',
    this.password = '',
    this.selectedCategories = const [],
    this.cvFile = '',
  });

  final AuthMode mode;
  final AccountType? accountType;
  final String avatarUrl;
  final String name;
  final String age;
  final String phone;
  final String email;
  final String location;
  final String password;
  final List<String> selectedCategories;
  final String cvFile;

  OnboardingFlowData copyWith({
    AuthMode? mode,
    AccountType? accountType,
    String? avatarUrl,
    String? name,
    String? age,
    String? phone,
    String? email,
    String? location,
    String? password,
    List<String>? selectedCategories,
    String? cvFile,
  }) {
    return OnboardingFlowData(
      mode: mode ?? this.mode,
      accountType: accountType ?? this.accountType,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      name: name ?? this.name,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      location: location ?? this.location,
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
