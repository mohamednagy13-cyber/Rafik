"""Send the 99 Names to a scholar, and copy the returned approvals back.

One sheet in Arabic for a scholar, then one for each translation, for a native
reader. A line is approved only with "نعم" (or "yes"), a name and a date, and
only if its text is still the one in the app. Texts are never changed here:
corrections are listed, to be made by hand and sent for review again.

Usage:  python content_review/names_review.py export out.xlsx [--all]
        python content_review/names_review.py import returned.xlsx [--write]
Needs:  pip install openpyxl
"""
import json
import sys

from openpyxl import Workbook, load_workbook
from openpyxl.styles import Alignment, Font, PatternFill

from export_guidance_sheet import REVIEW, ROOT, add_choice, style
from import_guidance_review import NO, YES, normal, show

DATA = ROOT / "flutter_app" / "assets" / "data"
NAMES = DATA / "names.json"
SHEETS = {"ar": "مراجعة العالم", "en": "English", "ur": "اردو",
          "id": "Indonesia", "tr": "Türkçe", "fr": "Français", "bn": "বাংলা",
          "hi": "हिन्दी", "ms": "Melayu"}
READ_FIRST = [
    "مراجعة أسماء الله الحسنى في تطبيق رفيقي",
    "",
    "الأسماء هي السرد الوارد في جامع الترمذي (3507). الشروح المختصرة "
    "والترجمات مسودة كُتبت للتطبيق، ولم يراجعها عالم بعد. لا يظهر القسم في "
    "النسخة المنشورة بأي لغة حتى تُعتمد كل سطوره.",
    "",
    "ثلاثة أسئلة عن القسم كله، يرجى الجواب في ملاحظات السطر الأول:",
    "1. ضعّف جمع من أهل العلم رفع هذا السرد إلى النبي ﷺ. هل يُعرض هذا السرد، "
    "أم تفضّلون سرداً آخر؟",
    "2. يظهر فوق القائمة هذا النص، فهل هو دقيق؟",
    "«{note}»",
    "3. بعض الأسماء مختلف في ثبوتها اسماً لله تعالى. هل تحتاج إلى تنبيه؟",
    "",
    "المطلوب في ورقة «مراجعة العالم»:",
    "1. اقرأ الاسم وشرحه والنص المذكور معه. إن كان ذلك صحيحاً فاختر «نعم» في "
    "REVIEW_ok، وإلا فاختر «لا» واكتب التصحيح في REVIEW_comments.",
    "2. اكتب اسمك في reviewer وتاريخ المراجعة في review_date في كل سطر.",
    "3. في السطور ذات اللون الرملي لم يرد الاسم بلفظه في الآية، أو لم نجد له "
    "نصاً. يرجى البدء بها.",
    "4. لا تغيّر الأعمدة الأخرى، فالتصحيح يُكتب في الملاحظات.",
    "",
    "أوراق اللغات الأخرى لقارئ يتقن كل لغة: هل الترجمة مطابقة للشرح العربي؟",
]
FOUND = {"name": "الاسم وارد في النص", "sense": "المعنى فقط وارد في الآية",
         None: "لم نجد نصاً غير السرد"}


def wording(name, lang):
    """What a reviewer approves; lib/models/divine_names.dart has the same."""
    if lang != "ar":
        return name["meaning"][lang]
    return (f"{name['arabic']}\n{name['meaning']['ar']}\n"
            f"{name.get('ref', '-')} {name.get('found', '-')}")


def is_approved(name, lang):
    return name["review"].get(lang, {}).get("text") == wording(name, lang)


def evidence(name, ayat):
    kind, _, number = name.get("ref", "").partition(":")
    if kind == "quran":
        sura, aya = map(int, number.split(":"))
        return f"{ayat[sura, aya]}\n({number})"
    return f"صحيح البخاري {number}\nhttps://sunnah.com/bukhari:{number}" \
        if kind else ""


