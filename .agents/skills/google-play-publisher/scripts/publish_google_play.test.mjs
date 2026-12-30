import assert from 'node:assert/strict';
import path from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';

import {
  parseReleaseNotes,
  readPubspecVersion,
  validateReleaseNotes,
} from './publish_google_play.mjs';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const REPO_ROOT = path.resolve(__dirname, '..', '..', '..', '..');

test('readPubspecVersion parses versionName and versionCode cleanly', () => {
  const v = readPubspecVersion(path.join(REPO_ROOT, 'flutter_app', 'pubspec.yaml'));
  assert.match(v.versionName, /^\d+\.\d+\.\d+$/);
  assert.ok(Number.isInteger(v.versionCode) && v.versionCode > 0);
  assert.equal(v.releaseName, `${v.versionName} (${v.versionCode})`);
});

test('parseReleaseNotes extracts all 4 Rafiqy locales under 500 UTF-16 chars', () => {
  const notes = parseReleaseNotes(
    path.join(REPO_ROOT, 'play_store_kit', 'GOOGLE_PLAY_LISTING.md')
  );
  const langs = notes.map((n) => n.language);
  assert.deepEqual(langs, ['en-US', 'ar', 'ur', 'id']);
  for (const note of notes) {
    assert.ok(note.text.length > 40, `${note.language} note unexpectedly short`);
    assert.ok(note.text.length <= 500, `${note.language} exceeds 500 UTF-16 chars`);
  }
});

test('validateReleaseNotes rejects notes exceeding 500 UTF-16 chars', () => {
  assert.throws(
    () => validateReleaseNotes([{ language: 'en-US', text: 'a'.repeat(501) }]),
    /501 UTF-16 chars exceeds Google Play's 500-char limit/
  );
});
