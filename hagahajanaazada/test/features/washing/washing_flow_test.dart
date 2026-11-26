import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/localization/language_preference_store.dart';
import 'package:hagahajanaazada/core/widgets/directional_icons.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_progress_store.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/domain/guide_module_content.dart';

import '../../helpers/test_app.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final scrollable = find.byType(Scrollable).last;
    try {
      await tester.scrollUntilVisible(finder, 300, scrollable: scrollable, maxScrolls: 80);
    } on StateError {
      await tester.scrollUntilVisible(finder, -300, scrollable: scrollable, maxScrolls: 80);
    }
  }
  await tester.ensureVisible(finder.first);
  await tester.pumpAndSettle();
}

/// Returns from step mode to Quick Reference and scrolls to the top, where
/// the progress card is (the list itself opens at the current step).
Future<void> _backToList(WidgetTester tester) async {
  await _tap(tester, _key('step-list'));
  await tester.drag(_key('quick-reference-list'), const Offset(0, 20000));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Lets real asset I/O (illustration files) finish, then rebuilds. Polls
/// until an illustration or its placeholder appears (max ~5 s), so the test
/// does not depend on machine speed.
Future<void> _settleAssets(WidgetTester tester) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    if (_key('illustration-svg').evaluate().isNotEmpty ||
        _key('illustration-placeholder').evaluate().isNotEmpty) {
      break;
    }
  }
  await tester.pumpAndSettle();
}

/// Reads a Text by key, scrolling back up if a lazy list disposed it.
String _text(WidgetTester tester, String key) => tester.widget<Text>(_key(key)).data!;

Future<String> _textScrolled(WidgetTester tester, String key) async {
  if (_key(key).evaluate().isEmpty) {
    await tester.scrollUntilVisible(_key(key), -200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
  }
  return _text(tester, key);
}

final _module = parseWashing(bundledWashingJson());
String _title(String id, AppLanguage l) => _module.items.firstWhere((i) => i.id == id).title.of(l)!;

Future<void> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  GuideProgressStore? store,
  GuideModuleRepository? repository,
  ContentVisibilityPolicy policy = const ContentVisibilityPolicy(allowDrafts: true),
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) => pumpHagaha(
  tester,
  store: InMemoryLanguageStore(language),
  guideStore: store,
  moduleOverrides: [if (repository != null) repository as FakeModuleRepository],
  policy: policy,
  size: size,
  textScale: textScale,
);

Future<void> _openModule(WidgetTester tester, DeceasedGender g) async {
  await _tap(tester, _key('module-washing'));
  await _tap(tester, _key('gender-${g.key}'));
}

Future<void> _openSteps(WidgetTester tester) => _tap(tester, _key('guide-primary'));

GuideModuleContent parseWashing(String json) =>
    GuideModuleParser.parse(json, GuideModuleKind.washing);

