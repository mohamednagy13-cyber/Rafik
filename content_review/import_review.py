"""Copy approved sources from the review sheet into duas.json.

A row is imported only when both REVIEW_type and reviewer are filled in.
Dua texts, labels and audio are never changed here: problems are listed so they
can be fixed by hand.

Usage:  python content_review/import_review.py [sheet.csv]          (preview)
        python content_review/import_review.py [sheet.csv] --write  (apply)
"""
import csv
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DUAS = ROOT / "flutter_app" / "assets" / "data" / "duas.json"
SHEET = Path(__file__).resolve().parent / "dua_review_sheet.csv"

TYPES = {
    "قرآن": "quran", "quran": "quran",
    "حديث": "hadith", "hadith": "hadith",
    "أثر": "athar", "athar": "athar",
    "دعاء عام": "general", "general": "general",
}
NO = {"لا", "no"}


def normal(text):
    return " ".join((text or "").split())


def read_rows(path):
    with path.open(encoding="utf-8-sig", newline="") as handle:
        first = handle.readline()
        handle.seek(0)
        delimiter = max(",;\t", key=first.count)
        return list(csv.DictReader(handle, delimiter=delimiter))


def apply_rows(data, rows):
    """Update data in place. Return (imported, errors, follow_ups)."""
    imported, errors, follow_ups = 0, [], []
    for row in rows:
        row_id = normal(row.get("id"))
        for column, what in (("REVIEW_text_ok", "dua text"),
                             ("REVIEW_note_ok", "note under the dua"),
                             ("REVIEW_audio_ok", "audio")):
            if normal(row.get(column)).lower() in NO:
                follow_ups.append(f"{row_id}: fix the {what}. "
                                  f"{normal(row.get('REVIEW_comments'))}")
        entered = normal(row.get("REVIEW_type")).lower()
        if not entered:
            continue
        if not normal(row.get("reviewer")):
            errors.append(f"{row_id}: has a type but no reviewer name")
            continue
        kind = TYPES.get(entered)
        if not kind:
            errors.append(f"{row_id}: unknown type '{entered}'")
            continue
        section, _, number = row_id.rpartition("-")
        cards = data.get(section, [])
        if not number.isdigit() or not 1 <= int(number) <= len(cards):
            errors.append(f"{row_id}: no such dua")
            continue
        card = cards[int(number) - 1]
        if normal(card["dua"]) != normal(row.get("arabic_text")):
            errors.append(f"{row_id}: text differs from the app; not imported")
            continue
        reference = normal(row.get("REVIEW_reference"))
        if not reference and TYPES.get(normal(row.get("proposed_type"))) == kind:
            reference = normal(row.get("proposed_reference"))
        if not reference and kind != "general":
            errors.append(f"{row_id}: type '{entered}' needs a reference")
            continue
        card["sourceType"] = kind
        if reference:
            card["reference"] = reference
        else:
            card.pop("reference", None)
        imported += 1
    return imported, errors, follow_ups


def main():
    args = [a for a in sys.argv[1:] if a != "--write"]
    sheet = Path(args[0]) if args else SHEET
    data = json.loads(DUAS.read_bytes().decode("utf-8"))
    imported, errors, follow_ups = apply_rows(data, read_rows(sheet))
    total = sum(len(v) for v in data.values())
    for title, lines in (("Errors", errors), ("To fix by hand", follow_ups)):
        if lines:
            print(f"\n{title} ({len(lines)}):")
            print("\n".join(f"  {line}" for line in lines))
    print(f"\nApproved rows: {imported} of {total}")
    if "--write" not in sys.argv:
        print("Preview only. Add --write to update duas.json.")
    elif errors:
        sys.exit("Nothing written. Fix the errors first.")
    else:
        # Same layout as the original file: 2-space indent, CRLF line ends.
        text = json.dumps(data, ensure_ascii=False, indent=2)
        DUAS.write_bytes(text.replace("\n", "\r\n").encode("utf-8"))
        print(f"Updated {DUAS}")


if __name__ == "__main__":
    main()
