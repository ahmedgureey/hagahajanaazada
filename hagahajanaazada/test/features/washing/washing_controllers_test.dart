import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/washing/application/washing_controllers.dart';
import 'package:hagahajanaazada/features/washing/data/washing_progress_store.dart';
import 'package:hagahajanaazada/features/washing/data/washing_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final module = WashingContentParser.parse(bundledWashingJson());
  final maleSteps = module.stepsFor(DeceasedGender.male);
  final femaleSteps = module.stepsFor(DeceasedGender.female);

  WashingGuideController guide(
    WashingProgressStore store, {
    DeceasedGender g = DeceasedGender.male,
  }) => WashingGuideController(
    gender: g,
    steps: g == DeceasedGender.male ? maleSteps : femaleSteps,
    store: store,
  );

  group('WashingGuideController', () {
    test('Previous / Next stay within bounds; Next on the last step completes', () async {
      final c = guide(InMemoryWashingStore());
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
      final store = InMemoryWashingStore();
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
      final store = InMemoryWashingStore();
      await store.writeProgress(
        DeceasedGender.male,
        const WashingProgress(stepIndex: 0, stepId: 'ws_wudu'),
      );
      final c = guide(store);
      await c.restore();
      expect(c.current.id, 'ws_wudu');
    });

    test('an out-of-range saved index is clamped, not a crash', () async {
      final store = InMemoryWashingStore();
      await store.writeProgress(DeceasedGender.male, const WashingProgress(stepIndex: 999));
      final c = guide(store);
      await c.restore();
      expect(c.index, c.total - 1);
    });

    test('restart clears progress and returns to step 1', () async {
      final store = InMemoryWashingStore();
      final c = guide(store);
      await c.goTo(6);
      await c.complete();
      await c.restart();
      expect(c.index, 0);
      expect(c.completed, isFalse);
      expect(c.canResume, isFalse);
      expect(await store.readProgress(DeceasedGender.male), isNull);
    });

    test('male and female progress are kept separately', () async {
      final store = InMemoryWashingStore();
      await guide(store).goTo(3);
      final female = guide(store, g: DeceasedGender.female);
      await female.restore();
      expect(female.index, 0);
      expect(female.canResume, isFalse);
    });
  });

  group('EquipmentChecklistController', () {
    test('toggle, count, persist and reset', () async {
      final store = InMemoryWashingStore();
      final c = EquipmentChecklistController(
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

      final reopened = EquipmentChecklistController(
        gender: DeceasedGender.male,
        equipment: module.equipment,
        store: store,
      );
      await reopened.restore();
      expect(reopened.isChecked('eq_water'), isTrue);
      await reopened.reset();
      expect(await store.readChecklist(DeceasedGender.male), isEmpty);
    });

    test('ticks for equipment that no longer exists are ignored', () async {
      final store = InMemoryWashingStore();
      await store.writeChecklist(DeceasedGender.male, {'eq_water', 'eq_removed'});
      final c = EquipmentChecklistController(
        gender: DeceasedGender.male,
        equipment: module.equipment,
        store: store,
      );
      await c.restore();
      expect(c.checkedCount, 1);
    });
  });

  group('SharedPreferencesWashingStore', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('round-trips progress and checklist', () async {
      final store = SharedPreferencesWashingStore();
      await store.writeProgress(
        DeceasedGender.female,
        const WashingProgress(stepIndex: 3, completed: true, stepId: 'ws_wudu'),
      );
      await store.writeChecklist(DeceasedGender.female, {'eq_water'});
      final fresh = SharedPreferencesWashingStore();
      expect(
        await fresh.readProgress(DeceasedGender.female),
        const WashingProgress(stepIndex: 3, completed: true, stepId: 'ws_wudu'),
      );
      expect(await fresh.readChecklist(DeceasedGender.female), {'eq_water'});
      expect(await fresh.readProgress(DeceasedGender.male), isNull);
    });

    test('a corrupted saved value starts over instead of crashing', () async {
      SharedPreferences.setMockInitialValues({
        SharedPreferencesWashingStore.progressKey(DeceasedGender.male): '{not json',
      });
      expect(await SharedPreferencesWashingStore().readProgress(DeceasedGender.male), isNull);
    });
  });
}
