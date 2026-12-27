import '../l10n/app_lang.dart';
import '../l10n/translations.dart';
import 'dua_card.dart';

class HajjInlineDua {
  final String titleAr;
  final String titleEn;
  final String titleUr;
  final String titleId;
  final String arabic;
  final String transliteration;
  final String en;
  final String ur;
  final String idTrans;
  final String reference;

  const HajjInlineDua({
    required this.titleAr,
    required this.titleEn,
    required this.titleUr,
    required this.titleId,
    required this.arabic,
    required this.transliteration,
    required this.en,
    required this.ur,
    required this.idTrans,
    required this.reference,
  });

  String title(AppLang lang) =>
      lang.pick(ar: titleAr, en: titleEn, ur: titleUr, id: titleId);

  String translationFor(TranslationLang lang) {
    switch (lang) {
      case TranslationLang.off:
        return '';
      case TranslationLang.en:
        return en;
      case TranslationLang.ur:
        return ur;
      case TranslationLang.id:
        return idTrans;
      default:
        return Translations.of(lang.appLang!, en);
    }
  }
}

class HajjGuideStep {
  final String id;
  final int stepNumber;
  final String dayGroup; // 'day8', 'day9', 'day10', 'tashreeq', 'farewell'
  final String dayBadgeAr;
  final String dayBadgeEn;
  final String dayBadgeUr;
  final String dayBadgeId;
  final String titleAr;
  final String titleEn;
  final String titleUr;
  final String titleId;
  final String locationAr;
  final String locationEn;
  final String locationUr;
  final String locationId;
  final List<String> rulingsAr;
  final List<String> rulingsEn;
  final List<String> rulingsUr;
  final List<String> rulingsId;
  final HajjInlineDua? inlineDua;
  final int? linkedUmrahCardIndex;
  final String? counterModeLink; // 'tawaf', 'sai', 'jamarat'
  final String? jamaratPillarLink; // 'sughra', 'wusta', 'aqabah'
  final bool linkToWasiyya;

  /// Keys for Guidance.source, on the steps that come from guidance.json.
  final List<String> sources;

  const HajjGuideStep({
    required this.id,
    required this.stepNumber,
    required this.dayGroup,
    required this.dayBadgeAr,
    required this.dayBadgeEn,
    required this.dayBadgeUr,
    required this.dayBadgeId,
    required this.titleAr,
    required this.titleEn,
    required this.titleUr,
    required this.titleId,
    required this.locationAr,
    required this.locationEn,
    required this.locationUr,
    required this.locationId,
    required this.rulingsAr,
    required this.rulingsEn,
    required this.rulingsUr,
    required this.rulingsId,
    this.inlineDua,
    this.linkedUmrahCardIndex,
    this.counterModeLink,
    this.jamaratPillarLink,
    this.linkToWasiyya = false,
    this.sources = const [],
  });

  String dayBadge(AppLang lang) => lang.pick(
        ar: dayBadgeAr,
        en: dayBadgeEn,
        ur: dayBadgeUr,
        id: dayBadgeId,
      );
  String title(AppLang lang) => lang.pick(
        ar: titleAr,
        en: titleEn,
        ur: titleUr,
        id: titleId,
      );
  String location(AppLang lang) => lang.pick(
        ar: locationAr,
        en: locationEn,
        ur: locationUr,
        id: locationId,
      );
  List<String> rulings(AppLang lang) => lang.pick(
        ar: rulingsAr,
        en: rulingsEn,
        ur: rulingsUr,
        id: rulingsId,
      );
}

const List<({String id, String labelAr, String labelEn})> kHajjDayFilters = [
  (id: 'all', labelAr: 'كل الأيام', labelEn: 'All Days'),
  (id: 'day8', labelAr: '8 التروية', labelEn: '8th Tarwiyah'),
  (id: 'day9', labelAr: '9 عرفة', labelEn: '9th Arafah'),
  (id: 'day10', labelAr: '10 النحر', labelEn: '10th Eid/Nahr'),
  (id: 'tashreeq', labelAr: '11–13 التشريق', labelEn: '11–13 Tashreeq'),
  (id: 'farewell', labelAr: 'الوداع', labelEn: 'Farewell'),
];

