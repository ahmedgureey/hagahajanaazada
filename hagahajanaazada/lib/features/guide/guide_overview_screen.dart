import 'package:flutter/material.dart';

import '../../core/localization/localization_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/directional_icons.dart';
import '../content/domain/content_enums.dart';
import '../supplications/supplications_screen.dart';
import '../washing/presentation/washing_overview_screen.dart';

/// Lists the five guide sections. Preparation & equipment and Washing open
/// the washing module; Supplications is wired up; shrouding and prayer come
/// in later phases.
class GuideOverviewScreen extends StatelessWidget {
  const GuideOverviewScreen({super.key, required this.gender});

  final DeceasedGender gender;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    void openWashing() =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => WashingOverviewScreen(gender: gender)));
    // Count 0 = no step count shown (the module screen shows live counts).
    final sections = <(String, IconData, int, VoidCallback?)>[
      (l10n.sectionPreparation, Icons.checklist_rtl, 0, openWashing),
      (l10n.sectionWashing, Icons.water_drop_outlined, 0, openWashing),
      (l10n.sectionShrouding, Icons.layers_outlined, 3, null),
      (l10n.sectionPrayer, Icons.mosque_outlined, 4, null),
      (
        l10n.sectionSupplications,
        Icons.menu_book_outlined,
        0,
        () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => SupplicationsScreen(gender: gender))),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        leading: const DirectionalBackButton(),
        title: Text(gender == DeceasedGender.male ? l10n.guideTitleMale : l10n.guideTitleFemale),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          itemCount: sections.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Text(
                l10n.guideIntro,
                style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
              );
            }
            final (title, icon, count, onTap) = sections[index - 1];
            return _SectionTile(
              key: ValueKey('section-${index - 1}'),
              number: index,
              title: title,
              icon: icon,
              subtitle: count > 0 ? l10n.stepCount(count) : null,
              onTap:
                  onTap ??
                  () => ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(l10n.comingNextPhase))),
            );
          },
        ),
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    super.key,
    required this.number,
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
  });

  final int number;
  final String title;
  final IconData icon;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context);
    final numberLabel = locale.languageCode == 'ar'
        ? _toArabicIndic(number.toString().padLeft(2, '0'))
        : number.toString().padLeft(2, '0');
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 80),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        numberLabel,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.goldText,
                        ),
                      ),
                      Text(title, style: Theme.of(context).textTheme.titleMedium),
                      if (subtitle != null)
                        Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(DirectionalIcons.forward, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _toArabicIndic(String digits) {
    const western = '0123456789';
    const arabicIndic = '٠١٢٣٤٥٦٧٨٩';
    return digits.split('').map((c) {
      final i = western.indexOf(c);
      return i < 0 ? c : arabicIndic[i];
    }).join();
  }
}
