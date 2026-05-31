import 'dart:ui';

enum AppLanguage { english, arabic }

extension AppLanguageX on AppLanguage {
  bool get isArabic => this == AppLanguage.arabic;

  Locale get locale => Locale(isArabic ? 'ar' : 'en');

  String get code => isArabic ? 'AR' : 'EN';

  String get nativeLabel => isArabic ? 'العربية' : 'English';
}

class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isArabic => language.isArabic;

  String get appName => 'Khadamati';
  String get khadamatiPro => isArabic ? 'خدماتي برو' : 'Khadamati Pro';
  String get signIn => isArabic ? 'تسجيل الدخول' : 'Sign In';
  String get welcomeBack => isArabic ? 'مرحبًا بعودتك' : 'Welcome Back';
  String get signInDescription => isArabic
      ? 'سجّل الدخول للعثور على فرصتك القادمة في الجزائر.'
      : 'Sign in to find your next opportunity in Algeria.';
  String get emailAddress => isArabic ? 'البريد الإلكتروني' : 'Email Address';
  String get workEmail => isArabic ? 'بريد العمل' : 'Work Email';
  String get password => isArabic ? 'كلمة المرور' : 'Password';
  String get confirmPassword =>
      isArabic ? 'تأكيد كلمة المرور' : 'Confirm Password';
  String get forgot => isArabic ? 'نسيت؟' : 'Forgot?';
  String get orContinueWith =>
      isArabic ? 'أو المتابعة بواسطة' : 'OR CONTINUE WITH';
  String get orOnly => isArabic ? 'أو' : 'OR';
  String get continueWithGoogle =>
      isArabic ? 'المتابعة باستخدام Google' : 'Continue with Google';
  String get dontHaveAccount =>
      isArabic ? 'ليس لديك حساب؟' : 'Don\'t have an account?';
  String get createAccount =>
      isArabic ? 'إنشاء حساب' : 'Create Account';
  String get alreadyHaveAccount =>
      isArabic ? 'لديك حساب بالفعل؟' : 'Already have an account?';
  String get logIn => isArabic ? 'تسجيل الدخول' : 'Log in';
  String get createAccountDescription => isArabic
      ? 'أنشئ حسابك لبدء رحلتك.'
      : 'Create your account to start your journey.';
  String get termsPrivacy => isArabic
      ? 'بالتسجيل، أنت توافق على الشروط والخصوصية'
      : 'BY SIGNING UP, YOU AGREE TO OUR TERMS & PRIVACY';
  String get enterEmailFirstToResetPassword => isArabic
      ? 'أدخل بريدك الإلكتروني أولاً لإعادة تعيين كلمة المرور.'
      : 'Enter your email first to reset the password.';
  String get passwordResetEmailSent => isArabic
      ? 'تم إرسال رسالة إعادة تعيين كلمة المرور.'
      : 'Password reset email sent.';
  String get enterYourEmailAddress => isArabic
      ? 'أدخل بريدك الإلكتروني.'
      : 'Enter your email address.';
  String get enterValidEmailAddress => isArabic
      ? 'أدخل بريدًا إلكترونيًا صالحًا.'
      : 'Enter a valid email address.';
  String get enterYourPassword =>
      isArabic ? 'أدخل كلمة المرور.' : 'Enter your password.';
  String get passwordMinChars => isArabic
      ? 'يجب أن تكون كلمة المرور 6 أحرف على الأقل.'
      : 'Password must be at least 6 characters.';
  String get confirmYourPassword => isArabic
      ? 'أكّد كلمة المرور.'
      : 'Confirm your password.';
  String get passwordsDoNotMatch =>
      isArabic ? 'كلمتا المرور غير متطابقتين.' : 'Passwords do not match.';
  String get verifyEmail => isArabic ? 'تأكيد البريد الإلكتروني' : 'Verify Email';
  String get checkYourInbox =>
      isArabic ? 'تحقق من بريدك الوارد' : 'Check your inbox';
  String sentVerificationTo(String email) => isArabic
      ? 'أرسلنا رابط التحقق إلى $email.'
      : 'We sent a verification link to $email.';
  String get sentVerificationGeneric => isArabic
      ? 'أرسلنا رابط التحقق إلى بريدك الإلكتروني.'
      : 'We sent a verification link to your email.';
  String get emailNotVerifiedYet =>
      isArabic ? 'لم يتم تأكيد البريد الإلكتروني بعد.' : 'Email is not verified yet.';
  String get verificationEmailSent =>
      isArabic ? 'تم إرسال رسالة التحقق.' : 'Verification email sent.';
  String get iVerifiedMyEmail => isArabic
      ? 'لقد أكدت بريدي الإلكتروني'
      : 'I verified my email';
  String get resendVerificationEmail => isArabic
      ? 'إعادة إرسال رسالة التحقق'
      : 'Resend verification email';
  String get signOut => isArabic ? 'تسجيل الخروج' : 'Sign out';
  String get cancel => isArabic ? 'إلغاء' : 'Cancel';
  String get settings => isArabic ? 'الإعدادات' : 'Settings';
  String get appSettings => isArabic ? 'إعدادات التطبيق' : 'App Settings';
  String get notifications => isArabic ? 'الإشعارات' : 'Notifications';
  String get pushEmailSms => isArabic
      ? 'إشعارات التطبيق والبريد والرسائل'
      : 'Push, email, and SMS';
  String get publicProfile =>
      isArabic ? 'الملف العام' : 'Public Profile';
  String get visibleToClients =>
      isArabic ? 'مرئي للعملاء' : 'Visible to clients';
  String get availableNow =>
      isArabic ? 'متاح الآن' : 'Available Now';
  String get readyForInstantHire => isArabic
      ? 'جاهز للتوظيف الفوري'
      : 'Ready for instant hire';
  String get account => isArabic ? 'الحساب' : 'Account';
  String get privacyAndSecurity => isArabic
      ? 'الخصوصية والأمان'
      : 'Privacy and security';
  String get payments => isArabic ? 'المدفوعات' : 'Payments';
  String get languageLabel => isArabic ? 'اللغة' : 'Language';
  String get helpCenter => isArabic ? 'مركز المساعدة' : 'Help center';
  String get logout => isArabic ? 'تسجيل الخروج' : 'Logout';
  String get versionLabel => isArabic
      ? 'خدماتي v2.4.1 (الجزائر)'
      : 'Khadamati v2.4.1 (Algeria)';
  String get profileSubtitleFallback =>
      isArabic ? 'محترف' : 'Professional';
  String employerAccountAge(int age) => isArabic
      ? 'حساب صاحب عمل - $age سنة'
      : 'Employer Account - $age years';
  String roleAge(String role, int age) => isArabic
      ? '$role - $age سنة'
      : '$role - $age years';
  String get editProfile => isArabic ? 'تعديل الملف' : 'Edit Profile';
  String get editSkills => isArabic ? 'تعديل المهارات' : 'Edit Skills';
  String get fullName => isArabic ? 'الاسم الكامل' : 'Full name';
  String get yourName => isArabic ? 'اسمك' : 'Your name';
  String get location => isArabic ? 'الموقع' : 'Location';
  String get cityCountry => isArabic ? 'المدينة، البلد' : 'City, country';
  String get age => isArabic ? 'العمر' : 'Age';
  String get experience => isArabic ? 'الخبرة' : 'Experience';
  String get skills => isArabic ? 'المهارات' : 'Skills';
  String get saveChanges => isArabic ? 'حفظ التغييرات' : 'Save changes';
  String get yearsExperience =>
      isArabic ? 'سنوات الخبرة' : 'YEARS EXP.';
  String get jobsDone => isArabic ? 'الأعمال المنجزة' : 'JOBS DONE';
  String get skillExpertise =>
      isArabic ? 'الخبرات والمهارات' : 'Skill Expertise';
  String get doYouWantToSignOut => isArabic
      ? 'هل تريد تسجيل الخروج من حسابك؟'
      : 'Do you want to sign out of your account?';
  String get english => isArabic ? 'الإنجليزية' : 'English';
  String get arabic => isArabic ? 'العربية' : 'Arabic';
  String languageValue(AppLanguage value) =>
      value.isArabic ? arabic : english;
}
