"""Build the review workbook for the Hajj and Umrah guidance.

Reads guidance.json. One sheet in Arabic for a scholar, then one sheet for each
translation, for a native reader. A text already approved, and not changed
since, is left out unless --all is given.

Usage:  python content_review/export_guidance_sheet.py out.xlsx
            [--all] [--drawings FOLDER]   (FOLDER holds tawaf.png and so on)
Needs:  pip install openpyxl pillow
"""
import argparse
import json
from pathlib import Path

from openpyxl import Workbook
from openpyxl.drawing.image import Image
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.worksheet.datavalidation import DataValidation

ROOT = Path(__file__).resolve().parent.parent
GUIDANCE = ROOT / "flutter_app" / "assets" / "data" / "guidance.json"
NOTES = Path(__file__).resolve().parent / "guidance_notes.json"

KINDS = {"do": "افعل", "avoid": "تجنب", "note": "معلومة",
         "mistake": "خطأ وصوابه", "differ": "خلاف بين العلماء"}
SHEETS = {"ar": "مراجعة العالم", "en": "English", "ur": "اردو",
          "id": "Indonesia"}
DRAWINGS = {"tawaf": "الطواف", "sai": "السعي", "miqats": "المواقيت"}
COLLECTIONS = {"bukhari": "صحيح البخاري", "muslim": "صحيح مسلم",
               "abudawud": "سنن أبي داود", "ibnmajah": "سنن ابن ماجه"}
REVIEW = ["REVIEW_ok", "REVIEW_comments", "reviewer", "review_date"]
READ_FIRST = [
    "مراجعة إرشادات الحج والعمرة في تطبيق رفيقي",
    "",
    "النصوص مسودة جُمعت من المصادر المذكورة أمام كل سطر، ولم يراجعها عالم بعد."
    " لا يظهر أي موضوع في النسخة المنشورة حتى تُعتمد كل سطوره.",
    "",
    "المطلوب في ورقة «مراجعة العالم»:",
    "1. اقرأ النص العربي. إن كان صحيحاً وصياغته مناسبة فاختر «نعم» في "
    "REVIEW_ok، وإلا فاختر «لا» واكتب التصحيح في REVIEW_comments.",
    "2. اكتب اسمك في reviewer وتاريخ المراجعة في review_date في كل سطر.",
    "3. السطور ذات اللون الرملي فيها سؤال محدد في عمود «للانتباه». "
    "يرجى البدء بها.",
    "4. في سطور «خلاف بين العلماء» لا يرجّح التطبيق قولاً. "
    "يرجى التأكد من نسبة كل قول إلى أهله.",
    "5. لا تغيّر عمود id ولا النص نفسه، فالتصحيح يُكتب في الملاحظات.",
    "",
    "أوراق English و اردو و Indonesia لقارئ يتقن كل لغة: "
    "هل الترجمة مطابقة للنص العربي؟",
    "",
    "الرسوم الثلاثة في ورقة «الرسوم»، ولكل رسم سطر في ورقة المراجعة.",
]


def wording(item, lang):
    """The text a reviewer approves; the app compares against the same."""
    fix = item.get("fix")
    return item["text"][lang] + (f"\n{fix[lang]}" if fix else "")


def all_items(data):
    """Yield (topic, place in the topic, item) in reading order."""
    for topic in data["topics"]:
        for section in topic["sections"]:
            if "caption" in section:
                yield topic, section["title"]["ar"], section["caption"]
            for item in section["items"]:
                yield topic, section["title"]["ar"], item
        for path in topic.get("paths", []):
            for step in path["steps"]:
                place = f"{path['name']['ar']}: {step['title']['ar']}"
                for item in step["items"]:
                    yield topic, place, item


