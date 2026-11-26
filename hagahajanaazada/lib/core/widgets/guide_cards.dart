import 'package:flutter/material.dart';

import '../../features/content/domain/content_enums.dart';
import '../localization/localization_config.dart';
import '../theme/app_theme.dart';
import 'directional_icons.dart';
import 'module_art.dart';

/// Rag | Dumar segmented control shown inside each module (design v2).
/// Keys: `gender-male`, `gender-female`.
class GenderSegmentedControl extends StatelessWidget {
  const GenderSegmentedControl({super.key, required this.gender, required this.onChanged});

  final DeceasedGender gender;
  final ValueChanged<DeceasedGender> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget segment(DeceasedGender g, String label, IconData icon) {
      final selected = g == gender;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          inMutuallyExclusiveGroup: true,
          child: Material(
            color: selected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              key: ValueKey('gender-${g.key}'),
              borderRadius: BorderRadius.circular(12),
              onTap: () => onChanged(g),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 18, color: selected ? Colors.white : AppColors.muted),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: selected ? Colors.white : AppColors.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: l10n.deceasedGenderLabel,
      child: Container(
        key: const ValueKey('gender-segmented'),
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            segment(DeceasedGender.male, l10n.genderMale, Icons.male),
            const SizedBox(width: 6),
            segment(DeceasedGender.female, l10n.genderFemale, Icons.female),
          ],
        ),
      ),
    );
  }
}

/// One module card on Home: illustration, title, short description and a
/// chevron. Whole card tappable, ≥ 92 px high.
class GuideCategoryCard extends StatelessWidget {
  const GuideCategoryCard({
    super.key,
    required this.title,
    required this.art,
    required this.artBackground,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;

  /// One of the [ModuleArt] SVG strings.
  final String art;
  final Color artBackground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 92),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 84,
                  height: 68,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: artBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ModuleArtView(art),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: textTheme.bodySmall),
                      ],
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
}
