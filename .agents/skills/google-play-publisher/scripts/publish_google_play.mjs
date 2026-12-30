#!/usr/bin/env node
/**
 * Rafiqy — Automated Google Play Release Publisher (Android Publisher API v3)
 *
 * Zero external dependencies (uses Node.js >= 20 built-in crypto + fetch).
 *
 * Usage:
 *   node .agents/skills/google-play-publisher/scripts/publish_google_play.mjs [options]
 *
 * Options:
 *   --track <internal|alpha|beta|production>   Target track (default: internal)
 *   --status <draft|completed|inProgress>      Release status (default: draft)
 *   --rollout <0.01..1.0>                      User fraction when --status inProgress
 *   --aab <path>                               Path to signed .aab (default: flutter_app/build/app/outputs/bundle/release/app-release.aab)
 *   --notes <path>                             Path to GOOGLE_PLAY_LISTING.md or release-notes.json (default: play_store_kit/GOOGLE_PLAY_LISTING.md)
 *   --package <id>                             Android package name (default: com.umrahduas.umrah_duas)
 *   --key <path>                               Service account JSON key (or env GOOGLE_PLAY_SERVICE_ACCOUNT_JSON)
 *   --check-version                            Query Google Play for highest versionCode across tracks and exit
 *   --dry-run                                  Validate version, .aab, and all localized release notes without uploading
 *   --json                                     Emit machine-readable JSON summary
 *   --help                                     Show usage
 */

import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = path.resolve(__dirname, '..', '..', '..', '..');

const API_BASE = 'https://androidpublisher.googleapis.com/androidpublisher/v3';
const UPLOAD_BASE = 'https://androidpublisher.googleapis.com/upload/androidpublisher/v3';
const OAUTH_TOKEN_URL = 'https://oauth2.googleapis.com/token';
const PUBLISHER_SCOPE = 'https://www.googleapis.com/auth/androidpublisher';

const MAX_RELEASE_NOTE_CHARS = 500;
const TRACK_ALIASES = {
  closed: 'alpha',
  'closed-testing': 'alpha',
  open: 'beta',
  'open-testing': 'beta',
};
const VALID_STATUSES = ['draft', 'completed', 'inProgress', 'halted'];

// Map headings in GOOGLE_PLAY_LISTING.md -> Google Play BCP-47 locale codes
const LOCALE_HEADING_MAP = {
  'en-us': 'en-US',
  'en': 'en-US',
  'ar': 'ar',
  'ur': 'ur',
  'id': 'id',
};

function parseArgs(argv) {
  const opts = {
    track: 'internal',
    status: 'draft',
    rollout: null,
    aab: path.join(REPO_ROOT, 'flutter_app', 'build', 'app', 'outputs', 'bundle', 'release', 'app-release.aab'),
    notes: path.join(REPO_ROOT, 'play_store_kit', 'GOOGLE_PLAY_LISTING.md'),
    pubspec: path.join(REPO_ROOT, 'flutter_app', 'pubspec.yaml'),
    packageName: 'com.umrahduas.umrah_duas',
    keyPath: process.env.GOOGLE_PLAY_SERVICE_ACCOUNT_JSON || path.join(REPO_ROOT, 'secrets', 'google-play-service-account.json'),
    checkVersion: false,
    dryRun: false,
    json: false,
    help: false,
  };

  for (let i = 0; i < argv.length; i++) {
    const arg = argv[i];
    switch (arg) {
      case '--track':
        opts.track = argv[++i];
        break;
      case '--status':
        opts.status = argv[++i];
        break;
      case '--rollout':
        opts.rollout = Number(argv[++i]);
        break;
      case '--aab':
        opts.aab = path.resolve(argv[++i]);
        break;
      case '--notes':
        opts.notes = path.resolve(argv[++i]);
        break;
      case '--pubspec':
        opts.pubspec = path.resolve(argv[++i]);
        break;
      case '--package':
        opts.packageName = argv[++i];
        break;
      case '--key':
        opts.keyPath = path.resolve(argv[++i]);
        break;
      case '--check-version':
        opts.checkVersion = true;
        break;
      case '--dry-run':
        opts.dryRun = true;
        break;
      case '--json':
        opts.json = true;
        break;
      case '--help':
      case '-h':
        opts.help = true;
        break;
      default:
        throw new Error(`Unknown argument: ${arg}`);
    }
  }

  if (!opts.track || !opts.track.trim()) {
    throw new Error('Missing --track value (e.g., internal, alpha, beta, production, or your custom closed-testing track name)');
  }
  const normalizedTrack = opts.track.trim();
  opts.track = TRACK_ALIASES[normalizedTrack.toLowerCase()] || normalizedTrack;
  if (!VALID_STATUSES.includes(opts.status)) {
    throw new Error(`Invalid --status "${opts.status}". Allowed: ${VALID_STATUSES.join(', ')}`);
  }
  if (opts.status === 'inProgress') {
    if (opts.rollout === null || Number.isNaN(opts.rollout) || opts.rollout <= 0 || opts.rollout >= 1) {
      throw new Error('When --status is inProgress, provide --rollout between 0.01 and 0.99 (e.g., --rollout 0.2)');
    }
  }
  return opts;
}

