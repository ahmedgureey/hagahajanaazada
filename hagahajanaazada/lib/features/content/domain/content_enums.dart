/// Enumerations used by religious content items. Each value has a stable
/// `key` used in `assets/content/*.json`; never rename a key once content
/// has been approved.
library;

enum ContentCategory {
  preparation('preparation'),
  equipment('equipment'),
  washingPreparation('washing_preparation'),
  shroudingPreparation('shrouding_preparation'),
  prayerPreparation('prayer_preparation'),
  prayerArrangement('prayer_arrangement'),
  washing('washing'),
  shrouding('shrouding'),
  prayer('prayer'),
  supplication('supplication');

  const ContentCategory(this.key);
  final String key;

  static ContentCategory? tryParse(String? key) => values.where((v) => v.key == key).firstOrNull;
}

/// The gender of the deceased a content item applies to.
enum DeceasedGender {
  male('male'),
  female('female');

  const DeceasedGender(this.key);
  final String key;
}

/// Which deceased an item applies to (`both` = shared by men and women).
enum ContentGender {
  male('male'),
  female('female'),
  both('both');

  const ContentGender(this.key);
  final String key;

  bool appliesTo(DeceasedGender gender) => this == ContentGender.both || key == gender.key;

  static ContentGender? tryParse(String? key) => values.where((v) => v.key == key).firstOrNull;
}

/// Islamic ruling classification (Shafiʿi terminology, Phase 1 legend).
enum Ruling {
  fardKifayah('fard_kifayah'),
  wajib('wajib'),
  sunnah('sunnah'),
  mustahabb('mustahabb'),
  mubah('mubah'),
  makruh('makruh'),
  haram('haram'),
  disputed('disputed');

  const Ruling(this.key);
  final String key;

  bool get isObligatory => this == fardKifayah || this == wajib;

  static Ruling? tryParse(String? key) => values.where((v) => v.key == key).firstOrNull;
}

/// Scholar review state of a content item.
enum VerificationStatus {
  draft('draft'),
  approved('approved'),
  needsRevision('needs_revision');

  const VerificationStatus(this.key);
  final String key;

  bool get isApproved => this == approved;

  static VerificationStatus? tryParse(String? key) => values.where((v) => v.key == key).firstOrNull;
}
