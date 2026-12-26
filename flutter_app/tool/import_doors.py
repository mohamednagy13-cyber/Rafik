#!/usr/bin/env python3
"""Writes lib/models/mosque_doors.dart from OpenStreetMap.

    python3 tool/import_doors.py

The data is (c) OpenStreetMap contributors, ODbL. Run again when the doors are
renumbered or remapped, read the diff, and test.
"""

import json
import os
import re
import urllib.request

API = 'https://api.openstreetmap.org/api/0.6/map.json?bbox='
HARAM_BBOX = '39.8225,21.4203,39.8280,21.4264'
NABAWI_BBOX = '39.6070,24.4650,39.6150,24.4715'
OUT = os.path.join(os.path.dirname(__file__), '..', 'lib', 'models',
                   'mosque_doors.dart')

# The map still carries these three gates' numbers from before the renumbering.
# SPA (spa.gov.sa/N2307711, 28 April 2025) gives 45 and 62; 55 is the number
# the map's own name for Al-Quds carried until 2021.
RENUMBERED = {
    4318154227: '45',  # Al-Fath, mapped as 30
    4318154228: '62',  # Umrah, mapped as 40
    6297046470: '55',  # Al-Quds, mapped as 35
}
# Gates the map names without a number tag.
UNNUMBERED = {
    4562384977: '19',   # As-Salam
    5875587679: '100',  # King Abdullah
    5875608247: '5',    # Ajyad
}

# number: (ar, en, ur, id)
HARAM_NAMES = {
    '1': ('باب الملك عبدالعزيز', 'King Abdulaziz Gate', 'باب شاہ عبدالعزیز', 'Gerbang Raja Abdulaziz'),
    '3': ('باب أجياد', 'Ajyad Gate', 'باب اجیاد', 'Gerbang Ajyad'),
    '5': ('باب أجياد', 'Ajyad Gate', 'باب اجیاد', 'Gerbang Ajyad'),
    '13': ('باب الصفا', 'As-Safa Gate', 'باب الصفا', 'Gerbang Safa'),
    '14': ('باب النبي', 'An-Nabi Gate', 'باب النبی', 'Gerbang Nabi'),
    '16': ('سلم الأرقم', 'Al-Arqam Escalator', 'باب ارقم', 'Eskalator Al-Arqam'),
    '17': ('باب علي', 'Ali Gate', 'باب علی', 'Gerbang Ali'),
    '19': ('باب السلام', 'As-Salam Gate', 'باب السلام', 'Gerbang Salam'),
    '21': ('جسر باب بني شيبة', 'Bani Shaibah Bridge', 'باب بنی شیبہ پل', 'Jembatan Bani Syaibah'),
    '22': ('باب بني شيبة', 'Bani Shaibah Gate', 'باب بنی شیبہ', 'Gerbang Bani Syaibah'),
    '25': ('باب المروة', 'Al-Marwah Gate', 'باب المروہ', 'Gerbang Marwah'),
    '28': ('باب قريش', 'Quraish Gate', 'باب قریش', 'Gerbang Quraisy'),
    '39': ('باب الحديبية', 'Al-Hudaybiyah Gate', 'باب الحدیبیہ', 'Gerbang Hudaibiyah'),
    '45': ('باب الفتح', 'Al-Fath Gate', 'باب الفتح', 'Gerbang Fath'),
    '55': ('باب القدس', 'Al-Quds Gate', 'باب القدس', 'Gerbang Quds'),
    '62': ('باب العمرة', 'Umrah Gate', 'باب العمرہ', 'Gerbang Umrah'),
    '79': ('باب الملك فهد', 'King Fahd Gate', 'باب شاہ فہد', 'Gerbang Raja Fahd'),
    '100': ('باب الملك عبدالله', 'King Abdullah Gate', 'باب شاہ عبداللہ', 'Gerbang Raja Abdullah'),
}
# Keyed by the first number on the door.
NABAWI_NAMES = {
    '1': ('باب السلام', 'As-Salam Gate', 'باب السلام', 'Pintu Salam'),
    '2': ('باب أبي بكر الصديق', 'Abu Bakr Gate', 'باب ابوبکر', 'Pintu Abu Bakar'),
    '3': ('باب الرحمة', 'Ar-Rahmah Gate', 'باب الرحمۃ', 'Pintu Rahmah'),
    '4': ('باب الهجرة', 'Al-Hijrah Gate', 'باب الہجرۃ', 'Pintu Hijrah'),
    '5': ('باب قباء', 'Quba Gate', 'باب قبا', 'Pintu Quba'),
    '7': ('باب الملك سعود', 'King Saud Gate', 'باب شاہ سعود', 'Pintu Raja Saud'),
    '10': ('باب العقيق', 'Al-Aqiq Gate', 'باب العقیق', 'Pintu Aqiq'),
    '12': ('باب المجيدي', 'Al-Majidi Gate', 'باب المجیدی', 'Pintu Majidi'),
    '16': ('باب عمر بن الخطاب', 'Umar Gate', 'باب عمر', 'Pintu Umar'),
    '18': ('باب عمر بن الخطاب', 'Umar Gate', 'باب عمر', 'Pintu Umar'),
    '19': ('باب بدر', 'Badr Gate', 'باب بدر', 'Pintu Badar'),
    '20': ('باب الملك فهد', 'King Fahd Gate', 'باب شاہ فہد', 'Pintu Raja Fahd'),
    '23': ('باب أحد', 'Uhud Gate', 'باب احد', 'Pintu Uhud'),
    '24': ('باب عثمان بن عفان', 'Uthman Gate', 'باب عثمان', 'Pintu Utsman'),
    '28': ('باب علي بن أبي طالب', 'Ali Gate', 'باب علی', 'Pintu Ali'),
    '31': ('باب أبي ذر', 'Abu Dharr Gate', 'باب ابوذر', 'Pintu Abu Dzar'),
    '33': ('باب الملك عبدالعزيز', 'King Abdulaziz Gate', 'باب شاہ عبدالعزیز', 'Pintu Raja Abdulaziz'),
    '37': ('باب مكة', 'Makkah Gate', 'باب مکہ', 'Pintu Makkah'),
    '38': ('باب بلال', 'Bilal Gate', 'باب بلال', 'Pintu Bilal'),
    '39': ('باب النساء', 'An-Nisa Gate', 'باب النساء', 'Pintu Nisa'),
    '40': ('باب جبريل', 'Jibril Gate', 'باب جبریل', 'Pintu Jibril'),
    '41': ('باب البقيع', 'Al-Baqi Gate', 'باب البقیع', 'Pintu Baqi'),
}


