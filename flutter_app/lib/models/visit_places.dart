// Coordinates from OpenStreetMap (ODbL) and Overture Maps release 2026-12-16.0.
// The notes are kept to history and place; a religious reviewer should still
// read them before a public release.

import 'holy_places.dart';

class VisitPlace {
  final String id;
  final HolyCity city;
  final double lat, lng;
  final LocalText name, about;

  const VisitPlace({
    required this.id,
    required this.city,
    required this.lat,
    required this.lng,
    required this.name,
    required this.about,
  });
}

const List<VisitPlace> kVisitPlaces = [
  VisitPlace(
    id: 'hira',
    city: HolyCity.makkah,
    lat: 21.45737,
    lng: 39.85919,
    name: LocalText(
      ar: 'جبل النور وغار حراء',
      en: 'Jabal al-Nour and the Cave of Hira',
      ur: 'جبل النور اور غار حرا',
      id: 'Jabal Nur dan Gua Hira',
    ),
    about: LocalText(
      ar: 'حيث نزل أول الوحي على النبي ﷺ. الصعود إليه شاق، وليس من أعمال العمرة أو الحج.',
      en: 'Where the first revelation came to the Prophet ﷺ. A steep climb, and not part of Umrah or Hajj.',
      ur: 'یہاں نبی ﷺ پر پہلی وحی نازل ہوئی۔ چڑھائی سخت ہے، اور یہ عمرہ یا حج کا حصہ نہیں۔',
      id: 'Tempat wahyu pertama turun kepada Nabi ﷺ. Pendakiannya terjal, dan bukan bagian dari umrah atau haji.',
    ),
  ),
  VisitPlace(
    id: 'thawr',
    city: HolyCity.makkah,
    lat: 21.37712,
    lng: 39.84982,
    name: LocalText(
      ar: 'جبل ثور وغاره',
      en: 'Jabal Thawr and its cave',
      ur: 'جبل ثور اور غار ثور',
      id: 'Jabal Tsur dan guanya',
    ),
    about: LocalText(
      ar: 'الغار الذي أوى إليه النبي ﷺ وأبو بكر رضي الله عنه في الهجرة.',
      en: 'The cave where the Prophet ﷺ and Abu Bakr sheltered during the Hijrah.',
      ur: 'وہ غار جہاں ہجرت کے دوران نبی ﷺ اور حضرت ابوبکر رضی اللہ عنہ نے پناہ لی۔',
      id: 'Gua tempat Nabi ﷺ dan Abu Bakar berlindung saat Hijrah.',
    ),
  ),
  VisitPlace(
    id: 'mualla',
    city: HolyCity.makkah,
    lat: 21.43513,
    lng: 39.82881,
    name: LocalText(
      ar: 'مقبرة المعلاة',
      en: 'Jannat al-Mu\'alla cemetery',
      ur: 'جنت المعلیٰ',
      id: 'Pemakaman Ma\'la',
    ),
    about: LocalText(
      ar: 'مقبرة مكة القديمة، وفيها دُفنت أم المؤمنين خديجة رضي الله عنها.',
      en: 'Makkah\'s old cemetery, where Khadijah, may Allah be pleased with her, is buried.',
      ur: 'مکہ کا قدیم قبرستان، جہاں ام المؤمنین حضرت خدیجہ رضی اللہ عنہا مدفون ہیں۔',
      id: 'Pemakaman tua Makkah, tempat Khadijah radhiyallahu \'anha dimakamkan.',
    ),
  ),
  VisitPlace(
    id: 'jinn',
    city: HolyCity.makkah,
    lat: 21.43339,
    lng: 39.82893,
    name: LocalText(
      ar: 'مسجد الجن',
      en: 'Masjid al-Jinn',
      ur: 'مسجد جن',
      id: 'Masjid Jin',
    ),
    about: LocalText(
      ar: 'يُروى أنه موضع استماع نفر من الجن إلى تلاوة النبي ﷺ.',
      en: 'Traditionally the place where a group of jinn listened to the Prophet ﷺ reciting the Quran.',
      ur: 'روایت ہے کہ یہاں جنّات کی ایک جماعت نے نبی ﷺ کی تلاوت سنی۔',
      id: 'Menurut riwayat, tempat sekelompok jin mendengarkan Nabi ﷺ membaca Al-Qur\'an.',
    ),
  ),
  VisitPlace(
    id: 'aisha',
    city: HolyCity.makkah,
    lat: 21.46771,
    lng: 39.80137,
    name: LocalText(
      ar: 'مسجد عائشة (التنعيم)',
      en: 'Masjid Aisha (Tan\'im)',
      ur: 'مسجد عائشہ (تنعیم)',
      id: 'Masjid Aisyah (Tan\'im)',
    ),
    about: LocalText(
      ar: 'يُحرم منه كثير من المقيمين في مكة لعمرة أخرى.',
      en: 'Many pilgrims staying in Makkah enter ihram here for another Umrah.',
      ur: 'مکہ میں ٹھہرے بہت سے زائرین دوسرے عمرے کا احرام یہاں سے باندھتے ہیں۔',
      id: 'Banyak jamaah yang menginap di Makkah berihram di sini untuk umrah lagi.',
    ),
  ),
  VisitPlace(
    id: 'mina',
    city: HolyCity.makkah,
    lat: 21.41624,
    lng: 39.878,
    name: LocalText(
      ar: 'منى ومسجد الخيف',
      en: 'Mina and Masjid al-Khayf',
      ur: 'منیٰ اور مسجد خیف',
      id: 'Mina dan Masjid Khaif',
    ),
    about: LocalText(
      ar: 'يقيم الحجاج في منى في أيام الحج، وهذا مسجدها الكبير.',
      en: 'Pilgrims stay in Mina during the days of Hajj; this is its large mosque.',
      ur: 'حج کے دنوں میں حجاج منیٰ میں ٹھہرتے ہیں۔ یہ وہاں کی بڑی مسجد ہے۔',
      id: 'Jamaah haji bermalam di Mina pada hari-hari haji; ini masjid besarnya.',
    ),
  ),
  VisitPlace(
    id: 'arafah',
    city: HolyCity.makkah,
    lat: 21.3548,
    lng: 39.9841,
    name: LocalText(
      ar: 'عرفات وجبل الرحمة',
      en: 'Arafat and Jabal al-Rahmah',
      ur: 'عرفات اور جبل رحمت',
      id: 'Arafah dan Jabal Rahmah',
    ),
    about: LocalText(
      ar: 'الوقوف بعرفة ركن الحج الأعظم، ولا يلزم صعود الجبل.',
      en: 'Standing at Arafat is the heart of Hajj. Climbing the hill is not required.',
      ur: 'وقوفِ عرفہ حج کا سب سے بڑا رکن ہے۔ پہاڑی پر چڑھنا ضروری نہیں۔',
      id: 'Wukuf di Arafah adalah inti haji. Mendaki bukitnya tidak diwajibkan.',
    ),
  ),
  VisitPlace(
    id: 'muzdalifah',
    city: HolyCity.makkah,
    lat: 21.38621,
    lng: 39.91249,
    name: LocalText(
      ar: 'مزدلفة والمشعر الحرام',
      en: 'Muzdalifah and al-Mash\'ar al-Haram',
      ur: 'مزدلفہ اور مشعر حرام',
      id: 'Muzdalifah dan Masy\'aril Haram',
    ),
    about: LocalText(
      ar: 'يبيت فيها الحجاج بعد الإفاضة من عرفة.',
      en: 'Where pilgrims spend the night after leaving Arafat.',
      ur: 'عرفات سے روانگی کے بعد حجاج یہاں رات گزارتے ہیں۔',
      id: 'Tempat jamaah bermalam setelah meninggalkan Arafah.',
    ),
  ),
  VisitPlace(
    id: 'quba',
    city: HolyCity.madinah,
    lat: 24.43936,
    lng: 39.61725,
    name: LocalText(
      ar: 'مسجد قباء',
      en: 'Quba Mosque',
      ur: 'مسجد قبا',
      id: 'Masjid Quba',
    ),
    about: LocalText(
      ar: 'أول مسجد بُني بعد الهجرة.',
      en: 'The first mosque built after the Hijrah.',
      ur: 'ہجرت کے بعد تعمیر ہونے والی پہلی مسجد۔',
      id: 'Masjid pertama yang dibangun setelah Hijrah.',
    ),
  ),
  VisitPlace(
    id: 'qiblatayn',
    city: HolyCity.madinah,
    lat: 24.48416,
    lng: 39.57881,
    name: LocalText(
      ar: 'مسجد القبلتين',
      en: 'Masjid al-Qiblatayn',
      ur: 'مسجد قبلتین',
      id: 'Masjid Qiblatain',
    ),
    about: LocalText(
      ar: 'يرتبط بتحويل القبلة من بيت المقدس إلى الكعبة.',
      en: 'Linked to the change of the qibla from Jerusalem to the Kaaba.',
      ur: 'بیت المقدس سے کعبہ کی طرف تحویلِ قبلہ سے منسوب۔',
      id: 'Terkait dengan perpindahan kiblat dari Baitul Maqdis ke Ka\'bah.',
    ),
  ),
  VisitPlace(
    id: 'uhud',
    city: HolyCity.madinah,
    lat: 24.5038,
    lng: 39.61175,
    name: LocalText(
      ar: 'أحد ومقبرة الشهداء',
      en: 'Uhud and the Martyrs\' Cemetery',
      ur: 'احد اور شہدائے احد کا قبرستان',
      id: 'Uhud dan makam para syuhada',
    ),
    about: LocalText(
      ar: 'موقع غزوة أحد، وفيه قبر حمزة رضي الله عنه وشهداء أحد.',
      en: 'The site of the Battle of Uhud, where Hamzah and other martyrs are buried.',
      ur: 'غزوۂ احد کا مقام، جہاں حضرت حمزہ رضی اللہ عنہ اور دیگر شہداء مدفون ہیں۔',
      id: 'Lokasi Perang Uhud, tempat Hamzah dan para syuhada dimakamkan.',
    ),
  ),
  VisitPlace(
    id: 'baqi',
    city: HolyCity.madinah,
    lat: 24.46667,
    lng: 39.61633,
    name: LocalText(
      ar: 'مقبرة البقيع',
      en: 'Al-Baqi cemetery',
      ur: 'جنت البقیع',
      id: 'Pemakaman Baqi',
    ),
    about: LocalText(
      ar: 'بجوار المسجد النبوي، ودُفن فيها كثير من آل البيت والصحابة.',
      en: 'Beside the Prophet\'s Mosque; many of his family and companions are buried here.',
      ur: 'مسجد نبوی کے ساتھ؛ اہلِ بیت اور بہت سے صحابہ یہاں مدفون ہیں۔',
      id: 'Di samping Masjid Nabawi; banyak keluarga dan sahabat Nabi dimakamkan di sini.',
    ),
  ),
  VisitPlace(
    id: 'khandaq',
    city: HolyCity.madinah,
    lat: 24.4771,
    lng: 39.5951,
    name: LocalText(
      ar: 'المساجد السبعة',
      en: 'The Seven Mosques',
      ur: 'سات مساجد',
      id: 'Tujuh Masjid',
    ),
    about: LocalText(
      ar: 'مساجد صغيرة في موقع غزوة الخندق.',
      en: 'Small mosques at the site of the Battle of the Trench.',
      ur: 'غزوۂ خندق کے مقام پر چھوٹی مساجد۔',
      id: 'Masjid-masjid kecil di lokasi Perang Khandaq.',
    ),
  ),
  VisitPlace(
    id: 'ghamamah',
    city: HolyCity.madinah,
    lat: 24.46581,
    lng: 39.60695,
    name: LocalText(
      ar: 'مسجد الغمامة',
      en: 'Masjid al-Ghamamah',
      ur: 'مسجد غمامہ',
      id: 'Masjid Ghamamah',
    ),
    about: LocalText(
      ar: 'يُروى أن النبي ﷺ صلى في موضعه صلاة العيد والاستسقاء.',
      en: 'Traditionally where the Prophet ﷺ led the Eid prayer and the prayer for rain.',
      ur: 'روایت ہے کہ یہاں نبی ﷺ نے عید اور استسقاء کی نماز پڑھائی۔',
      id: 'Menurut riwayat, tempat Nabi ﷺ memimpin salat Id dan salat istisqa.',
    ),
  ),
  VisitPlace(
    id: 'jumuah',
    city: HolyCity.madinah,
    lat: 24.44556,
    lng: 39.61551,
    name: LocalText(
      ar: 'مسجد الجمعة',
      en: 'Masjid al-Jumu\'ah',
      ur: 'مسجد جمعہ',
      id: 'Masjid Jumat',
    ),
    about: LocalText(
      ar: 'موضع أول صلاة جمعة صلاها النبي ﷺ بعد الهجرة.',
      en: 'Where the Prophet ﷺ led the first Friday prayer after the Hijrah.',
      ur: 'یہاں نبی ﷺ نے ہجرت کے بعد پہلی نمازِ جمعہ پڑھائی۔',
      id: 'Tempat Nabi ﷺ memimpin salat Jumat pertama setelah Hijrah.',
    ),
  ),
  VisitPlace(
    id: 'miqat',
    city: HolyCity.madinah,
    lat: 24.41364,
    lng: 39.54299,
    name: LocalText(
      ar: 'ميقات ذي الحليفة (أبيار علي)',
      en: 'Dhul Hulayfah miqat (Abyar Ali)',
      ur: 'میقات ذوالحلیفہ (ابیار علی)',
      id: 'Miqat Zulhulaifah (Bir Ali)',
    ),
    about: LocalText(
      ar: 'ميقات أهل المدينة ومن مرّ بها إلى مكة.',
      en: 'The miqat for pilgrims travelling from Madinah to Makkah.',
      ur: 'مدینہ سے مکہ جانے والے زائرین کا میقات۔',
      id: 'Miqat bagi jamaah yang berangkat dari Madinah ke Makkah.',
    ),
  ),
  VisitPlace(
    id: 'dates',
    city: HolyCity.madinah,
    lat: 24.46369,
    lng: 39.60828,
    name: LocalText(
      ar: 'سوق التمور المركزي',
      en: 'Central Dates Market',
      ur: 'مرکزی کھجور منڈی',
      id: 'Pasar Kurma Pusat',
    ),
    about: LocalText(
      ar: 'لشراء تمور المدينة، قرب المسجد النبوي.',
      en: 'For buying Madinah dates, near the Prophet\'s Mosque.',
      ur: 'مدینہ کی کھجوریں خریدنے کے لیے، مسجد نبوی کے قریب۔',
      id: 'Untuk membeli kurma Madinah, dekat Masjid Nabawi.',
    ),
  ),
];
