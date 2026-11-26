import 'package:flutter/material.dart';

import '../../core/localization/localization_config.dart';
import '../../core/preferences/user_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/guide_cards.dart';
import '../../core/widgets/language_switcher.dart';
import '../../core/widgets/module_art.dart';
import '../../core/widgets/status_badges.dart';
import '../content/domain/content_enums.dart';
import '../prayer/prayer_module.dart';
import '../settings/settings_screen.dart';
import '../shrouding/shrouding_module.dart';
import '../supplications/supplications_screen.dart';
import '../washing/washing_module.dart';

/// Home (design v2): green header, a short welcome, and the four modules.
/// Each module opens directly; the gender is chosen inside the module and
/// starts on the gender used last.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final prefs = UserPreferencesScope.of(context);
    final gender = prefs.lastGender ?? DeceasedGender.male;

    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

    return Scaffold(
      body: Column(
        children: [
          _Header(onSettings: () => open(const SettingsScreen())),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(color: Color(0x14145C48), blurRadius: 22, offset: Offset(0, 6)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          l10n.homeWelcomeTitle,
                          key: const ValueKey('home-welcome'),
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l10n.homeWelcomeBody,
                          textAlign: TextAlign.center,
                          style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                ),
                GuideCategoryCard(
                  key: const ValueKey('module-washing'),
                  title: l10n.sectionWashing,
                  subtitle: l10n.moduleWashingDesc,
                  art: ModuleArt.washing,
                  artBackground: AppColors.primaryTint,
                  onTap: () => open(WashingOverviewScreen(gender: gender)),
                ),
                const SizedBox(height: 12),
                GuideCategoryCard(
                  key: const ValueKey('module-shrouding'),
                  title: l10n.sectionShrouding,
                  subtitle: l10n.moduleShroudingDesc,
                  art: ModuleArt.shrouding,
                  artBackground: const Color(0xFFF4F1EA),
                  onTap: () => open(ShroudingOverviewScreen(gender: gender)),
                ),
                const SizedBox(height: 12),
                GuideCategoryCard(
                  key: const ValueKey('module-prayer'),
                  title: l10n.sectionPrayer,
                  subtitle: l10n.modulePrayerDesc,
                  art: ModuleArt.prayer,
                  artBackground: AppColors.primaryTint,
                  onTap: () => open(PrayerOverviewScreen(gender: gender)),
                ),
                const SizedBox(height: 12),
                GuideCategoryCard(
                  key: const ValueKey('module-duas'),
                  title: l10n.sectionSupplications,
                  subtitle: l10n.moduleDuasDesc,
                  art: ModuleArt.duas,
                  artBackground: AppColors.goldTint,
                  onTap: () => open(const SupplicationsScreen()),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD2DCD7)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.schedule, size: 18, color: AppColors.muted),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.comingSoonModules, style: textTheme.bodySmall)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const DraftNotice(),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        onDuas: () => open(const SupplicationsScreen()),
        onSettings: () => open(const SettingsScreen()),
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
      color: AppColors.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 14),
          child: Row(
            children: [
              const ModuleArtView(ModuleArt.brandMark, width: 32, height: 32),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.appName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              // Shrinks instead of overflowing on small phones with large text.
              const Flexible(
                flex: 2,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: LanguageSwitcher.compact(onDark: true),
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
        ),
      ),
    );
  }
}

/// Home · Supplications · Settings. Kept to three destinations.
class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.onDuas, required this.onSettings});

  final VoidCallback onDuas;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget item(Key key, IconData icon, String label, VoidCallback? onTap, {bool current = false}) {
      final color = current ? AppColors.primary : AppColors.muted;
      return Expanded(
        child: Semantics(
          selected: current,
          button: true,
          child: InkWell(
            key: key,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 60),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: color,
                      fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            item(const ValueKey('nav-home'), Icons.home_rounded, l10n.navHome, null, current: true),
            item(
              const ValueKey('open-library'),
              Icons.menu_book_outlined,
              l10n.sectionSupplications,
              onDuas,
            ),
            item(
              const ValueKey('nav-settings'),
              Icons.settings_outlined,
              l10n.navSettings,
              onSettings,
            ),
          ],
        ),
      ),
    );
  }
}
