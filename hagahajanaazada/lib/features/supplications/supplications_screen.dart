import 'package:flutter/material.dart';

import '../../core/localization/app_language.dart';
import '../../core/localization/locale_controller.dart';
import '../../core/localization/localization_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/directional_icons.dart';
import '../../core/widgets/sacred_text_block.dart';
import '../../core/widgets/status_badges.dart';
import '../content/content_scope.dart';
import '../content/data/content_repository.dart';
import '../content/domain/content_enums.dart';
import '../content/domain/content_item.dart';
import '../content/domain/content_localizer.dart';

/// Shows the bundled supplications for the chosen gender. This is the
/// reference implementation of how religious content is displayed:
/// Arabic original first (always RTL), approved translation below, explicit
/// notice when a translation is missing, draft items gated by policy.
class SupplicationsScreen extends StatefulWidget {
  const SupplicationsScreen({super.key, required this.gender});

  final DeceasedGender gender;

  @override
  State<SupplicationsScreen> createState() => _SupplicationsScreenState();
}

class _SupplicationsScreenState extends State<SupplicationsScreen> {
  static const _scales = [0.9, 1.0, 1.15, 1.3, 1.5];
  int _scaleIndex = 1;
  Future<ContentLibrary>? _library;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _library ??= ContentScope.of(context).repository.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final policy = ContentScope.of(context).policy;
    final language = LocaleScope.of(context).language;

    return Scaffold(
      appBar: AppBar(
        leading: const DirectionalBackButton(),
        title: Text(l10n.supplicationsPreviewTitle),
        actions: [
          IconButton(
            key: const ValueKey('text-smaller'),
            tooltip: l10n.textSmaller,
            icon: const Icon(Icons.text_decrease),
            onPressed: _scaleIndex == 0 ? null : () => setState(() => _scaleIndex--),
          ),
          IconButton(
            key: const ValueKey('text-larger'),
            tooltip: l10n.textLarger,
            icon: const Icon(Icons.text_increase),
            onPressed: _scaleIndex == _scales.length - 1
                ? null
                : () => setState(() => _scaleIndex++),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<ContentLibrary>(
          future: _library,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(l10n.contentLoadError),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final items = snapshot.data!.where(
              category: ContentCategory.supplication,
              gender: widget.gender,
            );
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              itemCount: items.length + 1,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                if (index == items.length) {
                  return items.any((i) => !i.verification.isApproved)
                      ? const DraftNotice()
                      : const SizedBox.shrink();
                }
                final item = items[index];
                return policy.canShow(item)
                    ? SupplicationCard(item: item, language: language, scale: _scales[_scaleIndex])
                    : _WithheldCard(key: ValueKey('withheld-${item.id}'));
              },
            );
          },
        ),
      ),
    );
  }
}

class SupplicationCard extends StatelessWidget {
  const SupplicationCard({super.key, required this.item, required this.language, this.scale = 1.0});

  final ContentItem item;
  final AppLanguage language;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final localizer = ContentLocalizer(language);

    final title = switch (localizer.title(item)) {
      AvailableText(:final text) => text,
      _ => item.id,
    };
    final (translation, missingNotice) = switch (localizer.translation(item)) {
      AvailableText(:final text) => (text, null),
      MissingText() => (null, l10n.translationMissing),
      NotApplicable() => (null, null),
    };

    return Container(
      key: ValueKey('dua-${item.id}'),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text(title, style: textTheme.titleMedium),
              RulingBadge(item.ruling),
            ],
          ),
          const SizedBox(height: 12),
          if (item.hasSacredText)
            SacredTextBlock(
              arabic: item.arabicOriginal!,
              translation: translation,
              translationLabel: l10n.translationLabel,
              missingTranslationNotice: missingNotice,
              scale: scale,
            ),
          if (item.references.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '${l10n.referencesLabel}: '
              '${item.references.map(localizer.formatReference).whereType<String>().join(' · ')}',
              key: ValueKey('references-${item.id}'),
              style: textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            item.verification.label(l10n),
            style: textTheme.bodySmall?.copyWith(color: AppColors.draftFg),
          ),
        ],
      ),
    );
  }
}

class _WithheldCard extends StatelessWidget {
  const _WithheldCard({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18)),
    child: Text(context.l10n.contentWithheld, style: Theme.of(context).textTheme.bodyMedium),
  );
}
