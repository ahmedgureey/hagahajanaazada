import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';
import 'package:hagahajanaazada/features/guide_module/application/guide_controllers.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_progress_store.dart';
import 'package:hagahajanaazada/features/guide_module/domain/guide_module_content.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';

/// Approved order (Phase 1, sections 05/06). If the scholar changes the
/// sequence, update shrouding.json AND these lists together.
const _maleSteps = ['ss_lay_m', 'ss_place', 'ss_wrap', 'ss_tie', 'ss_ihram'];
const _femaleSteps = [
  'ss_lay_f',
  'ss_place',
  'ss_izar_f',
  'ss_qamis_f',
  'ss_khimar_f',
  'ss_wrap',
  'ss_tie',
  'ss_ihram',
];
const _malePrep = ['sp_rulings_m', 'sp_area', 'sp_privacy', 'sp_cut'];
const _femalePrep = ['sp_rulings_f', 'sp_area', 'sp_privacy', 'sp_who_f', 'sp_cut'];

GuideModuleContent _parse(String json) => GuideModuleParser.parse(json, GuideModuleKind.shrouding);
Map<String, dynamic> _doc() => jsonDecode(bundledShroudingJson()) as Map<String, dynamic>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final module = _parse(bundledShroudingJson());

  group('bundled shrouding.json', () {
    test('parses without errors, all drafts, not production-ready', () {
      expect(module.errors, isEmpty);
      expect(module.productionReady, isFalse);
      expect(module.items.every((i) => i.verification == VerificationStatus.draft), isTrue);
      expect(module.equipment.every((e) => e.verification == VerificationStatus.draft), isTrue);
    });

    test('male and female guides follow the approved order exactly', () {
      expect(module.stepsFor(DeceasedGender.male).map((s) => s.id), _maleSteps);
      expect(module.stepsFor(DeceasedGender.female).map((s) => s.id), _femaleSteps);
    });

    test('preparation per gender', () {
      expect(module.preparationFor(DeceasedGender.male).map((s) => s.id), _malePrep);
      expect(module.preparationFor(DeceasedGender.female).map((s) => s.id), _femalePrep);
    });

    test('cloth pieces per gender: 3 sheets for a man, 5 pieces for a woman', () {
      int recommendedPieces(DeceasedGender g) => module
          .equipmentFor(g)
          .where(
            (e) => e.kind == MaterialKind.cloth && e.classification == EquipmentClass.recommended,
          )
          .fold(0, (sum, e) => sum + (e.quantity ?? 1));
      expect(recommendedPieces(DeceasedGender.male), 3);
      expect(recommendedPieces(DeceasedGender.female), 5);
      final femaleCloth = module
          .equipmentFor(DeceasedGender.female)
          .where((e) => e.kind == MaterialKind.cloth)
          .map((e) => e.id);
      expect(femaleCloth, containsAll(['sm_izar_f', 'sm_qamis_f', 'sm_khimar_f', 'sm_lifafa_f']));
      expect(femaleCloth, isNot(contains('sm_lifafa_m')));
    });

    test('obligatory vs recommended materials are distinguished', () {
      final required = module.equipment.where((e) => e.classification == EquipmentClass.required);
      expect(required.map((e) => e.id), ['sm_min_garment']);
      expect(required.single.ruling, Ruling.wajib);
      expect(
        module.equipment.firstWhere((e) => e.id == 'sm_extra_m').classification,
        EquipmentClass.optional,
      );
    });

    test('no cloth measurements are stated anywhere in the content', () {
      final raw = bundledShroudingJson();
      expect(RegExp(r'\d+\s?(cm|m|metre|meter|inch|سم|متر)\b').hasMatch(raw), isFalse);
    });

    test('every item and material has all three languages and a Phase 1 source', () {
      for (final item in module.items) {
        for (final l in AppLanguage.values) {
          expect(item.title.has(l), isTrue, reason: '${item.id} title ${l.code}');
          expect(item.explanation.has(l), isTrue, reason: '${item.id} explanation ${l.code}');
          if (item.precautions.availableLanguages.isNotEmpty) {
            expect(item.precautions.has(l), isTrue, reason: '${item.id} precautions ${l.code}');
          }
          for (final ref in item.references) {
            expect(ref.source.has(l), isTrue, reason: '${item.id} ref ${l.code}');
          }
        }
        expect(item.sourceId, isNotNull, reason: item.id);
      }
      for (final e in module.equipment) {
        for (final l in AppLanguage.values) {
          expect(e.name.has(l), isTrue, reason: '${e.id} name ${l.code}');
          expect(e.description.has(l), isTrue, reason: '${e.id} description ${l.code}');
        }
        expect(e.sourceId, isNotNull, reason: e.id);
      }
    });

    test('every referenced illustration is a bundled SVG', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- assets/illustrations/shrouding/'));
      final paths = {
        ...module.items.map((i) => i.illustrationAsset),
        ...module.equipment.map((e) => e.illustrationAsset),
      }.whereType<String>();
      expect(paths, isNotEmpty);
      for (final path in paths) {
        expect(path, startsWith('assets/illustrations/shrouding/'));
        expect(File(path).existsSync(), isTrue, reason: path);
        expect(File(path).readAsStringSync(), startsWith('<svg'), reason: path);
      }
    });
  });

  group('validation and approval', () {
    test('wrong module name, items of another module and bad quantity are rejected', () {
      expect(() => _parse(jsonEncode({..._doc(), 'module': 'washing'})), throwsFormatException);
      final doc = _doc();
      (doc['items'] as List).add({
        ...(doc['items'] as List).first as Map,
        'id': 'x',
        'category': 'washing',
      });
      (doc['equipment'] as List).add({
        ...(doc['equipment'] as List).first as Map,
        'id': 'q',
        'quantity': 0,
      });
      final parsed = _parse(jsonEncode(doc));
      expect(parsed.errors.map((e) => e.itemId), containsAll(<String>['x', 'q']));
      expect(parsed.stepsFor(DeceasedGender.male).map((s) => s.id), _maleSteps);
    });

    test('production withholds the draft guide; review shows it as draft', () {
      expect(
        GuideAvailability.of(
          module,
          DeceasedGender.female,
          const ContentVisibilityPolicy(allowDrafts: false),
        ),
        isA<GuideWithheld>(),
      );
      final review = GuideAvailability.of(
        module,
        DeceasedGender.female,
        const ContentVisibilityPolicy(allowDrafts: true),
      );
      expect((review as GuideAvailable).isDraft, isTrue);
    });
  });

  group('progress storage', () {
    test('shrouding and washing progress are kept apart, per gender', () async {
      final store = InMemoryGuideStore();
      final shrouding = GuideController(
        module: GuideModuleKind.shrouding,
        gender: DeceasedGender.female,
        steps: module.stepsFor(DeceasedGender.female),
        store: store,
      );
      await shrouding.goTo(3);
      expect(await store.readProgress(GuideModuleKind.washing, DeceasedGender.female), isNull);
      expect(await store.readProgress(GuideModuleKind.shrouding, DeceasedGender.male), isNull);
      expect(
        (await store.readProgress(GuideModuleKind.shrouding, DeceasedGender.female))!.stepId,
        'ss_qamis_f',
      );
    });

    test('checklist only contains the gender\'s own materials', () async {
      final store = InMemoryGuideStore();
      final male = ChecklistController(
        module: GuideModuleKind.shrouding,
        gender: DeceasedGender.male,
        equipment: module.equipmentFor(DeceasedGender.male),
        store: store,
      );
      expect(male.equipment.any((e) => e.id == 'sm_khimar_f'), isFalse);
      expect(male.clothPieces.map((e) => e.id), ['sm_min_garment', 'sm_lifafa_m', 'sm_extra_m']);
    });

    test('SharedPreferences keys are namespaced by module', () async {
      SharedPreferences.setMockInitialValues({});
      final store = SharedPreferencesGuideStore();
      await store.writeProgress(
        GuideModuleKind.shrouding,
        DeceasedGender.male,
        const GuideProgress(stepIndex: 1, stepId: 'ss_place'),
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('shrouding.progress.v1.male'), contains('ss_place'));
      expect(prefs.getString('washing.progress.v1.male'), isNull);
    });
  });

  testWidgets('offline: module loads from the app bundle', (tester) async {
    final loaded = await tester.runAsync(
      () => AssetGuideModuleRepository(GuideModuleKind.shrouding).load(),
    );
    expect(loaded!.errors, isEmpty);
    expect(loaded.stepsFor(DeceasedGender.female), hasLength(_femaleSteps.length));
  });
}
