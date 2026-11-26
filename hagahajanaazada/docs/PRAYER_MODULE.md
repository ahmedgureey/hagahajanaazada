# Ṣalāt al-Janāzah — Prayer & Supplications Module (Phase 6)

> **Note:** the screen layout described below was replaced in the refinement phase by the single hybrid `GuideModuleScreen`. See [REFINEMENT.md](REFINEMENT.md). Content, rules and data files are unchanged.

> **Status: NOT production-ready.** Every recitation, supplication,
> translation, ruling and diagram is a Phase 1 draft awaiting approval by a
> qualified Shafiʿi scholar. `prayer.json` has `"productionReady": false` and
> all items (prayer and library) are `"verification": "draft"`. Release builds
> withhold them. Review builds (`--dart-define=SHOW_DRAFT_CONTENT=true`) and
> debug builds show them with a "DRAFT" banner. Copied text is marked as a draft.

## 1. What the user gets

Entry points:
* **Shrouding completion → "Continue to the Janazah prayer"** (same gender)
* **Home → Rag/Dumar → "Janazah prayer"** (guide tile 4)
* **Home → "Supplications"** (library, new card)

| Screen | Contents |
|---|---|
| Prayer overview | Draft banner; **About the Janazah prayer** (5 topics); **Positions and rows** (4 topics with diagrams); **The four takbīrs** guide card with Start / Resume at step N / Review again / Restart |
| About the prayer | Purpose, ruling & virtue (FK); conditions; **seven pillars and the Sunnahs**; preparing before the prayer; joining late |
| Positions and rows | Imam at the **head of a man** / **middle of a woman** (diagram per gender); facing the qiblah (diagram); rows — three or more, women behind men (diagram); several bodies at once |
| Takbīr 1–4 | Notice: "Educational guidance — you do not need to use your phone during the prayer itself"; takbīr number + progress; illustration; title; ruling (each takbīr is a pillar); **Arabic recitation above the translation**; translation in the app language (none in the Arabic UI); instructions saying which parts are pillars and which are Sunnah; precautions; references; copy; A−/A+; Previous/Next |
| Completion | "You have learned the four takbīrs", **Return to Home** |
| Supplication library | Rag/Dumar switch, which opens on the **gender chosen last**; A−/A+; one card per supplication: title, ruling, Arabic (RTL, tashkīl), translation, explanation, reference, status, **Copy** |

### The four takbīrs (masculine/feminine chosen automatically)

| # | Recitation (copied from Phase 1) | Man | Woman |
|---|---|---|---|
| 1 | اللَّهُ أَكْبَرُ · taʿawwudh · al-Fātiḥah | `pt_takbir1` | same |
| 2 | اللَّهُ أَكْبَرُ · al-Ṣalāh al-Ibrāhīmiyyah | `pt_takbir2` | same |
| 3 | اللَّهُ أَكْبَرُ · duʿāʾ of ʿAwf ibn Mālik | `pt_takbir3_m` (= library `dua_06`) | `pt_takbir3_f` (= `dua_07`) |
| 4 | اللَّهُ أَكْبَرُ · «لَا تَحْرِمْنَا أَجْرَهُ / أَجْرَهَا…» · السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ | `pt_takbir4_m` | `pt_takbir4_f` |

### Supplication library (19 content items, 15 supplications)

| ID | Occasion | Gender |
|---|---|---|
| dua_01 | Prompting the dying (talqīn) | both |
| dua_02 | On hearing of a death (istirjāʿ) | both |
| dua_03_m / dua_03_f | After closing the eyes (Abū Salamah) | ♂ / ♀ |
| dua_04 | Condolence — Prophetic wording | both |
| dua_05 | Condolence — jurists' wording | both |
| dua_06 / dua_07 | Third takbīr (ʿAwf ibn Mālik) | ♂ / ♀ |
| dua_08_m / dua_08_f | General funeral-prayer supplication (Abū Hurayrah) | ♂ / ♀ |
| dua_09_m / dua_09_f | For a deceased child | boy / girl |
| dua_11 | Placing the body in the grave | both |
| dua_13_m / dua_13_f | After burial: asking for steadfastness | ♂ / ♀ |
| dua_14 | Visiting the graves | both |
| dua_15 | Qur'an 59:10 | both |

