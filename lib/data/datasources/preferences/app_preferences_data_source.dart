import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_keys.dart';

/// [IAppPreferencesDataSource] defines the contract for storing lightweight,
/// device-specific preferences like theme mode, lock/alerts, and onboarding state.
///
/// SOLID Principles:
/// - Interface Segregation Principle (ISP): Separate preferences from SQLite database operations.
/// - Dependency Inversion Principle (DIP): High-level modules depend on this abstraction.
abstract class IAppPreferencesDataSource {
  Future<bool> hasSeenOnboarding();
  Future<void> setOnboardingCompleted({bool completed = true});

  Future<bool> isDarkMode();
  Future<void> setDarkMode(bool isDark);
  Future<ThemeMode> getThemeMode();
  Future<void> setThemeMode(ThemeMode mode);

  /// Returns the saved language code ('ar' or 'en'), or null if not yet set.
  Future<String?> getLocaleCode();

  /// Persists the selected language code ('ar' or 'en') in SharedPreferences.
  Future<void> setLocaleCode(String languageCode);

  Future<bool> isBiometricEnabled();
  Future<void> setBiometricEnabled(bool enabled);

  Future<bool> isBudgetAlertsEnabled();
  Future<void> setBudgetAlertsEnabled(bool enabled);

  Future<void> clearAllPreferences();
}

/// [AppPreferencesDataSourceImpl] concrete implementation backed by [SharedPreferences].
class AppPreferencesDataSourceImpl implements IAppPreferencesDataSource {
  final SharedPreferences sharedPreferences;

  AppPreferencesDataSourceImpl(this.sharedPreferences);

  @override
  Future<bool> hasSeenOnboarding() async {
    return sharedPreferences.getBool(AppKeys.hasSeenOnboarding) ?? false;
  }

  @override
  Future<void> setOnboardingCompleted({bool completed = true}) async {
    await sharedPreferences.setBool(AppKeys.hasSeenOnboarding, completed);
  }

  @override
  Future<bool> isDarkMode() async {
    final stored = sharedPreferences.getBool(AppKeys.isDarkMode);
    final isDark = stored ??
        (WidgetsBinding.instance.platformDispatcher.platformBrightness ==
            Brightness.dark);
    final appMode = isDark ? "Dark Mode" : "Light Mode";
    debugPrint('*********** Get AppTheme is currently: $appMode ************');
    return isDark;
  }

  @override
  Future<void> setDarkMode(bool isDark) async {
    await setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  @override
  Future<ThemeMode> getThemeMode() async {
    final storedMode = sharedPreferences.getString(AppKeys.themeMode);
    switch (storedMode) {
      case 'system':
        return ThemeMode.system;
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        final legacyDark = sharedPreferences.getBool(AppKeys.isDarkMode);
        if (legacyDark != null) {
          return legacyDark ? ThemeMode.dark : ThemeMode.light;
        }
        return ThemeMode.system;
    }
  }

  @override
  Future<void> setThemeMode(ThemeMode mode) async {
    final modeValue = switch (mode) {
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
    };
    await sharedPreferences.setString(AppKeys.themeMode, modeValue);

    if (mode == ThemeMode.system) {
      await sharedPreferences.remove(AppKeys.isDarkMode);
    } else {
      await sharedPreferences.setBool(
        AppKeys.isDarkMode,
        mode == ThemeMode.dark,
      );
    }

    debugPrint('*********** Set AppThemeMode: $modeValue ************');
  }

  @override
  Future<bool> isBiometricEnabled() async {
    return sharedPreferences.getBool(AppKeys.biometricEnabled) ?? false;
  }

  @override
  Future<void> setBiometricEnabled(bool enabled) async {
    await sharedPreferences.setBool(AppKeys.biometricEnabled, enabled);
  }

  @override
  Future<bool> isBudgetAlertsEnabled() async {
    return sharedPreferences.getBool(AppKeys.budgetAlertsEnabled) ?? true;
  }

  @override
  Future<void> setBudgetAlertsEnabled(bool enabled) async {
    await sharedPreferences.setBool(AppKeys.budgetAlertsEnabled, enabled);
  }

  @override
  Future<String?> getLocaleCode() async {
    return sharedPreferences.getString(AppKeys.appLocale);
  }

  @override
  Future<void> setLocaleCode(String languageCode) async {
    await sharedPreferences.setString(AppKeys.appLocale, languageCode);
  }

  @override
  Future<void> clearAllPreferences() async {
    await sharedPreferences.clear();
  }
}
