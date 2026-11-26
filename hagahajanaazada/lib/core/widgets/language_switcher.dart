import 'package:flutter/material.dart';

import '../localization/app_language.dart';
import '../localization/locale_controller.dart';
import '../localization/localization_config.dart';
import '../theme/app_theme.dart';

/// Reusable language switcher.
///
/// * [LanguageSwitcher.compact] — SO · ع · EN segmented control (Home header).
/// * [LanguageSwitcher.list] — full-width radio rows (first launch, Settings).
///
/// By default a tap saves the choice via [LocaleController.setLanguage].
/// Pass [onSelected] to override (the first-launch screen previews instead).
class LanguageSwitcher extends StatelessWidget {
  const LanguageSwitcher.compact({super.key, this.onSelected, this.onDark = false})
    : _compact = true;

  const LanguageSwitcher.list({super.key, this.onSelected}) : _compact = false, onDark = false;

  final bool _compact;
  final ValueChanged<AppLanguage>? onSelected;

  /// Compact variant on the green header: translucent track, white labels.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final controller = LocaleScope.of(context);
    final current = controller.language;
    void select(AppLanguage language) =>
        onSelected != null ? onSelected!(language) : controller.setLanguage(language);

    return Semantics(
      container: true,
      label: context.l10n.languageSwitcherLabel,
      child: _compact
          ? _Compact(current: current, onSelect: select, onDark: onDark)
          : _List(current: current, onSelect: select),
    );
  }
}

class _Compact extends StatelessWidget {
  const _Compact({required this.current, required this.onSelect, this.onDark = false});

  final AppLanguage current;
  final ValueChanged<AppLanguage> onSelect;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withValues(alpha: 0.12) : const Color(0xFFF2F5F4),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final language in AppLanguage.values)
            Semantics(
              button: true,
              selected: language == current,
              label: language.nativeName,
              excludeSemantics: true,
              child: InkWell(
                key: ValueKey('lang-compact-${language.code}'),
                borderRadius: BorderRadius.circular(10),
                onTap: () => onSelect(language),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: language == current ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    language.shortLabel,
                    // Each label is shown in its own script/direction.
                    textDirection: language.direction,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: language == current
                          ? AppColors.primary
                          : (onDark ? Colors.white.withValues(alpha: 0.85) : AppColors.muted),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _List extends StatelessWidget {
  const _List({required this.current, required this.onSelect});

  final AppLanguage current;
  final ValueChanged<AppLanguage> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final language in AppLanguage.values) ...[
          Semantics(
            button: true,
            selected: language == current,
            inMutuallyExclusiveGroup: true,
            child: Material(
              color: language == current ? AppColors.primaryTint : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: BorderSide(
                  color: language == current ? AppColors.primary : const Color(0xFFDCE3E0),
                  width: language == current ? 2 : 1,
                ),
              ),
              child: InkWell(
                key: ValueKey('lang-list-${language.code}'),
                borderRadius: BorderRadius.circular(14),
                onTap: () => onSelect(language),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      children: [
                        Icon(
                          language == current
                              ? Icons.radio_button_checked
                              : Icons.radio_button_unchecked,
                          color: language == current ? AppColors.primary : const Color(0xFFA9B7B1),
                        ),
                        const SizedBox(width: 14),
                        // Name and direction stack vertically so both wrap
                        // at large text sizes instead of overflowing.
                        // The name keeps the row's direction for alignment;
                        // the bidi algorithm still shapes Arabic correctly.
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                language.nativeName,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                              ),
                              Text(
                                language.isRtl ? l10n.textDirectionRtl : l10n.textDirectionLtr,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}
