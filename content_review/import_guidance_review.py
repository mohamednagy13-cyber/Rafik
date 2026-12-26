"""Copy approvals from the returned guidance workbook into guidance.json.

A line is approved only with "نعم" (or "yes") and a reviewer's name, and only
if its text is still the one in the app. Texts are never changed here:
corrections are listed, to be made by hand and then sent for review again.

Usage:  python content_review/import_guidance_review.py sheet.xlsx
        python content_review/import_guidance_review.py sheet.xlsx --write
Needs:  pip install openpyxl
"""
import datetime
import json
import sys
from pathlib import Path

from openpyxl import load_workbook

from export_guidance_sheet import GUIDANCE, SHEETS, all_items, wording

YES, NO = {"نعم", "yes"}, {"لا", "no"}


def normal(value):
    if isinstance(value, datetime.date):
        return value.isoformat()[:10]
    return " ".join(str(value or "").split())


def apply_book(data, book):
    """Update data in place. Return (approved, errors, corrections)."""
    items = {item["id"]: item for _, _, item in all_items(data)}
    approved, errors, corrections = 0, [], []
    for lang, name in SHEETS.items():
        if name not in book.sheetnames:
            continue
        rows = book[name].iter_rows(values_only=True)
        header = list(next(rows))
        text_column = "النص" if lang == "ar" else name
        for values in rows:
            row = dict(zip(header, values))
            answer = normal(row["REVIEW_ok"]).lower()
            comment = normal(row["REVIEW_comments"])
            where = f"{name} {normal(row['id'])}"
            if not answer:
                if comment:
                    errors.append(f"{where}: a comment but no answer")
                continue
            item = items.get(normal(row["id"]))
            if not item:
                errors.append(f"{where}: no such line")
            elif answer in NO:
                item["review"].pop(lang, None)
                corrections.append(f"{where}: {comment or '(no comment)'}")
            elif answer not in YES:
                errors.append(f"{where}: unknown answer '{answer}'")
            elif not normal(row["reviewer"]) or not normal(row["review_date"]):
                errors.append(f"{where}: approved without a name or a date")
            elif normal(row[text_column]) != normal(wording(item, lang)):
                errors.append(f"{where}: text differs from the app")
            else:
                item["review"][lang] = {
                    "by": normal(row["reviewer"]),
                    "on": normal(row["review_date"]),
                    "text": wording(item, lang),
                }
                approved += 1
                if comment:
                    corrections.append(f"{where}: approved, with: {comment}")
    return approved, errors, corrections


def show(title, lines):
    if lines:
        print(f"\n{title}")
        for line in lines:
            print(f"  - {line}")


if __name__ == "__main__":
    paths = [a for a in sys.argv[1:] if a != "--write"]
    if len(paths) != 1:
        sys.exit(__doc__)
    data = json.loads(GUIDANCE.read_text(encoding="utf-8"))
    approved, errors, corrections = apply_book(data, load_workbook(paths[0]))
    print(f"Approved: {approved}")
    show("Not imported:", errors)
    show("Corrections to make by hand:", corrections)
    for topic in data["topics"]:
        items = [i for t, _, i in all_items(data) if t is topic]
        ready = [lang for lang in SHEETS
                 if all(i["review"].get(code, {}).get("text") == wording(i, code)
                        for i in items for code in ("ar", lang))]
        print(f"{topic['id']}: ready in {', '.join(ready) or 'no language'}")
    if "--write" in sys.argv:
        GUIDANCE.write_text(
            json.dumps(data, ensure_ascii=False, indent=1) + "\n",
            encoding="utf-8")
        print("\nWritten. Run flutter test, then rebuild.")
    else:
        print("\nPreview only. Add --write to save.")
