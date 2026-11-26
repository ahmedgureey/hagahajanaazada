import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/localization/language_preference_store.dart';
import 'package:hagahajanaazada/core/preferences/user_preferences.dart';
import 'package:hagahajanaazada/core/widgets/directional_icons.dart';
import 'package:hagahajanaazada/features/content/domain/content_enums.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_progress_store.dart';
import 'package:hagahajanaazada/features/guide_module/domain/guide_module_content.dart';
import 'package:hagahajanaazada/features/home/home_screen.dart';

import '../../helpers/test_app.dart';

Finder _key(String key) => find.byKey(ValueKey(key));
final _arabic = find.byKey(const ValueKey('sacred-arabic-text'));
final _translation = find.byKey(const ValueKey('sacred-translation-text'));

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
  await tester.tap(finder.first);
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester, String key) => tester.widget<Text>(_key(key)).data!;
String _arabicText(WidgetTester tester) => tester.widget<Text>(_arabic.first).data!;

final _module = GuideModuleParser.parse(bundledPrayerJson(), GuideModuleKind.prayer);
String _title(String id, AppLanguage l) => _module.items.firstWhere((i) => i.id == id).title.of(l)!;

Future<void> _pump(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  GuideProgressStore? store,
  UserPreferencesStore? userStore,
  String? json,
  ContentVisibilityPolicy policy = const ContentVisibilityPolicy(allowDrafts: true),
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) => pumpHagaha(
  tester,
  store: InMemoryLanguageStore(language),
  guideStore: store,
  userStore: userStore,
  moduleOverrides: [if (json != null) FakeModuleRepository.prayer(json)],
  policy: policy,
  size: size,
  textScale: textScale,
);

/// Home → gender → guide → "Janazah prayer" tile.
Future<void> _openModule(WidgetTester tester, DeceasedGender g) async {
  await _tap(tester, _key('module-prayer'));
  await _tap(tester, _key('gender-${g.key}'));
}

Future<void> _openSteps(WidgetTester tester) => _tap(tester, _key('guide-primary'));

