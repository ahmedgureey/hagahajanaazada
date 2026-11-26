import '../../content/data/content_repository.dart';
import '../../content/domain/content_enums.dart';
import '../../content/domain/content_item.dart';
import '../../content/domain/content_localizer.dart';

/// The step-by-step modules that share this engine. Each one has its own
/// content file, its own categories and its own progress keys.
enum GuideModuleKind {
  washing(
    key: 'washing',
    assetPath: 'assets/content/washing.json',
    preparationCategory: ContentCategory.washingPreparation,
    stepCategory: ContentCategory.washing,
  ),
  shrouding(
    key: 'shrouding',
    assetPath: 'assets/content/shrouding.json',
    preparationCategory: ContentCategory.shroudingPreparation,
    stepCategory: ContentCategory.shrouding,
  ),
  prayer(
    key: 'prayer',
    assetPath: 'assets/content/prayer.json',
    preparationCategory: ContentCategory.prayerPreparation,
    stepCategory: ContentCategory.prayer,
    arrangementCategory: ContentCategory.prayerArrangement,
  );

  const GuideModuleKind({
    required this.key,
    required this.assetPath,
    required this.preparationCategory,
    required this.stepCategory,
    this.arrangementCategory,
  });

  /// Value of `"module"` in the JSON and prefix of stored progress keys.
  final String key;
  final String assetPath;
  final ContentCategory preparationCategory;
  final ContentCategory stepCategory;

  /// Optional extra section (prayer: positions and rows).
  final ContentCategory? arrangementCategory;

  Set<ContentCategory> get categories => {preparationCategory, stepCategory, ?arrangementCategory};
}

/// Whether a material is obligatory, recommended (Sunnah / jurists),
/// merely permitted, or a practical item with no specific ruling.
enum EquipmentClass {
  required('required'),
  recommended('recommended'),
  optional('optional'),
  practical('practical');

  const EquipmentClass(this.key);
  final String key;

  static EquipmentClass? tryParse(String? key) => values.where((v) => v.key == key).firstOrNull;
}

/// What kind of material it is — lets the shrouding module list cloth
/// pieces separately from accessories.
enum MaterialKind {
  cloth('cloth'),
  accessory('accessory'),
  tool('tool');

  const MaterialKind(this.key);
  final String key;

  static MaterialKind? tryParse(String? key) => values.where((v) => v.key == key).firstOrNull;
}

class EquipmentItem {
  const EquipmentItem({
    required this.id,
    required this.icon,
    required this.classification,
    required this.ruling,
    required this.name,
    required this.description,
    required this.verification,
    this.gender = ContentGender.both,
    this.kind = MaterialKind.tool,
    this.quantity,
    this.illustrationAsset,
    this.sourceId,
  });

  final String id;

  /// Icon key resolved by the presentation layer (e.g. `water`, `cloth`).
  final String icon;
  final EquipmentClass classification;
  final Ruling ruling;
  final LocalizedText name;

  /// Purpose and recommended characteristics, per language.
  final LocalizedText description;
  final VerificationStatus verification;

  /// Which deceased this material is for (e.g. the woman's khimār).
  final ContentGender gender;
  final MaterialKind kind;

  /// Number of pieces, only when the approved content states one
  /// (e.g. three wrapping sheets). Never invented.
  final int? quantity;
  final String? illustrationAsset;
  final String? sourceId;
}

/// All content of one module, parsed from its JSON file.
class GuideModuleContent {
  GuideModuleContent({
    required this.kind,
    required this.productionReady,
    required List<EquipmentItem> equipment,
    required List<ContentItem> items,
    this.errors = const [],
  }) : equipment = List.unmodifiable(equipment),
       items = List.unmodifiable(items);

  final GuideModuleKind kind;

  /// Set to `true` in the JSON only after a qualified Shafiʿi scholar has
  /// approved every item and illustration in the module.
  final bool productionReady;

  /// All materials. Use [equipmentFor] for one gender.
  final List<EquipmentItem> equipment;
  final List<ContentItem> items;

  /// Items that failed validation. They are left out of every list.
  final List<ContentParseError> errors;

  List<EquipmentItem> equipmentFor(DeceasedGender gender) =>
      equipment.where((e) => e.gender.appliesTo(gender)).toList();

  List<ContentItem> preparationFor(DeceasedGender gender) =>
      _sorted(kind.preparationCategory, gender);

  /// Positions and rows (prayer only); empty for modules without it.
  List<ContentItem> arrangementFor(DeceasedGender gender) {
    final category = kind.arrangementCategory;
    return category == null ? const [] : _sorted(category, gender);
  }

  /// The ordered guide for [gender]: shared steps plus that gender's own
  /// steps, sorted by their `step` key.
  List<ContentItem> stepsFor(DeceasedGender gender) => _sorted(kind.stepCategory, gender);

  List<ContentItem> _sorted(ContentCategory category, DeceasedGender gender) =>
      items.where((i) => i.category == category && i.gender.appliesTo(gender)).toList()
        ..sort((a, b) => a.step.compareTo(b.step));
}

/// What the app may show for a guide under the current content policy.
sealed class GuideAvailability {
  const GuideAvailability();

  /// A guide is withheld as a whole when any of its steps may not be
  /// shown: a sequence with gaps would silently change the approved order.
  static GuideAvailability of(
    GuideModuleContent module,
    DeceasedGender gender,
    ContentVisibilityPolicy policy,
  ) {
    final steps = module.stepsFor(gender);
    if (steps.isEmpty) return const GuideEmpty();
    if (!steps.every(policy.canShow)) return const GuideWithheld();
    final isDraft = steps.any((s) => !s.verification.isApproved) || !module.productionReady;
    return GuideAvailable(steps, isDraft: isDraft);
  }
}

class GuideAvailable extends GuideAvailability {
  const GuideAvailable(this.steps, {required this.isDraft});
  final List<ContentItem> steps;

  /// `true` until the scholar has approved everything: the UI must keep
  /// showing the draft notice and never present it as verified.
  final bool isDraft;
}

class GuideWithheld extends GuideAvailability {
  const GuideWithheld();
}

class GuideEmpty extends GuideAvailability {
  const GuideEmpty();
}
