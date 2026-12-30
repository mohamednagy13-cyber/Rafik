import '../l10n/app_lang.dart';
import 'quran.dart';

/// How a recitation is read.
enum RecitationStyle {
  /// Measured and plain, for daily reading.
  murattal,

  /// Slow and melodic, for listening.
  mujawwad,

  /// Slow and clear, to repeat after.
  teaching,
}

/// A recitation of the whole Quran in one file per ayah, from EveryAyah.com.
/// Each folder was checked there for all 6,236 ayat.
///
/// Permission: the King Fahd Complex offered its recordings of Al-Hudhaify,
/// Ayyub, Basfar and Al-Akhdar free for use in apps. No written permission was
/// found for the others; the owner chose on 27 December 2026 to include famous
/// reciters anyway. To take one out, delete its entry: a reader who chose it
/// gets Alafasy.
enum Reciter {
  alafasy(
    'Alafasy_128kbps',
    'مشاري العفاسي',
    'Mishary Alafasy',
    1.7,
    initial: 'ع',
    also: 'Mishari Rashid Al-Afasy',
  ),
  husary(
    'Husary_64kbps',
    'محمود خليل الحصري',
    'Mahmoud Al-Husary',
    1.2,
    initial: 'ح',
    also: 'Khalil Hussary',
  ),
  minshawi(
    'Minshawy_Murattal_128kbps',
    'محمد صديق المنشاوي',
    'Mohamed Al-Minshawi',
    1.7,
    initial: 'م',
    also: 'Muhammad Siddiq Menshawi',
  ),
  abdulBasit(
    'Abdul_Basit_Murattal_64kbps',
    'عبد الباسط عبد الصمد',
    'Abdul Basit Abdul Samad',
    0.9,
    initial: 'ع',
    also: 'Abdelbasset Abdessamad Abdussamad',
  ),
  sudais(
    'Abdurrahmaan_As-Sudais_64kbps',
    'عبد الرحمن السديس',
    'Abdurrahman As-Sudais',
    0.6,
    initial: 'س',
    also: 'Abdul Rahman Al-Sudais',
  ),
  maher(
    'Maher_AlMuaiqly_64kbps',
    'ماهر المعيقلي',
    'Maher Al-Muaiqly',
    0.6,
    initial: 'م',
    also: 'Mueaqly',
  ),
  shuraym(
    'Saood_ash-Shuraym_64kbps',
    'سعود الشريم',
    'Saud Ash-Shuraim',
    0.5,
    initial: 'ش',
    also: 'Saood Al-Shuraym',
  ),
  dussary(
    'Yasser_Ad-Dussary_128kbps',
    'ياسر الدوسري',
    'Yasser Ad-Dossari',
    1.5,
    initial: 'د',
    also: 'Yasir Al-Dosari Dussary',
  ),
  husaryMujawwad(
    'Husary_Mujawwad_64kbps',
    'محمود خليل الحصري',
    'Mahmoud Al-Husary',
    1.8,
    initial: 'ح',
    also: 'Khalil Hussary',
    style: RecitationStyle.mujawwad,
  ),
  minshawiMujawwad(
    'Minshawy_Mujawwad_64kbps',
    'محمد صديق المنشاوي',
    'Mohamed Al-Minshawi',
    1.7,
    initial: 'م',
    also: 'Muhammad Siddiq Menshawi',
    style: RecitationStyle.mujawwad,
  ),
  abdulBasitMujawwad(
    'Abdul_Basit_Mujawwad_128kbps',
    'عبد الباسط عبد الصمد',
    'Abdul Basit Abdul Samad',
    3.4,
    initial: 'ع',
    also: 'Abdelbasset Abdessamad Abdussamad',
    style: RecitationStyle.mujawwad,
  ),
  husaryTeaching(
    'Husary_Muallim_128kbps',
    'محمود خليل الحصري',
    'Mahmoud Al-Husary',
    2.8,
    initial: 'ح',
    also: 'Khalil Hussary Muallim',
    style: RecitationStyle.teaching,
  ),
  hudhaify(
    'Hudhaify_64kbps',
    'علي الحذيفي',
    'Ali Al-Hudhaify',
    0.9,
    initial: 'ح',
    also: 'Huthaify Hudhaifi',
  ),
  ayyoub(
    'Muhammad_Ayyoub_64kbps',
    'محمد أيوب',
    'Muhammad Ayyub',
    0.9,
    initial: 'أ',
    also: 'Mohamed Ayoub',
  ),
  basfar(
    'Abdullah_Basfar_64kbps',
    'عبد الله بصفر',
    'Abdullah Basfar',
    0.9,
    initial: 'ب',
  ),
  akhdar(
    'Ibrahim_Akhdar_32kbps',
    'إبراهيم الأخضر',
    'Ibrahim Al-Akhdar',
    0.5,
    initial: 'أ',
  ),
  ghamdi(
    'Ghamadi_40kbps',
    'سعد الغامدي',
    'Saad Al-Ghamdi',
    0.5,
    initial: 'غ',
    also: 'Ghamadi',
  ),
  ajmi(
    'Ahmed_ibn_Ali_al-Ajamy_64kbps_QuranExplorer.Com',
    'أحمد العجمي',
    'Ahmad Al-Ajmi',
    0.8,
    initial: 'ع',
    also: 'Ahmed Ali Al-Ajamy',
  ),
  shatri(
    'Abu_Bakr_Ash-Shaatree_64kbps',
    'أبو بكر الشاطري',
    'Abu Bakr Ash-Shatri',
    0.8,
    initial: 'ش',
    also: 'Al-Shatri',
  ),
  qatami(
    'Nasser_Alqatami_128kbps',
    'ناصر القطامي',
    'Nasser Al-Qatami',
    1.2,
    initial: 'ق',
    also: 'Nasir',
  ),
  juhany(
    'Abdullaah_3awwaad_Al-Juhaynee_128kbps',
    'عبد الله عواد الجهني',
    'Abdullah Al-Juhany',
    1.2,
    initial: 'ج',
    also: 'Awwad Juhaynee',
  ),
  budair(
    'Salah_Al_Budair_128kbps',
    'صلاح البدير',
    'Salah Al-Budair',
    1.3,
    initial: 'ب',
    also: 'Budayr',
  ),
  qasim(
    'Muhsin_Al_Qasim_192kbps',
    'عبد المحسن القاسم',
    'Abdul Muhsin Al-Qasim',
    1.8,
    initial: 'ق',
    also: 'Qasem',
  ),
  aliJaber(
    'Ali_Jaber_64kbps',
    'علي جابر',
    'Ali Jaber',
    0.7,
    initial: 'ج',
    also: 'Jabir',
  ),
  rifai(
    'Hani_Rifai_64kbps',
    'هاني الرفاعي',
    'Hani Ar-Rifai',
    0.7,
    initial: 'ر',
    also: 'Al-Rifai',
  ),
  abbad(
    'Fares_Abbad_64kbps',
    'فارس عباد',
    'Fares Abbad',
    0.6,
    initial: 'ع',
    also: 'Faris',
  ),
  jibreel(
    'Muhammad_Jibreel_64kbps',
    'محمد جبريل',
    'Muhammad Jibreel',
    0.8,
    initial: 'ج',
    also: 'Mohamed Gebril Jibril',
  ),
  tablawi(
    'Mohammad_al_Tablaway_64kbps',
    'محمد محمود الطبلاوي',
    'Mohamed At-Tablawi',
    0.9,
    initial: 'ط',
    also: 'Muhammad Al-Tablawi',
  ),
  tunaiji(
    'khalefa_al_tunaiji_64kbps',
    'خليفة الطنيجي',
    'Khalifa Al-Tunaiji',
    0.8,
    initial: 'ط',
  );

