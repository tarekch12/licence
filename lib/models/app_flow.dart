enum AuthMode { signIn, signUp }

enum AccountType { candidate, poster }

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
