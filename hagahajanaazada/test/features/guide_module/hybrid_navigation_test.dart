import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/app_bootstrap.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/localization/language_preference_store.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/domain/guide_module_content.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/onboarding/language_selection_screen.dart';

import '../../helpers/test_app.dart';

/// Refinement phase: splash, first-launch welcome, the four-module gender
/// guide, and the hybrid Quick Reference / Step-by-Step navigation.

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

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _reveal(tester, finder);
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester, String key) => tester.widget<Text>(_key(key)).data!;

final _washing = GuideModuleParser.parse(bundledWashingJson(), GuideModuleKind.washing);
String _title(String id) =>
    _washing.items.firstWhere((i) => i.id == id).title.of(AppLanguage.english)!;

Future<void> _pump(WidgetTester tester, {AppLanguage language = AppLanguage.english}) =>
    pumpHagaha(tester, store: InMemoryLanguageStore(language));

Future<void> _openWashing(WidgetTester tester) async {
  await _tap(tester, _key('module-washing'));
  await _tap(tester, _key('gender-male'));
}

void main() {
  group('launch', () {
    testWidgets('splash shows only while loading, with no artificial delay', (tester) async {
      final loading = Completer<Object>();
      await tester.pumpWidget(
        AppBootstrap(
          load: () => loading.future,
          builder: (_) => const MaterialApp(home: Text('loaded', key: ValueKey('loaded'))),
        ),
      );
      expect(_key('splash'), findsOneWidget);
      expect(find.text('Hagaha Janaasada'), findsOneWidget);

      loading.complete(Object());
      await tester.pump();
      expect(_key('splash'), findsNothing);
      expect(_key('loaded'), findsOneWidget);
    });

    testWidgets('language welcome only on first launch', (tester) async {
      await pumpHagaha(tester);
      expect(find.byType(LanguageSelectionScreen), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, language: AppLanguage.somali);
      expect(find.byType(LanguageSelectionScreen), findsNothing);
      expect(_key('module-washing'), findsOneWidget);
      expect(_key('home-welcome'), findsOneWidget);
      expect(_key('open-library'), findsOneWidget);
    });
  });

  group('home', () {
    testWidgets('shows the four modules in order, each opening directly', (tester) async {
      await _pump(tester);
      final keys = ['module-washing', 'module-shrouding', 'module-prayer', 'module-duas'];
      final ys = [for (final k in keys) tester.getTopLeft(_key(k)).dy];
      expect(ys, orderedEquals([...ys]..sort()));
      expect(_key('section-0'), findsNothing, reason: 'no separate preparation tile any more');

      await _tap(tester, _key('module-prayer'));
      await _tap(tester, _key('gender-female'));
      expect(_text(tester, 'module-title'), 'Janazah prayer for a woman');
    });
  });

  group('quick reference', () {
    testWidgets('sections expand and collapse', (tester) async {
      await _pump(tester);
      await _openWashing(tester);
      expect(_key('quick-reference-list'), findsOneWidget);
      expect(_key('prep-wp_area'), findsNothing);

      await _tap(tester, _key('section-preparation'));
      expect(_key('prep-wp_area'), findsOneWidget);
      await _tap(tester, _key('section-preparation'));
      expect(_key('prep-wp_area'), findsNothing);

      // Steps are open by default; closing hides every step card.
      await _reveal(tester, _key('step-card-ws_abdomen'));
      await _tap(tester, _key('section-steps'));
      expect(_key('step-card-ws_abdomen'), findsNothing);
    });

    testWidgets('a step card shows illustration, ruling, instructions and references', (
      tester,
    ) async {
      await _pump(tester);
      await _openWashing(tester);
      expect(_key('step-card-ws_wudu-body'), findsNothing);
      await _tap(tester, _key('step-card-ws_wudu'));
      final body = _key('step-card-ws_wudu-body');
      expect(body, findsOneWidget);
      // Wait for the illustration asset (real I/O).
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
        if (find
            .descendant(
              of: body,
              matching: find.byWidgetPredicate(
                (w) =>
                    w.key == const ValueKey('illustration-svg') ||
                    w.key == const ValueKey('illustration-placeholder'),
              ),
            )
            .evaluate()
            .isNotEmpty) {
          break;
        }
      }
      expect(
        find.descendant(
          of: body,
          matching: find.byWidgetPredicate(
            (w) =>
                w.key == const ValueKey('illustration-svg') ||
                w.key == const ValueKey('illustration-placeholder'),
          ),
        ),
        findsOneWidget,
      );
      final item = _washing.items.firstWhere((i) => i.id == 'ws_wudu');
      expect(find.textContaining(item.explanation.of(AppLanguage.english)!), findsOneWidget);
      await _reveal(tester, _key('refs-toggle-ws_wudu'));
      expect(_key('refs-ws_wudu'), findsNothing);
      await _tap(tester, _key('refs-toggle-ws_wudu'));
      expect(_key('refs-ws_wudu'), findsOneWidget);

      await _tap(tester, _key('step-card-ws_wudu'));
      expect(_key('step-card-ws_wudu-body'), findsNothing);
    });

    testWidgets('expand all and collapse all', (tester) async {
      await _pump(tester);
      await _openWashing(tester);
      await _tap(tester, _key('expand-all'));
      expect(_key('step-card-ws_abdomen-body'), findsOneWidget);
      await _reveal(tester, _key('step-card-ws_washer_ghusl-body'));
      expect(_key('step-card-ws_washer_ghusl-body'), findsOneWidget);

      await _tap(tester, _key('collapse-all'));
      await _reveal(tester, _key('step-card-ws_washer_ghusl'));
      expect(_key('step-card-ws_washer_ghusl-body'), findsNothing);
      expect(_key('step-card-ws_abdomen-body'), findsNothing);
    });

    testWidgets('"open step by step" starts at that step', (tester) async {
      await _pump(tester);
      await _openWashing(tester);
      await _tap(tester, _key('step-card-ws_wudu'));
      await _tap(tester, _key('open-step-ws_wudu'));
      expect(_text(tester, 'step-counter'), 'Step 4 of 13');
      expect(_text(tester, 'step-title'), _title('ws_wudu'));
    });
  });

  group('step by step', () {
    testWidgets('switching modes keeps the current position', (tester) async {
      await _pump(tester);
      await _openWashing(tester);
      await _tap(tester, _key('mode-steps'));
      expect(_text(tester, 'step-counter'), 'Step 1 of 13');
      await _tap(tester, _key('step-next'));
      await _tap(tester, _key('step-next'));
      expect(_text(tester, 'step-title'), _title('ws_teeth_nose'));

      // To the list: the current step is open and in view.
      await _tap(tester, _key('mode-quick'));
      expect(_key('quick-reference-list'), findsOneWidget);
      expect(_key('step-card-ws_teeth_nose-body'), findsOneWidget);

      // And back: still on step 3.
      await _reveal(tester, _key('mode-steps'));
      await _tap(tester, _key('mode-steps'));
      expect(_text(tester, 'step-counter'), 'Step 3 of 13');
      expect(_text(tester, 'step-title'), _title('ws_teeth_nose'));

      await _tap(tester, _key('step-list'));
      expect(_key('step-card-ws_teeth_nose-body'), findsOneWidget);
    });

    testWidgets('jump to any step from the step counter', (tester) async {
      await _pump(tester);
      await _openWashing(tester);
      await _tap(tester, _key('guide-primary'));
      await _tap(tester, _key('step-jump'));
      expect(_key('jump-0'), findsOneWidget);
      await _tap(tester, _key('jump-6'));
      expect(_text(tester, 'step-counter'), 'Step 7 of 13');
      expect(_text(tester, 'step-title'), _title(_washing.stepsFor(DeceasedGender.male)[6].id));
    });
  });

  group('prayer', () {
    testWidgets('the accordion lists all four takbīrs for the gender', (tester) async {
      await _pump(tester);
      await _tap(tester, _key('module-prayer'));
      await _tap(tester, _key('gender-female'));
      for (final id in ['pt_takbir1', 'pt_takbir2', 'pt_takbir3_f', 'pt_takbir4_f']) {
        await _reveal(tester, _key('step-card-$id'));
        expect(_key('step-card-$id'), findsOneWidget, reason: id);
      }
      expect(_key('step-card-pt_takbir3_m'), findsNothing);
      await _tap(tester, _key('step-card-pt_takbir4_f'));
      expect(
        find.descendant(
          of: _key('step-card-pt_takbir4_f-body'),
          matching: _key('sacred-arabic-text'),
        ),
        findsOneWidget,
      );
    });
  });

  group('library', () {
    testWidgets('long supplications start collapsed; short ones are open', (tester) async {
      await _pump(tester);
      await _tap(tester, _key('open-library'));
      // Short: no toggle, text shown.
      expect(_key('dua-expand-dua_01'), findsNothing);
      expect(
        find.descendant(of: _key('dua-dua_01'), matching: _key('sacred-arabic-text')),
        findsOneWidget,
      );

      // Long: hidden until expanded, copy still available.
      await _reveal(tester, _key('dua-dua_06'));
      final card = _key('dua-dua_06');
      expect(find.descendant(of: card, matching: _key('sacred-arabic-text')), findsNothing);
      expect(_key('copy-dua_06'), findsOneWidget);
      await _tap(tester, _key('dua-expand-dua_06'));
      expect(find.descendant(of: card, matching: _key('sacred-arabic-text')), findsOneWidget);
      await _tap(tester, _key('dua-expand-dua_06'));
      expect(find.descendant(of: card, matching: _key('sacred-arabic-text')), findsNothing);
    });
  });

  group('Arabic', () {
    testWidgets('Quick Reference and step mode are right-to-left', (tester) async {
      await _pump(tester, language: AppLanguage.arabic);
      await _openWashing(tester);
      expect(directionAt(tester, _key('quick-reference-list')), TextDirection.rtl);
      await _tap(tester, _key('mode-steps'));
      expect(directionAt(tester, _key('step-title')), TextDirection.rtl);
      expect(tester.takeException(), isNull);
    });
  });
}
