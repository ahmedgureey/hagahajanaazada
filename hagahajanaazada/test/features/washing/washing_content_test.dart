import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/domain/guide_module_content.dart';

import '../../helpers/test_app.dart';

/// The approved order (Phase 1 / Minhāj al-Ṭālibīn). If the scholar changes
/// the sequence, update washing.json AND these lists together.
const _maleSteps = [
  'ws_abdomen',
  'ws_istinja',
  'ws_teeth_nose',
  'ws_wudu',
  'ws_head_m',
  'ws_front',
  'ws_back',
  'ws_rinse',
  'ws_repeat',
  'ws_dry',
  'ws_minimum',
  'ws_nails',
  'ws_washer_ghusl',
];
const _femaleSteps = [
  'ws_abdomen',
  'ws_istinja',
  'ws_teeth_nose',
  'ws_wudu',
  'ws_head_f',
  'ws_front',
  'ws_back',
  'ws_rinse',
  'ws_repeat',
  'ws_braids_f',
  'ws_dry',
  'ws_menses_f',
  'ws_minimum',
  'ws_nails',
  'ws_washer_ghusl',
];
const _malePrep = [
  'wp_area',
  'wp_who_m',
  'wp_privacy_m',
  'wp_deceased',
  'wp_hygiene',
  'wp_intention',
];
const _femalePrep = [
  'wp_area',
  'wp_who_f',
  'wp_privacy_f',
  'wp_deceased',
  'wp_jewellery_f',
  'wp_hygiene',
  'wp_intention',
];

Map<String, dynamic> _doc() => jsonDecode(bundledWashingJson()) as Map<String, dynamic>;

GuideModuleContent parseWashing(String json) =>
    GuideModuleParser.parse(json, GuideModuleKind.washing);

