# Hagaha Janaasada — Multilingual foundation (Phase 3)

Somali (`so`, default, LTR) · Arabic (`ar`, RTL) · English (`en`, LTR). Fully offline. No backend, no account.

## 1. Architecture

```
lib/
├── main.dart                         Loads saved language, then runApp
├── app.dart                          HagahaApp: MaterialApp rebuilt on language change
├── core/
│   ├── l10n/
│   │   ├── arb/app_{en,so,ar}.arb    UI strings only (template: app_en.arb)
│   │   └── generated/                Output of `flutter gen-l10n` — do not edit
│   ├── localization/
│   │   ├── app_language.dart         Registry of supported languages (single source of truth)
│   │   ├── language_preference_store.dart  SharedPreferences storage (+ in-memory for tests)
│   │   ├── locale_controller.dart    LocaleController (ChangeNotifier) + LocaleScope
│   │   ├── fallback_localizations.dart     Material/Cupertino delegates for Somali
│   │   └── localization_config.dart  Delegates, supported locales, context.l10n
│   ├── theme/app_theme.dart          Design tokens, per-language theme and fonts
│   └── widgets/                      RTL-safe reusable components
│       ├── language_switcher.dart    .compact (SO·ع·EN) and .list variants
│       ├── sacred_text_block.dart    Arabic original (always RTL) + translation
│       ├── status_badges.dart        IslamicRulingIndicator, DraftNotice, label extensions
│       └── directional_icons.dart    Auto-mirroring icons, localized back button
└── features/
    ├── content/                      Religious content — separate from UI strings
    │   ├── domain/                   ContentItem, LocalizedText, enums, ContentLocalizer, policy
    │   ├── data/content_repository.dart  Asset loader + validating parser
    │   └── content_scope.dart
    ├── onboarding/language_selection_screen.dart   First launch
    ├── home/home_screen.dart         Rag / Dumar + language switcher
    ├── guide/guide_overview_screen.dart  5 sections (only Supplications wired)
    ├── supplications/supplications_screen.dart  Reference display of religious content
    └── settings/settings_screen.dart
assets/content/content.json           Bundled religious content (offline)
```

**Two separate systems, on purpose:**

| | UI translations | Religious content |
|---|---|---|
| Where | `lib/core/l10n/arb/*.arb` | `assets/content/content.json` |
| Tooling | `flutter gen-l10n` → `AppLocalizations` | `ContentParser` → `ContentItem` |
| Missing text | Build-time check (ARB test) | Runtime notice, never machine translation |
| Who edits | Developers / translators | Only after scholar approval |

## 2. Language flow

1. `main()` calls `LocaleController.load(SharedPreferencesLanguageStore())` **before** `runApp`, so the first frame is already in the saved language and direction.
2. No saved value → `hasChosenLanguage == false` → `LanguageSelectionScreen`. Tapping a language calls `preview()` (UI changes, nothing saved). **Get started** calls `setLanguage()` → saved → Home.
3. Home (`LanguageSwitcher.compact`) and Settings (`LanguageSwitcher.list`) call `setLanguage()`. `MaterialApp` rebuilds from a `ListenableBuilder`: strings, `Directionality`, theme and fonts update instantly. No restart.
4. Storage key: `settings.language.v1` (value `so` / `ar` / `en`). An unknown or unreadable value falls back to Somali and shows the language screen again.

**Somali and Flutter's built-in strings.** Flutter ships no Material/Cupertino translations for Somali. `FallbackMaterialLocalizationsDelegate` / `FallbackCupertinoLocalizationsDelegate` supply English built-ins (e.g. copy/paste menu) for `so`, so the app never crashes. All of the app's own text, including the back-button tooltip, comes from the Somali ARB.

## 3. RTL rules (enforced in code)

* Only directional `EdgeInsetsDirectional` / `start`/`end` alignment; no hard left/right.
* Directional icons come from `DirectionalIcons` (`matchTextDirection: true`), so they mirror automatically.
* Arabic UI uses Arabic-Indic digits for section numbers and a larger line height (1.6) to avoid diacritic clipping.
* `SacredTextBlock` wraps the Arabic original in `Directionality(rtl)`, with `textDirection: rtl`, `locale: ar`, line height 2.05, **no `maxLines`, no ellipsis**. The string is rendered exactly as stored.