  const Reciter(
    this.source,
    this.nameArabic,
    this.nameLatin,
    this.gigabytes, {
    required this.initial,
    this.also = '',
    this.style = RecitationStyle.murattal,
  });

  /// The folder on EveryAyah.com.
  final String source;
  final String nameArabic;
  final String nameLatin;

  /// Size of the whole Quran, as listed on EveryAyah.com.
  final double gigabytes;

  /// First letter of the name the reciter is known by, for who has no photo.
  final String initial;

  /// Other ways to write the name in Latin letters, for the search.
  final String also;
  final RecitationStyle style;

  /// The photo in assets/images/reciters, or null. Only photos whose licence
  /// allows it: assets/licenses/reciters.txt.
  String? get photo => switch (this) {
    minshawi || minshawiMujawwad => 'minshawi.webp',
    sudais => 'sudais.webp',
    _ => null,
  };

  String label(AppLang lang) => lang.isRtl ? nameArabic : nameLatin;

  String url(int sura, int aya) =>
      'https://everyayah.com/data/$source/'
      '${'$sura'.padLeft(3, '0')}${'$aya'.padLeft(3, '0')}.mp3';

  /// Folder on the phone. Alafasy's files were there before the others, beside
  /// the audio of the duas, and stay there so nobody downloads them again.
  String get folder => this == alafasy ? '' : '$name/';

  String key(int sura, int aya) => '$folder${sura}_$aya';

  /// Whether every word of [query] begins a word of the name, in Arabic or in
  /// Latin letters, whichever way it is spelled.
  bool matches(String query) {
    final names = _words('$nameArabic $nameLatin $also');
    return _words(
      query,
    ).every((word) => names.any((name) => name.startsWith(word)));
  }

  static final _between = RegExp(r"[\s\-'’.،,]+");

  static Set<String> _words(String text) => {
    for (final word in text.split(_between)) ...{
      if (_sound(word) case final sound when sound.isNotEmpty) sound,
    },
  };

  /// One spelling for words that sound the same: "Menshawy" and "Minshawi",
  /// "المنشاوى" and "منشاوي".
  static String _sound(String word) {
    final arabic = Quran.normalize(word);
    if (RegExp('[ء-ي]').hasMatch(arabic)) {
      return arabic.length > 3 && arabic.startsWith('ال')
          ? arabic.substring(2)
          : arabic;
    }
    // The article, which is written in many ways, is a word of its own here.
    final latin = word.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
    if (const {'al', 'el', 'as', 'ash', 'ad', 'ar', 'at'}.contains(latin)) {
      return '';
    }
    return latin
        .replaceAll('ou', 'u')
        .replaceAll('oo', 'u')
        .replaceAll('ee', 'i')
        .replaceAll(RegExp('[ey]'), 'i')
        .replaceAll('o', 'u')
        .replaceAllMapped(RegExp(r'(.)\1+'), (m) => m[1]!);
  }

  static Reciter? find(String? name) => values.asNameMap()[name];

  static Reciter fromName(String? name) => find(name) ?? alafasy;
}
