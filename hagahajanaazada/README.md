# Hagaha Janaasada — Islamic Funeral Guide

Offline Flutter app giving step-by-step Islamic funeral guidance (Shafiʿi school) in Somali, Arabic and English.

* Religious content source: `../content/` (Phase 1 research, awaiting scholar approval)
* Multilingual architecture, content model and tests: [docs/LOCALIZATION.md](docs/LOCALIZATION.md)
* Washing module (ghusl al-mayyit): [docs/WASHING_MODULE.md](docs/WASHING_MODULE.md) — draft, not production-ready

```
flutter pub get
flutter test
flutter run                                    # debug: shows draft content
flutter run --dart-define=SHOW_DRAFT_CONTENT=true --release   # scholar review build
```
