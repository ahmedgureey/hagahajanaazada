# Changelog

All religious content remains **draft** pending scholarly approval.

## [Unreleased] — 1.0.0+1

### Design v2 (UI/UX refresh)
- New palette: deep green #145C48, emerald #23866D, soft gold accent (#6E5223 for
  gold text), warm off-white background. Green app bars with white titles.
- Home: green header, welcome card, four illustrated module cards and a
  bottom bar (Home · Supplications · Settings). The separate gender guide
  screen was removed.
- Gender (Rag | Dumar) is now chosen inside each module and reloads the
  guide for that gender. The last choice is remembered.
- Module banner illustrations; open accordion sections get a green header;
  step numbers in gold.
- Green splash with the brand mark.
- Original vector art in `lib/core/widgets/module_art.dart`.

### Phase 8 — final audit and release preparation
- Fixed: the release Android manifest lacked the `INTERNET` permission, so
  content updates could never work in release builds.
- Fixed: Settings crashed in Somali (`intl` has no Somali date data); dates
  now fall back to a numeric format.
- Fixed: `setState` was called with an async closure in the update section.
- Android: final application ID `com.hagahajanaasada.app` (owner to confirm),
  app label "Hagaha Janaasada", release signing through `key.properties`,
  cleartext traffic disabled, original adaptive icon, native splash with the icon.
- Store assets: 512 px icon and 1024×500 feature graphic, drawn
  from original vector code (`tool/branding/`).
- Docs: architecture, database schema, security, content management, scholar
  review, testing, deployment, privacy policy, release checklist and Play listing.
- Integration test for the full offline flow (`integration_test/`).
- Removed the unused `cupertino_icons` dependency.

### Phase 7 — offline-first architecture
- Local SQLite database (Drift) as the source of truth: versioned content,
  progress, checklists and the sync log.
- Bundled baseline verified by sha-256 manifest and imported on first launch
  without network.
- Content sync engine:
  - backend reachability check, version compare, retry with backoff
  - checksum and Ed25519 signature verification
  - approval and completeness validation
  - content-addressed media, single-transaction activation
  - rollback, crash recovery, cleanup
- Supabase:
  - normalised schema with revisions and the review → approval → publication lifecycle
  - AI-generated revisions cannot be approved
  - RLS and storage policies
  - pgTAP security tests (written, not yet run)
- Settings: content updates section in three languages.
- Progress migrated from SharedPreferences into SQLite.

### Phase 6.1 — navigation refinement
- Four directly accessible modules; hybrid Quick Reference / Step-by-Step.
- Collapsible long supplications.

### Phases 1–6
- Shafiʿi content research (so/ar/en), design system, localisation.
- Washing, shrouding, Janazah prayer and supplication library modules.
