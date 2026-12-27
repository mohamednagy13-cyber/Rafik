"""What a reviewer approves for each dua. Used by the two dua scripts.

The wording has to equal DuaAbout.wording in
flutter_app/lib/models/dua_about.dart; test/dua_about_test.dart checks it.
"""
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = HERE.parent / "flutter_app" / "assets" / "data"
NOTES = DATA / "dua_notes.json"
QUESTIONS = HERE / "dua_questions.json"

#: Sections from daily_duas.json, hidden in release builds until approved.
DAILY = ("sleep", "travel", "food", "fasting")
SHEETS = {"ar": "مراجعة العالم", "en": "English", "ur": "اردو",
          "id": "Indonesia"}


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def load():
    """Return (notes file, [(id, section, card, about)], translated titles)."""
    notes = read(NOTES)
    titles = read(DATA / "card_labels.json")["titles"]
    cards = []
    for name in ("duas.json", "daily_duas.json"):
        for section, entries in read(DATA / name).items():
            for number, card in enumerate(entries, 1):
                key = f"{section}-{number:02}"
                cards.append((key, section, card, notes["cards"][key]))
    return notes, cards, titles


def translated_title(card, lang, titles):
    return titles[card["title"]][("en", "ur", "id").index(lang)]


def texts(card):
    """The Arabic of a dua: morning and evening forms where it has them."""
    both = [card.get("duaMorning"), card.get("duaEvening")]
    return [t for t in both if t] or [card["dua"]]


def wording(section, card, about, lang, titles):
    if lang == "ar":
        source = [about["type"], *about["refs"]]
        if about.get("weak"):
            source.append("weak")
        return "\n".join(
            [card["title"], *texts(card), card["hint"], " ".join(source)])
    lines = []
    if section in DAILY:
        lines += [translated_title(card, lang, titles), card.get(lang) or ""]
    return "\n".join([*lines, about["note"][lang]])


def digest(text):
    """Spaces and line ends may change on the way through a spreadsheet."""
    return re.sub(r"\s+", " ", text).strip()


def is_approved(section, card, about, lang, titles):
    return (about["review"].get(lang, {}).get("text")
            == wording(section, card, about, lang, titles))
