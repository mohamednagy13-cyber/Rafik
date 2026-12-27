# Design System — Rafik (رفيق): Al-Mataf Sunstone

<!-- impeccable:design-schema 1 -->

## Visual World & Thesis

**Al-Mataf Sunstone** replaces generic green-and-gold Islamic app clichés with the physical light and stone architecture of Makkah: cool sunlit Thassos marble (`#F2F4F3`) under a deep Haram teal-slate sanctuary crown (`#165E52`) by day, paired with Kaaba basalt night stone (`#0F1418`) and luminous sea-teal (`#38B2A0`) at Fajr and Isha.

- **Approved Comp:** `.impeccable/mocks/sunstone-opt2.png` (Option 2 · Sanctuary Header + Marble Sheet, paired with Kaaba Basalt Night from `.impeccable/mocks/sunstone-opt3.png`).
- **Direction Seed:** `2a88fa18` (`mode: operate`, Grounded #1 / Impeccable's Pick).
- **Source of Truth in Code:** `flutter_app/lib/theme/app_themes.dart`, `flutter_app/lib/screens/home_screen.dart`, `flutter_app/lib/widgets/rafik_nav_icons.dart`.

---

## Color Tokens (Sampled from Approved Comps)

### Light — Cool Thassos Marble Day (`AppThemeId.warmParchment`, default)

| Role | Token | Hex | Purpose |
| :--- | :--- | :--- | :--- |
| Sanctuary Header | `headerBg` | `#165E52` | Deep Haram teal-slate crown behind status bar & top strip |
| Header Controls | `headerSurface` | `#216E61` | Translucent header pills and circular icon buttons |
| Header Ink / Muted | `onHeader` / `onHeaderMuted` | `#FFFFFF` / `#CDE6E1` | Crisp white title & teal-tinted live prayer countdown |
| Sheet Ground | `canvas` | `#F2F4F3` | Cool Thassos marble main sheet (24px top radius) |
| Card Surface | `surface` | `#FEFEFE` | Clean marble cards with 1px stone borders |
| Elevated / Subtle | `surfaceElevated` / `surfaceSubtle` | `#E8EEEC` / `#EDF2F0` | Segmented toggles & inline containers |
| Primary Brand | `emerald` | `#165E52` | Active tabs, primary CTAs, completed route checks |
| Tonal Container | `emeraldSurface` / `onEmeraldSurface` | `#E5EFEE` / `#0E453C` | Material 3 nav pill & soft celadon chips |
| Focal Accent | `gold` / `goldStrong` | `#C3965B` / `#9E7238` | Warm sandstone active rings, Muadhin badge, Khatma track |
| Primary / Dua Ink | `textPrimary` / `textDua` | `#0F191C` / `#0B1416` | Maximum outdoor sunlight contrast |
| Secondary Ink | `textSecondary` | `#4E615E` | Teal-tinted slate (never neutral gray) |
| Stone Hairlines | `border` / `borderStrong` | `#D5DFDC` / `#B5C8C3` | Clean architectural seams |

### Dark — Kaaba Basalt Night (`AppThemeId.darkGold`, default dark)

| Role | Token | Hex | Purpose |
| :--- | :--- | :--- | :--- |
| Sanctuary Header | `headerBg` / `headerSurface` | `#0E2925` / `#163B36` | Deep basalt-teal crown for dim Fajr/Isha eyes |
| Sheet Ground | `canvas` | `#0F1418` | Kaaba basalt stone ground |
| Card Surface | `surface` / `surfaceElevated` | `#162127` / `#1D2C34` | Hairline-ruled basalt cards (zero drop shadows in dark) |
| Primary Brand | `emerald` / `emeraldSurface` | `#38B2A0` / `#133834` | Luminous sea-teal CTAs & deep teal nav pill |
| Focal Accent | `gold` / `goldStrong` | `#D7AE76` / `#EBD0A4` | Warm night sandstone active indicators & badges |
| Primary / Dua Ink | `textPrimary` / `textDua` | `#EEF4F3` / `#FFFFFF` | High-legibility night recitation typography |
| Secondary Ink | `textSecondary` | `#90ACA8` | Muted sea-slate secondary text |
| Stone Hairlines | `border` / `borderStrong` | `#24353D` / `#354D58` | Crisp 1px basalt card seams |

---

## Shell Architecture & Navigation

1. **Sanctuary Top Header (`HomeScreen`):**
   - Full-bleed `tokens.headerBg` behind Android transparent status bar (`Brightness.light` status bar icons in both Light and Dark modes).
   - Primary row: tab title (on an open dua section, a back button and the section's name), then the circular controls: translation cycle (Duas and Guide only, where it changes something), Light/Basalt Night toggle, Settings.
   - Live context strip (tap to open Prayer & Qibla): next prayer with its countdown in `FontFeature.tabularFigures()`, and the city. On the Prayer tab itself, where the countdown is already on the page, it shows the Hijri date and the city.
   - On Today the header also holds the **prayer day arc** (`PrayerDayArc`): five prayers on one arc, passed ones filled, the next one ringed, the sun (the moon at night) at the current time.
   - Behind it, and behind the next prayer card, stands the **mosque scene** (`MosqueScene`), drawn, not a photo. Each prayer has its own sky (`PrayerSky`), and the scene is always that of the prayer named in front of it: Fajr dawn in lavender and peach, Dhuhr clear blue with white clouds, Asr honey light, Maghrib violet to gold sunset, Isha a starry night with lamps lit. The upper half keeps white text above 4.5:1; the light gathers low, behind the mosque. The ground is the header teal, so it joins the sheet below.
2. **Curved Marble / Basalt Sheet:**
   - Rises smoothly with `24px` top corner radius (`tokens.canvas`), housing all 5 single-viewport tabs without nesting redundant outer chrome.
3. **Bespoke 5-Tab Bottom Navigation Bar (`RafikNavIcon`):**
   - Custom-painted 24×24 vector icons (`flutter_app/lib/widgets/rafik_nav_icons.dart`) with `1.65px` stroked inactive states and two-tone Haram-teal + warm sandstone active states inside a `16px`-radius celadon/deep-teal M3 indicator pill:
     1. **Today:** Sun rising over the horizon (`RafikNavIconKind.today`). The app opens here.
     2. **Quran:** Open Mushaf on Wooden Rahl Stand (`RafikNavIconKind.quran`)
     3. **Duas:** Cupped Supplication Hands (`RafikNavIconKind.duas`)
     4. **Guide (Umrah, Hajj & Integrated 7-Lap Counter):** Holy Mosque / Al-Masjid al-Haram — Kaaba with sandstone Kiswah band framed by twin Haram minarets & sanctuary arch (`RafikNavIconKind.holyMosque`). Houses the 3-way pill switcher (`Umrah · Hajj · Counter`, where the integrated Counter segment uses the 7-bead Tasbih ring `RafikNavIconKind.counter`).
     5. **Prayer & Qibla:** Architectural Qibla Mihrab Compass (`RafikNavIconKind.qibla`)

4. **Today (`TodayTab`):** one screen for "what now". Order: "I'm lost", then checklist, way back and emergency, the Umrah or Hajj in progress (only when there is one), the adhkar for this time of day, today's prayers, Quran reading or khatma, Tasbih and Qibla tiles, then the Hijri calendar. No streaks, scores or targets missed.
5. **Prayer & Qibla order:** next prayer, today's times, compass, location, adhkar shortcut. Each prayer can be moved by up to 30 minutes to match the local mosque; azan alarms and widgets follow the same change.
6. **Tasbih (`TasbihScreen`, `Sebha`):** a sebha hangs around the count, and the whole area is the tap target. Each count draws one bead across the gap at the bottom; the imam bead and tassel arrive when a round is complete. Three bead shapes and six materials, chosen from the palette button. Beads stand still when the phone asks for reduced motion. Counts are per phrase and per day, with a target of 33, 100 or none.

---

## GPS lap counting (`GpsLapBar`, `LapTracker`)

1. Off until asked for, each time. Tapping is the counter; GPS only helps, and the switch line says in one sentence what it is doing.
2. Sandstone on the ring is the lap being walked, teal is a counted lap. A sandstone border on the switch line means GPS needs a tap to go on.
3. It would rather miss a lap than add one, and the seventh is always the pilgrim's own tap.

---

## "I'm lost" card (`LostCardScreen`)

1. The reader is a stranger, in the sun, who may only read Arabic. So the card is Arabic and right to left in every app language, dark ink on white in every theme, with nothing on it smaller than 17 px but the pilgrim's own controls.
2. The headline is the only Amiri text. Hotel first, then who to call, then who the pilgrim is, then 911 and 1966. Anything that calls is a filled teal block with the number in view.
3. Only the pilgrim's own lines (what the card says, fill in, edit, close) are translated.
4. It is useful before it is filled in, and never asks for a room number.

---

## Duas (`DuasHome`, `DuaReadingCard`, `DuaAboutSheet`)

- **Home first.** The tab opens on `DuasHome`: search and saved duas, one large card for this hour, the three daily adhkar, then the sections. The large card is the only `MosqueScene`; `DuaMoment` chooses it (suhoor and iftar on fasting days, sleep late in the evening, else the adhkar of the hour).
- **Four drawn tiles** (`DuaMomentArt`): a town going to sleep, a coach on the road, dates and tea, a Ramadan lantern. Each moves once for 2.6 s and then rests; none moves with reduced motion. They mirror in Arabic and Urdu.
- Everything else is quiet: other sections are rows on one surface parted by hairlines, not more cards.
- **Reader.** Back (header, or the phone's own) returns home and stops playback. Changing tabs keeps the open cards; touching Duas again leaves them.
- **Note and source.** The card shows two lines of the note; touching it opens the whole note and the source, with links to quran.com and sunnah.com.
- **Drafts.** Unreviewed duas, notes and sources are marked in test builds and hidden in release builds, like the guidance below.

## Hajj & Umrah guidance (`GuidanceScreen`, `GuidanceTopicScreen`)

1. Read as a page, not a stack of cards: headings in teal, one mark per line (check, forbidden, cross then check for a mistake), and the source under every line. Links to the sources close the page.
2. Where scholars differ, a sandstone bar marks the place and the text names who holds what. The app never picks.
3. The drawings (`RiteDrawing`) are the only illustration. They show real places, so they are never mirrored. The walk starts when the drawing is on screen, plays once, repeats on touch, and stands finished with reduced motion.
4. Unreviewed topics carry the draft notice and are hidden in release builds.
5. The Hajj timeline asks which Hajj; Tamattu, Qiran and Ifrad each have their own steps. Ticks survive a change.

---

## Quran & Ramadan

1. **Quran tab:** the only filled card is "Continue reading", which shows the next ayah's own opening words. Below it one khatma line, search (sura names, Arabic words, or the meaning), then Surahs / Juz / Saved.
2. **Reader:** three views. Arabic opens as mushaf pages; the other languages open ayah by ayah with the meaning; the third is continuous text at a size the reader chooses. Touching anywhere in the text opens the nearest ayah's sheet: meaning and notes, play, save, share as image, copy, "I read up to here".
3. **Mushaf pages:** the 604 pages of the 1441H Madinah print, line for line, in the DigitalKhatt New Madina font. Pages turn right to left in every language. The width sets the letter size and every line fills it: wider or narrower letter forms first, then the gaps between words. No boxes, buttons or meanings on the page; saved ayat and the bookmark are a disc behind the ayah sign (emerald and gold), the ayah being recited is a tint. Source: `flutter_app/tool/import_mushaf.py`.
4. **Reciters:** one list behind the headphones button; saving a surah or the whole Quran sits under the chosen reciter. Which recordings have permission is noted in `flutter_app/lib/models/reciter.dart`.
5. **Text is never altered.** The ayah-by-ayah text is Tanzil's, or in the IndoPak script DigitalKhatt's (`flutter_app/tool/import_indopak.py`), and the mushaf pages' is DigitalKhatt's; meanings and tafsir are QuranEnc.com's (`import_quranenc.py`), the Malay one Tanzil's (`import_tanzil_translation.py`). Always show the publisher and version, and keep the footnote numbers in the text.
6. **Ramadan:** the Today card appears from 30 days before. The timetable keeps its column names in view and marks today. Imsak is off by default. The first day follows the user's own Hijri correction.

## Watch (`wear_app`)

1. Always the Basalt Night colours, on true black.
2. One ring per screen, always at the edge. On the prayer screen it is the day: noon at the top, a sandstone point at each prayer, teal from now to the next one. On the counter it is seven laps, filled anticlockwise like Tawaf, sandstone once complete.
3. Never mirrored for right to left: the ring is a clock and a walk, not text.
4. One thing to press per screen, at least 48 dp. On the counter the whole screen is the button.
5. Digits are Western in every language, as in the phone app.

## Prayer tracker & Hijri calendar

1. **Prayer tracker (`PrayerTrackerScreen`):** each prayer is prayed, missed, or left blank once its time comes. No points, streaks, percentages or red marks, and a blank is never counted as missed. A missed prayer adds one to the prayers to make up; "Made up one" takes one off. A day when prayer is not required adds nothing.
2. **Hijri calendar (`HijriCalendarScreen`):** a month grid with one dot for a recommended fast and one for an occasion. The moon in the header follows the chosen day. It is the Umm al-Qura calendar, listed to 1500 AH, and follows the user's own Hijri correction; days when fasting is forbidden never carry a fast dot.
3. **Occasions** carry their hadith source where one is cited. Mawlid, 27 Rajab and 15 Sha'ban are left out on purpose, because scholars differ on marking them: the religious reviewer decides.
4. **Fasting reminders** are off by default and come the evening before, at a time the user picks.

---

## App Icon

- The mark is the Kaaba with its sandstone band inside an open ring, with a sandstone point in the ring's gap: a companion on the way round. Source: `flutter_app/design/rafik_mark.svg`.
- Ground is always Haram teal `#165E52`. No lettering, so it works in every language.
- Android adaptive icons inset the foreground by 16%; web maskable icons use the mark at 86%.

---

## Typography & Multilingual Discipline

- **UI Face:** `NotoSansArabic` across Arabic (`ar`), Urdu (`ur`), English (`en`), Indonesian (`id`), Turkish (`tr`), French (`fr`) and Malay (`ms`) with full RTL/LTR mirroring and `FontFeature.tabularFigures()` for live prayer countdowns and lap counters. Hindi (`hi`) and Bengali (`bn`) use the phone's own font.
- **Sacred Recitation Face:** `Amiri` (`height: 2.05`, dynamic `18–34 px` synced to the Android Adhkar home widget).
- **Narrow Screen Guarantee:** Every header row, pill, timeline stop, and bottom bar label adapts cleanly down to `320dp` phone widths across all locales.