export function readPubspecVersion(pubspecPath) {
  if (!fs.existsSync(pubspecPath)) {
    throw new Error(`pubspec.yaml not found at ${pubspecPath}`);
  }
  const raw = fs.readFileSync(pubspecPath, 'utf8');
  const match = raw.match(/^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+([0-9]+)\s*$/m);
  if (!match) {
    throw new Error(`Could not parse version: X.Y.Z+BUILD in ${pubspecPath}`);
  }
  return {
    versionName: match[1],
    versionCode: Number(match[2]),
    releaseName: `${match[1]} (${match[2]})`,
  };
}

/**
 * Extracts localized release notes from either:
 *  - a JSON file: { "en-US": "...", "ar": "...", "ur": "...", "id": "..." }
 *  - play_store_kit/GOOGLE_PLAY_LISTING.md (Section 5 fenced ```text blocks)
 */
export function parseReleaseNotes(notesPath) {
  if (!fs.existsSync(notesPath)) {
    throw new Error(`Release notes file not found at ${notesPath}`);
  }
  const raw = fs.readFileSync(notesPath, 'utf8');

  if (notesPath.toLowerCase().endsWith('.json')) {
    const parsed = JSON.parse(raw);
    const notes = Object.entries(parsed).map(([language, text]) => ({
      language,
      text: String(text).replace(/\r\n/g, '\n').trim(),
    }));
    validateReleaseNotes(notes);
    return notes;
  }

  // Parse markdown headings like: ### English (`en-US`) followed by ```text ... ```
  const regex = /###\s+[^\r\n]*?\(`([^`]+)`[^\r\n]*?\)\r?\n```text\r?\n([\s\S]*?)\r?\n```/g;
  const notes = [];
  const seen = new Set();
  let m;
  while ((m = regex.exec(raw)) !== null) {
    const rawCode = m[1].trim().toLowerCase();
    const language = LOCALE_HEADING_MAP[rawCode] || m[1].trim();
    const text = m[2].replace(/\r\n/g, '\n').trim();
    if (!seen.has(language)) {
      seen.add(language);
      notes.push({ language, text });
    }
  }

  if (notes.length === 0) {
    throw new Error(
      `No localized \`\`\`text release-note blocks found in ${notesPath}. Expected headings like: ### English (\`en-US\`)`
    );
  }
  validateReleaseNotes(notes);
  return notes;
}

export function validateReleaseNotes(notes) {
  const errors = [];
  for (const item of notes) {
    if (!item.text || item.text.length === 0) {
      errors.push(`${item.language}: release note is empty`);
    } else if (item.text.length > MAX_RELEASE_NOTE_CHARS) {
      errors.push(
        `${item.language}: ${item.text.length} UTF-16 chars exceeds Google Play's ${MAX_RELEASE_NOTE_CHARS}-char limit`
      );
    }
  }
  if (errors.length > 0) {
    throw new Error(`Release notes validation failed:\n  - ${errors.join('\n  - ')}`);
  }
}

