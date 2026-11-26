import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/features/content/data/content_repository.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/domain/guide_module_content.dart';

import '../../helpers/test_app.dart';

const _maleSteps = ['pt_takbir1', 'pt_takbir2', 'pt_takbir3_m', 'pt_takbir4_m'];
const _femaleSteps = ['pt_takbir1', 'pt_takbir2', 'pt_takbir3_f', 'pt_takbir4_f'];
const _takbir = 'اللَّهُ أَكْبَرُ';
final _tashkeel = RegExp('[ً-ْ]');

GuideModuleContent _parse(String json) => GuideModuleParser.parse(json, GuideModuleKind.prayer);

void main() {
  final module = _parse(bundledPrayerJson());
  final library = ContentParser.parse(bundledContentJson());
  String arabic(String id) => module.items.firstWhere((i) => i.id == id).arabicOriginal!;
  // Phase 1 research documents: the source the scholar reviews.
  final phase1 = [
    File('../content/07_janazah_prayer.md').readAsStringSync(),
    File('../content/08_supplications.md').readAsStringSync(),
  ].join('\n');

  group('bundled prayer.json', () {
    test('valid, all drafts, not production-ready, no materials', () {
      expect(module.errors, isEmpty);
      expect(module.productionReady, isFalse);
      expect(module.equipment, isEmpty);
      expect(module.items.every((i) => i.verification == VerificationStatus.draft), isTrue);
    });

    test('exactly four takbīrs, in order, for each gender', () {
      expect(module.stepsFor(DeceasedGender.male).map((s) => s.id), _maleSteps);
      expect(module.stepsFor(DeceasedGender.female).map((s) => s.id), _femaleSteps);
      for (final g in DeceasedGender.values) {
        for (final step in module.stepsFor(g)) {
          expect(step.arabicOriginal!.split('\n').first, _takbir, reason: step.id);
          expect(step.ruling, Ruling.wajib, reason: '${step.id}: each takbīr is a pillar');
        }
      }
    });

    test('about and arrangement sections per gender', () {
      final about = ['pp_ruling', 'pp_conditions', 'pp_pillars', 'pp_before', 'pp_masbuq'];
      expect(module.preparationFor(DeceasedGender.male).map((i) => i.id), about);
      expect(module.preparationFor(DeceasedGender.female).map((i) => i.id), about);
      expect(module.arrangementFor(DeceasedGender.male).map((i) => i.id), [
        'pa_position_m',
        'pa_qiblah',
        'pa_rows',
        'pa_multiple',
      ]);
      expect(module.arrangementFor(DeceasedGender.female).first.id, 'pa_position_f');
    });

    test('masculine and feminine supplications use the right pronouns', () {
      expect(arabic('pt_takbir3_m'), contains('اللَّهُمَّ اغْفِرْ لَهُ'));
      expect(arabic('pt_takbir3_m'), isNot(contains('لَهَا')));
      expect(arabic('pt_takbir3_f'), contains('اللَّهُمَّ اغْفِرْ لَهَا'));
      expect(arabic('pt_takbir3_f'), isNot(contains('اغْفِرْ لَهُ ')));
      expect(arabic('pt_takbir4_m'), contains('أَجْرَهُ'));
      expect(arabic('pt_takbir4_m'), isNot(contains('أَجْرَهَا')));
      expect(arabic('pt_takbir4_f'), contains('أَجْرَهَا'));
      expect(arabic('pt_takbir4_f'), isNot(contains('أَجْرَهُ،')));
    });

    test('third-takbīr supplications are identical to the library (dua_06 / dua_07)', () {
      expect(arabic('pt_takbir3_m'), '$_takbir\n${library.byId('dua_06')!.arabicOriginal}');
      expect(arabic('pt_takbir3_f'), '$_takbir\n${library.byId('dua_07')!.arabicOriginal}');
    });

    test('recitations are copied letter-for-letter from the Phase 1 document', () {
      for (final id in ['pt_takbir1', 'pt_takbir2', 'pt_takbir4_m', 'pt_takbir4_f']) {
        for (final line in arabic(id).split('\n')) {
          expect(phase1, contains(line), reason: '$id line not found in Phase 1: $line');
        }
      }
    });

    test('every sacred text has full tashkīl and Somali + English translations', () {
      for (final item in module.items.where((i) => i.hasSacredText)) {
        expect(_tashkeel.hasMatch(item.arabicOriginal!), isTrue, reason: item.id);
        expect(item.translation.has(AppLanguage.somali), isTrue, reason: item.id);
        expect(item.translation.has(AppLanguage.english), isTrue, reason: item.id);
        expect(item.translation.has(AppLanguage.arabic), isFalse, reason: item.id);
      }
    });

    test('every item has three languages, a source, and existing diagrams', () {
      for (final item in module.items) {
        for (final l in AppLanguage.values) {
          expect(item.title.has(l), isTrue, reason: '${item.id} title ${l.code}');
          expect(item.explanation.has(l), isTrue, reason: '${item.id} explanation ${l.code}');
        }
        expect(item.sourceId, isNotNull, reason: item.id);
        final path = item.illustrationAsset;
        if (path != null) expect(File(path).existsSync(), isTrue, reason: path);
      }
    });

    test('production withholds; review shows as draft', () {
      expect(
        GuideAvailability.of(
          module,
          DeceasedGender.male,
          const ContentVisibilityPolicy(allowDrafts: false),
        ),
        isA<GuideWithheld>(),
      );
      final review = GuideAvailability.of(
        module,
        DeceasedGender.male,
        const ContentVisibilityPolicy(allowDrafts: true),
      );
      expect((review as GuideAvailable).isDraft, isTrue);
    });

    test('a broken step is reported and never shown half-complete', () {
      final doc = jsonDecode(bundledPrayerJson()) as Map<String, dynamic>;
      final t2 = (doc['items'] as List).cast<Map<String, dynamic>>().firstWhere(
        (i) => i['id'] == 'pt_takbir2',
      );
      t2['translation'] = {'ar': 'لا', 'en': 'x'};
      final parsed = _parse(jsonEncode(doc));
      expect(parsed.errors.map((e) => e.itemId), contains('pt_takbir2'));
      expect(parsed.stepsFor(DeceasedGender.male).map((s) => s.id), isNot(contains('pt_takbir2')));
    });
  });

  group('supplication library (content.json)', () {
    final duas = library.items.where((i) => i.category == ContentCategory.supplication).toList();

    test('every supplication has ID, Arabic, Somali, English, reference and status', () {
      expect(duas.length, greaterThanOrEqualTo(15));
      expect(duas.map((d) => d.id).toSet().length, duas.length);
      for (final d in duas) {
        expect(d.hasSacredText, isTrue, reason: d.id);
        expect(_tashkeel.hasMatch(d.arabicOriginal!), isTrue, reason: d.id);
        expect(d.translation.has(AppLanguage.somali), isTrue, reason: d.id);
        expect(d.translation.has(AppLanguage.english), isTrue, reason: d.id);
        expect(d.references, isNotEmpty, reason: d.id);
        expect(d.verification, VerificationStatus.draft, reason: d.id);
      }
    });

    test('male and female libraries get the right gendered forms', () {
      final male = library.where(
        category: ContentCategory.supplication,
        gender: DeceasedGender.male,
      );
      final female = library.where(
        category: ContentCategory.supplication,
        gender: DeceasedGender.female,
      );
      for (final pair in [
        ('dua_03_m', 'dua_03_f'),
        ('dua_06', 'dua_07'),
        ('dua_08_m', 'dua_08_f'),
        ('dua_09_m', 'dua_09_f'),
        ('dua_13_m', 'dua_13_f'),
      ]) {
        expect(male.map((d) => d.id), contains(pair.$1));
        expect(male.map((d) => d.id), isNot(contains(pair.$2)));
        expect(female.map((d) => d.id), contains(pair.$2));
        expect(female.map((d) => d.id), isNot(contains(pair.$1)));
      }
      expect(male.map((d) => d.id), containsAll(['dua_01', 'dua_02', 'dua_14', 'dua_15']));
    });

    test('library Arabic is copied letter-for-letter from Phase 1', () {
      // dua_07 omits one bracketed phrase pending rev_17; dua_08_f follows the
      // Phase 1 note (feminine suffixes). Both are checked elsewhere.
      for (final d in duas.where((d) => d.id != 'dua_07' && d.id != 'dua_08_f')) {
        expect(phase1, contains(d.arabicOriginal!), reason: '${d.id} differs from Phase 1');
      }
      final f = library.byId('dua_08_f')!.arabicOriginal!;
      final m = library.byId('dua_08_m')!.arabicOriginal!;
      expect(f.replaceAll('أَجْرَهَا', 'أَجْرَهُ').replaceAll('بَعْدَهَا', 'بَعْدَهُ'), m);
    });
  });
}
