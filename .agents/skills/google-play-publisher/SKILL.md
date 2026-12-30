---
name: google-play-publisher
description: >-
  Automates uploading signed Android App Bundles (.aab) and all 4 localized
  release notes (en-US, ar, ur, id) to Google Play Console via the official
  Google Play Android Publisher API v3. Use whenever the user asks to publish,
  upload, ship, or check version codes on Google Play.
---

# Google Play Release Publisher Agent

This skill turns Antigravity into an automated Google Play release agent for **Rafiqy: Daily, Umrah & Hajj (`com.umrahduas.umrah_duas`)**. It uploads the signed `.aab` and attaches all 4 supported language release notes (`en-US`, `ar`, `ur`, `id`) in a single atomic Android Publisher API v3 edit transaction.

## Safety & Credential Rules

1. **Never commit or print service account secrets.** The Google Play Service Account JSON lives at `secrets/google-play-service-account.json` (gitignored) or in the `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON` environment variable.
2. **Always confirm before committing a live `production` rollout.** Default to `--track internal --status draft` unless the user explicitly names another track (`alpha`, `beta`, `production`) and status (`draft`, `completed`, `inProgress`).
3. **Never guess or fabricate release notes.** Always extract from `play_store_kit/GOOGLE_PLAY_LISTING.md` (Section 5) and verify every language is ≤ 500 UTF-16 characters before calling the API.

## Standard Release Workflow

### Step 1: Check Credentials & Live Play Store Version Code
Check whether `secrets/google-play-service-account.json` (or `GOOGLE_PLAY_SERVICE_ACCOUNT_JSON`) exists:
- If missing, point the user to [SETUP_SERVICE_ACCOUNT.md](./docs/SETUP_SERVICE_ACCOUNT.md) and stop (run `--dry-run` first to show everything else is ready).
- If present, query Google Play's highest `versionCode` across all tracks to prevent duplicate versionCode rejections:
  ```powershell
  node .agents/skills/google-play-publisher/scripts/publish_google_play.mjs --check-version
  ```
- If local `pubspec.yaml` `versionCode <= googlePlayHighestVersionCode`, bump `flutter_app/pubspec.yaml` (and `play_store_kit/GOOGLE_PLAY_LISTING.md`) to `highest + 1` before building.

### Step 2: Verify Build & Release Notes (`--dry-run`)
If the `.aab` is missing or older than the latest code/version bump, run tests and build first:
```powershell
cd flutter_app; flutter analyze; flutter test; flutter build appbundle --release
```
Then run `--dry-run` to validate the `.aab`, `pubspec.yaml`, and all 4 localized release notes (`en-US`, `ar`, `ur`, `id` ≤ 500 UTF-16 chars):
```powershell
node .agents/skills/google-play-publisher/scripts/publish_google_play.mjs --dry-run --track <track> --status <status>
```

### Step 3: Confirm Target Track & Status with the User
Before running the live upload, state clearly:
- Package: `com.umrahduas.umrah_duas`
- Version: `<versionName> (<versionCode>)`
- Target Track: `internal` / `alpha` (Closed testing, or a custom closed-testing track name discovered via `--check-version`) / `beta` / `production`
- Release Status: `draft` (safe — review in Play Console) vs `completed` (immediate rollout) vs `inProgress` (staged rollout `--rollout 0.1..0.9`)
- Languages included: `en-US`, `ar`, `ur`, `id`

### Step 4: Execute Atomic Upload & Commit
```powershell
node .agents/skills/google-play-publisher/scripts/publish_google_play.mjs `
  --track <internal|alpha|beta|production> `
  --status <draft|completed|inProgress>
```
For a staged production rollout (e.g., 20% of users):
```powershell
node .agents/skills/google-play-publisher/scripts/publish_google_play.mjs `
  --track production --status inProgress --rollout 0.2
```

### Step 5: Report Verified Result
Report the committed `editId`, uploaded `versionCode`, target `track`, `releaseStatus`, and confirmed list of uploaded release-note locales returned by the API.
