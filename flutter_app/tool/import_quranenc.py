#!/usr/bin/env python3
"""Downloads the Quran editions the app ships, from QuranEnc.com.

QuranEnc lets anyone republish them if the text is not changed, the publisher
and QuranEnc.com are named, the version number is shown and the latest version
is used. So this script changes nothing in the text, and the reader shows the
rest. Run it again before a release to pick up new versions:

    python3 tool/import_quranenc.py
"""

import json
import sys
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets/data/quran/editions"
API = "https://quranenc.com/api/v1"
KEYS = [
    "english_saheeh",
    "urdu_junagarhi",
    "indonesian_affairs",
    "arabic_moyassar",
]


def fetch(url):
    for attempt in range(5):
        try:
            request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
            with urllib.request.urlopen(request, timeout=60) as response:
                return json.load(response)
        except (urllib.error.URLError, TimeoutError, json.JSONDecodeError):
            if attempt == 4:
                raise
            time.sleep(2**attempt)


def main():
    meta = json.loads((ROOT / "assets/data/quran/quran-meta.json").read_text("utf-8"))
    counts = [sura["ayas"] for sura in meta["suras"]]
    listed = {t["key"]: t for t in fetch(f"{API}/translations/list")["translations"]}
    OUT.mkdir(parents=True, exist_ok=True)

    for key in KEYS:
        # Tafsir editions may be missing from the list of translations.
        info = listed.get(key, {})

        def sura(number):
            rows = fetch(f"{API}/translation/sura/{key}/{number}")["result"]
            found = [(int(r["sura"]), int(r["aya"])) for r in rows]
            wanted = [(number, a + 1) for a in range(counts[number - 1])]
            if found != wanted:
                sys.exit(f"{key} sura {number}: ayat are not as expected")
            empty = [r["aya"] for r in rows if not r["translation"].strip()]
            if empty:
                sys.exit(f"{key} sura {number}: no text for ayat {empty}")
            return [[r["translation"], r["footnotes"] or ""] for r in rows]

        with ThreadPoolExecutor(4) as pool:
            ayat = [a for rows in pool.map(sura, range(1, 115)) for a in rows]
        if len(ayat) != 6236:
            sys.exit(f"{key}: {len(ayat)} ayat")
        data = {
            "key": key,
            "title": info.get("title", ""),
            "version": info.get("version", ""),
            "source": "https://quranenc.com",
            "ayat": ayat,
        }
        path = OUT / f"{key}.json"
        path.write_text(
            json.dumps(data, ensure_ascii=False, separators=(",", ":")), "utf-8"
        )
        print(f"{key} {data['version'] or 'NO VERSION FOUND'}: {path.stat().st_size:,} bytes")


if __name__ == "__main__":
    main()