def nodes(bbox):
    request = urllib.request.Request(API + bbox,
                                     headers={'User-Agent': 'map-import/1.0'})
    with urllib.request.urlopen(request, timeout=180) as response:
        elements = json.load(response)['elements']
    return [(e['id'], (round(e['lat'], 6), round(e['lon'], 6)), e.get('tags', {}))
            for e in elements if e['type'] == 'node' and e.get('tags')]


def haram():
    doors = {}
    for node, at, tags in nodes(HARAM_BBOX):
        entrance = 'entrance' in tags or tags.get('door') == 'hinged'
        if tags.get('door') == 'no' or tags.get('access') == 'no':
            continue
        number = RENUMBERED.get(node) or UNNUMBERED.get(node)
        if number is None and entrance and tags.get('ref', '').isdigit():
            number = tags['ref']
        if number:
            doors.setdefault(number, []).append(at)
    return [(n, False, sorted(doors[n]), HARAM_NAMES.get(n))
            for n in sorted(doors, key=int)]


def nabawi():
    numbered, women = {}, []
    for _, at, tags in nodes(NABAWI_BBOX):
        name = tags.get('name', '')
        if 'الروضة' in name:  # the Rawdah's own queue, not a door of the mosque
            continue
        female = 'النساء' in name or 'Women' in name
        if tags.get('historic') == 'city_gate':
            digits = re.findall(r'\d+', name)
        elif tags.get('barrier') == 'gate':
            digits = re.findall(r'\d{3}', name)
        else:
            continue
        if digits:
            number = ', '.join(digits)
            door = numbered.setdefault(number, {'women': female, 'at': []})
            door['at'].append(at)
        elif female:
            women.append(at)
    doors = []
    for number in sorted(numbered, key=lambda n: int(n.split(',')[0])):
        first = number.split(',')[0]
        doors.append((number, numbered[number]['women'],
                      sorted(numbered[number]['at']), NABAWI_NAMES.get(first)))
    return doors + [(None, True, [at], None) for at in sorted(women)]


def dart(doors):
    def text(value):
        return "'" + value.replace("'", "\\'") + "'"

    lines = []
    for number, women, openings, name in doors:
        lines.append('  Door(')
        if number:
            lines.append(f'    number: {text(number)},')
        if women:
            lines.append('    women: true,')
        if name:
            ar, en, ur, id_ = map(text, name)
            lines += ['    name: LocalText(', f'      ar: {ar},',
                      f'      en: {en},', f'      ur: {ur},',
                      f'      id: {id_},', '    ),']
        points = ', '.join(f'({lat}, {lng})' for lat, lng in openings)
        lines += [f'    openings: [{points}],', '  ),']
    return '\n'.join(lines)


def main():
    haram_doors, nabawi_doors = haram(), nabawi()
    # A broken download must not quietly empty the lists.
    assert len(haram_doors) > 100 and len(nabawi_doors) > 70, (
        len(haram_doors), len(nabawi_doors))
    with open(OUT, 'w', encoding='utf-8') as out:
        out.write(f'''// Written by tool/import_doors.py; do not edit by hand.
// Door positions (c) OpenStreetMap contributors (ODbL).

import 'holy_places.dart';

/// Masjid al-Haram. A door with several openings appears once.
const List<Door> kHaramDoors = [
{dart(haram_doors)}
];

/// The Prophet's Mosque: its doors, the courtyard gates (300 and up), then the
/// courtyard's unnumbered entrances for women.
const List<Door> kNabawiDoors = [
{dart(nabawi_doors)}
];
''')
    print(len(haram_doors), 'Haram doors,', len(nabawi_doors), 'Madinah doors')


if __name__ == '__main__':
    main()
