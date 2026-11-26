-- Hagaha Janaasada — content schema (Phase 7)
-- Normalised content model with revision history and a controlled
-- review → approval → publication lifecycle.
--
-- Design notes
-- * Editable rows (guide_steps, step_translations, …) are the *working copy*.
--   The mobile app never reads them. It reads only immutable, published
--   content packages (content_versions + the storage object they point to).
-- * Every change to religious text bumps `revision` and resets
--   verification_status to 'draft' (see 20261126000002_lifecycle.sql), so an
--   approval always refers to one exact revision.
-- * IDs of content rows are stable text slugs (e.g. 'ws_wudu'), matching the
--   IDs the app already uses for progress, so user progress survives updates.

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------- enums
create type public.content_status as enum
  ('draft', 'under_review', 'approved', 'published', 'archived');

create type public.gender_applicability as enum ('male', 'female', 'both');

create type public.ruling_type as enum
  ('obligatory', 'recommended', 'permissible', 'disliked', 'forbidden', 'informational');

create type public.content_type as enum
  ('guide_step', 'step_translation', 'supplication', 'supplication_translation',
   'religious_reference', 'media_asset');

create type public.review_status as enum ('approved', 'rejected', 'changes_requested');

create type public.publication_status as enum ('pending', 'published', 'rolled_back', 'withdrawn');

create type public.asset_type as enum ('svg', 'webp', 'png', 'package');

create type public.staff_role as enum ('admin', 'editor', 'scholar');

-- Languages supported by the app. Arabic has no "translation" of the
-- original Arabic text (enforced on supplication_translations).
create domain public.language_code as text check (value in ('so', 'ar', 'en'));

-- ------------------------------------------------------------ staff roles
-- Staff accounts are Supabase Auth users. Public app users never sign in.
-- Admin permissions and scholarly approval are separate roles: an admin
-- cannot approve religious content unless separately granted 'scholar'.
create table public.staff_roles (
  user_id    uuid not null references auth.users (id) on delete cascade,
  role       public.staff_role not null,
  granted_by uuid references auth.users (id),
  granted_at timestamptz not null default now(),
  primary key (user_id, role)
);

-- --------------------------------------------------------------- content
create table public.guide_categories (
  id            text primary key check (id ~ '^[a-z][a-z0-9_]*$'),
  slug          text not null unique check (slug ~ '^[a-z][a-z0-9-]*$'),
  module        text not null check (module in ('washing', 'shrouding', 'prayer', 'general')),
  display_order int  not null check (display_order >= 0),
  is_active     boolean not null default true,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now(),
  unique (module, display_order)
);

create table public.guide_steps (
  id                   text primary key check (id ~ '^[a-z][a-z0-9_]*$'),
  category_id          text not null references public.guide_categories (id) on delete restrict,
  gender_applicability public.gender_applicability not null,
  step_order           int  not null check (step_order >= 1),
  ruling_type          public.ruling_type not null,
  arabic_text          text,                       -- original Arabic, never translated
  revision             int  not null default 1 check (revision >= 1),
  verification_status  public.content_status not null default 'draft',
  created_by           uuid references auth.users (id),
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now()
);
create index guide_steps_category_order_idx
  on public.guide_steps (category_id, gender_applicability, step_order);
create index guide_steps_status_idx on public.guide_steps (verification_status);

create table public.step_translations (
  id             uuid primary key default gen_random_uuid(),
  step_id        text not null references public.guide_steps (id) on delete cascade,
  language_code  public.language_code not null,
  title          text not null check (length(title) > 0),
  instructions   text,
  precautions    text,
  explanation    text,
  translation    text,       -- meaning of arabic_text; must be null for 'ar'
  revision       int  not null default 1 check (revision >= 1),
  verification_status public.content_status not null default 'draft',
  updated_at     timestamptz not null default now(),
  unique (step_id, language_code),
  check (language_code <> 'ar' or translation is null)
);

create table public.supplications (
  id                   text primary key check (id ~ '^[a-z][a-z0-9_]*$'),
  category_id          text not null references public.guide_categories (id) on delete restrict,
  gender_applicability public.gender_applicability not null,
  display_order        int  not null check (display_order >= 1),
  ruling_type          public.ruling_type not null,
  arabic_text          text not null check (length(arabic_text) > 0),
  revision             int  not null default 1 check (revision >= 1),
  verification_status  public.content_status not null default 'draft',
  created_by           uuid references auth.users (id),
  created_at           timestamptz not null default now(),
  updated_at           timestamptz not null default now()
);
create index supplications_category_idx on public.supplications (category_id, display_order);

create table public.supplication_translations (
  id              uuid primary key default gen_random_uuid(),
  supplication_id text not null references public.supplications (id) on delete cascade,
  language_code   public.language_code not null,
  title           text not null check (length(title) > 0),
  translation     text,
  explanation     text,
  revision        int  not null default 1 check (revision >= 1),
  verification_status public.content_status not null default 'draft',
  updated_at      timestamptz not null default now(),
  unique (supplication_id, language_code),
  check (language_code <> 'ar' or translation is null)
);

create table public.religious_references (
  id               text primary key check (id ~ '^[a-z][a-z0-9_]*$'),
  source_name      jsonb not null,   -- {"so": "...", "ar": "...", "en": "..."}
  author           text,
  reference_number text,
  volume           text,
  page             text,
  source_url       text check (source_url is null or source_url ~ '^https://'),
  revision         int  not null default 1,
  verification_status public.content_status not null default 'draft',
  updated_at       timestamptz not null default now(),
  check (jsonb_typeof(source_name) = 'object')
);

