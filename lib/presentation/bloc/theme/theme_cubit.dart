import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/i_profile_repository.dart';

/// [ThemeCubit] manages ThemeMode (System default on first launch, then Light vs Dark)
/// for the application.
///
/// SOLID Principle: Single Responsibility Principle (SRP)
class ThemeCubit extends Cubit<ThemeMode> {
  final IProfileRepository profileRepository;

  ThemeCubit({required this.profileRepository}) : super(ThemeMode.system) {
    loadSavedTheme();
  }

  Future<void> loadSavedTheme() async {
    try {
      final mode = await profileRepository.getThemeMode();
      emit(mode);
    } catch (_) {}
  }

  void setThemeMode(ThemeMode mode) {
    emit(mode);
    profileRepository.updateThemeMode(mode);
  }

  void setDarkMode(bool isDark) {
    setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  void resetToSystem() {
    setThemeMode(ThemeMode.system);
  }

  void toggleTheme() {
    final bool currentlyDark = state == ThemeMode.dark ||
        (state == ThemeMode.system &&
            WidgetsBinding.instance.platformDispatcher.platformBrightness ==
                Brightness.dark);
    setDarkMode(!currentlyDark);
  }
}
