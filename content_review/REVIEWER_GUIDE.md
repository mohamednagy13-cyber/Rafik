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
