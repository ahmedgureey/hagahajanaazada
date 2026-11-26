# Testing

## Commands

```
flutter analyze
flutter test                                   # unit + widget + local DB/sync tests
flutter test integration_test -d <device-id>   # real device / emulator
supabase test db                               # RLS and workflow tests (pgTAP)
dart run tool/build_baseline_manifest.dart     # after editing bundled content
flutter test tool/branding/generate_branding_test.dart   # regenerates icons
```

On Windows hosts, `flutter test` loads SQLite from the OS (`winsqlite3.dll`,
configured in `pubspec.yaml` hooks). Android and iOS bundle their own SQLite.

## Results — final audit, 2026-11-26

Environment: Windows 11 development PC, Flutter 3.47.7. **No Android phone,
emulator, Mac or Supabase project was available.**

| Area | How | Result |
|---|---|---|
| Static analysis | `flutter analyze` | **Passed** (no issues) |
| Unit, widget and localisation tests | `flutter test`: **238 tests** | **Passed** (238/238) |
| Navigation: splash, welcome, home, gender, 4 modules, both modes, accordion, jump, prev/next | widget tests (`hybrid_navigation_test`, module flow tests) | **Passed** |
| Checklists, progress, resume, restart | widget tests | **Passed** |
| 3 languages, RTL, persistence, missing translations, Arabic unchanged | widget and unit tests | **Passed** |
| Responsive 320×568 to 430×932 at 200% text | widget tests | **Passed** |
| Local DB: init, baseline import, identical content, migration from SharedPreferences, schema version | `content_sync_test` on real SQLite | **Passed** |
| Sync: update detection, success, retry/backoff, interrupted download, tampered checksum, wrong or missing signature, invalid structure, missing translation, unapproved content, corrupted media, new media, low storage | `content_sync_test` with a fake backend | **Passed** |
| Rollback (withdrawal and local), crash recovery, media cleanup, progress across updates | `content_sync_test` | **Passed** |
| Full app on SQLite with the backend unreachable; Settings update flow in Somali | `offline_app_test` | **Passed** |
| Integration test on device | `integration_test/app_test.dart` | **Not run**: no device or emulator |
| Supabase RLS / permissions (anon, editor, scholar, admin) | `supabase/tests/database/security_test.sql` | **Not run**: no Supabase project |
| Real PostgREST / Storage calls | — | **Not run** |
| Android release build | `flutter build appbundle --release`; `flutter build apk --release --split-per-abi` | **Passed** (debug-key signed; no upload key yet) |
| Release APK manifest check | `aapt2 dump badging` | **Passed**: `com.hagahajanaasada.app`, minSdk 24, targetSdk 36, permission `INTERNET` only, label "Hagaha Janaasada" |
| Release build installed on a phone | — | **Not run**: no device |
| iOS build | — | **Blocked**: no macOS / Xcode |
| Airplane mode / Wi-Fi off / weak network on a device | — | **Not run** on a device. Simulated in tests: backend unreachable, retries, stalls |
| TalkBack / screen reader | — | **Not run** on a device. Widgets have semantic labels and tooltips |
| Dependency vulnerability scan | — | **Not run** (no OSV scanner installed) |

## Measurements (real, but NOT on a phone)

| Metric | Value | Where measured |
|---|---|---|
| Release APK size, arm64-v8a | 20.8 MB | `flutter build apk --split-per-abi` |
| Release APK size, armeabi-v7a | 18.4 MB | same |
| Release AAB | 57.2 MB (all ABIs and symbols; Play delivers per-device APKs) | `flutter build appbundle` |
| Material icon font after tree-shaking | 10 KB (from 1.6 MB) | build log |
| First-launch baseline verify + import into SQLite | 195 ms cold, 31–37 ms warm | development PC, `flutter test` VM |
| Read all content from SQLite | 8–26 ms | development PC |

Startup time, frame times, memory and storage on low-end and mid-range
Android phones were **not measured** (no device). They must be recorded
from the release build before release (see RELEASE_CHECKLIST).
