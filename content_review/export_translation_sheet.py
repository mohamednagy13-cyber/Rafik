"""Write every Urdu and Indonesian text beside the Arabic and English.

For a native speaker to check. Corrections are entered by hand into the file
named in the `where` column.

Usage:  python content_review/export_translation_sheet.py [--force]
"""
import csv
import json
import re
import sys
from xml.etree import ElementTree
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
APP = ROOT / "flutter_app"
SHEET = Path(__file__).resolve().parent / "translation_review.csv"
LANGS = ("ar", "en", "ur", "id")
LITERAL = re.compile(r"'((?:[^'\\]|\\.)*)'")


def unescape(text):
    return re.sub(r"\\(.)", r"\1", text)


def interface_rows():
    data = {
        lang: json.loads((APP / f"lib/l10n/app_{lang}.arb").read_text("utf-8"))
        for lang in LANGS
    }
    for key in data["en"]:
        if not key.startswith("@"):
            yield "lib/l10n/app_*.arb", key, [data[l][key] for l in LANGS]


def label_rows():
    path = "assets/data/card_labels.json"
    data = json.loads((APP / path).read_text("utf-8"))
    for group in ("titles", "badgeParts"):
        for arabic, row in data[group].items():
            yield path, group, [arabic, *row]


def hajj_rows():
    path = "lib/models/hajj_step.dart"
    source = (APP / path).read_text("utf-8")
    for block in source.split("  HajjGuideStep(\n    id: ")[1:]:
        step = LITERAL.match(block).group(1)
        for field in ("dayBadge", "title", "location"):
            values = []
            for suffix in ("Ar", "En", "Ur", "Id"):
                found = re.search(rf"\b{field}{suffix}:\s*{LITERAL.pattern}", block)
                values.append(unescape(found.group(1)))
            yield path, f"{step} {field}", values
        rulings = []
        for suffix in ("Ar", "En", "Ur", "Id"):
            body = re.search(rf"rulings{suffix}: \[\n([\s\S]*?)\n    \],", block)
            rulings.append([unescape(t) for t in LITERAL.findall(body.group(1))])
        for number, values in enumerate(zip(*rulings), 1):
            yield path, f"{step} ruling {number}", list(values)


def android_rows():
    """Widget and notification texts."""
    res = APP / "android/app/src/main/res"
    tables = []
    for folder in ("values-ar", "values", "values-ur", "values-in"):
        table = {}
        for node in ElementTree.parse(res / folder / "strings.xml").getroot():
            items = list(node) or [node]
            for number, item in enumerate(items, 1):
                key = node.get("name") + (f" {number}" if list(node) else "")
                table[key] = unescape(item.text or "")
        tables.append(table)
    for key in tables[0]:
        yield "android res/values*/strings.xml", key, [t[key] for t in tables]


def main():
    if SHEET.exists() and "--force" not in sys.argv:
        sys.exit(f"{SHEET} already exists; use --force to overwrite it.")
    count = 0
    with SHEET.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.writer(handle)
        writer.writerow(["where", "item", "arabic", "english", "urdu",
                         "indonesian", "urdu_correction",
                         "indonesian_correction", "reviewer"])
        for rows in (hajj_rows(), interface_rows(), android_rows(),
                     label_rows()):
            for where, item, values in rows:
                writer.writerow([where, item, *values, "", "", ""])
                count += 1
    print(f"Wrote {count} rows to {SHEET}")


if __name__ == "__main__":
    main()
