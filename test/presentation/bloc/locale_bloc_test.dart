import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisbatak_app/core/constants/app_keys.dart';
import 'package:hisbatak_app/data/datasources/preferences/app_preferences_data_source.dart';
import 'package:hisbatak_app/presentation/bloc/locale/locale_bloc.dart';
import 'package:hisbatak_app/presentation/bloc/locale/locale_event.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocaleBloc', () {
    test('defaults to Arabic (ar) when no locale is saved', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dataSource = AppPreferencesDataSourceImpl(prefs);
      final bloc = LocaleBloc(preferencesDataSource: dataSource);

      expect(bloc.state.locale, const Locale('ar'));
      expect(bloc.state.isArabic, isTrue);

      bloc.add(const LoadLocaleEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(bloc.state.locale, const Locale('ar'));
      await bloc.close();
    });

    test('LoadLocaleEvent restores saved English (en) locale', () async {
      SharedPreferences.setMockInitialValues({AppKeys.appLocale: 'en'});
      final prefs = await SharedPreferences.getInstance();
      final dataSource = AppPreferencesDataSourceImpl(prefs);
      final bloc = LocaleBloc(preferencesDataSource: dataSource);

      bloc.add(const LoadLocaleEvent());
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.locale, const Locale('en'));
      expect(bloc.state.isArabic, isFalse);
      await bloc.close();
    });

    test('ChangeLocaleEvent updates state and persists language code', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dataSource = AppPreferencesDataSourceImpl(prefs);
      final bloc = LocaleBloc(preferencesDataSource: dataSource);

      bloc.add(const ChangeLocaleEvent(Locale('en')));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.locale, const Locale('en'));
      expect(prefs.getString(AppKeys.appLocale), 'en');

      bloc.add(const ChangeLocaleEvent(Locale('ar')));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.locale, const Locale('ar'));
      expect(prefs.getString(AppKeys.appLocale), 'ar');
      await bloc.close();
    });

    test('ChangeLocaleEvent ignores unsupported language codes', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final dataSource = AppPreferencesDataSourceImpl(prefs);
      final bloc = LocaleBloc(preferencesDataSource: dataSource);

      bloc.add(const ChangeLocaleEvent(Locale('fr')));
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.locale, const Locale('ar'));
      expect(prefs.getString(AppKeys.appLocale), isNull);
      await bloc.close();
    });
  });
}

