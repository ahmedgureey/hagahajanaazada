import 'package:flutter/material.dart';

import '../../features/content/domain/content_enums.dart';
import '../l10n/generated/app_localizations.dart';
import '../localization/localization_config.dart';
import '../theme/app_theme.dart';

extension RulingL10n on Ruling {
  String label(AppLocalizations l10n) => switch (this) {
    Ruling.fardKifayah => l10n.rulingFardKifayah,
    Ruling.wajib => l10n.rulingWajib,
    Ruling.sunnah => l10n.rulingSunnah,
    Ruling.mustahabb => l10n.rulingMustahabb,
    Ruling.mubah => l10n.rulingMubah,
    Ruling.makruh => l10n.rulingMakruh,
    Ruling.haram => l10n.rulingHaram,
    Ruling.disputed => l10n.rulingDisputed,
  };
}

extension VerificationL10n on VerificationStatus {
  String label(AppLocalizations l10n) => switch (this) {
    VerificationStatus.draft => l10n.verificationDraft,
    VerificationStatus.approved => l10n.verificationApproved,
    VerificationStatus.needsRevision => l10n.verificationNeedsRevision,
  };
}

/// Ruling pill: text label + shape, never colour alone (design system §5).
class IslamicRulingIndicator extends StatelessWidget {
  const IslamicRulingIndicator(this.ruling, {super.key});

  final Ruling ruling;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, glyph) = switch (ruling) {
      Ruling.fardKifayah || Ruling.wajib => (AppColors.primary, Colors.white, '◆'),
      Ruling.sunnah => (const Color(0xFFE6F1ED), const Color(0xFF0B4A3E), '◆'),
      Ruling.mustahabb => (const Color(0xFFF6EEDF), const Color(0xFF6E5223), '◆'),
      Ruling.mubah => (AppColors.background, AppColors.muted, '○'),
      Ruling.makruh => (const Color(0xFFFBEBDD), const Color(0xFF8A4510), '○'),
      Ruling.haram => (const Color(0xFFF9E3E3), const Color(0xFF8E1B1B), '✕'),
      Ruling.disputed => (const Color(0xFFECE8F6), const Color(0xFF4A3D80), '?'),
    };
    final label = ruling.label(context.l10n);
    return Semantics(
      label: '${context.l10n.rulingLabel} $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(glyph, style: TextStyle(color: fg, fontSize: 11)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(color: fg, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Amber "awaiting scholar review" notice.
class DraftNotice extends StatelessWidget {
  const DraftNotice({super.key, this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: AppColors.draftBg, borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.draftFg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text ?? context.l10n.draftBanner,
              style: const TextStyle(color: AppColors.draftFg, fontSize: 13, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
