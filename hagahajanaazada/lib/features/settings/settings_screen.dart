import 'package:flutter/material.dart';

import '../../core/localization/localization_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/directional_icons.dart';
import '../../core/widgets/language_switcher.dart';
import 'content_update_section.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String appVersion = '1.0.0';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    Widget sectionLabel(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: textTheme.labelLarge?.copyWith(color: AppColors.muted, fontSize: 13),
      ),
    );

    Widget infoTile(IconData icon, String title, String body) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      minVerticalPadding: 10,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: textTheme.titleMedium),
      subtitle: Text(body, style: textTheme.bodySmall),
    );

    return Scaffold(
      appBar: AppBar(leading: const DirectionalBackButton(), title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            sectionLabel(l10n.settingsLanguage),
            const LanguageSwitcher.list(),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.line),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  infoTile(
                    Icons.download_done_outlined,
                    l10n.settingsOffline,
                    l10n.settingsOfflineBody,
                  ),
                  const Divider(),
                  infoTile(
                    Icons.info_outline,
                    l10n.settingsAbout,
                    l10n.settingsAboutBody(appVersion),
                  ),
                  const Divider(),
                  infoTile(
                    Icons.menu_book_outlined,
                    l10n.settingsReferences,
                    l10n.settingsReferencesBody,
                  ),
                  const Divider(),
                  infoTile(
                    Icons.verified_outlined,
                    l10n.settingsVerification,
                    l10n.verificationDraft,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const ContentUpdateSection(),
          ],
        ),
      ),
    );
  }
}