Left out on purpose:
* `dua_12` (reciting 20:55 with the handfuls of soil): its hadith is weak, rev_18.
* Talqīn after burial: rev_19.
* al-Shāfiʿī's long duʿāʾ ("hādhā ʿabduka…"): not reproduced in Phase 1, rev_14.

## 2. How the Arabic is kept exact

* **Never retyped.** `prayer.json` and the new library entries were produced by a build script that **copies** the Arabic lines from `content/07_janazah_prayer.md` and `content/08_supplications.md` (or from `content.json` for dua_06/dua_07). The script lived in the session scratchpad and isn't part of the app.
* **Tests enforce it:**
  * every recitation line of takbīr 1, 2 and 4, and every library supplication, appears **letter-for-letter** in the Phase 1 documents;
  * the third-takbīr texts are **identical** to library `dua_06` / `dua_07`;
  * male texts contain «اغْفِرْ لَهُ / أَجْرَهُ» and never the feminine forms, and the reverse for female;
  * every sacred text carries tashkīl.
* **Two documented exceptions:**
  * `dua_07` omits one bracketed phrase pending rev_17, as in Phase 3.
  * `dua_08_f` applies the feminine suffixes exactly as the Phase 1 note specifies («أَجْرَهَا … بَعْدَهَا»). A test checks it differs from `dua_08_m` **only** in those two words, and the item is flagged for confirmation.
* The app never generates or alters Arabic at runtime. `SacredTextBlock` renders the stored string unchanged.

## 3. Architecture

Same engine as washing and shrouding (`lib/features/guide_module/`), extended:

| Change | Where |
|---|---|
| `GuideModuleKind.prayer` + optional `arrangementCategory`; `GuideModuleContent.arrangementFor()` | `guide_module/domain/guide_module_content.dart` |
| Categories `prayer_preparation`, `prayer_arrangement` | `content/domain/content_enums.dart` |
| `GuideModuleUi`: `arrangementTitle`, `stepNotice`, `showTextSizeControls`, `returnHomeOnComplete` | `guide_module/presentation/guide_module_ui.dart` |
| Overview hides the materials card when a module has none; shows the arrangement card | `module_overview_screen.dart` |
| Steps with an Arabic recitation render it via `ArabicSupplicationCard` | `widgets/guide_widgets.dart` (`GuideItemBody`) |
| **Reusable supplication component** `ArabicSupplicationCard` + `SupplicationText.forCopy` | `features/supplications/arabic_supplication_card.dart` |
| Library with gender switch + persisted text size | `features/supplications/supplications_screen.dart` |
| **User preferences** (reading scale, last gender) — `UserPreferencesController` / `UserPreferencesScope`, SharedPreferences keys `reading.scale.v1`, `guide.lastGender.v1` | `core/preferences/user_preferences.dart` |
| Module config | `features/prayer/prayer_module.dart` (`prayerModuleUi`, `PrayerOverviewScreen`) |
| Shrouding → prayer handoff (same gender); guide tile 4; Home library card | `shrouding_module.dart`, `guide_overview_screen.dart`, `home_screen.dart` |

* **Gender persistence:** choosing Rag/Dumar on Home, or opening any module, saves the gender. The library opens on it, and each module receives the gender explicitly through the handoff.
* **Progress:** `prayer.progress.v1.<gender>`, separate per gender and from the other modules.

### Diagrams (6, draft): `assets/illustrations/prayer/`

