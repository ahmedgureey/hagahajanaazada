import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/app.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/localization/language_preference_store.dart';
import 'package:hagahajanaazada/core/localization/locale_controller.dart';
import 'package:hagahajanaazada/core/localization/localization_config.dart';
import 'package:hagahajanaazada/features/content/data/content_repository.dart';
import 'package:hagahajanaazada/features/content/domain/content_localizer.dart';

/// The real bundled content file, read from disk.
String bundledContentJson() => File('assets/content/content.json').readAsStringSync();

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
  await tester.pumpWidget(
    HagahaApp(
      localeController: controller,
      contentRepository: repository ?? FakeContentRepository.bundled(),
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
