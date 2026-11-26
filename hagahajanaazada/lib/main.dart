import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'app_bootstrap.dart';
import 'core/localization/language_preference_store.dart';
import 'core/localization/locale_controller.dart';
import 'core/preferences/user_preferences.dart';
import 'features/content/data/content_repository.dart';
import 'features/content_sync/content_runtime.dart';
import 'features/guide_module/data/guide_module_repository.dart';
import 'features/guide_module/data/guide_progress_store.dart';
import 'features/guide_module/domain/guide_module_content.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();

  // The splash appears on the first frame while preferences and the local
  // database open; the app then opens in the saved language. No network.
  runApp(
    AppBootstrap(
      load: () async => (
        await LocaleController.load(SharedPreferencesLanguageStore()),
        await UserPreferencesController.load(SharedPreferencesUserStore()),
        await _openContent(),
      ),
      builder: (loaded) {
        final (localeController, userPreferences, runtime) =
            loaded as (LocaleController, UserPreferencesController, ContentRuntime?);
        runtime?.startBackgroundSync();
        if (runtime == null) {
          // Web preview, or the database could not be opened: bundled assets.
          return HagahaApp(
            localeController: localeController,
            userPreferences: userPreferences,
            contentRepository: AssetContentRepository(),
            moduleRepositories: {
              for (final kind in GuideModuleKind.values) kind: AssetGuideModuleRepository(kind),
            },
            guideStore: SharedPreferencesGuideStore(),
          );
        }
        return HagahaApp(
          localeController: localeController,
          userPreferences: userPreferences,
          contentRepository: runtime.supplications,
          moduleRepositories: Map<GuideModuleKind, GuideModuleRepository>.of(runtime.guides),
          guideStore: runtime.guideStore,
          sync: runtime.sync,
          versions: runtime.versions,
          local: runtime.local,
        );
      },
    ),
  );
}

/// Opens the offline-first content layer. Returns null on the web (no
/// local database there) or if opening fails, so the guide always loads.
Future<ContentRuntime?> _openContent() async {
  if (kIsWeb) return null;
  try {
    return await ContentRuntime.open(legacyStore: SharedPreferencesGuideStore());
  } on Object catch (e, s) {
    debugPrint('Local database unavailable, using bundled content: $e\n$s');
    return null;
  }
}

/// Shows the bundled fonts' SIL Open Font License texts on Flutter's
/// licences page (showLicensePage), as the OFL requires.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield LicenseEntryWithLineBreaks(const [
      'Amiri',
    ], await rootBundle.loadString('assets/fonts/OFL-Amiri.txt'));
    yield LicenseEntryWithLineBreaks(const [
      'IBM Plex Sans Arabic',
    ], await rootBundle.loadString('assets/fonts/OFL-IBMPlexSansArabic.txt'));
  });
}
