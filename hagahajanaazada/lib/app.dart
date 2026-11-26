import 'package:flutter/material.dart';

import 'core/localization/locale_controller.dart';
import 'core/localization/localization_config.dart';
import 'core/preferences/user_preferences.dart';
import 'core/theme/app_theme.dart';
import 'features/content/content_scope.dart';
import 'features/content/data/content_repository.dart';
import 'features/content/domain/content_localizer.dart';
import 'features/content_sync/application/content_sync_service.dart';
import 'features/content_sync/application/content_version_manager.dart';
import 'features/content_sync/content_sync_scope.dart';
import 'features/content_sync/data/local_data_source.dart';
import 'features/home/home_screen.dart';
import 'features/onboarding/language_selection_screen.dart';
import 'features/guide_module/data/guide_module_repository.dart';
import 'features/guide_module/data/guide_progress_store.dart';
import 'features/guide_module/domain/guide_module_content.dart';
import 'features/guide_module/guide_module_scope.dart';

/// Root widget. Rebuilds `MaterialApp` whenever the language changes, which
/// updates strings, text direction and fonts immediately — no restart.
class HagahaApp extends StatelessWidget {
  const HagahaApp({
    super.key,
    required this.localeController,
    required this.userPreferences,
    required this.contentRepository,
    required this.moduleRepositories,
    required this.guideStore,
    this.contentPolicy = ContentVisibilityPolicy.fromEnvironment,
    this.sync,
    this.versions,
    this.local,
  });

  final LocaleController localeController;
  final UserPreferencesController userPreferences;
  final ContentRepository contentRepository;

  /// One content repository per step-by-step module (washing, shrouding…).
  final Map<GuideModuleKind, GuideModuleRepository> moduleRepositories;
  final GuideProgressStore guideStore;
  final ContentVisibilityPolicy contentPolicy;

  /// Offline-first content layer (null on web / in tests without a database).
  final ContentSyncService? sync;
  final ContentVersionManager? versions;
  final LocalDataSource? local;

  @override
  Widget build(BuildContext context) {
    return LocaleScope(
      controller: localeController,
      child: UserPreferencesScope(
        controller: userPreferences,
        child: ContentScope(
          repository: contentRepository,
          policy: contentPolicy,
          child: ContentSyncScope(
            sync: sync,
            versions: versions,
            local: local,
            child: GuideModulesScope(
              repositories: moduleRepositories,
              store: guideStore,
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
        ),
      ),
    );
  }
}
