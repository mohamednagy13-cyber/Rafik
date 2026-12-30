"""Build the review workbook for the duas: texts, notes and sources.

One sheet in Arabic for a scholar, then one sheet for each translation, for a
native reader. What is approved, and not changed since, is left out unless
--all is given.

Usage:  python content_review/export_dua_sheet.py out.xlsx [--all]
Needs:  pip install openpyxl
"""
import argparse
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Alignment, Font, PatternFill

from dua_review import (DAILY, QUESTIONS, SHEETS, is_approved, load, read,
                        texts, translated_title, wording)
from export_guidance_sheet import REVIEW, add_choice, style

TYPES = {"quran": "قرآن", "hadith": "حديث", "athar": "أثر",
         "adapted": "مقتبس من نص", "general": "دعاء عام"}
SECTIONS = {"umrah": "مناسك العمرة", "quran": "أدعية القرآن",
            "sunnah": "أدعية السنة", "adhkar": "الأذكار",
            "family": "الزوجة والأولاد", "kinship": "الأرحام",
            "friends": "الأصدقاء", "ummahDeceased": "الأمة والموتى",
            "sleep": "النوم (جديد)", "travel": "السفر (جديد)",
            "food": "الطعام (جديد)", "fasting": "السحور والإفطار (جديد)"}
ON_SUNNAH_COM = {"bukhari", "muslim", "abudawud", "tirmidhi", "nasai",
                 "ibnmajah"}
READ_FIRST = [
    "مراجعة أدعية تطبيق رفيقي ومصادرها",
    "",
    "أُعدّت المصادر والملاحظات والأدعية الجديدة آلياً، وطوبقت بنسخ إلكترونية "
    "من كتب الحديث حيث أمكن، ولم يراجعها عالم بعد. لا يظهر المصدر ولا الترجمة "
    "ولا الدعاء الجديد في النسخة المنشورة حتى يُعتمد سطره.",
    "",
    "المطلوب في ورقة «مراجعة العالم»:",
    "1. راجع نص الدعاء وتشكيله، والملاحظة تحته (خاصة الفضائل)، ونوعه، ومصدره.",
    "2. إن كان كل ذلك صحيحاً فاختر «نعم» في REVIEW_ok، وإلا فاختر «لا» واكتب "
    "التصحيح في REVIEW_comments. ويمكن كتابة درجة الحديث هناك أيضاً.",
    "3. اكتب اسمك في reviewer وتاريخ المراجعة في review_date في كل سطر.",
    "4. السطور ذات اللون الرملي فيها سؤال محدد في عمود «للانتباه». "
    "يرجى البدء بها.",
    "5. لا تغيّر عمود id ولا النصوص نفسها، فالتصحيح يُكتب في الملاحظات.",
    "6. «مقتبس من نص» يعني أن الدعاء صياغة عامة أُخذت ألفاظها من المصدر "
    "المذكور، وليس لفظاً مأثوراً كما هو.",
    "7. إن سمعت خطأً في التلاوة أو نطق الدعاء داخل التطبيق فاكتبه في "
    "REVIEW_comments واختر «لا».",
    "",
    "أوراق English و اردو و Indonesia لقارئ يتقن كل لغة: "
    "هل الترجمة مطابقة للنص العربي؟",
]


def source(refs, names):
    lines = []
    for ref in refs:
        book, _, number = ref.partition(":")
        if book == "quran":
            lines.append(f"القرآن {number}\n"
                         f"https://quran.com/{number.replace(':', '/', 1)}")
            continue
        line = f"{names[book]['ar']} {number}".strip()
        if number and book in ON_SUNNAH_COM:
            line += f"\nhttps://sunnah.com/{ref}"
        lines.append(line if number else f"{line} (الرقم غير محدد)")
    return "\n".join(lines)


def build(everything=False):
    notes, cards, titles = load()
    questions = read(QUESTIONS)
    book = Workbook()
    intro = book.active
    intro.title = "اقرأ أولاً"
    intro.sheet_view.rightToLeft = True
    intro.column_dimensions["A"].width = 100
    for line in READ_FIRST:
        intro.append([line])
        intro.cell(intro.max_row, 1).alignment = Alignment(wrap_text=True)
    intro["A1"].font = Font(bold=True, size=15)

    sheet = book.create_sheet(SHEETS["ar"])
    sheet.append(["id", "القسم", "العنوان", "نص الدعاء", "الملاحظة", "النوع",
                  "المصدر", "للانتباه", *REVIEW])
    for key, section, card, about in cards:
        if is_approved(section, card, about, "ar", titles) and not everything:
            continue
        question = questions.get(key, "")
        kind = TYPES[about["type"]]
        if about.get("weak"):
            kind += "\nإسناده ضعيف"
        sheet.append([key, SECTIONS[section], card["title"],
                      "\n\n".join(texts(card)), card["hint"], kind,
                      source(about["refs"], notes["collections"]), question])
        if question:
            for cell in sheet[sheet.max_row]:
                cell.fill = PatternFill("solid", fgColor="F6EBDB")
    style(sheet, {"A": 18, "B": 17, "C": 28, "D": 60, "E": 44, "F": 14,
                  "G": 36, "H": 36, "I": 13, "J": 36, "K": 18, "L": 14})
    add_choice(sheet, "I")

    for lang in ("en", "ur", "id"):
        sheet = book.create_sheet(SHEETS[lang])
        sheet.append(["id", "الملاحظة بالعربية", f"{SHEETS[lang]}: note",
                      "الدعاء بالعربية (الجديد فقط)", f"{SHEETS[lang]}: title",
                      f"{SHEETS[lang]}: dua", *REVIEW])
        for key, section, card, about in cards:
            if (is_approved(section, card, about, lang, titles)
                    and not everything):
                continue
            new = section in DAILY
            sheet.append([
                key, card["hint"], about["note"][lang],
                f"{card['title']}\n{card['dua']}" if new else "",
                translated_title(card, lang, titles) if new else "",
                card.get(lang, "") if new else "",
            ])
        style(sheet, {"A": 18, "B": 42, "C": 42, "D": 50, "E": 24, "F": 50,
                      "G": 13, "H": 36, "I": 18, "J": 14})
        add_choice(sheet, "G")
    return book


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("out", type=Path)
    parser.add_argument("--all", action="store_true")
    args = parser.parse_args()
    build(args.all).save(args.out)
    print(f"Wrote {args.out}")
