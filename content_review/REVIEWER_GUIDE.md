# دليل مراجعة أدعية التطبيق

الملف المطلوب مراجعته: `dua_review_sheet.csv` (201 دعاء). يُفتح في Google Sheets أو Excel.

## ما المطلوب في كل صف

| العمود | ماذا تكتب |
|---|---|
| `REVIEW_type` | **قرآن** أو **حديث** أو **أثر** أو **دعاء عام** |
| `REVIEW_reference` | المصدر (اسم الكتاب ورقم الحديث، أو السورة والآية). يمكن تركه فارغاً إذا كان المقترح `proposed_reference` صحيحاً ونوعه مطابقاً. وهو اختياري للدعاء العام |
| `REVIEW_text_ok` | **نعم** أو **لا**: هل النص والتشكيل صحيحان؟ (راجع `evening_text` أيضاً إن وُجد) |
| `REVIEW_note_ok` | **نعم** أو **لا**: هل الملاحظة تحت الدعاء `current_note` صحيحة، خاصة ما فيها من فضائل؟ |
| `REVIEW_audio_ok` | **نعم** أو **لا**: هل نطق الصوت صحيح؟ |
| `REVIEW_comments` | درجة الحديث، أو التصحيح المقترح، أو أي ملاحظة |
| `reviewer` و `review_date` | اسم المراجع وتاريخ المراجعة |

## تنبيهات

- القيم المقترحة **منقولة من التطبيق كما هي ولم يُتحقق منها**. راجعها كلها.
- لا تعدّل أعمدة `id` و `arabic_text`. اكتب التصحيح في `REVIEW_comments`.
- لا يظهر المصدر في التطبيق إلا للصف الذي فيه `REVIEW_type` واسم المراجع.
- احفظ الملف بصيغة **CSV UTF-8**.

---

# For the developer

1. Send the reviewer `dua_review_sheet.csv` with this guide. The audio files are in `flutter_app/web/audio/duas/`, named by each dua's `audioId`; checking in the app is easier.
2. Preview the returned sheet: `python content_review/import_review.py path/to/sheet.csv`
3. Apply it: add `--write`, then run `flutter test` and rebuild.
4. Fix anything listed under "To fix by hand".

`export_review_sheet.py` rebuilds a blank sheet. It will not overwrite an existing one without `--force`.

## Hajj and Umrah guidance

The text is in `flutter_app/assets/data/guidance.json`. Nothing in it shows in a release build until it is approved. The workbook carries its own instructions in Arabic.

1. Build it: `python content_review/export_guidance_sheet.py guidance.xlsx` (`pip install openpyxl pillow`). Add `--drawings FOLDER` with screenshots `tawaf.png`, `sai.png` and `miqats.png`; the reviewer has to see them. Questions for the reviewer are in `guidance_notes.json`.
2. A scholar fills in the first review sheet; a native reader fills in each translation's sheet.
3. Preview: `python content_review/import_guidance_review.py returned.xlsx`. Apply: add `--write`, then run `flutter test`.
4. Make the listed corrections by hand. A changed text needs approval again, and the next export holds only what is still open.

## Turkish, French, Bengali, Hindi and Malay

These texts were translated by machine and nobody has checked them yet. The meanings of the Quran are not among them: those come from published translations.

1. Build the workbook, one sheet for each language: `python content_review/export_language_workbook.py languages.xlsx` (`pip install openpyxl`).
2. A native reader who knows the religious terms fills in the `REVIEW_` columns.
3. Enter corrections by hand: interface texts in `flutter_app/lib/l10n/app_<code>.arb`, then `flutter gen-l10n`; the rest with `python flutter_app/tool/translations.py --add <code> file.json`.

After any change to the English texts, `python flutter_app/tool/translations.py` lists what each language is missing.
