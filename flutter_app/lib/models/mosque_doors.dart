// Written by tool/import_doors.py; do not edit by hand.
// Door positions (c) OpenStreetMap contributors (ODbL).

import 'holy_places.dart';

/// Masjid al-Haram. A door with several openings appears once.
const List<Door> kHaramDoors = [
  Door(
    number: '1',
    name: LocalText(
      ar: 'باب الملك عبدالعزيز',
      en: 'King Abdulaziz Gate',
      ur: 'باب شاہ عبدالعزیز',
      id: 'Gerbang Raja Abdulaziz',
    ),
    openings: [(21.421045, 39.825841)],
  ),
  Door(
    number: '2',
    openings: [(21.421041, 39.826273)],
  ),
  Door(
    number: '3',
    name: LocalText(
      ar: 'باب أجياد',
      en: 'Ajyad Gate',
      ur: 'باب اجیاد',
      id: 'Gerbang Ajyad',
    ),
    openings: [(21.421065, 39.826406)],
  ),
  Door(
    number: '4',
    openings: [(21.421187, 39.826605)],
  ),
  Door(
    number: '5',
    name: LocalText(
      ar: 'باب أجياد',
      en: 'Ajyad Gate',
      ur: 'باب اجیاد',
      id: 'Gerbang Ajyad',
    ),
    openings: [(21.421306, 39.826853)],
  ),
  Door(
    number: '13',
    name: LocalText(
      ar: 'باب الصفا',
      en: 'As-Safa Gate',
      ur: 'باب الصفا',
      id: 'Gerbang Safa',
    ),
    openings: [(21.421935, 39.827658)],
  ),
  Door(
    number: '14',
    name: LocalText(
      ar: 'باب النبي',
      en: 'An-Nabi Gate',
      ur: 'باب النبی',
      id: 'Gerbang Nabi',
    ),
    openings: [(21.422201, 39.827678)],
  ),
  Door(
    number: '15',
    openings: [(21.422349, 39.827661)],
  ),
  Door(
    number: '16',
    name: LocalText(
      ar: 'سلم الأرقم',
      en: 'Al-Arqam Escalator',
      ur: 'باب ارقم',
      id: 'Eskalator Al-Arqam',
    ),
    openings: [(21.422498, 39.82774)],
  ),
  Door(
    number: '17',
    name: LocalText(
      ar: 'باب علي',
      en: 'Ali Gate',
      ur: 'باب علی',
      id: 'Gerbang Ali',
    ),
    openings: [(21.422952, 39.827579)],
  ),
  Door(
    number: '19',
    name: LocalText(
      ar: 'باب السلام',
      en: 'As-Salam Gate',
      ur: 'باب السلام',
      id: 'Gerbang Salam',
    ),
    openings: [(21.423032, 39.827566)],
  ),
  Door(
    number: '20',
    openings: [(21.42407, 39.827491)],
  ),
  Door(
    number: '21',
    name: LocalText(
      ar: 'جسر باب بني شيبة',
      en: 'Bani Shaibah Bridge',
      ur: 'باب بنی شیبہ پل',
      id: 'Jembatan Bani Syaibah',
    ),
    openings: [(21.424463, 39.827387)],
  ),
  Door(
    number: '22',
    name: LocalText(
      ar: 'باب بني شيبة',
      en: 'Bani Shaibah Gate',
      ur: 'باب بنی شیبہ',
      id: 'Gerbang Bani Syaibah',
    ),
    openings: [(21.424689, 39.827357)],
  ),
  Door(
    number: '23',
    openings: [(21.424818, 39.827406)],
  ),
  Door(
    number: '24',
    openings: [(21.425185, 39.827404)],
  ),
  Door(
    number: '25',
    name: LocalText(
      ar: 'باب المروة',
      en: 'Al-Marwah Gate',
      ur: 'باب المروہ',
      id: 'Gerbang Marwah',
    ),
    openings: [(21.425309, 39.827388), (21.425318, 39.827387)],
  ),
  Door(
    number: '26',
    openings: [(21.425469, 39.827169)],
  ),
  Door(
    number: '27',
    openings: [(21.425456, 39.827042)],
  ),
  Door(
    number: '28',
    name: LocalText(
      ar: 'باب قريش',
      en: 'Quraish Gate',
      ur: 'باب قریش',
      id: 'Gerbang Quraisy',
    ),
    openings: [(21.425443, 39.826923)],
  ),
  Door(
    number: '31',
    openings: [(21.424079, 39.825929)],
  ),
  Door(
    number: '33',
    openings: [(21.424024, 39.825646)],
  ),
  Door(
    number: '35',
    openings: [(21.425278, 39.826732)],
  ),
  Door(
    number: '36',
    openings: [(21.423671, 39.825029), (21.425188, 39.826743)],
  ),
  Door(
    number: '37',
    openings: [(21.423573, 39.824912)],
  ),
  Door(
    number: '38',
    openings: [(21.425116, 39.826752)],
  ),
  Door(
    number: '39',
    name: LocalText(
      ar: 'باب الحديبية',
      en: 'Al-Hudaybiyah Gate',
      ur: 'باب الحدیبیہ',
      id: 'Gerbang Hudaibiyah',
    ),
    openings: [(21.423354, 39.824743)],
  ),
  Door(
    number: '41',
    openings: [(21.424758, 39.826859)],
  ),
  Door(
    number: '45',
    name: LocalText(
      ar: 'باب الفتح',
      en: 'Al-Fath Gate',
      ur: 'باب الفتح',
      id: 'Gerbang Fath',
    ),
    openings: [(21.424015, 39.826515)],
  ),
  Door(
    number: '55',
    name: LocalText(
      ar: 'باب القدس',
      en: 'Al-Quds Gate',
      ur: 'باب القدس',
      id: 'Gerbang Quds',
    ),
    openings: [(21.423817, 39.825269)],
  ),
  Door(
    number: '62',
    name: LocalText(
      ar: 'باب العمرة',
      en: 'Umrah Gate',
      ur: 'باب العمرہ',
      id: 'Gerbang Umrah',
    ),
    openings: [(21.422838, 39.82457)],
  ),
  Door(
    number: '64',
    openings: [(21.42256, 39.824526)],
  ),
  Door(
    number: '65',
    openings: [(21.422545, 39.824322), (21.422554, 39.824314)],
  ),
  Door(
    number: '66',
    openings: [(21.422429, 39.824127), (21.422435, 39.824122)],
  ),
  Door(
    number: '67',
    openings: [(21.422451, 39.824348)],
  ),
  Door(
    number: '68',
    openings: [(21.422347, 39.824176)],
  ),
  Door(
    number: '69',
    openings: [(21.422261, 39.824035)],
  ),
  Door(
    number: '70',
    openings: [(21.422117, 39.82394)],
  ),
  Door(
    number: '71',
    openings: [(21.422069, 39.823929)],
  ),
  Door(
    number: '72',
    openings: [(21.421901, 39.823891)],
  ),
  Door(
    number: '73',
    openings: [(21.421845, 39.823878)],
  ),
  Door(
    number: '74',
    openings: [(21.421688, 39.823904)],
  ),
  Door(
    number: '75',
    openings: [(21.421628, 39.823948)],
  ),
  Door(
    number: '76',
    openings: [(21.42161, 39.823961)],
  ),
  Door(
    number: '77',
    openings: [(21.421593, 39.823974)],
  ),
  Door(
    number: '78',
    openings: [(21.421506, 39.823988)],
  ),
  Door(
    number: '79',
    name: LocalText(
      ar: 'باب الملك فهد',
      en: 'King Fahd Gate',
      ur: 'باب شاہ فہد',
      id: 'Gerbang Raja Fahd',
    ),
    openings: [(21.421232, 39.824046)],
  ),
  Door(
    number: '80',
    openings: [(21.421065, 39.8243)],
  ),
  Door(
    number: '81',
    openings: [(21.421022, 39.824368)],
  ),
  Door(
    number: '82',
    openings: [(21.421005, 39.824379)],
  ),
  Door(
    number: '83',
    openings: [(21.420987, 39.824393)],
  ),
  Door(
    number: '84',
    openings: [(21.420917, 39.824441)],
  ),
  Door(
    number: '85',
    openings: [(21.420831, 39.824593)],
  ),
  Door(
    number: '86',
    openings: [(21.420822, 39.824639)],
  ),
  Door(
    number: '87',
    openings: [(21.420785, 39.82483)],
  ),
  Door(
    number: '88',
    openings: [(21.420775, 39.824878)],
  ),
  Door(
    number: '89',
    openings: [(21.420802, 39.825057)],
  ),
  Door(
    number: '90',
    openings: [(21.420902, 39.82522)],
  ),
  Door(
    number: '91',
    openings: [(21.420809, 39.825263)],
  ),
  Door(
    number: '92',
    openings: [(21.420928, 39.825462)],
  ),
  Door(
    number: '93',
    openings: [(21.421004, 39.825384)],
  ),
  Door(
    number: '94',
    openings: [(21.421099, 39.825549)],
  ),
  Door(
    number: '100',
    name: LocalText(
      ar: 'باب الملك عبدالله',
      en: 'King Abdullah Gate',
      ur: 'باب شاہ عبداللہ',
      id: 'Gerbang Raja Abdullah',
    ),
    openings: [(21.425391, 39.824132)],
  ),
  Door(
    number: '101',
    openings: [(21.425076, 39.823879)],
  ),
  Door(
    number: '102',
    openings: [(21.425025, 39.823793)],
  ),
  Door(
    number: '103',
    openings: [(21.424968, 39.823698)],
  ),
  Door(
    number: '104',
    openings: [(21.424913, 39.823616)],
  ),
  Door(
    number: '105',
    openings: [(21.424857, 39.82334)],
  ),
  Door(
    number: '106',
    openings: [(21.424604, 39.82336)],
  ),
  Door(
    number: '107',
    openings: [(21.4245, 39.823293)],
  ),
  Door(
    number: '108',
    openings: [(21.4244, 39.823225)],
  ),
  Door(
    number: '109',
    openings: [(21.424265, 39.823119)],
  ),
  Door(
    number: '110',
    openings: [(21.424106, 39.823033)],
  ),
  Door(
    number: '112',
    openings: [(21.423914, 39.822907), (21.42401, 39.822968)],
  ),
  Door(
    number: '113',
    openings: [(21.423803, 39.822649)],
  ),
  Door(
    number: '114',
    openings: [(21.42357, 39.822856)],
  ),
  Door(
    number: '115',
    openings: [(21.423529, 39.822964)],
  ),
  Door(
    number: '116',
    openings: [(21.423491, 39.823064)],
  ),
  Door(
    number: '117',
    openings: [(21.423517, 39.82319)],
  ),
  Door(
    number: '118',
    openings: [(21.423469, 39.823325)],
  ),
  Door(
    number: '119',
    openings: [(21.423368, 39.823397)],
  ),
  Door(
    number: '120',
    openings: [(21.423326, 39.823511)],
  ),
  Door(
    number: '121',
    openings: [(21.423292, 39.823606)],
  ),
  Door(
    number: '122',
    openings: [(21.423259, 39.823695)],
  ),
  Door(
    number: '123',
    openings: [(21.423222, 39.823794)],
  ),
  Door(
    number: '124',
    openings: [(21.42326, 39.823909)],
  ),
  Door(
    number: '125',
    openings: [(21.423207, 39.824051)],
  ),
  Door(
    number: '126',
    openings: [(21.4231, 39.824128)],
  ),
  Door(
    number: '127',
    openings: [(21.423063, 39.824229)],
  ),
  Door(
    number: '128',
    openings: [(21.423162, 39.824443)],
  ),
  Door(
    number: '129',
    openings: [(21.4233, 39.824452)],
  ),
  Door(
    number: '130',
    openings: [(21.423341, 39.824475)],
  ),
  Door(
    number: '131',
    openings: [(21.423388, 39.824502)],
  ),
  Door(
    number: '132',
    openings: [(21.423454, 39.824549)],
  ),
  Door(
    number: '133',
    openings: [(21.423524, 39.824587)],
  ),
  Door(
    number: '134',
    openings: [(21.423561, 39.824618)],
  ),
  Door(
    number: '135',
    openings: [(21.423601, 39.824649)],
  ),
  Door(
    number: '136',
    openings: [(21.423685, 39.824771)],
  ),
  Door(
    number: '137',
    openings: [(21.423808, 39.824849)],
  ),
  Door(
    number: '138',
    openings: [(21.423843, 39.824883)],
  ),
  Door(
    number: '139',
    openings: [(21.423879, 39.824932)],
  ),
  Door(
    number: '140',
    openings: [(21.423912, 39.824971)],
  ),
  Door(
    number: '141',
    openings: [(21.424102, 39.825277)],
  ),
  Door(
    number: '142',
    openings: [(21.424127, 39.825328)],
  ),
  Door(
    number: '143',
    openings: [(21.424147, 39.82538)],
  ),
  Door(
    number: '144',
    openings: [(21.42417, 39.825433)],
  ),
  Door(
    number: '145',
    openings: [(21.424187, 39.825587)],
  ),
  Door(
    number: '146',
    openings: [(21.424262, 39.825709)],
  ),
  Door(
    number: '147',
    openings: [(21.424272, 39.825761)],
  ),
  Door(
    number: '148',
    openings: [(21.424279, 39.825814)],
  ),
  Door(
    number: '149',
    openings: [(21.424291, 39.825898)],
  ),
  Door(
    number: '150',
    openings: [(21.424303, 39.825986)],
  ),
  Door(
    number: '151',
    openings: [(21.424308, 39.82604)],
  ),
  Door(
    number: '152',
    openings: [(21.424313, 39.826089)],
  ),
  Door(
    number: '153',
    openings: [(21.42427, 39.826236)],
  ),
  Door(
    number: '154',
    openings: [(21.424437, 39.826407)],
  ),
  Door(
    number: '155',
    openings: [(21.424527, 39.826409)],
  ),
  Door(
    number: '156',
    openings: [(21.424635, 39.826334)],
  ),
  Door(
    number: '157',
    openings: [(21.424756, 39.826331)],
  ),
  Door(
    number: '158',
    openings: [(21.424874, 39.826421)],
  ),
  Door(
    number: '159',
    openings: [(21.424972, 39.826424)],
  ),
  Door(
    number: '160',
    openings: [(21.425063, 39.826426)],
  ),
  Door(
    number: '161',
    openings: [(21.42517, 39.826429)],
  ),
  Door(
    number: '162',
    openings: [(21.425268, 39.826431)],
  ),
  Door(
    number: '163',
    openings: [(21.425361, 39.826434)],
  ),
  Door(
    number: '164',
    openings: [(21.42546, 39.826436)],
  ),
  Door(
    number: '165',
    openings: [(21.425562, 39.826439)],
  ),
  Door(
    number: '166',
    openings: [(21.425757, 39.826511)],
  ),
  Door(
    number: '167',
    openings: [(21.426058, 39.826316), (21.426059, 39.82628)],
  ),
  Door(
    number: '169',
    openings: [(21.425857, 39.825961)],
  ),
  Door(
    number: '170',
    openings: [(21.425846, 39.825843), (21.425867, 39.82607)],
  ),
  Door(
    number: '171',
    openings: [(21.425829, 39.825647)],
  ),
  Door(
    number: '172',
    openings: [(21.425791, 39.825452)],
  ),
  Door(
    number: '173',
    openings: [(21.425773, 39.825343)],
  ),
  Door(
    number: '174',
    openings: [(21.425758, 39.825237)],
  ),
  Door(
    number: '175',
    openings: [(21.425873, 39.824979)],
  ),
  Door(
    number: '176',
    openings: [(21.425658, 39.824817)],
  ),
  Door(
    number: '177',
    openings: [(21.425604, 39.824722)],
  ),
  Door(
    number: '178',
    openings: [(21.425547, 39.82463)],
  ),
  Door(
    number: '179',
    openings: [(21.425493, 39.824547)],
  ),
];

