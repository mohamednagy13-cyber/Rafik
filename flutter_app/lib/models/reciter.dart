import '../l10n/app_lang.dart';

/// A recitation of the whole Quran in one file per ayah, from EveryAyah.com.
///
/// Permission: the King Fahd Complex offered its recordings of Al-Hudhaify,
/// Ayyub, Basfar and Al-Akhdar free for use in apps. No written permission was
/// found for the others; the owner chose on 27 December 2026 to include them.
/// To take one out, delete its line: a reader who chose it gets Alafasy.
enum Reciter {
  alafasy('Alafasy_128kbps', 'مشاري العفاسي', 'Mishary Alafasy', 1.7),
  husary('Husary_64kbps', 'محمود خليل الحصري', 'Mahmoud Al-Husary', 1.2),
  minshawi(
    'Minshawy_Murattal_128kbps',
    'محمد صديق المنشاوي',
    'Mohamed Al-Minshawi',
    1.7,
  ),
  abdulBasit(
    'Abdul_Basit_Murattal_64kbps',
    'عبد الباسط عبد الصمد',
    'Abdul Basit Abdul Samad',
    0.9,
  ),
  sudais(
    'Abdurrahmaan_As-Sudais_64kbps',
    'عبد الرحمن السديس',
    'Abdurrahman As-Sudais',
    0.6,
  ),
  maher('Maher_AlMuaiqly_64kbps', 'ماهر المعيقلي', 'Maher Al-Muaiqly', 0.6),
  hudhaify('Hudhaify_64kbps', 'علي الحذيفي', 'Ali Al-Hudhaify', 0.9),
  ayyoub('Muhammad_Ayyoub_64kbps', 'محمد أيوب', 'Muhammad Ayyub', 0.9),
  basfar('Abdullah_Basfar_64kbps', 'عبد الله بصفر', 'Abdullah Basfar', 0.9),
  akhdar('Ibrahim_Akhdar_32kbps', 'إبراهيم الأخضر', 'Ibrahim Al-Akhdar', 0.5);

  const Reciter(this.source, this.nameArabic, this.nameLatin, this.gigabytes);

  /// The folder on EveryAyah.com.
  final String source;
  final String nameArabic;
  final String nameLatin;

  /// Size of the whole Quran, as listed on EveryAyah.com.
  final double gigabytes;

  String label(AppLang lang) => lang.isRtl ? nameArabic : nameLatin;

  String url(int sura, int aya) =>
      'https://everyayah.com/data/$source/'
      '${'$sura'.padLeft(3, '0')}${'$aya'.padLeft(3, '0')}.mp3';

  /// Folder on the phone. Alafasy's files were there before the others, beside
  /// the audio of the duas, and stay there so nobody downloads them again.
  String get folder => this == alafasy ? '' : '$name/';

  String key(int sura, int aya) => '$folder${sura}_$aya';

  static Reciter fromName(String? name) => values.asNameMap()[name] ?? alafasy;
}
