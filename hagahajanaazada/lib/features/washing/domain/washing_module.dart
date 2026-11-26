import '../../content/data/content_repository.dart';
import '../../content/domain/content_enums.dart';
import '../../content/domain/content_item.dart';
import '../../content/domain/content_localizer.dart';

/// Whether a piece of equipment is required for a valid washing, recommended
/// by the Sunnah/jurists, or a practical (hygiene) item with no specific
/// ruling — as classified in the Phase 1 equipment list.
enum EquipmentClass {
  required('required'),
  recommended('recommended'),
  practical('practical');

  const EquipmentClass(this.key);
  final String key;

  static EquipmentClass? tryParse(String? key) => values.where((v) => v.key == key).firstOrNull;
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
    this.sourceId,
  });

  final String id;

  /// Icon key resolved by the presentation layer (e.g. `water`, `gloves`).
  final String icon;
  final EquipmentClass classification;
  final Ruling ruling;
  final LocalizedText name;
  final LocalizedText description;
  final VerificationStatus verification;
  final String? sourceId;
}

/// All washing content for one app build, parsed from
/// `assets/content/washing.json`.
class WashingModule {
  WashingModule({
    required this.productionReady,
    required List<EquipmentItem> equipment,
    required List<ContentItem> items,
    this.errors = const [],
  }) : equipment = List.unmodifiable(equipment),
       items = List.unmodifiable(items);

  /// Set to `true` in the JSON only after a qualified Shafiʿi scholar has
  /// approved every item and illustration in the module.
  final bool productionReady;
  final List<EquipmentItem> equipment;
  final List<ContentItem> items;

  /// Items that failed validation. They are left out of every list.
  final List<ContentParseError> errors;

  List<ContentItem> preparationFor(DeceasedGender gender) =>
      _sorted(ContentCategory.washingPreparation, gender);

  /// The ordered washing guide for [gender]: shared steps plus that gender's
  /// own steps, sorted by their `step` key.
  List<ContentItem> stepsFor(DeceasedGender gender) => _sorted(ContentCategory.washing, gender);

  List<ContentItem> _sorted(ContentCategory category, DeceasedGender gender) =>
      items.where((i) => i.category == category && i.gender.appliesTo(gender)).toList()
        ..sort((a, b) => a.step.compareTo(b.step));
}

/// What the app may show for a guide under the current content policy.
sealed class GuideAvailability {
  const GuideAvailability();

  /// Decides availability for [gender]. A guide is withheld as a whole when
  /// any of its steps may not be shown: showing a sequence with gaps would
  /// silently change the approved order.
  static GuideAvailability of(
    WashingModule module,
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
