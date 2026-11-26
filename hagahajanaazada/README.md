# Hagaha Janaasada — Islamic Funeral Guide

Offline-first Flutter app with step-by-step guidance on the Islamic funeral
rites (Shafiʿi school) in Somali, Arabic and English: washing, shrouding,
the Janazah prayer and supplications. No login, no ads, no personal data.

> **Not production-ready.** All religious content is draft and must be
> approved by a qualified Shafiʿi scholar. See
> [docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md).

## Quick start

```
flutter pub get
dart run build_runner build          # Drift database code (after schema changes)
flutter test
flutter run                          # debug build: shows draft content
```

Online content updates are optional. Copy `.env.example` to `.env`, fill in
the public Supabase values and run with `--dart-define-from-file=.env`.
Without them the app runs entirely on the bundled content.

## Documentation

| Topic | File |
|---|---|
| Architecture (offline-first, sync, local DB) | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) |
| Database schemas (Supabase + SQLite), ERD | [docs/DATABASE_SCHEMA.md](docs/DATABASE_SCHEMA.md) |
| Security, keys, RLS | [docs/SECURITY.md](docs/SECURITY.md) |
| Content publication and rollback | [docs/CONTENT_MANAGEMENT.md](docs/CONTENT_MANAGEMENT.md) |
| Scholar review and approval status | [docs/SCHOLAR_REVIEW.md](docs/SCHOLAR_REVIEW.md) |
| Testing and results | [docs/TESTING.md](docs/TESTING.md) |
| Build, signing and store deployment | [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) |
| Release checklist | [docs/RELEASE_CHECKLIST.md](docs/RELEASE_CHECKLIST.md) |
| Privacy policy | [docs/PRIVACY_POLICY.md](docs/PRIVACY_POLICY.md) |
| Play Store listing and data safety | [docs/store/PLAY_STORE_LISTING.md](docs/store/PLAY_STORE_LISTING.md) |
| Localisation and content model | [docs/LOCALIZATION.md](docs/LOCALIZATION.md) |
| Navigation (Quick Reference / Step by Step) | [docs/REFINEMENT.md](docs/REFINEMENT.md) |
| Modules | [washing](docs/WASHING_MODULE.md) · [shrouding](docs/SHROUDING_MODULE.md) · [prayer and supplications](docs/PRAYER_MODULE.md) |
| Changes | [CHANGELOG.md](CHANGELOG.md) |

Religious content research: `../content/` (Phase 1).

## Licences

* App fonts: Amiri and IBM Plex Sans Arabic, SIL Open Font License 1.1
  (`assets/fonts/OFL-*.txt`). They are shown on the in-app licences page
  together with every Dart and Flutter package licence (Flutter `LicenseRegistry`).
* Illustrations and icon: original to this project.
* Religious texts: Qur'an, hadith and supplications from classical sources,
  cited per item.
