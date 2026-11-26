import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/localization/language_preference_store.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_progress_store.dart';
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

String _text(WidgetTester tester, String key) => tester.widget<Text>(_key(key)).data!;

Future<String> _textScrolled(WidgetTester tester, String key) async {
  if (_key(key).evaluate().isEmpty) {
    await tester.scrollUntilVisible(_key(key), -200, scrollable: find.byType(Scrollable).last);
    await tester.pumpAndSettle();
  }
  return _text(tester, key);
}

final _module = GuideModuleParser.parse(bundledShroudingJson(), GuideModuleKind.shrouding);
String _title(String id, AppLanguage l) => _module.items.firstWhere((i) => i.id == id).title.of(l)!;

Future<void> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  GuideProgressStore? store,
  String? json,
  ContentVisibilityPolicy policy = const ContentVisibilityPolicy(allowDrafts: true),
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) => pumpHagaha(
  tester,
  store: InMemoryLanguageStore(language),
  guideStore: store,
  moduleOverrides: [if (json != null) FakeModuleRepository.shrouding(json)],
  policy: policy,
  size: size,
  textScale: textScale,
);

/// Home → gender → guide → "Shrouding" tile.
Future<void> _openModule(WidgetTester tester, DeceasedGender g) async {
  await _tap(tester, _key('module-shrouding'));
  await _tap(tester, _key('gender-${g.key}'));
}

Future<void> _openSteps(WidgetTester tester) => _tap(tester, _key('guide-primary'));

