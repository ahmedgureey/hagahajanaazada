import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/content/domain/content_item.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';

ContentItem _item({
  Map<String, String> explanation = const {'ar': 'شرح', 'so': 'Sharax', 'en': 'Explain'},
  Map<String, String> translation = const {'en': 'O Allah, forgive him'},
  VerificationStatus verification = VerificationStatus.draft,
}) => ContentItem(
  id: 't',
  step: 1,
  category: ContentCategory.supplication,
  gender: ContentGender.both,
  title: const LocalizedText({'ar': 'ع', 'so': 'S', 'en': 'E'}),
  arabicOriginal: 'اللَّهُمَّ اغْفِرْ لَهُ',
  explanation: LocalizedText(explanation),
  translation: LocalizedText(translation),
  ruling: Ruling.sunnah,
  verification: verification,
);

void main() {
  group('translation of sacred text', () {
    test('Arabic readers get no translation (they read the original)', () {
      expect(const ContentLocalizer(AppLanguage.arabic).translation(_item()), isA<NotApplicable>());
    });

    test('available translation is returned unchanged', () {
      final result = const ContentLocalizer(AppLanguage.english).translation(_item());
      expect((result as AvailableText).text, 'O Allah, forgive him');
    });

    test('missing Somali translation is reported, never replaced by English', () {
      final result = const ContentLocalizer(AppLanguage.somali).translation(_item());
      expect(result, isA<MissingText>());
      expect((result as MissingText).language, AppLanguage.somali);
    });

    test('blank translation counts as missing', () {
      final result = const ContentLocalizer(AppLanguage.somali)
          .translation(_item(translation: const {'so': '   ', 'en': 'x'}));
      expect(result, isA<MissingText>());
    });
  });

  test('missing explanation is reported, no cross-language fallback', () {
    final item = _item(explanation: const {'ar': 'شرح', 'en': 'Explain'});
    expect(const ContentLocalizer(AppLanguage.somali).explanation(item), isA<MissingText>());
    expect(const ContentLocalizer(AppLanguage.arabic).explanation(item), isA<AvailableText>());
  });

  group('visibility policy', () {
    const production = ContentVisibilityPolicy(allowDrafts: false);
    const review = ContentVisibilityPolicy(allowDrafts: true);

    test('production shows only approved content', () {
      expect(production.canShow(_item(verification: VerificationStatus.approved)), isTrue);
      expect(production.canShow(_item(verification: VerificationStatus.draft)), isFalse);
      expect(production.canShow(_item(verification: VerificationStatus.needsRevision)), isFalse);
    });

    test('review builds also show drafts, never items sent back for revision', () {
      expect(review.canShow(_item(verification: VerificationStatus.draft)), isTrue);
      expect(review.canShow(_item(verification: VerificationStatus.needsRevision)), isFalse);
    });
  });

  group('references', () {
    final latin = RegExp('[A-Za-z]');
    const muslim = ReligiousReference(
      source: LocalizedText({'ar': 'صحيح مسلم', 'so': 'Saxiix Muslim', 'en': 'Ṣaḥīḥ Muslim'}),
      detail: LocalizedText({'ar': 'أم سلمة', 'so': 'Umm Salama', 'en': 'Umm Salamah'}),
    );

    test('Arabic line uses Arabic names only, each part isolated', () {
      final line = const ContentLocalizer(AppLanguage.arabic).formatReference(muslim)!;
      const fsi = '\u{2068}', pdi = '\u{2069}';
      expect(line, '$fsiصحيح مسلم$pdi ($fsiأم سلمة$pdi)');
      expect(latin.hasMatch(line), isFalse);
    });

    test('Somali uses its own forms', () {
      final line = const ContentLocalizer(AppLanguage.somali).formatReference(muslim)!;
      expect(line, contains('Saxiix Muslim'));
      expect(line, contains('Umm Salama'));
    });

    test('missing Arabic detail is left out, never shown in Latin script', () {
      const latinOnly = ReligiousReference(
        source: LocalizedText({'ar': 'صحيح مسلم', 'en': 'Ṣaḥīḥ Muslim'}),
        detail: LocalizedText({'en': 'Umm Salamah'}),
      );
      final ar = const ContentLocalizer(AppLanguage.arabic).formatReference(latinOnly)!;
      expect(latin.hasMatch(ar), isFalse);
      expect(ar, isNot(contains('(')));
      final so = const ContentLocalizer(AppLanguage.somali).formatReference(latinOnly)!;
      expect(
        so,
        contains('Umm Salamah'),
        reason: 'Somali may fall back to the English proper noun',
      );
    });
  });
}
