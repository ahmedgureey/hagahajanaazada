import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/localization/app_language.dart';
import '../../core/localization/localization_config.dart';
import '../../core/preferences/user_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/sacred_text_block.dart';
import '../../core/widgets/status_badges.dart';
import '../content/domain/content_item.dart';
import '../content/domain/content_localizer.dart';

/// Reusable display of one supplication / recitation from content:
/// title, original Arabic (always RTL, full tashkīl, above the translation),
/// approved translation in the app language, brief explanation, reference,
/// verification status and a copy button. Size follows the user's reading
/// scale. Nothing here is generated: every string comes from [item].
class ArabicSupplicationCard extends StatefulWidget {
  const ArabicSupplicationCard({
    super.key,
    required this.item,
    required this.language,
    this.showTitle = true,
    this.showDetails = true,
    this.collapsible = false,
  });

  /// Arabic longer than this starts collapsed when [collapsible] is set.
  static const int longTextThreshold = 200;

  final ContentItem item;
  final AppLanguage language;

  /// Title + ruling badge row (off inside a guide step, which has its own).
  final bool showTitle;

  /// Explanation, references and status (off inside a guide step, where
  /// [GuideItemBody] already shows them).
  final bool showDetails;

  /// Library cards: long supplications start collapsed. Collapsed hides the
  /// whole Arabic + translation block — the sacred text is never cut short.
  final bool collapsible;

  @override
  State<ArabicSupplicationCard> createState() => _ArabicSupplicationCardState();
}

class _ArabicSupplicationCardState extends State<ArabicSupplicationCard> {
  /// Only long supplications get a show/hide toggle; short ones are always open.
  late final bool _collapsible =
      widget.collapsible &&
      (widget.item.arabicOriginal?.length ?? 0) > ArabicSupplicationCard.longTextThreshold;
  late bool _expanded = !_collapsible;

  ContentItem get item => widget.item;
  AppLanguage get language => widget.language;
  bool get showTitle => widget.showTitle;
  bool get showDetails => widget.showDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final scale = UserPreferencesScope.of(context).scale;
    final localizer = ContentLocalizer(language);

    final title = switch (localizer.title(item)) {
      AvailableText(:final text) => text,
      _ => l10n.explanationMissing,
    };
    final (translation, missingNotice) = switch (localizer.translation(item)) {
      AvailableText(:final text) => (text, null),
      MissingText() => (null, l10n.translationMissing),
      NotApplicable() => (null, null),
    };
    final explanation = item.explanation.of(language);
    final references = SupplicationText.references(item, localizer);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTitle) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(title, key: ValueKey('dua-title-${item.id}'), style: textTheme.titleMedium),
              IslamicRulingIndicator(item.ruling),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (item.hasSacredText && _collapsible)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: ValueKey('dua-expand-${item.id}'),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => setState(() => _expanded = !_expanded),
              icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
              label: Text(_expanded ? l10n.hideSupplication : l10n.showSupplication),
            ),
          ),
        if (item.hasSacredText && _expanded)
          SacredTextBlock(
            arabic: item.arabicOriginal!,
            translation: translation,
            translationLabel: l10n.translationLabel,
            missingTranslationNotice: missingNotice,
            scale: scale,
          ),
        if (showDetails && explanation != null) ...[
          const SizedBox(height: 12),
          Text(
            explanation,
            key: ValueKey('dua-explanation-${item.id}'),
            style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          ),
        ],
        if (showDetails && references.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(
            '${l10n.referencesLabel}: $references',
            key: ValueKey('references-${item.id}'),
            style: textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 6),
        Row(
          children: [
            if (showDetails)
              Expanded(
                child: Text(
                  item.verification.label(l10n),
                  style: textTheme.bodySmall?.copyWith(
                    color: item.verification.isApproved ? AppColors.primary : AppColors.draftFg,
                  ),
                ),
              )
            else
              const Spacer(),
            if (item.hasSacredText)
              TextButton.icon(
                key: ValueKey('copy-${item.id}'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: () => _copy(context, l10n, localizer),
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: Text(l10n.copyText),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _copy(
    BuildContext context,
    AppLocalizations l10n,
    ContentLocalizer localizer,
  ) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    await Clipboard.setData(ClipboardData(text: SupplicationText.forCopy(item, localizer, l10n)));
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.copied)));
  }
}

/// Builds plain text for copying/sharing. The Arabic is copied exactly as
/// stored; an unapproved item is marked as a draft so it can never be passed
/// on as verified.
abstract final class SupplicationText {
  static String references(ContentItem item, ContentLocalizer localizer) =>
      item.references.map(localizer.formatReference).whereType<String>().join(' · ');

  static String forCopy(ContentItem item, ContentLocalizer localizer, AppLocalizations l10n) {
    final parts = <String>[item.arabicOriginal ?? ''];
    final translation = localizer.translation(item);
    if (translation case AvailableText(:final text)) parts.add(text);
    final refs = references(item, localizer);
    if (refs.isNotEmpty) parts.add('— $refs');
    if (!item.verification.isApproved) parts.add('(${l10n.verificationDraft})');
    return parts.join('\n\n');
  }
}
