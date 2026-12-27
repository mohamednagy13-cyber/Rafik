"""Write a workbook for native readers of the newer languages to check.

One sheet each for Turkish, French, Bengali, Hindi and Malay: every text of the
app beside the English it was made from. The meanings of the Quran are left out,
as they come from published translations. Corrections are entered by hand into
the file named in the `where` column; content goes in with
flutter_app/tool/translations.py --add.

Usage:  python content_review/export_language_workbook.py FILE.xlsx
        (pip install openpyxl)
"""
import json
import re
import sys
from xml.etree import ElementTree
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Alignment, Font

APP = Path(__file__).resolve().parent.parent / "flutter_app"
LANGS = {
    "tr": "Turkish", "fr": "French", "bn": "Bengali", "hi": "Hindi", "ms": "Malay",
}
COLUMNS = {
    "where": 26, "item": 26, "english": 60, "translation": 60,
    "REVIEW_ok": 12, "REVIEW_correction": 60, "reviewer": 18,
}


def load(path):
    return json.loads((APP / path).read_text("utf-8"))


def strings(folder):
    path = APP / f"android/app/src/main/res/{folder}/strings.xml"
    out = {}
    for node in ElementTree.parse(path).getroot():
        items = list(node) or [node]
        for number, item in enumerate(items, 1):
            key = node.get("name") + (f" {number}" if list(node) else "")
            out[key] = re.sub(r"\\(.)", r"\1", item.text or "")
    return out


def rows(code):
    # Duas, steps, places and labels first: a mistake there matters most.
    for english, text in load(f"assets/data/lang/{code}.json")["texts"].items():
        yield f"assets/data/lang/{code}.json", "", english, text
    english, texts = load("lib/l10n/app_en.arb"), load(f"lib/l10n/app_{code}.arb")
    for key, text in english.items():
        if not key.startswith("@"):
            yield f"lib/l10n/app_{code}.arb", key, text, texts[key]
    english, texts = strings("values"), strings(f"values-{code}")
    for key, text in english.items():
        if key in texts:
            yield f"android values-{code}/strings.xml", key, text, texts[key]


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    book = Workbook()
    book.remove(book.active)
    for code, name in LANGS.items():
        sheet = book.create_sheet(name)
        sheet.append(list(COLUMNS))
        for row in rows(code):
            sheet.append([*row, "", "", ""])
        for cell in sheet[1]:
            cell.font = Font(bold=True)
        for column, width in zip("ABCDEFG", COLUMNS.values()):
            sheet.column_dimensions[column].width = width
        for row in sheet.iter_rows(min_row=2):
            for cell in row:
                cell.alignment = Alignment(wrap_text=True, vertical="top")
                # A text such as "=..." is a text, not a formula.
                if isinstance(cell.value, str):
                    cell.data_type = "s"
        sheet.freeze_panes = "A2"
        print(f"{name}: {sheet.max_row - 1} texts")
    book.save(sys.argv[1])


if __name__ == "__main__":
    main()
