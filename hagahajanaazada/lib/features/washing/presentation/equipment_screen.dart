import 'package:flutter/material.dart';

import '../../../core/localization/locale_controller.dart';
import '../../../core/localization/localization_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/directional_icons.dart';
import '../application/washing_controllers.dart';
import '../domain/washing_module.dart';
import 'widgets/guide_widgets.dart';

/// Equipment preparation checklist, grouped into required / recommended /
/// practical. Ticks are saved on the device.
class EquipmentScreen extends StatelessWidget {
  const EquipmentScreen({super.key, required this.controller});

  final EquipmentChecklistController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final language = LocaleScope.of(context).language;

    return Scaffold(
      appBar: AppBar(
        leading: const DirectionalBackButton(),
        title: Text(l10n.equipmentTitle),
        actions: [
          IconButton(
            key: const ValueKey('checklist-reset'),
            tooltip: l10n.checklistReset,
            icon: const Icon(Icons.restart_alt),
            onPressed: controller.reset,
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final sections = <(String, EquipmentClass)>[
              (l10n.equipmentRequired, EquipmentClass.required),
              (l10n.equipmentRecommended, EquipmentClass.recommended),
              (l10n.equipmentPractical, EquipmentClass.practical),
            ];
            return ListView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              children: [
                Text(
                  l10n.equipmentReady(controller.checkedCount, controller.total),
                  key: const ValueKey('equipment-progress'),
                  style: textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: controller.total == 0 ? 0 : controller.checkedCount / controller.total,
                    minHeight: 8,
                    backgroundColor: AppColors.line,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.equipmentRequiredNote,
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
                ),
                for (final (label, cls) in sections)
                  if (controller.byClass(cls).isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(
                      label,
                      key: ValueKey('equipment-section-${cls.key}'),
                      style: textTheme.labelLarge?.copyWith(
                        color: cls == EquipmentClass.required ? AppColors.primary : AppColors.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    for (final item in controller.byClass(cls)) ...[
                      _EquipmentTile(
                        item: item,
                        name: item.name.of(language) ?? l10n.explanationMissing,
                        description: item.description.of(language),
                        checked: controller.isChecked(item.id),
                        onToggle: () => controller.toggle(item.id),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EquipmentTile extends StatelessWidget {
  const _EquipmentTile({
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
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Icon(EquipmentIcons.of(item.icon), color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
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
