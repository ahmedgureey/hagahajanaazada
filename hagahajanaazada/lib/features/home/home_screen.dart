import 'package:flutter/material.dart';

import '../../core/localization/localization_config.dart';
import '../../core/preferences/user_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/guide_cards.dart';
import '../../core/widgets/module_art.dart';
import '../content/domain/content_enums.dart';
import '../prayer/prayer_module.dart';
import '../settings/settings_screen.dart';
import '../shrouding/shrouding_module.dart';
import '../supplications/supplications_screen.dart';
import '../washing/washing_module.dart';

/// Home: the brand header and the four modules — nothing else. Each module
/// opens directly; the gender is chosen inside it (starting on the last one
/// used). Language, text size and updates live in Settings only.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final gender = UserPreferencesScope.of(context).lastGender ?? DeceasedGender.male;

    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

    final modules = [
      (
        'module-washing',
        l10n.sectionWashing,
        l10n.moduleWashingDesc,
        ModuleArt.washing,
        AppColors.primaryTint,
        () => open(WashingOverviewScreen(gender: gender)),
      ),
      (
        'module-shrouding',
        l10n.sectionShrouding,
        l10n.moduleShroudingDesc,
        ModuleArt.shrouding,
        const Color(0xFFF4F1EA),
        () => open(ShroudingOverviewScreen(gender: gender)),
      ),
      (
        'module-prayer',
        l10n.sectionPrayer,
        l10n.modulePrayerDesc,
        ModuleArt.prayer,
        AppColors.primaryTint,
        () => open(PrayerOverviewScreen(gender: gender)),
      ),
      (
        'module-duas',
        l10n.sectionSupplications,
        l10n.moduleDuasDesc,
        ModuleArt.duas,
        AppColors.goldTint,
        () => open(const SupplicationsScreen()),
      ),
    ];

    // The header scrolls with the list, so large text never overflows.
    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Header(onSettings: () => open(const SettingsScreen())),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              children: [
                for (final (i, (key, title, subtitle, art, bg, onTap)) in modules.indexed) ...[
                  if (i > 0) const SizedBox(height: 12),
                  GuideCategoryCard(
                    key: ValueKey(key),
                    title: title,
                    subtitle: subtitle,
                    art: art,
                    artBackground: bg,
                    onTap: onTap,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onSettings});

  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 8, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const ModuleArtView(ModuleArt.brandMark, width: 36, height: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.appName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('open-settings'),
                    icon: const Icon(Icons.settings_outlined, color: Colors.white),
                    tooltip: l10n.navSettings,
                    onPressed: onSettings,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Text(
                  l10n.homeWelcomeBody,
                  key: const ValueKey('home-welcome'),
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.82), fontSize: 15),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
