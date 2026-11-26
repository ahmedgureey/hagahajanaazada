# Security

## Threat model (short)

| Asset | Threat | Control |
|---|---|---|
| Religious content on devices | tampered or fake update | sha-256 checksum + Ed25519 signature checked on device before install. The private key never leaves the release manager |
| Religious content in Supabase | unauthorised edit, unreviewed publish | RLS (forced) on every table; status changes only through workflow functions; separate editor, scholar and admin roles; AI-generated revisions cannot be approved |
| Review notes | disclosure | readable only by scholars and admins |
| Users | tracking, data collection | no accounts, no analytics, no personal data, no device identifiers sent |
| App availability | backend down, blocked network | the guide works fully offline; sync failures never touch installed content |

## Keys and secrets

| Secret | Where it lives | In the app? | In git? |
|---|---|---|---|
| Supabase anon key | `.env` → `--dart-define` | yes (public by design, RLS-protected) | no (`.env` ignored) |
| Supabase service-role key | admin's secret store / CI secret | **never** | **never** |
| Content-signing private key | release manager's password manager | **never** | **never** |
| Content-signing public key | `--dart-define` | yes | no |
| Android upload keystore + passwords | `android/key.properties` + keystore file | no | no (`key.properties`, `*.jks`, `*.keystore` ignored) |

Audit (2026-11-26): a search of tracked files for `service_role`, JWT
prefixes and private-key headers found none. No `.env`, keystore or
`key.properties` is tracked.

## Row Level Security

See [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md) and
`supabase/migrations/20261126000003_rls_and_storage.sql`.

* `anon` can only `select` from `published_content_versions` and read the
  `content-releases` bucket.
* Writes to the working copy need the editor or admin role. Deletes need admin.
* `verification_status` changes are blocked unless they go through
  `submit_for_review`, `review_revision`, `publish_release` or `archive_content`.
* Released storage objects can only be written with the service role.

**Verification status:** policies are covered by
`supabase/tests/database/security_test.sql` (pgTAP). It checks:
- anon cannot read drafts, review notes or write anything
- editors cannot approve
- admins cannot approve without the scholar role
- status cannot be set directly
- AI-generated revisions cannot be approved

**These tests have NOT been run**: no Supabase project or local stack was
available.

## Network

* HTTPS only. `BackendConfig` rejects non-https URLs. Android sets
  `usesCleartextTraffic="false"`.
* Request timeouts and download size limits (20 MB); a download that stalls is aborted.
* "Connected" is never trusted: the backend is pinged before syncing.

## Android permissions

`INTERNET` only, for content updates. No location, camera, storage,
contacts or notification permissions.

## Dependencies

Direct runtime dependencies:
- `flutter_localizations`, `intl`
- `shared_preferences`, `flutter_svg`
- `drift`, `drift_flutter`, `sqlite3`
- `path_provider`, `http`, `crypto`, `cryptography`

`dart pub outdated` shows only minor updates. Dart has no built-in
vulnerability scanner, and no OSV scan was run in this environment.
Recommended before release: `osv-scanner --lockfile=pubspec.lock`.

## Reporting

Report security problems privately to the project owner (see the store
listing's developer contact), not in public issues.
