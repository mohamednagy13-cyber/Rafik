import 'package:flutter/material.dart';

import '../l10n/app_lang.dart';
import '../models/quran.dart';
import '../screens/checklist_sheet.dart';
import '../screens/doors_sheet.dart';
import '../screens/emergency_sheet.dart';
import '../screens/guidance_screen.dart';
import '../screens/greeting_card_screen.dart';
import '../screens/hadith_screens.dart';
import '../screens/hifz_screen.dart';
import '../screens/hijri_calendar_screen.dart';
import '../screens/lost_card_screen.dart';
import '../screens/names_screen.dart';
import '../screens/places_sheet.dart';
import '../screens/prayer_tracker_screen.dart';
import '../screens/ramadan_screen.dart';
import '../screens/reciters_screen.dart';
import '../screens/tasbih_screen.dart';
import '../screens/way_back_sheet.dart';
import '../screens/worship_screen.dart';
import '../state/app_controller.dart';
import '../theme/rafik_icons.dart';
import '../widgets/pilgrim_sheet.dart';

/// A tab, screen or sheet that the search can open.
class AppPlace {
  final IconData icon;
  final String Function(AppLocalizations l10n) title;

  /// Other words people type for it, in English and Arabic. Never shown.
  final String words;
  final void Function(BuildContext context, AppController controller) open;

  const AppPlace(this.icon, this.title, this.words, this.open);
}

