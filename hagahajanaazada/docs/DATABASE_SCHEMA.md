# Database schema

Remote (Supabase PostgreSQL) and local (Drift / SQLite) schemas.

## Remote database (PostgreSQL)

Migrations in `supabase/migrations/`:

| File | Contents |
|---|---|
| `…0001_content_schema.sql` | enums, tables, constraints, indexes, polymorphic-integrity triggers |
| `…0002_lifecycle.sql` | revision tracking, approval invalidation, review/publish/withdraw functions, public view |
| `…0003_rls_and_storage.sql` | RLS on every table, storage buckets and policies |

Changes from the brief's draft schema, and why:

* IDs of content rows are stable **text slugs** (`ws_wudu`) instead of serial
  numbers, matching the app's IDs. User progress is keyed on them, so it
  survives updates.
* `guide_steps.arabic_text`: the original Arabic of a step lives on the step,
  never in a translation row. Translations carry `translation` (its meaning),
  and a check forbids a `translation` for `ar`.
* `revision` and `verification_status` on every religious table, plus the
  append-only `content_revisions` table holding each revision's snapshot.
* `scholar_reviews` references an exact `(content_id, content_type, revision)`
  through a foreign key to `content_revisions`.
* `content_versions` gained `package_path`, `signature`, `schema_version` and
  `min_app_version`. `content_version_assets` lists the media each release
  uses (for safe cleanup and rollback).
* Added `staff_roles` (admin / editor / scholar) and `equipment_items`
  (checklists).
* `content_references` and `content_media` are polymorphic. A trigger checks
  that the referenced row exists (errcode 23503).

### Entity relationship diagram

```mermaid
erDiagram
  guide_categories ||--o{ guide_steps : contains
  guide_categories ||--o{ supplications : contains
  guide_steps ||--o{ step_translations : "so/ar/en"
  supplications ||--o{ supplication_translations : "so/ar/en"
  guide_steps ||--o{ content_references : cites
  supplications ||--o{ content_references : cites
  religious_references ||--o{ content_references : "is cited by"
  guide_steps ||--o{ content_media : illustrated
  media_assets ||--o{ content_media : "used by"
  content_revisions ||--o{ scholar_reviews : "reviewed as"
  content_versions ||--o{ content_version_assets : ships
  media_assets ||--o{ content_version_assets : "shipped in"
  auth_users ||--o{ staff_roles : has
  auth_users ||--o{ scholar_reviews : writes
```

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

