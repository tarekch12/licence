import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khadamati/core/providers/language_providers.dart';

enum AppThemePreference { system, light, dark }

extension AppThemePreferenceStorage on AppThemePreference {
  String get storageValue {
    switch (this) {
      case AppThemePreference.system:
        return 'system';
      case AppThemePreference.light:
        return 'light';
      case AppThemePreference.dark:
        return 'dark';
    }
  }

  ThemeMode get themeMode {
    switch (this) {
      case AppThemePreference.system:
        return ThemeMode.system;
      case AppThemePreference.light:
        return ThemeMode.light;
      case AppThemePreference.dark:
        return ThemeMode.dark;
    }
  }
}

const _themePreferenceKey = 'app_theme_mode';

class AppThemeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final storedValue = ref
        .read(sharedPreferencesProvider)
        .getString(_themePreferenceKey);

    switch (storedValue) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  void setThemeMode(ThemeMode mode) {
    state = mode;
    final storageValue = switch (mode) {
      ThemeMode.light => AppThemePreference.light.storageValue,
      ThemeMode.dark => AppThemePreference.dark.storageValue,
      ThemeMode.system => AppThemePreference.system.storageValue,
    };
    ref
        .read(sharedPreferencesProvider)
        .setString(_themePreferenceKey, storageValue);
  }

  void setDarkMode(bool enabled) {
    setThemeMode(enabled ? ThemeMode.dark : ThemeMode.light);
  }
}

final appThemeModeProvider = NotifierProvider<AppThemeController, ThemeMode>(
  AppThemeController.new,
);