## 4. Religious content model

`assets/content/content.json`, schema version 1. One object per item:

| JSON field | Model | Requirement |
|---|---|---|
| `id` | `ContentItem.id` | Unique content ID (Phase 1 IDs, e.g. `dua_06`) |
| `step` | `step` | Step number |
| `category` | `ContentCategory` | Category |
| `gender` | `ContentGender` (`male`/`female`/`both`) | Gender |
| `arabicOriginal` | `arabicOriginal` | Arabic original text (null for steps without sacred text) |
| `explanation.ar` / `.so` / `.en` | `explanation` | Arabic, Somali, English explanations |
| `translation.so` / `.en` | `translation` | Somali and English translations (an `ar` key is rejected) |
| `ruling` | `Ruling` | Islamic ruling classification |
| `references[].source` / `.detail` (`ar`/`so`/`en`) | `ReligiousReference` | Religious references; names and locators (narrator, chapter) per language. In Arabic, Latin-script text is never shown; each part is wrapped in Unicode isolates (FSI/PDI) so parentheses stay attached across scripts |
| `illustration` | `illustrationAsset` | Illustration asset path |
| `verification` | `VerificationStatus` (`draft`/`approved`/`needs_revision`) | Scholar verification status |
| `title.ar/.so/.en` | `title` | Display title (added for the UI) |

Every language is its own field, never one combined string. The parser:
* copies strings **byte-for-byte**. It never trims, normalises or touches diacritics;
* rejects an item that has an unknown enum value, a duplicate ID, a bad step or an Arabic "translation". Rejected items are skipped and reported in `ContentLibrary.errors`, never shown half-complete.

**Missing text.** `ContentLocalizer` returns `AvailableText`, `MissingText` or `NotApplicable` (Arabic UI, no translation needed). There is **no fallback to another language and no machine translation**. The UI shows `translationMissing` / `explanationMissing` instead.

**Approved-only in production.** `ContentVisibilityPolicy.fromEnvironment`:
* release builds: only `approved` items;
* debug/profile builds, or any build with `--dart-define=SHOW_DRAFT_CONTENT=true` (scholar review builds): `draft` items too;
* `needs_revision` items are never shown.

All bundled items are currently `draft`, so a normal release build shows "awaiting scholar approval" placeholders. That's intended.

## 5. Adding a language (e.g. Swahili `sw`)

1. Copy `app_en.arb` → `app_sw.arb`, set `"@@locale": "sw"`, translate every value.
2. Add `swahili(code: 'sw', nativeName: 'Kiswahili', direction: TextDirection.ltr)` to `AppLanguage` (and its `shortLabel`).
3. Add `"sw"` keys to `title`, `explanation` and `translation` in `content.json` (approved translations only).
4. If Flutter has no Material strings for it, add the code to the fallback delegates' `languageCodes`.
5. Run `flutter test`. The registry and ARB tests fail if any step is missing.

## 6. Fonts

Bundled in `assets/fonts/` and declared in `pubspec.yaml`, so they work offline on every platform.

| Family (`AppFonts`) | Files | Used for |
|---|---|---|
| `Amiri` (`AppFonts.sacred`) | `Amiri-Regular.ttf`, `Amiri-Bold.ttf` | Qur'an, hadith, duʿāʾ (`SacredTextBlock`) |
| `IBMPlexSansArabic` (`AppFonts.arabicUi`) | `-Regular`, `-SemiBold`, `-Bold` `.ttf` | All Arabic interface text |

* **Source:** github.com/google/fonts (`ofl/amiri`, `ofl/ibmplexsansarabic`), downloaded 2026-11-26.
* **Licence:** SIL Open Font License 1.1. The texts are `assets/fonts/OFL-Amiri.txt` and `OFL-IBMPlexSansArabic.txt`. They are bundled as assets and registered with `LicenseRegistry` in `main.dart`, so they appear on Flutter's licences page (`showLicensePage`), as the OFL requires.
* **Fallback rule:** Amiri also contains Latin letters, so it must **never** be in the UI fallback list. Otherwise Somali/English text turns serif (this happened on web before the fix). `AppFonts.uiFallback` is for interface text and `AppFonts.sacredFallback` for sacred text only. `fonts_test.dart` enforces this.
* Somali/English use the platform's default sans-serif. Where none is available (offline web), IBM Plex Sans Arabic's Latin glyphs are used.

