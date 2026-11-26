# Final QA report — 2026-11-26

**Verdict: NOT production-ready.** The blockers are listed below. No
completion percentage or readiness score is given.

Environment: Windows 11 development PC, Flutter 3.47.7, Android SDK 36.
**Not available:** Android phone or emulator, macOS/Xcode, Supabase project,
Play Console account, a scholar's approval.

## Issues

### Fixed during the audit

| # | Priority | Issue | Fix |
|---|---|---|---|
| 1 | Critical | The release Android manifest had no `INTERNET` permission, so content updates could never work in release builds | added; verified with `aapt2` |
| 2 | High | Settings crashed in Somali: `intl` has no `so` date data | locale-safe numeric date; covered by a test |
| 3 | High | `applicationId` was `com.example…` (Play rejects it) | `com.hagahajanaasada.app` (owner to confirm) |
| 4 | Medium | `setState` with an async closure in the update section (assertion) | fixed; covered by a test |
| 5 | Medium | Release build was signed with the debug key and had no keystore path | `key.properties` signing config (keystore is the owner's action) |
| 6 | Medium | Default Flutter icon, label "hagahajanaazada", blank native splash, web manifest "A new Flutter project" | original adaptive icon, labels, splash and web manifest |
| 7 | Low | Unused `cupertino_icons` dependency | removed |
| 8 | Low | Windows builds: Kotlin cache fails across drives; Gradle loopback error; unsigned `sqlite3.dll` blocked by Application Control | `kotlin.incremental=false`; workarounds documented; Windows tests use the OS `winsqlite3.dll` |

### Remaining

| # | Priority | Issue | Needs |
|---|---|---|---|
| R1 | **Critical (release blocker)** | All 104 religious items and materials are **draft**; no module is productionReady; no approval records | qualified Shafiʿi scholar |
| R2 | **Critical** | Supabase migrations, RLS and pgTAP security tests never applied or run | Supabase project; `supabase db push` / `supabase test db` |
| R3 | **High** | No test on a physical Android device (install, offline modes, TalkBack, 200% font, performance) | low-end + mid-range phones |
| R4 | High | No upload keystore or content-signing keys; the AAB is debug-signed | project owner |
| R5 | High | Privacy policy not hosted; developer contact missing | project owner |
| R6 | Medium | `build_release_payload()` → package document conversion script not written (documented manual step) | developer, once Supabase exists |
| R7 | Medium | Store screenshots not taken (must come from the release build on a phone) | device |
| R8 | Medium | iOS not built | macOS + Xcode + Apple account (only if iOS is in scope) |
| R9 | Low | No dependency vulnerability scan | `osv-scanner` |
| R10 | Low | Web preview has no local DB or sync (by design, development only) | — |

## Religious content QA

* Arabic in prayer and supplications is checked letter for letter against the
  Phase 1 source by tests. Masculine and feminine variants differ where
  expected (`dua_03/08/09/13`, takbīr 3 and 4).
* Items flagged for the scholar (nothing edited) are in
  [SCHOLAR_REVIEW.md](SCHOLAR_REVIEW.md).
* Production safeguards in place:
  - release builds hide drafts
  - remote packages need every item approved and every module productionReady
  - Supabase blocks approval of AI-generated revisions and invalidates approval on any edit

## Test results

See [TESTING.md](TESTING.md) for the full table.

* Passed:
  - `flutter analyze`
  - `flutter test` (238/238)
  - Android release AAB and split-APK builds
  - APK manifest check
* Not run: integration test on a device, Supabase security tests, real network calls,
  device offline modes, TalkBack, device performance, OSV scan.
* Blocked: iOS build.

## Performance (measured)

* APK: arm64 20.8 MB, armeabi-v7a 18.4 MB. AAB: 57.2 MB.
* Baseline import: 195 ms cold, measured on the PC.
* No measurements on a phone.

## Store readiness

Listing texts (so/ar/en), data-safety answers, content-rating answers,
icon and feature graphic are prepared in
[store/PLAY_STORE_LISTING.md](store/PLAY_STORE_LISTING.md) and `store/`.
**Do not submit** until [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) is
complete and the project owner approves.
