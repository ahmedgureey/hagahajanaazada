# Takfīn al-Mayyit — Shrouding Module (Phase 5)

> **Note:** the screen layout described below was replaced in the refinement phase by the single hybrid `GuideModuleScreen`. See [REFINEMENT.md](REFINEMENT.md). Content, rules and data files are unchanged.

> **Status: NOT production-ready.** All religious content and the 11
> illustrations are Phase 1 drafts awaiting approval by a qualified Shafiʿi
> scholar. `shrouding.json` has `"productionReady": false` and every item is
> `"verification": "draft"`. Release builds therefore **withhold** the guide,
> preparation and materials. Review builds (`--dart-define=SHOW_DRAFT_CONTENT=true`)
> and debug builds show them with a "DRAFT — not yet verified" banner.

## 1. What the user gets

Entry points:
* **Home → Rag/Dumar → "Shrouding"** (guide tile 3)
* **Washing completion → "Continue to shrouding"**, which keeps the **same gender** (tested for both)

| Screen | Contents |
|---|---|
| Module overview | Draft banner, materials progress, preparation, step guide card (Start / Resume at step N / Review again, Restart with confirmation), completed badge |
| Shroud materials | **Cloth pieces summary** (number of recommended pieces, illustration, list with ×quantity). Then the checklist in 4 groups: **Required** (one garment covering the body), **Recommended** (the pieces, ḥanūṭ, cotton, incense, ties), **Permitted (optional)** (man's shirt + turban), **Practical** (clean surface, scissors). Saved per gender |
| Before shrouding | Man: rulings of a man's shroud, area & materials, covering & privacy, preparing & perfuming the pieces. Woman: rulings of a woman's shroud, area, privacy, **who shrouds a woman**, preparing the pieces |
| Step guide | Number, progress, illustration, title, ruling, instructions, precautions, references, Previous/Next |
| Completion | "Continue to the Janazah prayer" **disabled** (module not built), with a notice; Review again; Back to overview |

### Cloth pieces (from Phase 1 — no measurements)

| | Man | Woman |
|---|---|---|
| Obligatory | 1 garment covering the body *(how much it must cover: rev_04)* | same |
| Recommended | **3** wrapping sheets (lifāfah), white | **5**: waist-wrapper (izār), shirt (qamīṣ), head-covering (khimār), **2** wrapping sheets |
| Permitted | shirt + turban under the sheets (max 5 pieces) | — |

There are no cloth sizes, because Phase 1 gives none. The only guidance is "from head to feet with extra at both ends for tying". A test checks that no measurement units appear in the content.

### Approved sequence

| # | Man (5) | Woman (8) |
|---|---|---|
| 1 | ss_lay_m — spread three sheets, ḥanūṭ *(M)* | ss_lay_f — two sheets + shirt laid out *(M)* |
| 2 | ss_place — body on sheets, cotton & ḥanūṭ *(M)* | ss_place |
| 3 | ss_wrap — fold each sheet *(M; order rev_11)* | ss_izar_f — waist-wrapper *(M)* |
| 4 | ss_tie — tie; untie in grave *(M)* | ss_qamis_f — shirt *(M)* |
| 5 | ss_ihram — if died in iḥrām *(W)* | ss_khimar_f — head-covering, plaits behind *(M)* |
| 6 | | ss_wrap |
| 7 | | ss_tie |
| 8 | | ss_ihram |

Shared steps (`ss_place`, `ss_wrap`, `ss_tie`, `ss_ihram`) are single items with `gender: both`.

## 2. Architecture: one engine, two modules

In this phase the washing code was **generalised** into a shared engine, so shrouding adds no duplicated screens or logic:

```
lib/features/guide_module/                 shared engine (was lib/features/washing/)
├── domain/guide_module_content.dart       GuideModuleKind (washing | shrouding), EquipmentItem
│                                          (+ gender, kind cloth/accessory/tool, quantity,
│                                          illustration), EquipmentClass (+ optional),
│                                          GuideModuleContent, GuideAvailability
├── data/guide_module_repository.dart      AssetGuideModuleRepository(kind), GuideModuleParser
├── data/guide_progress_store.dart         GuideProgress, GuideProgressStore (per module + gender)
├── application/guide_controllers.dart     GuideController, ChecklistController
├── guide_module_scope.dart                GuideModulesScope, ModuleAvailability
└── presentation/
    ├── guide_module_ui.dart               GuideModuleUi — per-module strings + next module
    ├── module_overview_screen.dart, materials_screen.dart, preparation_screen.dart,
    │   guide_step_screen.dart, completion_screen.dart
    └── widgets/guide_widgets.dart         EducationalIllustration, GuideItemBody, GuideProgressIndicator…
lib/features/washing/washing_module.dart     washingModuleUi + WashingOverviewScreen
lib/features/shrouding/shrouding_module.dart shroudingModuleUi + ShroudingOverviewScreen
assets/content/shrouding.json               all shrouding content
assets/illustrations/shrouding/*.svg        11 draft illustrations
```

* **A module = one JSON file + one `GuideModuleUi`.** The prayer module, or any future one, follows the same pattern.
* **Gender handoff:** `GuideModuleUi.nextModule` is a builder that receives the gender. Washing's builder returns `ShroudingOverviewScreen(gender: g)`.
* **Progress keys:** `shrouding.progress.v1.<gender>` and `shrouding.checklist.v1.<gender>`. The washing keys are **unchanged**, so washing progress saved earlier still loads.
* **Materials approval (new, applies to washing too):** the materials screen is withheld unless every material may be shown under the policy (`ContentVisibilityPolicy.canShowStatus`). Before this, washing equipment was always shown.

## 3. Illustrations (11, draft)

| File | Shows | Used by |
|---|---|---|
| `sheets_three.svg` | three sheets, widest first (numbered 1–3) | sm_lifafa_m, sp_rulings_m, ss_lay_m |
| `sheets_two_shirt.svg` | two sheets + shirt, izār & khimār beside | ss_lay_f |
| `five_pieces.svg` | the woman's five pieces as objects | sm_izar_f (summary), sp_rulings_f |
| `body_on_sheets.svg` | fully covered body on sheets, perfume marks | ss_place |
| `izar.svg`, `qamis.svg`, `khimar.svg` | each piece | woman's steps 3–5 |
| `wrap.svg` | flap 1 then flap 2 | ss_wrap |
| `tie.svg` | wrapped shroud with ties | ss_tie |
| `shroud_kit.svg` | materials on a clean surface | sp_area |
| `incense.svg` | incense burner | sm_incense, sp_cut |

* Same line-art style as washing: no faces, skin or awrah, and no dimensions.
* Each one is labelled "Illustration · awaiting review".
* `sp_privacy`, `sp_who_f` and `ss_ihram` have no illustration and show the labelled placeholder.

## 4. Tests

**34 new tests; 167 in total, all passing.** `flutter analyze` reports no issues.

| File | Covers |
|---|---|
| `test/features/shrouding/shrouding_content_test.dart` | Valid, all drafts, not production-ready; **exact male/female order**; preparation per gender; **3 vs 5 recommended pieces**, female pieces present, male sheets absent; obligatory vs recommended vs permitted; **no measurements in content**; 3 languages + Phase 1 source everywhere; illustrations exist; wrong module / foreign items / bad quantity rejected; production withholds; **progress separate per module and gender**; checklist only has the gender's own materials; namespaced SharedPreferences keys; loads from bundle |
| `test/features/shrouding/shrouding_flow_test.dart` | Male 5 / female 8 steps with gender label; every female step in order; **cloth summary "3/5 recommended pieces"**, ×3 badge, optional section; checklist persists **separately from washing**, reset; preparation per gender; **resume after restart + restart**; completion with **prayer disabled**; Somali/Arabic titles, **RTL**; missing illustration placeholder; missing Arabic explanation notice; **production withholds guide, materials, preparation**; responsive 320×568 & 430×932 at 200 % in 3 languages (whole guide to completion); offline with network blocked |
| `test/features/washing/washing_flow_test.dart` (updated) | **Washing completion → shrouding with the same gender** (male and female) |

## 5. Open items

* **Scholar approval** of content and illustrations: rev_04 (minimum shroud), rev_05 (who pays), rev_11 (folding order), rev_12 (woman's five pieces, hadith grade, silk), plus the 🟡 notes inside items (laying-out order, plaits placement, incense hadith grade).
* **Final illustrations:** the current set are placeholders that set the style.
* **Janazah prayer module:** "Continue to the Janazah prayer" stays disabled until it exists (`ModuleAvailability.prayer`, `shroudingModuleUi.nextModule`).
* **Real devices:** checked in the web build only; Android and iOS still need a manual check.

## 6. Files

**Created**
* `assets/content/shrouding.json`, `assets/illustrations/shrouding/*.svg` (11)
* `lib/features/shrouding/shrouding_module.dart`, `lib/features/washing/washing_module.dart`
* `lib/features/guide_module/presentation/guide_module_ui.dart`
* `test/features/shrouding/shrouding_content_test.dart`, `shrouding_flow_test.dart`
* `docs/SHROUDING_MODULE.md`

**Moved and generalised** (`git mv`, history kept): `lib/features/washing/{domain,data,application,presentation,washing_scope.dart}` → `lib/features/guide_module/…`

**Modified**
* `lib/features/content/domain/content_enums.dart`: `shrouding_preparation` category.
* `lib/features/content/domain/content_localizer.dart`: `canShowStatus`.
* `lib/app.dart`, `lib/main.dart`: `GuideModulesScope` with one repository per module.
* `lib/features/guide/guide_overview_screen.dart`: the Shrouding tile opens the module.
* `lib/core/l10n/arb/app_{en,so,ar}.arb`: 15 new keys.
* `pubspec.yaml`: shrouding illustrations folder.
* `test/helpers/test_app.dart`, `test/features/washing/*`: ported to the shared API. Key renames: `washing-draft-banner` → `module-draft-banner`, `continue-shrouding` → `continue-next-module`.
* `assets/illustrations/README.md`, `docs/WASHING_MODULE.md`: pointers to the shared engine.
