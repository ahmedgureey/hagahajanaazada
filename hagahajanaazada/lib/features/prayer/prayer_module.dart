import 'package:flutter/material.dart';

import '../../core/widgets/module_art.dart';
import '../content/domain/content_enums.dart';
import '../guide_module/domain/guide_module_content.dart';
import '../guide_module/presentation/guide_module_ui.dart';
import '../guide_module/presentation/guide_module_screen.dart';

/// Ṣalāt al-janāzah. Content: `assets/content/prayer.json`.
/// Overview = "About the prayer" (ruling, conditions, pillars & Sunnahs,
/// preparation, joining late) + "Positions and rows" (diagrams) + the four
/// takbīrs, each with its Arabic recitation in the right masculine/feminine
/// form for the chosen gender.
final GuideModuleUi prayerModuleUi = GuideModuleUi(
  banner: ModuleArt.prayerBanner,
  kind: GuideModuleKind.prayer,
  title: (l10n, g) => g == DeceasedGender.male ? l10n.prayerTitleMale : l10n.prayerTitleFemale,
  intro: (l10n) => l10n.prayerIntro,
  // The prayer needs no materials; the materials card is hidden when empty.
  materialsTitle: (l10n) => l10n.prayerAboutTitle,
  materialsNote: (l10n) => l10n.prayerIntro,
  preparationTitle: (l10n) => l10n.prayerAboutTitle,
  arrangementTitle: (l10n) => l10n.prayerArrangementTitle,
  stepGuideTitle: (l10n) => l10n.prayerStepGuideTitle,
  stepIcon: Icons.mosque_outlined,
  stepNotice: (l10n) => l10n.prayerNotice,
  showTextSizeControls: true,
  completionTitle: (l10n) => l10n.prayerCompletionTitle,
  completionBody: (l10n) => l10n.prayerCompletionBody,
  nextModuleLabel: (l10n) => l10n.returnHome,
  nextModuleComingSoon: (l10n) => l10n.returnHome,
  returnHomeOnComplete: true,
);

class PrayerOverviewScreen extends StatelessWidget {
  const PrayerOverviewScreen({super.key, required this.gender});

  final DeceasedGender gender;

  @override
  Widget build(BuildContext context) => GuideModuleScreen(ui: prayerModuleUi, gender: gender);
}
