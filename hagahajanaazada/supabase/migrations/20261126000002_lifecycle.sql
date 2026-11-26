-- Hagaha Janaasada — content lifecycle, revisions, review and publication.
--
-- draft → under_review → approved → published → archived
--
-- * Any change to the religious fields of a row creates a new revision and
--   sets it back to 'draft'. The approval of the old revision does not carry
--   over (approvals are recorded per revision in scholar_reviews).
-- * Only users with the 'scholar' role can approve/reject, and never content
--   whose current revision is marked ai_generated without a human edit.
-- * Status is changed only through the functions below; direct updates of
--   verification_status are blocked by trigger.
-- * Publication builds a package from approved rows only.

-- ------------------------------------------------------------- role helpers
create function public.has_role(r public.staff_role) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.staff_roles where user_id = auth.uid() and role = r);
$$;

create function public.is_staff() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.staff_roles where user_id = auth.uid());
$$;

revoke all on function public.has_role(public.staff_role) from public;
revoke all on function public.is_staff() from public;
grant execute on function public.has_role(public.staff_role) to authenticated;
grant execute on function public.is_staff() to authenticated;

-- ------------------------------------------------------ revision trigger
-- Metadata columns that do not count as a content change.
create function public.content_payload(row_data jsonb) returns jsonb
language sql immutable as $$
  select row_data - array['revision', 'verification_status', 'created_at', 'updated_at',
                          'created_by', 'id'];
$$;

create function public.track_revision() returns trigger
language plpgsql security definer set search_path = public as $$
declare
  ctype public.content_type := tg_argv[0]::public.content_type;
  ai boolean := coalesce(current_setting('app.ai_generated', true), 'false') = 'true';
begin
  if tg_op = 'UPDATE' then
    if public.content_payload(to_jsonb(new)) is distinct from public.content_payload(to_jsonb(old)) then
      -- Content changed: new revision, approval invalidated.
      new.revision := old.revision + 1;
      new.verification_status := 'draft';
    elsif new.verification_status is distinct from old.verification_status
          and coalesce(current_setting('app.lifecycle_change', true), '') <> 'on' then
      raise exception 'verification_status can only change through the review functions'
        using errcode = '42501';
    end if;
  else
    new.revision := 1;
    new.verification_status := 'draft';
  end if;

  if tg_op = 'INSERT' or new.revision <> old.revision then
    insert into public.content_revisions (content_id, content_type, revision, snapshot, changed_by, ai_generated)
    values (new.id::text, ctype, new.revision, to_jsonb(new), auth.uid(), ai);
  end if;
  return new;
end $$;

create trigger guide_steps_revision before insert or update on public.guide_steps
  for each row execute function public.track_revision('guide_step');
create trigger step_translations_revision before insert or update on public.step_translations
  for each row execute function public.track_revision('step_translation');
create trigger supplications_revision before insert or update on public.supplications
  for each row execute function public.track_revision('supplication');
create trigger supplication_translations_revision before insert or update on public.supplication_translations
  for each row execute function public.track_revision('supplication_translation');
create trigger religious_references_revision before insert or update on public.religious_references
  for each row execute function public.track_revision('religious_reference');
create trigger media_assets_revision before insert or update on public.media_assets
  for each row execute function public.track_revision('media_asset');

-- A changed translation also invalidates its parent step / supplication,
-- because the package releases them together.
create function public.invalidate_parent() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  perform set_config('app.lifecycle_change', 'on', true);
  if tg_table_name = 'step_translations' then
    update public.guide_steps set verification_status = 'draft'
      where id = new.step_id and verification_status in ('approved', 'under_review');
  else
    update public.supplications set verification_status = 'draft'
      where id = new.supplication_id and verification_status in ('approved', 'under_review');
  end if;
  perform set_config('app.lifecycle_change', 'off', true);
  return null;
end $$;

create trigger step_translations_invalidate after update on public.step_translations
  for each row when (old.revision is distinct from new.revision)
  execute function public.invalidate_parent();
create trigger supplication_translations_invalidate after update on public.supplication_translations
  for each row when (old.revision is distinct from new.revision)
  execute function public.invalidate_parent();

-- --------------------------------------------------------- table registry
create function public.content_table(ctype public.content_type) returns text
language sql immutable as $$
  select case ctype
    when 'guide_step' then 'guide_steps'
    when 'step_translation' then 'step_translations'
    when 'supplication' then 'supplications'
    when 'supplication_translation' then 'supplication_translations'
    when 'religious_reference' then 'religious_references'
    when 'media_asset' then 'media_assets'
  end;
$$;

create function public.set_status(ctype public.content_type, cid text, expected_revision int,
                                  from_status public.content_status[], to_status public.content_status)
