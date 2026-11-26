import 'package:flutter/widgets.dart';

import 'app_language.dart';
import 'language_preference_store.dart';

/// Owns the current UI language. Changes apply immediately (listeners rebuild
/// `MaterialApp`) and are saved locally, so no restart is ever needed.
class LocaleController extends ChangeNotifier {
  LocaleController._(this._store, this._language, this._hasChosenLanguage);

  /// Reads the saved preference. Call once before `runApp`, so the first frame
  /// is already in the right language and direction.
  static Future<LocaleController> load(LanguagePreferenceStore store) async {
    AppLanguage? saved;
    try {
      saved = await store.read();
    } catch (error, stack) {
      // A corrupted or unreadable preference must never block the app.
      debugPrint('LocaleController: could not read language: $error\n$stack');
    }
    return LocaleController._(store, saved ?? AppLanguage.defaultLanguage, saved != null);
  }

  final LanguagePreferenceStore _store;
  AppLanguage _language;
  bool _hasChosenLanguage;

  AppLanguage get language => _language;
  Locale get locale => _language.locale;
  TextDirection get direction => _language.direction;

  /// `false` until the user confirms a language once — drives the
  /// first-launch language screen.
  bool get hasChosenLanguage => _hasChosenLanguage;

  /// Changes the language on screen without saving it. Used on the
  /// first-launch screen so a user who quits before confirming sees the
  /// language screen again next time.
  void preview(AppLanguage language) {
    if (language == _language) return;
    _language = language;
    notifyListeners();
  }

  /// Changes the language, updates the UI immediately, then saves it.
  Future<void> setLanguage(AppLanguage language) async {
    final changed = language != _language || !_hasChosenLanguage;
    _language = language;
    _hasChosenLanguage = true;
    if (changed) notifyListeners();
    try {
      await _store.write(language);
    } catch (error, stack) {
      // The in-memory choice still applies for this session.
      debugPrint('LocaleController: could not save language: $error\n$stack');
    }
  }
}

/// Makes the [LocaleController] available to any widget below it.
class LocaleScope extends InheritedNotifier<LocaleController> {
  const LocaleScope({super.key, required LocaleController controller, required super.child})
    : super(notifier: controller);

  static LocaleController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LocaleScope>();
    assert(scope != null, 'No LocaleScope above this widget.');
    return scope!.notifier!;
  }
}
