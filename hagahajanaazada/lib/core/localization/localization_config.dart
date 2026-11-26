import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../l10n/generated/app_localizations.dart';
import 'fallback_localizations.dart';

/// Everything `MaterialApp` needs for localization, in one place.
abstract final class LocalizationConfig {
  static const List<LocalizationsDelegate<dynamic>> delegates = [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    // Somali: built-in framework strings fall back to English.
    FallbackMaterialLocalizationsDelegate(),
    FallbackCupertinoLocalizationsDelegate(),
  ];

  static const List<Locale> supportedLocales = AppLocalizations.supportedLocales;
}

/// Short access: `context.l10n.homeTitle`.
extension LocalizationContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
