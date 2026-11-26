import '../../../core/localization/app_language.dart';
import 'content_enums.dart';

/// Text stored separately per language (one field per language code), never
/// merged into a single string. Empty or whitespace-only values count as
/// missing.
class LocalizedText {
  const LocalizedText(this._values);

  static const LocalizedText empty = LocalizedText({});

  final Map<String, String> _values;

  /// The text for [language] exactly as stored, or `null` if missing.
  String? of(AppLanguage language) {
    final value = _values[language.code];
    if (value == null || value.trim().isEmpty) return null;
    return value;
  }

  bool has(AppLanguage language) => of(language) != null;

  /// Languages that have text.
  Iterable<AppLanguage> get availableLanguages => AppLanguage.values.where(has);

  /// All stored values exactly as written (for the local database).
  Map<String, String> get values => Map.unmodifiable(_values);
}

/// A source reference such as "Ṣaḥīḥ Muslim" or "Minhāj al-Ṭālibīn".
class ReligiousReference {
  const ReligiousReference({required this.source, this.detail = LocalizedText.empty});

  /// Name of the source, per language (transliteration for so/en, Arabic
  /// script for ar).
  final LocalizedText source;

  /// Optional locator (narrator, chapter, edition), per language — e.g.
  /// `{"ar": "أم سلمة", "so": "Umm Salama", "en": "Umm Salamah"}`. Stored per
  /// language so Arabic lines never mix in Latin script.
  final LocalizedText detail;
}

/// One unit of Islamic educational content: a guide step or a supplication.
///
/// Field mapping to the Phase 3 requirements:
/// * [arabicOriginal] — the sacred text (Qur'an / hadith / duʿāʾ) exactly as
///   approved, with tashkīl. Never edited, normalised or trimmed in code.
/// * [explanation] — the Arabic, Somali and English explanations
///   (`explanation.ar`, `explanation.so`, `explanation.en`).
/// * [translation] — Somali and English translations of [arabicOriginal]
///   (`translation.so`, `translation.en`). There is never an Arabic
///   "translation": Arabic readers read the original.
class ContentItem {
  const ContentItem({
    required this.id,
    required this.step,
    required this.category,
    required this.gender,
    required this.title,
    required this.explanation,
    required this.ruling,
    required this.verification,
    this.arabicOriginal,
    this.translation = LocalizedText.empty,
    this.references = const [],
    this.illustrationAsset,
    this.precautions = LocalizedText.empty,
    this.sourceId,
  });

  /// Stable ID matching the Phase 1 document (e.g. `wash_m_06`, `dua_06`).
  final String id;

  /// Sort key within its category (ascending). Guides may use gaps
  /// (10, 20, 30…) so gender-specific steps can be slotted between shared
  /// ones; the step number shown to users is the position in the guide.
  final int step;
  final ContentCategory category;
  final ContentGender gender;
  final LocalizedText title;
  final String? arabicOriginal;
  final LocalizedText explanation;
  final LocalizedText translation;
  final Ruling ruling;
  final List<ReligiousReference> references;

  /// Path under `assets/illustrations/`, or `null` when not drawn yet.
  final String? illustrationAsset;
  final VerificationStatus verification;

  /// Important precautions for this step, per language (may be empty).
  final LocalizedText precautions;

  /// The Phase 1 research-document ID this item was taken from
  /// (e.g. `wash_m_06`), for scholar review traceability.
  final String? sourceId;

  bool get hasSacredText => arabicOriginal != null && arabicOriginal!.trim().isNotEmpty;
}
