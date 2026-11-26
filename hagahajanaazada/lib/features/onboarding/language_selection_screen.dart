import 'package:flutter/material.dart';

import '../../core/localization/locale_controller.dart';
import '../../core/localization/localization_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/language_switcher.dart';
import '../../core/widgets/module_art.dart';

/// First-launch screen: brand, one line on what the app is, the language
/// list and one button. Tapping a language previews it; "Bilow" saves it.
class LanguageSelectionScreen extends StatelessWidget {
  const LanguageSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = LocaleScope.of(context);
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
          children: [
            Center(
              child: Container(
                width: 88,
                height: 88,
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: const ModuleArtView(ModuleArt.brandMark),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.appName,
              textAlign: TextAlign.center,
              style: textTheme.headlineSmall?.copyWith(color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.welcomeBody,
              textAlign: TextAlign.center,
              style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
              child: Text(
                l10n.chooseLanguage,
                style: textTheme.labelLarge?.copyWith(color: AppColors.muted, fontSize: 13),
              ),
            ),
            LanguageSwitcher.list(onSelected: controller.preview),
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
