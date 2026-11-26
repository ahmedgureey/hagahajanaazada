import 'package:flutter/material.dart';

import 'core/localization/locale_controller.dart';
import 'core/localization/localization_config.dart';
import 'core/theme/app_theme.dart';
import 'features/content/content_scope.dart';
import 'features/content/data/content_repository.dart';
import 'features/content/domain/content_localizer.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/language_selection_screen.dart';
import 'features/washing/data/washing_progress_store.dart';
import 'features/washing/data/washing_repository.dart';
import 'features/washing/washing_scope.dart';

/// Root widget. Rebuilds `MaterialApp` whenever the language changes, which
/// updates strings, text direction and fonts immediately — no restart.
class HagahaApp extends StatelessWidget {
  const HagahaApp({
    super.key,
    required this.localeController,
    required this.contentRepository,
    required this.washingRepository,
    required this.washingStore,
    this.contentPolicy = ContentVisibilityPolicy.fromEnvironment,
  });

  final LocaleController localeController;
  final ContentRepository contentRepository;
  final WashingRepository washingRepository;
  final WashingProgressStore washingStore;
  final ContentVisibilityPolicy contentPolicy;

  @override
  Widget build(BuildContext context) {
    return LocaleScope(
      controller: localeController,
      child: ContentScope(
        repository: contentRepository,
        policy: contentPolicy,
        child: WashingScope(
          repository: washingRepository,
          store: washingStore,
          child: ListenableBuilder(
            listenable: localeController,
            builder: (context, _) {
              final language = localeController.language;
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                onGenerateTitle: (context) => context.l10n.appName,
                locale: language.locale,
                supportedLocales: LocalizationConfig.supportedLocales,
                localizationsDelegates: LocalizationConfig.delegates,
                theme: AppTheme.forLanguage(language),
                home: localeController.hasChosenLanguage
                    ? const HomeScreen()
                    : const LanguageSelectionScreen(),
              );
            },
          ),
        ),
      ),
    );
  }
}
