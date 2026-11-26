# Scholar review

No religious content reaches users without a recorded approval by a qualified Shafiʿi scholar.

## Content lifecycle and scholar review

```
draft ──submit_for_review()──► under_review ──review_revision(approved)──► approved ──publish_release()──► published
  ▲                                  │                                                                    │
  └──── review_revision(rejected / changes_requested) ◄──────────────┘                         archive_content()
  ▲                                                                                                       ▼
  └──────────── ANY edit of religious fields (new revision, approval invalidated) ◄──────────────── archived
```

* `track_revision` trigger: an edit to a religious column bumps `revision`,
  writes a snapshot and resets the status to `draft`. An approval covers one
  exact revision.
* Editing a translation also resets its parent step or supplication.
* `verification_status` cannot be changed by a plain `UPDATE`; only the
  workflow functions can (errcode 42501).
* **Separation of duties:**
  * editors submit
  * scholars approve or reject
  * admins publish
  * an admin cannot approve unless separately given the `scholar` role
* **AI-generated content is never approved automatically.** A revision
  written with `set app.ai_generated = 'true'` cannot be approved until a
  human edits it (which creates a new revision).
* Review notes (`scholar_reviews.review_notes`) are visible only to scholars
  and admins.


## How approval reaches the app

| Where | Field | Production rule |
|---|---|---|
| Supabase | `verification_status` per revision + a `scholar_reviews` row | only `approved` rows enter `build_release_payload()` |
| Package / bundled JSON | item `verification`, module `productionReady` | release builds install a package only if **every** item and material is `approved` and every module is `productionReady: true` (`ContentIntegrityValidator`) |
| App UI | `ContentVisibilityPolicy` | release builds hide anything not `approved` (`SHOW_DRAFT_CONTENT=false`) |

The bundled baseline is part of the app binary. Its approval is enforced by
the release gate in [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md) — a store
build must not be made while any bundled item is `draft`.

## Current status (2026-11-26)

* **All 104 bundled items and materials are `draft`.** No module is
  `productionReady`. No scholar approval has been recorded.
* Open questions for the scholar are tracked in
  `../content/10_scholar_review_register.md` (rev_01 … rev_28).

### Items flagged during the final audit (not changed — for the scholar)

These were found by automated consistency checks. Nothing was edited.

| Item | Observation |
|---|---|
| all Arabic quotations | rev_01/rev_02: fiqh quotations and Qur'anic text must be checked word-for-word against printed editions |
| `ws_nails` | ruling recorded as `disputed` (al-Nawawī: disliked). Confirm how the app should present the preferred view |
| `sm_extra_m` | male-only item (shirt and turban under the sheets) has no female counterpart. Confirm this is intended |
| `dua_03`, `dua_08`, `dua_09`, `dua_13`, `pt_takbir3`, `pt_takbir4` | masculine and feminine Arabic forms differ as expected (feminine `هَا` endings present). Diacritics still need a scholar's line-by-line check |
| Somali translations | rev_03b: native speaker with religious vocabulary to review regional terms |
| Illustrations | all SVGs are placeholders marked "awaiting review" |

## Approving content (procedure)

1. The scholar reviews each item in the content-management dashboard (or,
   before the dashboard exists, the markdown in `../content/`).
2. For each approved revision: `select public.review_revision('<type>', '<id>', <rev>, 'approved', '<notes>')`.
3. For the bundled baseline: set `verification: "approved"` on the reviewed
   items and `productionReady: true` on each fully approved module, regenerate
   `baseline_manifest.json`, and record the scholar's name, date and the
   content checksum in the register.
4. Any later edit creates a new revision that must be reviewed again.
