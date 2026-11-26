import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/app.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/localization/language_preference_store.dart';
import 'package:hagahajanaazada/core/localization/locale_controller.dart';
import 'package:hagahajanaazada/core/preferences/user_preferences.dart';
import 'package:hagahajanaazada/core/widgets/directional_icons.dart';
import 'package:hagahajanaazada/features/content_sync/application/content_sync_service.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/domain/guide_module_content.dart';

import 'sync_test_helpers.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

/// The whole app running on the local SQLite database, with the backend
/// unreachable — as on a phone with no internet.
Future<(TestBackend, LocaleController)> _pumpOffline(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  bool reachable = false,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  late TestBackend b;
  late LocaleController locale;
  late UserPreferencesController prefs;
  await tester.runAsync(() async {
    b = await TestBackend.open(remote: FakeRemote()..reachable = reachable);
    locale = await LocaleController.load(InMemoryLanguageStore(language));
    prefs = await UserPreferencesController.load(InMemoryUserStore());
  });
  addTearDown(() => tester.runAsync(b.dispose));
  await tester.pumpWidget(
    HagahaApp(
      localeController: locale,
      userPreferences: prefs,
      contentRepository: b.runtime.supplications,
      moduleRepositories: Map<GuideModuleKind, GuideModuleRepository>.of(b.runtime.guides),
      guideStore: b.runtime.guideStore,
      sync: b.runtime.sync,
      versions: b.runtime.versions,
      local: b.runtime.local,
    ),
  );
  await _settle(tester);
  return (b, locale);
}

/// Lets real SQLite work (outside the fake clock) finish, then rebuilds.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.tap(f.first);
  await _settle(tester);
}

void main() {
  testWidgets('offline: both genders, both modes and all languages from SQLite', (tester) async {
    final (_, locale) = await _pumpOffline(tester);
    for (final gender in ['male', 'female']) {
      await _tap(tester, _key('module-washing'));
      await _tap(tester, _key('gender-$gender'));
      expect(_key('quick-reference-list'), findsOneWidget);
      expect(find.textContaining('Step'), findsWidgets);
      await _tap(tester, _key('mode-steps'));
      expect(_key('step-title'), findsOneWidget);
      await _tap(tester, _key('step-next'));
      expect(
        tester.widget<Text>(_key('step-counter')).data,
        'Step 2 of ${gender == 'male' ? 13 : 15}',
      );
      await _tap(tester, find.byType(DirectionalBackButton));
    }
    for (final lang in AppLanguage.values) {
      await tester.runAsync(() => locale.setLanguage(lang));
      await _settle(tester);
      expect(_key('module-washing'), findsOneWidget, reason: lang.code);
    }
  });

  testWidgets('Settings shows offline availability and the installed version', (tester) async {
    await _pumpOffline(tester);
    await _tap(tester, _key('open-settings'));
    await tester.scrollUntilVisible(_key('content-updates'), 200);
    expect(_key('updates-offline-ready'), findsOneWidget);
    expect(find.textContaining('Installed content: version 1'), findsOneWidget);
    expect(find.textContaining('Included with the app'), findsOneWidget);
    expect(find.text('Not checked yet'), findsOneWidget);

    await _tap(tester, _key('updates-check'));
    expect(_key('updates-status-${SyncPhase.offline.name}'), findsOneWidget);
    expect(find.textContaining('still works offline'), findsOneWidget);
  });

  testWidgets('Settings: update available → download → success, in Somali', (tester) async {
    final (b, _) = await _pumpOffline(tester, language: AppLanguage.somali, reachable: true);
    await tester.runAsync(() => b.publish(TestRelease(version: 2)));
    await _tap(tester, _key('open-settings'));
    await tester.scrollUntilVisible(_key('content-updates'), 200);
    await _tap(tester, _key('updates-check'));
    expect(find.text('Cusboonaysiin ayaa diyaar ah: nooca 2'), findsOneWidget);

    await _tap(tester, _key('updates-download'));
    expect(_key('updates-status-${SyncPhase.success.name}'), findsOneWidget);
    expect(find.textContaining('nooca 2'), findsWidgets);
    expect(b.runtime.versions.active!.version, 2);
  });
}
