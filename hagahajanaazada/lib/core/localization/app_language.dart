import 'package:flutter/widgets.dart';

/// Single registry of the languages the app supports.
///
/// To add a language:
///   1. add `lib/core/l10n/arb/app_<code>.arb` with every key,
///   2. add an entry here,
///   3. add its explanations/translations to `assets/content/*.json`.
/// `test/core/localization/app_language_test.dart` fails if 1 and 2 disagree.
enum AppLanguage {
  somali(code: 'so', nativeName: 'Soomaali', direction: TextDirection.ltr),
  arabic(code: 'ar', nativeName: 'العربية', direction: TextDirection.rtl),
  english(code: 'en', nativeName: 'English', direction: TextDirection.ltr);

  const AppLanguage({required this.code, required this.nativeName, required this.direction});

  /// ISO 639-1 code, also the key used in ARB files and content JSON.
  final String code;

  /// The language's name written in that language (never translated).
  final String nativeName;

  final TextDirection direction;

  /// Somali is the product's default language.
  static const AppLanguage defaultLanguage = AppLanguage.somali;

  Locale get locale => Locale(code);

  bool get isRtl => direction == TextDirection.rtl;

  /// Short label for compact switchers (SO · ع · EN).
  String get shortLabel => switch (this) {
    AppLanguage.somali => 'SO',
    AppLanguage.arabic => 'ع',
    AppLanguage.english => 'EN',
  };

  /// Returns the language for [code], or `null` if it is not supported.
  static AppLanguage? tryParse(String? code) {
    if (code == null) return null;
    for (final language in values) {
      if (language.code == code) return language;
    }
    return null;
  }

  static AppLanguage fromLocale(Locale locale) => tryParse(locale.languageCode) ?? defaultLanguage;
}
