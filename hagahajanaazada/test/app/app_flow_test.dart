import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/localization/language_preference_store.dart';
import 'package:hagahajanaazada/core/widgets/directional_icons.dart';
import 'package:hagahajanaazada/features/content/data/content_repository.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';
import 'package:hagahajanaazada/features/home/home_screen.dart';
import 'package:hagahajanaazada/features/onboarding/language_selection_screen.dart';

import '../helpers/test_app.dart';

Finder _key(String key) => find.byKey(ValueKey(key));

TextDirection _appDirection(WidgetTester tester) =>
    directionAt(tester, find.byType(Scaffold).first);

/// Scrolls lazily-built lists until [finder] exists, then reveals it.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 200, scrollable: find.byType(Scrollable).last);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('first launch & language selection', () {
    testWidgets('opens on the language screen in Somali', (tester) async {
      await pumpHagaha(tester);
      expect(find.byType(LanguageSelectionScreen), findsOneWidget);
      expect(find.text('Dooro luqadda'), findsOneWidget);
      expect(find.text('Bilow'), findsOneWidget);
      expect(_appDirection(tester), TextDirection.ltr);
    });

    testWidgets('tapping Arabic switches to RTL immediately but saves only on Get started', (
      tester,
    ) async {
      final store = InMemoryLanguageStore();
      await pumpHagaha(tester, store: store);

      await _tap(tester, _key('lang-list-ar'));
      expect(find.text('اختر اللغة'), findsOneWidget);
      expect(_appDirection(tester), TextDirection.rtl);
      expect(store.saved, isNull);

      await _tap(tester, _key('get-started'));
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('إرشاد شرعي واضح على المذهب الشافعي.'), findsOneWidget);
      expect(store.saved, AppLanguage.arabic);
    });

    testWidgets('after a restart the saved language opens directly on Home', (tester) async {
      final store = InMemoryLanguageStore();
      await pumpHagaha(tester, store: store);
      await _tap(tester, _key('lang-list-en'));
      await _tap(tester, _key('get-started'));

      // Simulate closing and reopening: new controller, same storage.
      await tester.pumpWidget(const SizedBox());
      await pumpHagaha(tester, store: store);
      expect(find.byType(LanguageSelectionScreen), findsNothing);
      expect(find.text('Clear religious guidance, Shafiʿi school.'), findsOneWidget);
    });
  });

  group('changing language later', () {
    testWidgets('Settings switches all three languages instantly', (tester) async {
      final store = InMemoryLanguageStore(AppLanguage.somali);
      await pumpHagaha(tester, store: store);
      expect(find.text('Hagitaan diini ah oo cad, sida madhabka Shaafici.'), findsOneWidget);

      await _tap(tester, _key('open-settings'));
      await _tap(tester, _key('lang-list-ar'));
      await _tap(tester, find.byType(DirectionalBackButton));
      expect(find.text('إرشاد شرعي واضح على المذهب الشافعي.'), findsOneWidget);
      expect(_appDirection(tester), TextDirection.rtl);

      await _tap(tester, _key('open-settings'));
      await _tap(tester, _key('lang-list-en'));
      await _tap(tester, find.byType(DirectionalBackButton));
      expect(find.text('Clear religious guidance, Shafiʿi school.'), findsOneWidget);
      expect(_appDirection(tester), TextDirection.ltr);
      expect(store.saved, AppLanguage.english);
    });

    testWidgets('Settings change applies on return to Home and persists', (tester) async {
      final store = InMemoryLanguageStore(AppLanguage.english);
      await pumpHagaha(tester, store: store);

      await _tap(tester, _key('open-settings'));
      await _tap(tester, _key('lang-list-so'));
      expect(find.text('Dejinta'), findsWidgets);

      await _tap(tester, find.byType(DirectionalBackButton));
      expect(find.text('Hagitaan diini ah oo cad, sida madhabka Shaafici.'), findsOneWidget);
      expect(store.saved, AppLanguage.somali);
    });
  });

  group('RTL navigation', () {
    testWidgets('back arrow sits on the right and returns Home in Arabic', (tester) async {
      await pumpHagaha(tester, store: InMemoryLanguageStore(AppLanguage.arabic));
      await _tap(tester, _key('module-washing'));
      await _tap(tester, _key('gender-female'));
      expect(find.text('الغُسل'), findsOneWidget);

      final back = find.byType(DirectionalBackButton);
      expect(tester.getCenter(back).dx, greaterThan(390 / 2));
      await _tap(tester, back);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('same route stack in every language', (tester) async {
      for (final language in AppLanguage.values) {
        await tester.pumpWidget(const SizedBox());
        await pumpHagaha(tester, store: InMemoryLanguageStore(language));
        await _tap(tester, _key('module-duas'));
        await _reveal(tester, _key('dua-dua_06'));
        expect(_key('dua-dua_06'), findsOneWidget, reason: language.code);
        await _tap(tester, find.byType(DirectionalBackButton));
        expect(find.byType(HomeScreen), findsOneWidget, reason: language.code);
      }
    });
  });

  group('supplications', () {
    Future<void> openSupplications(WidgetTester tester, String gender) async {
      await _tap(tester, _key('module-duas'));
      await _tap(tester, _key('library-gender-$gender'));
    }

    testWidgets('female guide shows the feminine duʿāʾ, not the masculine one', (tester) async {
      await pumpHagaha(tester, store: InMemoryLanguageStore(AppLanguage.english));
      await openSupplications(tester, 'female');
      await _reveal(tester, _key('dua-dua_07'));
      expect(_key('dua-dua_07'), findsOneWidget);
      expect(_key('dua-dua_06'), findsNothing);
    });

    testWidgets('English shows translation below the Arabic; Arabic UI shows none', (tester) async {
      await pumpHagaha(tester, store: InMemoryLanguageStore(AppLanguage.english));
      await openSupplications(tester, 'male');
      expect(find.byKey(const ValueKey('sacred-translation-text')), findsWidgets);

      await tester.pumpWidget(const SizedBox());
      await pumpHagaha(tester, store: InMemoryLanguageStore(AppLanguage.arabic));
      await openSupplications(tester, 'male');
      expect(find.byKey(const ValueKey('sacred-arabic-text')), findsWidgets);
      expect(find.byKey(const ValueKey('sacred-translation-text')), findsNothing);
    });

    testWidgets('Arabic reference lines contain no Latin script', (tester) async {
      await pumpHagaha(tester, store: InMemoryLanguageStore(AppLanguage.arabic));
      await openSupplications(tester, 'male');
      for (final id in ['dua_02', 'dua_06', 'dua_14']) {
        final finder = _key('references-$id');
        await _reveal(tester, finder);
        final text = tester.widget<Text>(finder).data!;
        expect(RegExp('[A-Za-z]').hasMatch(text), isFalse, reason: '$id: $text');
      }
    });

    testWidgets('missing Somali translation shows a notice, never English', (tester) async {
      final doc = jsonDecode(bundledContentJson()) as Map<String, dynamic>;
      final dua = (doc['items'] as List).cast<Map<String, dynamic>>().firstWhere(
        (i) => i['id'] == 'dua_02',
      );
      (dua['translation'] as Map<String, dynamic>).remove('so');

      await pumpHagaha(
        tester,
        store: InMemoryLanguageStore(AppLanguage.somali),
        repository: FakeContentRepository(jsonEncode(doc)),
      );
      await openSupplications(tester, 'male');

      final card = _key('dua-dua_02');
      await _reveal(tester, card);
      expect(
        find.descendant(
          of: card,
          matching: find.byKey(const ValueKey('sacred-translation-missing')),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Indeed we belong to Allah'), findsNothing);
    });

    testWidgets('production policy withholds draft content', (tester) async {
      await pumpHagaha(
        tester,
        store: InMemoryLanguageStore(AppLanguage.english),
        policy: const ContentVisibilityPolicy(allowDrafts: false),
      );
      await openSupplications(tester, 'male');
      expect(_key('withheld-dua_02'), findsOneWidget);
      expect(find.byKey(const ValueKey('sacred-arabic-text')), findsNothing);
    });

    testWidgets('A+ enlarges the Arabic text', (tester) async {
      await pumpHagaha(tester, store: InMemoryLanguageStore(AppLanguage.somali));
      await openSupplications(tester, 'male');
      double size() => tester
          .widget<Text>(find.byKey(const ValueKey('sacred-arabic-text')).first)
          .style!
          .fontSize!;
      final before = size();
      await _tap(tester, _key('text-larger'));
      expect(size(), greaterThan(before));
    });
  });

  group('long text / overflow', () {
    for (final language in AppLanguage.values) {
      testWidgets('no overflow on 320×568 at 200% text — ${language.code}', (tester) async {
        await pumpHagaha(tester, size: const Size(320, 568), textScale: 2.0);
        await _tap(tester, _key('lang-list-${language.code}'));
        expect(tester.takeException(), isNull);
        await _tap(tester, _key('get-started'));
        expect(tester.takeException(), isNull);

        await _tap(tester, _key('module-duas'));
        await tester.drag(find.byType(ListView), const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await _tap(tester, find.byType(DirectionalBackButton));

        // The Home header scrolls with the list at large text sizes.
        await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
        await tester.pumpAndSettle();
        await _tap(tester, _key('open-settings'));
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('offline', () {
    testWidgets('full flow works with every network connection blocked', (tester) async {
      HttpOverrides.global = _NoNetwork();
      addTearDown(() => HttpOverrides.global = null);

      await pumpHagaha(tester, store: InMemoryLanguageStore(AppLanguage.somali));
      await _tap(tester, _key('module-duas'));
      await _reveal(tester, _key('dua-dua_02'));
      expect(_key('dua-dua_02'), findsOneWidget);
      expect(find.textContaining('Annagu Allaah baan leenahay'), findsOneWidget);
    });

    test('content repository reads only from the app bundle', () {
      expect(AssetContentRepository.defaultAssetPath, startsWith('assets/'));
    });
  });
}

class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      throw StateError('Network access attempted while offline');
}
