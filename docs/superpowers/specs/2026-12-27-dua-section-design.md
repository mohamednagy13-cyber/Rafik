# Dua section: sources, notes, daily adhkar and a new home

Asked for by Mohamed on 27 Dec 2026 as part of the product plan ("Duas" list).

## Intent

A pilgrim, or anyone at home, should find the dua for this moment in one touch, read what it is for in their own language, and see where it comes from.

## What changes

1. **A source on every dua.** 211 existing duas and 43 new ones have a type (Quran, hadith, companion report, adapted, general) and references such as `muslim:2720`.
2. **Notes in English, Urdu and Indonesian.** Until now the note under a dua was always Arabic.
3. **New sections:** sleep (17), travel (11), food (7), fasting (8, with suhoor and iftar).
4. **The Duas tab opens on a home** instead of the last card: the adhkar for this time of day, four drawn tiles, then the other sections as plain rows. The reader is unchanged in feel, with a way back, a clear index button and a note that opens in full.

## Approaches

- **Data: all in `duas.json`**, or **new files beside it** (chosen). The Android widget reads the `adhkar` list by position, and other branches touch that file. `daily_duas.json` holds the new cards, `dua_notes.json` the source and notes of every card, by section and position (`sunnah-02`).
- **Review: the old CSV**, or **the guidance gate** (chosen). Approval stores the approved wording, so an edited text or a card that moved to another position needs approval again. One workbook, one habit for the reviewer.
- **Home: a grid of twelve equal tiles**, or **moment first** (chosen). Equal tiles make people read twelve labels. Sleep, travel, food and fasting are moments, so they get pictures; the rest is a list.

## Review gate

| Text | Release build | Debug, or `GUIDANCE_DRAFTS=true` |
|---|---|---|
| Quran source of a Quran card (from sura and ayah, tested against the bundled Quran) | shown | shown |
| Other sources | after approval in Arabic | shown, marked draft |
| Translated note | after approval in Arabic and that language, else the Arabic note as today | shown, marked draft |
| New card | after approval in Arabic and the app's language | shown, marked draft |

An empty section is not listed, so the home stays whole when nothing is approved yet.

## Decisions

- Four mistakes in live texts are corrected (listed in the pull request). Doubtful ones are left as they are and put to the reviewer in `content_review/dua_questions.json`.
- No dua specific to suhoor is known from the Sunnah. The section says so and offers what is reported for that hour.
- "Allahumma laka sumtu" is included with its weak chain stated, since people look for it.

## Open

Who the reviewer is. Recorded audio for the new non-Quran duas: until then the phone's Arabic voice reads them, as it does for other cards without a recording.
