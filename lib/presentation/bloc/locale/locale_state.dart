import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// Holds the active [Locale] for the application.
///
/// Rebuilding [MaterialApp.router] when [LocaleState.locale] changes
/// automatically updates [AppLocalizations] and text direction (RTL for 'ar', LTR for 'en').
class LocaleState extends Equatable {
  final Locale locale;

  const LocaleState({required this.locale});

  /// Convenience helper to check if the current language is Arabic.
  bool get isArabic => locale.languageCode == 'ar';

  @override
  List<Object?> get props => [locale];
}

