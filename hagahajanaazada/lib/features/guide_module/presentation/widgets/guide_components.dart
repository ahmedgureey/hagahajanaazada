import 'package:flutter/material.dart';

import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/localization_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/directional_icons.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../content/domain/content_item.dart';
import '../../../content/domain/content_localizer.dart';
import 'guide_widgets.dart';

/// The two ways of reading a module. Both show the same content items.
enum GuideMode {
  /// Every section and step in an expandable list.
  quickReference('quick'),

  /// One step at a time with Previous / Next.
  stepByStep('steps');

  const GuideMode(this.key);
  final String key;

  static GuideMode fromKey(String? key) =>
      values.where((m) => m.key == key).firstOrNull ?? GuideMode.quickReference;
}

/// "Quick reference | Step by step" switch.
class GuideModeSwitcher extends StatelessWidget {
  const GuideModeSwitcher({super.key, required this.mode, required this.onChanged});

  final GuideMode mode;
  final ValueChanged<GuideMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<GuideMode>(
        key: const ValueKey('guide-mode-switcher'),
        showSelectedIcon: false,
        style: SegmentedButton.styleFrom(minimumSize: const Size(0, 48)),
        segments: [
          ButtonSegment(
            value: GuideMode.quickReference,
            icon: const Icon(Icons.view_agenda_outlined, size: 18),
            label: Text(l10n.modeQuick, key: const ValueKey('mode-quick')),
          ),
          ButtonSegment(
            value: GuideMode.stepByStep,
            icon: const Icon(Icons.linear_scale, size: 18),
            label: Text(l10n.modeSteps, key: const ValueKey('mode-steps')),
          ),
        ],
        selected: {mode},
        onSelectionChanged: (s) => onChanged(s.single),
      ),
    );
  }
}

/// A titled, collapsible block of a module (materials, preparation, steps…).
/// Controlled: the parent decides [expanded], so "expand all" and mode
/// switching can open the right section.
class ExpandableGuideSection extends StatelessWidget {
  const ExpandableGuideSection({
    super.key,
    required this.sectionKey,
    required this.title,
    required this.icon,
    required this.expanded,
    required this.onToggle,
    required this.children,
    this.subtitle,
  });

  /// Stable id used for test keys: `section-<sectionKey>`.
  final String sectionKey;
  final String title;
  final String? subtitle;
  final IconData icon;
  final bool expanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final fg = expanded ? Colors.white : AppColors.ink;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: expanded ? AppColors.primary : AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: expanded,
            child: Material(
              // Open section: deep-green header with white text (design v2).
              color: expanded ? AppColors.primary : Colors.white,
              child: InkWell(
                key: ValueKey('section-$sectionKey'),
                onTap: onToggle,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 64),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: expanded
                                ? Colors.white.withValues(alpha: 0.14)
                                : AppColors.goldTint,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            icon,
                            color: expanded ? Colors.white : AppColors.goldText,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: textTheme.titleMedium?.copyWith(color: fg)),
                              if (subtitle != null)
                                Text(
                                  subtitle!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: expanded ? Colors.white.withValues(alpha: 0.85) : null,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Icon(expanded ? Icons.expand_less : Icons.expand_more, color: fg),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
            ),
        ],
      ),
    );
  }
}

/// One content item as an expandable card: number, title and ruling in the
/// header; illustration and the full [GuideItemBody] when open. Used for
/// preparation topics, arrangement topics and steps in Quick Reference.
class GuideStepCard extends StatelessWidget {
  const GuideStepCard({
    super.key,
    required this.cardKey,
    required this.item,
    required this.language,
    required this.expanded,
    required this.onToggle,
    this.number,
    this.onOpenStepByStep,
    this.isCurrent = false,
  });

  /// Key of the tappable header (e.g. `step-card-ws_wudu`, `prep-wp_area`).
  final String cardKey;
  final ContentItem item;
  final AppLanguage language;
  final bool expanded;
  final VoidCallback onToggle;

  /// Step number shown in a circle (steps only).
  final int? number;

  /// Shows "Open step by step" inside the card (steps only).
  final VoidCallback? onOpenStepByStep;

  /// Highlights the step the user is currently on.
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final title = switch (ContentLocalizer(language).title(item)) {
      AvailableText(:final text) => text,
      _ => l10n.explanationMissing,
    };
    return Container(
      margin: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: isCurrent ? AppColors.primaryTint : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isCurrent ? AppColors.primary : AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: expanded,
            child: InkWell(
              key: ValueKey(cardKey),
              borderRadius: BorderRadius.circular(14),
              onTap: onToggle,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      if (number != null) ...[
                        Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: AppColors.goldTint,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$number',
                            style: const TextStyle(
                              color: AppColors.goldText,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            IslamicRulingIndicator(item.ruling),
                          ],
                        ),
                      ),
                      Icon(expanded ? Icons.expand_less : Icons.expand_more),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (expanded)
            Padding(
              key: ValueKey('$cardKey-body'),
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EducationalIllustration(
                    asset: item.illustrationAsset,
                    isDraft: !item.verification.isApproved,
                    height: 150,
                  ),
                  const SizedBox(height: 12),
                  GuideItemBody(item: item, language: language, showRuling: false),
                  if (onOpenStepByStep != null) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton.icon(
                        key: ValueKey('open-step-${item.id}'),
                        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                        onPressed: onOpenStepByStep,
                        icon: const Icon(DirectionalIcons.next, size: 18),
                        label: Text(l10n.openInSteps),
                      ),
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

/// Previous / Next bar for step-by-step reading. Labels scale down so large
/// text never makes the bar taller than the screen.
class StepNavigation extends StatelessWidget {
  const StepNavigation({
    super.key,
    required this.isFirst,
    required this.isLast,
    required this.onPrevious,
    required this.onNext,
  });

  final bool isFirst;
  final bool isLast;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const ValueKey('step-prev'),
            onPressed: isFirst ? null : onPrevious,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(DirectionalIcons.back),
            label: FittedBox(fit: BoxFit.scaleDown, child: Text(l10n.previous, maxLines: 1)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: FilledButton(
            key: const ValueKey('step-next'),
            onPressed: onNext,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(isLast ? l10n.finish : l10n.next, maxLines: 1),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(DirectionalIcons.next),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
