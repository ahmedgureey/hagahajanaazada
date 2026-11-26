import 'package:flutter/material.dart';

import '../../core/localization/locale_controller.dart';
import '../../core/localization/localization_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/language_switcher.dart';

/// First-launch screen. Tapping a language switches the UI immediately
/// (preview); "Get started" saves it. Until then the choice is not stored,
/// so the screen reappears if the app is closed first.
class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LocaleScope.of(context);
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.primaryTint,
                padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                child: Column(
                  children: [
                    const Icon(Icons.auto_awesome_outlined, size: 48, color: AppColors.primary),
                    const SizedBox(height: 12),
                    Text(
                      l10n.appName,
                      textAlign: TextAlign.center,
                      style: textTheme.titleLarge?.copyWith(color: AppColors.primary),
                    ),
                    const SizedBox(height: 4),
                    Text(l10n.madhabLabel, style: textTheme.bodySmall),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              sliver: SliverList.list(
                children: [
                  Text(l10n.welcomeTitle, style: textTheme.headlineSmall),
                  const SizedBox(height: 10),
                  Text(
                    l10n.welcomeBody,
                    style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.chooseLanguage,
                    style: textTheme.labelLarge?.copyWith(color: AppColors.muted, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  LanguageSwitcher.list(onSelected: controller.preview),
                ],
              ),
            ),
          ],
        ),
      ),
      // Pinned so the primary action is always visible, at any text size.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: FilledButton(
            key: const ValueKey('get-started'),
            onPressed: () => controller.setLanguage(controller.language),
            child: Text(l10n.getStarted),
          ),
        ),
      ),
    );
  }
}
