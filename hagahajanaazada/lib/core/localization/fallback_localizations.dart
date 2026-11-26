import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

/// Flutter's built-in Material/Cupertino strings (date pickers, "Back"
/// tooltips, copy/paste menus…) do not include Somali. Without a delegate,
/// MaterialApp throws "No MaterialLocalizations found" for `so`.
///
/// These delegates answer for the given language codes by loading another
/// supported locale's built-in strings (English by default). All of the app's
/// own text still comes from the Somali ARB file.
class FallbackMaterialLocalizationsDelegate extends LocalizationsDelegate<MaterialLocalizations> {
  const FallbackMaterialLocalizationsDelegate({
    this.languageCodes = const {'so'},
    this.fallback = const Locale('en'),
  });

  final Set<String> languageCodes;
  final Locale fallback;

  @override
  bool isSupported(Locale locale) => languageCodes.contains(locale.languageCode);

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(fallback);

  @override
  bool shouldReload(FallbackMaterialLocalizationsDelegate old) => false;
}

class FallbackCupertinoLocalizationsDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const FallbackCupertinoLocalizationsDelegate({
    this.languageCodes = const {'so'},
    this.fallback = const Locale('en'),
  });

  final Set<String> languageCodes;
  final Locale fallback;

  @override
  bool isSupported(Locale locale) => languageCodes.contains(locale.languageCode);

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(fallback);

  @override
  bool shouldReload(FallbackCupertinoLocalizationsDelegate old) => false;
}
