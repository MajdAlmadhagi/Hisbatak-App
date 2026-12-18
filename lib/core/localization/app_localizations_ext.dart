import 'package:flutter/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Convenience extension on [BuildContext] for concise, type-safe access
/// to generated [AppLocalizations] strings (e.g. `context.l10n.appName`).
extension AppLocalizationsX on BuildContext {
  /// Returns the [AppLocalizations] instance for the current widget tree locale.
  AppLocalizations get l10n => AppLocalizations.of(this);
}

