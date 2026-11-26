import 'package:flutter/widgets.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../content/domain/content_enums.dart';
import '../domain/guide_module_content.dart';

typedef L10nText = String Function(AppLocalizations l10n);

/// Everything that differs between modules on screen: the UI strings (from
/// ARB files) and where the completion screen leads. Religious content never
/// lives here — it comes from the module's JSON file.
class GuideModuleUi {
  const GuideModuleUi({
    required this.kind,
    required this.title,
    required this.intro,
    required this.materialsTitle,
    required this.materialsNote,
    required this.preparationTitle,
    required this.stepGuideTitle,
    required this.stepIcon,
    required this.completionTitle,
    required this.completionBody,
    required this.nextModuleLabel,
    required this.nextModuleComingSoon,
    this.showClothSummary = false,
    this.arrangementTitle,
    this.stepNotice,
    this.showTextSizeControls = false,
    this.returnHomeOnComplete = false,
    this.nextModule,
    this.banner,
  });

  /// Wide illustration at the top of the module (a [ModuleArt] string).
  final String? banner;

  final GuideModuleKind kind;
  final String Function(AppLocalizations l10n, DeceasedGender gender) title;
  final L10nText intro;
  final L10nText materialsTitle;
  final L10nText materialsNote;
  final L10nText preparationTitle;
  final L10nText stepGuideTitle;
  final IconData stepIcon;
  final L10nText completionTitle;
  final L10nText completionBody;
  final L10nText nextModuleLabel;
  final L10nText nextModuleComingSoon;

  /// Show the "cloth pieces" summary at the top of the materials screen.
  final bool showClothSummary;

  /// Title of the optional arrangement section (prayer: positions and rows).
  final L10nText? arrangementTitle;

  /// Short notice shown on every step (prayer: educational, not for use
  /// during the actual prayer).
  final L10nText? stepNotice;

  /// A− / A+ on the step screen (modules with Arabic recitations).
  final bool showTextSizeControls;

  /// Final module: the completion button returns to Home.
  final bool returnHomeOnComplete;

  /// Builds the next module's entry screen for the **same gender**, or
  /// `null` while that module is not available yet.
  final Widget Function(DeceasedGender gender)? nextModule;
}
