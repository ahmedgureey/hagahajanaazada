# Content management

How religious content is edited, released and rolled back. Review rules: [SCHOLAR_REVIEW.md](SCHOLAR_REVIEW.md).

## Publication (controlled release)

1. An admin runs `select public.build_release_payload()`. It returns only
   approved or published rows and fails if an approved step has an
   unapproved translation.
2. The release tool converts it to the app's document format and builds the
   package:
   `dart run tool/release/content_release.dart package payload.json <N> package.json`
3. It signs offline with the Ed25519 private key:
   `CONTENT_SIGNING_PRIVATE_KEY=… dart run tool/release/content_release.dart sign package.json <N>`
4. Upload with the service role (never from the app):
   * `content-releases/packages/v<N>/package.json`
   * new media under `media/<module>/<id>/v<rev>.<ext>`
5. `select public.register_release(N, path, checksum, signature, manifest, notes)`.
   The release must be signed, and N must be greater than every existing version.
6. `select public.publish_release(id)`. It re-checks that every asset is
   approved, then marks the content `published`.
7. Rollback: `select public.withdraw_release(id)`. Apps on that version
   install the newest release that is still published.

Released storage objects are immutable. Nobody can write to
`content-releases` with the anon or authenticated keys.

## Storage

| Bucket | Public | Contents |
|---|---|---|
| `content-releases` | read-only | `packages/v<N>/package.json`, `media/<module>/<id>/v<rev>.svg` |
| `content-drafts` | private | editors' working uploads |

* Limits: 5 MB per file; MIME types JSON, SVG, WebP, PNG.
* Illustrations are SVG (vector, small). WebP is allowed for photos if ever needed.
* On the device, media is **content-addressed**: `<app support>/media/<sha256>.<ext>`.
  * Files are written as `.part`, verified, then renamed, so a working file is never overwritten.
  * Unchanged files are reused, including bundled assets matched by checksum, so only new or changed files are downloaded.
  * Cleanup runs only after a successful update and keeps every file the active or previous version uses.

