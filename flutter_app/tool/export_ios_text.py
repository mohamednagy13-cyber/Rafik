#!/usr/bin/env python3
"""Writes ios/Shared/native_text.json, the text of the iPhone's notifications
and widgets, from the Android string resources so that both say the same.

Run it after changing a strings.xml, AppLanguage.kt, tool/ios_text.json or the
titles of the adhkar:

    python3 tool/export_ios_text.py

test/ios_text_test.dart fails while the file is out of date.
"""
import json
import re
import xml.etree.ElementTree as ET
from pathlib import Path

APP = Path(__file__).resolve().parent.parent
MAIN = APP / 'android/app/src/main'
# Android still uses the old code for Indonesian.
FOLDERS = {'en': 'values', 'id': 'values-in'}


def clean(raw):
    """Android's escapes and %1$s placeholders, as plain text with {1}."""
    text = (raw or '').strip()
    if len(text) > 1 and text[0] == text[-1] == '"':
        text = text[1:-1]
    text = text.replace('\\n', '\n')
    text = re.sub(r"\\(['\"@?])", r'\1', text)
    text = re.sub(r'%(\d)\$[sd]', r'{\1}', text)
    return text.replace('%%', '%')


def read(code):
    folder = FOLDERS.get(code, f'values-{code}')
    root = ET.parse(MAIN / 'res' / folder / 'strings.xml').getroot()
    out = {e.get('name'): clean(e.text) for e in root.findall('string')}
    for e in root.findall('string-array'):
        out[e.get('name')] = [clean(i.text) for i in e.findall('item')]
    return out


def dua_titles():
    """The English titles of the adhkar on the widget."""
    data = APP / 'assets/data'
    labels = json.loads((data / 'card_labels.json').read_text('utf-8'))['titles']
    out = set()
    for dhikr in json.loads((data / 'duas.json').read_text('utf-8'))['adhkar']:
        for key in ('title', 'titleMorning', 'titleEvening'):
            arabic = re.sub(r'^[٠-٩0-9]+\.\s*', '', dhikr.get(key) or '')
            if arabic in labels:
                out.add(labels[arabic][0])
    return sorted(out)


def main():
    kotlin = (MAIN / 'kotlin/com/umrahduas/umrah_duas/AppLanguage.kt').read_text('utf-8')
    # Arabic, then the lists in the order in which "supported" adds them up.
    languages = ['ar']
    for name in ('labelColumns', 'fileLanguages'):
        listed = re.search(name + r' = listOf\(([^)]*)\)', kotlin).group(1)
        languages += re.findall(r'"([^"]+)"', listed)
    only_ios = json.loads((APP / 'tool/ios_text.json').read_text('utf-8'))
    english = read('en')
    text = {}
    for code in languages:
        text[code] = {**english, **read(code)}
        for key, row in only_ios.items():
            text[code][key] = row.get(code, row['en'])
        # Languages with a file of their own have no column in card_labels.json.
        file = APP / f'assets/data/lang/{code}.json'
        if file.exists():
            texts = json.loads(file.read_text('utf-8'))['texts']
            text[code]['dua_titles'] = {t: texts[t] for t in dua_titles() if t in texts}
    out = APP / 'ios/Shared/native_text.json'
    out.write_text(
        json.dumps({'languages': languages, 'text': text}, ensure_ascii=False, indent=1) + '\n',
        'utf-8',
    )


if __name__ == '__main__':
    main()
