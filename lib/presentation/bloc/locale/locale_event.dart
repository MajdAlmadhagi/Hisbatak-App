import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Base class for all events dispatched to [LocaleBloc].
abstract class LocaleEvent extends Equatable {
  const LocaleEvent();

  @override
  List<Object?> get props => [];
}

/// Dispatched at app startup to restore the user's saved language preference.
class LoadLocaleEvent extends LocaleEvent {
  const LoadLocaleEvent();
}

/// Dispatched when the user selects a new language (e.g. Arabic 'ar' or English 'en').
class ChangeLocaleEvent extends LocaleEvent {
  final Locale locale;

  const ChangeLocaleEvent(this.locale);

  @override
  List<Object?> get props => [locale];
}

