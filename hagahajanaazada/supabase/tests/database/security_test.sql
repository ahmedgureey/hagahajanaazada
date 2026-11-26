-- Database security tests (pgTAP). Run with:  supabase test db
-- NOT YET EXECUTED — no Supabase project / local stack was available when
-- this was written. See docs/DEPLOYMENT.md.
begin;
create extension if not exists pgtap with schema extensions;
select plan(16);

-- Test users ---------------------------------------------------------------
insert into auth.users (id, email) values
  ('00000000-0000-0000-0000-0000000000a1', 'admin@test.local'),
  ('00000000-0000-0000-0000-0000000000e1', 'editor@test.local'),
  ('00000000-0000-0000-0000-0000000000c1', 'scholar@test.local');
insert into public.staff_roles (user_id, role) values
  ('00000000-0000-0000-0000-0000000000a1', 'admin'),
  ('00000000-0000-0000-0000-0000000000e1', 'editor'),
  ('00000000-0000-0000-0000-0000000000c1', 'scholar');
insert into public.guide_categories (id, slug, module, display_order)
  values ('washing', 'washing', 'washing', 1);

-- Editor creates a step ----------------------------------------------------
set local role authenticated;
set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000e1"}';
insert into public.guide_steps (id, category_id, gender_applicability, step_order, ruling_type)
  values ('ws_test', 'washing', 'both', 1, 'obligatory');
select is((select verification_status::text from public.guide_steps where id = 'ws_test'), 'draft',
  'new content starts as draft');
select throws_ok($$update public.guide_steps set verification_status = 'approved' where id = 'ws_test'$$,
  '42501', null, 'status cannot be set directly');
select throws_ok($$select public.review_revision('guide_step', 'ws_test', 1, 'approved')$$,
  '42501', null, 'editor cannot approve');
select lives_ok($$select public.submit_for_review('guide_step', 'ws_test', 1)$$, 'editor can submit');

-- Admin cannot approve (separation of duties) -------------------------------
set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000a1"}';
select throws_ok($$select public.review_revision('guide_step', 'ws_test', 1, 'approved')$$,
  '42501', null, 'admin without scholar role cannot approve');

-- Scholar approves -----------------------------------------------------------
set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000c1"}';
select lives_ok($$select public.review_revision('guide_step', 'ws_test', 1, 'approved', 'ok')$$,
  'scholar can approve');
select is((select verification_status::text from public.guide_steps where id = 'ws_test'), 'approved',
  'approved after review');

-- Editing approved content invalidates the approval -------------------------
set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000e1"}';
update public.guide_steps set ruling_type = 'recommended' where id = 'ws_test';
select is((select verification_status::text || '/' || revision from public.guide_steps where id = 'ws_test'),
  'draft/2', 'change creates revision 2 and resets to draft');
select is((select count(*)::int from public.content_revisions where content_id = 'ws_test'), 2,
  'revision history kept');

-- AI-generated revisions cannot be approved ---------------------------------
select set_config('app.ai_generated', 'true', true);
update public.guide_steps set step_order = 2 where id = 'ws_test';
select set_config('app.ai_generated', 'false', true);
select public.submit_for_review('guide_step', 'ws_test', 3);
set local request.jwt.claims = '{"sub": "00000000-0000-0000-0000-0000000000c1"}';
select throws_ok($$select public.review_revision('guide_step', 'ws_test', 3, 'approved')$$,
  '42501', null, 'AI-generated revision is never approved automatically');

-- Anonymous (public app) access ---------------------------------------------
reset role;
set local role anon;
set local request.jwt.claims = '{}';
select throws_ok($$select * from public.guide_steps$$, '42501', null, 'anon cannot read drafts');
select throws_ok($$select * from public.scholar_reviews$$, '42501', null, 'anon cannot read review notes');
select throws_ok($$insert into public.guide_categories (id, slug, module, display_order)
                   values ('x', 'x', 'general', 9)$$, '42501', null, 'anon cannot write');
select throws_ok($$select public.publish_release(gen_random_uuid())$$, '42501', null,
  'anon cannot publish');
select lives_ok($$select * from public.published_content_versions$$, 'anon can read published releases');
select is((select count(*)::int from public.published_content_versions
            where publication_status not in ('published', 'withdrawn')), 0,
  'public view exposes no pending releases');

select * from finish();
rollback;
