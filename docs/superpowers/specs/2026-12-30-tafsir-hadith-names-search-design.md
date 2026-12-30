# Tafsir, a hadith library, the 99 Names, and one search

Asked by the owner on 30 December 2026. This records what is built and why. Look: `DESIGN.md`.

## Intent

A reader who stops at an ayah wants to know what it means; a pilgrim wants to look something up
without knowing which tab it is in. All of it works with no internet, and every text says where it
comes from.

## Sources

| Content | Source | Terms | Languages |
| :-- | :-- | :-- | :-- |
| Tafsir | Al-Mukhtasar fi at-Tafsir, QuranEnc.com | free to republish unchanged, naming publisher, source and version | ar id tr fr bn hi |
| Word meanings | As-Siraj fi Bayan Gharib al-Quran, QuranEnc.com | the same | ar |
| Hadith | HadeethEnc.com | "download and store the content for offline usage within your applications", unchanged, naming the source | those it publishes |
| 99 Names | our own short meanings beside ayat from the mushaf in the app | drafts until reviewed | all nine |

- **No tafsir in English, Urdu or Malay.** QuranEnc has none, and the well-known ones (Ibn Kathir in
  English, Maarif-ul-Quran) are under copyright. Those readers get the Arabic one, said plainly, or
  any other language they read. The translation and its notes stay where they were.
- Hadith books scraped from sunnah.com, found on GitHub under open licences, are not used: the
  uploaders do not own the translations.

## Review gate

Published texts (tafsir, hadith) ship as published, like the Quran editions. Our own words (the
meanings of the Names) follow the guidance and dua rule: marked as a draft in test builds, hidden in
release builds until a scholar has approved the Arabic and a reader the language. A changed text
loses its approval.

## Screens

- **Tafsir (`TafsirScreen`).** From the ayah's sheet, one row under the meaning. A page to read, not
  a sheet: the ayah in its script, the tafsir, the meanings of difficult words (Arabic readers), the
  book, its publisher and version. Previous and next ayah at the bottom. The book is chosen at the
  top and remembered.
- **Hadith library (`HadithLibraryScreen`, `HadithListScreen`, `HadithScreen`).** From the Duas home. Topics as rows on one surface, with a number each; then
  the hadiths of a topic; then one hadith: Arabic, translation, who recorded it and its grade, the
  explanation and its lessons. Save a hadith; saved ones come first.
- **99 Names (`NamesScreen`, `NameScreen`).** From the Duas home. A grid of names in gold on the
  black cloth, Arabic large. One name fills a page: the name, how it is said, its meaning, and an
  ayah where it occurs, which opens in the reader. Swiping turns to the next. It says on top that
  the list is the one in Jami at-Tirmidhi, and that the hadith scholars hold it to be gathered by a
  narrator. No counting and no score.
- **Search (`SearchScreen`).** A round button in the header of Today, Quran, Pilgrimage and Prayer.
  One field; results in groups: places in the app, surahs, ayat, their meaning, duas, hadiths, the
  Names, guide steps and guidance. Each group shows three, then "Show all". The Duas and Quran tabs keep their
  own field, with a last row that carries the words over to the search of everything.

## Rules

- Search ignores vowel signs, forms of alef, capitals and accents, and finds a hadith or ayah by the
  same folding the Quran search has.
- Nothing hidden for review may be found by the search.
- The texts are never altered; only the copy used for matching is folded.
- 320 dp phones, nine languages, right to left, large text.
- Shared files (home header, Duas home, ayah sheet) get one small insertion each: three other
  features are being built at the same time.

## Open

A scholar for the Names; how the hadith reads on a phone; superdesign review of the screens.
