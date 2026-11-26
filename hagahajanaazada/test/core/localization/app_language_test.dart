import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/l10n/generated/app_localizations.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/localization/fallback_localizations.dart';

void main() {
  group('AppLanguage registry', () {
    test('matches the generated supported locales exactly', () {
      final generated = AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet();
      final registered = AppLanguage.values.map((l) => l.code).toSet();
      expect(registered, generated);
    });

    test('every language has an ARB file', () {
      for (final language in AppLanguage.values) {
        expect(
          File('lib/core/l10n/arb/app_${language.code}.arb').existsSync(),
          isTrue,
          reason: 'missing ARB for ${language.code}',
        );
      }
    });

    test('Somali is the default; only Arabic is RTL', () {
      expect(AppLanguage.defaultLanguage, AppLanguage.somali);
      expect(AppLanguage.arabic.direction, TextDirection.rtl);
      expect(AppLanguage.somali.direction, TextDirection.ltr);
      expect(AppLanguage.english.direction, TextDirection.ltr);
    });

    test('tryParse rejects unknown and null codes', () {
      expect(AppLanguage.tryParse('ar'), AppLanguage.arabic);
      expect(AppLanguage.tryParse('fr'), isNull);
      expect(AppLanguage.tryParse(null), isNull);
      expect(AppLanguage.fromLocale(const Locale('fr')), AppLanguage.somali);
    });
  });

  test('Somali fallback delegates cover so but not ar/en', () {
    const material = FallbackMaterialLocalizationsDelegate();
    expect(material.isSupported(const Locale('so')), isTrue);
    expect(material.isSupported(const Locale('ar')), isFalse);
    expect(material.isSupported(const Locale('en')), isFalse);
  });
}