const List<HajjGuideStep> kHajjGuideSteps = [
  HajjGuideStep(
    id: 'hajj_tarwiyah',
    stepNumber: 1,
    dayGroup: 'day8',
    dayBadgeAr: '8 ذو الحجة · يوم التروية',
    dayBadgeEn: '8 Dhul Hijjah · Yawm al-Tarwiyah',
    dayBadgeUr: '8 ذوالحجہ · یوم الترویہ',
    dayBadgeId: '8 Zulhijah · Hari Tarwiyah',
    titleAr: 'الإحرام للحج والمبيت بمنى',
    titleEn: 'Ihram for Hajj & Stay in Mina',
    titleUr: 'حج کا احرام اور منیٰ میں قیام',
    titleId: 'Ihram Haji & Bermalam di Mina',
    locationAr: 'مكة المكرمة ← مشعر منى',
    locationEn: 'Makkah → Mina Tent City',
    locationUr: 'مکہ مکرمہ ← منیٰ',
    locationId: 'Makkah → Mina',
    rulingsAr: [
      'يُحرم المتمتع بالحج من مكانه في مكة ضحى يوم الثامن، يغتسل ويتطيب في بدنه ويلبس الإحرام ويلبّي: «لبيك اللهم حجاً».',
      'يتوجه إلى منى قبل الظهر ويُصلي فيها الظهر والعصر والمغرب والعشاء وفجر التاسع قصراً للرباعية بدون جمع، كل صلاة في وقتها.',
      'يُكثر من التلبية والذكر وتلاوة القرآن والاستعداد الروحي ليوم عرفة.',
    ],
    rulingsEn: [
      'Tamattu\' pilgrims enter Ihram for Hajj from their residence in Makkah in the forenoon, saying "Labbayka Allahumma Hajjan".',
      'Proceed to Mina before Dhuhr; pray Dhuhr, Asr, Maghrib, Isha, and Fajr of the 9th shortened (2 rak\'ahs for 4-rak\'ah prayers) at their regular times without combining.',
      'Recite Talbiyah abundantly and prepare spiritually for the Day of Arafah.',
    ],
    rulingsUr: [
      'حجِ تمتع کرنے والا 8 تاریخ کو دن کے پہلے حصے میں مکہ ہی سے حج کا احرام باندھے: غسل کرے، بدن پر خوشبو لگائے، احرام پہنے اور کہے: «لبيك اللهم حجاً»۔',
      'ظہر سے پہلے منیٰ پہنچے اور وہاں ظہر، عصر، مغرب، عشاء اور 9 تاریخ کی فجر ادا کرے۔ چار رکعت والی نمازیں قصر کرے اور جمع کیے بغیر ہر نماز اپنے وقت پر پڑھے۔',
      'کثرت سے تلبیہ، ذکر اور تلاوت کرے اور یومِ عرفہ کے لیے روحانی تیاری کرے۔',
    ],
    rulingsId: [
      'Jamaah haji tamattu berihram haji dari tempat tinggalnya di Makkah pada waktu duha tanggal 8: mandi, memakai wewangian di badan, mengenakan ihram, dan mengucapkan «لبيك اللهم حجاً».',
      'Berangkat ke Mina sebelum Zuhur; salat Zuhur, Asar, Magrib, Isya, dan Subuh tanggal 9 di sana. Salat empat rakaat diqasar, tanpa dijamak, masing-masing pada waktunya.',
      'Perbanyak talbiyah, zikir, dan tilawah, serta persiapkan hati untuk Hari Arafah.',
    ],
    inlineDua: HajjInlineDua(
      titleAr: 'تلبية الإحرام بالحج',
      titleEn: 'Talbiyah for Hajj',
      titleUr: 'حج کا تلبیہ',
      titleId: 'Talbiyah Haji',
      arabic:
          'لَبَّيْكَ اللَّهُمَّ حَجًّا، لَبَّيْكَ اللَّهُمَّ لَبَّيْكَ، لَبَّيْكَ لَا شَرِيكَ لَكَ لَبَّيْكَ، إِنَّ الْحَمْدَ وَالنِّعْمَةَ لَكَ وَالْمُلْكُ، لَا شَرِيكَ لَكَ',
      transliteration:
          'Labbayka Allahumma Hajjan, labbayka Allahumma labbayk, labbayka la sharika laka labbayk, innal-hamda wan-ni\'mata laka wal-mulk, la sharika lak.',
      en: 'Here I am, O Allah, for Hajj. Here I am, O Allah, here I am. Here I am, You have no partner, here I am. Verily all praise, grace, and sovereignty belong to You. You have no partner.',
      ur: 'حاضر ہوں اے اللہ حج کے لیے! حاضر ہوں اے اللہ حاضر ہوں، حاضر ہوں تیرا کوئی شریک نہیں، بے شک تمام تعریفیں اور نعمتیں تیرے ہی لیے ہیں اور بادشاہی بھی تیری ہے، تیرا کوئی شریک نہیں۔',
      idTrans:
          'Aku memenuhi panggilan-Mu ya Allah untuk berhaji. Aku memenuhi panggilan-Mu ya Allah, tiada sekutu bagi-Mu. Sesungguhnya segala puji, nikmat, dan kerajaan adalah milik-Mu, tiada sekutu bagi-Mu.',
      reference: 'متفق عليه',
    ),
    linkedUmrahCardIndex: 1,
  ),
  HajjGuideStep(
    id: 'hajj_arafah',
    stepNumber: 2,
    dayGroup: 'day9',
    dayBadgeAr: '9 ذو الحجة · يوم عرفة (الركن الأعظم)',
    dayBadgeEn: '9 Dhul Hijjah · Day of Arafah (Main Pillar)',
    dayBadgeUr: '9 ذوالحجہ · یوم عرفہ (سب سے بڑا رکن)',
    dayBadgeId: '9 Zulhijah · Hari Arafah (Rukun Utama)',
    titleAr: 'الوقوف بعرفة والدعاء حتى الغروب',
    titleEn: 'Standing at Arafah Until Sunset',
    titleUr: 'غروب تک وقوفِ عرفہ اور دعا',
    titleId: 'Wukuf di Arafah hingga Matahari Terbenam',
    locationAr: 'صعيد عرفات (التأكد من التواجد داخل الحدود)',
    locationEn: 'Plain of Arafah (Ensure inside boundaries)',
    locationUr: 'میدانِ عرفات (حدود کے اندر ہونے کا اطمینان کریں)',
    locationId: 'Padang Arafah (pastikan berada di dalam batas)',
    rulingsAr: [
      'يتوجه الحاج من منى إلى عرفة بعد طلوع شمس التاسع، ويصلي الظهر والعصر جمع تقديم وقصراً (ركعتين ركعتين) بأذان واحد وإقامتين.',
      'الحج عرفة: يتفرغ للدعاء والتضرع والذكر مستقبل القبلة رافعاً يديه حتى غروب الشمس، ولا يخرج من عرفة قبل الغروب.',
      'هذا أعظم موطن لإجابة الدعاء — افتح «قائمة الوصايا» وادعُ لكل من أوصاك بالدعاء!',
    ],
    rulingsEn: [
      'Move from Mina to Arafah after sunrise; pray Dhuhr and Asr combined and shortened (2+2 rak\'ahs) at Dhuhr time with one Adhan and two Iqamahs.',
      '"Hajj is Arafah": devote the entire afternoon until sunset to heartfelt Dua, Dhikr, and repentance facing the Qibla with raised hands. Do not leave before sunset.',
      'This is the greatest gathering for answered Dua — open your Wasiyya list and pray for everyone who asked you!',
    ],
    rulingsUr: [
      '9 تاریخ کو سورج نکلنے کے بعد منیٰ سے عرفات جائے اور ظہر و عصر، ایک اذان اور دو اقامتوں کے ساتھ، ظہر کے وقت میں جمع اور قصر (دو دو رکعت) ادا کرے۔',
      'حج عرفہ ہی ہے: غروبِ آفتاب تک قبلہ رخ ہو کر، ہاتھ اٹھا کر دعا، ذکر اور توبہ میں مشغول رہے اور غروب سے پہلے عرفات سے نہ نکلے۔',
      'یہ دعا کی قبولیت کا سب سے بڑا موقع ہے — «دعا کی فرمائشیں» کھولیں اور ہر فرمائش کرنے والے کے لیے دعا کریں!',
    ],
    rulingsId: [
      'Berangkat dari Mina ke Arafah setelah matahari terbit tanggal 9; jamak takdim dan qasar Zuhur dan Asar (masing-masing dua rakaat) dengan satu azan dan dua iqamah.',
      '"Haji itu Arafah": curahkan waktu untuk doa, zikir, dan tobat menghadap kiblat sambil mengangkat tangan hingga matahari terbenam, dan jangan keluar dari Arafah sebelum terbenam.',
      'Inilah saat paling agung untuk dikabulkannya doa — buka daftar Titipan Doa dan doakan semua yang menitip!',
    ],
    inlineDua: HajjInlineDua(
      titleAr: 'خير الدعاء يوم عرفة',
      titleEn: 'Best Supplication of Arafah',
      titleUr: 'یومِ عرفہ کی بہترین دعا',
      titleId: 'Doa Terbaik di Hari Arafah',
      arabic:
          'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَىٰ كُلِّ شَيْءٍ قَدِيرٌ',
      transliteration:
          'La ilaha illallahu wahdahu la sharika lah, lahul-mulku wa lahul-hamdu, wa Huwa \'ala kulli shay\'in qadir.',
      en: 'There is no deity worthy of worship except Allah alone, without partner. To Him belongs all sovereignty and all praise, and He is over all things omnipotent.',
      ur: 'اللہ کے سوا کوئی معبود نہیں، وہ اکیلا ہے، اس کا کوئی شریک نہیں، اسی کی بادشاہی ہے اور اسی کے لیے تمام تعریفیں ہیں، اور وہ ہر چیز پر قادر ہے۔',
      idTrans:
          'Tiada tuhan yang berhak disembah selain Allah semata, tiada sekutu bagi-Nya. Milik-Nya segala kerajaan dan segala pujian, dan Dia Mahakuasa atas segala sesuatu.',
      reference: 'رواه الترمذي (3585)',
    ),
    linkToWasiyya: true,
  ),
  HajjGuideStep(
    id: 'hajj_muzdalifah',
    stepNumber: 3,
    dayGroup: 'day9',
    dayBadgeAr: 'ليلة 10 ذو الحجة · المبيت بمزدلفة',
    dayBadgeEn: 'Night of 10 Dhul Hijjah · Muzdalifah',
    dayBadgeUr: '10 ذوالحجہ کی رات · مزدلفہ',
    dayBadgeId: 'Malam 10 Zulhijah · Muzdalifah',
    titleAr: 'الإفاضة إلى مزدلفة والمبيت وجمع الحصى',
    titleEn: 'Muzdalifah Overnight & Collecting Pebbles',
    titleUr: 'مزدلفہ روانگی، رات کا قیام اور کنکریاں چننا',
    titleId: 'Mabit di Muzdalifah & Mengumpulkan Kerikil',
    locationAr: 'مشعر مزدلفة (المشعر الحرام)',
    locationEn: 'Muzdalifah (al-Mash\'ar al-Haram)',
    locationUr: 'مزدلفہ (مشعرِ حرام)',
    locationId: 'Muzdalifah (al-Masy\'aril Haram)',
    rulingsAr: [
      'بعد غروب شمس عرفة ينفر الحاج إلى مزدلفة بسكينة ووقار، ويصلي بها المغرب ثلاثاً والعشاء ركعتين جمع تأخير.',
      'يبيت بمزدلفة حتى الفجر (ويرخّص للضعفة والنساء وكبار السن الدفع بعد منتصف الليل).',
      'يُصلي الفجر مبكراً ويقف عند المشعر الحرام ذاكراً داعياً حتى يُسفر جداً، ويلتقط 7 حصيات بحجم حبة الحمص لرمي جمرة العقبة (ويمكن التقاط الباقي من منى).',
    ],
    rulingsEn: [
      'After sunset at Arafah, proceed calmly to Muzdalifah and pray Maghrib (3) and Isha (2) combined upon arrival.',
      'Rest overnight in Muzdalifah until Fajr (the elderly, weak, and women may depart after midnight).',
      'Pray Fajr early, remember Allah & make Dua until bright dawn, and collect 7 chickpea-sized pebbles for Jamrat al-Aqabah.',
    ],
    rulingsUr: [
      'عرفہ کے دن سورج غروب ہونے کے بعد سکون اور وقار کے ساتھ مزدلفہ جائے اور وہاں مغرب (تین رکعت) اور عشاء (دو رکعت) عشاء کے وقت میں جمع کر کے پڑھے۔',
      'فجر تک مزدلفہ میں رات گزارے (کمزوروں، عورتوں اور بزرگوں کو آدھی رات کے بعد روانگی کی رخصت ہے)۔',
      'فجر اول وقت میں پڑھے، خوب روشنی ہونے تک مشعرِ حرام کے پاس ذکر و دعا کرے اور جمرۂ عقبہ کے لیے چنے کے دانے کے برابر 7 کنکریاں چنے (باقی منیٰ سے بھی لی جا سکتی ہیں)۔',
    ],
    rulingsId: [
      'Setelah matahari terbenam di Arafah, bertolak ke Muzdalifah dengan tenang, lalu salat Magrib (3 rakaat) dan Isya (2 rakaat) dijamak takhir.',
      'Bermalam di Muzdalifah hingga Subuh (orang lemah, perempuan, dan lansia diberi keringanan berangkat setelah tengah malam).',
      'Salat Subuh di awal waktu, berzikir dan berdoa di al-Masy\'aril Haram sampai hari terang, dan ambil 7 kerikil sebesar biji kacang untuk Jumrah Aqabah (sisanya boleh diambil di Mina).',
    ],
    inlineDua: HajjInlineDua(
      titleAr: 'الذكر عند المشعر الحرام',
      titleEn: 'Remembrance at al-Mash\'ar al-Haram',
      titleUr: 'مشعرِ حرام کے پاس ذکر',
      titleId: 'Zikir di al-Masy\'aril Haram',
      arabic:
          'فَإِذَا أَفَضْتُم مِّنْ عَرَفَاتٍ فَاذْكُرُوا اللَّهَ عِندَ الْمَشْعَرِ الْحَرَامِ ۖ وَاذْكُرُوهُ كَمَا هَدَاكُمْ',
      transliteration:
          'Fa-idha afadtum min \'Arafatin fadhkuru-Llaha \'indal-Mash\'aril-Haram, wadhkuruhu kama hadakum.',
      en: 'And when you depart from Arafat, remember Allah at al-Mash\'ar al-Haram. And remember Him, as He has guided you.',
      ur: 'پھر جب تم عرفات سے لوٹو تو مشعرِ حرام کے پاس اللہ کو یاد کرو، اور اسے یاد کرو جس طرح اس نے تمہیں ہدایت دی ہے۔',
      idTrans:
          'Maka apabila kamu bertolak dari Arafah, berzikirlah kepada Allah di Masy\'aril Haram. Dan berzikirlah kepada-Nya sebagaimana Dia telah memberi petunjuk kepadamu.',
      reference: 'سورة البقرة: 198',
    ),
  ),
  HajjGuideStep(
    id: 'hajj_aqabah',
    stepNumber: 4,
    dayGroup: 'day10',
    dayBadgeAr: '10 ذو الحجة · يوم النحر (العيد)',
    dayBadgeEn: '10 Dhul Hijjah · Day of Eid (Nahr)',
    dayBadgeUr: '10 ذوالحجہ · یوم النحر (عید)',
    dayBadgeId: '10 Zulhijah · Hari Nahar (Iduladha)',
    titleAr: 'رمي جمرة العقبة الكبرى (7 حصيات)',
    titleEn: 'Stoning Jamrat al-Aqabah (7 Pebbles)',
    titleUr: 'جمرۂ عقبہ کی رمی (7 کنکریاں)',
    titleId: 'Melontar Jumrah Aqabah (7 Kerikil)',
    locationAr: 'منشأة الجمرات بمنى — الجمرة الكبرى',
    locationEn: 'Jamarat Bridge in Mina — Large Pillar',
    locationUr: 'منیٰ، جمرات — بڑا جمرہ',
    locationId: 'Jembatan Jamarat di Mina — Jumrah Aqabah',
    rulingsAr: [
      'يصل الحاج إلى منى ضحى يوم العيد ويرمي جمرة العقبة الكبرى وحدها بـ 7 حصيات متعاقبات.',
      'يقطع التلبية عند الشروع في الرمي، ويكبّر مع كل حصاة قائلاً: «الله أكبر».',
      'لا يقف للدعاء بعد رمي جمرة العقبة، بل ينصرف مباشرة للنسك التالي.',
    ],
    rulingsEn: [
      'Arrive in Mina on Eid morning and stone ONLY the Large Pillar (Jamrat al-Aqabah) with 7 consecutive pebbles.',
      'Stop reciting Talbiyah upon beginning the stoning, and say "Allahu Akbar" with each pebble thrown.',
      'Do not pause for Dua after Jamrat al-Aqabah; move directly to the next rite.',
    ],
    rulingsUr: [
      'عید کے دن صبح منیٰ پہنچ کر صرف بڑے جمرے (جمرۂ عقبہ) کو ایک کے بعد ایک 7 کنکریاں مارے۔',
      'رمی شروع کرتے ہی تلبیہ بند کر دے اور ہر کنکری کے ساتھ «اللہ اکبر» کہے۔',
      'جمرۂ عقبہ کی رمی کے بعد دعا کے لیے نہ ٹھہرے بلکہ سیدھا اگلے عمل کی طرف جائے۔',
    ],
    rulingsId: [
      'Tiba di Mina pada pagi hari raya dan lontar HANYA Jumrah Aqabah dengan 7 kerikil satu per satu.',
      'Hentikan talbiyah saat mulai melontar, dan ucapkan «Allahu Akbar» pada setiap lontaran.',
      'Tidak berhenti untuk berdoa setelah Jumrah Aqabah; langsung menuju amalan berikutnya.',
    ],
    inlineDua: HajjInlineDua(
      titleAr: 'التكبير عند كل حصاة',
      titleEn: 'Takbir With Each Pebble',
      titleUr: 'ہر کنکری کے ساتھ تکبیر',
      titleId: 'Takbir pada Setiap Lontaran',
      arabic: 'اللَّهُ أَكْبَرُ (مع كل حصاة من الحصيات السبع)',
      transliteration: 'Allahu Akbar (recited with each of the 7 pebbles).',
      en: 'Allah is the Greatest (recited upon throwing each of the seven pebbles).',
      ur: 'اللہ سب سے بڑا ہے (ساتوں کنکریوں میں سے ہر کنکری مارتے وقت پڑھیں)۔',
      idTrans:
          'Allah Mahabesar (diucapkan setiap kali melempar masing-masing dari tujuh kerikil).',
      reference: 'صحيح البخاري (1748)',
    ),
    counterModeLink: 'jamarat',
    jamaratPillarLink: 'aqabah',
  ),
  HajjGuideStep(
    id: 'hajj_hady_halq',
    stepNumber: 5,
    dayGroup: 'day10',
    dayBadgeAr: '10 ذو الحجة · الهدي والتحلل الأول',
    dayBadgeEn: '10 Dhul Hijjah · Sacrifice & First Tahallul',
    dayBadgeUr: '10 ذوالحجہ · قربانی اور تحللِ اول',
    dayBadgeId: '10 Zulhijah · Hadyu & Tahallul Awal',
    titleAr: 'ذبح الهدي والحلق أو التقصير',
    titleEn: 'Hady Sacrifice & Shaving/Trimming Hair',
    titleUr: 'قربانی اور حلق یا قصر',
    titleId: 'Menyembelih Hadyu & Mencukur Rambut',
    locationAr: 'منى / مشروع الهدي والأضاحي',
    locationEn: 'Mina / Official Hady Voucher (Adahi)',
    locationUr: 'منیٰ / سرکاری قربانی کوپن (اضاحی)',
    locationId: 'Mina / Voucher hadyu resmi (Adahi)',
    rulingsAr: [
      'يذبح المتمتع والقارن الهدي (أو يتأكد من تنفيذ سند الهدي الرسمي)، ولا هدي على المفرد.',
      'يحلق الرجل رأسه كاملاً (وهو الأفضل) أو يقصّر جميع رأسه، وتقص المرأة قدر أنملة من أطراف شعرها.',
      'برمي العقبة والحلق يحصل «التحلل الأول»: فيلبس الحاج ثيابه المعتادة ويحل له كل محظورات الإحرام إلا النساء.',
    ],
    rulingsEn: [
      'Tamattu\' and Qiran pilgrims offer the Hady sacrifice (commonly via official Adahi/Nusuk vouchers); Ifrad pilgrims have no Hady.',
      'Men shave the entire head (preferred) or trim evenly; women trim a fingertip length (~1–2 cm) from hair ends.',
      'After stoning & Halq/Taqsir, First Tahallul is achieved: wear regular clothes and all restrictions lift except marital intimacy.',
    ],
    rulingsUr: [
      'تمتع اور قران کرنے والا قربانی کرے (یا سرکاری کوپن سے قربانی ہونے کا اطمینان کرے)، افراد کرنے والے پر قربانی نہیں۔',
      'مرد پورا سر منڈوائے (جو افضل ہے) یا پورے سر کے بال کتروائے، اور عورت بالوں کے سروں سے انگلی کے ایک پور کے برابر کاٹے۔',
      'رمی اور حلق سے «تحللِ اول» حاصل ہو جاتا ہے: عام کپڑے پہن سکتا ہے اور میاں بیوی کے تعلق کے سوا احرام کی تمام پابندیاں ختم ہو جاتی ہیں۔',
    ],
    rulingsId: [
      'Jamaah tamattu dan qiran menyembelih hadyu (atau memastikan voucher hadyu resmi sudah dilaksanakan); jamaah ifrad tidak wajib hadyu.',
      'Laki-laki mencukur habis (lebih utama) atau memendekkan seluruh rambut; perempuan memotong ujung rambut sepanjang satu ruas jari.',
      'Dengan melontar dan bercukur tercapai «tahallul awal»: boleh berpakaian biasa dan semua larangan ihram gugur kecuali hubungan suami istri.',
    ],
  ),
  HajjGuideStep(
    id: 'hajj_ifadah',
    stepNumber: 6,
    dayGroup: 'day10',
    dayBadgeAr: '10 ذو الحجة · ركن الحج الثاني',
    dayBadgeEn: '10 Dhul Hijjah · Pillar Tawaf & Sa\'i',
    dayBadgeUr: '10 ذوالحجہ · حج کا دوسرا رکن',
    dayBadgeId: '10 Zulhijah · Rukun Tawaf & Sa\'i',
    titleAr: 'طواف الإفاضة وسعي الحج (التحلل الأكبر)',
    titleEn: 'Tawaf al-Ifadah & Hajj Sa\'i (Full Tahallul)',
    titleUr: 'طوافِ افاضہ اور حج کی سعی (تحللِ اکبر)',
    titleId: 'Tawaf Ifadah & Sa\'i Haji (Tahallul Tsani)',
    locationAr: 'المسجد الحرام بمكة المكرمة',
    locationEn: 'Masjid al-Haram, Makkah',
    locationUr: 'مسجد الحرام، مکہ مکرمہ',
    locationId: 'Masjidil Haram, Makkah',
    rulingsAr: [
      'ينزل الحاج إلى المسجد الحرام فيطوف طواف الإفاضة 7 أشواط (ركن لا يصح الحج بدونه) ويصلي ركعتين خلف المقام.',
      'يسعى المتمتع بين الصفا والمروة 7 أشواط سعي الحج (أما القارن والمفرد فإن كانا سعيا مع طواف القدوم فلا سعي عليهما).',
      'بعد طواف الإفاضة والرمي والحلق يحصل «التحلل الأكبر» ويحل للحاج كل شيء. ويجوز تأخير طواف الإفاضة إلى أيام التشريق دفعاً للزحام.',
    ],
    rulingsEn: [
      'Return to Masjid al-Haram to perform Tawaf al-Ifadah (7 laps — an essential pillar of Hajj) followed by 2 rak\'ahs.',
      'Tamattu\' pilgrims perform Sa\'i of Hajj (7 laps). Qiran/Ifrad pilgrims only perform Sa\'i if they did not do it after Tawaf al-Qudum.',
      'Full Tahallul is now complete. Tawaf al-Ifadah may safely be delayed to the Days of Tashreeq to avoid severe crowds.',
    ],
    rulingsUr: [
      'مسجد الحرام جا کر طوافِ افاضہ کے 7 چکر لگائے (یہ رکن ہے جس کے بغیر حج صحیح نہیں) اور مقامِ ابراہیم کے پیچھے دو رکعت پڑھے۔',
      'تمتع کرنے والا صفا و مروہ کے درمیان حج کی سعی کے 7 چکر لگائے (قران اور افراد والے اگر طوافِ قدوم کے ساتھ سعی کر چکے ہوں تو ان پر دوبارہ سعی نہیں)۔',
      'رمی، حلق اور طوافِ افاضہ کے بعد «تحللِ اکبر» حاصل ہو جاتا ہے اور ہر چیز حلال ہو جاتی ہے۔ ہجوم سے بچنے کے لیے طوافِ افاضہ ایامِ تشریق تک مؤخر کیا جا سکتا ہے۔',
    ],
    rulingsId: [
      'Menuju Masjidil Haram untuk Tawaf Ifadah 7 putaran (rukun yang haji tidak sah tanpanya), lalu salat dua rakaat di belakang Maqam Ibrahim.',
      'Jamaah tamattu melakukan sa\'i haji 7 kali antara Safa dan Marwah (jamaah qiran dan ifrad yang sudah sa\'i setelah Tawaf Qudum tidak perlu mengulang).',
      'Setelah melontar, bercukur, dan Tawaf Ifadah tercapai «tahallul tsani» dan semua larangan gugur. Tawaf Ifadah boleh ditunda ke hari Tasyriq untuk menghindari kepadatan.',
    ],
    linkedUmrahCardIndex: 5,
    counterModeLink: 'tawaf',
  ),
  HajjGuideStep(
    id: 'hajj_tashreeq_11',
    stepNumber: 7,
    dayGroup: 'tashreeq',
    dayBadgeAr: '11 ذو الحجة · أول أيام التشريق',
    dayBadgeEn: '11 Dhul Hijjah · 1st Day of Tashreeq',
    dayBadgeUr: '11 ذوالحجہ · ایامِ تشریق کا پہلا دن',
    dayBadgeId: '11 Zulhijah · Hari Tasyriq Pertama',
    titleAr: 'المبيت بمنى ورمي الجمرات الثلاث (21 حصاة)',
    titleEn: 'Mina Stay & Stoning All 3 Jamarat (21 Pebbles)',
    titleUr: 'منیٰ میں قیام اور تینوں جمرات کی رمی (21 کنکریاں)',
    titleId: 'Mabit di Mina & Melontar Tiga Jumrah (21 Kerikil)',
    locationAr: 'منى — الصغرى ثم الوسطى ثم الكبرى',
    locationEn: 'Mina — Small, Middle, then Large Pillar',
    locationUr: 'منیٰ — چھوٹا، درمیانہ، پھر بڑا جمرہ',
    locationId: 'Mina — Ula, Wusta, lalu Aqabah',
    rulingsAr: [
      'يبيت الحاج بمنى ليلة الحادي عشر، وبعد زوال الشمس (دخول وقت الظهر) يرمي الجمرات الثلاث بالترتيب: الصغرى (7) ثم الوسطى (7) ثم العقبة الكبرى (7).',
      'يُسن بعد رمي الجمرة الصغرى والوسطى أن يتقدم قليلاً ويستقبل القبلة ويدعو الله طويلاً رافعاً يديه، ولا يقف بعد الجمرة الكبرى.',
      'يُكثر من التكبير والذكر في أيام التشريق، فهي أيام أكل وشرب وذكر لله تعالى.',
    ],
    rulingsEn: [
      'Stay overnight in Mina; after solar noon (Dhuhr), stone all 3 Jamarat in order: Small (7), Middle (7), and Large (7) = 21 pebbles.',
      'Sunnah: after Small and Middle Jamarat, step aside facing the Qibla and make lengthy Dua with raised hands; do not pause after the Large pillar.',
      'Recite the Takbir of Tashreeq frequently throughout these blessed days.',
    ],
    rulingsUr: [
      '11 کی رات منیٰ میں گزارے اور زوال کے بعد (ظہر کا وقت شروع ہونے پر) ترتیب سے تینوں جمرات کی رمی کرے: چھوٹا (7)، درمیانہ (7)، پھر بڑا (7)۔',
      'سنت ہے کہ چھوٹے اور درمیانے جمرے کی رمی کے بعد ذرا آگے ہو کر قبلہ رخ ہاتھ اٹھا کر لمبی دعا کرے، بڑے جمرے کے بعد نہ ٹھہرے۔',
      'ایامِ تشریق میں کثرت سے تکبیر اور ذکر کرے کہ یہ کھانے پینے اور اللہ کے ذکر کے دن ہیں۔',
    ],
    rulingsId: [
      'Bermalam di Mina pada malam ke-11; setelah matahari tergelincir (masuk Zuhur) lontar tiga jumrah berurutan: Ula (7), Wusta (7), lalu Aqabah (7).',
      'Disunahkan setelah Ula dan Wusta maju sedikit, menghadap kiblat, dan berdoa lama sambil mengangkat tangan; tidak berhenti setelah Aqabah.',
      'Perbanyak takbir dan zikir pada hari-hari Tasyriq, karena itu hari makan, minum, dan mengingat Allah.',
    ],
    inlineDua: HajjInlineDua(
      titleAr: 'تكبير أيام التشريق',
      titleEn: 'Takbir of Tashreeq',
      titleUr: 'ایامِ تشریق کی تکبیر',
      titleId: 'Takbir Hari Tasyriq',
      arabic:
          'اللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ، لَا إِلَٰهَ إِلَّا اللَّهُ، وَاللَّهُ أَكْبَرُ اللَّهُ أَكْبَرُ وَلِلَّهِ الْحَمْدُ',
      transliteration:
          'Allahu Akbar, Allahu Akbar, la ilaha illallah, wallahu Akbar, Allahu Akbar wa lillahil-hamd.',
      en: 'Allah is the Greatest, Allah is the Greatest. There is no deity worthy of worship except Allah. Allah is the Greatest, Allah is the Greatest, and to Allah belongs all praise.',
      ur: 'اللہ سب سے بڑا ہے، اللہ سب سے بڑا ہے، اللہ کے سوا کوئی معبود نہیں، اور اللہ سب سے بڑا ہے، اللہ سب سے بڑا ہے اور تمام تعریفیں اللہ ہی کے لیے ہیں۔',
      idTrans:
          'Allah Mahabesar, Allah Mahabesar, tiada tuhan selain Allah. Allah Mahabesar, Allah Mahabesar, dan segala puji hanya bagi Allah.',
      reference: 'ثابت عن الصحابة (ابن مسعود رضي الله عنه)',
    ),
    counterModeLink: 'jamarat',
    jamaratPillarLink: 'sughra',
  ),
  HajjGuideStep(
    id: 'hajj_tashreeq_12',
    stepNumber: 8,
    dayGroup: 'tashreeq',
    dayBadgeAr: '12 ذو الحجة · ثاني أيام التشريق',
    dayBadgeEn: '12 Dhul Hijjah · 2nd Day of Tashreeq',
    dayBadgeUr: '12 ذوالحجہ · ایامِ تشریق کا دوسرا دن',
    dayBadgeId: '12 Zulhijah · Hari Tasyriq Kedua',
    titleAr: 'رمي الجمرات الثلاث وخيار التعجّل',
    titleEn: 'Stoning All 3 Jamarat & Option to Leave Early',
    titleUr: 'تینوں جمرات کی رمی اور جلد واپسی کا اختیار',
    titleId: 'Melontar Tiga Jumrah & Pilihan Nafar Awal',
    locationAr: 'منى — الصغرى ثم الوسطى ثم الكبرى',
    locationEn: 'Mina — Small, Middle, then Large Pillar',
    locationUr: 'منیٰ — چھوٹا، درمیانہ، پھر بڑا جمرہ',
    locationId: 'Mina — Ula, Wusta, lalu Aqabah',
    rulingsAr: [
      'بعد المبيت بمنى ليلة الثاني عشر، يرمي الجمرات الثلاث بعد الزوال (7 حصيات لكل جمرة = 21 حصاة) مع الدعاء بعد الصغرى والوسطى.',
      'من أراد «التعجّل» فيخرج من منى قبل غروب شمس اليوم الثاني عشر، ولا إثم عليه.',
      'من غربت عليه الشمس وهو في منى (بغير عذر الزحام بعد الاستعداد للخروج) لزمه المبيت لليوم الثالث عشر، والتأخر أفضل وأعظم أجراً.',
    ],
    rulingsEn: [
      'After staying overnight in Mina, stone all 3 Jamarat after Dhuhr (7 pebbles each = 21 total), making Dua after Small and Middle.',
      'Those choosing early departure (Ta\'ajjul) must leave Mina before sunset on the 12th.',
      'Staying for the 13th is preferred and carries greater reward; if sunset overtakes you before departing, remain for the 13th.',
    ],
    rulingsUr: [
      '12 کی رات منیٰ میں گزارنے کے بعد زوال کے بعد تینوں جمرات کی رمی کرے (ہر جمرے کو 7، کل 21 کنکریاں) اور چھوٹے و درمیانے کے بعد دعا کرے۔',
      'جو «تعجیل» (جلد واپسی) چاہے وہ 12 تاریخ کو سورج غروب ہونے سے پہلے منیٰ سے نکل جائے، اس پر کوئی گناہ نہیں۔',
      'جسے منیٰ میں سورج غروب ہو جائے (سوائے اس کے کہ نکلنے کی تیاری کے بعد ہجوم کی وجہ سے رکا ہو) اس پر 13 تاریخ تک قیام لازم ہے، اور ٹھہرنا افضل اور زیادہ اجر کا باعث ہے۔',
    ],
    rulingsId: [
      'Setelah bermalam di Mina pada malam ke-12, lontar tiga jumrah setelah Zuhur (masing-masing 7 = 21 kerikil), dengan berdoa setelah Ula dan Wusta.',
      'Yang memilih nafar awal harus keluar dari Mina sebelum matahari terbenam tanggal 12, dan tidak berdosa.',
      'Jika matahari terbenam saat masih di Mina (kecuali tertahan kepadatan setelah bersiap berangkat), wajib bermalam hingga tanggal 13; menetap lebih utama dan lebih besar pahalanya.',
    ],
    counterModeLink: 'jamarat',
    jamaratPillarLink: 'sughra',
  ),
  HajjGuideStep(
    id: 'hajj_tashreeq_13',
    stepNumber: 9,
    dayGroup: 'tashreeq',
    dayBadgeAr: '13 ذو الحجة · ثالث أيام التشريق (للمتأخرين)',
    dayBadgeEn: '13 Dhul Hijjah · 3rd Day of Tashreeq (Optional)',
    dayBadgeUr: '13 ذوالحجہ · ایامِ تشریق کا تیسرا دن (ٹھہرنے والوں کے لیے)',
    dayBadgeId: '13 Zulhijah · Hari Tasyriq Ketiga (Nafar Tsani)',
    titleAr: 'الرمي الأخير والمغادرة إلى مكة',
    titleEn: 'Final Stoning & Return to Makkah',
    titleUr: 'آخری رمی اور مکہ واپسی',
    titleId: 'Lontaran Terakhir & Kembali ke Makkah',
    locationAr: 'منى ← مكة المكرمة',
    locationEn: 'Mina → Makkah',
    locationUr: 'منیٰ ← مکہ مکرمہ',
    locationId: 'Mina → Makkah',
    rulingsAr: [
      'يبيت المتأخر ليلة الثالث عشر بمنى، ثم يرمي الجمرات الثلاث بعد الزوال بالترتيب (21 حصاة) كما فعل في اليومين السابقين.',
      'وبهذا تنتهي مناسك منى بحمد الله وفضله، ويعود الحاج إلى مكة المكرمة.',
    ],
    rulingsEn: [
      'Stay the night of the 13th in Mina, then stone all 3 Jamarat in order after Dhuhr (21 pebbles) as on the previous days.',
      'The rites of Mina are now complete by Allah\'s grace; return to Makkah.',
    ],
    rulingsUr: [
      'ٹھہرنے والا 13 کی رات منیٰ میں گزارے، پھر پچھلے دو دنوں کی طرح زوال کے بعد ترتیب سے تینوں جمرات کی رمی (21 کنکریاں) کرے۔',
      'اس کے ساتھ اللہ کے فضل سے منیٰ کے مناسک مکمل ہو جاتے ہیں اور حاجی مکہ مکرمہ لوٹ آتا ہے۔',
    ],
    rulingsId: [
      'Yang nafar tsani bermalam di Mina pada malam ke-13, lalu melontar tiga jumrah berurutan setelah Zuhur (21 kerikil) seperti dua hari sebelumnya.',
      'Dengan ini selesailah amalan di Mina atas karunia Allah, dan jamaah kembali ke Makkah.',
    ],
    counterModeLink: 'jamarat',
    jamaratPillarLink: 'sughra',
  ),
  HajjGuideStep(
    id: 'hajj_wada',
    stepNumber: 10,
    dayGroup: 'farewell',
    dayBadgeAr: 'ختام الحج · طواف الوداع',
    dayBadgeEn: 'Conclusion · Farewell Tawaf',
    dayBadgeUr: 'حج کا اختتام · طوافِ وداع',
    dayBadgeId: 'Penutup Haji · Tawaf Wada\'',
    titleAr: 'طواف الوداع قبل السفر',
    titleEn: 'Tawaf al-Wada\' (Farewell Tawaf)',
    titleUr: 'روانگی سے پہلے طوافِ وداع',
    titleId: 'Tawaf Wada\' Sebelum Pulang',
    locationAr: 'المسجد الحرام بمكة المكرمة',
    locationEn: 'Masjid al-Haram, Makkah',
    locationUr: 'مسجد الحرام، مکہ مکرمہ',
    locationId: 'Masjidil Haram, Makkah',
    rulingsAr: [
      'يجعل الحاج آخر عهده بالبيت طواف الوداع 7 أشواط (واجب عند الجمهور) بعد إنهاء جميع أموره والاستعداد للسفر.',
      'يُعفى من طواف الوداع الحائض والنفساء تخفيفاً من الشرع الكريم.',
      'تقبّل الله حجّك، وغفر ذنبك، وأخلف عليك نفقتك — حجّاً مبروراً وسعياً مشكوراً وذنباً مغفوراً!',
    ],
    rulingsEn: [
      'Make Tawaf al-Wada\' (7 laps) your very last act in Makkah right before departing (obligatory for non-residents).',
      'Women experiencing menstruation or postnatal bleeding are mercifully exempted from Farewell Tawaf.',
      'May Allah accept your Hajj, forgive your sins, and reward your efforts — Hajj Mabrur!',
    ],
    rulingsUr: [
      'تمام کام نمٹا کر اور سفر کی تیاری کے بعد، مکہ میں آخری عمل طوافِ وداع (7 چکر) کو بنائے (جمہور کے نزدیک واجب ہے)۔',
      'حیض اور نفاس والی عورتوں سے شریعت نے آسانی کے طور پر طوافِ وداع معاف کیا ہے۔',
      'اللہ آپ کا حج قبول فرمائے، گناہ بخشے اور خرچ کا بدلہ دے — حجِ مبرور، سعیِ مشکور اور ذنبِ مغفور!',
    ],
    rulingsId: [
      'Jadikan Tawaf Wada\' (7 putaran) amalan terakhir di Makkah setelah semua urusan selesai dan siap berangkat (wajib menurut jumhur ulama).',
      'Perempuan yang haid atau nifas dibebaskan dari Tawaf Wada\' sebagai keringanan syariat.',
      'Semoga Allah menerima haji Anda, mengampuni dosa, dan mengganti biaya Anda — haji mabrur!',
    ],
    linkedUmrahCardIndex: 11,
    counterModeLink: 'tawaf',
  ),
];
