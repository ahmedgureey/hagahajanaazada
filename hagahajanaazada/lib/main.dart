import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/localization/language_preference_store.dart';
import 'core/localization/locale_controller.dart';
import 'features/content/data/content_repository.dart';
import 'features/washing/data/washing_progress_store.dart';
import 'features/washing/data/washing_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerFontLicenses();

  // Read the saved language before the first frame, so the app opens
  // directly in the right language and direction.
  final localeController = await LocaleController.load(SharedPreferencesLanguageStore());

  runApp(
    HagahaApp(
      localeController: localeController,
      contentRepository: AssetContentRepository(),
      washingRepository: AssetWashingRepository(),
      washingStore: SharedPreferencesWashingStore(),
    ),
  );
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
