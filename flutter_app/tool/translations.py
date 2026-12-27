#!/usr/bin/env python3
"""Keeps the languages in assets/data/lang/ in step with the app.

Turkish, French, Bengali, Hindi and Malay content is looked up by its English
text. This collects the English texts from the code and data files and shows
which ones a language does not have yet; the app shows those in English.

    python3 tool/translations.py            what is missing, by language
    python3 tool/translations.py --check    the same, and fail if any is
    python3 tool/translations.py --list tr  the missing texts, one per line
    python3 tool/translations.py --add tr FILE
        add translations from FILE, a JSON object {"English": "translation"}
    python3 tool/translations.py --quran
        copy the meanings of the Quran duas from the shipped editions again
    python3 tool/translations.py --prune    drop texts the app no longer has

Interface texts are in lib/l10n/app_<code>.arb and are counted too.
"""

import ast
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LANG = ROOT / "assets/data/lang"
ARB = ROOT / "lib/l10n"
EDITIONS = {
    "tr": "turkish_shahin",
    "fr": "french_rashid",
    "bn": "bengali_rwwad",
    "hi": "hindi_omari",
    "ms": "malay_basmeih",
}
CODES = ["tr", "fr", "bn", "hi", "ms"]

STRING = r"""(?:r?'(?:[^'\\\n]|\\.)*'|r?"(?:[^"\\\n]|\\.)*")"""
TEXT = rf"{STRING}(?:\s*{STRING})*"
# en: '...', titleEn: '...', rulingsEn: ['...'], _monthsEn = ['...'].
ENGLISH = re.compile(rf"\b(?:en|\w+En)\s*[:=]\s*(\[[^\]]*\]|{TEXT})")


def load(path):
    return json.loads(path.read_text("utf-8"))


def save(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=1) + "\n", "utf-8")


def joined(text):
    """The value of adjacent Dart string literals."""
    return "".join(ast.literal_eval(s) for s in re.findall(STRING, text))


def in_code():
    for path in sorted((ROOT / "lib").rglob("*.dart")):
        if "l10n/gen" in path.as_posix():
            continue
        for match in ENGLISH.finditer(path.read_text("utf-8")):
            value = match.group(1)
            parts = re.findall(TEXT, value) if value[0] == "[" else [value]
            for text in map(joined, parts):
                # Built from parts that are translated on their own.
                if text and "$" not in text:
                    yield text


def quran_cards():
    for cards in load(ROOT / "assets/data/duas.json").values():
        for card in cards:
            if card.get("surahNum") and card.get("startAyah"):
                yield card


def wanted():
    """Every English text, in the order the app has them."""
    texts = dict.fromkeys(in_code())
    labels = load(ROOT / "assets/data/card_labels.json")
    for group in labels.values():
        texts.update(dict.fromkeys(row[0] for row in group.values()))
    for cards in load(ROOT / "assets/data/duas.json").values():
        for card in cards:
            # The Quran's meaning comes from a published translation.
            if not card.get("surahNum"):
                for key in ("en", "enMorning", "enEvening"):
                    if card.get(key):
                        texts[card[key]] = None
    return list(texts)


def missing(code, texts):
    path = LANG / f"{code}.json"
    have = load(path)["texts"] if path.exists() else {}
    return [t for t in texts if t not in have]


def missing_interface(code):
    english = load(ARB / "app_en.arb")
    path = ARB / f"app_{code}.arb"
    have = load(path) if path.exists() else {}
    return [k for k in english if not k.startswith("@") and k not in have]


def refresh_quran():
    counts = [s["ayas"] for s in load(ROOT / "assets/data/quran/quran-meta.json")["suras"]]
    for code, key in EDITIONS.items():
        path = LANG / f"{code}.json"
        data = load(path) if path.exists() else {"texts": {}}
        ayat = load(ROOT / f"assets/data/quran/editions/{key}.json")["ayat"]
        out = {}
        for card in quran_cards():
            sura, first = card["surahNum"], card["startAyah"]
            last = card.get("endAyah") or first
            start = sum(counts[: sura - 1])
            meaning = [ayat[start + a - 1][0] for a in range(first, last + 1)]
            # Footnote numbers point at notes that a dua card does not show.
            out[f"{sura}:{first}-{last}"] = re.sub(r"\s*\[\d+\]", "", " ".join(meaning))
        save(path, {"quranEdition": key, "quran": out, "texts": data["texts"]})


def main():
    args = sys.argv[1:]
    if args[:1] == ["--quran"]:
        return refresh_quran()
    texts = wanted()
    if args[:1] == ["--list"]:
        return print("\n".join(missing(args[1], texts)))
    if args[:1] == ["--add"]:
        path = LANG / f"{args[1]}.json"
        data = load(path) if path.exists() else {"quran": {}, "texts": {}}
        data["texts"].update(load(Path(args[2])))
        known = [t for t in texts if t in data["texts"]]
        rest = [t for t in data["texts"] if t not in set(texts)]
        data["texts"] = {t: data["texts"][t] for t in known + rest}
        return save(path, data)
    if args[:1] == ["--prune"]:
        for code in CODES:
            data = load(LANG / f"{code}.json")
            data["texts"] = {t: v for t, v in data["texts"].items() if t in set(texts)}
            save(LANG / f"{code}.json", data)
        return
    total = 0
    for code in CODES:
        content, interface = missing(code, texts), missing_interface(code)
        total += len(content) + len(interface)
        print(f"{code}: {len(content)} of {len(texts)} content texts and "
              f"{len(interface)} interface texts missing")
    if args[:1] == ["--check"] and total:
        sys.exit(1)


if __name__ == "__main__":
    main()
