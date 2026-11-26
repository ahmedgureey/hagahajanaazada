import 'package:flutter/material.dart';

import '../../core/localization/localization_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/directional_icons.dart';
import '../../core/widgets/language_switcher.dart';
import '../../core/widgets/status_badges.dart';
import '../content/domain/content_enums.dart';
import '../guide/guide_overview_screen.dart';
import '../settings/settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        // Scale the brand name down rather than truncating it next to the
        // language switcher on narrow phones / large text sizes.
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.appName,
            style: textTheme.titleMedium?.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        actions: [
          const LanguageSwitcher.compact(),
          IconButton(
            key: const ValueKey('open-settings'),
            icon: const Icon(Icons.settings_outlined),
            tooltip: l10n.navSettings,
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Text(l10n.homeTitle, style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.homeIntro, style: textTheme.bodyLarge?.copyWith(color: AppColors.muted)),
            const SizedBox(height: 20),
            _GenderCard(
              key: const ValueKey('gender-male'),
              title: l10n.genderMale,
              subtitle: l10n.genderMaleSubtitle,
              icon: Icons.person_outline,
              background: AppColors.primaryTint,
              border: const Color(0xFFDCE7E2),
              accent: AppColors.primary,
              onTap: () => _openGuide(context, DeceasedGender.male),
            ),
            const SizedBox(height: 14),
            _GenderCard(
              key: const ValueKey('gender-female'),
              title: l10n.genderFemale,
              subtitle: l10n.genderFemaleSubtitle,
              icon: Icons.person_2_outlined,
              background: AppColors.goldTint,
              border: const Color(0xFFEDE2CC),
              accent: AppColors.goldText,
              onTap: () => _openGuide(context, DeceasedGender.female),
            ),
            const SizedBox(height: 20),
            const DraftNotice(),
          ],
        ),
      ),
    );
  }

  void _openGuide(BuildContext context, DeceasedGender gender) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => GuideOverviewScreen(gender: gender)));
  }
}

class _GenderCard extends StatelessWidget {
  const _GenderCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.background,
    required this.border,
    required this.accent,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color background;
  final Color border;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 120),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, size: 32, color: accent),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: accent),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(fontSize: 14, color: Color(0xFF3E4C47)),
                      ),
                    ],
                  ),
                ),
                Icon(DirectionalIcons.forward, color: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
