# Ghusl al-Mayyit — Washing Module (Phase 4)

> **Note:** the screen layout described below was replaced in the refinement phase by the single hybrid `GuideModuleScreen`. See [REFINEMENT.md](REFINEMENT.md). Content, rules and data files are unchanged.

> **Status: NOT production-ready.** All religious content and illustrations
> are Phase 1 drafts awaiting approval by a qualified Shafiʿi scholar.
> `washing.json` has `"productionReady": false` and every item is
> `"verification": "draft"`. Release builds therefore **withhold** the guide;
> review builds (`--dart-define=SHOW_DRAFT_CONTENT=true`) and debug builds show
> it with a "DRAFT — not yet verified" banner on every screen.

## 1. What the user gets

From **Home → Rag / Dumar → "Preparation & equipment" or "Washing"**:

| Screen | Contents |
|---|---|
| Module overview | Draft banner, equipment progress, preparation, step guide card with **Start / Resume at step N / Review again**, **Restart** (with confirmation), completed badge |
| Equipment | 16 items in 3 groups — **Required** (water, covering the awrah), **Recommended**, **Practical** (hygiene). Icon, name, description, tap to tick. Count + progress bar. Reset. Saved per gender |
| Before washing | 6 topics (man) / 7 (woman): area, who may wash, privacy & awrah, preparing the deceased, (jewellery & hair), hygiene & PPE, intention |
| Step guide | Step number, progress bar + "Step x of y", illustration, title, ruling badge, instructions, important precautions, references (collapsible), Previous / Next |
| Completion | Done message, **Continue to shrouding** (disabled until that module exists, with a notice), Review again, Back to overview |

### Approved sequence (Phase 1 / Minhāj al-Ṭālibīn)

| # | Man (13 steps) | Woman (15 steps) |
|---|---|---|
| 1 | ws_abdomen — pressing the abdomen *(M)* | ws_abdomen |
| 2 | ws_istinja — cleaning the private parts *(W)* | ws_istinja |
| 3 | ws_teeth_nose *(M)* | ws_teeth_nose |
| 4 | ws_wudu *(S)* | ws_wudu |
| 5 | ws_head_m — head & beard with sidr *(S)* | ws_head_f — head & hair with sidr *(S)* |
| 6 | ws_front — right then left *(S)* | ws_front |
| 7 | ws_back — turning on each side *(S)* | ws_back |
| 8 | ws_rinse — plain water *(W)* | ws_rinse |
| 9 | ws_repeat — three times, camphor last *(S)* | ws_repeat |
| 10 | ws_dry *(M)* | ws_braids_f — three plaits *(S)* |
| 11 | ws_minimum — minimum valid washing *(W)* | ws_dry |
| 12 | ws_nails — **disputed** *(D)* | ws_menses_f — menstruation/childbirth *(W)* |
| 13 | ws_washer_ghusl *(S)* | ws_minimum |
| 14 | | ws_nails *(D)* |
| 15 | | ws_washer_ghusl |

W = obligatory (filled teal badge), S = Sunnah, M = recommended, D = disputed (purple "?" badge).
Shared steps are **one content item** (`gender: both`) used by both guides. There's no duplication.

## 2. Architecture

> **Update (Phase 5):** this code has been generalised into `lib/features/guide_module/` so the shrouding module can reuse it. Washing is now `lib/features/washing/washing_module.dart` (`washingModuleUi`) plus `washing.json`; the class names below map to `GuideModuleContent`, `GuideController`, `ChecklistController` and `GuideProgressStore`. See [SHROUDING_MODULE.md](SHROUDING_MODULE.md) §2. Washing completion now leads to shrouding with the same gender.

```
lib/features/washing/
├── domain/washing_module.dart          EquipmentItem, EquipmentClass, WashingModule,
│                                       GuideAvailability (Available / Withheld / Empty)
├── data/
│   ├── washing_repository.dart         WashingRepository, AssetWashingRepository (offline),
│   │                                   WashingContentParser (validation)
│   └── washing_progress_store.dart     WashingProgress, WashingProgressStore
│                                       (SharedPreferences + in-memory)
├── application/washing_controllers.dart WashingGuideController, EquipmentChecklistController
├── washing_scope.dart                  WashingScope (DI), ModuleAvailability
└── presentation/
    ├── washing_overview_screen.dart
    ├── equipment_screen.dart
    ├── preparation_screen.dart
    ├── washing_step_screen.dart
    ├── washing_completion_screen.dart
    └── widgets/guide_widgets.dart      EducationalIllustration, GuideItemBody, GuideProgressIndicator,
                                        ContentStateNotice, MissingTextNotice, EquipmentIcons
assets/content/washing.json             all washing content (religious text lives ONLY here)
assets/illustrations/washing/*.svg      13 draft illustrations (+ README)
```

* **No religious text in widgets.** Every title, instruction, precaution, reference and equipment description comes from `washing.json`. Widgets hold only UI strings, and those come from the ARB files.
* **Reused building blocks:**
  * `ContentParser.parseItems` and `ContentItem` from Phase 3, now with `precautions` and `sourceId` fields and a new `washing_preparation` category.
  * `GuideItemBody` renders the ruling, explanation, precautions and references for both preparation cards and steps.

### Content rules

