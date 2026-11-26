import 'package:flutter/material.dart';

import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/localization_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../content/domain/content_localizer.dart';
import '../../application/guide_controllers.dart';
import '../../domain/guide_module_content.dart';
import 'guide_widgets.dart';

/// Optional materials checklist, shown inside the module's first section.
/// Groups: required / recommended / permitted / practical. Optionally starts
/// with a cloth-pieces summary (shrouding). Ticks are saved on the device.
class EquipmentChecklist extends StatelessWidget {
  const EquipmentChecklist({
    super.key,
    required this.controller,
    required this.language,
    required this.note,
    required this.policy,
    this.showClothSummary = false,
  });

  final ChecklistController controller;
  final AppLanguage language;
  final String note;
  final ContentVisibilityPolicy policy;
  final bool showClothSummary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    if (!controller.equipment.every((e) => policy.canShowStatus(e.verification))) {
      return ContentStateNotice(
        key: const ValueKey('materials-withheld'),
        text: l10n.contentWithheld,
      );
    }
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final sections = <(String, EquipmentClass)>[
          (l10n.equipmentRequired, EquipmentClass.required),
          (l10n.equipmentRecommended, EquipmentClass.recommended),
          (l10n.equipmentOptional, EquipmentClass.optional),
          (l10n.equipmentPractical, EquipmentClass.practical),
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.equipmentReady(controller.checkedCount, controller.total),
                    key: const ValueKey('equipment-progress'),
                    style: textTheme.titleSmall,
                  ),
                ),
                IconButton(
                  key: const ValueKey('checklist-reset'),
                  tooltip: l10n.checklistReset,
                  icon: const Icon(Icons.restart_alt),
                  onPressed: controller.reset,
                ),
              ],
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: controller.total == 0 ? 0 : controller.checkedCount / controller.total,
                minHeight: 8,
                backgroundColor: AppColors.line,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(note, style: textTheme.bodyMedium?.copyWith(color: AppColors.muted)),
            if (showClothSummary && controller.clothPieces.isNotEmpty) ...[
              const SizedBox(height: 14),
              _ClothSummary(pieces: controller.clothPieces, language: language),
            ],
            for (final (label, cls) in sections)
              if (controller.byClass(cls).isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  label,
                  key: ValueKey('equipment-section-${cls.key}'),
                  style: textTheme.labelLarge?.copyWith(
                    color: cls == EquipmentClass.required ? AppColors.primary : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 8),
                for (final item in controller.byClass(cls)) ...[
                  _MaterialTile(
                    item: item,
                    name: item.name.of(language) ?? l10n.explanationMissing,
                    description: item.description.of(language),
                    checked: controller.isChecked(item.id),
                    onToggle: () => controller.toggle(item.id),
                  ),
                  const SizedBox(height: 8),
                ],
              ],
          ],
        );
      },
    );
  }
}

/// "Cloth pieces": how many recommended pieces, their names and quantities —
/// straight from content (no computed rules, no measurements).
class _ClothSummary extends StatelessWidget {
  const _ClothSummary({required this.pieces, required this.language});

  final List<EquipmentItem> pieces;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final recommended = pieces.where((p) => p.classification == EquipmentClass.recommended);
    final count = recommended.fold<int>(0, (sum, p) => sum + (p.quantity ?? 1));
    final illustrated = pieces.where((p) => p.illustrationAsset != null).firstOrNull;
    return Container(
      key: const ValueKey('cloth-summary'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.goldTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDE2CC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.clothPiecesTitle, style: textTheme.titleMedium),
          Text(
            l10n.clothPiecesCount(count),
            key: const ValueKey('cloth-summary-count'),
            style: textTheme.bodySmall,
          ),
          if (illustrated != null) ...[
            const SizedBox(height: 10),
            EducationalIllustration(
              asset: illustrated.illustrationAsset,
              isDraft: !illustrated.verification.isApproved,
              height: 140,
            ),
          ],
          const SizedBox(height: 8),
          for (final p in recommended)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.quantityTimes(p.quantity ?? 1),
                    style: textTheme.titleSmall?.copyWith(color: AppColors.goldText),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p.name.of(language) ?? l10n.explanationMissing,
                      style: textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MaterialTile extends StatelessWidget {
  const _MaterialTile({
    required this.item,
    required this.name,
    required this.description,
    required this.checked,
    required this.onToggle,
  });

  final EquipmentItem item;
  final String name;
  final String? description;
  final bool checked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      checked: checked,
      label: name,
      excludeSemantics: true,
      child: Material(
        color: checked ? AppColors.primaryTint : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: checked ? AppColors.primary : AppColors.line),
        ),
        child: InkWell(
          key: ValueKey('equip-${item.id}'),
          borderRadius: BorderRadius.circular(14),
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Icon(EquipmentIcons.of(item.icon), color: AppColors.primary),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              name,
                              style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            if (item.quantity != null)
                              Text(
                                l10n.quantityTimes(item.quantity!),
                                key: ValueKey('equip-qty-${item.id}'),
                                style: textTheme.labelLarge?.copyWith(color: AppColors.goldText),
                              ),
                          ],
                        ),
                        if (description != null) Text(description!, style: textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    checked ? Icons.check_box : Icons.check_box_outline_blank,
                    key: ValueKey('equip-check-${item.id}-$checked'),
                    color: checked ? AppColors.primary : const Color(0xFFA9B7B1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
