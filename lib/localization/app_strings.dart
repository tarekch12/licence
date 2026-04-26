class AppStrings {
  const AppStrings({required this.isArabic});

  final bool isArabic;

  String get appName => 'Khadamati';
  String get appNameUpper => 'KHADAMATI';
  String get proLabel => isArabic ? 'خدماتي برو' : 'Khadamati Pro';
  String get currentLanguageName => isArabic ? 'العربية' : 'English';

  String get signInHeadline => isArabic ? 'مرحبًا بعودتك' : 'Welcome Back';
  String get signInDescription => isArabic
      ? 'سجّل الدخول للعثور على فرصتك التالية في الجزائر.'
      : 'Sign in to find your next opportunity in Algeria.';
  String get signUpDescription => isArabic
      ? 'أنشئ حسابك لتبدأ رحلتك المهنية.'
      : 'Create your account to start your journey.';
  String get emailAddress => isArabic ? 'البريد الإلكتروني' : 'Email Address';
  String get workEmail => isArabic ? 'بريد العمل الإلكتروني' : 'Work Email';
  String get password => isArabic ? 'كلمة المرور' : 'Password';
  String get confirmPassword => isArabic
      ? 'تأكيد كلمة المرور'
      : 'Confirm Password';
  String get forgotPassword => isArabic ? 'نسيت؟' : 'Forgot?';
  String get signIn => isArabic ? 'تسجيل الدخول' : 'Sign In';
  String get createAccount => isArabic ? 'إنشاء حساب' : 'Create Account';
  String get orContinueWith => isArabic ? 'أو المتابعة عبر' : 'OR CONTINUE WITH';
  String get orLabel => isArabic ? 'أو' : 'OR';
  String get continueWithGoogle => isArabic
      ? 'المتابعة باستخدام Google'
      : 'Continue with Google';
  String get noAccountPrompt => isArabic
      ? 'ليس لديك حساب؟'
      : 'Don\'t have an account?';
  String get alreadyHaveAccount => isArabic
      ? 'لديك حساب بالفعل؟'
      : 'Already have an account?';
  String get logIn => isArabic ? 'تسجيل الدخول' : 'Log in';
  String get signUpFooter => isArabic
      ? 'بإنشائك للحساب، فأنت توافق على الشروط والخصوصية'
      : 'BY SIGNING UP, YOU AGREE TO OUR TERMS & PRIVACY';

  String get enterEmailFirstForReset => isArabic
      ? 'أدخل بريدك الإلكتروني أولاً لإعادة تعيين كلمة المرور.'
      : 'Enter your email first to reset the password.';
  String get passwordResetSent => isArabic
      ? 'تم إرسال رسالة إعادة تعيين كلمة المرور.'
      : 'Password reset email sent.';
  String get enterEmailAddress => isArabic
      ? 'أدخل بريدك الإلكتروني.'
      : 'Enter your email address.';
  String get enterValidEmailAddress => isArabic
      ? 'أدخل بريدًا إلكترونيًا صحيحًا.'
      : 'Enter a valid email address.';
  String get enterPassword => isArabic
      ? 'أدخل كلمة المرور.'
      : 'Enter your password.';
  String get passwordTooShort => isArabic
      ? 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل.'
      : 'Password must be at least 6 characters.';
  String get confirmYourPassword => isArabic
      ? 'أكد كلمة المرور.'
      : 'Confirm your password.';
  String get passwordsDoNotMatch => isArabic
      ? 'كلمتا المرور غير متطابقتين.'
      : 'Passwords do not match.';
  String get resendFromNextScreen => isArabic
      ? 'يمكنك إعادة إرسال الرسالة من الشاشة التالية.'
      : 'You can resend the email from the next screen.';

  String get verifyEmail => isArabic ? 'تأكيد البريد الإلكتروني' : 'Verify Email';
  String get checkInbox => isArabic ? 'تحقق من بريدك الوارد' : 'Check your inbox';
  String verificationLinkSentTo(String? email) {
    if (email != null && email.isNotEmpty) {
      return isArabic
          ? 'أرسلنا رابط تحقق إلى $email.'
          : 'We sent a verification link to $email.';
    }
    return isArabic
        ? 'أرسلنا رابط تحقق إلى بريدك الإلكتروني.'
        : 'We sent a verification link to your email.';
  }

  String get verifiedMyEmail => isArabic
      ? 'لقد أكدت بريدي الإلكتروني'
      : 'I verified my email';
  String get resendVerificationEmail => isArabic
      ? 'إعادة إرسال رسالة التحقق'
      : 'Resend verification email';
  String get emailNotVerifiedYet => isArabic
      ? 'لم يتم تأكيد البريد الإلكتروني بعد.'
      : 'Email is not verified yet.';
  String get verificationEmailSent => isArabic
      ? 'تم إرسال رسالة التحقق.'
      : 'Verification email sent.';
  String get signOut => isArabic ? 'تسجيل الخروج' : 'Sign out';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get confirmSignOut => isArabic
      ? 'هل تريد تسجيل الخروج من حسابك؟'
      : 'Do you want to sign out of your account?';

  String get settings => isArabic ? 'الإعدادات' : 'Settings';
  String get appSettings => isArabic ? 'إعدادات التطبيق' : 'App Settings';
  String get notifications => isArabic ? 'الإشعارات' : 'Notifications';
  String get notificationsSubtitle => isArabic
      ? 'إشعارات التطبيق والبريد والرسائل'
      : 'Push, email, and SMS';
  String get publicProfile => isArabic ? 'الملف العام' : 'Public Profile';
  String get visibleToClients => isArabic
      ? 'ظاهر للعملاء'
      : 'Visible to clients';
  String get availableNow => isArabic ? 'متاح الآن' : 'Available Now';
  String get readyForInstantHire => isArabic
      ? 'جاهز للعمل فورًا'
      : 'Ready for instant hire';
  String get account => isArabic ? 'الحساب' : 'Account';
  String get privacyAndSecurity => isArabic
      ? 'الخصوصية والأمان'
      : 'Privacy and security';
  String get payments => isArabic ? 'المدفوعات' : 'Payments';
  String get language => isArabic ? 'اللغة' : 'Language';
  String get helpCenter => isArabic ? 'مركز المساعدة' : 'Help center';
  String get logout => isArabic ? 'تسجيل الخروج' : 'Logout';
  String get appVersion => isArabic
      ? 'Khadamati v2.4.1 (الجزائر)'
      : 'Khadamati v2.4.1 (Algeria)';

  String get professional => isArabic ? 'محترف' : 'Professional';
  String employerAccount(int age) => isArabic
      ? 'حساب صاحب عمل - $age سنة'
      : 'Employer Account - $age years';
  String profileSubtitle({required String label, required int age}) => isArabic
      ? '$label - $age سنة'
      : '$label - $age years';
  String get editProfile => isArabic ? 'تعديل الملف' : 'Edit Profile';
  String get fullName => isArabic ? 'الاسم الكامل' : 'Full name';
  String get yourName => isArabic ? 'اسمك' : 'Your name';
  String get location => isArabic ? 'الموقع' : 'Location';
  String get cityCountry => isArabic ? 'المدينة، البلد' : 'City, country';
  String get age => isArabic ? 'العمر' : 'Age';
  String get experience => isArabic ? 'الخبرة' : 'Experience';
  String get experienceHint => isArabic
      ? 'خبرة 8 سنوات'
      : '8 years experience';
  String get skills => isArabic ? 'المهارات' : 'Skills';
  String get skillsHint => isArabic
      ? 'تمديدات كهربائية، تكييف'
      : 'Wiring, HVAC';
  String get saveChanges => isArabic ? 'حفظ التغييرات' : 'Save changes';
  String get yearsExperienceMetric => isArabic ? 'سنوات الخبرة' : 'YEARS EXP.';
  String get jobsDoneMetric => isArabic ? 'الأعمال المنجزة' : 'JOBS DONE';
  String get skillExpertise => isArabic ? 'المهارات' : 'Skill Expertise';
  String get editSkills => isArabic ? 'تعديل المهارات' : 'Edit Skills';

  String translateAuthMessage(String message) {
    if (!isArabic) {
      return message;
    }

    switch (message) {
      case 'Google sign-in was canceled.':
        return 'تم إلغاء تسجيل الدخول عبر Google.';
      case 'Google sign-in is misconfigured for this app.':
        return 'إعداد Google غير صحيح لهذا التطبيق.';
      case 'Google sign-in provider configuration is missing.':
        return 'إعداد مزود Google غير موجود.';
      case 'Google sign-in UI is unavailable.':
        return 'واجهة تسجيل الدخول عبر Google غير متاحة.';
      case 'Google sign-in failed.':
        return 'فشل تسجيل الدخول عبر Google.';
      case 'Google Sign-In is not configured on Android. Add a Web OAuth client in Firebase and download a new google-services.json, or pass GOOGLE_SERVER_CLIENT_ID.':
        return 'تسجيل الدخول عبر Google غير مضبوط على Android. أضف Web OAuth client في Firebase ثم نزّل google-services.json جديدًا أو مرر GOOGLE_SERVER_CLIENT_ID.';
      case 'Something went wrong. Please try again.':
        return 'حدث خطأ ما. حاول مرة أخرى.';
      case 'Please enter a valid email address.':
        return 'أدخل بريدًا إلكترونيًا صحيحًا.';
      case 'This account has been disabled.':
        return 'تم تعطيل هذا الحساب.';
      case 'Incorrect email or password.':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحين.';
      case 'This email is already registered.':
        return 'هذا البريد الإلكتروني مسجل بالفعل.';
      case 'Use a stronger password.':
        return 'استخدم كلمة مرور أقوى.';
      case 'Too many attempts. Please try again later.':
        return 'محاولات كثيرة جدًا. حاول لاحقًا.';
      case 'Network error. Check your connection and try again.':
        return 'خطأ في الشبكة. تحقق من الاتصال ثم حاول مرة أخرى.';
      case 'Email/password sign-up is disabled in Firebase Authentication.':
        return 'تم تعطيل التسجيل بالبريد الإلكتروني وكلمة المرور في Firebase Authentication.';
      case 'Firebase returned an internal error. Check your Firebase setup and try again.':
        return 'أعاد Firebase خطأ داخليًا. تحقق من الإعدادات ثم حاول مرة أخرى.';
      case 'Unknown authentication error.':
        return 'خطأ غير معروف في المصادقة.';
      default:
        return message;
    }
  }
}
