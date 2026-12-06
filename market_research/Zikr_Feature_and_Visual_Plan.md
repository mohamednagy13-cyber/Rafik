# Zikr: plan for all features and visual enhancements

## Context

The market survey, the 2027 plan and the visual-enhancements list are spread over several files, and you asked four new questions (Quran with tafseer, khatma, Ihram dressing visuals, fatwa links). This plan puts everything into one ordered list of releases so work can start item by item. Nothing is built until you approve.

Fixed dates: closed test needs 12 testers for 14 days (aim for 20 Dec), public by mid-January, **Ramadan ≈ early Feb 2027**, **Hajj ≈ mid-May 2027**. The religious reviewer is the main limit: anything marked **[R]** ships only after their approval.

## Answers to your questions (as decided)

| Question | Decision | Why |
|---|---|---|
| Quran + tafseer | **Arabic mushaf + khatma first**; translations and tafseer in Release 3 | Fits Ramadan; reuses the Alafasy audio already in the app. Translations and tafseer each need a licence check and add size |
| Khatma (خاتمة) | **Both**: khatma tracker, and the dua of completion shown when a khatma ends **[R]** | Strong Ramadan use; the dua wording and source are chosen by the reviewer |
| Ihram dressing | **Offline illustrations** **[R]** | Works in the Haram without signal; competitors use video/3D, drawings cost less |
| Fatwa links | **Reviewer picks 2–3 trusted sources per language**, opened as external links | App never hosts rulings; respects different madhabs |

The Quran reader reverses the survey's "not planned" item. Keep it light: no social features, no AI, one reciter.

## Release 1: launch (new closed-test build, by 12 Dec)

Already built, untested on phones: languages, native widgets/notifications in app language, Favorites fix, checklist, emergency numbers, way back, small-widget fix.

Visual fixes (all small). **1 to 4 done on 6 December 2026**; not yet tried on a phone.
1. Category sheet buttons ("Search", "Saved", "Wasiyya") break mid-word; "Ummah & Deceased" cut off → `lib/screens/home_screen.dart` (`_SakinaCategorySheet`): icon-above-text buttons with `FittedBox`, 2-line labels.
2. Unreadable "Locating..." button → `lib/screens/prayer_qibla_tab.dart`: keep emerald colours with a spinner instead of the disabled grey.
3. Dua section picker shown on all tabs → `home_screen.dart`: show it only when `_activeTab == 0`; other tabs show the tab title.
4. First-launch language choice → new `lib/screens/language_picker.dart`, shown once when `umrah_app_lang` is absent; uses `AppLang.values` / `controller.setLanguage` (`lib/state/app_controller.dart`).
5. Store graphic and screenshots with the name Zikr (you; I can render screenshots with the temporary golden-file test used today).

## Release 1.1: before Ramadan (end of January)

**Status on 6 December 2026.** Built and tested, not yet tried on a phone: the Quran reader, the khatma tracker (without the daily reminder), and visuals 5, 6 and 10. The other items wait for the reviewer. Not built yet: the daily khatma reminder.

