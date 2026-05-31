class AppStrings {
  const AppStrings({required this.isArabic});

  final bool isArabic;

  String _text(String english, String arabic) {
    return isArabic ? arabic : english;
  }

  String get appName => 'Khadamati';
  String get appNameUpper => 'KHADAMATI';
  String get proLabel => _text('Khadamati Pro', 'خدماتي برو');
  String get currentLanguageName => _text('English', 'العربية');
  String get currentLanguageCodeLabel => _text('EN', 'AR');

  String get signInHeadline => _text('Welcome Back', 'مرحبا بعودتك');
  String get signInDescription => _text(
    'Sign in to find your next opportunity in Algeria.',
    'سجل الدخول للعثور على فرصتك التالية في الجزائر.',
  );
  String get signUpDescription => _text(
    'Create your account to start your journey.',
    'أنشئ حسابك لتبدأ رحلتك.',
  );
  String get emailAddress => _text('Email Address', 'البريد الإلكتروني');
  String get workEmail => _text('Work Email', 'بريد العمل الإلكتروني');
  String get password => _text('Password', 'كلمة المرور');
  String get confirmPassword => _text('Confirm Password', 'تأكيد كلمة المرور');
  String get forgotPassword => _text('Forgot?', 'نسيت؟');
  String get signIn => _text('Sign In', 'تسجيل الدخول');
  String get createAccount => _text('Create Account', 'إنشاء حساب');
  String get orContinueWith => _text('OR CONTINUE WITH', 'أو المتابعة عبر');
  String get orLabel => _text('OR', 'أو');
  String get continueWithGoogle =>
      _text('Continue with Google', 'المتابعة باستخدام Google');
  String get noAccountPrompt =>
      _text('Don\'t have an account?', 'ليس لديك حساب؟');
  String get alreadyHaveAccount =>
      _text('Already have an account?', 'لديك حساب بالفعل؟');
  String get logIn => _text('Log in', 'تسجيل الدخول');
  String get signUpFooter => _text(
    'BY SIGNING UP, YOU AGREE TO OUR TERMS & PRIVACY',
    'بإنشائك للحساب، فأنت توافق على الشروط والخصوصية',
  );
  String get authEmailHint => _text('name@example.com', 'name@example.com');
  String get authWorkEmailHint => _text('name@company.com', 'name@company.com');
  String get hiddenPasswordHint => '........';

  String get enterEmailFirstForReset => _text(
    'Enter your email first to reset the password.',
    'أدخل بريدك الإلكتروني أولا لإعادة تعيين كلمة المرور.',
  );
  String get passwordResetSent => _text(
    'Password reset email sent.',
    'تم إرسال رسالة إعادة تعيين كلمة المرور.',
  );
  String get enterEmailAddress =>
      _text('Enter your email address.', 'أدخل بريدك الإلكتروني.');
  String get enterValidEmailAddress =>
      _text('Enter a valid email address.', 'أدخل بريدا إلكترونيا صحيحا.');
  String get enterPassword =>
      _text('Enter your password.', 'أدخل كلمة المرور.');
  String get passwordTooShort => _text(
    'Password must be at least 6 characters.',
    'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل.',
  );
  String get confirmYourPassword =>
      _text('Confirm your password.', 'أكد كلمة المرور.');
  String get passwordsDoNotMatch =>
      _text('Passwords do not match.', 'كلمتا المرور غير متطابقتين.');
  String get resendFromNextScreen => _text(
    'You can resend the email from the next screen.',
    'يمكنك إعادة إرسال الرسالة من الشاشة التالية.',
  );

  String get verifyEmail => _text('Verify Email', 'تأكيد البريد الإلكتروني');
  String get checkInbox => _text('Check your inbox', 'تحقق من بريدك الوارد');
  String verificationLinkSentTo(String? email) {
    if (email != null && email.isNotEmpty) {
      return _text(
        'We sent a verification link to $email.',
        'أرسلنا رابط تحقق إلى $email.',
      );
    }
    return _text(
      'We sent a verification link to your email.',
      'أرسلنا رابط تحقق إلى بريدك الإلكتروني.',
    );
  }

  String get verifiedMyEmail =>
      _text('I verified my email', 'لقد أكدت بريدي الإلكتروني');
  String get resendVerificationEmail =>
      _text('Resend verification email', 'إعادة إرسال رسالة التحقق');
  String get emailNotVerifiedYet => _text(
    'Email is not verified yet.',
    'لم يتم تأكيد البريد الإلكتروني بعد.',
  );
  String get verificationEmailSent =>
      _text('Verification email sent.', 'تم إرسال رسالة التحقق.');

  String get signOut => _text('Sign out', 'تسجيل الخروج');
  String get cancel => _text('Cancel', 'إلغاء');
  String get confirmSignOut => _text(
    'Do you want to sign out of your account?',
    'هل تريد تسجيل الخروج من حسابك؟',
  );

  String get settings => _text('Settings', 'الإعدادات');
  String get appSettings => _text('App Settings', 'إعدادات التطبيق');
  String get notifications => _text('Notifications', 'الإشعارات');
  String get notificationsSubtitle =>
      _text('Push, email, and SMS', 'إشعارات التطبيق والبريد والرسائل');
  String get publicProfile => _text('Public Profile', 'الملف العام');
  String get visibleToClients => _text('Visible to clients', 'ظاهر للعملاء');
  String get availableNow => _text('Available Now', 'متاح الآن');
  String get readyForInstantHire =>
      _text('Ready for instant hire', 'جاهز للعمل فورا');
  String get darkMode => _text('Dark mode', 'الوضع الداكن');
  String get darkModeSubtitle =>
      _text('Use a darker appearance', 'استخدم مظهرا داكنا');
  String get account => _text('Account', 'الحساب');
  String get privacyAndSecurity =>
      _text('Privacy and security', 'الخصوصية والأمان');
  String get payments => _text('Payments', 'المدفوعات');
  String get language => _text('Language', 'اللغة');
  String get helpCenter => _text('Help center', 'مركز المساعدة');
  String get logout => _text('Logout', 'تسجيل الخروج');
  String get appVersion =>
      _text('Khadamati v2.4.1 (Algeria)', 'Khadamati v2.4.1 (الجزائر)');

  String get professional => _text('Professional', 'محترف');
  String employerAccount(int age) =>
      _text('Employer Account - $age years', 'حساب صاحب عمل - $age سنة');
  String profileSubtitle({required String label, required int age}) =>
      _text('$label - $age years', '$label - $age سنة');
  String get editProfile => _text('Edit Profile', 'تعديل الملف');
  String get fullName => _text('Full name', 'الاسم الكامل');
  String get yourName => _text('Your name', 'اسمك');
  String get location => _text('Location', 'الموقع');
  String yearsOld(int age) => _text('$age years', '$age سنة');
  String get openInMaps => _text('Open in Maps', 'فتح في الخرائط');
  String get unableOpenMapsNow =>
      _text('Unable to open Maps right now.', 'تعذر فتح الخرائط الآن.');
  String get googleMapsApiKeyRequired => _text(
    'Add GOOGLE_MAPS_API_KEY to enable real place suggestions.',
    'أضف GOOGLE_MAPS_API_KEY لتفعيل اقتراحات الأماكن الحقيقية.',
  );
  String get typeLocationToSeeSuggestions => _text(
    'Type to see real place suggestions.',
    'اكتب لرؤية اقتراحات أماكن حقيقية.',
  );
  String get tapSuggestionToFillLocation => _text(
    'Tap a suggestion to fill the location field.',
    'اضغط على اقتراح لملء حقل الموقع.',
  );
  String get openMapsExternallyHint => _text(
    'You can type a place or pick one directly from the map.',
    'يمكنك كتابة المكان أو اختياره مباشرة من الخريطة.',
  );
  String get suggestedPlaces => _text('Suggested places', 'الأماكن المقترحة');
  String get pickLocationOnMap =>
      _text('Pick location on map', 'اختر الموقع من الخريطة');
  String get tapMapToChooseLocation => _text(
    'Tap on the map to choose a place.',
    'اضغط على الخريطة لاختيار مكان.',
  );
  String get selectedPlace => _text('Selected place', 'المكان المحدد');
  String get noPlaceSelectedYet =>
      _text('No place selected yet.', 'لم يتم تحديد مكان بعد.');
  String get useSelectedPlace =>
      _text('Use selected place', 'استخدام المكان المحدد');
  String get locatingPlace =>
      _text('Locating place...', 'جارٍ تحديد المكان...');
  String get useSelectedPin =>
      _text('Use selected pin', 'استخدام الموقع المحدد');
  String get selectedPinReady => _text(
    'Pin selected. You can use it now.',
    'تم تحديد الموقع. يمكنك استخدامه الآن.',
  );
  String get cityCountry => _text('City, Country', 'المدينة، البلد');
  String get age => _text('Age', 'العمر');
  String get experience => _text('Experience', 'الخبرة');
  String get experienceHint => _text('8 years experience', '8 سنوات خبرة');
  String get skills => _text('Skills', 'المهارات');
  String get skillsHint => _text('Wiring, HVAC', 'تمديدات، تكييف');
  String get saveChanges => _text('Save changes', 'حفظ التغييرات');
  String get viewProfile => _text('View profile', 'عرض الملف');
  String get save => _text('Save', 'حفظ');
  String get yearsExperienceMetric => _text('YEARS EXP.', 'سنوات الخبرة');
  String get ratingMetric => _text('RATING', 'التقييم');
  String get jobsDoneMetric => _text('JOBS DONE', 'الأعمال المنجزة');
  String get skillExpertise => _text('Skill Expertise', 'المهارات');
  String get editSkills => _text('Edit Skills', 'تعديل المهارات');
  String ageLocationLine(int age, String location) =>
      _text('$age yrs - $location', '$age سنة - $location');
  String get completedJobsLabel => _text('Completed jobs', 'الأعمال المنجزة');
  String get applicationStatus => _text('Application status', 'حالة الطلب');
  String completedJobsValue(int count) => _text(
    '$count completed jobs',
    '$count أعمال منجزة',
  );
  String ratingSummary(double rating, int count) =>
      '${rating.toStringAsFixed(1)} ($count)';
  String applicationStatusLine(String status) =>
      _text('Application status: $status', 'حالة الطلب: $status');

  String get homeTagline => _text(
    'Discover and manage service opportunities',
    'اكتشف فرص الخدمات وتابعها',
  );
  String get searchJobsServices =>
      _text('Search jobs, services...', 'ابحث عن وظائف وخدمات...');
  String get filters => _text('Filters', 'الفلاتر');
  String get filterWhat => _text('Filter what', 'ماذا تريد تصفيته');
  String get showPosts => _text('Posts', 'المنشورات');
  String get showWorkers => _text('Worker accounts', 'حسابات العمال');
  String get skill => _text('Skill', 'المهارة');
  String get sort => _text('Sort', 'الترتيب');
  String get apply => _text('Apply', 'تطبيق');
  String get accept => _text('Accept', 'قبول');
  String get endWork => _text('End Work', 'إنهاء العمل');
  String get completedStatus => _text('Completed', 'مكتمل');
  String get acceptedStatus => _text('Accepted', 'مقبول');
  String get pendingStatus => _text('Pending', 'قيد الانتظار');
  String get recommendWorker =>
      _text('Recommend this worker?', 'هل توصي بهذا العامل؟');
  String get recommendWorkerSubtitle => _text(
    'Choose whether to recommend the worker when marking the job completed.',
    'اختر ما إذا كنت توصي بالعامل عند إنهاء الوظيفة.',
  );
  String get recommend => _text('Recommend', 'أوصي');
  String get doNotRecommend => _text('Do not recommend', 'لا أوصي');
  String get applicationAccepted =>
      _text('Applicant accepted.', 'تم قبول المتقدم.');
  String get applicationCompleted =>
      _text('Work completed.', 'تم إنهاء العمل.');
  String get reset => _text('Reset', 'إعادة ضبط');
  String get latestOpportunities => _text('Latest Opportunities', 'أحدث الفرص');
  String get demandsTab => _text('Applications', 'الطلبات');
  String get applicantsTitle => _text('Applicants', 'المتقدمون');
  String applicantsCount(int count) =>
      _text('$count applicant${count == 1 ? '' : 's'}', '$count متقدم');
  String get noApplicationsForPostYet => _text(
    'No applications for this post yet.',
    'No applications for this post yet.',
  );
  String sortBy(String mode) => _text(
    'Sort by: ${translateCanonicalValue(mode)}',
    'ترتيب حسب: ${translateCanonicalValue(mode)}',
  );
  String get all => _text('All', 'الكل');
  String get newest => _text('Newest', 'الأحدث');
  String get budget => _text('Budget', 'الميزانية');

  String get messages => _text('Messages', 'الرسائل');
  String get searchConversations =>
      _text('Search conversations...', 'ابحث في المحادثات...');
  String get noMessagesYet => _text('No messages yet.', 'لا توجد رسائل بعد.');
  String get messageHint => _text('Message...', 'اكتب رسالة...');
  String get sendMessage => _text('Send message', 'إرسال رسالة');

  String get notificationsTitle => _text('Notifications', 'الإشعارات');
  String get noNotificationsYet =>
      _text('No notifications yet.', 'لا توجد إشعارات بعد.');
  String get unableLoadApplicationsNow => _text(
    'Unable to load applications right now.',
    'تعذر تحميل الطلبات الآن.',
  );

  String get postAJob => _text('Post a Job', 'نشر وظيفة');
  String get editPost => _text('Edit post', 'تعديل المنشور');
  String get deletePost => _text('Delete post', 'حذف المنشور');
  String get updatePost => _text('Update post', 'تحديث المنشور');
  String get confirmDeletePost => _text(
    'Delete this job post? This cannot be undone.',
    'هل تريد حذف منشور الوظيفة؟ لا يمكن التراجع عن هذا الإجراء.',
  );
  String get postUpdated => _text('Post updated.', 'تم تحديث المنشور.');
  String get postDeleted => _text('Post deleted.', 'تم حذف المنشور.');
  String get unableUpdatePost => _text(
    'Unable to update this post right now.',
    'تعذر تحديث هذا المنشور الآن.',
  );
  String get unableDeletePost => _text(
    'Unable to delete this post right now.',
    'تعذر حذف هذا المنشور الآن.',
  );
  String get jobTitle => _text('Job Title', 'عنوان الوظيفة');
  String get jobDescription => _text('Job Description', 'وصف الوظيفة');
  String get requiredSkills => _text('Required Skills', 'المهارات المطلوبة');
  String get salaryRangeDa => _text('Salary Range (DA)', 'الراتب (دج)');
  String get jobVisualsOptional =>
      _text('Job Visuals (Optional)', 'صور الوظيفة (اختياري)');
  String get jobTitleHint =>
      _text('e.g. Senior Mason or Electrician', 'مثلا: بنّاء أو كهربائي محترف');
  String get jobDescriptionHint => _text(
    'Describe the responsibilities and requirements...',
    'صف المسؤوليات والمتطلبات...',
  );
  String get requiredSkillsHint =>
      _text('e.g. Plumbing, Fast Typing', 'مثلا: سباكة، سرعة في الكتابة');
  String get salaryRangeHint =>
      _text('e.g. 40,000 - 60,000', 'مثلا: 40,000 - 60,000');
  String get chooseCategory => _text('Choose a category', 'اختر فئة');
  String get publishJobPost => _text('Publish Job Post', 'نشر الوظيفة');
  String get savingToFirebase =>
      _text('Saving to Firebase...', 'جار الحفظ في Firebase...');
  String get employerTermsPrefix =>
      _text('By posting, you agree to our ', 'بنشر الوظيفة فإنك توافق على ');
  String get employerTermsLink =>
      _text('Employer Terms of Service.', 'شروط خدمة أصحاب العمل.');
  String get employerTipTitle => _text('Employer Tip', 'نصيحة لصاحب العمل');
  String get employerTipBody => _text(
    'Posts with detailed descriptions and images get more qualified applicants.',
    'الوظائف التي تحتوي على وصف مفصل وصور تحصل على مرشحين أكثر جودة.',
  );
  String get clickToUploadImages =>
      _text('Click to upload images', 'اضغط لرفع الصور');
  String get addMoreImages => _text('Add more images', 'أضف المزيد من الصور');
  String get openFilesUploadImages =>
      _text('Open your files and upload images', 'افتح الملفات وارفع الصور');
  String imageCountUploaded(int count) => _text(
    '$count image${count == 1 ? '' : 's'} uploaded',
    'تم رفع $count صورة',
  );
  String get uploadingImages =>
      _text('Uploading images...', 'جار رفع الصور...');

  String get comments => _text('Comments', 'التعليقات');
  String get comment => _text('Comment', 'تعليق');
  String get writeMessage => _text('Write a message...', 'اكتب رسالة...');
  String get postComment => _text('Post comment', 'نشر التعليق');
  String get category => _text('Category', 'الفئة');
  String get service => _text('Service', 'خدمة');
  String get negotiable => _text('Negotiable', 'قابل للتفاوض');
  String get applyNow => _text('Apply Now', 'قدّم الآن');
  String get savePost => _text('Save post', 'حفظ المنشور');
  String get saved => _text('Saved', 'محفوظ');
  String get interested => _text('Interested', 'مهتم');
  String get markInterested => _text('Mark interested', 'تحديد كمهتم');
  String get urgent => _text('Urgent', 'عاجل');
  String get newBadge => _text('New', 'جديد');

  String get createAccountTitle => _text('Create Account', 'إنشاء حساب');
  String get chooseTypeTitle => _text('Choose Type', 'اختر النوع');
  String get step1Of3 => _text('Step 1 of 3', 'الخطوة 1 من 3');
  String get step1Of2 => _text('Step 1 of 2', 'الخطوة 1 من 2');
  String get step2Of3 => _text('Step 2 of 3', 'الخطوة 2 من 3');
  String get selectYourRole => _text('Select your role', 'اختر دورك');
  String get continueToProfile =>
      _text('Continue to profile', 'المتابعة إلى الملف');
  String get continueLabel => _text('Continue', 'متابعة');
  String get pickAccountType => _text('Pick account type.', 'اختر نوع الحساب.');
  String get chooseWorkerOrEmployer =>
      _text('Choose worker or employer.', 'اختر عامل أو صاحب عمل.');
  String get worker => _text('Worker', 'عامل');
  String get employer => _text('Employer', 'صاحب عمل');
  String get workerProfile => _text('Worker profile', 'ملف العامل');
  String get workerAccounts => _text('Worker accounts', 'حسابات العمال');
  String get showcaseSkillsCertificates =>
      _text('Showcase your skills and certificates.', 'اعرض مهاراتك وشهاداتك.');
  String get clientReviews => _text('Client reviews', 'آراء العملاء');
  String get buildTrustVerifiedRatings => _text(
    'Build trust through verified ratings.',
    'ابن الثقة عبر التقييمات الموثقة.',
  );
  String get savedJobs => _text('Saved jobs', 'الوظائف المحفوظة');
  String get trackInterestedOpportunities => _text(
    'Track opportunities you are interested in.',
    'تابع الفرص التي تهمك.',
  );
  String get companyProfile => _text('Company profile', 'ملف الشركة');
  String get presentBrandHiringIdentity => _text(
    'Present your brand and hiring identity.',
    'اعرض هوية شركتك وطريقة التوظيف.',
  );
  String get candidatePipeline => _text('Candidate pipeline', 'مسار المرشحين');
  String get reviewWorkersManageConversations => _text(
    'Review workers and manage conversations.',
    'راجع العمال وأدر المحادثات.',
  );
  String get activePosts => _text('Active posts', 'الإعلانات النشطة');
  String get publishRolesTrackHiringActivity => _text(
    'Publish roles and track hiring activity.',
    'انشر الفرص وتابع نشاط التوظيف.',
  );

  String get completeProfile => _text('Complete Profile', 'أكمل الملف');
  String get addYourInformation =>
      _text('Add your information', 'أضف معلوماتك');
  String get fillBasicDetails => _text(
    'Fill in your basic details before uploading your CV.',
    'أدخل معلوماتك الأساسية قبل رفع السيرة الذاتية.',
  );
  String get contact => _text('Contact', 'وسيلة الاتصال');
  String get place => _text('Place', 'المكان');
  String get continueToCv => _text('Continue to CV', 'المتابعة إلى السيرة');
  String get enterYourFullName =>
      _text('Enter your full name', 'أدخل اسمك الكامل');
  String get enterYourAgeExample => _text('25', '25');
  String get contactExample => _text('+213 555 00 00 00', '+213 555 00 00 00');
  String get placeExample => cityCountry;

  String get setupProfile => _text('Setup Profile', 'إعداد الملف');
  String get employerProfileTitle =>
      _text('Employer Profile', 'ملف صاحب العمل');
  String get addEmployerInformation =>
      _text('Add employer information', 'أضف معلومات صاحب العمل');
  String get updateEmployerInformation =>
      _text('Update employer information', 'تحديث معلومات صاحب العمل');
  String get tellUsAboutCompany => _text(
    'Tell us a bit about your company to get started.',
    'أخبرنا قليلا عن شركتك للبدء.',
  );
  String get employerName => _text('Employer name', 'اسم صاحب العمل');
  String get contactEmail => _text('Contact email', 'بريد التواصل');
  String get companyName => _text('Company name', 'اسم الشركة');
  String get legalEntityName =>
      _text('Legal entity name', 'اسم الكيان القانوني');
  String get domain => _text('Domain', 'المجال');
  String get selectIndustry => _text('Select industry', 'اختر المجال');
  String get updateLater => _text(
    'You can update these details later.',
    'يمكنك تحديث هذه المعلومات لاحقا.',
  );
  String get profilePicture => _text('Profile picture', 'الصورة الشخصية');
  String get chooseImage => _text('Choose image', 'اختر صورة');
  String get uploading => _text('Uploading...', 'جار الرفع...');
  String get openFilesUploadProfilePhoto => _text(
    'Open your files and upload a profile photo.',
    'افتح الملفات وارفع صورة شخصية.',
  );
  String get imageUploadedToStorage => _text(
    'Image uploaded to Firebase Storage.',
    'تم رفع الصورة إلى Firebase Storage.',
  );

  String get selectCategories => _text('Select Categories', 'اختر الفئات');
  String get chooseUpToFiveServices => _text(
    'Choose up to 5 services you want to be matched with',
    'اختر حتى 5 خدمات تريد أن تتم مطابقتك معها',
  );
  String selectedCountLabel(int selected, int max) =>
      _text('$selected / $max selected', '$selected / $max محدد');
  String get selectUpToFiveOnly => _text(
    'You can select up to 5 categories only',
    'يمكنك اختيار 5 فئات كحد أقصى',
  );

  String get workerCv => _text('Worker CV', 'سيرة العامل');
  String get addCvOptional =>
      _text('Add your CV (optional)', 'أضف سيرتك الذاتية (اختياري)');
  String get manageCv => _text('Manage CV', 'إدارة السيرة الذاتية');
  String get uploadPdf => _text('Upload PDF', 'رفع PDF');
  String get uploadCv => _text('Upload CV', 'رفع السيرة الذاتية');
  String get replaceCv => _text('Replace CV', 'استبدال السيرة الذاتية');
  String get deleteCv => _text('Delete CV', 'حذف السيرة الذاتية');
  String get pdfFileName => _text('PDF file name', 'اسم ملف PDF');
  String get validPdfRequired =>
      _text('Please enter a valid PDF file', 'يرجى إدخال ملف PDF صالح');
  String get tapToUploadPdf => _text('Tap to upload PDF', 'اضغط لرفع PDF');
  String get saveCvAndContinue =>
      _text('Save CV and continue', 'حفظ السيرة والمتابعة');
  String get noCvUploadedYet =>
      _text('No CV uploaded yet.', 'لم يتم رفع سيرة ذاتية بعد.');
  String get cvUploadedToStorage => _text(
    'CV uploaded to Firebase Storage.',
    'تم رفع السيرة الذاتية إلى Firebase Storage.',
  );
  String get skip => _text('Skip', 'تخطي');

  String get homeNav => _text('Home', 'الرئيسية');
  String get messagesNav => _text('Messages', 'الرسائل');
  String get addNav => _text('Add', 'إضافة');
  String get profileNav => _text('Profile', 'الملف');

  String get employerProfileSubtitle =>
      _text('Employer profile', 'ملف صاحب العمل');
  String get workerProfileSubtitle => _text('Worker profile', 'ملف العامل');
  String get posts => _text('Posts', 'المنشورات');
  String get noWorkersToShowYet =>
      _text('No worker accounts to show yet.', 'لا توجد حسابات عمال لعرضها بعد.');
  String get work => _text('Work', 'الأعمال');
  String get reviews => _text('Reviews', 'التقييمات');
  String get noPostsToShowYet =>
      _text('No posts to show yet.', 'لا توجد منشورات لعرضها بعد.');

  String get commentSampleQuestion => _text(
    'Is transport provided for this job?',
    'هل النقل متوفر لهذه الوظيفة؟',
  );
  String get commentSampleAvailability => _text(
    'Available this weekend if still open.',
    'متاح هذا الأسبوع إذا كانت الفرصة ما تزال مفتوحة.',
  );
  String get rateRecentWork => _text('Rate recent work', 'قيّم العمل الأخير');
  String get optionalComment => _text('Optional comment', 'تعليق اختياري');
  String get submitRating => _text('Submit rating', 'إرسال التقييم');

  String get sessionExpired => _text(
    'Your session has expired. Please sign in again.',
    'انتهت جلستك. يرجى تسجيل الدخول من جديد.',
  );
  String get unableLoadOffers => _text(
    'Unable to load job offers right now.',
    'تعذر تحميل عروض العمل الآن.',
  );
  String get unablePublishPost => _text(
    'Unable to publish the job post right now.',
    'تعذر نشر عرض العمل الآن.',
  );
  String get unableOpenConversation => _text(
    'Unable to open this conversation right now.',
    'تعذر فتح هذه المحادثة الآن.',
  );
  String get unableLogoutNow =>
      _text('Unable to log out right now.', 'تعذر تسجيل الخروج الآن.');
  String get unableUploadImagesNow =>
      _text('Unable to upload images right now.', 'تعذر رفع الصور الآن.');
  String get unableUploadProfilePictureNow => _text(
    'Unable to upload the profile picture right now.',
    'تعذر رفع الصورة الشخصية الآن.',
  );
  String get unableUploadCvNow => _text(
    'Unable to upload the CV right now.',
    'تعذر رفع السيرة الذاتية الآن.',
  );
  String get unableSaveProfileNow =>
      _text('Unable to save your profile right now.', 'تعذر حفظ ملفك الآن.');
  String get unableSaveEmployerInfoNow => _text(
    'Unable to save employer information right now.',
    'تعذر حفظ معلومات صاحب العمل الآن.',
  );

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
        return 'تسجيل الدخول عبر Google غير مضبوط على Android. أضف Web OAuth client في Firebase ثم نزّل google-services.json جديدا أو مرر GOOGLE_SERVER_CLIENT_ID.';
      case 'Something went wrong. Please try again.':
        return 'حدث خطأ ما. حاول مرة أخرى.';
      case 'Please enter a valid email address.':
        return 'أدخل بريدا إلكترونيا صحيحا.';
      case 'This account has been disabled.':
        return 'تم تعطيل هذا الحساب.';
      case 'Incorrect email or password.':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحين.';
      case 'This email is already registered.':
        return 'هذا البريد الإلكتروني مسجل بالفعل.';
      case 'Use a stronger password.':
        return 'استخدم كلمة مرور أقوى.';
      case 'Too many attempts. Please try again later.':
        return 'محاولات كثيرة جدا. حاول لاحقا.';
      case 'Network error. Check your connection and try again.':
        return 'خطأ في الشبكة. تحقق من الاتصال ثم حاول مرة أخرى.';
      case 'Email/password sign-up is disabled in Firebase Authentication.':
        return 'تم تعطيل التسجيل بالبريد الإلكتروني وكلمة المرور في Firebase Authentication.';
      case 'Firebase returned an internal error. Check your Firebase setup and try again.':
        return 'أعاد Firebase خطأ داخليا. تحقق من الإعدادات ثم حاول مرة أخرى.';
      case 'Unknown authentication error.':
        return 'خطأ غير معروف في المصادقة.';
      default:
        return message;
    }
  }

  String translateProfileValidationMessage(String message) {
    if (!isArabic) {
      return message;
    }
    switch (message) {
      case 'Select at least one work category.':
        return 'اختر فئة عمل واحدة على الأقل.';
      case 'You can select up to 5 categories only.':
        return 'يمكنك اختيار 5 فئات كحد أقصى.';
      case 'Enter your full name.':
        return 'أدخل اسمك الكامل.';
      case 'Enter a valid age.':
        return 'أدخل عمرا صحيحا.';
      case 'Age must be between 16 and 100.':
        return 'يجب أن يكون العمر بين 16 و100 سنة.';
      case 'Enter a valid contact number.':
        return 'أدخل رقم اتصال صحيحا.';
      case 'Enter your location.':
        return 'أدخل موقعك.';
      case 'Enter the employer name.':
        return 'أدخل اسم صاحب العمل.';
      case 'Enter a valid contact email.':
        return 'أدخل بريد تواصل صحيحا.';
      case 'Enter the company name.':
        return 'أدخل اسم الشركة.';
      case 'Select a domain.':
        return 'اختر مجالا.';
      case 'Enter the company location.':
        return 'أدخل موقع الشركة.';
      case 'Enter a valid profile picture URL.':
        return 'أدخل رابط صورة شخصية صحيحا.';
      default:
        return translateAuthMessage(message);
    }
  }

  String translateJobOfferValidationMessage(String message) {
    if (!isArabic) {
      return message;
    }
    switch (message) {
      case 'Enter a valid job title.':
        return 'أدخل عنوان وظيفة صحيحا.';
      case 'Enter a more detailed job description.':
        return 'أدخل وصفا أكثر تفصيلا للوظيفة.';
      case 'Select a category.':
        return 'اختر فئة.';
      case 'Add at least one required skill.':
        return 'أضف مهارة مطلوبة واحدة على الأقل.';
      case 'Enter the job location.':
        return 'أدخل موقع الوظيفة.';
      case 'Enter a valid salary range.':
        return 'أدخل نطاق راتب صحيحا.';
      case 'Every image link must be a valid http or https URL.':
        return 'يجب أن يكون كل رابط صورة من نوع http أو https صالح.';
      default:
        return message;
    }
  }

  String translateStorageMessage(String message) {
    if (!isArabic) {
      return message;
    }
    switch (message) {
      case 'Unable to read the selected image.':
        return 'تعذر قراءة الصورة المحددة.';
      case 'Unable to read the selected file.':
        return 'تعذر قراءة الملف المحدد.';
      default:
        return message;
    }
  }

  String translateNotificationTitle(String value) {
    switch (value.trim()) {
      case 'New message':
        return _text('New message', 'رسالة جديدة');
      case 'Post liked':
        return _text('Post liked', 'إعجاب بالمنشور');
      case 'New comment':
        return _text('New comment', 'تعليق جديد');
      case 'New rating':
        return _text('New rating', 'تقييم جديد');
      case 'New match':
        return _text('New match', 'تطابق جديد');
      case 'Application update':
        return _text('Application update', 'تحديث الطلب');
      case 'New application':
        return _text('New application', 'طلب جديد');
      case 'site ops':
        return _text('Site Ops', 'عمليات الموقع');
      case 'welding':
        return _text('Welding', 'لحام');
      case 'housekeeping':
        return _text('Housekeeping', 'ترتيب وتنظيف');
      case 'laundry':
        return _text('Laundry', 'غسيل');
      case 'finishing':
        return _text('Finishing', 'تشطيب');
      default:
        return value;
    }
  }

  String translateNotificationSubtitle(String value) {
    final newMessageWithPreview = RegExp(r'^(.+?):\s(.+)$').firstMatch(
      value.trim(),
    );
    if (newMessageWithPreview != null) {
      final sender = newMessageWithPreview.group(1)!.trim();
      final preview = newMessageWithPreview.group(2)!.trim();
      return _text(
        '$sender: $preview',
        'رسالة من $sender: $preview',
      );
    }

    final newMessageNoPreview = RegExp(
      r'^(.+?) sent you a message\.$',
    ).firstMatch(value.trim());
    if (newMessageNoPreview != null) {
      final sender = newMessageNoPreview.group(1)!.trim();
      return _text(
        '$sender sent you a message.',
        'أرسل لك $sender رسالة.',
      );
    }

    final newApplication = RegExp(
      r'^(.+?) applied for "(.+)"\.$',
    ).firstMatch(value.trim());
    if (newApplication != null) {
      final applicant = newApplication.group(1)!.trim();
      final offerTitle = newApplication.group(2)!.trim();
      return _text(
        '$applicant applied for "$offerTitle".',
        'تقدم $applicant إلى "$offerTitle".',
      );
    }

    final applicationStatus = RegExp(
      r'^(.+?) marked "(.+)" as (accepted|completed)\.$',
    ).firstMatch(value.trim());
    if (applicationStatus != null) {
      final employer = applicationStatus.group(1)!.trim();
      final offerTitle = applicationStatus.group(2)!.trim();
      final status = applicationStatus.group(3)!.trim() == 'accepted'
          ? acceptedStatus
          : completedStatus;
      return _text(
        '$employer marked "$offerTitle" as ${applicationStatus.group(3)!.trim()}.',
        'قام $employer بتحديث "$offerTitle" إلى $status.',
      );
    }

    switch (value.trim()) {
      case 'Atlas Build sent you a project update.':
        return _text(
          'Atlas Build sent you a project update.',
          'أرسلت لك Atlas Build تحديثا للمشروع.',
        );
      case 'Your job offer received a new like.':
        return _text(
          'Your job offer received a new like.',
          'تلقى عرض العمل الخاص بك إعجابا جديدا.',
        );
      case 'A worker asked about working hours.':
        return _text(
          'A worker asked about working hours.',
          'سأل أحد العمال عن ساعات العمل.',
        );
      case 'You received a 5-star review after project completion.':
        return _text(
          'You received a 5-star review after project completion.',
          'تلقيت تقييما بخمس نجوم بعد إكمال المشروع.',
        );
      case 'A new plumbing job matches your skills.':
        return _text(
          'A new plumbing job matches your skills.',
          'هناك وظيفة سباكة جديدة تناسب مهاراتك.',
        );
      default:
        return value;
    }
  }

  String translateReviewComment(String value) {
    switch (value.trim()) {
      case 'Arrived on time, finished cleanly, and communicated well.':
        return _text(
          'Arrived on time, finished cleanly, and communicated well.',
          'وصل في الوقت المحدد وأنهى العمل بنظافة وتواصل بشكل جيد.',
        );
      case 'Strong work ethic and very professional with guests.':
        return _text(
          'Strong work ethic and very professional with guests.',
          'يمتلك أخلاقيات عمل قوية وكان محترفا جدا مع الضيوف.',
        );
      case 'Fast turnaround and great attention to detail.':
        return _text(
          'Fast turnaround and great attention to detail.',
          'إنجاز سريع واهتمام ممتاز بالتفاصيل.',
        );
      default:
        return value;
    }
  }

  String translateCanonicalValue(String value) {
    final translatedFilter = _translateFilterValue(value);
    if (translatedFilter != value) {
      return translatedFilter;
    }

    final translatedSkill = _translateSkillValue(value);
    if (translatedSkill != value) {
      return translatedSkill;
    }

    final translatedCategory = translateCategory(value);
    if (translatedCategory != value) {
      return translatedCategory;
    }

    final translatedExperience = translateExperience(value);
    if (translatedExperience != value) {
      return translatedExperience;
    }

    final translatedTime = translateTimeLabel(value);
    if (translatedTime != value) {
      return translatedTime;
    }

    return value;
  }

  String _translateSkillValue(String value) {
    switch (value.trim().toLowerCase()) {
      case 'site ops':
        return _text('Site Ops', 'عمليات الموقع');
      case 'welding':
        return _text('Welding', 'لحام');
      case 'housekeeping':
        return _text('Housekeeping', 'ترتيب وتنظيف');
      case 'laundry':
        return _text('Laundry', 'غسيل');
      case 'finishing':
        return _text('Finishing', 'تشطيب');
      default:
        return value;
    }
  }

  String _translateFilterValue(String value) {
    switch (value.trim()) {
      case 'All':
        return all;
      case 'Newest':
        return newest;
      case 'Budget':
        return budget;
      case 'Adrar':
        return _text('Adrar', 'أدرار');
      case 'Chlef':
        return _text('Chlef', 'الشلف');
      case 'Laghouat':
        return _text('Laghouat', 'الأغواط');
      case 'Oum El Bouaghi':
        return _text('Oum El Bouaghi', 'أم البواقي');
      case 'Batna':
        return _text('Batna', 'باتنة');
      case 'Béjaïa':
        return _text('Béjaïa', 'بجاية');
      case 'Biskra':
        return _text('Biskra', 'بسكرة');
      case 'Béchar':
        return _text('Béchar', 'بشار');
      case 'Blida':
        return _text('Blida', 'البليدة');
      case 'Bouira':
        return _text('Bouira', 'البويرة');
      case 'Tamanrasset':
        return _text('Tamanrasset', 'تمنراست');
      case 'Tébessa':
        return _text('Tébessa', 'تبسة');
      case 'Tlemcen':
        return _text('Tlemcen', 'تلمسان');
      case 'Tiaret':
        return _text('Tiaret', 'تيارت');
      case 'Tizi Ouzou':
        return _text('Tizi Ouzou', 'تيزي وزو');
      case 'Algiers':
        return _text('Algiers', 'الجزائر');
      case 'Djelfa':
        return _text('Djelfa', 'الجلفة');
      case 'Jijel':
        return _text('Jijel', 'جيجل');
      case 'Sétif':
        return _text('Sétif', 'سطيف');
      case 'Saïda':
        return _text('Saïda', 'سعيدة');
      case 'Skikda':
        return _text('Skikda', 'سكيكدة');
      case 'Sidi Bel Abbès':
        return _text('Sidi Bel Abbès', 'سيدي بلعباس');
      case 'Annaba':
        return _text('Annaba', 'عنابة');
      case 'Guelma':
        return _text('Guelma', 'قالمة');
      case 'Constantine':
        return _text('Constantine', 'قسنطينة');
      case 'Médéa':
        return _text('Médéa', 'المدية');
      case 'Mostaganem':
        return _text('Mostaganem', 'مستغانم');
      case "M'Sila":
        return _text("M'Sila", 'المسيلة');
      case 'Mascara':
        return _text('Mascara', 'معسكر');
      case 'Ouargla':
        return _text('Ouargla', 'ورقلة');
      case 'El Bayadh':
        return _text('El Bayadh', 'البيض');
      case 'Illizi':
        return _text('Illizi', 'إليزي');
      case 'Bordj Bou Arréridj':
        return _text('Bordj Bou Arréridj', 'برج بوعريريج');
      case 'Boumerdès':
        return _text('Boumerdès', 'بومرداس');
      case 'El Tarf':
        return _text('El Tarf', 'الطارف');
      case 'Tindouf':
        return _text('Tindouf', 'تندوف');
      case 'Tissemsilt':
        return _text('Tissemsilt', 'تيسمسيلت');
      case 'El Oued':
        return _text('El Oued', 'الوادي');
      case 'Khenchela':
        return _text('Khenchela', 'خنشلة');
      case 'Souk Ahras':
        return _text('Souk Ahras', 'سوق أهراس');
      case 'Tipaza':
        return _text('Tipaza', 'تيبازة');
      case 'Mila':
        return _text('Mila', 'ميلة');
      case 'Aïn Defla':
        return _text('Aïn Defla', 'عين الدفلى');
      case 'Naâma':
        return _text('Naâma', 'النعامة');
      case 'Aïn Témouchent':
        return _text('Aïn Témouchent', 'عين تموشنت');
      case 'Ghardaïa':
        return _text('Ghardaïa', 'غرداية');
      case 'Relizane':
        return _text('Relizane', 'غليزان');
      case "El M'Ghair":
        return _text("El M'Ghair", 'المغير');
      case 'El Meniaa':
        return _text('El Meniaa', 'المنيعة');
      case 'Ouled Djellal':
        return _text('Ouled Djellal', 'أولاد جلال');
      case 'Boughezoul':
        return _text('Boughezoul', 'بوقزول');
      case 'Béni Abbès':
        return _text('Béni Abbès', 'بني عباس');
      case 'Timimoun':
        return _text('Timimoun', 'تيميمون');
      case 'Bordj Badji Mokhtar':
        return _text('Bordj Badji Mokhtar', 'برج باجي مختار');
      case 'In Salah':
        return _text('In Salah', 'إن صالح');
      case 'In Guezzam':
        return _text('In Guezzam', 'إن قزام');
      case 'Touggourt':
        return _text('Touggourt', 'تقرت');
      case 'Djanet':
        return _text('Djanet', 'جانت');
      default:
        return value;
    }
  }

  String translateCategory(String value) {
    switch (value.trim().toLowerCase()) {
      case 'worker':
        return worker;
      case 'employer':
        return employer;
      case 'restauration':
        return _text('Restauration', 'مطاعم');
      case 'commerce':
        return _text('Commerce', 'تجارة');
      case 'artisanat':
        return _text('Artisanat', 'حرف');
      case 'livraison':
      case 'delivery':
        return _text('Delivery', 'توصيل');
      case 'nettoyage':
      case 'cleaning':
        return _text('Cleaning', 'تنظيف');
      case 'securite':
      case 'security':
        return _text('Security', 'أمن');
      case 'construction':
        return _text('Construction', 'بناء');
      case 'agriculture':
        return _text('Agriculture', 'فلاحة');
      case 'transport':
        return _text('Transport', 'نقل');
      case 'maintenance':
        return _text('Maintenance', 'صيانة');
      case 'cuisine':
        return _text('Cuisine', 'طبخ');
      case 'vente':
        return _text('Sales', 'مبيعات');
      case 'service client':
      case 'customer service':
        return _text('Customer Service', 'خدمة العملاء');
      case 'informatique':
      case 'technology':
        return _text('Technology', 'تقنية');
      case 'design':
        return _text('Design', 'تصميم');
      case 'marketing':
        return _text('Marketing', 'تسويق');
      case 'comptabilite':
      case 'accounting':
        return _text('Accounting', 'محاسبة');
      case 'enseignement':
      case 'education':
        return _text('Education', 'تعليم');
      case 'sante':
      case 'healthcare':
        return _text('Healthcare', 'صحة');
      case 'autre':
      case 'other':
        return _text('Other', 'أخرى');
      case 'services':
        return _text('Services', 'خدمات');
      case 'retail':
        return _text('Retail', 'تجزئة');
      case 'hospitality':
        return _text('Hospitality', 'ضيافة');
      case 'logistics':
        return _text('Logistics', 'لوجستيات');
      case 'electrical':
        return _text('Electrical', 'كهرباء');
      case 'plumbing':
        return _text('Plumbing', 'سباكة');
      case 'repair':
        return _text('Repair', 'إصلاح');
      case 'events':
        return _text('Events', 'فعاليات');
      case 'painting':
        return _text('Painting', 'طلاء');
      case 'hiring':
        return _text('Hiring', 'توظيف');
      case 'field ops':
        return _text('Field Ops', 'عمليات ميدانية');
      case 'teamwork':
        return _text('Teamwork', 'عمل جماعي');
      case 'safety':
        return _text('Safety', 'سلامة');
      case 'troubleshooting':
        return _text('Troubleshooting', 'استكشاف الأعطال');
      case 'interior work':
        return _text('Interior Work', 'أعمال داخلية');
      default:
        return value;
    }
  }

  String translateDomain(String value) => translateCategory(value);

  String translateExperience(String value) {
    final normalized = value.trim();
    if (normalized == 'Employer account') {
      return _text('Employer account', 'حساب صاحب عمل');
    }
    if (normalized == 'Professional') {
      return professional;
    }

    final yearsExperience = RegExp(
      r'^(\d+)\+?\s+years experience$',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (yearsExperience != null) {
      final years = yearsExperience.group(1)!;
      return _text('$years years experience', '$years سنوات خبرة');
    }

    final yearsHiring = RegExp(
      r'^(\d+)\+?\s+years hiring$',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (yearsHiring != null) {
      final years = yearsHiring.group(1)!;
      return _text('$years years hiring', '$years سنوات توظيف');
    }

    final activeOpenings = RegExp(
      r'^(\d+)\s+active openings$',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (activeOpenings != null) {
      final count = activeOpenings.group(1)!;
      return _text('$count active openings', '$count وظائف مفتوحة');
    }

    return normalized;
  }

  String translateTimeLabel(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty || !isArabic) {
      return normalized;
    }
    if (RegExp(r'^\d{1,2}:\d{2}$').hasMatch(normalized)) {
      return normalized;
    }

    final relative = RegExp(r'^(\d+)([mhdw])$').firstMatch(normalized);
    if (relative != null) {
      final count = relative.group(1)!;
      final unit = relative.group(2)!;
      switch (unit) {
        case 'm':
          return '$count د';
        case 'h':
          return '$count س';
        case 'd':
          return '$count ي';
        case 'w':
          return '$count أ';
      }
    }

    switch (normalized) {
      case 'Now':
        return 'الآن';
      case 'Yesterday':
        return 'أمس';
      case 'Mon':
        return 'الاثنين';
      case 'Tue':
        return 'الثلاثاء';
      case 'Wed':
        return 'الأربعاء';
      case 'Thu':
        return 'الخميس';
      case 'Fri':
        return 'الجمعة';
      case 'Sat':
        return 'السبت';
      case 'Sun':
        return 'الأحد';
      default:
        final parts = normalized.split(' ');
        if (parts.length == 2) {
          final month = _monthTranslation(parts.first);
          if (month != null) {
            return '$month ${parts.last}';
          }
        }
        return normalized;
    }
  }

  String? _monthTranslation(String month) {
    switch (month) {
      case 'Jan':
        return 'يناير';
      case 'Feb':
        return 'فبراير';
      case 'Mar':
        return 'مارس';
      case 'Apr':
        return 'أبريل';
      case 'May':
        return 'مايو';
      case 'Jun':
        return 'يونيو';
      case 'Jul':
        return 'يوليو';
      case 'Aug':
        return 'أغسطس';
      case 'Sep':
        return 'سبتمبر';
      case 'Oct':
        return 'أكتوبر';
      case 'Nov':
        return 'نوفمبر';
      case 'Dec':
        return 'ديسمبر';
      default:
        return null;
    }
  }
}