void main() {
  group('gender-specific guides', () {
    testWidgets('male and female each open their own shrouding guide', (tester) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.male);
      expect(_text(tester, 'module-title'), 'Shrouding a deceased man');
      expect(_key('module-draft-banner'), findsOneWidget);
      await _openSteps(tester);
      expect(_text(tester, 'step-counter'), 'Step 1 of 5');
      expect(_text(tester, 'step-gender'), 'Male');

      await tester.pumpWidget(const SizedBox());
      await _pump(tester);
      await _openModule(tester, DeceasedGender.female);
      expect(_text(tester, 'module-title'), 'Shrouding a deceased woman');
      await _openSteps(tester);
      expect(_text(tester, 'step-counter'), 'Step 1 of 8');
      expect(_text(tester, 'step-gender'), 'Female');
    });

    testWidgets('every female step appears in the approved order', (tester) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.female);
      await _openSteps(tester);
      final steps = _module.stepsFor(DeceasedGender.female);
      for (var i = 0; i < steps.length; i++) {
        expect(_text(tester, 'step-title'), steps[i].title.of(AppLanguage.english), reason: '$i');
        if (i < steps.length - 1) await _tap(tester, _key('step-next'));
      }
    });
  });

  group('materials and cloth pieces', () {
    testWidgets('man: 3 recommended sheets, obligatory garment, permitted extras', (tester) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.male);
      await _tap(tester, _key('section-materials'));
      expect(_key('cloth-summary'), findsOneWidget);
      expect(_text(tester, 'cloth-summary-count'), '3 recommended pieces');
      await _reveal(tester, _key('equipment-section-required'));
      await _reveal(tester, _key('equip-sm_min_garment'));
      await _reveal(tester, _key('equip-qty-sm_lifafa_m'));
      expect(_text(tester, 'equip-qty-sm_lifafa_m'), '×3');
      await _reveal(tester, _key('equipment-section-optional'));
      expect(_key('equip-sm_khimar_f'), findsNothing);
    });

    testWidgets('woman: 5 recommended pieces including izār, shirt, khimār', (tester) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.female);
      await _tap(tester, _key('section-materials'));
      expect(_text(tester, 'cloth-summary-count'), '5 recommended pieces');
      for (final id in ['sm_izar_f', 'sm_qamis_f', 'sm_khimar_f', 'sm_lifafa_f']) {
        await _reveal(tester, _key('equip-$id'));
        expect(_key('equip-$id'), findsOneWidget, reason: id);
      }
      expect(_key('equip-sm_lifafa_m'), findsNothing);
    });

    testWidgets('checklist persists separately from washing', (tester) async {
      final store = InMemoryGuideStore();
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.female);
      await _tap(tester, _key('section-materials'));
      final total = _module.equipmentFor(DeceasedGender.female).length;
      expect(_text(tester, 'equipment-progress'), '0 of $total ready');
      await _tap(tester, _key('equip-sm_min_garment'));
      await _tap(tester, _key('equip-sm_hanut'));
      expect(await _textScrolled(tester, 'equipment-progress'), '2 of $total ready');
      expect(store.checklists[(GuideModuleKind.shrouding, DeceasedGender.female)], {
        'sm_min_garment',
        'sm_hanut',
      });
      expect(store.checklists[(GuideModuleKind.washing, DeceasedGender.female)], isNull);
      await _tap(tester, _key('checklist-reset'));
      expect(await _textScrolled(tester, 'equipment-progress'), '0 of $total ready');
    });
  });

  testWidgets('preparation shows the gender-specific topics', (tester) async {
    await _pump(tester);
    await _openModule(tester, DeceasedGender.female);
    await _tap(tester, _key('section-preparation'));
    expect(_key('prep-sp_rulings_f'), findsOneWidget);
    await _reveal(tester, _key('prep-sp_who_f'));
    expect(_key('prep-sp_rulings_m'), findsNothing);
  });

  group('progress', () {
    testWidgets('resume after an app restart, then restart the guide', (tester) async {
      final store = InMemoryGuideStore();
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.female);
      await _openSteps(tester);
      for (var i = 0; i < 3; i++) {
        await _tap(tester, _key('step-next'));
      }
      await _backToList(tester);
      expect(find.text('Resume at step 4'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.female);
      expect(find.text('Resume at step 4'), findsOneWidget);
      await _openSteps(tester);
      expect(_text(tester, 'step-title'), _title('ss_qamis_f', AppLanguage.english));

      await _backToList(tester);
      await _tap(tester, _key('guide-restart'));
      await _tap(tester, _key('restart-confirm'));
      expect(find.text('Start the guide'), findsOneWidget);
      expect(store.progress[(GuideModuleKind.shrouding, DeceasedGender.female)], isNull);
    });

    testWidgets('completion leads to the Janazah prayer for the same gender', (tester) async {
      for (final g in DeceasedGender.values) {
        final steps = _module.stepsFor(g);
        final store = InMemoryGuideStore();
        await store.writeProgress(
          GuideModuleKind.shrouding,
          g,
          GuideProgress(stepIndex: steps.length - 1, stepId: steps.last.id),
        );
        await tester.pumpWidget(const SizedBox());
        await _pump(tester, store: store);
        await _openModule(tester, g);
        await _openSteps(tester);
        await _tap(tester, _key('step-next'));
        expect(_text(tester, 'completion-title'), 'Shrouding guide completed');
        expect(find.text('Continue to the Janazah prayer'), findsOneWidget);
        await _tap(tester, _key('continue-next-module'));
        expect(
          _text(tester, 'module-title'),
          g == DeceasedGender.male ? 'Janazah prayer for a man' : 'Janazah prayer for a woman',
        );
      }
    });
  });

  group('languages and RTL', () {
    testWidgets('Somali and Arabic titles come from content', (tester) async {
      await _pump(tester, language: AppLanguage.somali);
      await _openModule(tester, DeceasedGender.male);
      expect(_text(tester, 'module-title'), 'Kafanta ninka dhintay');
      await _openSteps(tester);
      expect(_text(tester, 'step-title'), _title('ss_lay_m', AppLanguage.somali));

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, language: AppLanguage.arabic);
      await _openModule(tester, DeceasedGender.female);
      await _openSteps(tester);
      expect(_text(tester, 'step-title'), _title('ss_lay_f', AppLanguage.arabic));
      expect(directionAt(tester, _key('step-title')), TextDirection.rtl);
      expect(
        tester.getCenter(_key('step-next')).dx,
        lessThan(tester.getCenter(_key('step-prev')).dx),
      );
    });
  });

  group('missing or unapproved content', () {
    Map<String, dynamic> doc() => jsonDecode(bundledShroudingJson()) as Map<String, dynamic>;

    testWidgets('a step without an approved illustration shows the placeholder', (tester) async {
      final store = InMemoryGuideStore();
      await store.writeProgress(
        GuideModuleKind.shrouding,
        DeceasedGender.male,
        const GuideProgress(stepIndex: 4, stepId: 'ss_ihram'),
      );
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      await _settleAssets(tester);
      expect(_key('illustration-placeholder'), findsOneWidget);
    });

    testWidgets('missing Arabic explanation shows a notice', (tester) async {
      final d = doc();
      final item = (d['items'] as List).cast<Map<String, dynamic>>().firstWhere(
        (i) => i['id'] == 'ss_lay_m',
      );
      (item['explanation'] as Map).remove('ar');
      await _pump(tester, language: AppLanguage.arabic, json: jsonEncode(d));
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      expect(_key('explanation-missing-ss_lay_m'), findsOneWidget);
    });

    testWidgets('production policy withholds guide, preparation and materials', (tester) async {
      await _pump(tester, policy: const ContentVisibilityPolicy(allowDrafts: false));
      await _openModule(tester, DeceasedGender.female);
      expect(_key('guide-withheld'), findsOneWidget);
      await _tap(tester, _key('section-materials'));
      expect(_key('materials-withheld'), findsOneWidget);
      expect(_key('cloth-summary'), findsNothing);
      await _tap(tester, _key('section-preparation'));
      expect(_key('prep-withheld-sp_rulings_f'), findsOneWidget);
    });
  });

  group('responsive layouts', () {
    const sizes = [Size(320, 568), Size(430, 932)];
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
          for (var i = 0; i < 7; i++) {
            await _tap(tester, _key('step-next'));
          }
          await _tap(tester, _key('step-next'));
          expect(_key('completion-title'), findsOneWidget);
          final error = tester.takeException();
          if (error is FlutterError) debugPrint(error.toStringDeep());
          expect(error, isNull);
        });
      }
    }
  });

  testWidgets('offline: both shrouding guides work with network blocked', (tester) async {
    HttpOverrides.global = _NoNetwork();
    addTearDown(() => HttpOverrides.global = null);
    for (final g in DeceasedGender.values) {
      await tester.pumpWidget(const SizedBox());
      await _pump(tester);
      await _openModule(tester, g);
      await _openSteps(tester);
      expect(
        _text(tester, 'step-title'),
        _title(g == DeceasedGender.male ? 'ss_lay_m' : 'ss_lay_f', AppLanguage.english),
      );
    }
  });
}

class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw StateError('Network access attempted while offline');
}
