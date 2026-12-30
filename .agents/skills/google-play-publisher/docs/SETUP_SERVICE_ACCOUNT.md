# One-Time Setup: Google Play Automated Upload Credentials

This takes ~3 minutes once and enables Antigravity (and your CLI) to upload signed `.aab` bundles + all 4 language release notes directly to Google Play via the official **Google Play Android Publisher API v3**.

## Step 1: Enable the Google Play Android Developer API
1. Open [Google Cloud Console](https://console.cloud.google.com/) and select (or create) a Google Cloud project (e.g., `umrah-duas-companion`).
2. Go to **APIs & Services → Library**, search for **Google Play Android Developer API**, and click **Enable**.

## Step 2: Create a Dedicated Service Account
1. In Google Cloud Console, go to **IAM & Admin → Service Accounts → + Create Service Account**.
2. Name it `rafik-play-publisher` → click **Create and Continue** → **Done** (no Cloud IAM role is needed; permissions are granted inside Play Console).
3. Click the newly created service account → **Keys** tab → **Add Key → Create new key → JSON**.
4. Save the downloaded JSON file to:
   ```text
   e:\Mobile_app\Umrah\secrets\google-play-service-account.json
   ```
   *(The `secrets/` folder is strictly gitignored and will never be committed.)*

## Step 3: Grant Release Permissions in Google Play Console
1. Open [Google Play Console](https://play.google.com/console) → **Users and permissions → Invite new users**.
2. Paste the service account email (`rafik-play-publisher@<project-id>.iam.gserviceaccount.com`).
3. Under **App permissions**, add **Rafiqy: Daily, Umrah & Hajj** (`com.umrahduas.umrah_duas`) and enable:
   - **View app information and download bulk reports (read-only)**
   - **Release to production, exclude devices, and use Play App Signing**
   - **Release apps to testing tracks**
   - **Manage testing tracks and edit tester lists**
4. Click **Invite user → Send invite** (service accounts activate immediately).

## Step 4: Verify Connection
Run this read-only check from the repo root:
```powershell
node .agents/skills/google-play-publisher/scripts/publish_google_play.mjs --check-version
```
If it prints your live Google Play `versionCode` across tracks, you're ready!

## Step 5: Upload a Release (Draft or Live)
- **Safe Draft to Production** (uploads `.aab` + all 4 language release notes; you click final Submit in Play Console):
  ```powershell
  node .agents/skills/google-play-publisher/scripts/publish_google_play.mjs --track production --status draft
  ```
- **Direct Internal Testing Release:**
  ```powershell
  node .agents/skills/google-play-publisher/scripts/publish_google_play.mjs --track internal --status completed
  ```
- Or simply tell Antigravity: **"Upload the new release to Google Play (production draft)"** — it will automatically run the `google-play-publisher` skill!
