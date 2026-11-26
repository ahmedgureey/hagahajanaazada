import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/localization/app_language.dart';
import '../../../../core/media/local_file_reader.dart';
import '../../../../core/localization/localization_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/status_badges.dart';
import '../../../content/domain/content_item.dart';
import '../../../content/domain/content_localizer.dart';
import '../../../supplications/arabic_supplication_card.dart';

/// Shows a bundled illustration, or a clearly labelled placeholder when the
/// asset is missing or unreadable. Unapproved illustrations carry an
/// "awaiting review" label. Never shows a spinner, so a slow load can never
/// block the page.
class EducationalIllustration extends StatefulWidget {
  const EducationalIllustration({
    super.key,
    required this.asset,
    required this.isDraft,
    this.height = 180,
  });

  final String? asset;
  final bool isDraft;
  final double height;

  @override
  State<EducationalIllustration> createState() => _EducationalIllustrationState();
}

class _EducationalIllustrationState extends State<EducationalIllustration> {
  Future<String?>? _svg;
  String? _loadedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void didUpdateWidget(EducationalIllustration old) {
    super.didUpdateWidget(old);
    if (old.asset != widget.asset) _load();
  }

  void _load() {
    if (_loadedFor == widget.asset && _svg != null) return;
    _loadedFor = widget.asset;
    final path = widget.asset;
    _svg = path == null
        ? Future.value(null)
        : (isLocalFilePath(path)
                  ? readLocalTextFile(path) // downloaded update (app storage)
                  : DefaultAssetBundle.of(context).loadString(path, cache: false))
              .then<String?>((s) => s)
              .catchError((Object _) => null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: FutureBuilder<String?>(
        future: _svg,
        builder: (context, snapshot) {
          final svg = snapshot.data;
          final done = snapshot.connectionState == ConnectionState.done;
          return Stack(
            alignment: Alignment.center,
            children: [
              if (svg != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 36, 24, 16),
                  child: SvgPicture.string(
                    svg,
                    key: const ValueKey('illustration-svg'),
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                )
              else if (done)
                // The box has a fixed height, so the placeholder scales down
                // instead of overflowing at large text sizes.
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 260),
                      child: Column(
                        key: const ValueKey('illustration-placeholder'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.image_outlined, size: 36, color: AppColors.muted),
                          const SizedBox(height: 8),
                          Text(
                            l10n.illustrationPlaceholder,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              if (svg != null && widget.isDraft)
                PositionedDirectional(
                  top: 10,
                  start: 10,
                  child: Container(
                    key: const ValueKey('illustration-draft'),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Text(
                      l10n.illustrationDraft,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// The religious body of a guide item: ruling, recitation (if any),
/// explanation, precautions and references. Shared by every module and both
/// guide modes. All text comes from content; a missing language shows a
/// notice, never another language.
class GuideItemBody extends StatelessWidget {
  const GuideItemBody({super.key, required this.item, required this.language});

  final ContentItem item;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final localizer = ContentLocalizer(language);
    final precautions = item.precautions.of(language);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.rulingLabel, style: textTheme.bodySmall),
            IslamicRulingIndicator(item.ruling),
          ],
        ),
        // Recitation / supplication of this step (prayer), Arabic first.
        if (item.hasSacredText) ...[
          const SizedBox(height: 12),
          ArabicSupplicationCard(
            item: item,
            language: language,
            showTitle: false,
            showDetails: false,
          ),
        ],
        const SizedBox(height: 12),
        switch (localizer.explanation(item)) {
          AvailableText(:final text) => Text(
            text,
            key: ValueKey('explanation-${item.id}'),
            style: textTheme.bodyLarge,
          ),
          _ => MissingTextNotice(
            key: ValueKey('explanation-missing-${item.id}'),
            text: l10n.explanationMissing,
          ),
        },
        if (precautions != null) ...[
          const SizedBox(height: 14),
          PrecautionNotice(key: ValueKey('precautions-${item.id}'), text: precautions),
        ],
        if (item.references.isNotEmpty) ...[
          const SizedBox(height: 14),
          ReligiousReferenceSection(item: item, language: language),
        ],
      ],
    );
  }
}

/// Amber "Important precautions" box.
class PrecautionNotice extends StatelessWidget {
  const PrecautionNotice({super.key, required this.text, this.title});

  final String text;

  /// Optional item title (used in the module-wide precautions section).
  final String? title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFBEBDD),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, size: 20, color: Color(0xFF8A4510)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title ?? l10n.precautionsLabel,
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF8A4510)),
                ),
                const SizedBox(height: 4),
                Text(text, style: textTheme.bodyMedium?.copyWith(color: const Color(0xFF5E3208))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Collapsible list of an item's religious references, in the app language
/// (Arabic names in the Arabic UI, never Latin script there).
class ReligiousReferenceSection extends StatefulWidget {
  const ReligiousReferenceSection({super.key, required this.item, required this.language});

  final ContentItem item;
  final AppLanguage language;

  @override
  State<ReligiousReferenceSection> createState() => _ReligiousReferenceSectionState();
}

class _ReligiousReferenceSectionState extends State<ReligiousReferenceSection> {
  bool _open = false;

  @override
  void didUpdateWidget(ReligiousReferenceSection old) {
    super.didUpdateWidget(old);
    if (old.item.id != widget.item.id) _open = false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final item = widget.item;
    final localizer = ContentLocalizer(widget.language);
    final refs = item.references.map(localizer.formatReference).whereType<String>().toList();
    if (refs.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.line),
          ),
          child: InkWell(
            key: ValueKey('refs-toggle-${item.id}'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Row(
                  children: [
                    const Icon(Icons.menu_book_outlined, size: 20, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(child: Text(l10n.referencesLabel, style: textTheme.titleSmall)),
                    Icon(_open ? Icons.expand_less : Icons.expand_more),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_open)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              refs.join('\n'),
              key: ValueKey('refs-${item.id}'),
              style: textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}

class MissingTextNotice extends StatelessWidget {
  const MissingTextNotice({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, size: 18, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
      ],
    ),
  );
}

/// Segmented progress bar (fills right-to-left automatically in Arabic).
class GuideProgressIndicator extends StatelessWidget {
  const GuideProgressIndicator({
    super.key,
    required this.current,
    required this.total,
    required this.label,
  });

  /// Zero-based index of the current step.
  final int current;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      value: '${current + 1}/$total',
      child: ExcludeSemantics(
        child: Row(
          children: [
            for (var i = 0; i < total; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: i <= current ? AppColors.primary : AppColors.line,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A plain notice used for withheld, empty or partially invalid content.
class ContentStateNotice extends StatelessWidget {
  const ContentStateNotice({super.key, required this.text, this.icon = Icons.lock_clock_outlined});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.line),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.muted),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
      ],
    ),
  );
}

/// Maps content icon keys to Material icons. Unknown keys get a neutral icon.
abstract final class EquipmentIcons {
  static const Map<String, IconData> _icons = {
    'water': Icons.water_drop_outlined,
    'cover': Icons.bed_outlined,
    'sidr': Icons.eco_outlined,
    'camphor': Icons.spa_outlined,
    'board': Icons.table_restaurant_outlined,
    'room': Icons.meeting_room_outlined,
    'gloves': Icons.back_hand_outlined,
    'shirt': Icons.dry_cleaning_outlined,
    'comb': Icons.brush_outlined,
    'towel': Icons.dry_outlined,
    'cotton': Icons.cloud_outlined,
    'incense': Icons.local_fire_department_outlined,
    'ties': Icons.link,
    'jug': Icons.local_drink_outlined,
    'scissors': Icons.content_cut,
    'mask': Icons.masks_outlined,
    // Shrouding materials.
    'sheet': Icons.layers_outlined,
    'waist': Icons.horizontal_rule_rounded,
    'qamis': Icons.checkroom_outlined,
    'khimar': Icons.face_retouching_natural_outlined,
    'extra': Icons.add_box_outlined,
    'hanut': Icons.local_florist_outlined,
    'surface': Icons.crop_square_outlined,
  };

  static IconData of(String key) => _icons[key] ?? Icons.inventory_2_outlined;
}
