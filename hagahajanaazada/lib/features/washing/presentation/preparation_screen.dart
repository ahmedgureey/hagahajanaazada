import 'package:flutter/material.dart';

import '../../../core/localization/locale_controller.dart';
import '../../../core/localization/localization_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/directional_icons.dart';
import '../../../core/widgets/status_badges.dart';
import '../../content/domain/content_enums.dart';
import '../../content/domain/content_item.dart';
import '../../content/domain/content_localizer.dart';
import 'widgets/guide_widgets.dart';

/// "Before washing": area, privacy, who may wash, preparing the deceased,
/// hygiene and intention — all from content, for the chosen gender.
class PreparationScreen extends StatelessWidget {
  const PreparationScreen({
    super.key,
    required this.gender,
    required this.items,
    required this.policy,
  });

  final DeceasedGender gender;
  final List<ContentItem> items;
  final ContentVisibilityPolicy policy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = LocaleScope.of(context).language;
    final localizer = ContentLocalizer(language);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(leading: const DirectionalBackButton(), title: Text(l10n.preparationTitle)),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          itemCount: items.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 14),
          itemBuilder: (context, index) {
            if (index == items.length) {
              return items.any((i) => !i.verification.isApproved)
                  ? const DraftNotice()
                  : const SizedBox.shrink();
            }
            final item = items[index];
            if (!policy.canShow(item)) {
              return ContentStateNotice(
                key: ValueKey('prep-withheld-${item.id}'),
                text: l10n.contentWithheld,
              );
            }
            final title = switch (localizer.title(item)) {
              AvailableText(:final text) => text,
              _ => l10n.explanationMissing,
            };
            return Container(
              key: ValueKey('prep-${item.id}'),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.line),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  IllustrationView(
                    asset: item.illustrationAsset,
                    isDraft: !item.verification.isApproved,
                    height: 140,
                  ),
                  const SizedBox(height: 14),
                  Text(title, style: textTheme.titleMedium),
                  const SizedBox(height: 10),
                  GuideItemBody(item: item, language: language),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
