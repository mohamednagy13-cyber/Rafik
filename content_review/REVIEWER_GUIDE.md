# دليل مراجعة محتوى التطبيق

تصل المراجعة في ملفّي Excel: واحد للأدعية وواحد لإرشادات الحج والعمرة. في أول ورقة من كل ملف شرح المطلوب بالعربية. اكتب اسمك وتاريخ المراجعة في كل سطر، ولا تعدّل النصوص نفسها: التصحيح يُكتب في عمود `REVIEW_comments`.

---

# For the developer

Both workbooks need `pip install openpyxl pillow`. The Hajj and Umrah guidance and the 99 Names show in every build, release too, under a "Draft" notice until they are approved. Build with `--dart-define=SHOW_UNDER_REVIEW=false` to hide what is not approved. Never build a store release with `DUA_DRAFTS=true`: it shows duas and sources nobody has approved.

## Duas

The texts are in `flutter_app/assets/data/duas.json` and `daily_duas.json` (sleep, travel, food, fasting). Sources, translated notes and approvals are in `dua_notes.json`, one entry for each card.

Until a line is approved, a release build hides:

- the source of a hadith (Quran verses always show theirs, since the app holds the mushaf to check them against)
- the note in English, Urdu or Indonesian (the Arabic note shows instead)
- every card of the four new sections, and so the sections themselves

1. Build it: `python content_review/export_dua_sheet.py duas.xlsx`. Questions for the reviewer are in `dua_questions.json`; those rows are coloured.
2. A scholar fills in the Arabic sheet; a native reader fills in each translation's sheet. A card shows in a language when both have approved it.
3. Preview: `python content_review/import_dua_review.py returned.xlsx`. Apply: add `--write`, then run `flutter test`.
4. Make the listed corrections by hand. A changed text needs approval again, and the next export holds only what is still open.

## Hajj and Umrah guidance

The text is in `flutter_app/assets/data/guidance.json`. A topic loses its "Draft" notice when all its lines are approved. The workbook carries its own instructions in Arabic.

1. Build it: `python content_review/export_guidance_sheet.py guidance.xlsx` (`pip install openpyxl pillow`). Add `--drawings FOLDER` with screenshots `tawaf.png`, `sai.png` and `miqats.png`; the reviewer has to see them. Questions for the reviewer are in `guidance_notes.json`.
2. A scholar fills in the first review sheet; a native reader fills in each translation's sheet.
3. Preview: `python content_review/import_guidance_review.py returned.xlsx`. Apply: add `--write`, then run `flutter test`.
4. Make the listed corrections by hand. A changed text needs approval again, and the next export holds only what is still open.

## The 99 Names

The text is in `flutter_app/assets/data/names.json`. The list keeps its "Draft" notice, in each language, until all 99 lines are approved in Arabic and in that language.

1. Build it: `python content_review/names_review.py export names.xlsx`. It carries its own instructions and three questions about the list itself, in Arabic.
2. A scholar fills in the first review sheet; a native reader fills in each translation's sheet.
3. Preview: `python content_review/names_review.py import returned.xlsx`. Apply: add `--write`, then run `flutter test`.

## Turkish, French, Bengali, Hindi and Malay

These texts were translated by machine and nobody has checked them yet. The meanings of the Quran are not among them: those come from published translations.

1. Build the workbook, one sheet for each language: `python content_review/export_language_workbook.py languages.xlsx` (`pip install openpyxl`).
2. A native reader who knows the religious terms fills in the `REVIEW_` columns.
3. Enter corrections by hand: interface texts in `flutter_app/lib/l10n/app_<code>.arb`, then `flutter gen-l10n`; the rest with `python flutter_app/tool/translations.py --add <code> file.json`.

After any change to the English texts, `python flutter_app/tool/translations.py` lists what each language is missing.
