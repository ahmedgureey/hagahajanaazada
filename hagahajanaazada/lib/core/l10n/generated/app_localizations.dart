import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_so.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('so'),
    Locale('ar'),
    Locale('en'),
  ];

  /// App brand name shown in headers.
  ///
  /// In en, this message translates to:
  /// **'Hagaha Janaasada'**
  String get appName;

  /// Short tagline under the app name.
  ///
  /// In en, this message translates to:
  /// **'Islamic funeral guide'**
  String get appSubtitle;

  /// Names the school of jurisprudence the content follows.
  ///
  /// In en, this message translates to:
  /// **'Shafiʿi school'**
  String get madhabLabel;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'This guide explains, step by step, how to wash, shroud, pray over and supplicate for a deceased Muslim — with dignity and respect.'**
  String get welcomeBody;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// Primary button on the first-launch language screen.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'The deceased is…'**
  String get homeTitle;

  /// No description provided for @homeIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose the gender of the deceased to see the right guidance.'**
  String get homeIntro;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderMaleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guidance for a deceased man'**
  String get genderMaleSubtitle;

  /// No description provided for @genderFemaleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Guidance for a deceased woman'**
  String get genderFemaleSubtitle;

  /// No description provided for @guideTitleMale.
  ///
  /// In en, this message translates to:
  /// **'Guide for a man'**
  String get guideTitleMale;

  /// No description provided for @guideTitleFemale.
  ///
  /// In en, this message translates to:
  /// **'Guide for a woman'**
  String get guideTitleFemale;

  /// No description provided for @guideIntro.
  ///
  /// In en, this message translates to:
  /// **'Follow the sections in order.'**
  String get guideIntro;

  /// No description provided for @sectionPreparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation & equipment'**
  String get sectionPreparation;

  /// No description provided for @sectionWashing.
  ///
  /// In en, this message translates to:
  /// **'Washing'**
  String get sectionWashing;

  /// No description provided for @sectionShrouding.
  ///
  /// In en, this message translates to:
  /// **'Shrouding'**
  String get sectionShrouding;

  /// No description provided for @sectionPrayer.
  ///
  /// In en, this message translates to:
  /// **'Janazah prayer'**
  String get sectionPrayer;

  /// No description provided for @sectionSupplications.
  ///
  /// In en, this message translates to:
  /// **'Supplications'**
  String get sectionSupplications;

  /// Number of steps in a guide section.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 step} other{{count} steps}}'**
  String stepCount(int count);

  /// No description provided for @stepProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String stepProgress(int current, int total);

  /// No description provided for @comingNextPhase.
  ///
  /// In en, this message translates to:
  /// **'This section will be added in the next development phase.'**
  String get comingNextPhase;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navGuide.
  ///
  /// In en, this message translates to:
  /// **'Guide'**
  String get navGuide;

  /// No description provided for @navPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get navPrayer;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get settingsAbout;

  /// No description provided for @settingsAboutBody.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · Shafiʿi school'**
  String settingsAboutBody(String version);

  /// No description provided for @settingsOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline access'**
  String get settingsOffline;

  /// No description provided for @settingsOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'All content is stored on this device. No internet needed.'**
  String get settingsOfflineBody;

  /// No description provided for @settingsReferences.
  ///
  /// In en, this message translates to:
  /// **'Islamic references'**
  String get settingsReferences;

  /// No description provided for @settingsReferencesBody.
  ///
  /// In en, this message translates to:
  /// **'Minhāj al-Ṭālibīn · al-Majmūʿ · al-Adhkār'**
  String get settingsReferencesBody;

  /// No description provided for @textSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get textSmaller;

  /// No description provided for @textLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get textLarger;

  /// No description provided for @settingsVerification.
  ///
  /// In en, this message translates to:
  /// **'Verification status'**
  String get settingsVerification;

  /// Accessibility label for the language switcher control.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get languageSwitcherLabel;

  /// No description provided for @textDirectionLtr.
  ///
  /// In en, this message translates to:
  /// **'Left to right'**
  String get textDirectionLtr;

  /// No description provided for @textDirectionRtl.
  ///
  /// In en, this message translates to:
  /// **'Right to left'**
  String get textDirectionRtl;

  /// No description provided for @rulingLabel.
  ///
  /// In en, this message translates to:
  /// **'Ruling:'**
  String get rulingLabel;

  /// No description provided for @rulingFardKifayah.
  ///
  /// In en, this message translates to:
  /// **'Communal obligation'**
  String get rulingFardKifayah;

  /// No description provided for @rulingWajib.
  ///
  /// In en, this message translates to:
  /// **'Obligatory'**
  String get rulingWajib;

  /// No description provided for @rulingSunnah.
  ///
  /// In en, this message translates to:
  /// **'Sunnah'**
  String get rulingSunnah;

  /// No description provided for @rulingMustahabb.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get rulingMustahabb;

  /// No description provided for @rulingMubah.
  ///
  /// In en, this message translates to:
  /// **'Permissible'**
  String get rulingMubah;

  /// No description provided for @rulingMakruh.
  ///
  /// In en, this message translates to:
  /// **'Disliked'**
  String get rulingMakruh;

  /// No description provided for @rulingHaram.
  ///
  /// In en, this message translates to:
  /// **'Forbidden'**
  String get rulingHaram;

  /// No description provided for @rulingDisputed.
  ///
  /// In en, this message translates to:
  /// **'Disputed'**
  String get rulingDisputed;

  /// No description provided for @verificationDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft — awaiting scholar review'**
  String get verificationDraft;

  /// No description provided for @verificationApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved by a Shafiʿi scholar'**
  String get verificationApproved;

  /// No description provided for @verificationNeedsRevision.
  ///
  /// In en, this message translates to:
  /// **'Returned for revision'**
  String get verificationNeedsRevision;

  /// No description provided for @draftBanner.
  ///
  /// In en, this message translates to:
  /// **'Religious content is a draft awaiting approval by a Shafiʿi scholar.'**
  String get draftBanner;

  /// No description provided for @contentWithheld.
  ///
  /// In en, this message translates to:
  /// **'This content is awaiting scholar approval and is not shown yet.'**
  String get contentWithheld;

  /// No description provided for @translationLabel.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get translationLabel;

  /// No description provided for @explanationLabel.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get explanationLabel;

  /// No description provided for @referencesLabel.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get referencesLabel;

  /// Shown when a supplication has no approved translation in the current language. Never replace with machine translation.
  ///
  /// In en, this message translates to:
  /// **'An approved translation in this language is not available yet. The original Arabic is shown.'**
  String get translationMissing;

  /// No description provided for @explanationMissing.
  ///
  /// In en, this message translates to:
  /// **'This explanation is not yet available in your language.'**
  String get explanationMissing;

  /// No description provided for @contentLoadError.
  ///
  /// In en, this message translates to:
  /// **'The guide content could not be loaded. Please reinstall the app.'**
  String get contentLoadError;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @washingTitleMale.
  ///
  /// In en, this message translates to:
  /// **'Washing a deceased man'**
  String get washingTitleMale;

  /// No description provided for @washingTitleFemale.
  ///
  /// In en, this message translates to:
  /// **'Washing a deceased woman'**
  String get washingTitleFemale;

  /// No description provided for @washingIntro.
  ///
  /// In en, this message translates to:
  /// **'Prepare the equipment, read the preparation, then follow the steps in order.'**
  String get washingIntro;

  /// No description provided for @draftGuideBanner.
  ///
  /// In en, this message translates to:
  /// **'DRAFT — not yet verified. Do not rely on this guide until a qualified Shafiʿi scholar approves it.'**
  String get draftGuideBanner;

  /// No description provided for @equipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Required equipment'**
  String get equipmentTitle;

  /// No description provided for @equipmentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String equipmentCount(int count);

  /// No description provided for @equipmentReady.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} ready'**
  String equipmentReady(int done, int total);

  /// No description provided for @equipmentRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get equipmentRequired;

  /// No description provided for @equipmentRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get equipmentRecommended;

  /// No description provided for @equipmentPractical.
  ///
  /// In en, this message translates to:
  /// **'Practical — hygiene'**
  String get equipmentPractical;

  /// No description provided for @equipmentRequiredNote.
  ///
  /// In en, this message translates to:
  /// **'Only pure water and covering the awrah are strictly required. Everything else is recommended or practical.'**
  String get equipmentRequiredNote;

  /// No description provided for @checklistReset.
  ///
  /// In en, this message translates to:
  /// **'Clear checklist'**
  String get checklistReset;

  /// No description provided for @preparationTitle.
  ///
  /// In en, this message translates to:
  /// **'Before washing'**
  String get preparationTitle;

  /// No description provided for @preparationCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 topic} other{{count} topics}}'**
  String preparationCount(int count);

  /// No description provided for @stepGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step washing'**
  String get stepGuideTitle;

  /// No description provided for @startGuide.
  ///
  /// In en, this message translates to:
  /// **'Start the guide'**
  String get startGuide;

  /// No description provided for @resumeGuide.
  ///
  /// In en, this message translates to:
  /// **'Resume at step {step}'**
  String resumeGuide(int step);

  /// No description provided for @restartGuide.
  ///
  /// In en, this message translates to:
  /// **'Restart from step 1'**
  String get restartGuide;

  /// No description provided for @restartConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restart the guide?'**
  String get restartConfirmTitle;

  /// No description provided for @restartConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress in this guide will be cleared.'**
  String get restartConfirmBody;

  /// No description provided for @restartAction.
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get restartAction;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @guideCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get guideCompletedBadge;

  /// No description provided for @backToOverview.
  ///
  /// In en, this message translates to:
  /// **'Back to overview'**
  String get backToOverview;

  /// No description provided for @precautionsLabel.
  ///
  /// In en, this message translates to:
  /// **'Important precautions'**
  String get precautionsLabel;

  /// No description provided for @illustrationPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Illustration not available yet'**
  String get illustrationPlaceholder;

  /// No description provided for @illustrationDraft.
  ///
  /// In en, this message translates to:
  /// **'Illustration · awaiting review'**
  String get illustrationDraft;

  /// No description provided for @completionTitle.
  ///
  /// In en, this message translates to:
  /// **'Washing guide completed'**
  String get completionTitle;

  /// No description provided for @completionBody.
  ///
  /// In en, this message translates to:
  /// **'You have gone through every step. The next stage is shrouding.'**
  String get completionBody;

  /// No description provided for @continueToShrouding.
  ///
  /// In en, this message translates to:
  /// **'Continue to shrouding'**
  String get continueToShrouding;

  /// No description provided for @shroudingComingSoon.
  ///
  /// In en, this message translates to:
  /// **'The shrouding module will be added in the next phase.'**
  String get shroudingComingSoon;

  /// No description provided for @reviewAgain.
  ///
  /// In en, this message translates to:
  /// **'Review the guide again'**
  String get reviewAgain;

  /// No description provided for @guideWithheld.
  ///
  /// In en, this message translates to:
  /// **'This guide is awaiting approval by a qualified Shafiʿi scholar and cannot be shown yet.'**
  String get guideWithheld;

  /// No description provided for @guideEmpty.
  ///
  /// In en, this message translates to:
  /// **'No steps are available for this guide.'**
  String get guideEmpty;

  /// No description provided for @contentPartiallyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Some content could not be loaded and has been hidden.'**
  String get contentPartiallyInvalid;

  /// No description provided for @shroudingTitleMale.
  ///
  /// In en, this message translates to:
  /// **'Shrouding a deceased man'**
  String get shroudingTitleMale;

  /// No description provided for @shroudingTitleFemale.
  ///
  /// In en, this message translates to:
  /// **'Shrouding a deceased woman'**
  String get shroudingTitleFemale;

  /// No description provided for @shroudingIntro.
  ///
  /// In en, this message translates to:
  /// **'Prepare the shroud materials, read the preparation, then follow the steps in order.'**
  String get shroudingIntro;

  /// No description provided for @materialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shroud materials'**
  String get materialsTitle;

  /// No description provided for @materialsRequiredNote.
  ///
  /// In en, this message translates to:
  /// **'Obligatory: at least one garment covering the body — how much it must cover awaits the scholar\'s decision. The full set of pieces and the accessories are recommended.'**
  String get materialsRequiredNote;

  /// No description provided for @clothPiecesTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloth pieces'**
  String get clothPiecesTitle;

  /// No description provided for @clothPiecesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recommended piece} other{{count} recommended pieces}}'**
  String clothPiecesCount(int count);

  /// Number of cloth pieces, e.g. ×3.
  ///
  /// In en, this message translates to:
  /// **'×{count}'**
  String quantityTimes(int count);

  /// No description provided for @equipmentOptional.
  ///
  /// In en, this message translates to:
  /// **'Permitted (optional)'**
  String get equipmentOptional;

  /// No description provided for @shroudPrepTitle.
  ///
  /// In en, this message translates to:
  /// **'Before shrouding'**
  String get shroudPrepTitle;

  /// No description provided for @shroudStepGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step shrouding'**
  String get shroudStepGuideTitle;

  /// No description provided for @shroudCompletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Shrouding guide completed'**
  String get shroudCompletionTitle;

  /// No description provided for @shroudCompletionBody.
  ///
  /// In en, this message translates to:
  /// **'You have gone through every step. The next stage is the Janazah prayer.'**
  String get shroudCompletionBody;

  /// No description provided for @continueToPrayer.
  ///
  /// In en, this message translates to:
  /// **'Continue to the Janazah prayer'**
  String get continueToPrayer;

  /// No description provided for @prayerComingSoon.
  ///
  /// In en, this message translates to:
  /// **'The Janazah prayer module will be added in the next phase.'**
  String get prayerComingSoon;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copyText;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @prayerTitleMale.
  ///
  /// In en, this message translates to:
  /// **'Janazah prayer for a man'**
  String get prayerTitleMale;

  /// No description provided for @prayerTitleFemale.
  ///
  /// In en, this message translates to:
  /// **'Janazah prayer for a woman'**
  String get prayerTitleFemale;

  /// No description provided for @prayerIntro.
  ///
  /// In en, this message translates to:
  /// **'Learn about the prayer, see how the rows are arranged, then go through the four takbīrs.'**
  String get prayerIntro;

  /// No description provided for @prayerAboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About the Janazah prayer'**
  String get prayerAboutTitle;

  /// No description provided for @prayerArrangementTitle.
  ///
  /// In en, this message translates to:
  /// **'Positions and rows'**
  String get prayerArrangementTitle;

  /// No description provided for @prayerStepGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'The four takbīrs'**
  String get prayerStepGuideTitle;

  /// No description provided for @prayerNotice.
  ///
  /// In en, this message translates to:
  /// **'Educational guidance: learn this before the prayer. You do not need to use your phone during the prayer itself.'**
  String get prayerNotice;

  /// No description provided for @prayerCompletionTitle.
  ///
  /// In en, this message translates to:
  /// **'You have learned the four takbīrs'**
  String get prayerCompletionTitle;

  /// No description provided for @prayerCompletionBody.
  ///
  /// In en, this message translates to:
  /// **'You have gone through the whole Janazah prayer.'**
  String get prayerCompletionBody;

  /// No description provided for @returnHome.
  ///
  /// In en, this message translates to:
  /// **'Return to Home'**
  String get returnHome;

  /// No description provided for @librarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Funeral supplications for a man or a woman'**
  String get librarySubtitle;

  /// No description provided for @modeQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick reference'**
  String get modeQuick;

  /// No description provided for @modeSteps.
  ///
  /// In en, this message translates to:
  /// **'Step by step'**
  String get modeSteps;

  /// No description provided for @expandAll.
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get expandAll;

  /// No description provided for @collapseAll.
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get collapseAll;

  /// No description provided for @openInSteps.
  ///
  /// In en, this message translates to:
  /// **'Open step by step'**
  String get openInSteps;

  /// No description provided for @backToList.
  ///
  /// In en, this message translates to:
  /// **'All steps'**
  String get backToList;

  /// No description provided for @jumpToStep.
  ///
  /// In en, this message translates to:
  /// **'Go to a step'**
  String get jumpToStep;

  /// No description provided for @completionSection.
  ///
  /// In en, this message translates to:
  /// **'Completion'**
  String get completionSection;

  /// No description provided for @showSupplication.
  ///
  /// In en, this message translates to:
  /// **'Show supplication'**
  String get showSupplication;

  /// No description provided for @hideSupplication.
  ///
  /// In en, this message translates to:
  /// **'Hide supplication'**
  String get hideSupplication;

  /// No description provided for @genderGuideIntro.
  ///
  /// In en, this message translates to:
  /// **'Open any section directly — they do not need to be done in order.'**
  String get genderGuideIntro;

  /// No description provided for @supplicationsPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Supplications'**
  String get supplicationsPreviewTitle;

  /// No description provided for @arabicOriginalLabel.
  ///
  /// In en, this message translates to:
  /// **'Original Arabic text'**
  String get arabicOriginalLabel;

  /// No description provided for @updatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Content updates'**
  String get updatesTitle;

  /// No description provided for @updatesOfflineReady.
  ///
  /// In en, this message translates to:
  /// **'All guidance is stored on this phone and works offline.'**
  String get updatesOfflineReady;

  /// No description provided for @updatesInstalledVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed content: version {version}'**
  String updatesInstalledVersion(int version);

  /// No description provided for @updatesSourceBundled.
  ///
  /// In en, this message translates to:
  /// **'Included with the app'**
  String get updatesSourceBundled;

  /// No description provided for @updatesSourceRemote.
  ///
  /// In en, this message translates to:
  /// **'Downloaded update'**
  String get updatesSourceRemote;

  /// No description provided for @updatesLastSuccess.
  ///
  /// In en, this message translates to:
  /// **'Last successful check: {date}'**
  String updatesLastSuccess(String date);

  /// No description provided for @updatesNever.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get updatesNever;

  /// No description provided for @updatesCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get updatesCheck;

  /// No description provided for @updatesChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get updatesChecking;

  /// No description provided for @updatesUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Content is up to date.'**
  String get updatesUpToDate;

  /// No description provided for @updatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available: version {version}'**
  String updatesAvailable(int version);

  /// No description provided for @updatesDownload.
  ///
  /// In en, this message translates to:
  /// **'Download update'**
  String get updatesDownload;

  /// No description provided for @updatesDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading… you can keep using the guide.'**
  String get updatesDownloading;

  /// No description provided for @updatesInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get updatesInstalling;

  /// No description provided for @updatesSuccess.
  ///
  /// In en, this message translates to:
  /// **'Updated to version {version}. It is used the next time you open a guide.'**
  String updatesSuccess(int version);

  /// No description provided for @updatesOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the update server. Your guidance still works offline.'**
  String get updatesOffline;

  /// No description provided for @updatesFailed.
  ///
  /// In en, this message translates to:
  /// **'The update could not be installed. Your current content was kept.'**
  String get updatesFailed;

  /// No description provided for @updatesFailedStorage.
  ///
  /// In en, this message translates to:
  /// **'Not enough storage for the update. Your current content was kept.'**
  String get updatesFailedStorage;

  /// No description provided for @updatesNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Online updates are not set up in this build. All content is included in the app.'**
  String get updatesNotConfigured;

  /// No description provided for @homeWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get homeWelcomeTitle;

  /// No description provided for @homeWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Clear religious guidance, Shafiʿi school.'**
  String get homeWelcomeBody;

  /// No description provided for @moduleWashingDesc.
  ///
  /// In en, this message translates to:
  /// **'How to wash the deceased correctly'**
  String get moduleWashingDesc;

  /// No description provided for @moduleShroudingDesc.
  ///
  /// In en, this message translates to:
  /// **'How to shroud and wrap the deceased'**
  String get moduleShroudingDesc;

  /// No description provided for @modulePrayerDesc.
  ///
  /// In en, this message translates to:
  /// **'The four takbirs and how to pray'**
  String get modulePrayerDesc;

  /// No description provided for @moduleDuasDesc.
  ///
  /// In en, this message translates to:
  /// **'Supplications recited for the deceased'**
  String get moduleDuasDesc;

  /// No description provided for @comingSoonModules.
  ///
  /// In en, this message translates to:
  /// **'Coming soon: Last moments · Burial · Condolence'**
  String get comingSoonModules;

  /// No description provided for @deceasedGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender of the deceased'**
  String get deceasedGenderLabel;

  /// No description provided for @textSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSizeLabel;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'so'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'so':
      return AppLocalizationsSo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
