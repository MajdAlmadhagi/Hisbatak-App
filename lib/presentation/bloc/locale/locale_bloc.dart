import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/datasources/preferences/app_preferences_data_source.dart';
import 'locale_event.dart';
import 'locale_state.dart';

/// [LocaleBloc] manages the active application language ('ar' / 'en')
/// and persists the user's choice via [IAppPreferencesDataSource].
///
/// SOLID Principle: Single Responsibility Principle (SRP)
/// Isolates language state management from UI widgets and storage details.
class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  final IAppPreferencesDataSource preferencesDataSource;

  /// Supported language codes for validation when loading from disk.
  static const List<String> supportedLanguageCodes = ['ar', 'en'];

  /// Default locale on first launch before the user chooses another language.
  static const Locale defaultLocale = Locale('ar');

  LocaleBloc({required this.preferencesDataSource})
      : super(const LocaleState(locale: defaultLocale)) {
    on<LoadLocaleEvent>(_onLoadLocale);
    on<ChangeLocaleEvent>(_onChangeLocale);
  }

  /// Loads the persisted locale code from SharedPreferences.
  /// Falls back to [defaultLocale] ('ar') if none is saved or unsupported.
  Future<void> _onLoadLocale(
    LoadLocaleEvent event,
    Emitter<LocaleState> emit,
  ) async {
    try {
      final savedCode = await preferencesDataSource.getLocaleCode();
      if (savedCode != null && supportedLanguageCodes.contains(savedCode)) {
        emit(LocaleState(locale: Locale(savedCode)));
      }
    } catch (_) {
      // Keep defaultLocale on storage read failure.
    }
  }

  /// Updates the active [Locale] in state and persists it to SharedPreferences.
  Future<void> _onChangeLocale(
    ChangeLocaleEvent event,
    Emitter<LocaleState> emit,
  ) async {
    final code = event.locale.languageCode;
    if (!supportedLanguageCodes.contains(code)) return;
    emit(LocaleState(locale: Locale(code)));
    try {
      await preferencesDataSource.setLocaleCode(code);
    } catch (_) {
      // State already updated; ignore persistence error silently.
    }
  }
}

