import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/localization/language_preference_store.dart';
import 'package:hagahajanaazada/core/localization/locale_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingStore implements LanguagePreferenceStore {
  @override
  Future<AppLanguage?> read() => Future.error(StateError('disk unreadable'));

  @override
  Future<void> write(AppLanguage language) => Future.error(StateError('disk full'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Simulates an app restart: a brand-new store + controller reading the
  /// same SharedPreferences storage.
  Future<LocaleController> restart() => LocaleController.load(SharedPreferencesLanguageStore());

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('first launch: Somali, no language chosen yet', () async {
    final controller = await restart();
    expect(controller.language, AppLanguage.somali);
    expect(controller.hasChosenLanguage, isFalse);
  });

  test('setLanguage applies immediately, notifies and persists', () async {
    final controller = await restart();
    var notified = 0;
    controller.addListener(() => notified++);

    final pending = controller.setLanguage(AppLanguage.arabic);
    // Applied synchronously, before the write completes.
    expect(controller.language, AppLanguage.arabic);
    expect(notified, 1);
    await pending;

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SharedPreferencesLanguageStore.storageKey), 'ar');
  });

  test('language survives a restart', () async {
    await (await restart()).setLanguage(AppLanguage.english);
    final afterRestart = await restart();
    expect(afterRestart.language, AppLanguage.english);
    expect(afterRestart.hasChosenLanguage, isTrue);
  });

  test('switching through all three languages persists the last one', () async {
    final controller = await restart();
    for (final language in [AppLanguage.arabic, AppLanguage.english, AppLanguage.somali]) {
      await controller.setLanguage(language);
      expect(controller.locale.languageCode, language.code);
      expect(controller.direction, language.direction);
    }
    expect((await restart()).language, AppLanguage.somali);
  });

  test('preview changes the UI but is not saved', () async {
    final controller = await restart();
    controller.preview(AppLanguage.arabic);
    expect(controller.language, AppLanguage.arabic);
    final afterRestart = await restart();
    expect(afterRestart.language, AppLanguage.somali);
    expect(afterRestart.hasChosenLanguage, isFalse);
  });

  test('an unsupported saved value falls back to Somali', () async {
    SharedPreferences.setMockInitialValues({SharedPreferencesLanguageStore.storageKey: 'xx'});
    final controller = await restart();
    expect(controller.language, AppLanguage.somali);
    expect(controller.hasChosenLanguage, isFalse);
  });

  test('storage errors never crash and keep the in-memory choice', () async {
    final controller = await LocaleController.load(_FailingStore());
    expect(controller.language, AppLanguage.somali);
    await controller.setLanguage(AppLanguage.arabic);
    expect(controller.language, AppLanguage.arabic);
  });
}