void main() {
  final module = parseWashing(bundledWashingJson());

  group('bundled washing.json', () {
    test('parses without errors and is not production-ready', () {
      expect(module.errors, isEmpty);
      expect(module.productionReady, isFalse);
      expect(module.items.every((i) => i.verification == VerificationStatus.draft), isTrue);
      expect(module.equipment.every((e) => e.verification == VerificationStatus.draft), isTrue);
    });

    test('male and female guides follow the approved order exactly', () {
      expect(module.stepsFor(DeceasedGender.male).map((s) => s.id), _maleSteps);
      expect(module.stepsFor(DeceasedGender.female).map((s) => s.id), _femaleSteps);
    });

    test('preparation lists per gender', () {
      expect(module.preparationFor(DeceasedGender.male).map((s) => s.id), _malePrep);
      expect(module.preparationFor(DeceasedGender.female).map((s) => s.id), _femalePrep);
    });

    test('shared procedures are one item reused by both guides (no duplicates)', () {
      final shared = _maleSteps.toSet().intersection(_femaleSteps.toSet());
      for (final id in shared) {
        expect(module.items.where((i) => i.id == id).single.gender, ContentGender.both, reason: id);
      }
    });

    test('every item has title and explanation in all three languages', () {
      for (final item in module.items) {
        for (final l in AppLanguage.values) {
          expect(item.title.has(l), isTrue, reason: '${item.id} title ${l.code}');
          expect(item.explanation.has(l), isTrue, reason: '${item.id} explanation ${l.code}');
          if (item.precautions.availableLanguages.isNotEmpty) {
            expect(item.precautions.has(l), isTrue, reason: '${item.id} precautions ${l.code}');
          }
          for (final ref in item.references) {
            expect(ref.source.has(l), isTrue, reason: '${item.id} ref ${l.code}');
            if (ref.detail.availableLanguages.isNotEmpty) {
              expect(ref.detail.has(l), isTrue, reason: '${item.id} ref detail ${l.code}');
            }
          }
        }
        expect(item.sourceId, isNotNull, reason: '${item.id} must trace to Phase 1');
      }
    });

    test('every equipment item has name and description in all three languages', () {
      for (final e in module.equipment) {
        for (final l in AppLanguage.values) {
          expect(e.name.has(l), isTrue, reason: '${e.id} name ${l.code}');
          expect(e.description.has(l), isTrue, reason: '${e.id} description ${l.code}');
        }
        expect(e.sourceId, startsWith('equip_'), reason: e.id);
      }
    });

    test('only water and covering the awrah are required', () {
      final required = module.equipment.where((e) => e.classification == EquipmentClass.required);
      expect(required.map((e) => e.id).toSet(), {'eq_water', 'eq_cover'});
    });

    test('every referenced illustration is a bundled SVG file', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- assets/illustrations/washing/'));
      for (final item in module.items.where((i) => i.illustrationAsset != null)) {
        final path = item.illustrationAsset!;
        expect(path, startsWith('assets/illustrations/washing/'), reason: item.id);
        expect(File(path).existsSync(), isTrue, reason: '${item.id}: $path missing');
        expect(File(path).readAsStringSync(), startsWith('<svg'), reason: path);
      }
    });
  });

  group('invalid content is rejected safely', () {
    test('bad equipment, wrong category and duplicate IDs are skipped and reported', () {
      final doc = _doc();
      (doc['equipment'] as List).add({
        'id': 'eq_bad',
        'icon': 'x',
        'classification': 'sometimes',
        'ruling': 'sunnah',
        'verification': 'draft',
        'name': {'en': 'Bad'},
      });
      final items = doc['items'] as List;
      items.add({...(items.first as Map), 'id': 'wrong_cat', 'category': 'supplication'});
      items.add({...(items.first as Map)}); // duplicate id
      final parsed = parseWashing(jsonEncode(doc));
      expect(parsed.errors.map((e) => e.itemId), containsAll(<String>['eq_bad', 'wrong_cat']));
      expect(parsed.equipment.any((e) => e.id == 'eq_bad'), isFalse);
      expect(parsed.items.any((e) => e.id == 'wrong_cat'), isFalse);
      expect(parsed.stepsFor(DeceasedGender.male).map((s) => s.id), _maleSteps);
    });

    test('wrong module or schema version throws', () {
      expect(
        () => parseWashing(jsonEncode({..._doc(), 'module': 'shrouding'})),
        throwsFormatException,
      );
      expect(
        () => parseWashing(jsonEncode({..._doc(), 'schemaVersion': 2})),
        throwsFormatException,
      );
    });
  });

  group('approval status', () {
    const production = ContentVisibilityPolicy(allowDrafts: false);
    const review = ContentVisibilityPolicy(allowDrafts: true);

    test('production builds withhold the draft guide entirely', () {
      expect(GuideAvailability.of(module, DeceasedGender.male, production), isA<GuideWithheld>());
    });

    test('review builds show it, flagged as draft', () {
      final a = GuideAvailability.of(module, DeceasedGender.female, review);
      expect(a, isA<GuideAvailable>());
      expect((a as GuideAvailable).isDraft, isTrue);
    });

    test('one step sent back for revision withholds the whole guide (no gaps)', () {
      final doc = _doc();
      final wudu = (doc['items'] as List).cast<Map<String, dynamic>>().firstWhere(
        (i) => i['id'] == 'ws_wudu',
      );
      wudu['verification'] = 'needs_revision';
      final parsed = parseWashing(jsonEncode(doc));
      expect(GuideAvailability.of(parsed, DeceasedGender.male, review), isA<GuideWithheld>());
    });

    test('approved and production-ready content is shown without the draft flag', () {
      final doc = _doc()..['productionReady'] = true;
      for (final i in (doc['items'] as List).cast<Map<String, dynamic>>()) {
        i['verification'] = 'approved';
      }
      final parsed = parseWashing(jsonEncode(doc));
      final a = GuideAvailability.of(parsed, DeceasedGender.male, production);
      expect((a as GuideAvailable).isDraft, isFalse);
    });

    test('a guide with no steps is reported as empty', () {
      final doc = _doc();
      (doc['items'] as List).removeWhere((i) => (i as Map)['category'] == 'washing');
      final parsed = parseWashing(jsonEncode(doc));
      expect(GuideAvailability.of(parsed, DeceasedGender.male, review), isA<GuideEmpty>());
    });
  });

  testWidgets('offline: module loads from the app bundle', (tester) async {
    final loaded = await tester.runAsync(
      () => AssetGuideModuleRepository(GuideModuleKind.washing).load(),
    );
    expect(loaded!.errors, isEmpty);
    expect(loaded.stepsFor(DeceasedGender.male), hasLength(_maleSteps.length));
  });
}
