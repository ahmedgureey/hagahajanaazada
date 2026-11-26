// End-to-end test on a real device or emulator, using the real app entry
// point (real SQLite, real asset bundle, real preferences):
//
//   flutter test integration_test -d <android-device-id>
//
// Run it with the device in airplane mode to cover "first launch without
// internet". Start from a fresh install (or clear the app's data) so the
// language screen appears.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/widgets/directional_icons.dart';
import 'package:hagahajanaazada/main.dart' as app;
import 'package:integration_test/integration_test.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.tap(f.first);
  await tester.pumpAndSettle(const Duration(milliseconds: 300));
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('first launch → all modules, both modes, three languages, offline', (tester) async {
    app.main();
    // Splash while the database opens and the baseline is imported.
    await tester.pumpAndSettle(const Duration(seconds: 2));
    for (var i = 0; i < 50 && _key('splash').evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }

    // Fresh install: choose a language.
    if (_key('get-started').evaluate().isNotEmpty) {
      await _tap(tester, _key('get-started'));
    }
    expect(_key('module-washing'), findsOneWidget);

    for (final gender in ['male', 'female']) {
      for (final module in ['module-washing', 'module-shrouding', 'module-prayer']) {
        await _tap(tester, _key(module));
        await _tap(tester, _key('gender-$gender'));
        expect(_key('quick-reference-list'), findsOneWidget, reason: '$gender $module');
        await _tap(tester, _key('guide-primary'));
        expect(_key('step-title'), findsOneWidget);
        await _tap(tester, _key('step-next'));
        await _tap(tester, _key('step-prev'));
        await _tap(tester, _key('mode-quick'));
        await _tap(tester, find.byType(DirectionalBackButton));
      }
      await _tap(tester, _key('module-duas'));
      expect(_key('library-gender'), findsOneWidget);
      await _tap(tester, find.byType(DirectionalBackButton));
    }

    // Settings: offline availability and installed version are shown.
    await _tap(tester, _key('open-settings'));
    await tester.scrollUntilVisible(_key('content-updates'), 200);
    expect(_key('updates-offline-ready'), findsOneWidget);
    expect(_key('updates-installed-version'), findsOneWidget);
  });
}
