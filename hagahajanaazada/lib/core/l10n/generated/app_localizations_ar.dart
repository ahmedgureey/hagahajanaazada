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
  String get progress => 'التقدم';

  @override
  String get washingTitleMale => 'غسل الميت (الرجل)';

  @override
  String get washingTitleFemale => 'غسل الميتة (المرأة)';

  @override
  String get washingIntro =>
      'جهِّز الأدوات، واقرأ التهيئة، ثم اتبع الخطوات بالترتيب.';

  @override
  String get draftGuideBanner =>
      'مسودة — لم تُعتمد بعد. لا تعتمد على هذا الدليل حتى يعتمده عالم شافعي مؤهَّل.';

  @override
  String get equipmentTitle => 'الأدوات اللازمة';

  @override
  String equipmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أداة',
      many: '$count أداة',
      few: '$count أدوات',
      two: 'أداتان',
      one: 'أداة واحدة',
      zero: 'لا أدوات',
    );
    return '$_temp0';
  }

  @override
  String equipmentReady(int done, int total) {
    return '$done من $total جاهزة';
  }

  @override
  String get equipmentRequired => 'لازم';

  @override
  String get equipmentRecommended => 'مستحب';

  @override
  String get equipmentPractical => 'عملي — للنظافة والوقاية';

  @override
  String get equipmentRequiredNote =>
      'اللازم فقط: الماء الطهور وستر العورة، وما سوى ذلك مستحب أو عملي.';

  @override
  String get checklistReset => 'مسح القائمة';

  @override
  String get preparationTitle => 'قبل الغسل';

  @override
  String preparationCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count موضوع',
      many: '$count موضوعًا',
      few: '$count موضوعات',
      two: 'موضوعان',
      one: 'موضوع واحد',
      zero: 'لا موضوعات',
    );
    return '$_temp0';
  }

  @override
  String get stepGuideTitle => 'الغسل خطوةً بخطوة';

  @override
  String get startGuide => 'ابدأ الدليل';

  @override
  String resumeGuide(int step) {
    return 'تابع من الخطوة $step';
  }

  @override
  String get restartGuide => 'ابدأ من الخطوة الأولى';

  @override
  String get restartConfirmTitle => 'إعادة بدء الدليل؟';

  @override
  String get restartConfirmBody => 'سيُمسح تقدُّمك في هذا الدليل.';

  @override
  String get restartAction => 'إعادة البدء';

  @override
  String get cancel => 'إلغاء';

  @override
  String get guideCompletedBadge => 'مكتمل';

  @override
  String get backToOverview => 'العودة إلى صفحة الدليل';

  @override
  String get precautionsLabel => 'تنبيهات مهمة';

  @override
  String get illustrationPlaceholder => 'الرسم التوضيحي غير متوفر بعد';

  @override
  String get illustrationDraft => 'رسم توضيحي · بانتظار المراجعة';

  @override
  String get completionTitle => 'اكتمل دليل الغسل';

  @override
  String get completionBody =>
      'لقد مررت بجميع الخطوات. المرحلة التالية هي التكفين.';

  @override
  String get continueToShrouding => 'الانتقال إلى التكفين';

  @override
  String get shroudingComingSoon => 'سيُضاف قسم التكفين في المرحلة التالية.';

  @override
  String get reviewAgain => 'مراجعة الدليل مرة أخرى';

  @override
  String get guideWithheld =>
      'هذا الدليل بانتظار اعتماد عالم شافعي مؤهَّل، ولا يمكن عرضه بعد.';

  @override
  String get guideEmpty => 'لا توجد خطوات لهذا الدليل.';

  @override
  String get contentPartiallyInvalid => 'تعذَّر تحميل بعض المحتوى فأُخفي.';

  @override
  String get shroudingTitleMale => 'تكفين الميت (الرجل)';

  @override
  String get shroudingTitleFemale => 'تكفين الميتة (المرأة)';

  @override
  String get shroudingIntro =>
      'جهِّز مواد الكفن، واقرأ التهيئة، ثم اتبع الخطوات بالترتيب.';

  @override
  String get materialsTitle => 'مواد الكفن';

  @override
  String get materialsRequiredNote =>
      'الواجب: ثوب واحد على الأقل يستر البدن، وقدر ما يستره بانتظار قرار العالم. وتمام القطع والأدوات مستحب.';

  @override
  String get clothPiecesTitle => 'قطع الكفن';

  @override
  String clothPiecesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطعة مستحبة',
      many: '$count قطعة مستحبة',
      few: '$count قطع مستحبة',
      two: 'قطعتان مستحبتان',
      one: 'قطعة واحدة مستحبة',
      zero: 'لا قطع',
    );
    return '$_temp0';
  }

  @override
  String quantityTimes(int count) {
    return '×$count';
  }

  @override
  String get equipmentOptional => 'جائز (اختياري)';

  @override
  String get shroudPrepTitle => 'قبل التكفين';

  @override
  String get shroudStepGuideTitle => 'التكفين خطوةً بخطوة';

  @override
  String get shroudCompletionTitle => 'اكتمل دليل التكفين';

  @override
  String get shroudCompletionBody =>
      'لقد مررت بجميع الخطوات. المرحلة التالية هي صلاة الجنازة.';

  @override
  String get continueToPrayer => 'الانتقال إلى صلاة الجنازة';

  @override
  String get prayerComingSoon => 'سيُضاف قسم صلاة الجنازة في المرحلة التالية.';

  @override
  String get copyText => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get prayerTitleMale => 'صلاة الجنازة على الرجل';

  @override
  String get prayerTitleFemale => 'صلاة الجنازة على المرأة';

  @override
  String get prayerIntro =>
      'تعرَّف على الصلاة، وانظر ترتيب الصفوف، ثم مرَّ على التكبيرات الأربع.';

  @override
  String get prayerAboutTitle => 'عن صلاة الجنازة';

  @override
  String get prayerArrangementTitle => 'المواقف والصفوف';

  @override
  String get prayerStepGuideTitle => 'التكبيرات الأربع';

  @override
  String get prayerNotice =>
      'إرشاد تعليمي: تعلَّمه قبل الصلاة، ولا حاجة إلى استعمال الهاتف أثناء الصلاة نفسها.';

  @override
  String get prayerCompletionTitle => 'تعلَّمت التكبيرات الأربع';

  @override
  String get prayerCompletionBody => 'لقد مررت على صلاة الجنازة كاملة.';

  @override
  String get returnHome => 'العودة إلى الرئيسية';

  @override
  String get librarySubtitle => 'أدعية الجنازة للرجل والمرأة';

  @override
  String get modeQuick => 'مرجع سريع';

  @override
  String get modeSteps => 'خطوة بخطوة';

  @override
  String get expandAll => 'توسيع الكل';

  @override
  String get collapseAll => 'طي الكل';

  @override
  String get openInSteps => 'افتح خطوة بخطوة';

  @override
  String get backToList => 'كل الخطوات';

  @override
  String get jumpToStep => 'انتقل إلى خطوة';

  @override
  String get completionSection => 'الإتمام';

  @override
  String get showSupplication => 'إظهار الدعاء';

  @override
  String get hideSupplication => 'إخفاء الدعاء';

  @override
  String get genderGuideIntro => 'افتح أي قسم مباشرة، ولا يلزم الترتيب.';

  @override
  String get supplicationsPreviewTitle => 'الأدعية';

  @override
  String get arabicOriginalLabel => 'النص العربي الأصلي';

  @override
  String get updatesTitle => 'تحديثات المحتوى';

  @override
  String get updatesOfflineReady =>
      'جميع الإرشادات محفوظة على هذا الهاتف وتعمل دون إنترنت.';

  @override
  String updatesInstalledVersion(int version) {
    return 'المحتوى المثبّت: الإصدار $version';
  }

  @override
  String get updatesSourceBundled => 'مضمَّن مع التطبيق';

  @override
  String get updatesSourceRemote => 'تحديث تم تنزيله';

  @override
  String updatesLastSuccess(String date) {
    return 'آخر تحقق ناجح: $date';
  }

  @override
  String get updatesNever => 'لم يتم التحقق بعد';

  @override
  String get updatesCheck => 'التحقق من التحديثات';

  @override
  String get updatesChecking => 'جارٍ التحقق…';

  @override
  String get updatesUpToDate => 'المحتوى محدَّث.';

  @override
  String updatesAvailable(int version) {
    return 'يتوفر تحديث: الإصدار $version';
  }

  @override
  String get updatesDownload => 'تنزيل التحديث';

  @override
  String get updatesDownloading => 'جارٍ التنزيل… يمكنك متابعة استخدام الدليل.';

  @override
  String get updatesInstalling => 'جارٍ التثبيت…';

  @override
  String updatesSuccess(int version) {
    return 'تم التحديث إلى الإصدار $version. سيُستخدم عند فتح الدليل في المرة القادمة.';
  }

  @override
  String get updatesOffline =>
      'تعذّر الوصول إلى خادم التحديثات. ما زالت الإرشادات تعمل دون إنترنت.';

  @override
  String get updatesFailed =>
      'تعذّر تثبيت التحديث. تم الإبقاء على المحتوى الحالي.';

  @override
  String get updatesFailedStorage =>
      'لا توجد مساحة تخزين كافية للتحديث. تم الإبقاء على المحتوى الحالي.';

  @override
  String get updatesNotConfigured =>
      'التحديثات عبر الإنترنت غير مفعّلة في هذا الإصدار. كل المحتوى مضمَّن في التطبيق.';

  @override
  String get homeWelcomeTitle => 'مرحبًا بك';

  @override
  String get homeWelcomeBody => 'إرشاد شرعي واضح على المذهب الشافعي.';

  @override
  String get moduleWashingDesc => 'كيفية غسل الميت غسلًا شرعيًا';

  @override
  String get moduleShroudingDesc => 'كيفية تكفين الميت ولفّه';

  @override
  String get modulePrayerDesc => 'التكبيرات الأربع وكيفية الصلاة';

  @override
  String get moduleDuasDesc => 'الأدعية التي تُقرأ للميت';

  @override
  String get comingSoonModules => 'قريبًا: الاحتضار · الدفن · التعزية';

  @override
  String get deceasedGenderLabel => 'جنس المتوفى';

  @override
  String get textSizeLabel => 'حجم الخط';
}