returns void
language plpgsql security definer set search_path = public as $$
declare n int;
begin
  perform set_config('app.lifecycle_change', 'on', true);
  execute format('update public.%I set verification_status = $1
                  where id::text = $2 and revision = $3 and verification_status = any($4)',
                 public.content_table(ctype))
    using to_status, cid, expected_revision, from_status;
  get diagnostics n = row_count;
  perform set_config('app.lifecycle_change', 'off', true);
  if n = 0 then
    raise exception '% % revision % is not in an allowed state for %', ctype, cid, expected_revision, to_status
      using errcode = '55000';
  end if;
end $$;
revoke all on function public.set_status from public, anon, authenticated;

-- ---------------------------------------------------------- workflow API
create function public.submit_for_review(ctype public.content_type, cid text, rev int)
returns void
language plpgsql security definer set search_path = public as $$
begin
  if not (public.has_role('editor') or public.has_role('admin')) then
    raise exception 'only editors or admins can submit content for review' using errcode = '42501';
  end if;
  perform public.set_status(ctype, cid, rev, array['draft']::public.content_status[], 'under_review');
end $$;

create function public.review_revision(ctype public.content_type, cid text, rev int,
                                       decision public.review_status, notes text default null)
returns void
language plpgsql security definer set search_path = public as $$
declare ai boolean;
begin
  if not public.has_role('scholar') then
    raise exception 'only scholars can review religious content' using errcode = '42501';
  end if;
  select ai_generated into ai from public.content_revisions
    where content_type = ctype and content_id = cid and revision = rev;
  if not found then
    raise exception 'revision not found' using errcode = 'P0002';
  end if;
  if decision = 'approved' and ai then
    raise exception 'AI-generated revisions must be edited by a human and resubmitted before approval'
      using errcode = '42501';
  end if;

  insert into public.scholar_reviews (content_id, content_type, reviewed_revision, review_status,
                                      reviewer_id, review_notes)
  values (cid, ctype, rev, decision, auth.uid(), notes);

  perform public.set_status(ctype, cid, rev, array['under_review']::public.content_status[],
    case when decision = 'approved' then 'approved'::public.content_status
         else 'draft'::public.content_status end);
end $$;

create function public.archive_content(ctype public.content_type, cid text, rev int)
returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.has_role('admin') then
    raise exception 'only admins can archive content' using errcode = '42501';
  end if;
  perform public.set_status(ctype, cid, rev,
    array['draft', 'approved', 'published']::public.content_status[], 'archived');
end $$;

-- ------------------------------------------------------ release payload
-- Builds the package JSON from approved/published rows only. The release
-- tool (tools/release/) calls this, uploads the result to Storage,
-- computes the sha-256, signs it offline and calls register_release().
create function public.build_release_payload() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  ok public.content_status[] := array['approved', 'published']::public.content_status[];
  missing int;
begin
  if not public.has_role('admin') then
    raise exception 'only admins can build releases' using errcode = '42501';
  end if;

  -- Every translation of an included row must be approved too.
  select count(*) into missing from public.step_translations t
    join public.guide_steps s on s.id = t.step_id
    where s.verification_status = any(ok) and not (t.verification_status = any(ok));
  if missing > 0 then
    raise exception '% step translation(s) of approved steps are not approved', missing
      using errcode = '55000';
  end if;

  return jsonb_build_object(
    'schemaVersion', 1,
    'categories', (select coalesce(jsonb_agg(to_jsonb(c) order by display_order), '[]')
                   from public.guide_categories c where is_active),
    'steps', (select coalesce(jsonb_agg(jsonb_build_object(
                'id', s.id, 'category', s.category_id, 'gender', s.gender_applicability,
                'order', s.step_order, 'ruling', s.ruling_type, 'arabic', s.arabic_text,
                'revision', s.revision,
                'translations', (select jsonb_object_agg(t.language_code, jsonb_build_object(
                    'title', t.title, 'instructions', t.instructions, 'precautions', t.precautions,
                    'explanation', t.explanation, 'translation', t.translation))
                  from public.step_translations t where t.step_id = s.id),
                'references', (select coalesce(jsonb_agg(jsonb_build_object(
                    'id', r.id, 'source', r.source_name, 'detail', cr.detail) order by cr.display_order), '[]')
                  from public.content_references cr join public.religious_references r on r.id = cr.reference_id
                  where cr.content_type = 'guide_step' and cr.content_id = s.id
                    and r.verification_status = any(ok)),
                'media', (select coalesce(jsonb_agg(m.id order by cm.display_order), '[]')
                  from public.content_media cm join public.media_assets m on m.id = cm.media_id
                  where cm.content_type = 'guide_step' and cm.content_id = s.id
                    and m.verification_status = any(ok))
              ) order by s.category_id, s.step_order), '[]')
              from public.guide_steps s where s.verification_status = any(ok)),
    'supplications', (select coalesce(jsonb_agg(jsonb_build_object(
                'id', d.id, 'category', d.category_id, 'gender', d.gender_applicability,
                'order', d.display_order, 'ruling', d.ruling_type, 'arabic', d.arabic_text,
                'revision', d.revision,
                'translations', (select jsonb_object_agg(t.language_code, jsonb_build_object(
                    'title', t.title, 'translation', t.translation, 'explanation', t.explanation))
                  from public.supplication_translations t
                  where t.supplication_id = d.id and t.verification_status = any(ok))
              ) order by d.display_order), '[]')
              from public.supplications d where d.verification_status = any(ok)),
    'media', (select coalesce(jsonb_agg(jsonb_build_object(
                'id', m.id, 'path', m.storage_path, 'type', m.asset_type,
                'size', m.file_size, 'sha256', m.checksum)), '[]')
              from public.media_assets m where m.verification_status = any(ok))
  );
