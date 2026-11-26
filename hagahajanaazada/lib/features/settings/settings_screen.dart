import 'package:flutter/material.dart';

import '../../core/localization/localization_config.dart';
import '../../core/preferences/user_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/directional_icons.dart';
import '../../core/widgets/language_switcher.dart';
import 'content_update_section.dart';

/// Settings: language, text size, content updates, about. Each fact appears
/// once (offline availability is stated in the updates block only).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String appVersion = '1.0.0';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final prefs = UserPreferencesScope.of(context);

    Widget label(String text) => Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 10),
      child: Text(
        text,
        style: textTheme.labelLarge?.copyWith(color: AppColors.muted, fontSize: 13),
      ),
    );

    Widget card(List<Widget> children) => DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );

    Widget infoTile(IconData icon, String title, String body) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title, style: textTheme.titleMedium),
      subtitle: Text(body, style: textTheme.bodySmall),
    );

    return Scaffold(
      appBar: AppBar(leading: const DirectionalBackButton(), title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            label(l10n.settingsLanguage),
            const LanguageSwitcher.list(),
            label(l10n.textSizeLabel),
            card([
              ListenableBuilder(
                listenable: prefs,
                builder: (context, _) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        key: const ValueKey('settings-text-smaller'),
                        tooltip: l10n.textSmaller,
                        onPressed: prefs.canShrink ? prefs.shrink : null,
                        icon: const Icon(Icons.text_decrease),
                      ),
                      Expanded(
                        child: Text(
                          '${(prefs.scale * 100).round()}%',
                          key: const ValueKey('settings-text-scale'),
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('settings-text-larger'),
                        tooltip: l10n.textLarger,
                        onPressed: prefs.canEnlarge ? prefs.enlarge : null,
                        icon: const Icon(Icons.text_increase),
                      ),
                    ],
                  ),
                ),
              ),
            ]),
            label(l10n.updatesTitle),
            const ContentUpdateSection(),
            label(l10n.settingsAbout),
            card([
              infoTile(Icons.info_outline, l10n.appName, l10n.settingsAboutBody(appVersion)),
              const Divider(),
              infoTile(
                Icons.menu_book_outlined,
                l10n.settingsReferences,
                l10n.settingsReferencesBody,
              ),
              const Divider(),
              infoTile(Icons.verified_outlined, l10n.settingsVerification, l10n.verificationDraft),
            ]),
          ],
        ),
      ),
    );
  }
}