-- Polymorphic link; integrity enforced by trigger (content_id must exist
-- in the table named by content_type).
create table public.content_references (
  id           uuid primary key default gen_random_uuid(),
  content_id   text not null,
  content_type public.content_type not null check (content_type in ('guide_step', 'supplication')),
  reference_id text not null references public.religious_references (id) on delete restrict,
  detail       jsonb,                -- per-language detail, e.g. chapter/hadith no.
  display_order int not null default 1,
  unique (content_id, content_type, reference_id)
);
create index content_references_content_idx on public.content_references (content_type, content_id);

create table public.media_assets (
  id                  text primary key check (id ~ '^[a-z][a-z0-9_]*$'),
  -- Versioned, immutable path: '<module>/<asset id>/v<revision>.<ext>'
  storage_path        text not null unique,
  asset_type          public.asset_type not null,
  file_size           bigint not null check (file_size > 0 and file_size <= 2097152),
  checksum            text not null check (checksum ~ '^[0-9a-f]{64}$'),  -- sha-256
  revision            int  not null default 1,
  verification_status public.content_status not null default 'draft',
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now()
);

create table public.content_media (
  id            uuid primary key default gen_random_uuid(),
  content_id    text not null,
  content_type  public.content_type not null check (content_type in ('guide_step', 'supplication')),
  media_id      text not null references public.media_assets (id) on delete restrict,
  display_order int  not null default 1,
  unique (content_id, content_type, display_order)
);
create index content_media_content_idx on public.content_media (content_type, content_id);

-- Equipment for washing / shrouding checklists.
create table public.equipment_items (
  id                  text primary key check (id ~ '^[a-z][a-z0-9_]*$'),
  module              text not null check (module in ('washing', 'shrouding')),
  gender_applicability public.gender_applicability not null default 'both',
  classification      text not null,
  material_kind       text not null default 'tool',
  quantity            int check (quantity is null or quantity >= 1),
  icon                text not null default '',
  ruling_type         public.ruling_type not null,
  name                jsonb not null,
  description         jsonb,
  revision            int  not null default 1,
  verification_status public.content_status not null default 'draft',
  updated_at          timestamptz not null default now()
);

-- ------------------------------------------------------ revision history
-- Append-only snapshot of every revision of every religious row.
create table public.content_revisions (
  id           bigint generated always as identity primary key,
  content_id   text not null,
  content_type public.content_type not null,
  revision     int  not null,
  snapshot     jsonb not null,
  changed_by   uuid references auth.users (id),
  changed_at   timestamptz not null default now(),
  -- Set when the snapshot came from an AI tool; such content can never be
  -- auto-approved (enforced in approve_revision()).
  ai_generated boolean not null default false,
  unique (content_id, content_type, revision)
);

-- ------------------------------------------------------------- reviews
create table public.scholar_reviews (
  id                uuid primary key default gen_random_uuid(),
  content_id        text not null,
  content_type      public.content_type not null,
  reviewed_revision int  not null,
  review_status     public.review_status not null,
  reviewer_id       uuid not null references auth.users (id),
  review_notes      text,                  -- private: never exposed to the public
  reviewed_at       timestamptz not null default now(),
  foreign key (content_id, content_type, reviewed_revision)
    references public.content_revisions (content_id, content_type, revision)
);
create index scholar_reviews_content_idx
  on public.scholar_reviews (content_type, content_id, reviewed_revision);

-- ------------------------------------------------------------ releases
create table public.content_versions (
  id                 uuid primary key default gen_random_uuid(),
  version_number     int  not null unique check (version_number >= 1),
  schema_version     int  not null default 1,
  release_notes      jsonb,               -- per-language notes
  manifest           jsonb not null,      -- asset list, checksums, counts
  package_path       text  not null,      -- storage path of the package JSON
  checksum           text  not null check (checksum ~ '^[0-9a-f]{64}$'),
  signature          text,                -- Ed25519 over checksum (base64), added by the release tool
  min_app_version    text  not null default '1.0.0',
  publication_status public.publication_status not null default 'pending',
  published_by       uuid references auth.users (id),
  published_at       timestamptz,
  created_at         timestamptz not null default now()
);
create index content_versions_published_idx
  on public.content_versions (publication_status, version_number desc);

-- Media referenced by each release (for safe cleanup + rollback).
create table public.content_version_assets (
  version_id uuid not null references public.content_versions (id) on delete cascade,
  media_id   text not null references public.media_assets (id) on delete restrict,
  primary key (version_id, media_id)
);

-- ------------------------------------------------------------- updated_at
create function public.touch_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end $$;

do $$
declare t text;
begin
  foreach t in array array['guide_categories', 'guide_steps', 'step_translations', 'supplications',
    'supplication_translations', 'religious_references', 'media_assets', 'equipment_items']
  loop
    execute format('create trigger %I_touch before update on public.%I
                    for each row execute function public.touch_updated_at()', t, t);
  end loop;
end $$;

-- --------------------------------------------- polymorphic integrity check
create function public.check_content_exists() returns trigger
language plpgsql as $$
begin
  if new.content_type = 'guide_step'
     and not exists (select 1 from public.guide_steps where id = new.content_id) then
    raise exception 'guide_step % does not exist', new.content_id using errcode = '23503';
  elsif new.content_type = 'supplication'
     and not exists (select 1 from public.supplications where id = new.content_id) then
    raise exception 'supplication % does not exist', new.content_id using errcode = '23503';
  end if;
  return new;
end $$;

create trigger content_references_exists before insert or update on public.content_references
  for each row execute function public.check_content_exists();
create trigger content_media_exists before insert or update on public.content_media
  for each row execute function public.check_content_exists();
