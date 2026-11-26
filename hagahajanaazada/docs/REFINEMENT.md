# Refinement phase: simplified structure and hybrid navigation

> All religious content is still **DRAFT** and must be approved by a qualified
> Shafiʿi scholar before release. This phase changed navigation and layout
> only. No ruling, Arabic text or translation was changed.

The Play Store app `co.d4dx.janazaguide` was used **only as a functional
reference**: a category list, then a numbered list of steps you can open, plus a
detail view. None of its visuals, illustrations, branding or text were copied.

## New structure

```
Splash (only while preferences load, no artificial delay)
  └─ Welcome / language selection (first launch only)
       └─ Home: branding · language switcher · Rag / Dumar cards · library · settings
            └─ Gender guide: 4 modules, each opens directly, no required order
                 01 Dhaqidda Janaasada (washing)
                 02 Kafanta (shrouding)
                 03 Salaadda Janaasada (prayer)
                 04 Ducooyinka (supplications library, filtered by gender)
```

## Hybrid module screen

`GuideModuleScreen` (`lib/features/guide_module/presentation/guide_module_screen.dart`)
replaces the old overview, materials, preparation, step and completion screens.
Both modes read the same `GuideModuleContent`, so content has a single source
of truth.

**Quick Reference** (default) is one scrolling list:
1. intro, draft banner, mode switcher
2. progress card (Start / Resume at step N / Review again, plus restart with confirmation)
3. expandable sections:
   - materials (checklist with quantities and progress), washing and shrouding only
   - preparation
   - arrangement (prayer only)
   - steps (open by default, with "expand all" and "collapse all")
   - precautions (gathered from the items shown)
   - completion / next module
4. every step is a `GuideStepCard`. Opened, it shows the illustration, ruling,
   Arabic (if any), instructions, precautions, collapsible references and
   "Open step by step".

**Step-by-Step**:
- mode switcher at the top, then "All steps" (back to the list), the gender, and a
  step counter that opens a jump-to-step sheet
- progress bar, the step content, and Previous / Next (Next on the last step shows completion)

**Position is kept** in both directions. Switching to the list opens the current
step's card and scrolls it into view. Switching back resumes at the same step.
Progress is still saved per module and gender in `GuideProgressStore`.

The prayer module shows all four takbīrs as an accordion and a learning mode,
with the notice that the phone is not needed during the prayer.

## Library

`ArabicSupplicationCard` takes `collapsible: true` in the library. Supplications
whose Arabic is longer than 200 characters start collapsed behind a "Show
supplication" toggle. The sacred text is hidden or shown as a whole and never
cut short. Copy stays available while collapsed. Short supplications have no
toggle.

## Components

| Required name | Where |
|---|---|
| GenderSelectionCard, GuideCategoryCard | `core/widgets/guide_cards.dart` |
| ExpandableGuideSection, GuideStepCard, StepNavigation, GuideModeSwitcher | `guide_module/presentation/widgets/guide_components.dart` |
| EquipmentChecklist | `guide_module/presentation/widgets/equipment_checklist.dart` |
| EducationalIllustration, ReligiousReferenceSection*, GuideProgressIndicator** | `guide_module/presentation/widgets/guide_widgets.dart` |
| IslamicRulingIndicator | `core/widgets/status_badges.dart` |
| ArabicSupplicationCard | `features/supplications/arabic_supplication_card.dart` |
| LanguageSwitcher | existing, unchanged |

\* The model class `ReligiousReference` already exists, so the widget is
`ReligiousReferenceSection`.
\** Named `GuideProgressIndicator` to avoid clashing with Flutter's `ProgressIndicator`.

Renamed: `RulingBadge` → `IslamicRulingIndicator`, `IllustrationView` →
`EducationalIllustration`, `StepProgressBar` → `GuideProgressIndicator`,
`SupplicationView` → `ArabicSupplicationCard`.

## Removed or simplified

* 5 separate screens merged into `GuideModuleScreen`.
* The "Preparation & equipment" tile on the gender guide; preparation now lives inside each module.
* Show/hide toggle on short supplications.
* In step mode the header scrolls with the content, so 200% text fits on 320×568.

## Tests

`test/features/guide_module/hybrid_navigation_test.dart` (12 tests) covers:
- splash, and welcome on first launch only
- the four modules opening directly
- section and card expand/collapse, plus expand all / collapse all
- the contents of an opened step card
- "open step by step" at a given step
- keeping the position when switching modes, and jump to step
- the prayer accordion with four takbīrs
- the library's long and short cards
- right-to-left layout in Arabic

The existing washing, shrouding, prayer and app-flow tests were ported to the
new keys (`module-*`, `section-*`, `step-list`).

`flutter analyze`: no issues. `flutter test`: 212 passing.