void main() {
  group('gender selection', () {
    testWidgets('male and female open their own guides', (tester) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.male);
      expect(find.text('Washing a deceased man'), findsOneWidget);
      expect(_key('module-draft-banner'), findsOneWidget);
      await _openSteps(tester);
      expect(_text(tester, 'step-counter'), 'Step 1 of 13');

      await tester.pumpWidget(const SizedBox());
      await _pump(tester);
      await _openModule(tester, DeceasedGender.female);
      expect(find.text('Washing a deceased woman'), findsOneWidget);
      await _openSteps(tester);
      expect(_text(tester, 'step-counter'), 'Step 1 of 15');
    });

    testWidgets('every module opens directly from Home', (tester) async {
      await _pump(tester);
      for (final (key, title) in [
        ('module-washing', 'Washing a deceased man'),
        ('module-shrouding', 'Shrouding a deceased man'),
        ('module-prayer', 'Janazah prayer for a man'),
      ]) {
        await _tap(tester, _key(key));
        expect(_text(tester, 'module-title'), title, reason: key);
        await _tap(tester, find.byType(DirectionalBackButton));
      }
      await _tap(tester, _key('module-duas'));
      expect(_key('library-gender'), findsOneWidget);
    });
  });

  group('equipment checklist', () {
    testWidgets('ticking updates the count, persists, and can be reset', (tester) async {
      final store = InMemoryGuideStore();
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.male);
      final total = _module.equipment.length;
      await _tap(tester, _key('section-materials'));
      expect(_text(tester, 'equipment-progress'), '0 of $total ready');
      expect(_key('equipment-section-required'), findsOneWidget);

      await _tap(tester, _key('equip-eq_water'));
      await _tap(tester, _key('equip-eq_sidr'));
      expect(await _textScrolled(tester, 'equipment-progress'), '2 of $total ready');
      expect(store.checklists[(GuideModuleKind.washing, DeceasedGender.male)], {
        'eq_water',
        'eq_sidr',
      });

      await _tap(tester, _key('equip-eq_sidr'));
      expect(await _textScrolled(tester, 'equipment-progress'), '1 of $total ready');

      // The section header shows the same live count.
      expect(find.text('1 of $total ready'), findsWidgets);

      await _tap(tester, _key('checklist-reset'));
      expect(await _textScrolled(tester, 'equipment-progress'), '0 of $total ready');
      expect(store.checklists[(GuideModuleKind.washing, DeceasedGender.male)], isEmpty);
      await _reveal(tester, _key('equipment-section-practical'));
      expect(_key('equipment-section-practical'), findsOneWidget);
    });
  });

  testWidgets('preparation shows the gender-specific topics', (tester) async {
    await _pump(tester);
    await _openModule(tester, DeceasedGender.female);
    await _tap(tester, _key('section-preparation'));
    await _reveal(tester, _key('prep-wp_who_f'));
    expect(_key('prep-wp_who_f'), findsOneWidget);
    expect(_key('prep-wp_who_m'), findsNothing);
    await _reveal(tester, _key('prep-wp_jewellery_f'));
    expect(_key('prep-wp_jewellery_f'), findsOneWidget);
  });

  group('step-by-step guide', () {
    testWidgets('every male step appears in the approved order', (tester) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      final steps = _module.stepsFor(DeceasedGender.male);
      for (var i = 0; i < steps.length; i++) {
        expect(_text(tester, 'step-title'), steps[i].title.of(AppLanguage.english), reason: '$i');
        expect(_text(tester, 'step-counter'), 'Step ${i + 1} of ${steps.length}');
        if (i < steps.length - 1) await _tap(tester, _key('step-next'));
      }
    });

    testWidgets('Previous / Next, ruling, precautions and references', (tester) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      final prev = tester.widget<OutlinedButton>(_key('step-prev'));
      expect(prev.onPressed, isNull, reason: 'Previous is disabled on step 1');

      await _tap(tester, _key('step-next'));
      expect(_text(tester, 'step-title'), _title('ws_istinja', AppLanguage.english));
      expect(find.text('Obligatory'), findsOneWidget);
      expect(_key('precautions-ws_istinja'), findsOneWidget);
      await _tap(tester, _key('refs-toggle-ws_istinja'));
      expect(_key('refs-ws_istinja'), findsOneWidget);

      await _tap(tester, _key('step-prev'));
      expect(_text(tester, 'step-title'), _title('ws_abdomen', AppLanguage.english));
    });

    testWidgets('female guide includes braiding and the menstruation note', (tester) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.female);
      await _openSteps(tester);
      final titles = <String>[];
      for (var i = 0; i < 15; i++) {
        titles.add(_text(tester, 'step-title'));
        if (i < 14) await _tap(tester, _key('step-next'));
      }
      expect(titles, contains(_title('ws_braids_f', AppLanguage.english)));
      expect(titles, contains(_title('ws_menses_f', AppLanguage.english)));
      expect(titles, isNot(contains(_title('ws_head_m', AppLanguage.english))));
    });
  });

  group('progress', () {
    testWidgets('resume from the last viewed step, also after an app restart', (tester) async {
      final store = InMemoryGuideStore();
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      await _tap(tester, _key('step-next'));
      await _tap(tester, _key('step-next'));
      await _backToList(tester);
      expect(find.text('Resume at step 3'), findsOneWidget);
      expect(_text(tester, 'guide-progress-text'), 'Step 3 of 13');
      expect(
        store.progress[(GuideModuleKind.washing, DeceasedGender.male)]!.stepId,
        'ws_teeth_nose',
      );

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.male);
      expect(find.text('Resume at step 3'), findsOneWidget);
      await _openSteps(tester);
      expect(_text(tester, 'step-title'), _title('ws_teeth_nose', AppLanguage.english));
    });

    testWidgets('restart (with confirmation) goes back to step 1', (tester) async {
      final store = InMemoryGuideStore();
      await store.writeProgress(
        GuideModuleKind.washing,
        DeceasedGender.male,
        const GuideProgress(stepIndex: 5, stepId: 'ws_front'),
      );
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.male);
      expect(find.text('Resume at step 6'), findsOneWidget);
      await _tap(tester, _key('guide-restart'));
      await _tap(tester, _key('restart-confirm'));
      expect(find.text('Start the guide'), findsOneWidget);
      expect(store.progress[(GuideModuleKind.washing, DeceasedGender.male)], isNull);
    });

    testWidgets('finishing shows completion and leads to shrouding for the same gender', (
      tester,
    ) async {
      for (final g in DeceasedGender.values) {
        final store = InMemoryGuideStore();
        final last = _module.stepsFor(g).last;
        await store.writeProgress(
          GuideModuleKind.washing,
          g,
          GuideProgress(stepIndex: _module.stepsFor(g).length - 1, stepId: last.id),
        );
        await tester.pumpWidget(const SizedBox());
        await _pump(tester, store: store);
        await _openModule(tester, g);
        await _openSteps(tester);
        expect(find.text('Finish'), findsOneWidget);
        await _tap(tester, _key('step-next'));
        expect(_key('completion-title'), findsOneWidget);
        expect(store.progress[(GuideModuleKind.washing, g)]!.completed, isTrue);

        await _tap(tester, _key('continue-next-module'));
        expect(
          _text(tester, 'module-title'),
          g == DeceasedGender.male ? 'Shrouding a deceased man' : 'Shrouding a deceased woman',
        );
      }
    });

    testWidgets('after completion the overview shows the completed badge', (tester) async {
      final store = InMemoryGuideStore();
      await store.writeProgress(
        GuideModuleKind.washing,
        DeceasedGender.male,
        const GuideProgress(stepIndex: 12, stepId: 'ws_washer_ghusl'),
      );
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      await _tap(tester, _key('step-next'));
      await _tap(tester, _key('completion-overview'));
      await tester.drag(_key('quick-reference-list'), const Offset(0, 20000));
      await tester.pumpAndSettle();
      expect(_key('guide-completed-badge'), findsOneWidget);
      expect(find.text('Review the guide again'), findsOneWidget);
    });
  });

  group('languages and RTL', () {
    testWidgets('step titles come from content in Somali and Arabic', (tester) async {
      await _pump(tester, language: AppLanguage.somali);
      await _openModule(tester, DeceasedGender.male);
      expect(find.text('Maydhista ninka dhintay'), findsOneWidget);
      await _openSteps(tester);
      expect(_text(tester, 'step-title'), _title('ws_abdomen', AppLanguage.somali));

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, language: AppLanguage.arabic);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      expect(_text(tester, 'step-title'), _title('ws_abdomen', AppLanguage.arabic));
    });

    testWidgets('Arabic mirrors the layout: Next on the left, Previous on the right', (
      tester,
    ) async {
      await _pump(tester, language: AppLanguage.arabic);
      await _openModule(tester, DeceasedGender.female);
      await _openSteps(tester);
      expect(directionAt(tester, _key('step-title')), TextDirection.rtl);
      expect(
        tester.getCenter(_key('step-next')).dx,
        lessThan(tester.getCenter(_key('step-prev')).dx),
      );
      expect(tester.getCenter(find.byType(DirectionalBackButton)).dx, greaterThan(390 / 2));
    });
  });

  group('missing or unapproved content', () {
    Map<String, dynamic> doc() => jsonDecode(bundledWashingJson()) as Map<String, dynamic>;
    Map<String, dynamic> item(Map<String, dynamic> d, String id) =>
        (d['items'] as List).cast<Map<String, dynamic>>().firstWhere((i) => i['id'] == id);

    testWidgets('real illustration loads; a missing one shows the labelled placeholder', (
      tester,
    ) async {
      final d = doc();
      item(d, 'ws_istinja')['illustration'] = 'assets/illustrations/washing/does_not_exist.svg';
      await _pump(tester, repository: FakeModuleRepository.washing(jsonEncode(d)));
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      await _settleAssets(tester);
      expect(_key('illustration-placeholder'), findsNothing, reason: 'the real asset should load');
      expect(_key('illustration-svg'), findsOneWidget);
      expect(_key('illustration-draft'), findsOneWidget);
      await _tap(tester, _key('step-next'));
      await _settleAssets(tester);
      expect(_key('illustration-placeholder'), findsOneWidget);
    });

    testWidgets('missing Somali explanation shows a notice, never another language', (
      tester,
    ) async {
      final d = doc();
      (item(d, 'ws_abdomen')['explanation'] as Map).remove('so');
      await _pump(
        tester,
        language: AppLanguage.somali,
        repository: FakeModuleRepository.washing(jsonEncode(d)),
      );
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      expect(_key('explanation-missing-ws_abdomen'), findsOneWidget);
      final english = item(d, 'ws_abdomen')['explanation']['en'] as String;
      expect(find.text(english), findsNothing);
    });

    testWidgets('production policy withholds the draft guide and preparation', (tester) async {
      await _pump(tester, policy: const ContentVisibilityPolicy(allowDrafts: false));
      await _openModule(tester, DeceasedGender.male);
      expect(_key('guide-withheld'), findsOneWidget);
      expect(_key('guide-primary'), findsNothing);
      await _tap(tester, _key('section-preparation'));
      expect(_key('prep-withheld-wp_area'), findsOneWidget);
    });

    testWidgets('invalid items are hidden and the user is told', (tester) async {
      final d = doc();
      (d['items'] as List).add({...item(d, 'ws_wudu'), 'id': 'ws_broken', 'ruling': 'maybe'});
      await _pump(tester, repository: FakeModuleRepository.washing(jsonEncode(d)));
      await _openModule(tester, DeceasedGender.male);
      expect(_key('module-invalid-content'), findsOneWidget);
      await _openSteps(tester);
      expect(_text(tester, 'step-counter'), 'Step 1 of 13');
    });
  });

  group('responsive layouts', () {
    const sizes = [Size(320, 568), Size(360, 640), Size(430, 932)];
    for (final language in AppLanguage.values) {
      for (final size in sizes) {
        testWidgets('${language.code} ${size.width.toInt()}×${size.height.toInt()} at 200% text', (
          tester,
        ) async {
          await _pump(tester, language: language, size: size, textScale: 2.0);
          await _openModule(tester, DeceasedGender.female);
          await _tap(tester, _key('section-materials'));
          await _tap(tester, _key('section-preparation'));
          await _tap(tester, _key('expand-all'));
          await tester.drag(find.byType(ListView).first, const Offset(0, -30000));
          await tester.pumpAndSettle();
          await tester.drag(find.byType(ListView).first, const Offset(0, 60000));
          await tester.pumpAndSettle();
          await _openSteps(tester);
          for (var i = 0; i < 3; i++) {
            await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -3000));
            await tester.pumpAndSettle();
            await _tap(tester, _key('step-next'));
          }
          final error = tester.takeException();
          if (error is FlutterError) debugPrint(error.toStringDeep());
          expect(error, isNull);
        });
      }
    }
  });

  testWidgets('offline: both guides work with all network access blocked', (tester) async {
    HttpOverrides.global = _NoNetwork();
    addTearDown(() => HttpOverrides.global = null);
    for (final g in DeceasedGender.values) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester);
      await _openModule(tester, g);
      await _openSteps(tester);
      expect(_text(tester, 'step-title'), _title('ws_abdomen', AppLanguage.english));
    }
  });
}

class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw StateError('Network access attempted while offline');
}
