#!/usr/bin/env python3
"""Downloads the tafsirs the app ships, from QuranEnc.com.

The terms are those of import_quranenc.py: the text is not changed, and the app
names the publisher, QuranEnc.com and the version. Run it again before a
release to pick up new versions:

    python3 tool/import_tafsir.py            all of them
    python3 tool/import_tafsir.py KEY ...    only these

Each file has one line of JSON about the book, then one JSON text for each of
the 6,236 ayat, so that the app only has to decode the ayah it shows. "" is an
ayah the book says nothing about, which only the word meanings may do.
"""

import json
import sys
from concurrent.futures import ThreadPoolExecutor

from import_quranenc import API, ROOT, fetch, page_version

OUT = ROOT / "assets/data/quran/tafsir"
WORDS = "arabic_seraj"
KEYS = [
    "arabic_mokhtasar",
    "indonesian_mokhtasar",
    "turkish_mokhtasar",
    "french_mokhtasar",
    "bengali_mokhtasar",
    "hindi_mokhtasar",
    WORDS,
]


def main():
    meta = json.loads((ROOT / "assets/data/quran/quran-meta.json").read_text("utf-8"))
    counts = [sura["ayas"] for sura in meta["suras"]]
    OUT.mkdir(parents=True, exist_ok=True)
    for key in sys.argv[1:] or KEYS:
        version = page_version(key)

        def sura(number):
            rows = fetch(f"{API}/translation/sura/{key}/{number}")["result"]
            found = [(int(r["sura"]), int(r["aya"])) for r in rows]
            if found != [(number, a + 1) for a in range(counts[number - 1])]:
                sys.exit(f"{key} sura {number}: ayat are not as expected")
            notes = [r["aya"] for r in rows if (r["footnotes"] or "").strip()]
            if notes:
                sys.exit(f"{key} sura {number}: footnotes, which the app would lose: {notes}")
            return [r["translation"] or "" for r in rows]

        with ThreadPoolExecutor(4) as pool:
            ayat = [a for rows in pool.map(sura, range(1, 115)) for a in rows]
        empty = [i for i, a in enumerate(ayat) if not a.strip()]
        if len(ayat) != 6236 or (empty and key != WORDS):
            sys.exit(f"{key}: {len(ayat)} ayat, no text for {empty[:20]}")
        head = {"key": key, "version": version, "source": "https://quranenc.com"}
        path = OUT / f"{key}.txt"
        path.write_text(
            "\n".join(json.dumps(x, ensure_ascii=False) for x in [head, *ayat]) + "\n",
            "utf-8",
        )
        print(f"{key} {version}: {path.stat().st_size:,} bytes, {len(empty)} empty")


if __name__ == "__main__":
    main()
