import 'package:flutter/foundation.dart';

import '../../../core/localization/app_language.dart';
import 'content_enums.dart';
import 'content_item.dart';

/// Result of looking up one piece of religious text for a language.
///
/// There is deliberately no automatic fallback to another language and no
/// machine translation: when text is missing the UI must say so.
sealed class ResolvedText {
  const ResolvedText();
}

class AvailableText extends ResolvedText {
  const AvailableText(this.text);
  final String text;
}

class MissingText extends ResolvedText {
  const MissingText(this.language);
  final AppLanguage language;
}

/// Arabic readers see the original sacred text; no translation applies.
class NotApplicable extends ResolvedText {
  const NotApplicable();
}

/// Decides which content may be shown.
///
/// Production builds show only scholar-approved items. Draft content is shown
/// in debug/profile builds, or in any build run with
/// `--dart-define=SHOW_DRAFT_CONTENT=true` (for scholar review builds).
class ContentVisibilityPolicy {
  const ContentVisibilityPolicy({required this.allowDrafts});

  static const ContentVisibilityPolicy fromEnvironment = ContentVisibilityPolicy(
    allowDrafts: bool.fromEnvironment('SHOW_DRAFT_CONTENT', defaultValue: !kReleaseMode),
  );

  final bool allowDrafts;

  bool canShow(ContentItem item) => canShowStatus(item.verification);

  /// Same rule for anything carrying a verification status (e.g. materials).
  bool canShowStatus(VerificationStatus status) =>
      status.isApproved || (allowDrafts && status == VerificationStatus.draft);
}

class ContentLocalizer {
  const ContentLocalizer(this.language);

  final AppLanguage language;

  ResolvedText title(ContentItem item) => _resolve(item.title);

  ResolvedText explanation(ContentItem item) => _resolve(item.explanation);

  /// Translation of [ContentItem.arabicOriginal] in the current language.
  ResolvedText translation(ContentItem item) {
    if (language == AppLanguage.arabic) return const NotApplicable();
    return _resolve(item.translation);
  }

  String? referenceSource(ReligiousReference reference) => _properNoun(reference.source);

  String? referenceDetail(ReligiousReference reference) => _properNoun(reference.detail);

  /// One reference as display text, e.g. "Ṣaḥīḥ Muslim (Umm Salamah)" or
  /// "صحيح مسلم (أم سلمة)".
  ///
  /// Each part is wrapped in Unicode first-strong isolates (FSI … PDI) so
  /// the bidi algorithm lays out every name in its own direction and the
  /// parentheses stay attached to the right word, even if scripts mix.
  String? formatReference(ReligiousReference reference) {
    final source = referenceSource(reference);
    if (source == null) return null;
    final detail = referenceDetail(reference);
    return detail == null ? _isolate(source) : '${_isolate(source)} (${_isolate(detail)})';
  }

  /// Reference names are proper nouns, not religious text. In Somali and
  /// English the transliterated English form is an acceptable fallback.
  /// In Arabic nothing in Latin script is shown: a missing Arabic form is
  /// simply left out.
  String? _properNoun(LocalizedText text) {
    final own = text.of(language);
    if (own != null) return own;
    if (language.isRtl) return null;
    return text.of(AppLanguage.english);
  }

  static const String _fsi = '\u{2068}'; // FIRST STRONG ISOLATE
  static const String _pdi = '\u{2069}'; // POP DIRECTIONAL ISOLATE

  static String _isolate(String text) => '$_fsi$text$_pdi';

  ResolvedText _resolve(LocalizedText text) {
    final value = text.of(language);
    return value == null ? MissingText(language) : AvailableText(value);
  }
}
