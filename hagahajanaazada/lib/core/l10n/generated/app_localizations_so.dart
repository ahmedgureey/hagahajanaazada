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
      'Hage tallaabo-tallaabo ah: maydhista, kafanta, salaadda iyo ducooyinka janaasada.';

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
  String get sectionWashing => 'Mayd Dhaqidda';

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
  String get navHome => 'Bogga Hore';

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
    return 'Nooca $version · Shaafici';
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
  String get verificationDraft => 'Qabyo · sugaya ansixin';

  @override
  String get verificationApproved => 'Waxaa ansixiyay sheekh Shaafici ah';

  @override
  String get verificationNeedsRevision => 'Sixid ayuu u baahan yahay';

  @override
  String get draftBanner =>
      'Qoraalka diiniga ah waa qabyo, wuxuu sugayaa ansixinta culimada.';

  @override
  String get contentWithheld => 'Wuxuu sugayaa ansixinta culimada.';

  @override
  String get translationLabel => 'Macnaha';

  @override
  String get explanationLabel => 'Sharaxaad';

  @override
  String get referencesLabel => 'Tixraacyada';

  @override
  String get translationMissing => 'Tarjumaad weli lama hayo.';

  @override
  String get explanationMissing => 'Sharaxaad weli lama hayo.';

  @override
  String get contentLoadError =>
      'Hagaha lama soo rari karin. Dib u rakib app-ka.';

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
  String get draftGuideBanner => 'Qabyo: weli ma ansixin sheekh Shaafici ah.';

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
    return '$done / $total diyaar';
  }

  @override
  String get equipmentRequired => 'Waajib';

  @override
  String get equipmentRecommended => 'La jecel yahay';

  @override
  String get equipmentPractical => 'Nadaafad iyo ilaalin';

  @override
  String get equipmentRequiredNote =>
      'Waajibku waa biyo daahir ah iyo qarinta cawrada. Inta kale waa la jecel yahay.';

  @override
  String get checklistReset => 'Tirtir';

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
  String get startGuide => 'Bilow tallaabo-tallaabo';

  @override
  String resumeGuide(int step) {
    return 'Ka sii wad tallaabada $step';
  }

  @override
  String get restartGuide => 'Dib u bilow';

  @override
  String get restartConfirmTitle => 'Hagaha dib ma u bilaabaysaa?';

  @override
  String get restartConfirmBody => 'Horumarkaaga waa la tirtirayaa.';

  @override
  String get restartAction => 'Dib u bilow';

  @override
  String get cancel => 'Ka noqo';

  @override
  String get guideCompletedBadge => 'La dhammeeyay';

  @override
  String get backToOverview => 'Ku noqo hagaha';

  @override
  String get precautionsLabel => 'Digniino';

  @override
  String get illustrationPlaceholder => 'Sawir lama hayo';

  @override
  String get illustrationDraft => 'Sawir qabyo ah';

  @override
  String get completionTitle => 'Hagaha maydhista waa la dhammeeyay';

  @override
  String get completionBody =>
      'Tallaabo kasta waad soo martay. Xigta: kafanta.';

  @override
  String get continueToShrouding => 'U gudub kafanta';

  @override
  String get shroudingComingSoon =>
      'Qaybta kafanta waxaa lagu dari doonaa wajiga xiga.';

  @override
  String get reviewAgain => 'Dib u eeg hagaha';

  @override
  String get guideWithheld => 'Hagahan wuxuu sugayaa ansixinta culimada.';

  @override
  String get guideEmpty => 'Tallaabooyin lama hayo.';

  @override
  String get contentPartiallyInvalid => 'Qayb ka mid ah lama soo rari karin.';

  @override
  String get shroudingTitleMale => 'Kafanta ninka dhintay';

  @override
  String get shroudingTitleFemale => 'Kafanta haweeneyda dhimatay';

  @override
  String get shroudingIntro =>
      'Diyaari qalabka kafanka, akhri diyaarinta, kadibna tallaabooyinka u raac siday u kala horreeyaan.';

  @override
  String get materialsTitle => 'Qalabka kafanka';

  @override
  String get materialsRequiredNote =>
      'Waajibku waa ugu yaraan hal maro oo jidhka daboosha (sugaya go\'aanka sheekha). Inta kale waa la jecel yahay.';

  @override
  String get clothPiecesTitle => 'Maryaha kafanka';

  @override
  String clothPiecesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maro oo la jecel yahay',
      one: '1 maro oo la jecel yahay',
    );
    return '$_temp0';
  }

  @override
  String quantityTimes(int count) {
    return '×$count';
  }

  @override
  String get equipmentOptional => 'Bannaan (ikhtiyaari)';

  @override
  String get shroudPrepTitle => 'Ka hor kafanta';

  @override
  String get shroudStepGuideTitle => 'Kafanta tallaabo tallaabo';

  @override
  String get shroudCompletionTitle => 'Hagaha kafanta waa la dhammeeyay';

  @override
  String get shroudCompletionBody =>
      'Tallaabo kasta waad soo martay. Xigta: salaadda janaasada.';

  @override
  String get continueToPrayer => 'U gudub salaadda janaasada';

  @override
  String get prayerComingSoon =>
      'Qaybta salaadda janaasada waxaa lagu dari doonaa wajiga xiga.';

  @override
  String get copyText => 'Koobi';

  @override
  String get copied => 'Waa la koobiyay';

  @override
  String get prayerTitleMale => 'Salaadda janaasada ninka';

  @override
  String get prayerTitleFemale => 'Salaadda janaasada haweeneyda';

  @override
  String get prayerIntro =>
      'Baro salaadda, eeg sida safafka loo habeeyo, kadibna soo mar afarta takbiir.';

  @override
  String get prayerAboutTitle => 'Ku saabsan salaadda janaasada';

  @override
  String get prayerArrangementTitle => 'Imaamka iyo safafka';

  @override
  String get prayerStepGuideTitle => 'Afarta takbiir';

  @override
  String get prayerNotice =>
      'Ka baro ka hor salaadda. Inta lagu jiro, taleefanka looma baahna.';

  @override
  String get prayerCompletionTitle => 'Waxaad baratay afarta takbiir';

  @override
  String get prayerCompletionBody =>
      'Salaadda janaasada oo dhan waad soo martay.';

  @override
  String get returnHome => 'Ku noqo Bogga Hore';

  @override
  String get librarySubtitle => 'Ducooyinka janaasada ee ninka ama haweeneyda';

  @override
  String get modeQuick => 'Tixraac degdeg ah';

  @override
  String get modeSteps => 'Tallaabo tallaabo';

  @override
  String get expandAll => 'Fur dhammaan';

  @override
  String get collapseAll => 'Xir dhammaan';

  @override
  String get openInSteps => 'Tallaabo-tallaabo ku fur';

  @override
  String get backToList => 'Liiska';

  @override
  String get jumpToStep => 'U gudub tallaabo';

  @override
  String get completionSection => 'Dhammaystirka';

  @override
  String get showSupplication => 'Muuji ducada';

  @override
  String get hideSupplication => 'Qari ducada';

  @override
  String get genderGuideIntro =>
      'Qayb kasta si toos ah u fur — looma baahna in loo kala horreysiiyo.';

  @override
  String get supplicationsPreviewTitle => 'Ducooyinka';

  @override
  String get arabicOriginalLabel => 'Qoraalka asalka ah ee Carabiga';

  @override
  String get updatesTitle => 'Cusboonaysiinta nuxurka';

  @override
  String get updatesOfflineReady => 'Wuxuu shaqeeyaa internet la\'aan.';

  @override
  String updatesInstalledVersion(int version) {
    return 'Nooca nuxurka: $version';
  }

  @override
  String get updatesSourceBundled => 'app-ka ku jira';

  @override
  String get updatesSourceRemote => 'la soo dejiyay';

  @override
  String updatesLastSuccess(String date) {
    return 'Hubintii u dambeysay: $date';
  }

  @override
  String get updatesNever => 'Weli lama hubin';

  @override
  String get updatesCheck => 'Hubi cusboonaysiin';

  @override
  String get updatesChecking => 'Waa la hubinayaa…';

  @override
  String get updatesUpToDate => 'Waa nuxurkii u dambeeyay.';

  @override
  String updatesAvailable(int version) {
    return 'Nooca $version waa diyaar.';
  }

  @override
  String get updatesDownload => 'Soo deji';

  @override
  String get updatesDownloading => 'Waa la soo dejinayaa…';

  @override
  String get updatesInstalling => 'Waa la rakibayaa…';

  @override
  String updatesSuccess(int version) {
    return 'Waa la cusboonaysiiyay (nooca $version).';
  }

  @override
  String get updatesOffline =>
      'Server-ka lama gaari karo. Hagaha wuu shaqeynayaa.';

  @override
  String get updatesFailed =>
      'Cusboonaysiintu way fashilantay. Nuxurkii hore waa la hayaa.';

  @override
  String get updatesFailedStorage =>
      'Meel kaydin ah kuma filna. Nuxurkii hore waa la hayaa.';

  @override
  String get updatesNotConfigured =>
      'Cusboonaysiin online ah lagama heli karo noocan.';

  @override
  String get homeWelcomeTitle => 'Ku soo dhowow';

  @override
  String get homeWelcomeBody =>
      'Hagitaan diini ah oo cad, sida madhabka Shaafici.';

  @override
  String get moduleWashingDesc => 'Sida meydka loo dhaqo';

  @override
  String get moduleShroudingDesc => 'Sida meydka loo kafano';

  @override
  String get modulePrayerDesc => 'Afarta takbiir iyo habka salaadda';

  @override
  String get moduleDuasDesc => 'Ducooyinka janaasada';

  @override
  String get comingSoonModules => 'Dhawaan: Sakaraadka · Aaska · Tacsida';

  @override
  String get deceasedGenderLabel => 'Jinsiga qofka dhintay';

  @override
  String get textSizeLabel => 'Cabbirka qoraalka';
}
