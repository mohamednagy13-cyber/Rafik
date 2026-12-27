import '../l10n/app_lang.dart';

/// A recitation of the whole Quran in one file per ayah, from EveryAyah.com.
///
/// Before adding one, check that its recordings may be used. The King Fahd
/// Complex offers its recordings (all here but Alafasy) free for use in apps.
enum Reciter {
  alafasy('Alafasy_128kbps', 'مشاري العفاسي', 'Mishary Alafasy', 128),
  hudhaify('Hudhaify_64kbps', 'علي الحذيفي', 'Ali Al-Hudhaify', 64),
  ayyoub('Muhammad_Ayyoub_64kbps', 'محمد أيوب', 'Muhammad Ayyub', 64),
  basfar('Abdullah_Basfar_64kbps', 'عبد الله بصفر', 'Abdullah Basfar', 64),
  akhdar('Ibrahim_Akhdar_32kbps', 'إبراهيم الأخضر', 'Ibrahim Al-Akhdar', 32);

  const Reciter(this.source, this.nameArabic, this.nameLatin, this.kbps);

  /// The folder on EveryAyah.com.
  final String source;
  final String nameArabic;
  final String nameLatin;
  final int kbps;

  String label(AppLang lang) => lang.isRtl ? nameArabic : nameLatin;

  String url(int sura, int aya) => 'https://everyayah.com/data/$source/'
      '${'$sura'.padLeft(3, '0')}${'$aya'.padLeft(3, '0')}.mp3';

  /// Folder on the phone. Alafasy's files were there before the others, beside
  /// the audio of the duas, and stay there so nobody downloads them again.
  String get folder => this == alafasy ? '' : '$name/';

  String key(int sura, int aya) => '$folder${sura}_$aya';

  static Reciter fromName(String? name) =>
      values.asNameMap()[name] ?? alafasy;
}
