// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class AppLocalizationsSo extends AppLocalizations {
  AppLocalizationsSo([String locale = 'so']) : super(locale);

  @override
  String get appName => 'Hagaha Janaasada';

  @override
  String get appSubtitle => 'Hagaha janaasada Islaamka';

  @override
  String get madhabLabel => 'Madhabka Shaaficiga';

  @override
  String get welcomeTitle => 'Ku soo dhowow';

  @override
  String get welcomeBody =>
      'Hagahan wuxuu kuu sharxayaa, tallaabo tallaabo, sida loo maydho, loo kafano, loogu tukado loona duceeyo qofka muslimka ah ee dhinta — si sharaf iyo xushmad leh.';

  @override
  String get chooseLanguage => 'Dooro luqadda';

  @override
  String get getStarted => 'Bilow';

  @override
  String get homeTitle => 'Qofka dhintay waa…';

  @override
  String get homeIntro =>
      'Dooro jinsiga qofka dhintay si aad u hesho tilmaamaha saxda ah.';

  @override
  String get genderMale => 'Rag';

  @override
  String get genderFemale => 'Dumar';

  @override
  String get genderMaleSubtitle => 'Tilmaamaha ninka dhintay';

  @override
  String get genderFemaleSubtitle => 'Tilmaamaha haweeneyda dhimatay';

  @override
  String get guideTitleMale => 'Hagaha ninka';

  @override
  String get guideTitleFemale => 'Hagaha haweeneyda';

  @override
  String get guideIntro => 'Raac qaybahan siday u kala horreeyaan.';

  @override
  String get sectionPreparation => 'Diyaarinta iyo qalabka';

  @override
  String get sectionWashing => 'Maydhista';

  @override
  String get sectionShrouding => 'Kafanta';

  @override
  String get sectionPrayer => 'Salaadda Janaasada';

  @override
  String get sectionSupplications => 'Ducooyinka';

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tallaabo',
      one: '1 tallaabo',
    );
    return '$_temp0';
  }

  @override
  String stepProgress(int current, int total) {
    return 'Tallaabo $current / $total';
  }

  @override
  String get comingNextPhase =>
      'Qaybtan waxaa lagu dari doonaa wajiga horumarinta ee xiga.';

  @override
  String get navHome => 'Hoyga';

  @override
  String get navGuide => 'Hagaha';

  @override
  String get navPrayer => 'Salaadda';

  @override
  String get navSettings => 'Dejinta';

  @override
  String get back => 'Dib u noqo';

  @override
  String get next => 'Xiga';

  @override
  String get previous => 'Hore';

  @override
  String get finish => 'Dhammee';

  @override
  String get settingsTitle => 'Dejinta';

  @override
  String get settingsLanguage => 'Luqadda';

  @override
  String get settingsAbout => 'Ku saabsan app-ka';

  @override
  String settingsAboutBody(String version) {
    return 'Nooca $version · Madhabka Shaaficiga';
  }

  @override
  String get settingsOffline => 'Internet la\'aan';

  @override
  String get settingsOfflineBody =>
      'Dhammaan waxa ku jira waxay ku kaydsan yihiin qalabkan. Internet looma baahna.';

  @override
  String get settingsReferences => 'Tixraacyada Islaamiga';

  @override
  String get settingsReferencesBody =>
      'Minhaaj al-Daalibiin · Al-Majmuuc · Al-Adhkaar';

  @override
  String get textSmaller => 'Qoraal ka yar';

  @override
  String get textLarger => 'Qoraal ka weyn';

  @override
  String get settingsVerification => 'Xaaladda hubinta';

  @override
  String get languageSwitcherLabel => 'Beddel luqadda';

  @override
  String get textDirectionLtr => 'Bidix ilaa midig';

  @override
  String get textDirectionRtl => 'Midig ilaa bidix';

  @override
  String get rulingLabel => 'Xukunka:';

  @override
  String get rulingFardKifayah => 'Fard Kifaayo';

  @override
  String get rulingWajib => 'Waajib';

  @override
  String get rulingSunnah => 'Sunno';

  @override
  String get rulingMustahabb => 'La jecel yahay';

  @override
  String get rulingMubah => 'Bannaan';

  @override
  String get rulingMakruh => 'Makruuh';

  @override
  String get rulingHaram => 'Xaaraan';

  @override
  String get rulingDisputed => 'Khilaaf';

  @override
  String get verificationDraft =>
      'Qabyo — wuxuu sugayaa dib u eegista culimada';

  @override
  String get verificationApproved => 'Waxaa ansixiyay sheekh Shaafici ah';

  @override
  String get verificationNeedsRevision => 'Dib loogu celiyay sixid';

  @override
  String get draftBanner =>
      'Qoraalka diiniga ah waa qabyo, wuxuu sugayaa ansixinta sheekh Shaafici ah.';

  @override
  String get contentWithheld =>
      'Qoraalkan wuxuu sugayaa ansixinta culimada, weli lama soo bandhigayo.';

  @override
  String get translationLabel => 'Macnaha';

  @override
  String get explanationLabel => 'Sharaxaad';

  @override
  String get referencesLabel => 'Tixraacyada';

  @override
  String get translationMissing =>
      'Tarjumaad la ansixiyay oo luqaddan ah weli lama hayo. Qoraalka asalka ah ee Carabiga ayaa la muujinayaa.';

  @override
  String get explanationMissing => 'Sharaxaaddan weli laguma hayo luqaddaada.';

  @override
  String get contentLoadError =>
      'Waxa ku jira hagaha lama soo rari karin. Fadlan dib u rakib app-ka.';

  @override
  String get progress => 'Horumarka';

  @override
  String get washingTitleMale => 'Maydhista ninka dhintay';

  @override
  String get washingTitleFemale => 'Maydhista haweeneyda dhimatay';

  @override
  String get washingIntro =>
      'Diyaari qalabka, akhri diyaarinta, kadibna tallaabooyinka u raac siday u kala horreeyaan.';

  @override
  String get draftGuideBanner =>
      'QABYO — weli lama hubin. Ha ku tiirsanaan hagahan ilaa sheekh Shaafici ah oo aqoon leh uu ansixiyo.';

  @override
  String get equipmentTitle => 'Qalabka loo baahan yahay';

  @override
  String equipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shay',
      one: '1 shay',
    );
    return '$_temp0';
  }

  @override
  String equipmentReady(int done, int total) {
    return '$done ka mid ah $total waa diyaar';
  }

  @override
  String get equipmentRequired => 'Waajib';

  @override
  String get equipmentRecommended => 'La jecel yahay';

  @override
  String get equipmentPractical => 'Nadaafad iyo ilaalin';

  @override
  String get equipmentRequiredNote =>
      'Waxa kaliya ee waajibka ah waa biyo daahir ah iyo qarinta cawrada. Inta kale waa la jecel yahay ama waa nadaafad.';

  @override
  String get checklistReset => 'Tirtir liiska';

  @override
  String get preparationTitle => 'Ka hor maydhista';

  @override
  String preparationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mawduuc',
      one: '1 mawduuc',
    );
    return '$_temp0';
  }

  @override
  String get stepGuideTitle => 'Maydhista tallaabo tallaabo';

  @override
  String get startGuide => 'Bilow hagaha';

  @override
  String resumeGuide(int step) {
    return 'Ka sii wad tallaabada $step';
  }

  @override
  String get restartGuide => 'Dib uga bilow tallaabada 1';

  @override
  String get restartConfirmTitle => 'Hagaha dib ma u bilaabaysaa?';

  @override
  String get restartConfirmBody => 'Horumarkaaga hagahan waa la tirtirayaa.';

  @override
  String get restartAction => 'Dib u bilow';

  @override
  String get cancel => 'Ka noqo';

  @override
  String get guideCompletedBadge => 'La dhammeeyay';

  @override
  String get backToOverview => 'Ku noqo bogga hagaha';

  @override
  String get precautionsLabel => 'Digniino muhiim ah';

  @override
  String get illustrationPlaceholder => 'Sawirku weli lama hayo';

  @override
  String get illustrationDraft => 'Sawir · wuxuu sugayaa dib u eegis';

  @override
  String get completionTitle => 'Hagaha maydhista waa la dhammeeyay';

  @override
  String get completionBody =>
      'Waad soo martay tallaabo kasta. Marxaladda xigta waa kafanta.';

  @override
  String get continueToShrouding => 'U gudub kafanta';

  @override
  String get shroudingComingSoon =>
      'Qaybta kafanta waxaa lagu dari doonaa wajiga xiga.';

  @override
  String get reviewAgain => 'Dib u eeg hagaha';

  @override
  String get guideWithheld =>
      'Hagahan wuxuu sugayaa ansixinta sheekh Shaafici ah oo aqoon leh, weli lama soo bandhigi karo.';

  @override
  String get guideEmpty => 'Hagahan tallaabooyin looma hayo.';

  @override
  String get contentPartiallyInvalid =>
      'Qaar ka mid ah waxa ku jira lama soo rari karin, waana la qariyay.';

  @override
  String get supplicationsPreviewTitle => 'Ducooyinka';

  @override
  String get arabicOriginalLabel => 'Qoraalka asalka ah ee Carabiga';
}