/// The Prophet's Mosque: its doors, the courtyard gates (300 and up), then the
/// courtyard's unnumbered entrances for women.
const List<Door> kNabawiDoors = [
  Door(
    number: '1',
    name: LocalText(
      ar: 'باب السلام',
      en: 'As-Salam Gate',
      ur: 'باب السلام',
      id: 'Pintu Salam',
    ),
    openings: [(24.46744, 39.610663)],
  ),
  Door(
    number: '2',
    name: LocalText(
      ar: 'باب أبي بكر الصديق',
      en: 'Abu Bakr Gate',
      ur: 'باب ابوبکر',
      id: 'Pintu Abu Bakar',
    ),
    openings: [(24.467568, 39.610663)],
  ),
  Door(
    number: '3',
    name: LocalText(
      ar: 'باب الرحمة',
      en: 'Ar-Rahmah Gate',
      ur: 'باب الرحمۃ',
      id: 'Pintu Rahmah',
    ),
    openings: [(24.467749, 39.610662)],
  ),
  Door(
    number: '4',
    name: LocalText(
      ar: 'باب الهجرة',
      en: 'Al-Hijrah Gate',
      ur: 'باب الہجرۃ',
      id: 'Pintu Hijrah',
    ),
    openings: [(24.46786, 39.61056)],
  ),
  Door(
    number: '5',
    name: LocalText(
      ar: 'باب قباء',
      en: 'Quba Gate',
      ur: 'باب قبا',
      id: 'Pintu Quba',
    ),
    openings: [(24.467755, 39.60992)],
  ),
  Door(
    number: '7, 8, 9',
    name: LocalText(
      ar: 'باب الملك سعود',
      en: 'King Saud Gate',
      ur: 'باب شاہ سعود',
      id: 'Pintu Raja Saud',
    ),
    openings: [(24.468265, 39.609152)],
  ),
  Door(
    number: '10, 11',
    name: LocalText(
      ar: 'باب العقيق',
      en: 'Al-Aqiq Gate',
      ur: 'باب العقیق',
      id: 'Pintu Aqiq',
    ),
    openings: [(24.468896, 39.609115)],
  ),
  Door(
    number: '12, 13, 14',
    women: true,
    name: LocalText(
      ar: 'باب المجيدي',
      en: 'Al-Majidi Gate',
      ur: 'باب المجیدی',
      id: 'Pintu Majidi',
    ),
    openings: [(24.469481, 39.609162)],
  ),
  Door(
    number: '16, 17',
    women: true,
    name: LocalText(
      ar: 'باب عمر بن الخطاب',
      en: 'Umar Gate',
      ur: 'باب عمر',
      id: 'Pintu Umar',
    ),
    openings: [(24.469925, 39.609917)],
  ),
  Door(
    number: '18',
    name: LocalText(
      ar: 'باب عمر بن الخطاب',
      en: 'Umar Gate',
      ur: 'باب عمر',
      id: 'Pintu Umar',
    ),
    openings: [(24.469926, 39.610081)],
  ),
  Door(
    number: '19',
    name: LocalText(
      ar: 'باب بدر',
      en: 'Badr Gate',
      ur: 'باب بدر',
      id: 'Pintu Badar',
    ),
    openings: [(24.469837, 39.610538)],
  ),
  Door(
    number: '20, 21, 22',
    name: LocalText(
      ar: 'باب الملك فهد',
      en: 'King Fahd Gate',
      ur: 'باب شاہ فہد',
      id: 'Pintu Raja Fahd',
    ),
    openings: [(24.469925, 39.611156)],
  ),
  Door(
    number: '23',
    women: true,
    name: LocalText(
      ar: 'باب أحد',
      en: 'Uhud Gate',
      ur: 'باب احد',
      id: 'Pintu Uhud',
    ),
    openings: [(24.469865, 39.611753)],
  ),
  Door(
    number: '24, 25, 26',
    women: true,
    name: LocalText(
      ar: 'باب عثمان بن عفان',
      en: 'Uthman Gate',
      ur: 'باب عثمان',
      id: 'Pintu Utsman',
    ),
    openings: [(24.46994, 39.612376)],
  ),
  Door(
    number: '28, 29, 30',
    women: true,
    name: LocalText(
      ar: 'باب علي بن أبي طالب',
      en: 'Ali Gate',
      ur: 'باب علی',
      id: 'Pintu Ali',
    ),
    openings: [(24.469455, 39.613162)],
  ),
  Door(
    number: '31, 32',
    name: LocalText(
      ar: 'باب أبي ذر',
      en: 'Abu Dharr Gate',
      ur: 'باب ابوذر',
      id: 'Pintu Abu Dzar',
    ),
    openings: [(24.468872, 39.613205)],
  ),
  Door(
    number: '33, 34, 35',
    name: LocalText(
      ar: 'باب الملك عبدالعزيز',
      en: 'King Abdulaziz Gate',
      ur: 'باب شاہ عبدالعزیز',
      id: 'Pintu Raja Abdulaziz',
    ),
    openings: [(24.468276, 39.613198)],
  ),
  Door(
    number: '37',
    name: LocalText(
      ar: 'باب مكة',
      en: 'Makkah Gate',
      ur: 'باب مکہ',
      id: 'Pintu Makkah',
    ),
    openings: [(24.467769, 39.612475)],
  ),
  Door(
    number: '38',
    name: LocalText(
      ar: 'باب بلال',
      en: 'Bilal Gate',
      ur: 'باب بلال',
      id: 'Pintu Bilal',
    ),
    openings: [(24.467844, 39.611789)],
  ),
  Door(
    number: '39',
    women: true,
    name: LocalText(
      ar: 'باب النساء',
      en: 'An-Nisa Gate',
      ur: 'باب النساء',
      id: 'Pintu Nisa',
    ),
    openings: [(24.46782, 39.611545)],
  ),
  Door(
    number: '40',
    name: LocalText(
      ar: 'باب جبريل',
      en: 'Jibril Gate',
      ur: 'باب جبریل',
      id: 'Pintu Jibril',
    ),
    openings: [(24.46774, 39.611598)],
  ),
  Door(
    number: '41',
    name: LocalText(
      ar: 'باب البقيع',
      en: 'Al-Baqi Gate',
      ur: 'باب البقیع',
      id: 'Pintu Baqi',
    ),
    openings: [(24.467451, 39.611599)],
  ),
  Door(
    number: '301',
    openings: [(24.466064, 39.610641)],
  ),
  Door(
    number: '302',
    openings: [(24.466065, 39.610541)],
  ),
  Door(
    number: '303',
    openings: [(24.466065, 39.610444)],
  ),
  Door(
    number: '304',
    openings: [(24.466069, 39.609786)],
  ),
  Door(
    number: '305',
    openings: [(24.46608, 39.609386)],
  ),
  Door(
    number: '307',
    openings: [(24.466074, 39.609007)],
  ),
  Door(
    number: '308',
    openings: [(24.466076, 39.60851)],
  ),
  Door(
    number: '309',
    openings: [(24.466079, 39.608066)],
  ),
  Door(
    number: '310, 311',
    openings: [(24.466435, 39.607839)],
  ),
  Door(
    number: '312, 313',
    openings: [(24.466859, 39.607841)],
  ),
  Door(
    number: '314, 315, 316',
    openings: [(24.467388, 39.607845)],
  ),
  Door(
    number: '317',
    openings: [(24.467864, 39.607849)],
  ),
  Door(
    number: '318',
    openings: [(24.468198, 39.607851)],
  ),
  Door(
    number: '319',
    openings: [(24.46848, 39.607852)],
  ),
  Door(
    number: '320',
    openings: [(24.468912, 39.607852)],
  ),
  Door(
    number: '321',
    openings: [(24.469222, 39.607853)],
  ),
  Door(
    number: '322',
    openings: [(24.469527, 39.607855)],
  ),
  Door(
    number: '323',
    openings: [(24.469922, 39.607858)],
  ),
  Door(
    number: '324',
    openings: [(24.470228, 39.607858)],
  ),
  Door(
    number: '325',
    openings: [(24.47047, 39.607862)],
  ),
  Door(
    number: '326, 327',
    openings: [(24.470862, 39.607865)],
  ),
  Door(
    number: '328',
    openings: [(24.470969, 39.608353)],
  ),
  Door(
    number: '329',
    openings: [(24.470971, 39.609204)],
  ),
  Door(
    number: '330',
    openings: [(24.470973, 39.609845)],
  ),
  Door(
    number: '331',
    openings: [(24.470974, 39.610376)],
  ),
  Door(
    number: '332',
    openings: [(24.470735, 39.610918)],
  ),
  Door(
    number: '333',
    openings: [(24.470735, 39.611042)],
  ),
  Door(
    number: '334',
    openings: [(24.470735, 39.611165)],
  ),
  Door(
    number: '335',
    openings: [(24.470735, 39.611295)],
  ),
  Door(
    number: '336',
    openings: [(24.470733, 39.611435)],
  ),
  Door(
    number: '337',
    openings: [(24.47098, 39.611772)],
  ),
  Door(
    number: '338',
    openings: [(24.470981, 39.612417)],
  ),
  Door(
    number: '339',
    openings: [(24.470981, 39.613095)],
  ),
  Door(
    number: '340, 341',
    openings: [(24.470982, 39.613595)],
  ),
  Door(
    number: '342, 343',
    openings: [(24.470982, 39.613953)],
  ),
  Door(
    number: '344, 345',
    openings: [(24.470687, 39.614337)],
  ),
  Door(
    number: '346, 347',
    openings: [(24.469596, 39.614337)],
  ),
  Door(
    number: '348, 349',
    openings: [(24.468725, 39.614336)],
  ),
  Door(
    number: '350, 351',
    openings: [(24.468403, 39.614336)],
  ),
  Door(
    number: '352, 353, 354',
    openings: [(24.468198, 39.613985)],
  ),
  Door(
    number: '355, 356',
    openings: [(24.468077, 39.613387)],
  ),
  Door(
    number: '357, 358',
    openings: [(24.467935, 39.613288)],
  ),
  Door(
    number: '359, 360',
    openings: [(24.467258, 39.613045)],
  ),
  Door(
    number: '361, 362',
    openings: [(24.46687, 39.613041)],
  ),
  Door(
    number: '363, 364',
    openings: [(24.466442, 39.613046)],
  ),
  Door(
    number: '365',
    openings: [(24.466051, 39.612648)],
  ),
  Door(
    number: '366',
    openings: [(24.466052, 39.612152)],
  ),
  Door(
    number: '367',
    openings: [(24.466057, 39.61188)],
  ),
  Door(
    number: '368',
    openings: [(24.46606, 39.611381)],
  ),
  Door(
    number: '369',
    openings: [(24.466062, 39.611066)],
  ),
  Door(
    women: true,
    openings: [(24.4689, 39.611983)],
  ),
  Door(
    women: true,
    openings: [(24.4689, 39.612249)],
  ),
  Door(
    women: true,
    openings: [(24.4689, 39.612745)],
  ),
  Door(
    women: true,
    openings: [(24.468901, 39.612493)],
  ),
  Door(
    women: true,
    openings: [(24.469454, 39.61374)],
  ),
  Door(
    women: true,
    openings: [(24.46949, 39.608569)],
  ),
  Door(
    women: true,
    openings: [(24.470419, 39.609037)],
  ),
  Door(
    women: true,
    openings: [(24.470447, 39.612141)],
  ),
  Door(
    women: true,
    openings: [(24.470448, 39.613038)],
  ),
];
