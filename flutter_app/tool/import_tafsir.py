#!/usr/bin/env python3
"""Downloads the tafsirs the app ships, from QuranEnc.com and, for English, QUL.

The terms are those of import_quranenc.py: the text is not changed, and the app
names the publisher, QuranEnc.com and the version. Run it again before a
release to pick up new versions:

    python3 tool/import_tafsir.py            all of them
    python3 tool/import_tafsir.py KEY ...    only these

Each file has one line of JSON about the book, then one JSON text for each of
the 6,236 ayat, so that the app only has to decode the ayah it shows. "" is an
ayah the book says nothing about, which only the word meanings may do. A number
is an ayah without a text of its own: it is the line, counted from 0, of the
ayah in the same passage whose text is shown instead.

QuranEnc.com stopped listing the English Al-Mukhtasar in 2026. The Quranic
Universal Library still offers it, and says that QuranEnc's terms cover it:
https://qul.tarteel.ai/resources/tafsir/266. Its download needs an account, so
the text comes from a public copy of it, pinned to one commit. QUL joins five
ayat to the next one, whose text says nothing about them: they are listed below.
"""

import json
import sys
from concurrent.futures import ThreadPoolExecutor

from import_quranenc import API, ROOT, fetch, page_version

OUT = ROOT / "assets/data/quran/tafsir"
WORDS = "arabic_seraj"
ENGLISH = "english_mokhtasar"
ENGLISH_COPY = (
    "https://raw.githubusercontent.com/spa5k/tafsir_api/"
    "9ae590abdaaa38462f4f91cc141903aa6f72cc23/tafsir/en-tafsir-al-mukhtasar"
)
ENGLISH_VERSION = "2025-06-23"
ENGLISH_JOINED = {(2, 3), (4, 98), (14, 49), (37, 165), (42, 49)}
URDU = "urdu_saadi"
KEYS = [
    "arabic_mokhtasar",
    "indonesian_mokhtasar",
    "turkish_mokhtasar",
    "french_mokhtasar",
    "bengali_mokhtasar",
    "hindi_mokhtasar",
    ENGLISH,
    URDU,
    WORDS,
]


def verses(key, number, count):
    """One text for each ayah."""
    rows = fetch(f"{API}/translation/sura/{key}/{number}")["result"]
    found = [(int(r["sura"]), int(r["aya"])) for r in rows]
    if found != [(number, a + 1) for a in range(count)]:
        sys.exit(f"{key} sura {number}: ayat are not as expected")
    notes = [r["aya"] for r in rows if (r["footnotes"] or "").strip()]
    if notes:
        sys.exit(f"{key} sura {number}: footnotes, which the app would lose: {notes}")
    return [r["translation"] or "" for r in rows]


def english(_, number, count):
    rows = fetch(f"{ENGLISH_COPY}/{number}.json")
    if [r["ayah"] for r in rows] != [a + 1 for a in range(count)]:
        sys.exit(f"{ENGLISH} sura {number}: ayat are not as expected")
    out = [r["text"] for r in rows]
    for sura, aya in ENGLISH_JOINED:
        if sura == number:
            if out[aya - 1] != out[aya]:
                sys.exit(f"{ENGLISH} {sura}:{aya} is no longer joined to the next")
            out[aya - 1] = aya
    return out


def passages(key, number, count):
    """A book by passages: each of its texts, in its order, at the ayah it is on.

    What belongs to no ayah (the sura's name, a passage's translation, what
    leads to the next ayat) goes before the next ayah's text, and what is left
    at the end of the sura after the last one.
    """
    rows = fetch(f"{API}/tafsir/sura/{key}/{number}")["result"]
    texts = [[] for _ in range(count)]
    passage = [None] * count
    before = []
    last = None
    for row in rows:
        ayat = range(row["from_aya"] - 1, row["to_aya"])
        text = row["text"].strip()
        if row["type"] == "المقطع":
            for a in ayat:
                passage[a] = row["id"]
        if not text:
            continue
        if row["type"] == "المقطع" or row["from_aya"] == 0:
            before.append(text)
            continue
        for a in ayat:
            texts[a] += [*before, text]
        before = []
        last = ayat
    if last is None or None in passage:
        sys.exit(f"{key} sura {number}: ayat are not as expected")
    for a in last:
        texts[a] += before
    joined = ["\n\n".join(t) for t in texts]
    out = []
    for a, text in enumerate(joined):
        if a and text and text == joined[a - 1]:
            out.append(a - 1 if isinstance(out[-1], str) else out[-1])
        elif text:
            out.append(text)
        else:
            same = [b for b in range(count) if joined[b] and passage[b] == passage[a]]
            if not same:
                sys.exit(f"{key} {number}:{a + 1}: no text in its passage")
            near = max([b for b in same if b < a], default=same[0])
            while near and joined[near - 1] == joined[near]:
                near -= 1
            out.append(near)
    return out


def main():
    meta = json.loads((ROOT / "assets/data/quran/quran-meta.json").read_text("utf-8"))
    counts = [sura["ayas"] for sura in meta["suras"]]
    listed = {t["key"]: t for t in fetch(f"{API}/tafsirs/list")["tafsirs"]}
    OUT.mkdir(parents=True, exist_ok=True)
    for key in sys.argv[1:] or KEYS:
        version = (
            ENGLISH_VERSION
            if key == ENGLISH
            else listed[key]["version"] if key in listed else page_version(key)
        )
        read = {ENGLISH: english, URDU: passages}.get(key, verses)

        def sura(number):
            start = sum(counts[: number - 1])
            return [
                start + a if isinstance(a, int) else a
                for a in read(key, number, counts[number - 1])
            ]

        with ThreadPoolExecutor(4) as pool:
            ayat = [a for rows in pool.map(sura, range(1, 115)) for a in rows]
        empty = [i for i, a in enumerate(ayat) if isinstance(a, str) and not a.strip()]
        if len(ayat) != 6236 or (empty and key != WORDS):
            sys.exit(f"{key}: {len(ayat)} ayat, no text for {empty[:20]}")
        site = "https://qul.tarteel.ai" if key == ENGLISH else "https://quranenc.com"
        head = {"key": key, "version": version, "source": site}
        path = OUT / f"{key}.txt"
        path.write_text(
            "\n".join(json.dumps(x, ensure_ascii=False) for x in [head, *ayat]) + "\n",
            "utf-8",
        )
        print(f"{key} {version}: {path.stat().st_size:,} bytes, {len(empty)} empty")


if __name__ == "__main__":
    main()
