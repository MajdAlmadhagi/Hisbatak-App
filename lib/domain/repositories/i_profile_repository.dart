import 'package:flutter/material.dart';
import '../entities/user_profile.dart';

/// [IProfileRepository] defines the contract for accessing and updating local user profile.
///
/// SOLID Principles:
/// - Interface Segregation Principle (ISP): Specific to user profile operations only.
/// - Dependency Inversion Principle (DIP): Presentation and Use Cases depend on this abstraction.
abstract class IProfileRepository {
  Future<UserProfile> getUserProfile();
  Future<void> saveUserProfile(UserProfile profile);
  Future<UserProfile> updateBudgetSettings({
    required double budgetLimit,
    required String budgetPeriod,
  });
  Future<void> updateBiometricSetting(bool enabled);
  Future<void> updateDarkModeSetting(bool isDark);
  Future<bool> isDarkMode();
  Future<void> updateThemeMode(ThemeMode mode);
  Future<ThemeMode> getThemeMode();
  Future<bool> isBiometricEnabled();
  Future<void> resetAllData();
  Future<bool> hasSeenOnboarding();
  Future<void> setOnboardingCompleted();
}
