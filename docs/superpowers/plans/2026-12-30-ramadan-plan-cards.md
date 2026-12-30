# Ramadan Plan and Cards Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A Ramadan preparation and daily plan, ayah images with a lock screen, and greeting cards.

**Architecture:** `RamadanPlan` (state) holds ticks by day and by year; `models/ramadan_task.dart` decides which lines a day has. One `CardStudio` page draws a `CardContent` on a `CardBackdrop`; the ayah and greeting pages only supply content. Three small platform changes: an optional pixel ratio for the PNG, `setLockScreen` on Android, and nothing on iPhone.

**Tech Stack:** Flutter 3.50.4, shared_preferences, the existing `com.umrahduas/native_android` channel.

**Spec:** `docs/superpowers/specs/2026-12-30-ramadan-plan-cards-design.md`

## Global Constraints

- Colours only from `AppThemeTokens` / `Gilt`; icons only `RafikIcons.*`; headings `AppThemes.heading`.
- Every text in all nine `app_*.arb` files. New keys go after `khatmaTodayDone`, away from the file's end, where parallel branches add theirs.
- No streaks, scores or "missed". Quran text is never altered or cut; the publisher stays under a meaning.
- Must fit 320 dp in Arabic, Urdu and Indonesian.
- Shared files (`today_tab.dart`, `app_controller.dart`, `ayah_sheet.dart`) get the smallest change that works.

## Review Focus

- A very long ayah (2:282) with its meaning: no cut text and no overflow. (Task 3)
- Ramadan at the day edges: evening before day 1, day 29 and day 30, after a Hijri correction. (Task 1)
- Damaged or older saved plan data: opens empty, never crashes. (Task 1)
- Large system text: the card itself must not change, the page around it must still fit. (Tasks 2, 3)
- The lock screen call failing (phone policy, web, iPhone): the user is told and nothing else changes. (Task 3)

---

### Task 1: What a day holds, and the saved ticks

**Files:** Create `lib/models/ramadan_task.dart`, `lib/state/ramadan_plan.dart`, `test/ramadan_plan_test.dart`; modify `lib/services/ramadan.dart` (`noticeDays = 60`), `lib/services/app_backup.dart`, `lib/state/app_controller.dart` (field, two loads, dispose), all `app_*.arb`.

**Interfaces — Produces:**
- `enum RamadanTask` with `bool once`, `IconData icon`, `String title(l10n)`, `String? note(l10n)`, `List<String> sources(l10n)`; `static List<RamadanTask> daily(int day, {required bool voluntaryFast})`; `static List<RamadanTask> before` ; `static List<RamadanTask> closing(int day)`.
- `class RamadanPlan extends ChangeNotifier`: `load()`, `bool isDone(String id, DateTime day)`, `toggle(String id, DateTime day)`, `bool isDoneOnce(String id, int hijriYear)`, `toggleOnce(...)`, `List<OwnTask> own` (`{String id, String text}`), `addOwn(String)`, `removeOwn(String id)`.

- [ ] Write tests: `daily(1..19)` has no qadr; `daily(20)` and `daily(29)` have it, `daily(30)` does not; night prayer on days 0 to 29 only; `closing(26)` empty, `closing(27)` and `closing(30)` give zakat; no voluntary fast on days 0 and -1 even when asked, but on -2; ticks survive a reload; a tick of one day is not on the next; `toggleOnce` for 1448 is not set for 1449; damaged JSON, wrong types and a list instead of a map load empty; removing an own line removes its ticks; blank own text is refused and long text is cut at 80 characters.
- [ ] Run `flutter test test/ramadan_plan_test.dart`; expected: fails to compile.
- [ ] Implement, add `'rafik_ramadan_plan_v1': SettingType.text` to the backup.
- [ ] Run it with `test/app_backup_test.dart test/languages_test.dart test/ramadan_test.dart`; expected: all pass. Commit.

### Task 2: The plan on screen

**Files:** Create `lib/screens/ramadan_plan_view.dart`; modify `lib/screens/ramadan_screen.dart` (switch, card), `test/ramadan_plan_test.dart`.

**Interfaces — Consumes:** Task 1. **Produces:** `RamadanScreen({controller, bool plan = false, DateTime Function()? clock})`, `RamadanPlanView({controller, now, onTimetable})`.

