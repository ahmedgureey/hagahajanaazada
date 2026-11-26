# Educational illustrations

Bundled with the app (offline). Referenced from content JSON by path, e.g.
`"illustration": "assets/illustrations/washing/wudu.svg"`.

## Status: DRAFT — awaiting scholar review

The SVGs in `washing/` were made as the Phase 2 placeholder style. **None is
approved yet.** In the app every illustration on an unapproved item carries an
"Illustration · awaiting review" label. A missing or unreadable file shows a
labelled placeholder instead (never a crash).

## Style rules (Phase 2 design system §9)

* Line art only: `#0E5A4B` stroke 2.5 px, `#A8834A` accent 1.8 px, white fill.
* viewBox `0 0 220 130`.
* Objects, hands-only close-ups, or a **fully covered** silhouette.
* Never: faces, skin, anatomy, the awrah, realistic bodies, photographs.
* One file per procedure; reuse a file when the procedure is the same.

## Washing set

| File | Used by |
|---|---|
| `kit.svg` | wp_area |
| `privacy.svg` | wp_privacy_m, wp_privacy_f |
| `covered_body.svg` | wp_deceased, ws_abdomen |
| `ppe.svg` | wp_hygiene |
| `gloved_hand.svg` | ws_istinja, ws_teeth_nose |
| `wudu.svg` | ws_wudu |
| `head_sidr.svg` | ws_head_m, ws_head_f |
| `sides.svg` | ws_front |
| `turn_side.svg` | ws_back |
| `rinse.svg` | ws_rinse, ws_minimum |
| `three_washes.svg` | ws_repeat |
| `braids.svg` | ws_braids_f |
| `towel.svg` | ws_dry |

Items with `"illustration": null` (e.g. wp_who_m, ws_nails) intentionally show
the labelled placeholder until an approved drawing exists.
