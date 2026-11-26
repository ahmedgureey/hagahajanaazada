import 'package:flutter/material.dart';

import '../../../core/localization/localization_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/directional_icons.dart';
import '../../../core/widgets/status_badges.dart';
import '../application/washing_controllers.dart';
import '../washing_scope.dart';
import 'washing_step_screen.dart';

class WashingCompletionScreen extends StatelessWidget {
  const WashingCompletionScreen({super.key, required this.controller, required this.isDraft});

  final WashingGuideController controller;
  final bool isDraft;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(leading: const DirectionalBackButton()),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
          children: [
            const SizedBox(height: 12),
            const Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.primaryTint,
                child: Icon(Icons.check_rounded, size: 44, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.completionTitle,
              key: const ValueKey('completion-title'),
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              l10n.completionBody,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
            ),
            if (isDraft) ...[const SizedBox(height: 20), DraftNotice(text: l10n.draftGuideBanner)],
            const SizedBox(height: 28),
            FilledButton(
              key: const ValueKey('continue-shrouding'),
              // Enabled once the shrouding module exists.
              onPressed: ModuleAvailability.shrouding ? () {} : null,
              child: Text(l10n.continueToShrouding),
            ),
            if (!ModuleAvailability.shrouding)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.shroudingComingSoon,
                  key: const ValueKey('shrouding-coming-soon'),
                  textAlign: TextAlign.center,
                  style: textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: 16),
            OutlinedButton(
              key: const ValueKey('completion-review'),
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () async {
                await controller.restart();
                if (!context.mounted) return;
                await Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => WashingStepScreen(controller: controller, isDraft: isDraft),
                  ),
                );
              },
              child: Text(l10n.reviewAgain),
            ),
            TextButton(
              key: const ValueKey('completion-overview'),
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.backToOverview),
            ),
          ],
        ),
      ),
    );
  }
}
