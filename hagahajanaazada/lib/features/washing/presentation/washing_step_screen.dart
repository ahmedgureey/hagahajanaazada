import 'package:flutter/material.dart';

import '../../../core/localization/locale_controller.dart';
import '../../../core/localization/localization_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/directional_icons.dart';
import '../../../core/widgets/status_badges.dart';
import '../../content/domain/content_enums.dart';
import '../../content/domain/content_localizer.dart';
import '../application/washing_controllers.dart';
import 'washing_completion_screen.dart';
import 'widgets/guide_widgets.dart';

/// One washing step at a time: progress, illustration, number, title,
/// ruling, instructions, precautions, references, Previous / Next.
class WashingStepScreen extends StatefulWidget {
  const WashingStepScreen({super.key, required this.controller, required this.isDraft});

  final WashingGuideController controller;
  final bool isDraft;

  @override
  State<WashingStepScreen> createState() => _WashingStepScreenState();
}

class _WashingStepScreenState extends State<WashingStepScreen> {
  WashingGuideController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    // After the first frame: the overview listens to this controller and
    // must not be told to rebuild while this route is still being built.
    WidgetsBinding.instance.addPostFrameCallback((_) => c.begin());
  }

  Future<void> _next() async {
    final wasLast = c.isLast;
    await c.next();
    if (wasLast && mounted) {
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => WashingCompletionScreen(controller: c, isDraft: widget.isDraft),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = LocaleScope.of(context).language;
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final step = c.current;
        final title = switch (ContentLocalizer(language).title(step)) {
          AvailableText(:final text) => text,
          _ => l10n.stepProgress(c.stepNumber, c.total),
        };
        return Scaffold(
          appBar: AppBar(
            leading: const DirectionalBackButton(),
            // One line that scales down: a fixed-height app bar cannot grow
            // with large text, so the gender and counter live in the body.
            title: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(l10n.stepGuideTitle, style: textTheme.titleMedium),
            ),
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 6),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 12,
                    runSpacing: 2,
                    children: [
                      Text(
                        c.gender == DeceasedGender.male ? l10n.genderMale : l10n.genderFemale,
                        style: textTheme.bodySmall,
                      ),
                      Text(
                        l10n.stepProgress(c.stepNumber, c.total),
                        key: const ValueKey('step-counter'),
                        style: textTheme.labelLarge?.copyWith(
                          color: AppColors.primary,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                  child: StepProgressBar(current: c.index, total: c.total, label: l10n.progress),
                ),
                Expanded(
                  child: ListView(
                    // New key per step: each step opens scrolled to the top.
                    key: ValueKey('step-scroll-${step.id}'),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      IllustrationView(
                        asset: step.illustrationAsset,
                        isDraft: !step.verification.isApproved,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${c.stepNumber}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              title,
                              key: const ValueKey('step-title'),
                              style: textTheme.titleLarge,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      GuideItemBody(item: step, language: language),
                      if (widget.isDraft) ...[
                        const SizedBox(height: 16),
                        DraftNotice(text: l10n.draftGuideBanner),
                      ],
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('step-prev'),
                          onPressed: c.isFirst ? null : c.previous,
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          icon: const Icon(DirectionalIcons.back),
                          // Single line that scales down, so large text never makes the
                          // bottom bar taller than the screen.
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(l10n.previous, maxLines: 1),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 3,
                        child: FilledButton(
                          key: const ValueKey('step-next'),
                          onPressed: _next,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(c.isLast ? l10n.finish : l10n.next, maxLines: 1),
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(DirectionalIcons.next),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
