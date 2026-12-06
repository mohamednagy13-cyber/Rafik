import '../l10n/app_lang.dart';

class UmrahGuideStep {
  final String id;
  final int stepNumber;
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
  final List<int> linkedUmrahCardIndices;
  final String? lapModeLink; // 'tawaf', 'sai', or null

  const UmrahGuideStep({
    required this.id,
    required this.stepNumber,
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
    required this.linkedUmrahCardIndices,
    this.lapModeLink,
  });

  int get linkedUmrahCardIndex =>
      linkedUmrahCardIndices.isNotEmpty ? linkedUmrahCardIndices.first : 0;

  String title(AppLang lang) =>
      lang.pick(ar: titleAr, en: titleEn, ur: titleUr, id: titleId);

  String location(AppLang lang) =>
      lang.pick(ar: locationAr, en: locationEn, ur: locationUr, id: locationId);

  List<String> rulings(AppLang lang) =>
      lang.pick(ar: rulingsAr, en: rulingsEn, ur: rulingsUr, id: rulingsId);
}

/// All 12 Umrah Duas (indices 0..11) mapped across the 9 illustrated Umrah steps,
/// with full Arabic, English, Urdu, and Indonesian step translations.
const List<UmrahGuideStep> kUmrahGuideSteps = [
  UmrahGuideStep(
    id: 'miqat',
    stepNumber: 1,
    titleAr: 'الإحرام من الميقات',
    titleEn: 'Ihram at the Miqat',
    titleUr: 'میقات سے احرام باندھنا',
    titleId: 'Ihram di Miqat',
    locationAr: 'الميقات المحدد (أو الطائرة قبله)',
    locationEn: 'Designated Miqat (or on flight prior)',
    locationUr: 'مقررہ میقات (یا پرواز کے دوران)',
    locationId: 'Miqat yang ditentukan (atau di pesawat)',
    rulingsAr: [
      'الاغتسال والتطيب في البدن قبل لبس الإحرام (للرجل: إزار ورداء، وللمرأة: لباسها الساتر بلا نقاب ولا قفازين).',
      'استحضار النية بالقلب والتلفظ بـ «لبيك اللهم عمرة» عند محاذاة الميقات واجتناب محظورات الإحرام.',
    ],
    rulingsEn: [
      'Perform Ghusl and wear Ihram garments (two unstitched cloths for men; modest dress without niqab/gloves for women).',
      'Make intention reciting "Labbayka Allahumma Umrah" at the Miqat and observe Ihram restrictions.',
    ],
    rulingsUr: [
      'احرام سے پہلے غسل کریں اور احرام کی چادریں پہنیں (خواتین عام باپردہ لباس پہنیں، نقاب اور دستانے نہ پہنیں)۔',
      'میقات پر دل سے نیت کریں، «لبیک اللھم عمرة» کہیں اور احرام کی پابندیوں کا خیال رکھیں۔',
    ],
    rulingsId: [
      'Mandi sunnah dan kenakan pakaian ihram (dua kain tanpa jahitan untuk pria; pakaian syar\'i tanpa cadar/sarung tangan untuk wanita).',
      'Berniat di Miqat dengan mengucap "Labbayka Allahumma Umrah" dan jauhi larangan ihram.',
    ],
    linkedUmrahCardIndices: [0],
  ),
  UmrahGuideStep(
    id: 'talbiyah',
    stepNumber: 2,
    titleAr: 'التلبية في الطريق إلى الحرم',
    titleEn: 'Reciting the Talbiyah',
    titleUr: 'حرم کی طرف تلبیہ پڑھنا',
    titleId: 'Membaca Talbiyah Menuju Haram',
    locationAr: 'من الميقات حتى رؤية الكعبة',
    locationEn: 'From Miqat until sighting the Kaaba',
    locationUr: 'میقات سے کعبہ شریف دیکھنے تک',
    locationId: 'Dari Miqat hingga melihat Ka\'bah',
    rulingsAr: [
      'الإكثار من التلبية برفع الصوت للرجال وخفضه للنساء طوال الطريق إلى مكة.',
      'تُقطع التلبية عند الشروع في الطواف واستلام الحجر الأسود.',
    ],
    rulingsEn: [
      'Recite Talbiyah frequently (audibly for men, softly for women) on the way to Makkah.',
      'Stop reciting Talbiyah as soon as you begin Tawaf at the Black Stone.',
    ],
    rulingsUr: [
      'راستے بھر کثرت سے تلبیہ پڑھیں (مرد بلند آواز سے اور خواتین آہستہ آواز سے)۔',
      'طواف شروع کرتے اور حجرِ اسود کے سامنے پہنچتے ہی تلبیہ بند کر دیں۔',
    ],
    rulingsId: [
      'Perbanyak membaca Talbiyah sepanjang jalan (pria dengan suara lantang, wanita dengan suara pelan).',
      'Hentikan Talbiyah saat mulai Thawaf di Hajar Aswad.',
    ],
    linkedUmrahCardIndices: [1],
  ),
  UmrahGuideStep(
    id: 'enter_haram',
    stepNumber: 3,
    titleAr: 'دخول المسجد الحرام ورؤية الكعبة',
    titleEn: 'Entering Masjid al-Haram & Sighting Kaaba',
    titleUr: 'مسجد الحرام میں داخلہ اور کعبہ کی زیارت',
    titleId: 'Masuk Masjidil Haram & Melihat Ka\'bah',
    locationAr: 'أبواب المسجد الحرام وصحن المطاف',
    locationEn: 'Grand Mosque Gates & Mataf',
    locationUr: 'مسجد الحرام کے ابواب اور مطاف',
    locationId: 'Pintu Masjidil Haram & Pelataran Thawaf',
    rulingsAr: [
      'تقديم الرجل اليمنى وقراءة دعاء دخول المسجد، ثم الدعاء عند أول رؤية للكعبة المشرفة.',
      'التأكد من الوضوء، وللرجل: الاضطباع (كشف الكتف الأيمن) في طواف العمرة فقط.',
    ],
    rulingsEn: [
      'Enter with your right foot reciting the Mosque entry Dua, then supplicate upon first sighting the Kaaba.',
      'Ensure Wudu; men uncover the right shoulder (Idtiba) during Umrah Tawaf.',
    ],
    rulingsUr: [
      'دایاں پاؤں رکھ کر مسجد میں داخل ہونے کی دعا پڑھیں اور پہلی نظر کعبہ پر پڑتے ہی دعا کریں۔',
      'باوضو رہیں؛ مرد طوافِ عمرہ کے دوران دایاں کندھا کھلا (اضطباع) رکھیں۔',
    ],
    rulingsId: [
      'Masuk dengan kaki kanan sambil membaca doa masuk masjid, lalu berdoa saat pertama melihat Ka\'bah.',
      'Pastikan berwudhu; pria membuka bahu kanan (Idhtiba\') selama Thawaf Umrah.',
    ],
    linkedUmrahCardIndices: [2, 3],
  ),
  UmrahGuideStep(
    id: 'tawaf',
    stepNumber: 4,
    titleAr: 'الطواف بالكعبة (7 أشواط)',
    titleEn: 'Tawaf Around the Kaaba (7 Laps)',
    titleUr: 'کعبہ کا طواف (7 چکر)',
    titleId: 'Thawaf Mengelilingi Ka\'bah (7 Putaran)',
    locationAr: 'صحن المطاف (بدءاً من الحجر الأسود)',
    locationEn: 'Mataf (Starting from the Black Stone)',
    locationUr: 'مطاف (حجرِ اسود سے آغاز)',
    locationId: 'Pelataran Thawaf (Dimulai dari Hajar Aswad)',
    rulingsAr: [
      'ابدأ من محاذاة الحجر الأسود قائلاً «بسم الله والله أكبر»؛ والرَّمَل للرجال في أول 3 أشواط إن تيسّر.',
      'اختم كل شوط بين الركن اليماني والحجر الأسود بآية «ربنا آتنا في الدنيا حسنة...».',
    ],
    rulingsEn: [
      'Start aligned with the Black Stone saying "Bismillah, Allahu Akbar"; men walk briskly (Raml) in the first 3 laps.',
      'Recite "Rabbana atina fid-dunya hasanah..." between the Yemeni Corner and Black Stone.',
    ],
    rulingsUr: [
      'حجرِ اسود کی سیدھ سے «بسم اللہ واللہ اکبر» کہہ کر شروع کریں؛ مرد پہلے 3 چکروں میں رمل کریں۔',
      'رکنِ یمانی اور حجرِ اسود کے درمیان «ربنا آتنا فی الدنیا حسنة...» پڑھیں۔',
    ],
    rulingsId: [
      'Mulai sejajar Hajar Aswad dengan "Bismillah, Allahu Akbar"; pria berjalan cepat (Raml) pada 3 putaran awal.',
      'Baca "Rabbana atina fid-dunya hasanah..." antara Rukun Yamani dan Hajar Aswad.',
    ],
    linkedUmrahCardIndices: [4, 5],
    lapModeLink: 'tawaf',
  ),
  UmrahGuideStep(
    id: 'maqam',
    stepNumber: 5,
    titleAr: 'ركعتا الطواف خلف مقام إبراهيم',
    titleEn: 'Two Rak’ahs Behind Maqam Ibrahim',
    titleUr: 'مقامِ ابراہیم کے پیچھے دو رکعت نماز',
    titleId: 'Shalat 2 Rakaat di Belakang Maqam Ibrahim',
    locationAr: 'خلف مقام إبراهيم أو أي مكان بالمسجد',
    locationEn: 'Behind Maqam Ibrahim or anywhere in the Haram',
    locationUr: 'مقامِ ابراہیم کے پیچھے یا مسجد میں کہیں بھی',
    locationId: 'Di belakang Maqam Ibrahim atau di mana saja di Haram',
    rulingsAr: [
      'يغطي الرجل كتفه الأيمن بعد الطواف، ويُصلي ركعتين خفيفتين يقرأ فيهما (الكافرون) و(الإخلاص).',
    ],
    rulingsEn: [
      'Men cover both shoulders and pray two brief rak’ahs reciting Surah Al-Kafirun and Surah Al-Ikhlas.',
    ],
    rulingsUr: [
      'طواف کے بعد مرد دونوں کندھے ڈھانپ لیں اور دو رکعت نفل (سورہ الکافرون اور الاخلاص کے ساتھ) ادا کریں۔',
    ],
    rulingsId: [
      'Pria menutup kembali bahu kanan, lalu shalat 2 rakaat ringan dengan Surah Al-Kafirun dan Al-Ikhlas.',
    ],
    linkedUmrahCardIndices: [6],
  ),
  UmrahGuideStep(
    id: 'zamzam',
    stepNumber: 6,
    titleAr: 'الشرب من ماء زمزم والدعاء',
    titleEn: 'Drinking Zamzam Water',
    titleUr: 'آبِ زمزم پینا اور دعا کرنا',
    titleId: 'Minum Air Zamzam & Berdoa',
    locationAr: 'نقاط سقيا زمزم بالمسجد الحرام',
    locationEn: 'Zamzam Dispensers in the Haram',
    locationUr: 'مسجد الحرام میں زمزم کے مقامات',
    locationId: 'Dispenser Air Zamzam di Masjidil Haram',
    rulingsAr: [
      'استقبل القبلة، وسمّ الله، واشرب وتضلّع من ماء زمزم وادعُ بالعلم النافع والرزق الواسع والشفاء.',
    ],
    rulingsEn: [
      'Face the Qibla, say Bismillah, drink deeply, and make Dua for beneficial knowledge, provision, and healing.',
    ],
    rulingsUr: [
      'قبلہ رخ ہو کر بسم اللہ پڑھیں، خوب سیراب ہو کر زمزم پئیں اور نفع بخش علم، رزق اور شفا کی دعا کریں۔',
    ],
    rulingsId: [
      'Menghadap kiblat, baca Bismillah, minum hingga puas, dan berdoa memohon ilmu bermanfaat, rezeki, serta kesembuhan.',
    ],
    linkedUmrahCardIndices: [7],
  ),
  UmrahGuideStep(
    id: 'sai_start',
    stepNumber: 7,
    titleAr: 'التوجه إلى الصفا وبدء السعي',
    titleEn: 'Ascending Safa & Beginning Sa’i',
    titleUr: 'صفا پر چڑھنا اور سعی کا آغاز',
    titleId: 'Menuju Bukit Shafa & Memulai Sa\'i',
    locationAr: 'جبل الصفا — مطلع المسعى',
    locationEn: 'Mount Safa — Start of Mas’a',
    locationUr: 'کوہِ صفا — مسعیٰ کا آغاز',
    locationId: 'Bukit Shafa — Awal Mas\'a',
    rulingsAr: [
      'اقرأ «إن الصفا والمروة من شعائر الله...» عند الدنو من الصفا، ثم استقبل القبلة فوق الصفا وكبّر ووحّد الله وادعُ ثلاثاً.',
    ],
    rulingsEn: [
      'Recite the Ayah of Safa & Marwa upon approaching Safa, then face the Qibla on Safa and glorify Allah three times.',
    ],
    rulingsUr: [
      'صفا کے قریب آیت «ان الصفا والمروة...» پڑھیں، پھر قبلہ رخ ہو کر تکبیر، تہلیل اور تین بار دعا کریں۔',
    ],
    rulingsId: [
      'Baca ayat Shafa & Marwah saat mendekati Shafa, lalu menghadap kiblat, bertakbir, bertahlil, dan berdoa tiga kali.',
    ],
    linkedUmrahCardIndices: [8, 9],
  ),
  UmrahGuideStep(
    id: 'sai_laps',
    stepNumber: 8,
    titleAr: 'السعي بين الصفا والمروة (7 أشواط)',
    titleEn: 'Sa’i Between Safa & Marwa (7 Laps)',
    titleUr: 'صفا اور مروہ کے درمیان سعی (7 چکر)',
    titleId: 'Sa\'i Antara Shafa & Marwah (7 Kali)',
    locationAr: 'المسعى (الذهاب شوط والعودة شوط)',
    locationEn: 'Mas’a (Safa→Marwa = 1, Marwa→Safa = 2)',
    locationUr: 'مسعیٰ (صفا سے مروہ 1 چکر، واپسی 2)',
    locationId: 'Mas\'a (Shafa→Marwah = 1, Marwah→Shafa = 2)',
    rulingsAr: [
      'من الصفا للمروة شوط ومن المروة للصفا شوط (تختم بالمروة)، ويسرع الرجال فقط بين العلمين الأخضرين.',
    ],
    rulingsEn: [
      'Safa to Marwa is 1 lap, Marwa to Safa is lap 2 (finishing at Marwa); men jog lightly between the green lights.',
    ],
    rulingsUr: [
      'صفا سے مروہ 1 چکر اور مروہ سے صفا دوسرا چکر (اختتام مروہ پر)؛ صرف مرد سبز نشانات کے درمیان تیز چلیں۔',
    ],
    rulingsId: [
      'Shafa ke Marwah dihitung 1, Marwah ke Shafa dihitung 2 (berakhir di Marwah); pria berlari kecil di antara lampu hijau.',
    ],
    linkedUmrahCardIndices: [10, 9],
    lapModeLink: 'sai',
  ),
  UmrahGuideStep(
    id: 'halq',
    stepNumber: 9,
    titleAr: 'الحلق أو التقصير والتحلل من الإحرام',
    titleEn: 'Halq / Taqsir & Completing Umrah',
    titleUr: 'حلق یا قصر اور عمرہ کی تکمیل',
    titleId: 'Tahallul (Cukur/Potong Rambut) & Selesai',
    locationAr: 'بعد إتمام الشوط السابع عند المروة',
    locationEn: 'After completing Lap 7 at Marwa',
    locationUr: 'مروہ پر ساتویں چکر کے بعد',
    locationId: 'Setelah menyelesaikan putaran ke-7 di Marwah',
    rulingsAr: [
      'للرجل: حلق الرأس كاملاً (وهو الأفضل) أو تقصير جميع الرأس. وللمرأة: قص قدر أنملة من أطراف شعرها — تقبّل الله عمرتك!',
    ],
    rulingsEn: [
      'Men shave the head (best) or trim evenly; women trim a fingertip length (~1–2 cm) from hair ends. Taqabbal Allah!',
    ],
    rulingsUr: [
      'مرد پورا سر منڈوائیں (افضل) یا پورے سر کے بال کتروائیں؛ خواتین بالوں کے سروں سے ایک پور کے برابر کٹوائیں — اللہ آپ کا عمرہ قبول فرمائے!',
    ],
    rulingsId: [
      'Pria mencukur habis (lebih utama) atau memendekkan rata seluruh rambut; wanita memotong ujung rambut seujung jari. Semoga Umrah mabrur!',
    ],
    linkedUmrahCardIndices: [11],
  ),
];
