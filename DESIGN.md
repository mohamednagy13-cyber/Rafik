# Design System — Rafik (رفيق): Black and gold

## The idea

The cloth of the Kaaba: black, with a band of gold thread. The app has one black header closed by
one gold band, real photographs of the mosques, and quiet marble or black pages under them.
Mohamed picked it from three mock-ups on 28 December 2026.

- **Gold is spent in few places:** the band, the next prayer, one main button on a page. The rest
  stays quiet.
- **Source of truth in code:** `flutter_app/lib/theme/app_themes.dart`,
  `flutter_app/lib/widgets/ornament.dart` (`GoldBand`, `StarPlate`, `GiltButton`),
  `flutter_app/lib/theme/rafik_icons.dart`.
- **Why and what was decided:** `docs/superpowers/specs/2026-12-28-black-gold-redesign-design.md`.

---

## Colour tokens

| Role | Token | Day (`warmParchment`) | Night (`darkGold`) | Notes |
| :--- | :--- | :--- | :--- | :--- |
| Ground | `canvas` | `#EFEEEB` | `#100E0B` | Marble by day, warm black by night |
| Cards | `surface` | `#FFFFFF` | `#1C1813` |  |
| Raised / quiet surface | `surfaceElevated` / `surfaceSubtle` | `#EFECE5` / `#F7F5F1` | `#29231A` / `#17130F` | Chips, inset boxes |
| Header | `headerBg` / `headerSurface` | `#14110C` / `#30281A` | `#0B0907` / `#2A2317` | The black band, in both looks |
| Header text | `onHeader` / `onHeaderMuted` | `#F7F0E1` / `#D8C9A6` | `#F7F0E1` / `#D8C9A6` |  |
| Gold, decoration only | `gold` | `#B98A3B` | `#CFA45A` | Rules, rings, dots, tracks. Never text by day |
| Gold for text and thin icons | `goldStrong` | `#80591A` | `#E3BF7C` | At least 4.5:1 on cards and ground |
| Filled buttons, chosen chips | `primary` / `onPrimary` | `#17130D` / `#F0D59B` | `#DDB669` / `#1B1309` | Black with gold text by day, gold with black text by night |
| Tinted surface | `primarySurface` / `onPrimarySurface` | `#F4EBD7` / `#3A2A0B` | `#30271A` / `#F5E0AE` |  |
| Text | `textPrimary` / `textDua` / `textSecondary` | `#17130D` / `#0F0C07` / `#625949` | `#F7F0E1` / `#FFFBF0` / `#B3A892` |  |
| Lines | `border` / `borderStrong` | `#DCD7CC` / `#BDB4A2` | `#3D3324` / `#5C4D34` |  |
| Facing the Qibla | `success` | `#1E6B43` | `#86CFA0` | The only green, and only there |
| Danger | `danger` / `dangerSurface` | `#A93226` / `#FBE9E6` | `#EE8A7C` / `#351A16` | Emergency, delete |

Two more looks can be chosen in settings: `islamicGreen` (the green of the Prophet's Mosque dome with
the same gold) and `lightWhite` (black on white at full contrast, for reading in the sun).

---

## Photographs

- Every prayer has its own photograph of the Prophet's Mosque at that time of day (`PrayerPhoto`);
  the Pilgrimage header shows the Kaaba. The photo is always that of the prayer named in front of it.
- A shade in the picture keeps white text readable. Text never stands on the bright part.
- They ship inside the app as WebP, so they work offline. Sources and licences:
  `flutter_app/assets/licenses/photos.txt`, shown in the app under licences. Add no photo without
  a line there.
- Widgets use smaller copies of the same photos.

## Icons

- One icon font, `RafikIcons`, from Hugeicons free (MIT). Never `Icons.*`. Add one in
  `flutter_app/tool/build_icons.py` and run it; a `*` after the name mirrors it in Arabic and Urdu.
- One thing, one icon, everywhere: hadith `hadith`, memorization `autoStories`, reciters `headphones`, tasbih `counter`, greeting cards `greetingCard`, worship days `palm`. In a list where every row is of the same kind, leave the icon out.
- Main actions on Today and in lists stand on a `StarPlate`, the eight-pointed star.

---

## Shell Architecture & Navigation

