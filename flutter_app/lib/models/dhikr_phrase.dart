import '../l10n/app_lang.dart';

/// A short remembrance for the free tasbih. The app states no source, virtue or
/// required number for these.
class DhikrPhrase {
  final String id;
  final String arabic;
  final String transliteration;
  final String en;
  final String ur;
  final String idTrans;

  const DhikrPhrase({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.en,
    required this.ur,
    required this.idTrans,
  });

  /// The meaning, or an empty string in Arabic.
  String meaning(AppLang lang) =>
      lang.pick(ar: '', en: en, ur: ur, id: idTrans);

  static DhikrPhrase fromId(String? id) => kDhikrPhrases.firstWhere(
    (p) => p.id == id,
    orElse: () => kDhikrPhrases.first,
  );
}

const List<DhikrPhrase> kDhikrPhrases = [
  DhikrPhrase(
    id: 'subhanallah',
    arabic: 'سُبْحَانَ اللَّهِ',
    transliteration: 'Subhan Allah',
    en: 'Glory be to Allah',
    ur: 'اللہ پاک ہے',
    idTrans: 'Mahasuci Allah',
  ),
  DhikrPhrase(
    id: 'alhamdulillah',
    arabic: 'الْحَمْدُ لِلَّهِ',
    transliteration: 'Alhamdulillah',
    en: 'All praise is for Allah',
    ur: 'تمام تعریفیں اللہ کے لیے ہیں',
    idTrans: 'Segala puji bagi Allah',
  ),
  DhikrPhrase(
    id: 'allahuakbar',
    arabic: 'اللَّهُ أَكْبَرُ',
    transliteration: 'Allahu Akbar',
    en: 'Allah is the Greatest',
    ur: 'اللہ سب سے بڑا ہے',
    idTrans: 'Allah Mahabesar',
  ),
  DhikrPhrase(
    id: 'tahlil',
    arabic: 'لَا إِلَهَ إِلَّا اللَّهُ',
    transliteration: 'La ilaha illa Allah',
    en: 'There is no god but Allah',
    ur: 'اللہ کے سوا کوئی معبود نہیں',
    idTrans: 'Tiada tuhan selain Allah',
  ),
  DhikrPhrase(
    id: 'istighfar',
    arabic: 'أَسْتَغْفِرُ اللَّهَ',
    transliteration: 'Astaghfirullah',
    en: 'I seek forgiveness from Allah',
    ur: 'میں اللہ سے بخشش مانگتا ہوں',
    idTrans: 'Aku memohon ampun kepada Allah',
  ),
  DhikrPhrase(
    id: 'salawat',
    arabic: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
    transliteration: "Allahumma salli 'ala Muhammad",
    en: 'O Allah, send blessings upon Muhammad',
    ur: 'اے اللہ! محمد ﷺ پر رحمت نازل فرما',
    idTrans: 'Ya Allah, limpahkan selawat kepada Muhammad',
  ),
];
