#!/usr/bin/env python3
"""Writes the Quran in the IndoPak script, and the font it is drawn with.

    python3 tool/import_indopak.py

Both come from DigitalKhatt, pinned: the text under the MIT License, the font
under the SIL Open Font License 1.1. The text was written for the font.

Three things differ from the source, all in how it is numbered or encoded:
- the ayat are numbered as in the rest of the app, so the basmala of
  Al-Fatiha is its first ayah. The source leaves the basmala unnumbered and
  has the number 6 inside the last ayah; that number is left out and the
  pause sign on it stays;
- one word of 3:78 is written like everywhere else in the text;
- "|" separates the ayah from the pause signs that stand on its end sign.

Nothing is written unless there are 6236 ayat, numbered as expected, and each
has the same consonants as the Tanzil text in assets/data/quran, apart from the
spellings of the IndoPak print in SPELT.
"""

import json
import re
import sys
import unicodedata
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
QURAN = ROOT / "assets/data/quran"
SOURCE = (
    "https://raw.githubusercontent.com/DigitalKhatt/digitalkhatt-js/"
    "37d0f140511ba87a4a8a05995c5b9d8abd582f3d/"
)
SITE = SOURCE + "apps/site-angular/src/"
DIGITS = "٠١٢٣٤٥٦٧٨٩"
END = "\u06dd"

# Same word, other letters in this print: silent or left out waw and yeh, and
# "wa an law" for "wa allaw".
SPELT = {
    "4:15", "6:121", "7:165", "7:166", "14:37", "20:63", "20:71", "20:76",
    "26:49", "2:257", "37:52", "39:34", "55:54", "68:50", "72:16",
}  # fmt: skip

HEADER = """\
# The Quran in the IndoPak script: sura|ayah|text|pause signs on the end sign.
# Written by tool/import_indopak.py; do not edit by hand.
# Text: DigitalKhatt (github.com/DigitalKhatt), MIT License,
# Copyright (c) 2020-present DigitalKhatt contributors.
"""


def fetch(url):
    with urllib.request.urlopen(url, timeout=120) as response:
        return response.read()


def consonants(text):
    letters = (c for c in unicodedata.normalize("NFD", text)
               if unicodedata.category(c) == "Lo")  # fmt: skip
    return re.sub("[اٱء]", "", "".join(letters)).replace("ى", "ي")


def main():
    ayat, words = [], []
    for word in json.loads(fetch(SITE + "app/services/indopak/corpus.json"))["words"]:
        if word.startswith(END):
            ayat.append((" ".join(words), word[1:]))
            words = []
        else:
            words.append(word)
    tanzil = [
        line.split("|", 2)
        for line in (QURAN / "quran-uthmani.txt").read_text("utf-8").splitlines()
        if line and line[0] != "#"
    ]
    if words or len(ayat) != 6236 or len(tanzil) != 6236:
        sys.exit(f"{len(ayat)} ayat")

    out, spelt = [], set()
    for (text, end), (sura, aya, uthmani) in zip(ayat, tanzil):
        place = f"{sura}:{aya}"
        number = "".join(str(DIGITS.index(c)) for c in end if c in DIGITS)
        expected = aya
        if sura == "1" and aya != "7":
            expected = str(int(aya) - 1) if aya != "1" else ""
        if number != expected:
            sys.exit(f"{place}: numbered {number}")
        text = text.replace("\u202e٦", "").replace("ٱللَّهِ", "اللّٰهِ")
        if re.search(f"[{DIGITS}{END}|\u202a-\u202e]", text):
            sys.exit(f"{place}: a number or sign inside the text")
        if aya == "1" and sura not in ("1", "9"):
            uthmani = " ".join(uthmani.split(" ")[4:])
        if consonants(text) != consonants(uthmani):
            spelt.add(place)
        pause = "".join(c for c in end if c not in DIGITS)
        out.append(f"{sura}|{aya}|{text}|{pause}")
    if spelt != SPELT:
        sys.exit(f"Other letters than Tanzil in {sorted(spelt ^ SPELT)[:20]}")

    (QURAN / "quran-indopak.txt").write_text(HEADER + "\n".join(out) + "\n", "utf-8")
    (ROOT / "assets/fonts/DigitalKhattIndoPak.ttf").write_bytes(
        fetch(SITE + "assets/fonts/coretext/DigitalKhattIndoPak.ttf")
    )
    licenses = ROOT / "assets/licenses"
    licenses.mkdir(exist_ok=True)
    for name, path in {
        "digitalkhatt-indopak-font": "packages/wasm/assets/fonts/indopak/LICENSE",
        "digitalkhatt-text": "LICENSE",
    }.items():
        (licenses / f"{name}.txt").write_bytes(fetch(SOURCE + path))
    print(f"{len(out)} ayat")


if __name__ == "__main__":
    main()
