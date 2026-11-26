# Architecture

Offline-first Flutter app with a Supabase content backend. See also [DATABASE_SCHEMA.md](DATABASE_SCHEMA.md), [SECURITY.md](SECURITY.md) and [REFINEMENT.md](REFINEMENT.md) (UI navigation).

## System architecture

```
                ┌──────────────────────── Flutter app ────────────────────────┐
  UI (Quick Reference / Step-by-Step / Library / Settings)                    │
        │ reads only                                                          │
        ▼                                                                     │
  GuideRepository ×3   SupplicationRepository        ContentSyncScope (Settings)
        │                     │                               │               │
        └──────────┬──────────┘                               ▼               │
                   ▼                                 ContentSyncService       │
             LocalDataSource ◄── installAndActivate ──┤  NetworkService       │
                   │                                  │  ContentIntegrityValidator
          SQLite (Drift)  ◄── ContentVersionManager   │  MediaDownloadService ─► app storage /media
                   ▲            (baseline import,     │  RemoteDataSource ──────┐
                   │             rollback, recovery)  │                         │
        BaselinePackage (assets/content/*.json + baseline_manifest.json)        │
                └────────────────────────────────────────────────────────────────┘
                                                                                │ HTTPS, anon key, read-only
                ┌──────────────────────────── Supabase ───────────────────────▼──┐
                │ PostgREST: published_content_versions (view)                   │
                │ Storage:   content-releases (public, immutable, versioned)     │
                │ Postgres:  working copy + revisions + reviews (staff only, RLS)│
                └────────────────────────────────────────────────────────────────┘
```

* The **local database is the source of truth for what the app shows**.
  Supabase is the authoritative source of **published releases** only.
* The UI never talks to Supabase. Both reading modes use the same repositories.
* No login or registration in the public app. No personal data is sent; the
  only requests are "list published releases" and "download file X".
* Web preview: there is no SQLite on the web build, so it runs on the bundled
  assets (`AssetContentRepository`) without sync. Mobile builds use the full
  stack.

Code: `lib/core/database/`, `lib/features/content_sync/`.

## Local database (Drift / SQLite)

`lib/core/database/app_database.dart`, schema version 1.

| Table | Purpose |
|---|---|
| `content_versions` | installed versions: `staged`, `active` or `previous`; source; checksum; signature |
| `content_modules` | per module: `productionReady` |
| `guide_categories` | categories and their order |
| `content_items` | steps, topics, supplications (language-neutral fields, original Arabic) |
| `item_translations` | Somali, Arabic and English text, one row per language; check: no `translation` for `ar` |
| `item_references` | religious references (per-language JSON) |
| `equipment_items` | checklist materials |
| `media_assets` | illustration metadata and local path |
| `guide_progress_entries` | learning progress (module, gender, step id) |
| `checklist_entries` | ticked materials |
| `sync_log_entries` | last 50 sync results |
| `key_values` | small flags (for example "progress migrated") |

* Content rows are scoped by version and cascade-deleted with it.
* **Migrations:**
  * `AppDatabase.migration.onUpgrade` gets one step per schema bump.
  * Progress saved by older app versions in SharedPreferences is copied once into SQLite (`DriftGuideStore.migrateFrom`). Newer values are never overwritten.

## First launch and offline behaviour

1. Splash. Open the database, discard any `staged` leftovers from an interrupted install.
2. If no version is active, or the bundled baseline is newer:
   * verify every bundled file against `baseline_manifest.json` (sha-256)
   * validate the package
   * install it in one transaction
3. Show Home. The network is never needed.
4. Three seconds later, check for updates in the background, only if a backend is configured.

* Language switching, both reading modes and progress all work offline.
* If verified content does not exist yet, the draft baseline is used only in development builds. In release builds drafts are hidden (`SHOW_DRAFT_CONTENT=false`), and the release gate blocks publishing.

## Synchronisation workflow

`ContentSyncService`:

1. **Reachability.** `NetworkService` pings the backend with a timeout. Being connected is not treated as proof that the backend works.
2. **Compare.** Read the published releases and compare with the active version. If the active version was withdrawn, the newest still-published release is chosen.
3. **Download** to memory. Size limit 20 MB. Stalls abort after the timeout; slow but steady connections are fine.
4. **Verify the release:**
   * sha-256 checksum
   * Ed25519 signature over `hagaha-content:v<N>:<checksum>`
   * schema: the existing parsers, with zero invalid items allowed
   * version match
   * approval: release builds require every item and asset `approved` and every module `productionReady`
   * completeness: titles and explanations in so/ar/en; Somali and English translations of every Arabic text; every illustration listed with a checksum
5. **Media.** Missing files are downloaded and verified.
6. **Activate.** One transaction inserts the new version, makes the old active `previous` and deletes the older one. A crash rolls the transaction back.
7. **Record** the result in `sync_log_entries`, then clean up unused files.

* Retries: `maxAttempts` (3), exponential backoff starting at 2 s, for transient errors only.
* Any failure keeps the current content.
* Open screens keep what they loaded. The next guide opened uses the new version.

## Settings

The **Content updates** block shows:
* offline availability
* the installed version and its source
* the last successful check
* "Check for updates", and "Download update" when one is available
* a progress bar while downloading
* success or failure

Every message exists in Somali, Arabic and English. The guide stays usable
during a download. Builds without a backend say "not set up".

