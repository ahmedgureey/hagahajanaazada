// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Hagaha Janaasada';

  @override
  String get appSubtitle => 'Islamic funeral guide';

  @override
  String get madhabLabel => 'Shafiʿi school';

  @override
  String get welcomeTitle => 'Welcome';

  @override
  String get welcomeBody =>
      'This guide explains, step by step, how to wash, shroud, pray over and supplicate for a deceased Muslim — with dignity and respect.';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get getStarted => 'Get started';

  @override
  String get homeTitle => 'The deceased is…';

  @override
  String get homeIntro =>
      'Choose the gender of the deceased to see the right guidance.';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderMaleSubtitle => 'Guidance for a deceased man';

  @override
  String get genderFemaleSubtitle => 'Guidance for a deceased woman';

  @override
  String get guideTitleMale => 'Guide for a man';

  @override
  String get guideTitleFemale => 'Guide for a woman';

  @override
  String get guideIntro => 'Follow the sections in order.';

  @override
  String get sectionPreparation => 'Preparation & equipment';

  @override
  String get sectionWashing => 'Washing';

  @override
  String get sectionShrouding => 'Shrouding';

  @override
  String get sectionPrayer => 'Janazah prayer';

  @override
  String get sectionSupplications => 'Supplications';

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String stepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get comingNextPhase =>
      'This section will be added in the next development phase.';

  @override
  String get navHome => 'Home';

  @override
  String get navGuide => 'Guide';

  @override
  String get navPrayer => 'Prayer';

  @override
  String get navSettings => 'Settings';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get previous => 'Previous';

  @override
  String get finish => 'Finish';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsAbout => 'About the app';

  @override
  String settingsAboutBody(String version) {
    return 'Version $version · Shafiʿi school';
  }

  @override
  String get settingsOffline => 'Offline access';

  @override
  String get settingsOfflineBody =>
      'All content is stored on this device. No internet needed.';

  @override
  String get settingsReferences => 'Islamic references';

  @override
  String get settingsReferencesBody =>
      'Minhāj al-Ṭālibīn · al-Majmūʿ · al-Adhkār';

  @override
  String get textSmaller => 'Smaller text';

  @override
  String get textLarger => 'Larger text';

  @override
  String get settingsVerification => 'Verification status';

  @override
  String get languageSwitcherLabel => 'Change language';

  @override
  String get textDirectionLtr => 'Left to right';

  @override
  String get textDirectionRtl => 'Right to left';

  @override
  String get rulingLabel => 'Ruling:';

  @override
  String get rulingFardKifayah => 'Communal obligation';

  @override
  String get rulingWajib => 'Obligatory';

  @override
  String get rulingSunnah => 'Sunnah';

  @override
  String get rulingMustahabb => 'Recommended';

  @override
  String get rulingMubah => 'Permissible';

  @override
  String get rulingMakruh => 'Disliked';

  @override
  String get rulingHaram => 'Forbidden';

  @override
  String get rulingDisputed => 'Disputed';

  @override
  String get verificationDraft => 'Draft — awaiting scholar review';

  @override
  String get verificationApproved => 'Approved by a Shafiʿi scholar';

  @override
  String get verificationNeedsRevision => 'Returned for revision';

  @override
  String get draftBanner =>
      'Religious content is a draft awaiting approval by a Shafiʿi scholar.';

  @override
  String get contentWithheld =>
      'This content is awaiting scholar approval and is not shown yet.';

  @override
  String get translationLabel => 'Meaning';

  @override
  String get explanationLabel => 'Explanation';

  @override
  String get referencesLabel => 'References';

  @override
  String get translationMissing =>
      'An approved translation in this language is not available yet. The original Arabic is shown.';

  @override
  String get explanationMissing =>
      'This explanation is not yet available in your language.';

  @override
  String get contentLoadError =>
      'The guide content could not be loaded. Please reinstall the app.';

  @override
  String get supplicationsPreviewTitle => 'Supplications';

  @override
  String get arabicOriginalLabel => 'Original Arabic text';
}
