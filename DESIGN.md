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
   - Primary row: Section picker pill (Tab 0) or Tab Title (Tabs 1–4) + 3 circular controls (`Translation cycle`, `Light/Basalt Night toggle`, `Settings`).
   - Live Context Strip (tappable to jump to Prayer & Qibla): Offline next-prayer countdown using `FontFeature.tabularFigures()`, warm sandstone Muadhin pill, and a sleek `3.5px` sandstone Khatma progress bar whenever a Khatma plan is active.
2. **Curved Marble / Basalt Sheet:**
   - Rises smoothly with `24px` top corner radius (`tokens.canvas`), housing all 5 single-viewport tabs without nesting redundant outer chrome.
3. **Bespoke 4-Tab Bottom Navigation Bar (`RafikNavIcon`):**
   - Custom-painted 24×24 vector icons (`flutter_app/lib/widgets/rafik_nav_icons.dart`) with `1.65px` stroked inactive states and two-tone Haram-teal + warm sandstone active states inside a `16px`-radius celadon/deep-teal M3 indicator pill:
     1. **Duas:** Cupped Supplication Hands (`RafikNavIconKind.duas`)
     2. **Quran:** Open Mushaf on Wooden Rahl Stand (`RafikNavIconKind.quran`)
     3. **Guide (Umrah, Hajj & Integrated 7-Lap Counter):** Holy Mosque / Al-Masjid al-Haram — Kaaba with sandstone Kiswah band framed by twin Haram minarets & sanctuary arch (`RafikNavIconKind.holyMosque`). Houses the 3-way pill switcher (`Umrah · Hajj · Counter`, where the integrated Counter segment uses the 7-bead Tasbih ring `RafikNavIconKind.counter`).
     4. **Prayer & Qibla:** Architectural Qibla Mihrab Compass (`RafikNavIconKind.qibla`)

---

## Typography & Multilingual Discipline

- **UI Face:** `NotoSansArabic` across Arabic (`ar`), Urdu (`ur`), English (`en`), and Indonesian (`id`) with full RTL/LTR mirroring and `FontFeature.tabularFigures()` for live prayer countdowns and lap counters.
- **Sacred Recitation Face:** `Amiri` (`height: 2.05`, dynamic `18–34 px` synced to the Android Adhkar home widget).
- **Narrow Screen Guarantee:** Every header row, pill, timeline stop, and bottom bar label adapts cleanly down to `320dp` phone widths across all 4 locales.
