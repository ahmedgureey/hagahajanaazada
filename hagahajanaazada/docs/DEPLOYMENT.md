# Deployment

## Platforms and minimum versions

| Platform | Status | Minimum |
|---|---|---|
| Android | target platform | `minSdk = flutter.minSdkVersion` (Flutter 3.47 default: **API 24, Android 7.0**); `targetSdk = flutter.targetSdkVersion` (Flutter 3.47 default). Confirm the exact values with `flutter build appbundle -v` and keep `targetSdk` at the level Google Play requires at submission time |
| iOS | **not built** — no macOS / Xcode / Apple Developer account in this environment | Flutter default deployment target (iOS 13) |
| Web | development preview only (bundled content, no sync) | — |

## Identity

| | Value |
|---|---|
| App name | Hagaha Janaasada |
| Android applicationId / namespace | `com.hagahajanaasada.app` — **owner must confirm before the first upload; it cannot change afterwards** |
| Version | `pubspec.yaml` → `version: 1.0.0+1` (name + code). Increase the code for every upload |

## Environment

Copy `.env.example` → `.env` and fill in the public values. Production:

```
SUPABASE_URL=https://<project>.supabase.co
SUPABASE_ANON_KEY=<anon key>
CONTENT_SIGNING_PUBLIC_KEY=<base64 Ed25519 public key>
SHOW_DRAFT_CONTENT=false
```

## Android signing (owner)

1. Create an upload keystore (keep it outside the repo):
   `keytool -genkey -v -keystore C:\keys\hagaha-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
2. Create `android/key.properties` (git-ignored):
   ```
   storePassword=…
   keyPassword=…
   keyAlias=upload
   storeFile=C:\\keys\\hagaha-upload.jks
   ```
3. Enrol in Play App Signing when creating the app in Play Console.

Without `key.properties` the release build is signed with the debug key —
usable for local testing, rejected by Google Play.

## Build

```
flutter build appbundle --release --dart-define-from-file=.env
flutter build apk --release --dart-define-from-file=.env   # internal testing
```

Windows build host notes (found during this audit):

* Kotlin incremental compilation fails when the project and the pub cache
  are on different drives → `kotlin.incremental=false` in
  `android/gradle.properties`.
* If Gradle reports `Unable to establish loopback connection`, set
  `JAVA_TOOL_OPTIONS=-Djdk.net.unixdomain.tmpdir=C:/Users/<you>/gtmp`.
* `flutter pub get` warns that plugin builds need symlink support: enable
  Windows **Developer Mode** (Settings → System → For developers).

## Backend

```
supabase link --project-ref <ref>
supabase db push
supabase test db
```

Then create staff users and their `staff_roles`, generate the signing keys
(`dart run tool/release/content_release.dart keygen`) and follow
[CONTENT_MANAGEMENT.md](CONTENT_MANAGEMENT.md) for releases.

## Google Play

1. Create the app in Play Console (owner's developer account).
2. Fill in the listing from `docs/store/PLAY_STORE_LISTING.md`. Host the
   privacy policy at a public URL.
3. Complete Data safety, content rating, target audience and app access
   ("no login required").
4. Upload the AAB to **Internal testing** first, then Closed testing. New
   personal developer accounts may need a closed test with a minimum number of
   testers and days before production access — check the current requirement
   in Play Console.
5. Production only after every item in [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md)
   is ticked **and the project owner approves**.
