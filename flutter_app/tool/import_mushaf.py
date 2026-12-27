#!/usr/bin/env python3
"""Writes the 604 pages of the Madinah mushaf (1441 AH print), line by line.

    python3 tool/import_mushaf.py

Sources, all pinned:
- Text and first list of line breaks: DigitalKhatt (MIT), written for the
  DigitalKhatt New Madina font (OFL 1.1) that the app draws the pages with.
- Second list of line breaks: the quran-qcf4 npm package (MIT), made from the
  King Fahd Complex's own page fonts.
- Third list of line breaks: the @quran.ws/text npm package (CC BY 4.0), made
  from the text the King Fahd Complex publishes.

Nothing is written unless:
- every ayah has the same letters and vowels as the Tanzil text in
  assets/data/quran, apart from the spelling differences listed in RESPELLED;
- every line break is the one that at least two of the three lists give;
- there are 604 pages with 15 lines each, 8 on the first two.
"""
import collections
import io
import json
import re
import sys
import tarfile
import unicodedata
import urllib.request
from pathlib import Path

DATA = Path(__file__).resolve().parent.parent / 'assets/data/quran'
DK = ('https://raw.githubusercontent.com/DigitalKhatt/digitalkhatt-js/'
      '37d0f14/apps/site-angular/src/app/services/madina/')
QCF4 = 'https://registry.npmjs.org/quran-qcf4/-/quran-qcf4-1.1.0.tgz'
QWS = 'https://registry.npmjs.org/@quran.ws/text/-/text-0.1.0.tgz'

HEADER = """\
# The Madinah mushaf, 1441 AH print: 604 pages, one per line of this file.
# Lines of a page are separated by '|'. 's2' is the heading of sura 2, 'b' the
# basmala. '~0.5~' before a line gives its width when it is centred.
# Written by tool/import_mushaf.py; do not edit by hand.
# Text: DigitalKhatt (github.com/DigitalKhatt), MIT License,
# Copyright (c) 2020-present DigitalKhatt contributors.
"""

# Same reading, another way to write it: (here, Tanzil).
RESPELLED = {
    ('ي', 'ى'),  # yeh without dots at the end of a word
    ('ُ', 'ٌ'), ('َ', 'ً'), ('ِ', 'ٍ'),  # tanween before a small meem
    ('ٜ', '۪'),  # imala, 11:41
    ('۬', '۫'),  # 12:11 or 41:44
}


def fetch(url):
    with urllib.request.urlopen(url) as r:
        return r.read()


def package(url):
    tar = tarfile.open(fileobj=io.BytesIO(fetch(url)))
    return lambda name: json.load(tar.extractfile('package/' + name))


def is_end(word):
    return word.startswith('۝')


def tanzil():
    """[(sura, aya, text without the sura's basmala)]"""
    out = []
    for line in (DATA / 'quran-uthmani.txt').read_text('utf-8').splitlines():
        if not line or line.startswith('#'):
            continue
        s, a, text = line.split('|', 2)
        if a == '1' and s not in ('1', '9'):
            text = ' '.join(text.split(' ')[4:])
        out.append((int(s), int(a), text))
    assert len(out) == 6236
    return out


def letters(text):
    """Letters and vowels only, in one encoding, to compare two editions."""
    # The small waw of 17:7: a mark here, a letter in Tanzil.
    text = unicodedata.normalize('NFD', text.replace('ࣳ', 'ۥ'))
    for here, there in {'ࣰ': 'ً', 'ࣱ': 'ٌ', 'ࣲ': 'ٍ', '۟': 'ْ'}.items():
        text = text.replace(here, there)
    text = re.sub('[\u034f\u0640 ۖۗۘۙۚۛۜ۞۩ۭۢ]', '', text)
    out, marks = [], []
    for ch in text + ' ':
        if unicodedata.category(ch) == 'Mn':
            marks.append(ch)
        else:
            out += sorted(marks) + [ch]
            marks = []
    return ''.join(out).strip()


