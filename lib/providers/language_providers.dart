import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licence/localization/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage { english, arabic }

extension AppLanguageLocale on AppLanguage {
  String get storageValue {
    switch (this) {
      case AppLanguage.english:
        return 'en';
      case AppLanguage.arabic:
        return 'ar';
    }
  }

  Locale get locale {
    switch (this) {
      case AppLanguage.english:
        return const Locale('en');
      case AppLanguage.arabic:
        return const Locale('ar');
    }
  }
}

const _languagePreferenceKey = 'app_language';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden in main().');
});

class AppLanguageController extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    final storedLanguage = ref
        .read(sharedPreferencesProvider)
        .getString(_languagePreferenceKey);

    if (storedLanguage == AppLanguage.arabic.storageValue) {
      return AppLanguage.arabic;
    }
    return AppLanguage.english;
  }

  void setLanguage(AppLanguage language) {
    state = language;
    ref
        .read(sharedPreferencesProvider)
        .setString(_languagePreferenceKey, language.storageValue);
  }

  void toggle() {
    setLanguage(
      state == AppLanguage.english
          ? AppLanguage.arabic
          : AppLanguage.english,
    );
  }
}

final appLanguageProvider =
    NotifierProvider<AppLanguageController, AppLanguage>(
      AppLanguageController.new,
    );

final appLocaleProvider = Provider<Locale>((ref) {
  return ref.watch(appLanguageProvider).locale;
});

final appStringsProvider = Provider<AppStrings>((ref) {
  return AppStrings(
    isArabic: ref.watch(appLanguageProvider) == AppLanguage.arabic,
  );
});

AppLanguage appLanguageOf(BuildContext context) {
  return ProviderScope.containerOf(context).read(appLanguageProvider);
}

AppStrings appStringsOf(BuildContext context) {
  return ProviderScope.containerOf(context).read(appStringsProvider);
}
