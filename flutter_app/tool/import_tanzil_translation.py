#!/usr/bin/env python3
"""Downloads the Malay translation the app ships, from tanzil.net.

QuranEnc.com, where the other editions come from, has no Malay one. Tanzil lets
its translations be used for non-commercial purposes only: anything sold, or
paid for by advertising, needs the publisher's permission. Nothing in the text
is changed. Run it again before a release to pick up corrections:

    python3 tool/import_tanzil_translation.py
"""

import json
import re
import sys
import urllib.request
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets/data/quran/editions"
KEYS = {"ms.basmeih": "malay_basmeih"}


def main():
    meta = json.loads((ROOT / "assets/data/quran/quran-meta.json").read_text("utf-8"))
    wanted = [
        (s, a + 1)
        for s, sura in enumerate(meta["suras"], 1)
        for a in range(sura["ayas"])
    ]
    for tanzil, key in KEYS.items():
        url = f"https://tanzil.net/trans/{tanzil}"
        request = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(request, timeout=120) as response:
            lines = response.read().decode("utf-8").splitlines()
        rows = [ln.split("|", 2) for ln in lines if ln.strip() and ln[0] != "#"]
        if [(int(s), int(a)) for s, a, _ in rows] != wanted:
            sys.exit(f"{key}: ayat are not as expected")
        if any(not text.strip() for _, _, text in rows):
            sys.exit(f"{key}: an ayah has no text")
        updated = re.search(r"Last Update: (.+)", "\n".join(lines)).group(1).strip()
        data = {
            "key": key,
            # Tanzil gives a date and no number.
            "version": datetime.strptime(updated, "%B %d, %Y").strftime("%Y-%m-%d"),
            "source": "https://tanzil.net/trans/",
            "ayat": [[text, ""] for _, _, text in rows],
        }
        path = OUT / f"{key}.json"
        path.write_text(
            json.dumps(data, ensure_ascii=False, separators=(",", ":")), "utf-8"
        )
        print(f"{key} {data['version']}: {path.stat().st_size:,} bytes")


if __name__ == "__main__":
    main()