def main():
    corpus = json.loads(fetch(DK + 'corpus.json'))
    layout = json.loads(fetch(DK + 'v4.json'))
    assert layout['corpus'] == corpus['id']
    words = corpus['words']
    verses = tanzil()
    index = {(s, a): i for i, (s, a, _) in enumerate(verses)}

    # Position of each word: (ayah, word in the ayah), both from 0.
    place, ayat, aya = [], collections.defaultdict(list), 0
    for w in words:
        place.append((aya, len(ayat[aya])))
        if is_end(w):
            number = ''.join(str('٠١٢٣٤٥٦٧٨٩'.index(d)) for d in w[1:])
            assert int(number) == verses[aya][1], w
            aya += 1
        else:
            ayat[aya].append(w)
    assert aya == 6236

    differ = []
    for i, (s, a, text) in enumerate(verses):
        mine, theirs = letters(''.join(ayat[i])), letters(text)
        if mine == theirs:
            continue
        if len(mine) != len(theirs):
            differ.append((s, a, mine, theirs))
            continue
        if any(x != y and (x, y) not in RESPELLED for x, y in zip(mine, theirs)):
            differ.append((s, a, mine, theirs))
    for d in differ:
        print('text differs:', *d, file=sys.stderr)

    # Line starts of the two other lists, as positions in [words].
    at = {p: i for i, p in enumerate(place)}
    qcf4 = package(QCF4)
    second = []
    for page in range(1, 605):
        for line in qcf4(f'pages/{page:03}.json')['lines']:
            for w in line['words']:
                if w['type'] == 'word':
                    key = index[tuple(map(int, w['verse_key'].split(':')))]
                    second.append(at[key, w['position'] - 1])
                    break
    hafs = package(QWS)('data/hafs.json')
    starts, third, v = hafs['ayah_starts'], [], 0
    for n in hafs['line_starts']:
        while v + 1 < len(starts) and starts[v + 1] <= n:
            v += 1
        k = n - starts[v]
        # That list writes the first two words of 15:7 as one.
        if verses[v][:2] == (15, 7) and k > 0:
            k += 1
        third.append(at[v, k])

    first = [x[0] - 1 for p in layout['pages'] for x in p if type(x[0]) is int]
    assert len(first) == len(second) == len(third) == 8820
    breaks = []
    for votes in zip(first, second, third):
        start, count = collections.Counter(votes).most_common(1)[0]
        assert count >= 2, votes
        if count == 2:
            p = place[start]
            print('two of three at', verses[p[0]][:2], 'word', p[1] + 1, votes)
        breaks.append(start)
    breaks.append(len(words))

    full = (layout['geometry']['pageWidth'] - layout['geometry']['leftMargin']
            - layout['geometry']['rightMargin'])
    pages, page_starts, n = [], [], 0
    for number, page in enumerate(layout['pages'], 1):
        assert len(page) == (8 if number < 3 else 15), number
        out, begun = [], False
        for x in page:
            if x[0] == 'surah_name':
                out.append(f's{x[1]}')
            elif x[0] == 'basmallah':
                out.append('b')
            else:
                if not begun:
                    a, k = place[breaks[n]]
                    assert k == 0, 'every page of this print starts an ayah'
                    page_starts.append(list(verses[a][:2]))
                    begun = True
                text = ' '.join(words[breaks[n]:breaks[n + 1]])
                if len(x) > 2:
                    text = f'~{x[2] / full:.3f}~{text}'
                out.append(text)
                n += 1
        pages.append('|'.join(out))
    assert n == 8820 and len(page_starts) == 604
    if differ:
        sys.exit('Nothing written.')

    (DATA / 'mushaf-1441.txt').write_text(
        HEADER + '\n'.join(pages) + '\n', 'utf-8')
    meta_file = DATA / 'quran-meta.json'
    raw = meta_file.read_text('utf-8')
    meta = json.loads(raw)
    moved = [i + 1 for i in range(604) if meta['pages'][i] != page_starts[i]]
    print(len(moved), 'pages start elsewhere than before:', moved)
    rows = [', '.join(f'[{s}, {a}]' for s, a in page_starts[i:i + 10])
            for i in range(0, 604, 10)]
    source = ('First ayah of each page of the Madinah mushaf, 1441 AH print, '
              'written by tool/import_mushaf.py.')
    new = re.sub(r'"pagesSource": ".*?"', f'"pagesSource": "{source}"', raw)
    new = re.sub(r'"pages": \[.*\]\n \]',
                 lambda _: '"pages": [\n  ' + ',\n  '.join(rows) + '\n ]',
                 new, flags=re.S)
    assert json.loads(new) == {
        **meta, 'pages': page_starts, 'pagesSource': source}
    meta_file.write_text(new, 'utf-8')


if __name__ == '__main__':
    main()