- [ ] Write widget tests in en, id, ur (320×640) and ar (360×740): before the month both groups show and a tick is saved; on day 5 (injected clock) the 30 moons show, day 3 can be opened and ticked, day 6 can't; add and remove an own line; text scale 1.6 does not overflow.
- [ ] Run; expected: fails (no `plan` parameter).
- [ ] Implement. Links: prayers → `PrayerTrackerScreen`; Quran → khatma's next ayah, or the day's juz; adhkar → `onNavigateToTab`; iftar dua → `'fasting'`, only listed when `sectionCount(DuaSection.fasting) > 0`; reading plan → `KhatmaSheet`; times → the other view.
- [ ] Run; expected: pass. Commit.

### Task 3: Card studio and ayah images

**Files:** Create `lib/models/card_backdrop.dart`, `lib/widgets/card_canvas.dart`, `lib/screens/card_studio.dart`, `lib/screens/ayah_card_screen.dart`, `test/card_studio_test.dart`, `assets/images/cards/*.webp`; modify `lib/widgets/share_image.dart`, `lib/widgets/ayah_sheet.dart` (remove `AyahImageSheet`), `lib/services/android_widget_reminder_service.dart`, `MainActivity.kt`, `AndroidManifest.xml` (`SET_WALLPAPER`), `pubspec.yaml`, `assets/licenses/photos.txt`, `test/quran_test.dart`.

**Interfaces — Produces:**
- `enum CardBackdrop { cloth, marble, kaaba, stars, lanterns, dunes, mist, sea, fajr, dhuhr, asr, maghrib, isha }`; `String? asset`; `bool light`; `String label(l10n)`.
- `enum CardShape { square, story, lockScreen }`.
- `class CardContent { String main; TextStyle Function(double size) mainStyle; String? body; AppLang? bodyLang; String? title; String? credit; }`
- `class CardLayout { double scale; double height; bool body; }` and `static CardLayout? CardLayout.fit(CardContent, CardShape, {required double lockAspect, required double wanted})`, null when it can't be a lock screen.
- `CardStudio({title, filename, content, shapes, backdrop, extra, bodySwitch})`.
- `AndroidWidgetReminderService.setLockScreen(Uint8List png) → Future<bool>`; `boundaryPng(GlobalKey, {double? pixelRatio}) → Future<Uint8List?>`.

- [ ] Write tests: `fit` for 112:1 keeps the wanted size; 2:282 square is taller than 360 at the smallest size; 2:282 on the lock screen is null; an ayah that fits only without its meaning returns `body: false`; the laid-out card never overflows for 1:1, 2:255, 2:282 in every shape; the lock screen button asks first, then sends a PNG as wide as the phone; a failed call shows the message; every backdrop's file exists and is named in `photos.txt`.
- [ ] Run; expected: fails to compile. Implement. Run with `test/quran_test.dart`; expected: pass. Commit.

### Task 4: Greeting cards

**Files:** Create `lib/models/greeting.dart`, `lib/screens/greeting_card_screen.dart`, `test/greeting_test.dart`; modify `today_tab.dart` (one row), `ramadan_plan_view.dart` (one row).

**Interfaces — Produces:** `enum Greeting { ramadan, eidFitr, eidAdha, hajj, umrah, friday, thanks }` with `String headline`, `List<String> messages(l10n)`, `CardBackdrop backdrop`, `static Greeting forDay(HijriDate, int weekday)`.

- [ ] Write tests: 20 Sha'ban and 10 Ramadan → ramadan; 28 Ramadan and 3 Shawwal → eidFitr; 10 Dhul Hijjah → eidAdha; 1 Dhul Hijjah → hajj; a Friday in Safar → friday; a Tuesday in Safar → thanks; the page fits 320 dp in ar, ur and id; a rewritten message and a name are on the card; changing the occasion replaces an untouched message but keeps a rewritten one.
- [ ] Run; expected: fails. Implement. Run; expected: pass. Commit.

### Task 5: Whole-app check

- [ ] `flutter analyze` clean; whole test suite passes, split into parallel parts.
- [ ] Android debug build compiles with the new Kotlin.
- [ ] Web build, screenshots in English, Arabic dark and Urdu at 320 dp; look at each and fix what is wrong.
- [ ] Update `DESIGN.md`; restore `pubspec.lock` and `analysis_options.yaml`; open the pull request.
