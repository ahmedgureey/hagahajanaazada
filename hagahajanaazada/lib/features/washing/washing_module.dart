import 'package:flutter/material.dart';

import '../../core/widgets/module_art.dart';
import '../content/domain/content_enums.dart';
import '../guide_module/domain/guide_module_content.dart';
import '../guide_module/guide_module_scope.dart';
import '../guide_module/presentation/guide_module_ui.dart';
import '../guide_module/presentation/guide_module_screen.dart';
import '../shrouding/shrouding_module.dart';

/// Ghusl al-mayyit. Content: `assets/content/washing.json`.
final GuideModuleUi washingModuleUi = GuideModuleUi(
  banner: ModuleArt.washingBanner,
  kind: GuideModuleKind.washing,
  title: (l10n, g) => g == DeceasedGender.male ? l10n.washingTitleMale : l10n.washingTitleFemale,
  intro: (l10n) => l10n.washingIntro,
  materialsTitle: (l10n) => l10n.equipmentTitle,
  materialsNote: (l10n) => l10n.equipmentRequiredNote,
  preparationTitle: (l10n) => l10n.preparationTitle,
  stepGuideTitle: (l10n) => l10n.stepGuideTitle,
  stepIcon: Icons.water_drop_outlined,
  completionTitle: (l10n) => l10n.completionTitle,
  completionBody: (l10n) => l10n.completionBody,
  nextModuleLabel: (l10n) => l10n.continueToShrouding,
  nextModuleComingSoon: (l10n) => l10n.shroudingComingSoon,
  // Continues with the same gender the user chose for washing.
  nextModule: ModuleAvailability.shrouding ? (g) => ShroudingOverviewScreen(gender: g) : null,
);

class WashingOverviewScreen extends StatelessWidget {
  const WashingOverviewScreen({super.key, required this.gender});

  final DeceasedGender gender;

  @override
  Widget build(BuildContext context) => GuideModuleScreen(ui: washingModuleUi, gender: gender);
}
