# Memorization and Worship Days Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Quran memorization planner with review, and worship days with a palm that grows.

**Architecture:** Two `ChangeNotifier` stores with pure rules (`HifzPlan`, `WorshipLog`), owned by `AppController`, each saved as one JSON string. New screens in new files; shared files get one insertion each because three other branches change them too.

**Tech Stack:** Flutter 3.44.9, shared_preferences, CustomPainter. No new packages.

**Spec:** docs/superpowers/specs/2026-12-30-memorization-worship-design.md

## Global Constraints

- Every text in all nine `app_*.arb` files. Icons only from `RafikIcons`. Colours only from `AppThemeTokens` and `Gilt`.
- Quran text only from `QuranWriting`, never altered.
- Touch targets at least 48 dp; every screen fits 320 dp, right to left too.
- Every new setting is in `AppBackup.keys`.
- `flutter pub get` rewrites `analysis_options.yaml`/`pubspec.lock`: do not commit that.

## Review Focus

- Weeks without opening the app: one day's review stays limited, no backlog (Task 1).
- Knowing 30 juz already: review is spread, nothing new is offered, no crash (Task 1).
- Between midnight and Fajr: deeds belong to the day before (Task 2).
- Damaged or hand-edited saved data: what can't be read is dropped (Tasks 1, 2).
- Leaving practice while the recitation repeats: it stops (Task 4).

---

### Task 1: The memorization plan

**Files:** Create `lib/models/hifz.dart`, `lib/state/hifz_plan.dart`; Test `test/hifz_test.dart`

**Interfaces — Produces:**
- `enum HifzOrder { forward, backward }`, `HifzGoal({int from, int to, HifzOrder order})`, `HifzPiece({int from, int to, int step, DateTime due})`; positions are inclusive indexes among all ayat
- `HifzMeasure.of(Quran)`, `.pages(int from, int to) -> double`
- `HifzPlan`: `goal`, `size` (quarters of a page: 1, 2, 4, 8), `pieces`, `load()`, `start(HifzGoal, int size)`, `stop()`, `knows(int)`, `known(from, to) -> int`, `next(Quran) -> ({int from, int to})?`, `learned(Quran, from, to, DateTime today)`, `review(Quran, today) -> List<HifzPiece>`, `waiting(Quran, today) -> int`, `reviewed(Quran, HifzPiece, bool well, today)`, `addKnown(Quran, from, to, today)`, `forget(from, to)`, `newDone(today) -> bool`, `daysLeft(Quran) -> int`, `void Function()? onPractised`

- [ ] Write the tests: portion stays in one surah and holds one ayah at least; backward order starts at An-Nas; short remainder is taken; intervals 1, 3, 7, 14, 30, 60, 60; not well returns to 1 day; one day's review limited after 60 days away; addKnown of all 30 juz leaves no next and spreads review; forget clips pieces; saved and read back; damaged data dropped
- [ ] Run `flutter test test/hifz_test.dart`, expect failure (missing files)
- [ ] Implement; run again, expect all pass; commit

### Task 2: Worship days

**Files:** Create `lib/state/worship_log.dart`; Modify `lib/state/prayer_log.dart` (add `Iterable<DateTime> get markedDays`); Test `test/worship_test.dart`

**Interfaces — Produces:** `enum Deed { prayers, quran, adhkar, tasbih, kindness }`; `WorshipLog(PrayerLog)` with `on(day) -> Set<Deed>`, `record(day, deed)`, `toggle(day, deed)`, `streak(today)`, `longest(today)`, `daysInAll`, `total`, `showCard`, `setShowCard(bool)`; `Palm.of(int total)` with `growth` 0..1, `finished`, `stage` 0..5

- [ ] Tests: a row through yesterday stands while today is open; a gap ends it and `longest` keeps it; a day off bridges but does not count; prayers only when all five; `Palm.of(300)` is full grown, `Palm.of(301)` is one finished and a seedling; damaged data dropped
- [ ] Fail, implement, pass, commit

### Task 3: Wire into the app

**Files:** Modify `lib/state/app_controller.dart`, `lib/state/quran_progress.dart` (`onRead`), `lib/state/tasbih_counter.dart` (`onCount`), `lib/services/app_backup.dart`, `lib/l10n/app_*.arb`; Test `test/worship_test.dart`

**Interfaces — Produces:** `AppController.hifz`, `.worship`, `.worshipDay`

- [ ] Tests: marking a place read, the 33rd tasbih, the end of an adhkar set and a learned portion each tick today's deed; opening the app ticks nothing; backup test passes
- [ ] Fail, implement with all nine languages, pass, commit

### Task 4: Memorization screens

**Files:** Create `lib/screens/hifz_screen.dart`, `lib/screens/hifz_practice_screen.dart`, `lib/widgets/hifz_sheets.dart`, `lib/widgets/hifz_card.dart`; Modify `lib/screens/quran_tab.dart`, `lib/screens/today_tab.dart`; Test `test/hifz_test.dart`

- [ ] Tests: start a plan from the Quran tab, learn a portion, it is gone from new and due tomorrow; hidden mode hides from screen readers and a touch shows; fits 320 dp in ar, en, ur
- [ ] Fail, implement, pass, commit

### Task 5: The palm and worship screens

**Files:** Create `lib/widgets/palm.dart`, `lib/widgets/worship_card.dart`, `lib/screens/worship_screen.dart`; Modify `lib/screens/today_tab.dart`; Test `test/worship_test.dart`

- [ ] Tests: ticking a deed updates row and palm; prayers row opens the tracker; card hides with the switch; fits 320 dp in ar, en, ur
- [ ] Fail, implement, pass, commit

### Task 6: Rules, screenshots, whole suite

**Files:** Modify `DESIGN.md`, `PRODUCT.md`

- [ ] Update both, render every screen day and night, English and Arabic, and look at them
- [ ] `flutter analyze` clean; `flutter test` has no failure that main does not have; commit; review; pull request