* `step` is a **sort key** with gaps (10, 20, …), so gender-specific steps slot in between shared ones (e.g. `ws_braids_f` = 100, `ws_menses_f` = 115). Users see the position number (1, 2, 3…).
* `sourceId` links each item to its Phase 1 step (`wash_m_04`, `equip_01`…) for the scholar.
* Validation: unknown enum value, wrong category, duplicate ID (across equipment and items), bad step → the item is **skipped and reported** (`module.errors`). The overview then shows "Some content could not be loaded and has been hidden".
* **No gaps in a guide.** If any step of a guide can't be shown under the current policy (draft in release, or `needs_revision`), the whole guide is withheld. Showing it with a hole would silently change the approved sequence.
* Missing language: shows "This explanation is not yet available in your language". Never another language, never machine translation.

### Progress storage (SharedPreferences, per gender)

| Key | Value |
|---|---|
| `washing.progress.v1.male` / `.female` | `{"step": 2, "completed": false, "stepId": "ws_teeth_nose"}` |
| `washing.checklist.v1.male` / `.female` | list of ticked equipment IDs |

* Resume prefers `stepId`, so it stays correct if the scholar reorders or adds steps. Otherwise the saved index is clamped into range.
* A corrupted value starts over instead of crashing.
* Ticks for equipment that no longer exists are ignored.

## 3. Illustrations

* 13 SVG files in `assets/illustrations/washing/`, in the Phase 2 line-art style: objects, hands only, or a fully covered silhouette. No faces, skin or awrah. They're bundled, so they work offline.
* Rendered with `flutter_svg`. Each one is labelled **"Illustration · awaiting review"** while its item is unapproved.
* Items with `"illustration": null` (who may wash, jewellery, menstruation note, nails, washer's ghusl), or with a missing or unreadable file, show a **labelled placeholder**: "Illustration not available yet".
* See `assets/illustrations/README.md` for the style rules and the usage map.

## 4. Tests (52 new, 133 total — all passing)

| File | Covers |
|---|---|
| `test/features/washing/washing_content_test.dart` | Bundled JSON valid, not production-ready, all drafts; **exact male & female order**; preparation per gender; shared steps not duplicated; 3 languages for every field; only water + awrah cover required; every illustration file exists; invalid equipment/category/duplicates rejected; **approval: production withholds, review shows as draft, `needs_revision` withholds whole guide, approved+ready shows without draft flag**; empty guide; loads from app bundle |
| `test/features/washing/washing_controllers_test.dart` | Prev/Next bounds, Next on last completes; **save & resume after restart**; resume by step ID after reordering; out-of-range index clamped; **restart** clears; male/female separate; checklist toggle/persist/reset; stale ticks ignored; SharedPreferences round-trip; corrupted value |
| `test/features/washing/washing_flow_test.dart` | Gender selection (13 vs 15 steps); both tiles open the module; **checklist UI** count/persist/reset; preparation per gender; **every male step in order**; Previous/Next, ruling, precautions, references; female braiding + menstruation; **resume after app restart**; restart with confirmation; **completion** + shrouding disabled; Somali & Arabic content titles; **Arabic RTL** (Next left, Previous right, back arrow right); real SVG loads / **missing illustration placeholder**; **missing translation notice**; **production withholds**; invalid items hidden with notice; **responsive 320×568, 360×640, 430×932 at 200 % text in all 3 languages**; **offline with network blocked** |

### Bugs the tests found (fixed)

* The step screen marked progress during its first build, and Flutter threw "setState during build". Progress is now saved after the first frame.
* At 200 % text: the step header (two lines plus counter) overflowed the fixed-height app bar, the Previous/Next labels wrapped into a tall bar, and the illustration placeholder overflowed its box. Fixed with a one-line scaling title, the counter moved into the body, and scaling labels and placeholder.
* Illustration loading reused `rootBundle`'s shared cache, which could hand back a stale load. It now loads uncached; the widget keeps its own copy.

## 5. Not done / open

* **Scholar approval:** content and all 13 illustrations. Open review items are noted inside the content: rev_06 (washer priority), rev_07 (counting the washes), rev_08 (camphor), rev_09 (nails, disputed). See `../content/10_scholar_review_register.md`.
* **Final illustrations:** the current ones are placeholders that set the style; a professional illustrator should replace them, keeping the same file names.
* **Shrouding:** "Continue to shrouding" stays disabled until `ModuleAvailability.shrouding` is true.
* **Real devices:** layout was checked by eye in the web build only. Android and iOS still need a manual check.

## 6. Files created / modified in this phase

**Created**
* `assets/content/washing.json`
* `assets/illustrations/README.md`, `assets/illustrations/washing/*.svg` (13)
* `lib/features/washing/` (all files listed in §2)
* `test/features/washing/washing_content_test.dart`, `washing_controllers_test.dart`, `washing_flow_test.dart`
* `docs/WASHING_MODULE.md` (this file)

**Modified**
* `pubspec.yaml`: `flutter_svg`; illustrations asset folder.
* `assets/content/content.json`: removed `wash_m_06` and `wash_f_05` (moved to `washing.json`, so there's one source).
* `lib/features/content/domain/content_item.dart`: `precautions`, `sourceId`; `step` documented as a sort key.
* `lib/features/content/domain/content_enums.dart`: `washingPreparation` category.
* `lib/features/content/data/content_repository.dart`: public `parseItems` / `localized`; parses `precautions`, `sourceId`.
* `lib/app.dart`, `lib/main.dart`: `WashingScope` with asset repository and SharedPreferences store.
* `lib/features/guide/guide_overview_screen.dart`: Preparation and Washing tiles open the module.
* `lib/core/l10n/arb/app_{en,so,ar}.arb`: 36 new UI keys.
* `test/helpers/test_app.dart`: `FakeWashingRepository`, washing parameters.
