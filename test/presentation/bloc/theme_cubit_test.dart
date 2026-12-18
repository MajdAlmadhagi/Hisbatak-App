import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisbatak_app/core/constants/app_keys.dart';
import 'package:hisbatak_app/data/datasources/preferences/app_preferences_data_source.dart';
import 'package:hisbatak_app/domain/entities/user_profile.dart';
import 'package:hisbatak_app/domain/repositories/i_profile_repository.dart';
import 'package:hisbatak_app/presentation/bloc/theme/theme_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestProfileRepository implements IProfileRepository {
  final AppPreferencesDataSourceImpl prefs;

  _TestProfileRepository(this.prefs);

  @override
  Future<ThemeMode> getThemeMode() => prefs.getThemeMode();

  @override
  Future<void> updateThemeMode(ThemeMode mode) => prefs.setThemeMode(mode);

  @override
  Future<bool> isDarkMode() => prefs.isDarkMode();

  @override
  Future<void> updateDarkModeSetting(bool isDark) => prefs.setDarkMode(isDark);

  @override
  Future<UserProfile> getUserProfile() => throw UnimplementedError();

  @override
  Future<bool> hasSeenOnboarding() => throw UnimplementedError();

  @override
  Future<bool> isBiometricEnabled() => throw UnimplementedError();

  @override
  Future<void> resetAllData() => throw UnimplementedError();

  @override
  Future<void> saveUserProfile(UserProfile profile) =>
      throw UnimplementedError();

  @override
  Future<void> setOnboardingCompleted() => throw UnimplementedError();

  @override
  Future<void> updateBiometricSetting(bool enabled) =>
      throw UnimplementedError();

  @override
  Future<UserProfile> updateBudgetSettings({
    required double budgetLimit,
    required String budgetPeriod,
  }) =>
      throw UnimplementedError();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeCubit & AppPreferencesDataSourceImpl', () {
    test('defaults to ThemeMode.system when no preference is saved', () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = AppPreferencesDataSourceImpl(sp);
      final repo = _TestProfileRepository(prefs);
      final cubit = ThemeCubit(profileRepository: repo);

      await cubit.loadSavedTheme();
      expect(cubit.state, ThemeMode.system);
      await cubit.close();
    });

    test('migrates legacy is_dark_mode bool when app_theme_mode is absent',
        () async {
      SharedPreferences.setMockInitialValues({AppKeys.isDarkMode: true});
      final sp = await SharedPreferences.getInstance();
      final prefs = AppPreferencesDataSourceImpl(sp);
      final repo = _TestProfileRepository(prefs);
      final cubit = ThemeCubit(profileRepository: repo);

      await cubit.loadSavedTheme();
      expect(cubit.state, ThemeMode.dark);
      await cubit.close();
    });

    test('persists system, light, and dark modes accurately', () async {
      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final prefs = AppPreferencesDataSourceImpl(sp);
      final repo = _TestProfileRepository(prefs);
      final cubit = ThemeCubit(profileRepository: repo);

      cubit.setThemeMode(ThemeMode.light);
      expect(cubit.state, ThemeMode.light);
      expect(await prefs.getThemeMode(), ThemeMode.light);

      cubit.setThemeMode(ThemeMode.dark);
      expect(cubit.state, ThemeMode.dark);
      expect(await prefs.getThemeMode(), ThemeMode.dark);

      cubit.setThemeMode(ThemeMode.system);
      expect(cubit.state, ThemeMode.system);
      expect(await prefs.getThemeMode(), ThemeMode.system);
      expect(sp.containsKey(AppKeys.isDarkMode), isFalse);

      await cubit.close();
    });
  });
}