1. **Sanctuary Top Header (`HomeScreen`):**
   - Full-bleed `tokens.headerBg` behind Android transparent status bar (`Brightness.light` status bar icons in both Light and Dark modes).
   - Primary row: tab title (on an open dua section, a back button and the section's name), then the round controls: search (not on Duas, which has its own field), translation cycle (Duas and Guide only, where it changes something), day/night toggle, Settings.
   - Live context strip (tap to open Prayer & Qibla): next prayer with its countdown in `FontFeature.tabularFigures()`, and the city. On the Prayer tab itself, where the countdown is already on the page, it shows the Hijri date and the city.
   - On Today the header is the photograph of the next prayer, tall, with its name, its time, the countdown and the **prayer strip** (`PrayerStrip`): the five prayers, the next one in gold.
   - The header always ends in the gold band (`GoldBand`).
2. **The page under it** is `tokens.canvas`, one scrolling page per tab, without an outer frame.
3. **Bottom bar, five tabs:** a gold line over the open one, with its icon and name in `goldStrong`.
   - **Today:** the app opens here.
   - **Quran**
   - **Duas**
   - **Pilgrimage:** Umrah, Hajj and the counter behind a three-way switch.
   - **Prayer:** times and Qibla

4. **Today (`TodayTab`):** one screen for "what now". Order: "I'm lost", then checklist, way back and emergency; the Umrah or Hajj in progress (only when there is one); the adhkar for this time of day; then **one card per subject**: the Quran with the memorization plan under it (while there is one), today's prayers with the palm (`WorshipCard`) under them (unless switched off), the tools as one grid of six on star plates (tasbih, qibla, hadith, nearest door, places, greeting cards), and the Hijri calendar. A new feature joins the card of its subject under a hairline, or the grid; it does not get a card of its own. Card titles use `AppThemes.heading`. No scores or targets missed.
   - Short names in narrow columns use `UnbrokenLabel`: it wraps between words and shrinks a word that is too wide, never breaks it.
5. **Prayer & Qibla order:** next prayer, today's times, compass, location, adhkar shortcut. Each prayer can be moved by up to 30 minutes to match the local mosque; azan alarms and widgets follow the same change.
6. **Tasbih (`TasbihScreen`, `Sebha`):** a sebha hangs around the count, and the whole area is the tap target. Each count draws one bead across the gap at the bottom; the imam bead and tassel arrive when a round is complete. Three bead shapes and six materials, chosen from the palette button. Beads stand still when the phone asks for reduced motion. Counts are per phrase and per day, with a target of 33, 100 or none.

---

## GPS lap counting (`GpsLapBar`, `LapTracker`)

1. Off until asked for, each time. Tapping is the counter; GPS only helps, and the switch line says in one sentence what it is doing.
2. Light gold on the ring is the lap being walked, strong gold is a counted lap. A gold border on the switch line means GPS needs a tap to go on.
3. It would rather miss a lap than add one, and the seventh is always the pilgrim's own tap.

---

## "I'm lost" card (`LostCardScreen`)

1. The reader is a stranger, in the sun, who may only read Arabic. So the card is Arabic and right to left in every app language, dark ink on white in every theme, with nothing on it smaller than 17 px but the pilgrim's own controls.
2. The headline is the only Amiri text. Hotel first, then who to call, then who the pilgrim is, then 911 and 1966. Anything that calls is a filled black block with the number in view.
3. Only the pilgrim's own lines (what the card says, fill in, edit, close) are translated.
4. It is useful before it is filled in, and never asks for a room number.

---

## Duas (`DuasHome`, `DuaReadingCard`, `DuaAboutSheet`)

- **Home first.** The tab opens on `DuasHome`: search and saved duas, one large card for this hour, the three daily adhkar, then the sections. The large card is the only photograph; `DuaMoment` chooses it (suhoor and iftar on fasting days, sleep late in the evening, else the adhkar of the hour).
- **Everyday moments** (sleep, travel, food, Ramadan) are tiles with an icon on a star plate.
- Everything else is quiet: other sections are rows on one surface parted by hairlines, not more cards.
- **Reader.** Back (header, or the phone's own) returns home and stops playback. Changing tabs keeps the open cards; touching Duas again leaves them.
- **Note and source.** The card shows two lines of the note; touching it opens the whole note and the source, with links to quran.com and sunnah.com.
- **Drafts.** Unreviewed duas, notes and sources are marked in test builds and hidden in release builds, like the guidance below.

## Hajj & Umrah guidance (`GuidanceScreen`, `GuidanceTopicScreen`)

1. Read as a page, not a stack of cards: headings in El Messiri, one mark per line (check, forbidden, cross then check for a mistake), and the source under every line. Links to the sources close the page.
2. Where scholars differ, a gold bar marks the place and the text names who holds what. The app never picks.
3. The drawings (`RiteDrawing`) are the only illustration. They show real places, so they are never mirrored. The walk starts when the drawing is on screen, plays once, repeats on touch, and stands finished with reduced motion.
4. Unreviewed topics carry the draft notice and are hidden in release builds.
5. The Hajj timeline asks which Hajj; Tamattu, Qiran and Ifrad each have their own steps. Ticks survive a change.

---

## Quran & Ramadan

1. **Quran tab:** the only filled card is "Continue reading", which shows the next ayah's own opening words. Below it one card with three lines (khatma, memorization, reciters), then search (sura names, Arabic words, or the meaning), then Surahs / Juz / Saved.
2. **Reader:** three views. Arabic opens as mushaf pages; the other languages open ayah by ayah with the meaning; the third is continuous text at a size the reader chooses. Touching anywhere in the text opens the nearest ayah's sheet: meaning and notes, play, save, share as image, copy, "I read up to here".
3. **Mushaf pages:** the 604 pages of the 1441H Madinah print, line for line, in the DigitalKhatt New Madina font. Pages turn right to left in every language. The width sets the letter size and every line fills it: wider or narrower letter forms first, then the gaps between words. No boxes, buttons or meanings on the page; saved ayat and the bookmark are a disc behind the ayah sign (emerald and gold), the ayah being recited is a tint. Source: `flutter_app/tool/import_mushaf.py`.
4. **Reciters:** their own page behind the headphones button and from the Quran tab, where Play opens the reader, which owns the sound and stops it when left. Search takes Arabic or Latin spelling; the chips are All, Favorites, Mujawwad and Saved. The chosen reciter sits on black cloth with play and save; favourites come first in the list. A reciter with two recordings has two rows, told apart by the style under the name (murattal, mujawwad, teaching). A portrait is a photo in a gold ring only when its licence allows it (`flutter_app/assets/licenses/reciters.txt`), otherwise the first letter of the name; never a photo from a search engine or a drawn likeness. Which recordings have permission is noted in `flutter_app/lib/models/reciter.dart`.
5. **Text is never altered.** The ayah-by-ayah text is Tanzil's, or in the IndoPak script DigitalKhatt's (`flutter_app/tool/import_indopak.py`), and the mushaf pages' is DigitalKhatt's; meanings and tafsir are QuranEnc.com's (`import_quranenc.py`), the Malay one Tanzil's (`import_tanzil_translation.py`). Always show the publisher and version, and keep the footnote numbers in the text.
6. **Tafsir (`TafsirScreen`):** opened from the ayah's sheet. The ayah, one hairline, then the explanation as a page to read; the arrows below go to the next ayah. A language without a published tafsir gets the Arabic one and is told so.
7. **Ramadan:** the Today card appears from 60 days before and opens the plan. Two views behind a gilt switch (`GiltSwitch`): the **plan** (what to do today, the month as 30 moons, the user's own lines) and the **timetable**, which keeps its column names in view and marks today. The plan counts what is done and never says missed; no streaks. Nothing is ticked twice: the five prayers come from the prayer tracker, and Quran, adhkar and charity ticked here also count on the worship page. The star plate at the end of a line opens what the line is about. Each statement carries its hadith or ayah. Imsak is off by default. The first day follows the user's own Hijri correction.

## Picture cards (`CardStudio`, `CardCanvas`)

1. One page for ayah images and greeting cards: the picture on black at the top, shapes under it, controls on the page below. While typing, only the picture and the field stay.
2. A card is 360 units wide on every phone and ignores the phone's text size, so the picture is the same everywhere. Thin gold frame, one star, white text on a shaded photograph; dark text only on marble.
3. Text is made smaller until it fits; if the smallest does not, the card grows. It is never cut. The publisher of a meaning is always named under it.
4. Lock screen: the phone's own proportions, the top third and the bottom sixth clear, no app name. It asks before replacing the picture, and changes nothing else.
5. Greetings: an Arabic headline in every language, the message in the app's language. Friday has a reminder to send blessings, not "Jumu'ah Mubarak".

## Search, hadith and the 99 Names

1. **One search (`SearchScreen`):** everything the app can open or show, in groups of three with "Show all". Rows on the page, parted by hairlines; the words found are gold. A new screen needs a line in `lib/services/app_places.dart` to be found. What is hidden for review is never found.
2. **Hadith (`HadithLibraryScreen`):** topics, then hadiths, then one to a page: the Arabic, the translation, who recorded it and its grade, the explanation and the lessons. Texts and topics are HadeethEnc.com's (`flutter_app/tool/import_hadeethenc.py`), never altered, with a link to the source. No advertising beside them, and they must stay free: both are terms of the source.
3. **The 99 Names (`NamesScreen`):** a quiet grid; the black cloth and the star are kept for the page of one Name. Each shows the ayah it is in, or says that only its meaning is there, or that no text was found. No counting and no scores.

## Watch (`wear_app`)

1. Always the black and gold night colours, on true black.
2. One ring per screen, always at the edge. On the prayer screen it is the day: noon at the top, a pale gold point at each prayer, gold from now to the next one. On the counter it is seven laps, filled anticlockwise like Tawaf, pale gold once complete.
3. Never mirrored for right to left: the ring is a clock and a walk, not text.
4. One thing to press per screen, at least 48 dp. On the counter the whole screen is the button.
5. Digits are Western in every language, as in the phone app.

## Memorization (`HifzScreen`, `HifzPracticeScreen`)

1. The header is the Quran as thirty threads, one for each juz, gilded from below as far as it is known. No percentage.
2. One main button on the page: today's new portion, on the dark card. The review is a quiet list; the ring beside a portion closes as it is known better.
3. Nothing is ever overdue. What one day can't hold "waits for the coming days", and a missed day only moves the estimated end.
4. In practice, hidden words are the same text made transparent over a dotted gold line, so nothing moves when they appear and no letter is changed. A screen reader is told the ayah is hidden, not its words.
5. The answers after a review are "I knew it well" and "I need it again soon", never right and wrong.

## Worship days and the palm (`WorshipScreen`, `PalmScene`)

1. **The palm** is sewn in gold on the black cloth, in every theme. It grows with all deeds so far, never shrinks or withers, and at 300 joins the garden behind the next one. It is the only place with this much gold.
2. **Five stars** over it are today's deeds, filled when done. The same star marks the days of the month: tinted, gold, then the main colour as more was done.
3. The leaves move for a moment only when a deed is added, and not at all with reduced motion.
4. A row that ends is not announced. Days when prayer is not required never break it. The reward is said to be with Allah alone, and the verse (Ibrahim 14:24) comes from the app's own Quran text.
5. The card on Today can be switched off.

## Prayer tracker & Hijri calendar

1. **Prayer tracker (`PrayerTrackerScreen`):** each prayer is prayed, missed, or left blank once its time comes. No points, streaks, percentages or red marks, and a blank is never counted as missed. A missed prayer adds one to the prayers to make up; "Made up one" takes one off. A day when prayer is not required adds nothing.
2. **Hijri calendar (`HijriCalendarScreen`):** a month grid with one dot for a recommended fast and one for an occasion. The moon in the header follows the chosen day. It is the Umm al-Qura calendar, listed to 1500 AH, and follows the user's own Hijri correction; days when fasting is forbidden never carry a fast dot.
3. **Occasions** carry their hadith source where one is cited. Mawlid, 27 Rajab and 15 Sha'ban are left out on purpose, because scholars differ on marking them: the religious reviewer decides.
4. **Fasting reminders** are off by default and come the evening before, at a time the user picks.

---

## App icon

- Classical gold Thuluth calligraphy of **"رفيقي"** crowned by an open illuminated Mushaf on a Rehal inside a jeweled Kiswah Mihrab arch and 24-fold geometric *Shamsa*, on warm obsidian black.
- `flutter_app/tool/build_rafiki_icons.py` draws every size for Android, iPhone, web and the watch from `flutter_app/design/rafiki_calligraphy.png` and writes `flutter_app/design/rafik_mark.svg` and `flutter_app/design/rafiki_logo_master.png`. Change the drawing there, never one picture.
- Android has the layered icon (`ic_launcher_background.xml` + `ic_launcher_foreground.png`) and a one-colour monochrome version (`ic_launcher_monochrome.png`) for themed icons.

## Home-screen widgets

- **Android:** prayer times, next prayer (2×2) and dua. **iPhone:** the same family, also on the Lock Screen.
- The prayer widgets stand on the photograph of the next prayer, inside a thin gold frame.
- Android widgets can't use the app's own fonts, so names and duas are drawn as pictures
  (`WidgetLook.kt`). They follow the app's text size, and each picture has a spoken label.

---

## Typography & Multilingual Discipline

- **Headings:** `El Messiri` bold, through `AppThemes.heading(color, size)`, for page, card and prayer names in Latin, Arabic and Urdu. Falls back to Noto.
- **UI Face:** `NotoSansArabic` across Arabic (`ar`), Urdu (`ur`), English (`en`), Indonesian (`id`), Turkish (`tr`), French (`fr`) and Malay (`ms`) with full RTL/LTR mirroring and `FontFeature.tabularFigures()` for live prayer countdowns and lap counters. Hindi (`hi`) and Bengali (`bn`) use the phone's own font.
- **Sacred Recitation Face:** `Amiri` (`height: 2.05`, dynamic `18–34 px` synced to the Android Adhkar home widget).
- **Narrow Screen Guarantee:** Every header row, pill, timeline stop, and bottom bar label adapts cleanly down to `320dp` phone widths across all locales.