def source(data, key):
    named = data["sources"].get(key)
    if named:
        return f"{named['title']['ar']}\n{named['url']}"
    kind, _, number = key.partition(":")
    if kind == "quran":
        return f"القرآن {number}\nhttps://quran.com/{number.replace(':', '/')}"
    if kind == "iqa":
        return (f"الإسلام سؤال وجواب {number}\n"
                f"https://islamqa.info/ar/answers/{number}")
    return f"{COLLECTIONS[kind]} {number}\nhttps://sunnah.com/{key}"


def is_approved(item, lang):
    return item["review"].get(lang, {}).get("text") == wording(item, lang)


def style(sheet, widths):
    sheet.sheet_view.rightToLeft = True
    sheet.freeze_panes = "B2"
    for cell in sheet[1]:
        cell.font = Font(bold=True, color="FFFFFF")
        cell.fill = PatternFill("solid", fgColor="165E52")
    for column, width in widths.items():
        sheet.column_dimensions[column].width = width
    for row in sheet.iter_rows():
        for cell in row:
            cell.alignment = Alignment(wrap_text=True, vertical="top")


def add_choice(sheet, column):
    choice = DataValidation(type="list", formula1='"نعم,لا"', allow_blank=True)
    sheet.add_data_validation(choice)
    choice.add(f"{column}2:{column}{max(sheet.max_row, 2)}")


def build(data, notes, drawings=None, everything=False):
    book = Workbook()
    intro = book.active
    intro.title = "اقرأ أولاً"
    intro.sheet_view.rightToLeft = True
    intro.column_dimensions["A"].width = 100
    for line in READ_FIRST:
        intro.append([line])
        intro.cell(intro.max_row, 1).alignment = Alignment(wrap_text=True)
    intro["A1"].font = Font(bold=True, size=15)

    items = list(all_items(data))
    sheet = book.create_sheet(SHEETS["ar"])
    sheet.append(["id", "الموضوع", "القسم", "النوع", "النص", "للانتباه",
                  "المصادر", *REVIEW])
    for topic, place, item in items:
        if is_approved(item, "ar") and not everything:
            continue
        note = notes.get(item["id"], "")
        sheet.append([item["id"], topic["title"]["ar"], place,
                      KINDS[item["kind"]], wording(item, "ar"), note,
                      "\n".join(source(data, k) for k in item["sources"])])
        if note:
            for cell in sheet[sheet.max_row]:
                cell.fill = PatternFill("solid", fgColor="F6EBDB")
    style(sheet, {"A": 20, "B": 16, "C": 22, "D": 13, "E": 62, "F": 34,
                  "G": 48, "H": 13, "I": 36, "J": 18, "K": 14})
    add_choice(sheet, "H")

    if drawings:
        pictures = book.create_sheet("الرسوم")
        pictures.sheet_view.rightToLeft = True
        row = 1
        for name, title in DRAWINGS.items():
            pictures.cell(row, 1, title).font = Font(bold=True, size=14)
            picture = Image(str(Path(drawings) / f"{name}.png"))
            picture.height = picture.height * 460 / picture.width
            picture.width = 460
            pictures.add_image(picture, f"A{row + 1}")
            row += int(picture.height / 20) + 3

    for lang in ("en", "ur", "id"):
        sheet = book.create_sheet(SHEETS[lang])
        sheet.append(["id", "العربية", SHEETS[lang], *REVIEW])
        for _, _, item in items:
            if is_approved(item, lang) and not everything:
                continue
            sheet.append([item["id"], wording(item, "ar"), wording(item, lang)])
        style(sheet, {"A": 20, "B": 58, "C": 58, "D": 13, "E": 36, "F": 18,
                      "G": 14})
        add_choice(sheet, "D")
    return book


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("out", type=Path)
    parser.add_argument("--all", action="store_true")
    parser.add_argument("--drawings", type=Path)
    args = parser.parse_args()
    data = json.loads(GUIDANCE.read_text(encoding="utf-8"))
    notes = json.loads(NOTES.read_text(encoding="utf-8"))
    build(data, notes, args.drawings, args.all).save(args.out)
    print(f"Wrote {args.out}")