void main() {
  group('overview', () {
    testWidgets('prayer overview: about, positions & rows, four takbīrs; no materials', (
      tester,
    ) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.male);
      expect(_text(tester, 'module-title'), 'Janazah prayer for a man');
      expect(_key('section-materials'), findsNothing);
      expect(_key('section-preparation'), findsOneWidget);
      expect(_key('section-arrangement'), findsOneWidget);
      expect(find.text('The four takbīrs'), findsOneWidget);

      await _tap(tester, _key('section-preparation'));
      for (final id in ['pp_ruling', 'pp_conditions', 'pp_pillars', 'pp_before']) {
        await _reveal(tester, _key('prep-$id'));
        expect(_key('prep-$id'), findsOneWidget, reason: id);
      }
    });

    testWidgets('positions & rows differ for a man and a woman', (tester) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.male);
      await _tap(tester, _key('section-arrangement'));
      expect(_key('prep-pa_position_m'), findsOneWidget);
      expect(_key('prep-pa_position_f'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester);
      await _openModule(tester, DeceasedGender.female);
      await _tap(tester, _key('section-arrangement'));
      expect(_key('prep-pa_position_f'), findsOneWidget);
      expect(_key('prep-pa_position_m'), findsNothing);
    });
  });

  group('four takbīrs', () {
    testWidgets('sequence, takbīr number, Arabic first, educational notice', (tester) async {
      await _pump(tester);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      final steps = _module.stepsFor(DeceasedGender.male);
      for (var i = 0; i < 4; i++) {
        expect(_text(tester, 'step-counter'), 'Step ${i + 1} of 4');
        expect(_text(tester, 'step-title'), steps[i].title.of(AppLanguage.english));
        expect(_key('step-notice'), findsOneWidget);
        expect(_arabicText(tester), steps[i].arabicOriginal);
        expect(_arabicText(tester).split('\n').first, 'اللَّهُ أَكْبَرُ');
        expect(
          tester.getTopLeft(_translation.first).dy,
          greaterThan(tester.getTopLeft(_arabic.first).dy),
          reason: 'Arabic is shown above the translation',
        );
        if (i < 3) await _tap(tester, _key('step-next'));
      }
    });

    testWidgets('third and fourth takbīr use the deceased\'s gender automatically', (tester) async {
      for (final g in DeceasedGender.values) {
        await tester.pumpWidget(const SizedBox());
        await _pump(tester);
        await _openModule(tester, g);
        await _openSteps(tester);
        await _tap(tester, _key('step-next'));
        await _tap(tester, _key('step-next'));
        final third = _arabicText(tester);
        await _tap(tester, _key('step-next'));
        final fourth = _arabicText(tester);
        if (g == DeceasedGender.male) {
          expect(third, contains('اغْفِرْ لَهُ'));
          expect(fourth, contains('أَجْرَهُ'));
        } else {
          expect(third, contains('اغْفِرْ لَهَا'));
          expect(fourth, contains('أَجْرَهَا'));
        }
        expect(fourth, contains('السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ'));
      }
    });

    testWidgets('Somali translation in Somali; none under the Arabic UI; Arabic is RTL', (
      tester,
    ) async {
      await _pump(tester, language: AppLanguage.somali);
      await _openModule(tester, DeceasedGender.female);
      await _openSteps(tester);
      final t1 = _module.items.firstWhere((i) => i.id == 'pt_takbir1');
      expect(tester.widget<Text>(_translation.first).data, t1.translation.of(AppLanguage.somali));
      expect(directionAt(tester, _arabic.first), TextDirection.rtl);
      expect(directionAt(tester, _translation.first), TextDirection.ltr);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, language: AppLanguage.arabic);
      await _openModule(tester, DeceasedGender.female);
      await _openSteps(tester);
      expect(_text(tester, 'step-title'), _title('pt_takbir1', AppLanguage.arabic));
      expect(_translation, findsNothing);
      expect(directionAt(tester, _key('step-title')), TextDirection.rtl);
    });

    testWidgets('finishing returns to Home', (tester) async {
      final store = InMemoryGuideStore();
      await store.writeProgress(
        GuideModuleKind.prayer,
        DeceasedGender.female,
        const GuideProgress(stepIndex: 3, stepId: 'pt_takbir4_f'),
      );
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.female);
      await _openSteps(tester);
      await _tap(tester, _key('step-next'));
      expect(_text(tester, 'completion-title'), 'You have learned the four takbīrs');
      await _tap(tester, _key('continue-next-module'));
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(store.progress[(GuideModuleKind.prayer, DeceasedGender.female)]!.completed, isTrue);
    });

    testWidgets('resume after restart, and restart the guide', (tester) async {
      final store = InMemoryGuideStore();
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      await _tap(tester, _key('step-next'));
      await _tap(tester, _key('step-next'));
      await _backToList(tester);
      expect(find.text('Resume at step 3'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, store: store);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      expect(_text(tester, 'step-title'), _title('pt_takbir3_m', AppLanguage.english));
      await _backToList(tester);
      await _tap(tester, _key('guide-restart'));
      await _tap(tester, _key('restart-confirm'));
      expect(find.text('Start the guide'), findsOneWidget);
    });
  });

  group('supplication component', () {
    testWidgets('font size grows and is remembered after a restart', (tester) async {
      final userStore = InMemoryUserStore();
      await _pump(tester, userStore: userStore);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      double size() => tester.widget<Text>(_arabic.first).style!.fontSize!;
      final before = size();
      await _tap(tester, _key('text-larger'));
      await _tap(tester, _key('text-larger'));
      expect(size(), greaterThan(before));
      expect(userStore.scaleIndex, UserPreferencesController.defaultScaleIndex + 2);
      final enlarged = size();

      await tester.pumpWidget(const SizedBox());
      await _pump(tester, userStore: userStore);
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      expect(size(), enlarged);
      await _tap(tester, _key('text-smaller'));
      expect(size(), lessThan(enlarged));
    });

    testWidgets('copy puts Arabic, translation, reference and draft mark on the clipboard', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
        call,
      ) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await _pump(tester);
      await _openModule(tester, DeceasedGender.female);
      await _openSteps(tester);
      await _tap(tester, _key('step-next'));
      await _tap(tester, _key('step-next'));
      await _tap(tester, _key('copy-pt_takbir3_f'));
      final step = _module.items.firstWhere((i) => i.id == 'pt_takbir3_f');
      expect(copied, startsWith(step.arabicOriginal!));
      expect(copied, contains(step.translation.of(AppLanguage.english)!));
      expect(copied, contains('Ṣaḥīḥ Muslim'));
      expect(copied, contains('Draft — awaiting scholar review'));
      expect(find.text('Copied'), findsOneWidget);
    });
  });

  group('supplication library', () {
    testWidgets('opens from Home on the gender chosen last; toggle switches forms', (tester) async {
      final userStore = InMemoryUserStore();
      await _pump(tester, userStore: userStore);
      await _tap(tester, _key('module-prayer'));
      await _tap(tester, _key('gender-female'));
      expect(userStore.lastGender, DeceasedGender.female);
      await _tap(tester, find.byType(DirectionalBackButton));

      await _tap(tester, _key('open-library'));
      await _reveal(tester, _key('dua-dua_07'));
      expect(_key('dua-dua_07'), findsOneWidget);
      expect(_key('dua-dua_06'), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, 8000));
      await tester.pumpAndSettle();
      await _tap(tester, _key('library-gender-male'));
      await _reveal(tester, _key('dua-dua_06'));
      expect(_key('dua-dua_06'), findsOneWidget);
      expect(_key('dua-dua_07'), findsNothing);
    });

    testWidgets('each card shows title, Arabic, translation, explanation, reference', (
      tester,
    ) async {
      await _pump(tester);
      await _tap(tester, _key('open-library'));
      await _reveal(tester, _key('dua-dua_01'));
      expect(_key('dua-title-dua_01'), findsOneWidget);
      expect(_key('dua-explanation-dua_01'), findsOneWidget);
      expect(_key('references-dua_01'), findsOneWidget);
      expect(_key('copy-dua_01'), findsOneWidget);
    });
  });

  group('missing or unapproved content', () {
    testWidgets('missing Somali translation of a takbīr shows a notice', (tester) async {
      final doc = jsonDecode(bundledPrayerJson()) as Map<String, dynamic>;
      final t = (doc['items'] as List).cast<Map<String, dynamic>>().firstWhere(
        (i) => i['id'] == 'pt_takbir1',
      );
      (t['translation'] as Map).remove('so');
      await _pump(tester, language: AppLanguage.somali, json: jsonEncode(doc));
      await _openModule(tester, DeceasedGender.male);
      await _openSteps(tester);
      expect(_key('sacred-translation-missing'), findsOneWidget);
      expect(_translation, findsNothing);
    });

    testWidgets('production policy withholds the draft prayer guide', (tester) async {
      await _pump(tester, policy: const ContentVisibilityPolicy(allowDrafts: false));
      await _openModule(tester, DeceasedGender.male);
      expect(_key('guide-withheld'), findsOneWidget);
      await _tap(tester, _key('section-arrangement'));
      expect(_key('prep-withheld-pa_position_m'), findsOneWidget);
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
          await _tap(tester, _key('section-preparation'));
          await _tap(tester, _key('section-arrangement'));
          await _tap(tester, _key('expand-all'));
          await tester.drag(find.byType(ListView).first, const Offset(0, -30000));
          await tester.pumpAndSettle();
          await tester.drag(find.byType(ListView).first, const Offset(0, 60000));
          await tester.pumpAndSettle();
          await _openSteps(tester);
          await _tap(tester, _key('text-larger'));
          for (var i = 0; i < 4; i++) {
            await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -8000));
            await tester.pumpAndSettle();
            await _tap(tester, _key('step-next'));
          }
          expect(_key('completion-title'), findsOneWidget);
          final error = tester.takeException();
          if (error is FlutterError) debugPrint(error.toStringDeep());
          expect(error, isNull);
        });
      }
    }
  });

  testWidgets('offline: prayer and library work with network blocked', (tester) async {
    HttpOverrides.global = _NoNetwork();
    addTearDown(() => HttpOverrides.global = null);
    await _pump(tester);
    await _openModule(tester, DeceasedGender.female);
    await _openSteps(tester);
    expect(_text(tester, 'step-title'), _title('pt_takbir1', AppLanguage.english));
    await tester.pumpWidget(const SizedBox());
    await _pump(tester);
    await _tap(tester, _key('open-library'));
    await _reveal(tester, _key('dua-dua_02'));
    expect(_key('dua-dua_02'), findsOneWidget);
  });
}

class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw StateError('Network access attempted while offline');
}
