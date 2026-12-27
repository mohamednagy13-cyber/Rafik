# More languages and the IndoPak script

Asked by the owner on 27 December 2026 ("proceed with both Duas and Later
section"). This records what was built and why.

## Intent

Most pilgrims read neither Arabic nor English. Turkish, French, Bengali, Hindi
and Malay add the largest groups the app did not serve. Readers from India,
Pakistan and Bangladesh also learn the Quran in the IndoPak script.

## Languages: approaches

1. **Interface texts in ARB files, content in one file per language, looked up
   by its English text (chosen).** Adding a language touches no screen, and the
   tool lists what is missing. A text without a translation shows in English.
2. A column for every language beside each text in the code, as Arabic, English,
   Urdu and Indonesian have. Nine of them would make the code hard to read.
3. A key for every content text. Cleaner, but hundreds of texts to rename while
   other work is changing the same files.

## Languages: decisions

- **The Quran's meaning always comes from a published translation,** never from
  ours. QuranEnc.com for Turkish (Ali Ozek and others), French (Rachid Maach),
  Bengali (Rowwad) and Hindi (Omari); tanzil.net for Malay (Basmeih), which
  QuranEnc does not have. Tanzil allows its translations for non-commercial use
  only: selling the app or showing advertising needs the publisher's permission.
- Everything else was translated by machine and needs a native reader who knows
  the religious terms (`content_review/export_language_workbook.py`).
- The Hajj and Umrah guidance is hidden until a scholar approves it, and is not
  translated before that.
- Hindi and Bengali are drawn with the phone's own font, which every Android
  phone has.

## IndoPak: approaches

1. **DigitalKhatt's text and font (chosen).** MIT and SIL Open Font License, made
   for each other, 659 KB. The same makers as the mushaf pages.
2. The IndoPak text and Nastaleeq font on quran.com. Good, but no licence that
   clearly allows shipping them.

## IndoPak: decisions

- A choice under "Reading options", off until chosen, in every language.
- The consonants of every ayah were compared with the Tanzil text in the app.
  They agree but for 15 spellings of the IndoPak print, named in
  `tool/import_indopak.py`.
- Ayat keep the app's numbers, with the basmala of Al-Fatiha as the first. That
  print leaves it unnumbered.
- Copying an ayah gives the Uthmani text, which other apps can draw.

## Checks still open

A native reader for each language. A hafiz or teacher used to the IndoPak print:
a look over the text. A phone: widgets and notifications in the new languages.
