# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Users

- **Primary users:** Practicing Muslims worldwide using the app both in daily life (prayers, Azan, Morning/After-Prayer/Evening Adhkar, Quran reading & Khatma plans) and during Umrah and Hajj pilgrimages in Makkah and Madinah.
- **Languages & Scripts:** Native Arabic (`ar`, RTL), English (`en`, LTR), Urdu (`ur`, RTL), Indonesian (`id`, LTR), Turkish (`tr`), French (`fr`), Bengali (`bn`), Hindi (`hi`) and Malay (`ms`).

## Product Purpose

**Rafiqy: Daily, Umrah & Hajj (Offline)** (`com.umrahduas.umrah_duas`) is a calm, 100% offline, ad-free, no-login Islamic worship and pilgrimage companion. Success means a user can read Duas and Quran effortlessly, follow every Umrah/Hajj stop along the interactive vertical route guide, count Tawaf/Sa'i/Jamarat laps without distraction, and rely on accurate offline Azan and Qibla tools anywhere — from bright noon sunlight in the Haram courtyard to dim Fajr/Isha night reading at home.

## Positioning

A complete, zero-network, zero-ad companion uniting daily worship (5 bundled famous Muadhin Azan voices, 114-Surah Uthmani Mushaf with Khatma progress reminders, prayer-aware Adhkar widgets) and step-by-step pilgrimage guidance (interactive vertical Umrah/Hajj timeline, 7-lap counter, Way Back hotel/tent compass, packing checklist, Saudi emergency contacts) in nine languages.

## Operating Context

- **Dual lighting extremes (equal priority):** Harsh outdoor Makkah/Madinah midday glare while walking during Tawaf, Sa'i, and Arafat, AND dim quiet Fajr/Isha night reading indoors or in the mosque. Both Light and Dark modes are first-class citizens.
- **One-handed operation in motion:** Pilgrims frequently hold the phone in one hand while walking, reciting, or tapping the 7-lap counter, requiring clear 48dp+ touch targets and instant scannability.
- **Home screen integration:** Android home screen Adhkar widget (auto-switching Morning / After-Prayer / Evening with 3-pill selector and font-size sync) and foreground Azan playback with Stop button.

## Capabilities and Constraints

- **Stack:** Flutter (Material 3) targeting Android (Google Play, `com.umrahduas.umrah_duas`, signed `.aab`) and Web PWA (Firebase Hosting).
- **Must preserve:** All 5 bottom-level tabs (`Today`, `Quran`, `Duas`, `Umrah & Hajj Guide` with integrated 7-Lap Counter, `Prayer & Qibla`), full 4-language RTL/LTR support (`ar`, `en`, `ur`, `id`) including narrow 320dp phone screens, dynamic Dua font sizing (`Amiri` for Arabic script + `NotoSansArabic` or compatible Arabic/Latin/Urdu UI face), offline-first architecture, zero ads/login, and Light & Dark theme switching.
- **Redesign scope:** Full visual & interface redesign (color system, surface hierarchy, cards, navigation bar/chrome, typography scale, and visual craft) with Light & Dark modes.

## Brand Commitments

- **Name:** `Rafiqy: Daily, Umrah & Hajj (Offline)` (short launcher label: `Rafiqy` / `رفيقي` / `رفیقی`).
- **Internal names stay `rafik`:** saved-setting keys, the backup file marker, notification channel ids, the `rafik://` links, the watch sync path and the app IDs keep the old spelling, so that updates and old backups keep working. Do not rename them.
- **Voice:** Serene, trustworthy, reverent, never hype-driven, never cluttered. Days in a row and the palm (asked for by Mohamed, 30 December 2026) are the one place that counts worship: nothing is ever lost, nothing scolds, nobody is compared, and the app never says what a deed is worth.
- **Real assets on hand:** 9 authentic Makkah/Madinah step photographs (`flutter_app/assets/images/steps/`), 5 offline Muadhin Azan MP3s (`assets/audio/azan/`), 114-Surah Tanzil Uthmani Quran text, the same text in the IndoPak script (DigitalKhatt), the 604 pages of the 1441H Madinah mushaf (DigitalKhatt text and font, open licences), meanings in EN/UR/ID/TR/FR/BN/HI, in Malay from tanzil.net, the short Arabic tafsir from QuranEnc.com, Al-Mukhtasar tafsir in AR/ID/TR/FR/BN/HI from QuranEnc.com, hadiths with explanations in nine languages from HadeethEnc.com (free to readers and without ads beside them, by its terms), 211+ verified Duas & Adhkar with audio, Amiri & NotoSansArabic bundled fonts.

## Evidence on Hand

- `flutter_app/lib/theme/app_themes.dart` (incumbent 4-theme color tokens — evidence/anti-reference for redesign).
- `flutter_app/lib/screens/home_screen.dart`, `today_tab.dart`, `tasbih_screen.dart`, `umrah_guide_tab.dart`, `quran_tab.dart`, `haram_mode_tab.dart`, `prayer_qibla_tab.dart`.
- `flutter_app/assets/images/steps/` (authentic site photography).

## Product Principles

1. **Legible in every light:** Equally effortless under blazing Haram sunlight (Light mode) and quiet pre-dawn Fajr darkness (Dark mode).
2. **Sacred calm over visual noise:** Every surface, border, and control reduces cognitive load during prayer, recitation, and walking rituals.
3. **One-handed clarity in motion:** Generous touch targets, clear hierarchy, and zero ambiguity when glancing down mid-Tawaf or between prayers.
4. **First-class multilingual craft:** Arabic, Urdu, English, and Indonesian typography and RTL/LTR mirroring are native to the layout, never an afterthought.

## Accessibility & Inclusion

- Minimum 48×48 dp touch targets with 8 dp spacing.
- WCAG AA+ contrast in both Light (outdoor glare) and Dark (night reading) schemes.
- Dynamic Arabic Dua font scaling (18–34 px) synced across app and home widget, plus full 320dp narrow-screen compatibility.