## 7. Tests (`flutter test`, 81 tests)

| File | Covers |
|---|---|
| `test/core/localization/app_language_test.dart` | Registry ↔ generated locales ↔ ARB files; directions; Somali fallback delegates |
| `test/core/l10n/arb_consistency_test.dart` | Same keys, no empty values, matching placeholders in all ARBs; no Qur'anic text in ARBs |
| `test/core/localization/locale_controller_test.dart` | Default language, immediate switch, persistence, **restart**, preview-not-saved, invalid stored value, storage failures |
| `test/features/content/content_parser_test.dart` | Bundled content valid; unique IDs; all 3 languages present; **Arabic preserved byte-for-byte with tashkīl**; invalid items rejected; gender filtering; **loads from app bundle (offline)** |
| `test/features/content/content_localizer_test.dart` | Missing translation/explanation never falls back; Arabic = not applicable; production vs review policy |
| `test/widgets/sacred_text_block_test.dart` | **Mixed Arabic + Somali / English**; Arabic RTL in LTR UI; translation below; diacritics intact; no truncation; scaling; long text at 200 % on 320 px; missing notice; icon mirroring |
| `test/core/theme/fonts_test.dart` | Font families declared; every font file exists and is a real TTF/OTF; Amiri never a UI fallback; OFL licences bundled |
| `test/app/app_flow_test.dart` | First launch, preview vs save, **restart persistence**, Home/Settings switching, **RTL back-button position and navigation**, same route stack in all languages, gender-specific duʿāʾ, translation rules, **missing translation notice**, draft withholding, A+ scaling, **no overflow in all 3 languages at 200 % text on 320×568**, **offline with all network blocked** |

**Not covered automatically:** how the diacritics actually look. Test fonts do not draw Arabic glyphs. This was checked by eye in the web build (Amiri, full tashkīl, no clipping) and should also be checked on real Android/iOS devices. Golden tests can be added later.

## 8. Files created / modified in this phase

**Modified**
* `pubspec.yaml`: description; dependencies `flutter_localizations`, `intl`, `shared_preferences`; `generate: true`; `assets/content/`; `fonts:` (Amiri, IBM Plex Sans Arabic); OFL licence assets.
* `lib/main.dart`: replaced the Flutter counter template with the app bootstrap; registers the font licences.
* `README.md`: replaced the template README.

**Deleted**
* `test/widget_test.dart`: template counter test (the counter demo no longer exists).

**Created**
* `l10n.yaml`
* `lib/app.dart`
* `lib/core/l10n/arb/app_en.arb`, `app_so.arb`, `app_ar.arb`
* `lib/core/l10n/generated/*` (generated)
* `lib/core/localization/app_language.dart`, `language_preference_store.dart`, `locale_controller.dart`, `fallback_localizations.dart`, `localization_config.dart`
* `lib/core/theme/app_theme.dart`
* `lib/core/widgets/language_switcher.dart`, `sacred_text_block.dart`, `status_badges.dart`, `directional_icons.dart`
* `lib/features/content/content_scope.dart`, `domain/content_enums.dart`, `domain/content_item.dart`, `domain/content_localizer.dart`, `data/content_repository.dart`
* `lib/features/onboarding/language_selection_screen.dart`
* `lib/features/home/home_screen.dart`
* `lib/features/guide/guide_overview_screen.dart`
* `lib/features/supplications/supplications_screen.dart`
* `lib/features/settings/settings_screen.dart`
* `assets/content/content.json`
* `assets/fonts/`: 5 font files + `OFL-Amiri.txt`, `OFL-IBMPlexSansArabic.txt`
* `test/helpers/test_app.dart` and the 8 test files listed above
* `docs/LOCALIZATION.md` (this file)
* `../.claude/launch.json`: added `flutter-web-review` (port 8081, shows drafts)
