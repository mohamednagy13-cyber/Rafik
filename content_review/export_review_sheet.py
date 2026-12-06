"""Build the dua review sheet from duas.json.

Proposed values are only copied from what duas.json already says. Nothing is
looked up or guessed: a dua with no source label gets no proposal.

Usage:  python content_review/export_review_sheet.py [--force]
"""
import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DUAS = ROOT / "flutter_app" / "assets" / "data" / "duas.json"
SHEET = Path(__file__).resolve().parent / "dua_review_sheet.csv"

COLUMNS = [
    "id", "title", "arabic_text", "evening_text", "current_label",
    "current_note", "proposed_type", "proposed_reference", "check_note",
    "REVIEW_type", "REVIEW_reference", "REVIEW_text_ok", "REVIEW_note_ok",
    "REVIEW_audio_ok", "REVIEW_comments", "reviewer", "review_date",
]
TYPE_AR = {"quran": "قرآن", "hadith": "حديث"}

# Differences from the mushaf text (Tanzil) found by the app's test
# flutter_app/test/quran_test.dart. Keep in step with its known-issue list.
MUSHAF_DIFFERENCES = {
    "quran-38": (
        "يختلف عن نص المصحف في مريم 5: حُذف أول الآية «وَإِنِّي خِفْتُ "
        "الْمَوَالِيَ مِن وَرَائِي وَكَانَتِ امْرَأَتِي عَاقِرًا» دون علامة "
        "حذف، وفي التطبيق «وَهَبْ» وفي المصحف «فَهَبْ». يُرجى تصحيح النص "
        "من المصحف"
    ),
}
COLLECTIONS = re.compile(
    "البخاري|مسلم|الترمذي|داود|ماجه|النسائي|أحمد|متفق|البيهقي|الحاكم|حبان"
    "|عبد الرزاق|صحيح الجامع"
)


def quran_reference(section, card):
    start, end = card["startAyah"], card.get("endAyah") or card["startAyah"]
    ayat = f"الآية {start}" if start == end else f"الآيات {start}-{end}"
    named = re.search(r"سورة [^()•]+", card["badge"])
    if section == "quran":
        surah = card["title"]
    elif named:
        surah = named.group(0).strip()
    else:
        surah = f"القرآن، سورة رقم {card['surahNum']}"
    # Text first, so spreadsheet programs never read the value as a time.
    return f"{surah}، {ayat}"


def propose(section, card):
    """Return (type, reference, note for the reviewer)."""
    badge = card["badge"]
    label = badge.split("•")[-1].strip()
    text = card["dua"].strip()
    if card.get("surahNum"):
        note = ""
        if not (text.startswith("﴿") and text.endswith("﴾")):
            note = "النص ليس بين قوسي الآية كاملاً: تأكد من عدم وجود إضافة على الآية"
        if COLLECTIONS.search(badge):
            note = (note + " | " if note else "") + f"البطاقة تذكر أيضاً: {label}"
        return "quran", quran_reference(section, card), note
    if COLLECTIONS.search(badge):
        return "hadith", label, ""
    if "أثر" in label or "مأثور" in label or "مقتبس" in label:
        return "", "", f"التسمية «{label}» بلا مصدر محدد"
    return "", "", "لا يوجد مصدر في البطاقة"


def main():
    if SHEET.exists() and "--force" not in sys.argv:
        sys.exit(f"{SHEET} already exists. It may hold review work; "
                 "use --force to overwrite it.")
    data = json.loads(DUAS.read_text(encoding="utf-8"))
    rows = []
    for section, cards in data.items():
        for number, card in enumerate(cards, 1):
            kind, reference, note = propose(section, card)
            row_id = f"{section}-{number:02d}"
            note = " | ".join(filter(None, [MUSHAF_DIFFERENCES.get(row_id), note]))
            row = dict.fromkeys(COLUMNS, "")
            row.update(
                id=row_id,
                title=card["title"],
                arabic_text=card["dua"],
                evening_text=card.get("duaEvening", ""),
                current_label=card["badge"],
                current_note=card["hint"],
                proposed_type=TYPE_AR.get(kind, ""),
                proposed_reference=reference,
                check_note=note,
            )
            rows.append(row)
    # utf-8-sig so Excel shows Arabic correctly.
    with SHEET.open("w", encoding="utf-8-sig", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=COLUMNS)
        writer.writeheader()
        writer.writerows(rows)
    proposed = sum(1 for r in rows if r["proposed_type"])
    print(f"Wrote {len(rows)} rows to {SHEET}")
    print(f"With a proposal: {proposed}. Blank for the reviewer: "
          f"{len(rows) - proposed}.")


if __name__ == "__main__":
    main()
