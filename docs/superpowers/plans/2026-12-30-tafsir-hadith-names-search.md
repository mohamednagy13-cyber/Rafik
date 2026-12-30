# Tafsir, hadith, 99 Names and search Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Offline tafsir, hadith library, the 99 Names, and one search over everything in the app.

**Architecture:** Texts ship as assets, one JSON value per line, so a book opens fast and only what is shown is decoded. Each feature has a model, a screen and a test. Search asks each source for hits and draws them in groups.

**Tech Stack:** Flutter 3.50.4, no new packages; Python import tools.

**Spec:** docs/superpowers/specs/2026-12-30-tafsir-hadith-names-search-design.md

## Global Constraints

- Published texts unchanged; publisher, site and version shown wherever they are read.
- Our own meanings hidden in release builds until approved (`kGuidanceDrafts`).
- Every new interface text in all nine arb files; `RafikIcons`, never `Icons`; colours only from tokens or `Gilt`.
- Fits 320 dp in every language; touch targets at least 48 dp.
- Revert `analysis_options.yaml` and `pubspec.lock` before each commit.

## Review Focus

- The tafsir file is missing or damaged: the ayah stays readable and the page says so (Task 1).
- A search of one letter, only spaces, or vowel signs alone: no results and no crash (Task 3).
- Words that match draft content in a release build: not found (Tasks 2, 3).
- Results of an older, slower search arriving after a newer one: dropped (Task 3).
- A saved hadith that a later version of the library no longer has: skipped (Task 4).

---

### Task 1: Tafsir

**Files:** Create `tool/import_tafsir.py`, `assets/data/quran/tafsir/*.txt`, `lib/models/tafsir.dart`, `lib/screens/tafsir_screen.dart`, `test/tafsir_test.dart`. Modify `lib/state/quran_library.dart`, `lib/widgets/ayah_sheet.dart`, `pubspec.yaml`, arb files.

**Interfaces — Produces:** `enum TafsirBook {ar,id,tr,fr,bn,hi; key, lang, title, publisher; static forLang(AppLang) -> TafsirBook}` (Arabic where the language has none); `class LineBook { static parse(String key, String raw); String version; String text(int index) }`; `Future<LineBook> loadTafsir(String key)`; `QuranLibrary.tafsirFor(AppLang) / setTafsir(TafsirBook)`; `TafsirScreen({controller, quran, ayah})`.

- [ ] Test: every shipped file has 6,236 texts and a version, none empty but the word meanings; `forLang(en) == ar`; a file short of a line throws `FormatException`.
- [ ] Test: from the ayah sheet the row opens the page with the ayah's tafsir and credit; Next moves one ayah and stops at 114:6; choosing a book is remembered; a missing file shows the ayah and `meaningMissing`.
- [ ] Run, see them fail, implement, run again, commit.

### Task 2: 99 Names

**Files:** Create `assets/data/names.json`, `lib/models/divine_names.dart`, `lib/screens/names_screen.dart`, `content_review/export_names_sheet.py`, `content_review/import_names_review.py`, `test/names_test.dart`. Modify `lib/screens/duas_home.dart`, `REVIEWER_GUIDE.md`.

**Interfaces — Produces:** `class DivineName {int number; String arabic, latin; AyahRef? ayah; bool inWords; String meaning(AppLang); bool approvedIn(AppLang)}`; `class DivineNames {static Future<DivineNames> load(); List<DivineName> all; bool visibleIn(AppLang, {bool drafts})}`; `NamesScreen({controller})`, `NameScreen({controller, names, index})`.

- [ ] Test: 99 distinct names, each with nine meanings; where `inWords`, the plain ayah contains the name; without drafts nothing is visible until every line is approved, and editing a meaning cancels it.
- [ ] Test: the Duas home opens the grid; a name opens its page with the ayah; the grid fits 320 dp in all languages.
- [ ] Run, see them fail, implement, run again, commit.

### Task 3: One search

**Files:** Create `lib/services/app_search.dart`, `lib/services/app_places.dart`, `lib/screens/search_screen.dart`, `test/search_test.dart`. Modify `lib/screens/home_screen.dart`, `lib/screens/quran_tab.dart`, `lib/screens/duas_home.dart`, `lib/state/app_controller.dart` (one public method for matching duas).

**Interfaces — Consumes:** `DivineNames`. **Produces:** `enum SearchKind {place, sura, ayah, meaning, dua, hadith, name, guide}`; `class SearchHit {kind, title, detail, detailLang, icon, void Function(BuildContext) open}`; `class AppSearch { AppSearch(controller, lang); Future<void> prepare(); Map<SearchKind, List<SearchHit>> run(String query) }`; `SearchScreen({controller, query = ''})`.

- [ ] Test: "qibla" finds the compass; "fatiha" the surah; "الرحمن" ayat with and without vowel signs; "mercy" the meaning; "travel" duas; "tawaf" guide steps; one letter, spaces and "ًٌ" nothing.
- [ ] Test: with drafts off no Name or guidance topic is found.
- [ ] Test: the header button opens it; typing shows groups; "Show all" lists the rest; a dua opens on its card; an ayah opens the reader; no result says so; fits 320 dp in all languages.
- [ ] Run, see them fail, implement, run again, commit.

### Task 4: Hadith library

**Files:** Create `tool/import_hadeethenc.py`, `assets/data/hadith/*.txt`, `lib/models/hadith.dart`, `lib/state/hadith_library.dart`, `lib/screens/hadith_screens.dart`, `test/hadith_test.dart`. Modify `lib/screens/duas_home.dart`, `lib/services/app_search.dart`, `lib/services/app_backup.dart` if it lists keys.

**Interfaces — Produces:** `class Hadith {int id; String title, text, attribution, grade, explanation; List<String> lessons, categories}`; `class HadithBook {static Future<HadithBook> load(AppLang); List<HadithTopic> topics; Hadith? byId(int); List<Hadith> search(String)}`; `HadithLibrary` (saved ids, `hadith_saved_v1`).

- [ ] Test: each language file parses, every topic has its number of hadiths, every hadith has text, attribution and grade.
- [ ] Test: home to topic to hadith and back; save shows it under Saved; an unknown saved id is skipped; the source link; search finds a hadith by a word of its text; fits 320 dp in all languages.
- [ ] Run, see them fail, implement, run again, commit.

### Task 5: Finish

- [ ] Licence texts in `assets/licenses`, `DESIGN.md`, `PRODUCT.md`.
- [ ] Whole test suite passes; `flutter analyze` is clean; screenshots by day and by night, in Arabic and English.
- [ ] Review of the whole branch, then the pull request.