| Item | Notes | Gate |
|---|---|---|
| **Quran reader (Arabic)**, done 6 Dec | New 5th bottom tab "Quran". Surah list, juz' index, reading view with Amiri font and size setting, per-ayah audio | Verified text source + licence |
| **Khatma tracker**, done 6 Dec except the reminder | Daily target (e.g. 1 juz'), last-read bookmark, progress by juz', optional daily reminder | — |
| **Khatma completion dua** | Shown when a khatma is finished. The completion screen is built and shows "May Allah accept it from you" until the reviewer gives the dua | **[R]** |
| Counter progress ring + round markers (visual 5), done 6 Dec | `lib/screens/haram_mode_tab.dart` | — |
| Tawaf/Sa'i dua under the counter (visual 6), done 6 Dec | Reuse `controller.activeRoundDua` and `DuaReadingCard` style | — |
| Quiet completion screen after 7 rounds / Umrah (visual 10), done 6 Dec | Reuse `AppStrings.doneSectionMessage` texts | — |
| Fatwa links screen | 4th button on the tools bar (`lib/widgets/pilgrim_tools_bar.dart`), list per language, opened via `openOrCopy` (`lib/widgets/pilgrim_sheet.dart`) | **[R]** chooses links |
| Ihram dressing illustrations | Men: izar, rida, idtiba' during Tawaf; women: short notes. Shown from the Miqat step of the guide and from the checklist "Ihram" item | **[R]** approves drawings + text |
| Miqat, Ihram prohibitions, women's notes, common mistakes | Extra guide content | **[R]** |

If the 12th tester joins after ~10 January, move the Quran items to Release 2 and keep only the counter and fatwa items here.

### Quran implementation

As built on 6 December 2026:
- **Text:** Tanzil's Uthmani and Simple Clean files (version 1.1), copied byte for byte with their copyright notice, in `assets/data/quran/`; `quran-meta.json` holds sura names, ayah counts, juz' starts and the 15 sajdas from Tanzil's metadata. The app credits Tanzil with a link to tanzil.net at the end of every sura. Tests check 6,236 ayat, 114 suras, the juz' starts and that every ayah matches the file.
- **Duas against the mushaf:** 91 duas cite an ayah range (73 in the Quran section). All match except `quran-38` (Maryam 19:4–5): it leaves out the start of ayah 5 without marking it and has «وَهَبْ» for «فَهَبْ». The reviewer note is in `content_review/dua_review_sheet.csv`; the dua text is unchanged.
- **State:** `QuranProgress` (`lib/state/quran_progress.dart`): bookmark, plan (start date, days), completed khatmas. "Behind" counts only past days; progress is measured in juz'.
- **Screens:** `lib/screens/quran_tab.dart` (khatma card, search, surah and juz' lists) and `quran_reader.dart` (opens at any ayah, recitation from an ayah, "I read up to here", save a sura's audio). The 5-tab bar fits 320 dp in all four languages.
- **Reminder:** not built yet.

Original plan:
- **Text:** Uthmani text from a verified source matching the King Fahd Complex Madinah mushaf (e.g. Tanzil, which requires verbatim copying with attribution). Never typed or edited by hand. Stored as `assets/data/quran/` JSON (≈1.5 MB), with surah names, ayah counts and juz' starts from the same source's metadata. A test compares the 73 Quran duas in `duas.json` with the mushaf text of the same ayat, which catches any difference both ways.
- **Audio:** reuse `DuaAudioService.everyAyahUrl` / `playAyah` and `AudioCacheStore` (`lib/services/audio_service.dart`, `audio_cache_io.dart`); add "download this surah" for offline use.
- **State:** `KhatmaStore` alongside `PilgrimStore` (`lib/services/pilgrim_store.dart`, same SharedPreferences pattern): bookmark (surah:ayah), start date, daily target, completed count.
- **Reminder:** add a `TYPE_KHATMA` to `AdhkarReminderReceiver.kt`, with texts in the four `res/values*/strings.xml` (same pattern as the morning reminder).
- **Screens:** `lib/screens/quran_tab.dart`, `quran_reader.dart`, `khatma_sheet.dart`; bottom bar in `home_screen.dart` gets a 5th item (check it still fits 320 dp in all four languages).
- **Texts:** new keys in `lib/l10n/app_*.arb`; surah names in four languages in a data file like `assets/data/card_labels.json`.

### Ihram illustrations

Vector drawings (SVG converted to Flutter `CustomPainter` or PNG at 3 densities) under `assets/images/ihram/`, captions in the ARB files. Shown in a sheet built on `PilgrimSheet` (`lib/widgets/pilgrim_sheet.dart`). Modest, faceless figures; reviewer signs off before release.

## Release 2: before Hajj (early April)

| Item | Gate |
|---|---|
| Madinah and Ziyarah guide | [R] |
| Separate Tamattu / Qiran / Ifrad paths (`lib/models/hajj_step.dart`) | [R] |
| Dua notes in EN/UR/ID (after Arabic approval) | [R] |
| Easy-reading mode: larger menus and buttons (visual 7) via a text-scale setting in `AppThemes` / `main.dart` | — |
| Guide as path (Umrah) and day timeline (Hajj) (visual 8) in `umrah_guide_tab.dart` | — |
| Tawaf direction and Sa'i route diagrams (visual 9) | [R] |
| Widget preview pictures in the "add widget" list (visual 11): `previewImage` / `previewLayout` in `res/xml/*_widget_info.xml` | — |
| Larger Arabic on the dua card on tall phones (visual 12) in `dua_reading_card.dart` | — |

Feature freeze late April; fixes only during Hajj.

## Release 3: after Hajj (June onwards)

Quran translations (EN/UR/ID, licence check each) and tafseer (Arabic Muyassar first), adhan notifications, Turkish/French/Bangla/Hindi/Malay, share-card designs (visual 13), Nastaliq for Urdu and Indo-Pak script (visual 14), tasbih/streaks, optional GPS Tawaf counting, iPhone version.

## Reviewer workload, in order of deadline

1. Dua sources/text/audio (`content_review/dua_review_sheet.csv`) and translations (`translation_review.csv`) — before public release.
2. Fatwa links per language; Ihram drawings; Miqat/women/mistakes text; khatma dua — by mid-January for Ramadan.
3. Madinah, Hajj types, diagrams, dua notes — by mid-March for Hajj.

## Verification (each item)

- `flutter analyze` clean and `flutter test` passing; new tests for each feature (pattern: `test/pilgrim_tools_test.dart` with fakes for sensors and storage).
- Layout checks at 320 dp in all four languages via `test/support/render_check.dart`; screenshots rendered with a temporary golden test and inspected, then deleted.
- Quran: automated comparison of the 73 dua ayat with the mushaf data; ayah count total 6,236; a reviewer reads a sample in the app.
- Android native changes: temporary Robolectric test as used today, then removed; debug APK build.
- Real-phone check by you or testers before each upload: calls, way back walk test, widgets, Quran audio offline, khatma reminder.
- Backup to `backups/<date>_<topic>/` before each change (no git yet), and a version-code increase for each Play upload.