function base64UrlEncode(input) {
  const buf = Buffer.isBuffer(input) ? input : Buffer.from(input, 'utf8');
  return buf.toString('base64').replace(/=/g, '').replace(/\+/g, '-').replace(/\//g, '_');
}

function loadServiceAccount(keyPath) {
  if (!fs.existsSync(keyPath)) {
    throw new Error(
      `Service account JSON not found at: ${keyPath}\n` +
      `Set GOOGLE_PLAY_SERVICE_ACCOUNT_JSON or follow .agents/skills/google-play-publisher/docs/SETUP_SERVICE_ACCOUNT.md`
    );
  }
  const sa = JSON.parse(fs.readFileSync(keyPath, 'utf8'));
  if (!sa.client_email || !sa.private_key) {
    throw new Error(`Invalid service account JSON at ${keyPath}: missing client_email or private_key`);
  }
  return sa;
}

async function getAccessToken(serviceAccount) {
  const now = Math.floor(Date.now() / 1000);
  const header = base64UrlEncode(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
  const claim = base64UrlEncode(
    JSON.stringify({
      iss: serviceAccount.client_email,
      scope: PUBLISHER_SCOPE,
      aud: OAUTH_TOKEN_URL,
      iat: now,
      exp: now + 3600,
    })
  );
  const unsignedJwt = `${header}.${claim}`;
  const signer = crypto.createSign('RSA-SHA256');
  signer.update(unsignedJwt);
  const signature = base64UrlEncode(signer.sign(serviceAccount.private_key));
  const assertion = `${unsignedJwt}.${signature}`;

  const res = await fetch(OAUTH_TOKEN_URL, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  const data = await res.json();
  if (!res.ok || !data.access_token) {
    throw new Error(`OAuth token exchange failed (${res.status}): ${JSON.stringify(data)}`);
  }
  return data.access_token;
}

async function playApi(url, { method = 'GET', token, body, contentType = 'application/json' }) {
  const headers = { Authorization: `Bearer ${token}` };
  if (contentType && body !== undefined) {
    headers['Content-Type'] = contentType;
  }
  const res = await fetch(url, {
    method,
    headers,
    body:
      body === undefined
        ? undefined
        : contentType === 'application/json'
          ? JSON.stringify(body)
          : body,
  });
  const text = await res.text();
  let parsed = null;
  try {
    parsed = text ? JSON.parse(text) : null;
  } catch {
    parsed = { raw: text };
  }
  if (!res.ok) {
    const msg = parsed?.error?.message || text || `HTTP ${res.status}`;
    throw new Error(`Google Play API error (${method} ${res.status}): ${msg}`);
  }
  return parsed;
}

async function queryHighestVersionCode(packageName, token) {
  const edit = await playApi(`${API_BASE}/applications/${encodeURIComponent(packageName)}/edits`, {
    method: 'POST',
    token,
    body: {},
  });
  const editId = edit.id;
  try {
    const tracksRes = await playApi(
      `${API_BASE}/applications/${encodeURIComponent(packageName)}/edits/${editId}/tracks`,
      { token }
    );
    let highest = 0;
    const byTrack = {};
    for (const track of tracksRes.tracks || []) {
      const codes = [];
      for (const rel of track.releases || []) {
        for (const vc of rel.versionCodes || []) {
          const n = Number(vc);
          if (!Number.isNaN(n)) {
            codes.push(n);
            if (n > highest) highest = n;
          }
        }
      }
      byTrack[track.track] = codes.sort((a, b) => b - a);
    }
    return { highestVersionCode: highest, byTrack };
  } finally {
    // Discard read-only inspection edit
    await playApi(
      `${API_BASE}/applications/${encodeURIComponent(packageName)}/edits/${editId}`,
      { method: 'DELETE', token }
    ).catch(() => {});
  }
}

async function publishRelease(opts) {
  const version = readPubspecVersion(opts.pubspec);
  const releaseNotes = parseReleaseNotes(opts.notes);

  if (!opts.checkVersion) {
    if (!fs.existsSync(opts.aab)) {
      throw new Error(`Signed AAB not found at: ${opts.aab}`);
    }
  }
  const aabStats = fs.existsSync(opts.aab) ? fs.statSync(opts.aab) : null;

  const trackReleasePayload = {
    name: version.releaseName,
    versionCodes: [String(version.versionCode)],
    status: opts.status,
    releaseNotes,
    ...(opts.status === 'inProgress' ? { userFraction: opts.rollout } : {}),
  };

  if (opts.dryRun) {
    const keyExists = fs.existsSync(opts.keyPath);
    const summary = {
      mode: 'dry-run',
      packageName: opts.packageName,
      version,
      aab: aabStats
        ? { path: opts.aab, sizeMB: Number((aabStats.size / (1024 * 1024)).toFixed(2)) }
        : null,
      track: opts.track,
      status: opts.status,
      serviceAccountConfigured: keyExists,
      serviceAccountPath: opts.keyPath,
      releaseNotes: releaseNotes.map((n) => ({
        language: n.language,
        chars: n.text.length,
        limit: MAX_RELEASE_NOTE_CHARS,
      })),
      trackPayloadPreview: {
        track: opts.track,
        releases: [trackReleasePayload],
      },
    };
    if (opts.json) {
      console.log(JSON.stringify(summary, null, 2));
    } else {
      console.log('=== Google Play Publisher (DRY RUN) ===');
      console.log(`Package:  ${summary.packageName}`);
      console.log(`Version:  ${version.versionName} (versionCode ${version.versionCode})`);
      console.log(`AAB:      ${summary.aab.path} (${summary.aab.sizeMB} MB)`);
      console.log(`Track:    ${opts.track} | Status: ${opts.status}`);
      console.log(`Auth Key: ${keyExists ? 'FOUND' : 'MISSING'} (${opts.keyPath})`);
      console.log('Localized Release Notes (validated <= 500 UTF-16 chars):');
      for (const n of summary.releaseNotes) {
        console.log(`  - ${n.language.padEnd(6)} : ${n.chars}/${n.limit} chars`);
      }
      console.log('\nDry run passed! Ready for live upload once service account key is configured.');
    }
    return summary;
  }

  const sa = loadServiceAccount(opts.keyPath);
  const token = await getAccessToken(sa);

  if (opts.checkVersion) {
    const info = await queryHighestVersionCode(opts.packageName, token);
    const out = {
      packageName: opts.packageName,
      localVersion: version,
      googlePlayHighestVersionCode: info.highestVersionCode,
      recommendedNextVersionCode: Math.max(info.highestVersionCode, version.versionCode) + 1,
      conflict: version.versionCode <= info.highestVersionCode,
      tracks: info.byTrack,
    };
    if (opts.json) {
      console.log(JSON.stringify(out, null, 2));
    } else {
      console.log(`Package: ${opts.packageName}`);
      console.log(`Local pubspec.yaml: ${version.versionName}+${version.versionCode}`);
      console.log(`Google Play highest versionCode: ${info.highestVersionCode}`);
      console.log(`Track versionCodes: ${JSON.stringify(info.byTrack)}`);
      if (out.conflict) {
        console.log(`CONFLICT: Local versionCode ${version.versionCode} <= ${info.highestVersionCode}. Bump to >= ${info.highestVersionCode + 1}.`);
      } else {
        console.log(`OK: Local versionCode ${version.versionCode} is newer than Google Play (${info.highestVersionCode}).`);
      }
    }
    return out;
  }

  // Live Publish Flow (Android Publisher API v3 Edit Transaction)
  if (!opts.json) {
    console.log(`1/5 Authenticating as ${sa.client_email}...`);
  }
  const edit = await playApi(`${API_BASE}/applications/${encodeURIComponent(opts.packageName)}/edits`, {
    method: 'POST',
    token,
    body: {},
  });
  const editId = edit.id;

  try {
    if (!opts.json) {
      const sizeMB = (aabStats.size / (1024 * 1024)).toFixed(2);
      console.log(`2/5 Uploading AAB (${sizeMB} MB) to edit ${editId}...`);
    }
    const aabBytes = fs.readFileSync(opts.aab);
    const uploadRes = await playApi(
      `${UPLOAD_BASE}/applications/${encodeURIComponent(opts.packageName)}/edits/${editId}/bundles?uploadType=media`,
      {
        method: 'POST',
        token,
        body: aabBytes,
        contentType: 'application/octet-stream',
      }
    );
    const uploadedVersionCode = Number(uploadRes.versionCode);

    if (!opts.json) {
      console.log(
        `3/5 Assigning versionCode ${uploadedVersionCode} to track "${opts.track}" (${opts.status}) with ${releaseNotes.length} language release notes...`
      );
    }
    const finalRelease = {
      ...trackReleasePayload,
      versionCodes: [String(uploadedVersionCode)],
    };
    await playApi(
      `${API_BASE}/applications/${encodeURIComponent(opts.packageName)}/edits/${editId}/tracks/${encodeURIComponent(opts.track)}`,
      {
        method: 'PUT',
        token,
        body: {
          track: opts.track,
          releases: [finalRelease],
        },
      }
    );

    if (!opts.json) {
      console.log(`4/5 Validating edit ${editId} with Google Play...`);
    }
    await playApi(
      `${API_BASE}/applications/${encodeURIComponent(opts.packageName)}/edits/${editId}:validate`,
      { method: 'POST', token }
    );

    if (!opts.json) {
      console.log(`5/5 Committing edit ${editId}...`);
    }
    const commitRes = await playApi(
      `${API_BASE}/applications/${encodeURIComponent(opts.packageName)}/edits/${editId}:commit`,
      { method: 'POST', token }
    );

    const result = {
      status: 'committed',
      editId: commitRes.id || editId,
      packageName: opts.packageName,
      versionName: version.versionName,
      versionCode: uploadedVersionCode,
      track: opts.track,
      releaseStatus: opts.status,
      languagesUploaded: releaseNotes.map((n) => n.language),
    };
    if (opts.json) {
      console.log(JSON.stringify(result, null, 2));
    } else {
      console.log('\nSUCCESS: Uploaded & committed release to Google Play!');
      console.log(`  Package:   ${result.packageName}`);
      console.log(`  Version:   ${result.versionName} (versionCode ${result.versionCode})`);
      console.log(`  Track:     ${result.track} (${result.releaseStatus})`);
      console.log(`  Languages: ${result.languagesUploaded.join(', ')}`);
    }
    return result;
  } catch (err) {
    // Clean up failed edit transaction
    await playApi(
      `${API_BASE}/applications/${encodeURIComponent(opts.packageName)}/edits/${editId}`,
      { method: 'DELETE', token }
    ).catch(() => {});
    throw err;
  }
}

function printHelp() {
  console.log(`Rafiqy Google Play Publisher Agent (Android Publisher API v3)

Usage:
  node .agents/skills/google-play-publisher/scripts/publish_google_play.mjs [options]

Options:
  --track <track>                            Play track: internal, alpha (Closed testing), beta, production, or custom closed track name (default: internal)
  --status <draft|completed|inProgress>      Release status (default: draft)
  --rollout <0.01..0.99>                     Fraction when --status inProgress
  --aab <path>                               Signed .aab path
  --notes <path>                             GOOGLE_PLAY_LISTING.md or JSON file
  --package <id>                             Package ID (default: com.umrahduas.umrah_duas)
  --key <path>                               Service account JSON key (or env GOOGLE_PLAY_SERVICE_ACCOUNT_JSON)
  --check-version                            Check Google Play highest versionCode before building
  --dry-run                                  Validate version, .aab, and all localized release notes safely
  --json                                     Output JSON summary
`);
}

// Run when invoked directly via CLI
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  try {
    const opts = parseArgs(process.argv.slice(2));
    if (opts.help) {
      printHelp();
      process.exit(0);
    }
    await publishRelease(opts);
  } catch (err) {
    console.error(`ERROR: ${err.message}`);
    process.exit(1);
  }
}
