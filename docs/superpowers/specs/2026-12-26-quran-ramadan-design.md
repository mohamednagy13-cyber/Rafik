# Release B: Quran meaning and Ramadan

## Why

Rafik's reader shows Arabic only, so readers in English, Urdu and Indonesian cannot follow it, and Arabic readers have no tafsir. Ramadan is expected on 8 February 2027 and the app has no timetable for it. The product plan sets this release for 31 January.

## Goals

- The meaning of every ayah in the reader's language, without internet.
- A reader that looks like a page of a mushaf, not a list of rows.
- The two times that matter on a fasting day, on the first screen.

Not in this release: 604-page mushaf view, more reciters, backup to a file, iftar and suhoor duas (they need the religious reviewer), fasting or prayer tracking. No streaks or scores.

## Quran

**Editions.** All from QuranEnc.com, which allows republishing if the text is unchanged and the publisher, source and version are shown.

| Language | Edition | QuranEnc key |
|---|---|---|
| English | Saheeh International | `english_saheeh` |
| Urdu | Muhammad Junagarhi | `urdu_junagarhi` |
| Indonesian | Ministry of Religious Affairs | `indonesian_affairs` |
| Arabic | Al-Tafsir Al-Muyassar | `arabic_moyassar` |

Each is one file in `assets/data/quran/editions/`, written by `tool/import_quranenc.py`. The files ship with the app and load only when used. The plan suggested optional downloads; shipping them keeps the offline promise from the first minute and needs no server.

**Reader.** Two views, remembered:

- *Continuous*: ayat run on in one block of text, broken where the Madinah mushaf turns a page, with the page number there. Default in Arabic.
- *Ayah by ayah*: each ayah with its meaning below. Default in the other languages.

Tapping an ayah in either view opens one sheet: the ayah, its meaning with footnotes, then listen, stopped here, save, share as image, copy.

**Quran tab.** "Continue reading" comes first and shows the opening words of the ayah to resume from, so the place is recognised by its text. The khatma is one line until started. Lists: surahs, juz, saved ayat. Search also covers the chosen translation.

**Khatma.** Any length from 3 to 240 days, with the pages a day it means. In Ramadan, one choice ends it with the month.

## Ramadan

- **Dates** come from the calculated calendar the app already uses. A country may announce a different day, so the Hijri date can be moved by up to 2 days. Header, Ramadan screens, Isha in Ramadan (Umm al-Qura), alarms and widget all follow it.
- **Today card**, from 30 days before to the end of the month: days left, then the end of suhoor and iftar, with the next one leading.
- **Timetable**: 30 rows for the chosen city, with Fajr, iftar and the day's juz. The 30th is marked as depending on the moon. Reached from the card and from the Prayer tab.
- **Imsak**, 10 minutes before Fajr, is off unless turned on, since eating is allowed until Fajr and the custom varies.

## Look

The Sunstone system stays (`DESIGN.md`). The one new gesture is the page turn in the reader: a hairline with the mushaf page number in sandstone. Everything around it stays quiet.
