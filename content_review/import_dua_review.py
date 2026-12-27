"""Copy approvals from the returned dua workbook into dua_notes.json.

A line is approved only with "نعم" (or "yes"), a reviewer's name and a date,
and only if its texts are still the ones in the app. Texts are never changed
here: corrections are listed, to be made by hand and then sent for review
again.

Usage:  python content_review/import_dua_review.py sheet.xlsx
        python content_review/import_dua_review.py sheet.xlsx --write
Needs:  pip install openpyxl
"""
import json
import sys

from openpyxl import load_workbook

from dua_review import NOTES, SHEETS, digest, is_approved, load, wording
from export_dua_sheet import build
from import_guidance_review import NO, YES, normal, show

#: The columns the reviewer fills in; every other one is ours.
THEIRS = ("REVIEW_ok", "REVIEW_comments", "reviewer", "review_date")


def rows(book, lang):
    """Yield {column: value} for one language's sheet."""
    lines = book[SHEETS[lang]].iter_rows(values_only=True)
    header = list(next(lines))
    for values in lines:
        yield dict(zip(header, values))


def apply_book(book, cards, titles):
    """Update the cards' notes in place. Return (approved, errors, corrections)."""
    known = {key: (section, card, about) for key, section, card, about in cards}
    ours = build(everything=True)
    approved, errors, corrections = 0, [], []
    for lang, name in SHEETS.items():
        if name not in book.sheetnames:
            continue
        current = {row["id"]: row for row in rows(ours, lang)}
        for row in rows(book, lang):
            answer = normal(row["REVIEW_ok"]).lower()
            comment = normal(row["REVIEW_comments"])
            key = normal(row["id"])
            where = f"{name} {key}"
            if not answer:
                if comment:
                    errors.append(f"{where}: a comment but no answer")
            elif key not in known:
                errors.append(f"{where}: no such line")
            elif answer in NO:
                known[key][2]["review"].pop(lang, None)
                corrections.append(f"{where}: {comment or '(no comment)'}")
            elif answer not in YES:
                errors.append(f"{where}: unknown answer '{answer}'")
            elif not normal(row["reviewer"]) or not normal(row["review_date"]):
                errors.append(f"{where}: approved without a name or a date")
            elif any(digest(str(row.get(column) or ""))
                     != digest(str(value or ""))
                     for column, value in current[key].items()
                     if column not in THEIRS and column != "للانتباه"):
                errors.append(f"{where}: text differs from the app")
            else:
                section, card, about = known[key]
                about["review"][lang] = {
                    "by": normal(row["reviewer"]),
                    "on": normal(row["review_date"]),
                    "text": wording(section, card, about, lang, titles),
                }
                approved += 1
                if comment:
                    corrections.append(f"{where}: approved, with: {comment}")
    return approved, errors, corrections


if __name__ == "__main__":
    paths = [a for a in sys.argv[1:] if a != "--write"]
    if len(paths) != 1:
        sys.exit(__doc__)
    notes, cards, titles = load()
    approved, errors, corrections = apply_book(
        load_workbook(paths[0]), cards, titles)
    print(f"Approved: {approved}")
    show("Not imported:", errors)
    show("Corrections to make by hand:", corrections)
    for lang in SHEETS:
        ready = sum(is_approved(s, c, a, "ar", titles)
                    and is_approved(s, c, a, lang, titles)
                    for _, s, c, a in cards)
        print(f"{lang}: {ready} of {len(cards)} ready")
    if "--write" in sys.argv:
        NOTES.write_text(json.dumps(notes, ensure_ascii=False, indent=1) + "\n",
                         encoding="utf-8")
        print("\nWritten. Run flutter test, then rebuild.")
    else:
        print("\nPreview only. Add --write to save.")
