# Release checklist

Every box must be ticked before a **production** release. Internal testing
builds may be made earlier, clearly labelled as draft.

## Release blockers

- [ ] **Religious content approved** by a qualified Shafiʿi scholar: every item
      and material `approved`, every module `productionReady: true`, and the
      approval recorded in the scholar register with name, date and content checksum
- [ ] `baseline_manifest.json` regenerated after approval (`dart run tool/build_baseline_manifest.dart --version N`)
- [ ] Release build made with `SHOW_DRAFT_CONTENT=false` (the default in release builds)
- [ ] `flutter analyze`: no issues
- [ ] `flutter test`: all pass
- [ ] Integration test run on a real Android phone (`flutter test integration_test -d <device>`)
- [ ] Supabase migrations applied, and `supabase test db` (RLS / security) passes
- [ ] Signing keys created; the private key is stored outside the repo
- [ ] An end-to-end test release published, synced to a phone and withdrawn (rollback)
- [ ] Signed AAB built with the upload key; installed and tested from Internal testing
- [ ] Manual checks on at least one low-end and one mid-range Android phone:
  - [ ] first launch offline
  - [ ] all three languages
  - [ ] both genders
  - [ ] all four modules
  - [ ] both reading modes
  - [ ] 200% system font
  - [ ] TalkBack
- [ ] Startup time and APK/AAB size measured on the release build and recorded in TESTING.md
- [ ] Privacy policy hosted at a public URL; Data safety form filled in as in the listing doc
- [ ] Store screenshots taken from the release build on a real phone
- [ ] Application ID confirmed by the owner
- [ ] **Project owner approves publication**

## Current state (2026-11-26)

| Item | State |
|---|---|
| Content approval | ❌ all draft |
| analyze / unit and widget tests | ✅ |
| integration test on a device | ❌ no device or emulator available |
| Supabase deployed and tested | ❌ no project connected |
| Signing keys / upload keystore | ❌ owner action |
| AAB build | see TESTING.md |
| Physical-device testing | ❌ not run |
| Privacy policy URL | ❌ owner action |
| Owner approval | ❌ |
