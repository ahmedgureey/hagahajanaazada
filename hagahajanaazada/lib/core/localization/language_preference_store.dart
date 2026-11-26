import 'package:shared_preferences/shared_preferences.dart';

import 'app_language.dart';

/// Persists the user's language choice on the device (no account, no network).
abstract interface class LanguagePreferenceStore {
  /// The saved language, or `null` on first launch or if the saved value is
  /// no longer supported.
  Future<AppLanguage?> read();

  Future<void> write(AppLanguage language);
}

class SharedPreferencesLanguageStore implements LanguagePreferenceStore {
  SharedPreferencesLanguageStore({Future<SharedPreferences>? preferences})
    : _preferences = preferences ?? SharedPreferences.getInstance();

  /// Versioned so the format can change without misreading old values.
  static const String storageKey = 'settings.language.v1';

  final Future<SharedPreferences> _preferences;

  @override
  Future<AppLanguage?> read() async {
    final prefs = await _preferences;
    return AppLanguage.tryParse(prefs.getString(storageKey));
  }

  @override
  Future<void> write(AppLanguage language) async {
    final prefs = await _preferences;
    await prefs.setString(storageKey, language.code);
  }
}

/// In-memory store for tests and previews.
class InMemoryLanguageStore implements LanguagePreferenceStore {
  InMemoryLanguageStore([this.saved]);

  AppLanguage? saved;
  int writeCount = 0;

  @override
  Future<AppLanguage?> read() async => saved;

  @override
  Future<void> write(AppLanguage language) async {
    saved = language;
    writeCount++;
  }
}
