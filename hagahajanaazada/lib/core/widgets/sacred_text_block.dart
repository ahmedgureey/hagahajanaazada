import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Displays sacred Arabic text (Qur'an, hadith, supplication) exactly as
/// given, always right-to-left — even when the app is in Somali or English —
/// with an optional translation underneath in the app's own direction.
///
/// Rules enforced here:
/// * the Arabic string is rendered unmodified (no trimming/normalising);
/// * never truncated: no `maxLines`, no ellipsis, wraps freely;
/// * line height ≥ 2.0 so tashkīl on adjacent lines never collide;
/// * [scale] multiplies the size on top of the system text scaler.
class SacredTextBlock extends StatelessWidget {
  const SacredTextBlock({
    super.key,
    required this.arabic,
    this.translation,
    this.translationLabel,
    this.missingTranslationNotice,
    this.scale = 1.0,
  });

  final String arabic;

  /// Approved translation in the current UI language, if any.
  final String? translation;
  final String? translationLabel;

  /// Shown instead of [translation] when none is available. Callers pass a
  /// localized notice — never a machine translation.
  final String? missingTranslationNotice;
  final double scale;

  static const double baseArabicSize = 24;
  static const double arabicLineHeight = 2.05;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const ValueKey('sacred-arabic-container'),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.goldTint,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFEDE2CC)),
          ),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              arabic,
              key: const ValueKey('sacred-arabic-text'),
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              locale: const Locale('ar'),
              softWrap: true,
              style: TextStyle(
                fontFamily: AppFonts.sacred,
                fontFamilyFallback: AppFonts.sacredFallback,
                fontSize: baseArabicSize * scale,
                height: arabicLineHeight,
                color: AppColors.ink,
              ),
            ),
          ),
        ),
        if (translation != null || missingTranslationNotice != null) ...[
          const SizedBox(height: 12),
          if (translationLabel != null && translation != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                translationLabel!,
                style: textTheme.labelMedium?.copyWith(color: AppColors.muted),
              ),
            ),
          if (translation != null)
            Text(
              translation!,
              key: const ValueKey('sacred-translation-text'),
              textAlign: TextAlign.start,
              style: textTheme.bodyLarge?.copyWith(
                fontSize: (textTheme.bodyLarge?.fontSize ?? 16) * scale,
                color: const Color(0xFF3E4C47),
              ),
            )
          else
            _MissingNotice(text: missingTranslationNotice!),
        ],
      ],
    );
  }
}

class _MissingNotice extends StatelessWidget {
  const _MissingNotice({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('sacred-translation-missing'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodySmall)),
        ],
      ),
    );
  }
}