/// Everything there is to open, the most wanted first. A new screen is found
/// by the search once it has a line here.
List<AppPlace> appPlaces(AppController controller, AppLang lang) => [
  AppPlace(
    RafikIcons.prayerRug,
    (l) => l.prayerQiblaTitle,
    'compass direction kaaba azan adhan salah salat fajr dhuhr asr maghrib '
    'isha بوصلة اتجاه الكعبة أذان اذان الصلاة مواقيت الفجر الظهر العصر '
    'المغرب العشاء',
    _link('qibla'),
  ),
  AppPlace(
    RafikIcons.menuBook,
    (l) => l.quran,
    'koran mushaf recite khatma المصحف قرآن ختمة تلاوة',
    _link('quran'),
  ),
  AppPlace(
    RafikIcons.autoStories,
    (l) => l.hifzTitle,
    'hifz hifdh memorise memorize learn by heart review حفظ تحفيظ مراجعة '
    'ورد الحفظ',
    (context, c) => _withQuran(
      context,
      (quran) => HifzScreen(controller: c, quran: quran),
    ),
  ),
  AppPlace(
    RafikIcons.headphones,
    (l) => l.reciters,
    'qari audio listen recitation download mujawwad alafasy sudais husary '
    'minshawi القارئ قراء تلاوة استماع تحميل مجود العفاسي السديس الحصري '
    'المنشاوي',
    (context, c) => _withQuran(
      context,
      (quran) => RecitersScreen.standalone(controller: c, quran: quran),
    ),
  ),
  AppPlace(
    RafikIcons.dua,
    (l) => l.duas,
    'dua adhkar azkar dhikr supplication دعاء أذكار ذكر أدعية',
    _link('duas'),
  ),
  AppPlace(
    RafikIcons.kaaba,
    (l) => l.umrahHajjTitle,
    'guide pilgrimage rites hajj umrah دليل مناسك الحج العمرة',
    _link('guide'),
  ),
  AppPlace(
    RafikIcons.directionsWalk,
    (l) => l.counter,
    'tawaf sai laps rounds jamarat stones طواف سعي أشواط جمرات عداد',
    _link('counter'),
  ),
  AppPlace(
    RafikIcons.counter,
    (l) => l.tasbihTitle,
    'tasbeeh sebha beads misbaha subhanallah counter سبحة تسبيح مسبحة عداد',
    (context, c) => _push(context, TasbihScreen(counter: c.tasbih)),
  ),
  AppPlace(
    RafikIcons.palm,
    (l) => l.worshipTitle,
    'streak days in a row palm tree good deeds habit أيام متتالية نخلة '
    'أعمال اليوم عبادة',
    (context, c) => _push(context, WorshipScreen(controller: c)),
  ),
  AppPlace(
    RafikIcons.checklist,
    (l) => l.ramadanPrepare,
    'ramadan plan taraweeh laylat al qadr goals رمضان خطة استعداد تراويح '
    'ليلة القدر',
    (context, c) => _push(context, RamadanScreen(controller: c, plan: true)),
  ),
  AppPlace(
    RafikIcons.lantern,
    (l) => l.ramadanTimetable,
    'ramadan imsak iftar suhoor fasting رمضان إمساك إفطار سحور صيام إمساكية',
    (context, c) => _push(context, RamadanScreen(controller: c)),
  ),
  AppPlace(
    RafikIcons.calendarMonth,
    (l) => l.hijriCalendar,
    'islamic date month ashura arafah eid fasting days التقويم الهجري تاريخ '
    'عاشوراء عرفة عيد',
    (context, c) => _push(context, HijriCalendarScreen(controller: c)),
  ),
  AppPlace(
    RafikIcons.prayerRug,
    (l) => l.trackerTitle,
    'prayer tracker missed qada متابعة الصلوات قضاء فوائت',
    (context, c) => _push(context, PrayerTrackerScreen(controller: c)),
  ),
  AppPlace(
    RafikIcons.hadith,
    (l) => l.hadithTitle,
    'hadeeth bukhari muslim sunnah حديث أحاديث البخاري مسلم السنة',
    (context, c) => _push(context, HadithLibraryScreen(controller: c)),
  ),
  if (controller.divineNames.visible(lang).isNotEmpty)
    AppPlace(
      RafikIcons.autoAwesome,
      (l) => l.namesTitle,
      'asma ul husna 99 names of allah أسماء الله الحسنى',
      (context, c) => _push(context, NamesScreen(controller: c)),
    ),
  if (controller.guidance.visible(lang).isNotEmpty)
    AppPlace(
      RafikIcons.rule,
      (l) => l.guidanceTitle,
      'ihram miqat mistakes rulings fatwa أحكام الإحرام الميقات أخطاء',
      (context, c) => _push(context, GuidanceScreen(controller: c)),
    ),
  AppPlace(
    RafikIcons.helpCircle,
    (l) => l.lostCard,
    'lost card hotel group phone ضائع تائه بطاقة الفندق',
    (context, _) => _push(context, const LostCardScreen()),
  ),
  AppPlace(
    RafikIcons.wayBack,
    (l) => l.toolWayBack,
    'saved place hotel return bus العودة المكان المحفوظ الفندق',
    _sheet(const WayBackSheet()),
  ),
  AppPlace(
    RafikIcons.emergency,
    (l) => l.toolEmergency,
    'ambulance police hospital call number 911 997 إسعاف شرطة مستشفى رقم',
    _sheet(const EmergencySheet()),
  ),
  AppPlace(
    RafikIcons.door,
    (l) => l.findDoor,
    'gate haram masjid nabawi rawdah باب الحرم المسجد النبوي الروضة أبواب',
    _sheet(const DoorsSheet()),
  ),
  AppPlace(
    RafikIcons.explore,
    (l) => l.placesToVisit,
    'ziyarah quba uhud hira museum زيارة قباء أحد حراء مزارات',
    _sheet(const PlacesSheet()),
  ),
  AppPlace(
    RafikIcons.checklist,
    (l) => l.toolChecklist,
    'packing bag documents قائمة تجهيز حقيبة',
    _sheet(const ChecklistSheet()),
  ),
  AppPlace(
    RafikIcons.greetingCard,
    (l) => l.greetingCards,
    'eid mubarak wish share image message تهنئة عيد مبارك بطاقة صورة',
    (context, c) => _push(context, GreetingCardScreen.forToday(c)),
  ),
  AppPlace(
    RafikIcons.volunteerActivism,
    (l) => l.wasiyya,
    'people asked pray for me requests وصية أمانة الدعاء',
    _link('wasiyya'),
  ),
  AppPlace(
    RafikIcons.settings,
    (l) => l.settingsTheme,
    'language font size night dark muadhin alerts backup اللغة الخط الوضع '
    'الليلي المؤذن التنبيهات نسخة احتياطية',
    _link('settings'),
  ),
];

void Function(BuildContext, AppController) _link(String link) =>
    (_, controller) => controller.onNavigateToTab?.call(link);

void Function(BuildContext, AppController) _sheet(Widget sheet) =>
    (context, _) => showPilgrimSheet(context, sheet);

void _push(BuildContext context, Widget screen) => Navigator.of(
  context,
).push(MaterialPageRoute<void>(builder: (_) => screen));

Future<void> _withQuran(
  BuildContext context,
  Widget Function(Quran quran) screen,
) async {
  final quran = await Quran.load();
  if (context.mounted) _push(context, screen(quran));
}