def export(names, ayat, note, everything=False):
    book = Workbook()
    intro = book.active
    intro.title = "اقرأ أولاً"
    intro.sheet_view.rightToLeft = True
    intro.column_dimensions["A"].width = 100
    for line in READ_FIRST:
        intro.append([line.format(note=note)])
        intro.cell(intro.max_row, 1).alignment = Alignment(wrap_text=True)
    intro["A1"].font = Font(bold=True, size=15)

    for lang, title in SHEETS.items():
        sheet = book.create_sheet(title)
        columns = ["الشرح", "النص", "حال الاسم"] if lang == "ar" \
            else ["الشرح", "latin", title]
        sheet.append(["id", "الاسم", *columns, "text", *REVIEW])
        for number, name in enumerate(names, 1):
            if is_approved(name, lang) and not everything:
                continue
            sheet.append([
                number, name["arabic"], name["meaning"]["ar"],
                *([evidence(name, ayat), FOUND[name.get("found")]]
                  if lang == "ar" else [name["latin"], name["meaning"][lang]]),
                wording(name, lang)])
            if lang == "ar" and name.get("found") != "name":
                for cell in sheet[sheet.max_row]:
                    cell.fill = PatternFill("solid", fgColor="F6EBDB")
        style(sheet, {"A": 6, "B": 18, "C": 44, "D": 50 if lang == "ar" else 18,
                      "E": 24 if lang == "ar" else 44, "G": 13, "H": 36,
                      "I": 18, "J": 14})
        # Only for the import, which compares it with the app.
        sheet.column_dimensions["F"].hidden = True
        add_choice(sheet, "G")
    return book


def apply_book(names, book):
    """Update names in place. Return (approved, errors, corrections)."""
    approved, errors, corrections = 0, [], []
    for lang, title in SHEETS.items():
        if title not in book.sheetnames:
            continue
        rows = book[title].iter_rows(values_only=True)
        header = list(next(rows))
        for values in rows:
            row = dict(zip(header, values))
            if not row["id"]:
                continue
            answer = normal(row["REVIEW_ok"]).lower()
            comment = normal(row["REVIEW_comments"])
            where = f"{title} {row['id']}"
            name = names[int(row["id"]) - 1]
            if not answer:
                if comment:
                    errors.append(f"{where}: a comment but no answer")
            elif answer in NO:
                name["review"].pop(lang, None)
                corrections.append(f"{where}: {comment or '(no comment)'}")
            elif answer not in YES:
                errors.append(f"{where}: unknown answer '{answer}'")
            elif not normal(row["reviewer"]) or not normal(row["review_date"]):
                errors.append(f"{where}: approved without a name or a date")
            elif normal(row["text"]) != normal(wording(name, lang)):
                errors.append(f"{where}: text differs from the app")
            else:
                name["review"][lang] = {
                    "by": normal(row["reviewer"]),
                    "on": normal(row["review_date"]),
                    "text": wording(name, lang),
                }
                approved += 1
                if comment:
                    corrections.append(f"{where}: approved, with: {comment}")
    return approved, errors, corrections


def main(command, path, option=None):
    data = json.loads(NAMES.read_text(encoding="utf-8"))
    names = data["names"]
    if command == "export":
        ayat = {}
        text = (DATA / "quran" / "quran-uthmani.txt").read_text("utf-8")
        for line in text.splitlines():
            sura, _, rest = line.partition("|")
            if sura.isdigit():
                aya, _, words = rest.partition("|")
                ayat[int(sura), int(aya)] = words
        arb = ROOT / "flutter_app" / "lib" / "l10n" / "app_ar.arb"
        note = json.loads(arb.read_text("utf-8"))["namesListNote"]
        export(names, ayat, note, option == "--all").save(path)
        print(f"Wrote {path}")
        return
    approved, errors, corrections = apply_book(names, load_workbook(path))
    print(f"Approved: {approved}")
    show("Not imported:", errors)
    show("Corrections to make by hand:", corrections)
    for lang, title in SHEETS.items():
        left = sum(not (is_approved(n, "ar") and is_approved(n, lang))
                   for n in names)
        print(f"{title}: {f'{left} still open' if left else 'shown in the app'}")
    if option == "--write":
        NAMES.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n",
                         encoding="utf-8")
        print("\nWritten. Run flutter test, then rebuild.")
    else:
        print("\nPreview only. Add --write to save.")


if __name__ == "__main__":
    if len(sys.argv) not in (3, 4) or sys.argv[1] not in ("export", "import"):
        sys.exit(__doc__)
    main(*sys.argv[1:])
