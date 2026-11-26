import 'package:flutter/material.dart';

import '../../core/widgets/module_art.dart';
import '../content/domain/content_enums.dart';
import '../guide_module/domain/guide_module_content.dart';
import '../guide_module/presentation/guide_module_ui.dart';
import '../guide_module/presentation/guide_module_screen.dart';
import '../prayer/prayer_module.dart';

/// Takfīn al-mayyit. Content: `assets/content/shrouding.json`.
final GuideModuleUi shroudingModuleUi = GuideModuleUi(
  banner: ModuleArt.shroudingBanner,
  kind: GuideModuleKind.shrouding,
  title: (l10n, g) =>
      g == DeceasedGender.male ? l10n.shroudingTitleMale : l10n.shroudingTitleFemale,
  intro: (l10n) => l10n.shroudingIntro,
  materialsTitle: (l10n) => l10n.materialsTitle,
  materialsNote: (l10n) => l10n.materialsRequiredNote,
  preparationTitle: (l10n) => l10n.shroudPrepTitle,
  stepGuideTitle: (l10n) => l10n.shroudStepGuideTitle,
  stepIcon: Icons.layers_outlined,
  completionTitle: (l10n) => l10n.shroudCompletionTitle,
  completionBody: (l10n) => l10n.shroudCompletionBody,
  nextModuleLabel: (l10n) => l10n.continueToPrayer,
  nextModuleComingSoon: (l10n) => l10n.prayerComingSoon,
  showClothSummary: true,
  // Continues with the same gender into the Janazah prayer.
  nextModule: (g) => PrayerOverviewScreen(gender: g),
);

class ShroudingOverviewScreen extends StatelessWidget {
  const ShroudingOverviewScreen({super.key, required this.gender});

  final DeceasedGender gender;

  @override
  Widget build(BuildContext context) => GuideModuleScreen(ui: shroudingModuleUi, gender: gender);
}
