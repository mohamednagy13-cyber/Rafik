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
    also: 'Mishari Mashari Rashid Rashed Al-Afasy راشد',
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

  /// Other names and spellings, for the search.
  final String also;
  final RecitationStyle style;

  /// The photo in assets/images/reciters, or null. Only photos whose licence
  /// allows it: assets/licenses/reciters.txt.
  String? get photo => switch (this) {
    abbad => 'abbad.webp',
    abdulBasit || abdulBasitMujawwad => 'abdulbasit.webp',
    ajmi => 'ajmi.webp',
    akhdar => 'akhdar.webp',
    alafasy => 'alafasy.webp',
    aliJaber => 'aliJaber.webp',
    ayyoub => 'ayyoub.webp',
    basfar => 'basfar.webp',
    budair => 'budair.webp',
    dussary => 'dussary.webp',
    ghamdi => 'ghamdi.webp',
    hudhaify => 'hudhaify.webp',
    husary || husaryMujawwad || husaryTeaching => 'husary.webp',
    jibreel => 'jibreel.webp',
    juhany => 'juhany.webp',
    maher => 'maher.webp',
    minshawi || minshawiMujawwad => 'minshawi.webp',
    qasim => 'qasim.webp',
    qatami => 'qatami.webp',
    rifai => 'rifai.webp',
    shatri => 'shatri.webp',
    shuraym => 'shuraym.webp',
    sudais => 'sudais.webp',
    tablawi => 'tablawi.webp',
    tunaiji => 'tunaiji.webp',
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
  /// Latin letters, whichever way it is spelled. "Abdulbasit" and "Alghamdi"
  /// written as one word count too.
  bool matches(String query) {
    if (query.trim().isEmpty) return true;
    final words = _words(query);
    if (words.isEmpty) return false;
    final names = _keys;
    return words
        .where((word) => !_articles.contains(word))
        .every(
          (word) => names.any(
            (name) => name.startsWith(word) || name.startsWith(_bare(word)),
          ),
        );
  }

  /// The name from each of its words to the end, without spaces, both with the
  /// articles and without them.
  Iterable<String> get _keys => [
    for (final text in [nameArabic, nameLatin, also])
      if (_words(text) case final words)
        for (final list in [
          words,
          [
            for (final word in words)
              if (!_articles.contains(word)) _bare(word),
          ],
        ])
          for (var i = 0; i < list.length; i++) list.skip(i).join(),
  ];

  static final _between = RegExp(r"[\s\-'’.،,]+");
  static final _arabic = RegExp('[ء-ي]');

  /// The article as Latin letters write it, after [_sound].
  static const _articles = {'al', 'il', 'as', 'ash', 'ad', 'ar', 'at'};

  static const _accents = {
    'ş': 'sh', 'ç': 'ch', 'ğ': 'g', 'ı': 'i', 'i̇': 'i', 'ö': 'o', 'ü': 'u', //
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ï': 'i', 'î': 'i', 'â': 'a',
    'à': 'a', 'ā': 'a', 'ī': 'i', 'ō': 'o', 'ô': 'o', 'ū': 'u', 'û': 'u',
  };

  static List<String> _words(String text) => [
    for (final word in text.split(_between))
      if (_sound(word) case final sound when sound.isNotEmpty) sound,
  ];

  /// [word] without the article joined to it.
  static String _bare(String word) => switch (word) {
    _ when word.length > 3 && word.startsWith('ال') => word.substring(2),
    _ when word.length > 4 && word.startsWith(RegExp('al|il')) =>
      word.substring(2),
    _ => word,
  };

  /// One spelling for words that sound the same: "Menshawy" and "Minshawi",
  /// "المنشاوى" and "منشاوي".
  static String _sound(String word) {
    // Urdu and Persian keyboards have their own yeh and kaf.
    final arabic = Quran.normalize(
      word.replaceAll('ی', 'ي').replaceAll('ک', 'ك'),
    );
    if (_arabic.hasMatch(arabic)) return arabic;
    var latin = word.toLowerCase();
    _accents.forEach((from, to) => latin = latin.replaceAll(from, to));
    return latin
        .replaceAll(RegExp('[^a-z]'), '')
        .replaceAll('ou', 'u')
        .replaceAll('oo', 'u')
        .replaceAll('ee', 'i')
        .replaceAll(RegExp('[ey]'), 'i')
        .replaceAll('ai', 'i')
        .replaceAll('o', 'u')
        .replaceAllMapped(RegExp(r'(.)\1+'), (m) => m[1]!);
  }

  static Reciter? find(String? name) => values.asNameMap()[name];

  static Reciter fromName(String? name) => find(name) ?? alafasy;
}
