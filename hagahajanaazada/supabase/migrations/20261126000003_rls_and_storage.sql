-- Hagaha Janaasada — Row Level Security and Storage.
--
-- Public app (anon key, no login):
--   * may read published_content_versions (view) and the public
--     'content-releases' bucket — nothing else.
--   * no drafts, no review notes, no write access anywhere.
-- Staff (authenticated + staff_roles):
--   * editor: create/edit working copy, upload draft media, submit for review
--   * scholar: read everything, review (approve/reject) via review_revision()
--   * admin:   manage categories, roles, releases; cannot approve unless also scholar
-- The service-role key is used only by the offline release tool and is
-- never shipped in the app.

-- ---------------------------------------------------------- enable RLS
do $$
declare t text;
begin
  foreach t in array array['staff_roles', 'guide_categories', 'guide_steps', 'step_translations',
    'supplications', 'supplication_translations', 'religious_references', 'content_references',
    'media_assets', 'content_media', 'equipment_items', 'content_revisions', 'scholar_reviews',
    'content_versions', 'content_version_assets']
  loop
    execute format('alter table public.%I enable row level security', t);
    execute format('alter table public.%I force row level security', t);
    execute format('revoke all on public.%I from anon', t);
  end loop;
end $$;

-- ------------------------------------------------------- staff_roles
create policy staff_roles_read_own on public.staff_roles
  for select to authenticated using (user_id = auth.uid() or public.has_role('admin'));
create policy staff_roles_admin_write on public.staff_roles
  for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

-- --------------------------------------------------- working-copy tables
-- Read: any staff. Write: editors and admins. Status changes go through
-- the workflow functions (blocked by trigger otherwise).
do $$
declare t text;
begin
  foreach t in array array['guide_steps', 'step_translations', 'supplications',
    'supplication_translations', 'religious_references', 'content_references',
    'media_assets', 'content_media', 'equipment_items']
  loop
    execute format('create policy %I_staff_read on public.%I for select to authenticated
                    using (public.is_staff())', t, t);
    execute format('create policy %I_editor_insert on public.%I for insert to authenticated
                    with check (public.has_role(''editor'') or public.has_role(''admin''))', t, t);
    execute format('create policy %I_editor_update on public.%I for update to authenticated
                    using (public.has_role(''editor'') or public.has_role(''admin''))
                    with check (public.has_role(''editor'') or public.has_role(''admin''))', t, t);
    -- Deleting religious content is admin-only; published rows are archived, not deleted.
    execute format('create policy %I_admin_delete on public.%I for delete to authenticated
                    using (public.has_role(''admin''))', t, t);
  end loop;
end $$;

create policy guide_categories_staff_read on public.guide_categories
  for select to authenticated using (public.is_staff());
create policy guide_categories_admin_write on public.guide_categories
  for all to authenticated using (public.has_role('admin')) with check (public.has_role('admin'));

-- ------------------------------------------- revisions / reviews (private)
create policy content_revisions_staff_read on public.content_revisions
  for select to authenticated using (public.is_staff());
-- No insert/update/delete policy: rows are written only by trigger (security definer).

create policy scholar_reviews_read on public.scholar_reviews
  for select to authenticated using (public.has_role('scholar') or public.has_role('admin'));
-- Inserted only by review_revision(). Reviews are immutable.

-- ------------------------------------------------------------ releases
create policy content_versions_staff_read on public.content_versions
  for select to authenticated using (public.is_staff());
create policy content_version_assets_staff_read on public.content_version_assets
  for select to authenticated using (public.is_staff());
-- Written only by register_release / publish_release / withdraw_release.

-- The public view runs with the owner's rights and filters to published
-- and withdrawn rows; anon can read only this.
revoke all on public.published_content_versions from public;
grant select on public.published_content_versions to anon, authenticated;

-- ------------------------------------------------------------- storage
-- 'content-releases': public read. Holds immutable, versioned objects:
--   packages/v<version>/package.json
--   media/<module>/<asset id>/v<revision>.<ext>
-- Only objects referenced by a registered release are uploaded here, by
-- the release tool (service role). Nobody can write with the anon key.
-- 'content-drafts': private working area for editors and scholars.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('content-releases', 'content-releases', true, 5242880,
   array['application/json', 'image/svg+xml', 'image/webp', 'image/png']),
  ('content-drafts', 'content-drafts', false, 5242880,
   array['application/json', 'image/svg+xml', 'image/webp', 'image/png'])
on conflict (id) do nothing;

create policy releases_public_read on storage.objects
  for select to anon, authenticated using (bucket_id = 'content-releases');

create policy drafts_staff_read on storage.objects
  for select to authenticated using (bucket_id = 'content-drafts' and public.is_staff());
create policy drafts_editor_insert on storage.objects
  for insert to authenticated
  with check (bucket_id = 'content-drafts' and (public.has_role('editor') or public.has_role('admin')));
create policy drafts_editor_update on storage.objects
  for update to authenticated
  using (bucket_id = 'content-drafts' and (public.has_role('editor') or public.has_role('admin')));
create policy drafts_admin_delete on storage.objects
  for delete to authenticated using (bucket_id = 'content-drafts' and public.has_role('admin'));
-- Intentionally no insert/update/delete policy on 'content-releases':
-- released objects are immutable and written only with the service role.