end $$;

-- --------------------------------------------------- register / publish
create function public.register_release(p_version int, p_package_path text, p_checksum text,
                                        p_signature text, p_manifest jsonb, p_notes jsonb)
returns uuid
language plpgsql security definer set search_path = public as $$
declare vid uuid;
begin
  if not public.has_role('admin') then
    raise exception 'only admins can register releases' using errcode = '42501';
  end if;
  if p_signature is null or length(p_signature) < 80 then
    raise exception 'a release must be signed' using errcode = '22023';
  end if;
  if p_version <= coalesce((select max(version_number) from public.content_versions), 0) then
    raise exception 'version must be greater than every existing version' using errcode = '22023';
  end if;
  insert into public.content_versions (version_number, package_path, checksum, signature, manifest, release_notes)
  values (p_version, p_package_path, p_checksum, p_signature, p_manifest, p_notes)
  returning id into vid;

  insert into public.content_version_assets (version_id, media_id)
  select vid, a->>'id' from jsonb_array_elements(coalesce(p_manifest->'media', '[]')) a;
  return vid;
end $$;

create function public.publish_release(p_version_id uuid) returns void
language plpgsql security definer set search_path = public as $$
declare unapproved int;
begin
  if not public.has_role('admin') then
    raise exception 'only admins can publish releases' using errcode = '42501';
  end if;
  -- Every asset in the release must still be approved.
  select count(*) into unapproved from public.content_version_assets va
    join public.media_assets m on m.id = va.media_id
    where va.version_id = p_version_id and m.verification_status not in ('approved', 'published');
  if unapproved > 0 then
    raise exception 'release contains % unapproved asset(s)', unapproved using errcode = '55000';
  end if;

  update public.content_versions
     set publication_status = 'published', published_by = auth.uid(), published_at = now()
   where id = p_version_id and publication_status = 'pending';
  if not found then
    raise exception 'release is not pending' using errcode = '55000';
  end if;

  -- Mark approved content as published.
  perform set_config('app.lifecycle_change', 'on', true);
  update public.guide_steps set verification_status = 'published' where verification_status = 'approved';
  update public.step_translations set verification_status = 'published' where verification_status = 'approved';
  update public.supplications set verification_status = 'published' where verification_status = 'approved';
  update public.supplication_translations set verification_status = 'published' where verification_status = 'approved';
  update public.religious_references set verification_status = 'published' where verification_status = 'approved';
  update public.media_assets set verification_status = 'published' where verification_status = 'approved';
  perform set_config('app.lifecycle_change', 'off', true);
end $$;

-- Rollback = withdraw a published release. Apps then see the previous
-- published version as the latest and reinstall it (it is a normal update
-- with a lower number; the app accepts it only because the newer one is
-- marked withdrawn in the public view).
create function public.withdraw_release(p_version_id uuid) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not public.has_role('admin') then
    raise exception 'only admins can withdraw releases' using errcode = '42501';
  end if;
  update public.content_versions set publication_status = 'withdrawn'
   where id = p_version_id and publication_status = 'published';
  if not found then
    raise exception 'release is not published' using errcode = '55000';
  end if;
end $$;

revoke all on function public.submit_for_review, public.review_revision, public.archive_content,
  public.build_release_payload, public.register_release, public.publish_release,
  public.withdraw_release from public, anon;
grant execute on function public.submit_for_review, public.review_revision, public.archive_content,
  public.build_release_payload, public.register_release, public.publish_release,
  public.withdraw_release to authenticated;

-- --------------------------------------------------------- public view
-- The only thing anonymous app users can read: published releases plus
-- the list of withdrawn version numbers (so apps can roll back).
create view public.published_content_versions
with (security_invoker = false) as
  select version_number, schema_version, package_path, checksum, signature, manifest,
         release_notes, min_app_version, published_at, publication_status
    from public.content_versions
   where publication_status in ('published', 'withdrawn');
