import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/features/content/data/content_repository.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';

import '../../helpers/test_app.dart';

final _tashkeel = RegExp('[ً-ْ]');

Map<String, dynamic> _item(String id, {Map<String, dynamic> overrides = const {}}) => {
  'id': id,
  'step': 1,
  'category': 'supplication',
  'gender': 'both',
  'title': {'ar': 'عنوان', 'so': 'Cinwaan', 'en': 'Title'},
  'arabicOriginal': 'اللَّهُمَّ اغْفِرْ لَهُ',
  'explanation': {'ar': 'شرح', 'so': 'Sharaxaad', 'en': 'Explanation'},
  'translation': {'so': 'Allow u dambi dhaaf', 'en': 'O Allah, forgive him'},
  'ruling': 'sunnah',
  'verification': 'draft',
  ...overrides,
};

String _doc(List<Map<String, dynamic>> items, {int version = 1}) =>
    jsonEncode({'schemaVersion': version, 'items': items});

void main() {
  group('bundled content (assets/content/content.json)', () {
    final raw = bundledContentJson();
    final library = ContentParser.parse(raw);
    final rawItems = (jsonDecode(raw) as Map<String, dynamic>)['items'] as List;

    test('parses with no invalid items', () {
      expect(library.errors, isEmpty);
      expect(library.items, isNotEmpty);
    });

    test('IDs are unique', () {
      final ids = library.items.map((i) => i.id).toList();
      expect(ids.toSet().length, ids.length);
    });

    test('every item has a title and explanation in all three languages', () {
      for (final item in library.items) {
        for (final language in AppLanguage.values) {
          expect(item.title.has(language), isTrue, reason: '${item.id} title ${language.code}');
          expect(
            item.explanation.has(language),
            isTrue,
            reason: '${item.id} explanation ${language.code}',
          );
        }
      }
    });

    test('every sacred text has Somali and English translations', () {
      for (final item in library.items.where((i) => i.hasSacredText)) {
        expect(item.translation.has(AppLanguage.somali), isTrue, reason: item.id);
        expect(item.translation.has(AppLanguage.english), isTrue, reason: item.id);
        expect(item.translation.has(AppLanguage.arabic), isFalse, reason: item.id);
      }
    });

    test('Arabic originals are preserved exactly, diacritics included', () {
      for (final rawItem in rawItems.cast<Map<String, dynamic>>()) {
        final original = rawItem['arabicOriginal'] as String?;
        if (original == null) continue;
        final parsed = library.byId(rawItem['id'] as String)!.arabicOriginal;
        expect(parsed, original, reason: rawItem['id'] as String);
        expect(parsed!.codeUnits, original.codeUnits);
        expect(_tashkeel.hasMatch(parsed), isTrue, reason: 'tashkīl missing in ${rawItem['id']}');
      }
    });

    test('every reference name and detail exists in all three languages', () {
      for (final item in library.items) {
        for (final ref in item.references) {
          for (final language in AppLanguage.values) {
            expect(ref.source.has(language), isTrue, reason: '${item.id} source ${language.code}');
            if (ref.detail.availableLanguages.isNotEmpty) {
              expect(
                ref.detail.has(language),
                isTrue,
                reason: '${item.id} detail ${language.code}',
              );
            }
          }
        }
      }
    });

    test('all bundled items are drafts until a scholar approves them', () {
      expect(library.items.every((i) => i.verification == VerificationStatus.draft), isTrue);
    });
  });

  test('whitespace and diacritics inside arabicOriginal are never altered', () {
    const tricky = ' إِنَّا لِلَّهِ‏  وَإِنَّا إِلَيْهِ رَاجِعُونَ ';
    final library = ContentParser.parse(
      _doc([
        _item('x', overrides: {'arabicOriginal': tricky}),
      ]),
    );
    expect(library.byId('x')!.arabicOriginal, tricky);
  });

  test('invalid items are skipped and reported, valid ones kept', () {
    final library = ContentParser.parse(
      _doc([
        _item('ok'),
        _item('bad_ruling', overrides: {'ruling': 'sometimes'}),
        _item('', overrides: {}),
        _item('ok'),
        _item(
          'ar_translation',
          overrides: {
            'translation': {'ar': 'لا', 'en': 'No'},
          },
        ),
        _item('bad_step', overrides: {'step': 0}),
      ]),
    );
    expect(library.items.map((i) => i.id), ['ok']);
    expect(
      library.errors.map((e) => e.itemId),
      containsAll(<String?>['bad_ruling', '', 'ok', 'ar_translation', 'bad_step']),
    );
  });

  test('a plain-string detail (older content) is Latin-only: so/en, never ar', () {
    final library = ContentParser.parse(
      _doc([
        _item(
          'x',
          overrides: {
            'references': [
              {
                'source': {'en': 'Muslim', 'ar': 'مسلم'},
                'detail': 'Umm Salamah',
              },
            ],
          },
        ),
      ]),
    );
    final detail = library.byId('x')!.references.single.detail;
    expect(detail.of(AppLanguage.english), 'Umm Salamah');
    expect(detail.of(AppLanguage.somali), 'Umm Salamah');
    expect(detail.has(AppLanguage.arabic), isFalse);
  });

  test('unsupported schema version is rejected', () {
    expect(() => ContentParser.parse(_doc([_item('a')], version: 99)), throwsFormatException);
  });

  test('filtering by category and gender includes "both" and sorts by step', () {
    final library = ContentParser.parse(
      _doc([
        _item('f2', overrides: {'gender': 'female', 'step': 2}),
        _item('m2', overrides: {'gender': 'male', 'step': 2}),
        _item('b1', overrides: {'gender': 'both', 'step': 1}),
        _item('w', overrides: {'category': 'washing'}),
      ]),
    );
    final female = library.where(
      category: ContentCategory.supplication,
      gender: DeceasedGender.female,
    );
    expect(female.map((i) => i.id), ['b1', 'f2']);
  });

  testWidgets('offline: content loads from the app bundle via rootBundle', (tester) async {
    final library = await tester.runAsync(() => AssetContentRepository().load());
    expect(library!.errors, isEmpty);
    expect(library.byId('dua_02'), isNotNull);
  });
}
