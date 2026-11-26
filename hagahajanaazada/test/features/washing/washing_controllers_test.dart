import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/guide_module/application/guide_controllers.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_progress_store.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/domain/guide_module_content.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';

GuideModuleContent parseWashing(String json) =>
    GuideModuleParser.parse(json, GuideModuleKind.washing);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final module = parseWashing(bundledWashingJson());
  final maleSteps = module.stepsFor(DeceasedGender.male);
  final femaleSteps = module.stepsFor(DeceasedGender.female);

  GuideController guide(GuideProgressStore store, {DeceasedGender g = DeceasedGender.male}) =>
      GuideController(
        module: GuideModuleKind.washing,
        gender: g,
        steps: g == DeceasedGender.male ? maleSteps : femaleSteps,
        store: store,
      );

  group('GuideController (washing)', () {
    test('Previous / Next stay within bounds; Next on the last step completes', () async {
      final c = guide(InMemoryGuideStore());
      expect(c.isFirst, isTrue);
      await c.previous();
      expect(c.index, 0);
      for (var i = 1; i < c.total; i++) {
        await c.next();
        expect(c.index, i);
      }
      expect(c.isLast, isTrue);
      expect(c.completed, isFalse);
      await c.next();
      expect(c.completed, isTrue);
      expect(c.index, c.total - 1);
    });

    test('progress is saved and restored after a restart', () async {
      final store = InMemoryGuideStore();
      final c = guide(store);
      await c.begin();
      await c.goTo(4);
      final reopened = guide(store);
      await reopened.restore();
      expect(reopened.index, 4);
      expect(reopened.canResume, isTrue);
      expect(reopened.current.id, maleSteps[4].id);
    });

    test('resumes on the same step by ID even if the content order changed', () async {
      final store = InMemoryGuideStore();
      await store.writeProgress(
        GuideModuleKind.washing,
        DeceasedGender.male,
        const GuideProgress(stepIndex: 0, stepId: 'ws_wudu'),
      );
      final c = guide(store);
      await c.restore();
      expect(c.current.id, 'ws_wudu');
    });

    test('an out-of-range saved index is clamped, not a crash', () async {
      final store = InMemoryGuideStore();
      await store.writeProgress(
        GuideModuleKind.washing,
        DeceasedGender.male,
        const GuideProgress(stepIndex: 999),
      );
      final c = guide(store);
      await c.restore();
      expect(c.index, c.total - 1);
    });

    test('restart clears progress and returns to step 1', () async {
      final store = InMemoryGuideStore();
      final c = guide(store);
      await c.goTo(6);
      await c.complete();
      await c.restart();
      expect(c.index, 0);
      expect(c.completed, isFalse);
      expect(c.canResume, isFalse);
      expect(await store.readProgress(GuideModuleKind.washing, DeceasedGender.male), isNull);
    });

    test('male and female progress are kept separately', () async {
      final store = InMemoryGuideStore();
      await guide(store).goTo(3);
      final female = guide(store, g: DeceasedGender.female);
      await female.restore();
      expect(female.index, 0);
      expect(female.canResume, isFalse);
    });
  });

  group('ChecklistController (washing)', () {
    test('toggle, count, persist and reset', () async {
      final store = InMemoryGuideStore();
      final c = ChecklistController(
        module: GuideModuleKind.washing,
        gender: DeceasedGender.male,
        equipment: module.equipment,
        store: store,
      );
      await c.restore();
      expect(c.checkedCount, 0);
      expect(c.requiredReady, isFalse);
      await c.toggle('eq_water');
      await c.toggle('eq_cover');
      expect(c.requiredReady, isTrue);
      await c.toggle('eq_cover');
      expect(c.checkedCount, 1);

      final reopened = ChecklistController(
        module: GuideModuleKind.washing,
        gender: DeceasedGender.male,
        equipment: module.equipment,
        store: store,
      );
      await reopened.restore();
      expect(reopened.isChecked('eq_water'), isTrue);
      await reopened.reset();
      expect(await store.readChecklist(GuideModuleKind.washing, DeceasedGender.male), isEmpty);
    });

    test('ticks for equipment that no longer exists are ignored', () async {
      final store = InMemoryGuideStore();
      await store.writeChecklist(GuideModuleKind.washing, DeceasedGender.male, {
        'eq_water',
        'eq_removed',
      });
      final c = ChecklistController(
        module: GuideModuleKind.washing,
        gender: DeceasedGender.male,
        equipment: module.equipment,
        store: store,
      );
      await c.restore();
      expect(c.checkedCount, 1);
    });
  });

  group('SharedPreferencesGuideStore', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('round-trips progress and checklist', () async {
      final store = SharedPreferencesGuideStore();
      await store.writeProgress(
        GuideModuleKind.washing,
        DeceasedGender.female,
        const GuideProgress(stepIndex: 3, completed: true, stepId: 'ws_wudu'),
      );
      await store.writeChecklist(GuideModuleKind.washing, DeceasedGender.female, {'eq_water'});
      final fresh = SharedPreferencesGuideStore();
      expect(
        await fresh.readProgress(GuideModuleKind.washing, DeceasedGender.female),
        const GuideProgress(stepIndex: 3, completed: true, stepId: 'ws_wudu'),
      );
      expect(await fresh.readChecklist(GuideModuleKind.washing, DeceasedGender.female), {
        'eq_water',
      });
      expect(await fresh.readProgress(GuideModuleKind.washing, DeceasedGender.male), isNull);
    });

    test('a corrupted saved value starts over instead of crashing', () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesGuideStore.progressKey(GuideModuleKind.washing, DeceasedGender.male):
            '{not json',
      });
      expect(
        await SharedPreferencesGuideStore().readProgress(
          GuideModuleKind.washing,
          DeceasedGender.male,
        ),
        isNull,
      );
    });
  });
}