| File | Shows |
|---|---|
| `position_male.svg` / `position_female.svg` | Top-down view: qiblah arrow, deceased crosswise, imam (filled) at head / middle, three rows |
| `qiblah.svg` | Everyone faces the qiblah, deceased in between |
| `rows.svg` | Rows behind the imam; women's row behind the men's |
| `takbir.svg` | Two raised hands (hands only) |
| `tasleem.svg` | Turning right (1) then left (2), abstract head outline |

**rev_28 (new):** Phase 1 doesn't say which side the deceased's head points. The position diagrams show one side for illustration only, and each item carries that precaution. Added to `content/10_scholar_review_register.md`.

## 4. Tests

**34 new tests; 200 in total, all passing.** `flutter analyze` reports no issues.

| File | Covers |
|---|---|
| `test/features/prayer/prayer_content_test.dart` | Valid, drafts, no materials; **exactly 4 takbīrs in order, each starting «اللَّهُ أَكْبَرُ», each a pillar**; about/arrangement per gender; **masculine/feminine pronouns**; **takbīr 3 = library dua_06/07**; **recitations letter-for-letter from Phase 1**; tashkīl + so/en translations; 3 languages, sources, diagrams exist; production withholds; broken step rejected; **library: ID, Arabic, so, en, reference, status for every supplication; male/female pairs; letter-for-letter from Phase 1** |
| `test/features/prayer/prayer_flow_test.dart` | Overview sections, no materials card; positions differ by gender; **takbīr sequence, counter, Arabic above translation, educational notice**; **gender-specific 3rd/4th takbīr + salām**; Somali translation, none in the Arabic UI, **RTL**; completion → **Home**; resume after restart, restart; **font size grows and persists**; **copy → clipboard has Arabic + translation + reference + draft mark, "Copied" shown**; **library from Home opens on last gender, toggle switches forms**; library card parts; missing translation notice; production withholds; responsive 320×568 & 430×932 at 200 % in 3 languages; offline |
| Updated | `shrouding_flow_test.dart`: shrouding completion → prayer, same gender (both genders) |

## 5. Open items

* **Scholar approval** of all texts, translations and diagrams. Relevant review items:
  * rev_02: Qur'anic text from a verified mushaf (al-Fātiḥah, 59:10)
  * rev_13: al-Fātiḥah after a later takbīr
  * rev_14: al-Shāfiʿī's long duʿāʾ
  * rev_16: ending of ʿAwf's duʿāʾ
  * rev_17: "a spouse better than her spouse"
  * rev_28 (new): which side the head points
  * the 🟡 notes in items (e.g. «واغفر لنا وله», dua_08_f and the other feminine adaptations, hadith grades)
* **Native Somali review** of the new translations, especially the feminine forms written for dua_03_f, dua_08_f, dua_09_f and dua_13_f.
* **Real devices:** checked in the web build only.

## 6. Files

**Created**
* `assets/content/prayer.json`, `assets/illustrations/prayer/*.svg` (6)
* `lib/features/prayer/prayer_module.dart`, `lib/features/supplications/supplication_view.dart`
* `lib/core/preferences/user_preferences.dart`
* `test/features/prayer/prayer_content_test.dart`, `prayer_flow_test.dart`
* `docs/PRAYER_MODULE.md`

**Modified**
* `assets/content/content.json`: 13 new library supplications; library re-ordered by occasion.
* `lib/features/supplications/supplications_screen.dart`: rewritten as the library (gender switch, persisted size, copy). Old test keys are kept.
* `lib/features/guide_module/…`: see §3. `ModuleAvailability.prayer = true`.
* `lib/features/content/domain/content_enums.dart`, `lib/features/home/home_screen.dart`, `lib/features/guide/guide_overview_screen.dart`, `lib/features/shrouding/shrouding_module.dart`, `lib/app.dart`, `lib/main.dart`
* `lib/core/l10n/arb/app_{en,so,ar}.arb`: 13 new keys.
* `pubspec.yaml`: prayer diagrams folder.
* `test/helpers/test_app.dart`: prayer repository, user preferences store.
