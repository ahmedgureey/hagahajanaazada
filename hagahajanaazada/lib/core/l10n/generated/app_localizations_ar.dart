// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'دليل الجنازة';

  @override
  String get appSubtitle => 'دليل أحكام الجنازة';

  @override
  String get madhabLabel => 'على المذهب الشافعي';

  @override
  String get welcomeTitle => 'مرحبًا بك';

  @override
  String get welcomeBody =>
      'يشرح هذا الدليل خطوةً بخطوة غُسل الميت المسلم وتكفينه والصلاة عليه والدعاء له، بما يحفظ كرامته وستره.';

  @override
  String get chooseLanguage => 'اختر اللغة';

  @override
  String get getStarted => 'ابدأ';

  @override
  String get homeTitle => 'المتوفَّى…';

  @override
  String get homeIntro => 'اختر جنس المتوفَّى لعرض الإرشادات المناسبة.';

  @override
  String get genderMale => 'رجل';

  @override
  String get genderFemale => 'امرأة';

  @override
  String get genderMaleSubtitle => 'إرشادات المتوفَّى من الرجال';

  @override
  String get genderFemaleSubtitle => 'إرشادات المتوفَّاة من النساء';

  @override
  String get guideTitleMale => 'دليل الرجل';

  @override
  String get guideTitleFemale => 'دليل المرأة';

  @override
  String get guideIntro => 'اتبع الأقسام بالترتيب.';

  @override
  String get sectionPreparation => 'التجهيز والأدوات';

  @override
  String get sectionWashing => 'الغُسل';

  @override
  String get sectionShrouding => 'التكفين';

  @override
  String get sectionPrayer => 'صلاة الجنازة';

  @override
  String get sectionSupplications => 'الأدعية';

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطوة',
      many: '$count خطوة',
      few: '$count خطوات',
      two: 'خطوتان',
      one: 'خطوة واحدة',
      zero: 'لا خطوات',
    );
    return '$_temp0';
  }

  @override
  String stepProgress(int current, int total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get comingNextPhase => 'سيُضاف هذا القسم في مرحلة التطوير التالية.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navGuide => 'الدليل';

  @override
  String get navPrayer => 'الصلاة';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get previous => 'السابق';

  @override
  String get finish => 'إنهاء';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsAbout => 'عن التطبيق';

  @override
  String settingsAboutBody(String version) {
    return 'الإصدار $version · المذهب الشافعي';
  }

  @override
  String get settingsOffline => 'العمل دون اتصال';

  @override
  String get settingsOfflineBody =>
      'كل المحتوى محفوظ على هذا الجهاز، ولا حاجة إلى الإنترنت.';

  @override
  String get settingsReferences => 'المراجع الشرعية';

  @override
  String get settingsReferencesBody => 'منهاج الطالبين · المجموع · الأذكار';

  @override
  String get textSmaller => 'تصغير الخط';

  @override
  String get textLarger => 'تكبير الخط';

  @override
  String get settingsVerification => 'حالة المراجعة';

  @override
  String get languageSwitcherLabel => 'تغيير اللغة';

  @override
  String get textDirectionLtr => 'من اليسار إلى اليمين';

  @override
  String get textDirectionRtl => 'من اليمين إلى اليسار';

  @override
  String get rulingLabel => 'الحكم:';

  @override
  String get rulingFardKifayah => 'فرض كفاية';

  @override
  String get rulingWajib => 'واجب';

  @override
  String get rulingSunnah => 'سنة';

  @override
  String get rulingMustahabb => 'مستحب';

  @override
  String get rulingMubah => 'مباح';

  @override
  String get rulingMakruh => 'مكروه';

  @override
  String get rulingHaram => 'حرام';

  @override
  String get rulingDisputed => 'مسألة خلافية';

  @override
  String get verificationDraft => 'مسودة — بانتظار مراجعة أهل العلم';

  @override
  String get verificationApproved => 'اعتمده عالم شافعي';

  @override
  String get verificationNeedsRevision => 'أُعيد للمراجعة';

  @override
  String get draftBanner => 'النص الشرعي مسودة بانتظار اعتماد عالم شافعي.';

  @override
  String get contentWithheld =>
      'هذا المحتوى بانتظار اعتماد أهل العلم ولا يُعرض بعد.';

  @override
  String get translationLabel => 'المعنى';

  @override
  String get explanationLabel => 'الشرح';

  @override
  String get referencesLabel => 'المراجع';

  @override
  String get translationMissing =>
      'لا تتوفر بعد ترجمة معتمدة بهذه اللغة، ويُعرض النص العربي الأصلي.';

  @override
  String get explanationMissing => 'هذا الشرح غير متوفر بعد بلغتك.';

  @override
  String get contentLoadError =>
      'تعذَّر تحميل محتوى الدليل. يُرجى إعادة تثبيت التطبيق.';

  @override
  String get supplicationsPreviewTitle => 'الأدعية';

  @override
  String get arabicOriginalLabel => 'النص العربي الأصلي';
}
