import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/app.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/localization/language_preference_store.dart';
import 'package:hagahajanaazada/core/localization/locale_controller.dart';
import 'package:hagahajanaazada/core/localization/localization_config.dart';
import 'package:hagahajanaazada/core/preferences/user_preferences.dart';
import 'package:hagahajanaazada/features/content/data/content_repository.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_module_repository.dart';
import 'package:hagahajanaazada/features/guide_module/data/guide_progress_store.dart';
import 'package:hagahajanaazada/features/guide_module/domain/guide_module_content.dart';

/// The real bundled content file, read from disk.
String bundledContentJson() => File('assets/content/content.json').readAsStringSync();

/// The real bundled washing module file, read from disk.
String bundledWashingJson() => File('assets/content/washing.json').readAsStringSync();

/// The real bundled prayer module file, read from disk.
String bundledPrayerJson() => File('assets/content/prayer.json').readAsStringSync();

/// The real bundled shrouding module file, read from disk.
String bundledShroudingJson() => File('assets/content/shrouding.json').readAsStringSync();

class FakeModuleRepository implements GuideModuleRepository {
  FakeModuleRepository(this.kind, this.json);

  factory FakeModuleRepository.washing([String? json]) =>
      FakeModuleRepository(GuideModuleKind.washing, json ?? bundledWashingJson());
  factory FakeModuleRepository.shrouding([String? json]) =>
      FakeModuleRepository(GuideModuleKind.shrouding, json ?? bundledShroudingJson());
  factory FakeModuleRepository.prayer([String? json]) =>
      FakeModuleRepository(GuideModuleKind.prayer, json ?? bundledPrayerJson());

  final GuideModuleKind kind;
  final String json;

  @override
  Future<GuideModuleContent> load() async => GuideModuleParser.parse(json, kind);
}

/// Bundled repositories for every module, with [overrides] replacing some.
Map<GuideModuleKind, GuideModuleRepository> moduleRepositories([
  List<FakeModuleRepository> overrides = const [],
]) => {
  GuideModuleKind.washing: FakeModuleRepository.washing(),
  GuideModuleKind.shrouding: FakeModuleRepository.shrouding(),
  GuideModuleKind.prayer: FakeModuleRepository.prayer(),
  for (final o in overrides) o.kind: o,
};

class FakeContentRepository implements ContentRepository {
  FakeContentRepository(this.json);

  factory FakeContentRepository.bundled() => FakeContentRepository(bundledContentJson());

  final String json;

  @override
  Future<ContentLibrary> load() async => ContentParser.parse(json);
}

/// Pumps the whole app the way `main()` does, with an in-memory or given
/// preference store. Returns the controller so tests can inspect it.
Future<LocaleController> pumpHagaha(
  WidgetTester tester, {
  LanguagePreferenceStore? store,
  ContentRepository? repository,
  List<FakeModuleRepository> moduleOverrides = const [],
  GuideProgressStore? guideStore,
  UserPreferencesStore? userStore,
  ContentVisibilityPolicy policy = const ContentVisibilityPolicy(allowDrafts: true),
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  if (textScale != 1.0) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }
  final controller = await LocaleController.load(store ?? InMemoryLanguageStore());
  final userPreferences = await UserPreferencesController.load(userStore ?? InMemoryUserStore());
  await tester.pumpWidget(
    HagahaApp(
      localeController: controller,
      userPreferences: userPreferences,
      contentRepository: repository ?? FakeContentRepository.bundled(),
      moduleRepositories: moduleRepositories(moduleOverrides),
      guideStore: guideStore ?? InMemoryGuideStore(),
      contentPolicy: policy,
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

/// Wraps a single widget in a localized MaterialApp for component tests.
Widget localizedHost(Widget child, {AppLanguage language = AppLanguage.english}) {
  return MaterialApp(
    locale: language.locale,
    supportedLocales: LocalizationConfig.supportedLocales,
    localizationsDelegates: LocalizationConfig.delegates,
    home: Scaffold(
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
    ),
  );
}

/// Text direction in effect at the widget found by [finder].
TextDirection directionAt(WidgetTester tester, Finder finder) =>
    Directionality.of(tester.element(finder));
