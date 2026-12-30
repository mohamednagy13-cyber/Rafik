import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('en'),
    Locale('fr'),
    Locale('hi'),
    Locale('id'),
    Locale('ms'),
    Locale('tr'),
    Locale('ur'),
  ];

  /// No description provided for @small.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get small;

  /// No description provided for @middle.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get middle;

  /// No description provided for @aqabah.
  ///
  /// In en, this message translates to:
  /// **'Aqabah'**
  String get aqabah;

  /// No description provided for @confirmReset.
  ///
  /// In en, this message translates to:
  /// **'Confirm Reset'**
  String get confirmReset;

  /// No description provided for @resetTheCurrentCounterOf.
  ///
  /// In en, this message translates to:
  /// **'Reset the current counter ({activeLapCount} of 7)?'**
  String resetTheCurrentCounterOf(Object activeLapCount);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @allahuAkbarPebbleOf7.
  ///
  /// In en, this message translates to:
  /// **'Allahu Akbar — Pebble {before} of 7'**
  String allahuAkbarPebbleOf7(Object before);

  /// No description provided for @countedLapOf7.
  ///
  /// In en, this message translates to:
  /// **'Counted Lap {before} of 7'**
  String countedLapOf7(Object before);

  /// No description provided for @gpsLapTitle.
  ///
  /// In en, this message translates to:
  /// **'Count laps with GPS'**
  String get gpsLapTitle;

  /// No description provided for @gpsLapOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional. Tapping always works.'**
  String get gpsLapOptional;

  /// No description provided for @gpsLapHowTawaf.
  ///
  /// In en, this message translates to:
  /// **'Turn it on when you are in line with the Black Stone. The phone vibrates each time it counts a lap.'**
  String get gpsLapHowTawaf;

  /// No description provided for @gpsLapHowSai.
  ///
  /// In en, this message translates to:
  /// **'Turn it on at Safa, or at the end where your next lap begins. The phone vibrates each time it counts a lap.'**
  String get gpsLapHowSai;

  /// No description provided for @gpsLapLimit.
  ///
  /// In en, this message translates to:
  /// **'GPS can be tens of metres off inside the Haram and may miss a lap or get one wrong. Keep your own count too.'**
  String get gpsLapLimit;

  /// No description provided for @gpsLapSeventh.
  ///
  /// In en, this message translates to:
  /// **'You confirm the seventh lap yourself.'**
  String get gpsLapSeventh;

  /// No description provided for @gpsLapScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Keep the app open and the screen on. Your location stays on this phone.'**
  String get gpsLapScreenOn;

  /// No description provided for @gpsLapTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on GPS counting'**
  String get gpsLapTurnOn;

  /// No description provided for @gpsLapNoSignal.
  ///
  /// In en, this message translates to:
  /// **'Looking for a good GPS signal. Tap each lap for now.'**
  String get gpsLapNoSignal;

  /// No description provided for @gpsLapAwayTawaf.
  ///
  /// In en, this message translates to:
  /// **'You are too far from the Kaaba for GPS counting.'**
  String get gpsLapAwayTawaf;

  /// No description provided for @gpsLapAwaySai.
  ///
  /// In en, this message translates to:
  /// **'You are too far from Safa and Marwah for GPS counting.'**
  String get gpsLapAwaySai;

  /// No description provided for @gpsLapWaitTawaf.
  ///
  /// In en, this message translates to:
  /// **'GPS counting begins in line with the Black Stone.'**
  String get gpsLapWaitTawaf;

  /// No description provided for @gpsLapWaitSafa.
  ///
  /// In en, this message translates to:
  /// **'GPS counting begins at Safa.'**
  String get gpsLapWaitSafa;

  /// No description provided for @gpsLapWaitMarwah.
  ///
  /// In en, this message translates to:
  /// **'GPS counting begins at Marwah.'**
  String get gpsLapWaitMarwah;

  /// No description provided for @gpsLapFollowing.
  ///
  /// In en, this message translates to:
  /// **'GPS is following lap {lap}.'**
  String gpsLapFollowing(int lap);

  /// No description provided for @gpsLapCounted.
  ///
  /// In en, this message translates to:
  /// **'GPS counted lap {lap}. If that is wrong, undo it.'**
  String gpsLapCounted(int lap);

  /// No description provided for @gpsLapUnsure.
  ///
  /// In en, this message translates to:
  /// **'GPS is not sure about this lap. Tap when you finish it.'**
  String get gpsLapUnsure;

  /// No description provided for @gpsLapConfirmLast.
  ///
  /// In en, this message translates to:
  /// **'Lap 7 looks finished. Tap once you have completed it.'**
  String get gpsLapConfirmLast;

  /// No description provided for @gpsLapLocationOff.
  ///
  /// In en, this message translates to:
  /// **'Location is off. Turn it on, or keep tapping.'**
  String get gpsLapLocationOff;

  /// No description provided for @gpsLapDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is not allowed for this app. Keep tapping.'**
  String get gpsLapDenied;

  /// No description provided for @gpsLapUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GPS cannot be read right now. Keep tapping.'**
  String get gpsLapUnavailable;

  /// No description provided for @gpsLapAlready.
  ///
  /// In en, this message translates to:
  /// **'GPS has just counted lap {lap}.'**
  String gpsLapAlready(int lap);

  /// No description provided for @gpsLapCountAnyway.
  ///
  /// In en, this message translates to:
  /// **'Count another'**
  String get gpsLapCountAnyway;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @tawaf.
  ///
  /// In en, this message translates to:
  /// **'Tawaf'**
  String get tawaf;

  /// No description provided for @saI.
  ///
  /// In en, this message translates to:
  /// **'Sa\'i'**
  String get saI;

  /// No description provided for @jamarat.
  ///
  /// In en, this message translates to:
  /// **'Jamarat'**
  String get jamarat;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed ✓'**
  String get completed;

  /// No description provided for @allahuAkbarTap.
  ///
  /// In en, this message translates to:
  /// **'Allahu Akbar · Tap'**
  String get allahuAkbarTap;

  /// No description provided for @tapAfterEachLap.
  ///
  /// In en, this message translates to:
  /// **'Tap after each lap'**
  String get tapAfterEachLap;

  /// No description provided for @undo2.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo2;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favorites;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @nightMode.
  ///
  /// In en, this message translates to:
  /// **'Night Mode'**
  String get nightMode;

  /// No description provided for @duas.
  ///
  /// In en, this message translates to:
  /// **'Duas'**
  String get duas;

  /// No description provided for @umrah.
  ///
  /// In en, this message translates to:
  /// **'Umrah'**
  String get umrah;

  /// No description provided for @counter.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get counter;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved ({favoritesCount})'**
  String saved(Object favoritesCount);

  /// No description provided for @wasiyya.
  ///
  /// In en, this message translates to:
  /// **'Wasiyya'**
  String get wasiyya;

  /// No description provided for @prayerTimesQiblaUpdatedOffline.
  ///
  /// In en, this message translates to:
  /// **'Prayer times & Qibla updated offline from your GPS ✓'**
  String get prayerTimesQiblaUpdatedOffline;

  /// No description provided for @locationServiceGpsIsOff.
  ///
  /// In en, this message translates to:
  /// **'Location service (GPS) is off. Enable it or choose a city from the list.'**
  String get locationServiceGpsIsOff;

  /// No description provided for @locationPermissionDeclinedYouCan.
  ///
  /// In en, this message translates to:
  /// **'Location permission declined. You can pick any city manually.'**
  String get locationPermissionDeclinedYouCan;

  /// No description provided for @locationPermissionIsBlockedIn.
  ///
  /// In en, this message translates to:
  /// **'Location permission is blocked in device settings. Choose a city or enable it in settings.'**
  String get locationPermissionIsBlockedIn;

  /// No description provided for @gpsTimedOutIndoorsTry.
  ///
  /// In en, this message translates to:
  /// **'GPS timed out indoors. Try near a window or pick your city from the list.'**
  String get gpsTimedOutIndoorsTry;

  /// No description provided for @couldNotReadGpsRight.
  ///
  /// In en, this message translates to:
  /// **'Could not read GPS right now. Ensure location is enabled or pick a city.'**
  String get couldNotReadGpsRight;

  /// No description provided for @n100Offline.
  ///
  /// In en, this message translates to:
  /// **'100% Offline'**
  String get n100Offline;

  /// No description provided for @locating.
  ///
  /// In en, this message translates to:
  /// **'Locating...'**
  String get locating;

  /// No description provided for @useMyGps.
  ///
  /// In en, this message translates to:
  /// **'Use My GPS'**
  String get useMyGps;

  /// No description provided for @cityMethod.
  ///
  /// In en, this message translates to:
  /// **'City & Method'**
  String get cityMethod;

  /// No description provided for @privacyFirstCoordinatesStayStrictly.
  ///
  /// In en, this message translates to:
  /// **'Privacy-first: coordinates stay strictly on your device — never transmitted to any server.'**
  String get privacyFirstCoordinatesStayStrictly;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next prayer'**
  String get nextPrayer;

  /// No description provided for @inLabel.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get inLabel;

  /// No description provided for @qiblaCompass.
  ///
  /// In en, this message translates to:
  /// **'Qibla Compass'**
  String get qiblaCompass;

  /// No description provided for @nearTheKaaba.
  ///
  /// In en, this message translates to:
  /// **'Near the Kaaba'**
  String get nearTheKaaba;

  /// No description provided for @youAreInMakkahMay.
  ///
  /// In en, this message translates to:
  /// **'You are in Makkah — may Allah accept your Umrah'**
  String get youAreInMakkahMay;

  /// No description provided for @alignedWithTheQibla.
  ///
  /// In en, this message translates to:
  /// **'Aligned with the Qibla ✓'**
  String get alignedWithTheQibla;

  /// No description provided for @turnRight.
  ///
  /// In en, this message translates to:
  /// **'Turn right {deltaToQibla}°'**
  String turnRight(Object deltaToQibla);

  /// No description provided for @turnLeft.
  ///
  /// In en, this message translates to:
  /// **'Turn left {deltaToQibla}°'**
  String turnLeft(Object deltaToQibla);

  /// No description provided for @distanceToKaabaKmMove.
  ///
  /// In en, this message translates to:
  /// **'Distance to Kaaba: {distanceToKaabaKm} km · Move phone in ∞ to calibrate'**
  String distanceToKaabaKmMove(Object distanceToKaabaKm);

  /// No description provided for @orientNorth.
  ///
  /// In en, this message translates to:
  /// **'Orient North:'**
  String get orientNorth;

  /// No description provided for @liveCompassRotatesAutomaticallyOn.
  ///
  /// In en, this message translates to:
  /// **'Live compass rotates automatically on phones with a magnetometer.'**
  String get liveCompassRotatesAutomaticallyOn;

  /// No description provided for @todaySPrayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Prayer Times'**
  String get todaySPrayerTimes;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @midnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get midnight;

  /// No description provided for @last3rdTahajjud.
  ///
  /// In en, this message translates to:
  /// **'Last 3rd (Tahajjud)'**
  String get last3rdTahajjud;

  /// No description provided for @openMorningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Open Morning Adhkar'**
  String get openMorningAdhkar;

  /// No description provided for @openEveningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Open Evening Adhkar'**
  String get openEveningAdhkar;

  /// No description provided for @authenticPropheticRemembranceForThis.
  ///
  /// In en, this message translates to:
  /// **'Authentic Prophetic remembrance for this time of day'**
  String get authenticPropheticRemembranceForThis;

  /// No description provided for @cityPrayerCalculation.
  ///
  /// In en, this message translates to:
  /// **'City & Prayer Calculation'**
  String get cityPrayerCalculation;

  /// No description provided for @calculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation Method'**
  String get calculationMethod;

  /// No description provided for @asrJuristic.
  ///
  /// In en, this message translates to:
  /// **'Asr Juristic:'**
  String get asrJuristic;

  /// No description provided for @searchCityMakkahCairoJakarta.
  ///
  /// In en, this message translates to:
  /// **'Search city (Makkah, Cairo, Jakarta...)'**
  String get searchCityMakkahCairoJakarta;

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {stepNumber} of {totalSteps}'**
  String stepOf(Object stepNumber, Object totalSteps);

  /// No description provided for @counter7.
  ///
  /// In en, this message translates to:
  /// **'Counter (7)'**
  String get counter7;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done ✓'**
  String get done;

  /// No description provided for @mark.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get mark;

  /// No description provided for @dua.
  ///
  /// In en, this message translates to:
  /// **'Dua {i}'**
  String dua(Object i);

  /// No description provided for @stopAudio.
  ///
  /// In en, this message translates to:
  /// **'Stop Audio'**
  String get stopAudio;

  /// No description provided for @listenToDua.
  ///
  /// In en, this message translates to:
  /// **'Listen to Dua'**
  String get listenToDua;

  /// No description provided for @jamarat2.
  ///
  /// In en, this message translates to:
  /// **'Jamarat'**
  String get jamarat2;

  /// No description provided for @counter2.
  ///
  /// In en, this message translates to:
  /// **'Counter'**
  String get counter2;

  /// No description provided for @addPrayerRequest.
  ///
  /// In en, this message translates to:
  /// **'Add Prayer Request'**
  String get addPrayerRequest;

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Person Name'**
  String get personName;

  /// No description provided for @prayerRequest.
  ///
  /// In en, this message translates to:
  /// **'Prayer Request'**
  String get prayerRequest;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @goodnessInThisWorldHereafter.
  ///
  /// In en, this message translates to:
  /// **'Goodness in this world & Hereafter'**
  String get goodnessInThisWorldHereafter;

  /// No description provided for @personalDuaListWasiyya.
  ///
  /// In en, this message translates to:
  /// **'Personal Dua List (Wasiyya)'**
  String get personalDuaListWasiyya;

  /// No description provided for @saveNamesRequestsToPray.
  ///
  /// In en, this message translates to:
  /// **'Save names & requests to pray for at the Kaaba — 100% offline'**
  String get saveNamesRequestsToPray;

  /// No description provided for @addPrayerRequest2.
  ///
  /// In en, this message translates to:
  /// **'Add Prayer Request'**
  String get addPrayerRequest2;

  /// No description provided for @uncheckAll.
  ///
  /// In en, this message translates to:
  /// **'Uncheck all'**
  String get uncheckAll;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All ({all})'**
  String all(Object all);

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending ({pendingCount})'**
  String pending(Object pendingCount);

  /// No description provided for @prayed.
  ///
  /// In en, this message translates to:
  /// **'Prayed ({doneCount})'**
  String prayed(Object doneCount);

  /// No description provided for @addYourParentsFamilyAnd.
  ///
  /// In en, this message translates to:
  /// **'Add your parents, family, and loved ones so you never forget to pray for them at the Kaaba.'**
  String get addYourParentsFamilyAnd;

  /// No description provided for @noItemsInThisFilter.
  ///
  /// In en, this message translates to:
  /// **'No items in this filter'**
  String get noItemsInThisFilter;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @index.
  ///
  /// In en, this message translates to:
  /// **'{sectionTitle} Index ({list})'**
  String index(Object sectionTitle, Object list);

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @saved2.
  ///
  /// In en, this message translates to:
  /// **'★ Saved'**
  String get saved2;

  /// No description provided for @save2.
  ///
  /// In en, this message translates to:
  /// **'★ Save'**
  String get save2;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @positionOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{index} of {total}'**
  String positionOfTotal(Object index, Object total);

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop ({currentRep}/{totalReps})'**
  String stop(Object currentRep, Object totalReps);

  /// No description provided for @stop2.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop2;

  /// No description provided for @nextDua.
  ///
  /// In en, this message translates to:
  /// **'Next Dua'**
  String get nextDua;

  /// No description provided for @confirmLapReset.
  ///
  /// In en, this message translates to:
  /// **'Confirm Lap Reset'**
  String get confirmLapReset;

  /// No description provided for @resetCounterCurrentlyOf7.
  ///
  /// In en, this message translates to:
  /// **'Reset {modeName} counter (currently {count} of 7)?'**
  String resetCounterCurrentlyOf7(Object modeName, Object count);

  /// No description provided for @lap.
  ///
  /// In en, this message translates to:
  /// **'+ Lap'**
  String get lap;

  /// No description provided for @duaTranslationTransliteration.
  ///
  /// In en, this message translates to:
  /// **'Dua Translation & Transliteration'**
  String get duaTranslationTransliteration;

  /// No description provided for @translit.
  ///
  /// In en, this message translates to:
  /// **'Translit'**
  String get translit;

  /// No description provided for @quranTranslationSource.
  ///
  /// In en, this message translates to:
  /// **'Quran translation: {source}'**
  String quranTranslationSource(String source);

  /// No description provided for @autoSystem.
  ///
  /// In en, this message translates to:
  /// **'Auto System'**
  String get autoSystem;

  /// No description provided for @adhkarRemindersAndroidWidget.
  ///
  /// In en, this message translates to:
  /// **'Adhkar Reminders & Widget'**
  String get adhkarRemindersAndroidWidget;

  /// No description provided for @n100OfflineOnDeviceReminders.
  ///
  /// In en, this message translates to:
  /// **'100% offline on-device reminders. To add the widget: long-press your Home Screen → Widgets → Rafik.'**
  String get n100OfflineOnDeviceReminders;

  /// No description provided for @scheduledOfflineRemindersTheHome.
  ///
  /// In en, this message translates to:
  /// **'Scheduled offline reminders & the Home-Screen Widget are active on the installed Android app.'**
  String get scheduledOfflineRemindersTheHome;

  /// No description provided for @morningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Morning Adhkar'**
  String get morningAdhkar;

  /// No description provided for @eveningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Evening Adhkar'**
  String get eveningAdhkar;

  /// No description provided for @fridayAlKahfSalawat10.
  ///
  /// In en, this message translates to:
  /// **'Friday (Al-Kahf & Salawat · 10 AM)'**
  String get fridayAlKahfSalawat10;

  /// No description provided for @homeScreenWidgetUpdatedWith.
  ///
  /// In en, this message translates to:
  /// **'Home-screen widget updated with current Dua ✓'**
  String get homeScreenWidgetUpdatedWith;

  /// No description provided for @addTheWidgetFromYour.
  ///
  /// In en, this message translates to:
  /// **'Add the widget from your Android Home Screen first'**
  String get addTheWidgetFromYour;

  /// No description provided for @syncWidget.
  ///
  /// In en, this message translates to:
  /// **'Sync Widget'**
  String get syncWidget;

  /// No description provided for @testReminderNotificationSent.
  ///
  /// In en, this message translates to:
  /// **'Test reminder notification sent ✓'**
  String get testReminderNotificationSent;

  /// No description provided for @testAlert.
  ///
  /// In en, this message translates to:
  /// **'Test Alert'**
  String get testAlert;

  /// No description provided for @couldNotSaveImage.
  ///
  /// In en, this message translates to:
  /// **'Could not save image'**
  String get couldNotSaveImage;

  /// No description provided for @formattedDuaCopiedForSharing.
  ///
  /// In en, this message translates to:
  /// **'Formatted Dua copied for sharing'**
  String get formattedDuaCopiedForSharing;

  /// No description provided for @shareDuaCard.
  ///
  /// In en, this message translates to:
  /// **'Share Dua Card'**
  String get shareDuaCard;

  /// No description provided for @saveImagePng.
  ///
  /// In en, this message translates to:
  /// **'Save Image PNG'**
  String get saveImagePng;

  /// No description provided for @copyText.
  ///
  /// In en, this message translates to:
  /// **'Copy Text'**
  String get copyText;

  /// No description provided for @noMatchingDuasFound.
  ///
  /// In en, this message translates to:
  /// **'No matching Duas found'**
  String get noMatchingDuasFound;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'Search Results'**
  String get searchResults;

  /// No description provided for @tryAnotherArabicKeywordSuch.
  ///
  /// In en, this message translates to:
  /// **'Try another Arabic keyword such as forgiveness, rizq, or healing.'**
  String get tryAnotherArabicKeywordSuch;

  /// No description provided for @clearTheSearchBoxTo.
  ///
  /// In en, this message translates to:
  /// **'Clear the search box to return to your cards.'**
  String get clearTheSearchBoxTo;

  /// No description provided for @noFavoritesYet.
  ///
  /// In en, this message translates to:
  /// **'No Favorites Yet'**
  String get noFavoritesYet;

  /// No description provided for @tapTheStarButtonOn.
  ///
  /// In en, this message translates to:
  /// **'Tap the star button on any Dua card to save it here for quick access.'**
  String get tapTheStarButtonOn;

  /// No description provided for @tapTheFavoritesButtonAgain.
  ///
  /// In en, this message translates to:
  /// **'Tap the Favorites button again to return.'**
  String get tapTheFavoritesButtonAgain;

  /// No description provided for @opened.
  ///
  /// In en, this message translates to:
  /// **'Opened {effectiveAdhkarMode}'**
  String opened(Object effectiveAdhkarMode);

  /// No description provided for @showingFavorites.
  ///
  /// In en, this message translates to:
  /// **'Showing Favorites ({favoriteKeys})'**
  String showingFavorites(Object favoriteKeys);

  /// No description provided for @silentReadingRepeatS.
  ///
  /// In en, this message translates to:
  /// **'Silent reading — repeat ({repNum} / {totalReps}) • {remainingSec}s'**
  String silentReadingRepeatS(
    Object repNum,
    Object totalReps,
    Object remainingSec,
  );

  /// No description provided for @silentAutoAdvanceNextIn.
  ///
  /// In en, this message translates to:
  /// **'Silent auto-advance — next in {remainingSec}s'**
  String silentAutoAdvanceNextIn(Object remainingSec);

  /// No description provided for @finishedMovingToNextCard.
  ///
  /// In en, this message translates to:
  /// **'Finished — moving to next card in {remainingSec}s'**
  String finishedMovingToNextCard(Object remainingSec);

  /// No description provided for @cachingQuranRecitationsOffline0.
  ///
  /// In en, this message translates to:
  /// **'Caching Quran recitations offline (0 / {items})...'**
  String cachingQuranRecitationsOffline0(Object items);

  /// No description provided for @savingOfflineAudio.
  ///
  /// In en, this message translates to:
  /// **'Saving offline audio: {completed} / {total} ({pct}%)'**
  String savingOfflineAudio(Object completed, Object total, Object pct);

  /// No description provided for @allQuranRecitationsCachedReady.
  ///
  /// In en, this message translates to:
  /// **'All Quran recitations cached! Ready for offline listening.'**
  String get allQuranRecitationsCachedReady;

  /// No description provided for @darkGold.
  ///
  /// In en, this message translates to:
  /// **'Black and gold (night)'**
  String get darkGold;

  /// No description provided for @haramEmerald.
  ///
  /// In en, this message translates to:
  /// **'Haram Emerald'**
  String get haramEmerald;

  /// No description provided for @pureDaylight.
  ///
  /// In en, this message translates to:
  /// **'Pure Daylight'**
  String get pureDaylight;

  /// No description provided for @warmParchment.
  ///
  /// In en, this message translates to:
  /// **'Black and gold (day)'**
  String get warmParchment;

  /// No description provided for @ummAlQuraMakkah.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura (Makkah)'**
  String get ummAlQuraMakkah;

  /// No description provided for @muslimWorldLeague.
  ///
  /// In en, this message translates to:
  /// **'Muslim World League'**
  String get muslimWorldLeague;

  /// No description provided for @egyptianGeneralAuthority.
  ///
  /// In en, this message translates to:
  /// **'Egyptian General Authority'**
  String get egyptianGeneralAuthority;

  /// No description provided for @univOfIslamicSciencesKarachi.
  ///
  /// In en, this message translates to:
  /// **'Univ. of Islamic Sciences, Karachi'**
  String get univOfIslamicSciencesKarachi;

  /// No description provided for @isnaNorthAmerica.
  ///
  /// In en, this message translates to:
  /// **'ISNA (North America)'**
  String get isnaNorthAmerica;

  /// No description provided for @kemenagIndonesia.
  ///
  /// In en, this message translates to:
  /// **'KEMENAG (Indonesia)'**
  String get kemenagIndonesia;

  /// No description provided for @diyanetTurkey.
  ///
  /// In en, this message translates to:
  /// **'Diyanet (Turkey)'**
  String get diyanetTurkey;

  /// No description provided for @ummAlQura.
  ///
  /// In en, this message translates to:
  /// **'Umm al-Qura'**
  String get ummAlQura;

  /// No description provided for @mwl.
  ///
  /// In en, this message translates to:
  /// **'MWL'**
  String get mwl;

  /// No description provided for @egypt.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get egypt;

  /// No description provided for @karachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi'**
  String get karachi;

  /// No description provided for @standardShafiIMalikiHanbali.
  ///
  /// In en, this message translates to:
  /// **'Standard (Shafi\'i / Maliki / Hanbali)'**
  String get standardShafiIMalikiHanbali;

  /// No description provided for @hanafi.
  ///
  /// In en, this message translates to:
  /// **'Hanafi'**
  String get hanafi;

  /// No description provided for @standard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get standard;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @zikrUmrahDuas.
  ///
  /// In en, this message translates to:
  /// **'Rafik: Daily, Umrah & Hajj'**
  String get zikrUmrahDuas;

  /// No description provided for @searchAllDuas.
  ///
  /// In en, this message translates to:
  /// **'Search all {count} Duas...'**
  String searchAllDuas(int count);

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Settings & Theme'**
  String get settingsTheme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @duaTypographySize.
  ///
  /// In en, this message translates to:
  /// **'Dua Typography Size'**
  String get duaTypographySize;

  /// No description provided for @offlineQuranAudio.
  ///
  /// In en, this message translates to:
  /// **'Offline Quran Audio'**
  String get offlineQuranAudio;

  /// No description provided for @cacheMisharyAlafasyQuranRecitations.
  ///
  /// In en, this message translates to:
  /// **'Cache Mishary Alafasy Quran recitations for 100% offline listening.'**
  String get cacheMisharyAlafasyQuranRecitations;

  /// No description provided for @saveAllQuranAudioOffline.
  ///
  /// In en, this message translates to:
  /// **'Save All Quran Audio Offline'**
  String get saveAllQuranAudioOffline;

  /// No description provided for @allQuranAudioSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'All Quran Audio Saved Offline'**
  String get allQuranAudioSavedOffline;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @readySwipeOrTapNext.
  ///
  /// In en, this message translates to:
  /// **'Ready — Swipe or tap Next for continuous recitation'**
  String get readySwipeOrTapNext;

  /// No description provided for @silentModeAutoAdvancesBy.
  ///
  /// In en, this message translates to:
  /// **'Silent mode — auto-advances by reading duration'**
  String get silentModeAutoAdvancesBy;

  /// No description provided for @autoAudioEnabled2.
  ///
  /// In en, this message translates to:
  /// **'Auto audio enabled'**
  String get autoAudioEnabled2;

  /// No description provided for @playbackStopped.
  ///
  /// In en, this message translates to:
  /// **'Playback stopped'**
  String get playbackStopped;

  /// No description provided for @recitingHolyQuranVerse.
  ///
  /// In en, this message translates to:
  /// **'Reciting Holy Quran verse...'**
  String get recitingHolyQuranVerse;

  /// No description provided for @recitingSupplication.
  ///
  /// In en, this message translates to:
  /// **'Reciting supplication...'**
  String get recitingSupplication;

  /// No description provided for @finishedRecitingTapNextTo.
  ///
  /// In en, this message translates to:
  /// **'Finished reciting — tap Next to continue'**
  String get finishedRecitingTapNextTo;

  /// No description provided for @morning4Am11Am.
  ///
  /// In en, this message translates to:
  /// **'Morning (4 AM – 11 AM)'**
  String get morning4Am11Am;

  /// No description provided for @evening4Pm11Pm.
  ///
  /// In en, this message translates to:
  /// **'Evening (4 PM – 11 PM)'**
  String get evening4Pm11Pm;

  /// No description provided for @umrahRites.
  ///
  /// In en, this message translates to:
  /// **'Umrah Rites'**
  String get umrahRites;

  /// No description provided for @holyQuran.
  ///
  /// In en, this message translates to:
  /// **'Holy Quran'**
  String get holyQuran;

  /// No description provided for @sunnahDuas.
  ///
  /// In en, this message translates to:
  /// **'Sunnah Duas'**
  String get sunnahDuas;

  /// No description provided for @spouseKids.
  ///
  /// In en, this message translates to:
  /// **'Spouse & Kids'**
  String get spouseKids;

  /// No description provided for @kinship.
  ///
  /// In en, this message translates to:
  /// **'Kinship'**
  String get kinship;

  /// No description provided for @friends.
  ///
  /// In en, this message translates to:
  /// **'Friends'**
  String get friends;

  /// No description provided for @ummahDeceased.
  ///
  /// In en, this message translates to:
  /// **'Ummah & Deceased'**
  String get ummahDeceased;

  /// No description provided for @completed2.
  ///
  /// In en, this message translates to:
  /// **'Completed ({current} / {target})'**
  String completed2(Object current, Object target);

  /// No description provided for @repeatCounterTap.
  ///
  /// In en, this message translates to:
  /// **'Repeat Counter: {current} / {target} (Tap)'**
  String repeatCounterTap(Object current, Object target);

  /// No description provided for @completedAllUmrahRitesMay.
  ///
  /// In en, this message translates to:
  /// **'Completed all Umrah Rites. May Allah accept your Umrah!'**
  String get completedAllUmrahRitesMay;

  /// No description provided for @completedAdhkarMayAllahProtect.
  ///
  /// In en, this message translates to:
  /// **'Completed Adhkar. May Allah protect you.'**
  String get completedAdhkarMayAllahProtect;

  /// No description provided for @completedAllHolyQuranDuas.
  ///
  /// In en, this message translates to:
  /// **'Completed all Holy Quran Duas.'**
  String get completedAllHolyQuranDuas;

  /// No description provided for @completedAllPropheticSunnahDuas.
  ///
  /// In en, this message translates to:
  /// **'Completed all Prophetic Sunnah Duas.'**
  String get completedAllPropheticSunnahDuas;

  /// No description provided for @completedAllDuasInThis.
  ///
  /// In en, this message translates to:
  /// **'Completed all Duas in this section.'**
  String get completedAllDuasInThis;

  /// No description provided for @sectionMorningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Morning Adhkar'**
  String get sectionMorningAdhkar;

  /// No description provided for @sectionEveningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Evening Adhkar'**
  String get sectionEveningAdhkar;

  /// No description provided for @morningAdhkarSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched to Morning Adhkar'**
  String get morningAdhkarSwitched;

  /// No description provided for @eveningAdhkarSwitched.
  ///
  /// In en, this message translates to:
  /// **'Switched to Evening Adhkar'**
  String get eveningAdhkarSwitched;

  /// No description provided for @loopOn.
  ///
  /// In en, this message translates to:
  /// **'Looping current Dua for memorization'**
  String get loopOn;

  /// No description provided for @loopOff.
  ///
  /// In en, this message translates to:
  /// **'Single-Dua loop turned off'**
  String get loopOff;

  /// No description provided for @qiblaBearingDistance.
  ///
  /// In en, this message translates to:
  /// **'Qibla Bearing: {degrees}° ({direction}) · {km} km'**
  String qiblaBearingDistance(Object degrees, Object direction, Object km);

  /// No description provided for @duaCardDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded Dua card PNG successfully'**
  String get duaCardDownloaded;

  /// No description provided for @duaCardSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved Dua card image: {filename}'**
  String duaCardSaved(Object filename);

  /// No description provided for @shareBrand.
  ///
  /// In en, this message translates to:
  /// **'Rafik · Daily, Umrah & Hajj (Offline)'**
  String get shareBrand;

  /// No description provided for @translationOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get translationOff;

  /// No description provided for @sourceQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get sourceQuran;

  /// No description provided for @sourceHadith.
  ///
  /// In en, this message translates to:
  /// **'Hadith'**
  String get sourceHadith;

  /// No description provided for @sourceAthar.
  ///
  /// In en, this message translates to:
  /// **'Companion report'**
  String get sourceAthar;

  /// No description provided for @sourceGeneral.
  ///
  /// In en, this message translates to:
  /// **'General supplication'**
  String get sourceGeneral;

  /// No description provided for @tagHealing.
  ///
  /// In en, this message translates to:
  /// **'Healing'**
  String get tagHealing;

  /// No description provided for @tagProvision.
  ///
  /// In en, this message translates to:
  /// **'Provision (Rizq)'**
  String get tagProvision;

  /// No description provided for @tagChildren.
  ///
  /// In en, this message translates to:
  /// **'Righteous Children'**
  String get tagChildren;

  /// No description provided for @tagRelief.
  ///
  /// In en, this message translates to:
  /// **'Relief'**
  String get tagRelief;

  /// No description provided for @tagMercy.
  ///
  /// In en, this message translates to:
  /// **'Mercy & Forgiveness'**
  String get tagMercy;

  /// No description provided for @tagSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get tagSuccess;

  /// No description provided for @toolChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get toolChecklist;

  /// No description provided for @toolWayBack.
  ///
  /// In en, this message translates to:
  /// **'Way back'**
  String get toolWayBack;

  /// No description provided for @toolEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency'**
  String get toolEmergency;

  /// No description provided for @checklistTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparation & packing'**
  String get checklistTitle;

  /// No description provided for @checklistResetQuestion.
  ///
  /// In en, this message translates to:
  /// **'Clear all ticks and start again?'**
  String get checklistResetQuestion;

  /// No description provided for @checklistDocuments.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get checklistDocuments;

  /// No description provided for @checklistClothing.
  ///
  /// In en, this message translates to:
  /// **'Ihram & clothing'**
  String get checklistClothing;

  /// No description provided for @checklistHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get checklistHealth;

  /// No description provided for @checklistPhoneMoney.
  ///
  /// In en, this message translates to:
  /// **'Phone & money'**
  String get checklistPhoneMoney;

  /// No description provided for @checklistBeforeTravel.
  ///
  /// In en, this message translates to:
  /// **'Before you travel'**
  String get checklistBeforeTravel;

  /// No description provided for @itemPassport.
  ///
  /// In en, this message translates to:
  /// **'Passport (check its expiry date)'**
  String get itemPassport;

  /// No description provided for @itemVisa.
  ///
  /// In en, this message translates to:
  /// **'Visa and Umrah or Hajj permit'**
  String get itemVisa;

  /// No description provided for @itemCopies.
  ///
  /// In en, this message translates to:
  /// **'Copies of passport and visa'**
  String get itemCopies;

  /// No description provided for @itemVaccines.
  ///
  /// In en, this message translates to:
  /// **'Vaccination certificate (check current rules)'**
  String get itemVaccines;

  /// No description provided for @itemBooking.
  ///
  /// In en, this message translates to:
  /// **'Hotel address and travel bookings'**
  String get itemBooking;

  /// No description provided for @itemIhram.
  ///
  /// In en, this message translates to:
  /// **'Ihram garments, with a spare set'**
  String get itemIhram;

  /// No description provided for @itemClothes.
  ///
  /// In en, this message translates to:
  /// **'Comfortable, modest clothes'**
  String get itemClothes;

  /// No description provided for @itemFootwear.
  ///
  /// In en, this message translates to:
  /// **'Broken-in comfortable footwear'**
  String get itemFootwear;

  /// No description provided for @itemBeltBag.
  ///
  /// In en, this message translates to:
  /// **'Belt bag for phone and money'**
  String get itemBeltBag;

  /// No description provided for @itemUnscented.
  ///
  /// In en, this message translates to:
  /// **'Unscented soap and toiletries'**
  String get itemUnscented;

  /// No description provided for @itemMedicines.
  ///
  /// In en, this message translates to:
  /// **'Your medicines, with prescriptions'**
  String get itemMedicines;

  /// No description provided for @itemFirstAid.
  ///
  /// In en, this message translates to:
  /// **'Plasters and basic first aid'**
  String get itemFirstAid;

  /// No description provided for @itemBottle.
  ///
  /// In en, this message translates to:
  /// **'Refillable water bottle'**
  String get itemBottle;

  /// No description provided for @itemSun.
  ///
  /// In en, this message translates to:
  /// **'Sun protection, such as an umbrella'**
  String get itemSun;

  /// No description provided for @itemSim.
  ///
  /// In en, this message translates to:
  /// **'Saudi SIM card or roaming'**
  String get itemSim;

  /// No description provided for @itemCharger.
  ///
  /// In en, this message translates to:
  /// **'Charger and power bank'**
  String get itemCharger;

  /// No description provided for @itemMoney.
  ///
  /// In en, this message translates to:
  /// **'Cash and bank card'**
  String get itemMoney;

  /// No description provided for @itemOfflineAudio.
  ///
  /// In en, this message translates to:
  /// **'Save the audio for offline use (Settings)'**
  String get itemOfflineAudio;

  /// No description provided for @itemRawdah.
  ///
  /// In en, this message translates to:
  /// **'Book the Rawdah visit in Nusuk'**
  String get itemRawdah;

  /// No description provided for @itemLearnSteps.
  ///
  /// In en, this message translates to:
  /// **'Read through the Umrah steps in the guide'**
  String get itemLearnSteps;

  /// No description provided for @itemContacts.
  ///
  /// In en, this message translates to:
  /// **'Add your group leader to emergency contacts'**
  String get itemContacts;

  /// No description provided for @itemFamily.
  ///
  /// In en, this message translates to:
  /// **'Share your travel plan with family'**
  String get itemFamily;

  /// No description provided for @openNusuk.
  ///
  /// In en, this message translates to:
  /// **'Open Nusuk'**
  String get openNusuk;

  /// No description provided for @emergencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency numbers'**
  String get emergencyTitle;

  /// No description provided for @emergencyInsideSaudi.
  ///
  /// In en, this message translates to:
  /// **'These numbers work inside Saudi Arabia unless noted.'**
  String get emergencyInsideSaudi;

  /// No description provided for @numberUnified.
  ///
  /// In en, this message translates to:
  /// **'Unified emergency (Makkah, Madinah, Riyadh, Eastern)'**
  String get numberUnified;

  /// No description provided for @numberAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance (Red Crescent)'**
  String get numberAmbulance;

  /// No description provided for @numberCivilDefense.
  ///
  /// In en, this message translates to:
  /// **'Civil Defence (fire and rescue)'**
  String get numberCivilDefense;

  /// No description provided for @numberPolice.
  ///
  /// In en, this message translates to:
  /// **'Police'**
  String get numberPolice;

  /// No description provided for @numberHealth.
  ///
  /// In en, this message translates to:
  /// **'Ministry of Health advice line'**
  String get numberHealth;

  /// No description provided for @numberPilgrimCare.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim care centre (Ministry of Hajj and Umrah)'**
  String get numberPilgrimCare;

  /// No description provided for @numberPilgrimCareAbroad.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim care centre, also from abroad'**
  String get numberPilgrimCareAbroad;

  /// No description provided for @myContacts.
  ///
  /// In en, this message translates to:
  /// **'My contacts'**
  String get myContacts;

  /// No description provided for @myContactsHint.
  ///
  /// In en, this message translates to:
  /// **'Group leader, family, or your country\'s embassy. Kept on this phone only.'**
  String get myContactsHint;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContact;

  /// No description provided for @contactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactName;

  /// No description provided for @contactPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get contactPhone;

  /// No description provided for @contactDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from your contacts?'**
  String contactDeleteQuestion(Object name);

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @numberCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied: {number}'**
  String numberCopied(Object number);

  /// No description provided for @wayBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Find your way back'**
  String get wayBackTitle;

  /// No description provided for @wayBackHint.
  ///
  /// In en, this message translates to:
  /// **'Save a place while you are standing at its entrance. It works without internet and stays on this phone.'**
  String get wayBackHint;

  /// No description provided for @placeHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel'**
  String get placeHotel;

  /// No description provided for @placeTent.
  ///
  /// In en, this message translates to:
  /// **'Tent or meeting point'**
  String get placeTent;

  /// No description provided for @saveThisPlace.
  ///
  /// In en, this message translates to:
  /// **'Save where I am now'**
  String get saveThisPlace;

  /// No description provided for @updatePlace.
  ///
  /// In en, this message translates to:
  /// **'Replace with where I am now'**
  String get updatePlace;

  /// No description provided for @placeReplaceQuestion.
  ///
  /// In en, this message translates to:
  /// **'Replace the saved place with where you are now?'**
  String get placeReplaceQuestion;

  /// No description provided for @placeWeakSignalQuestion.
  ///
  /// In en, this message translates to:
  /// **'The signal is weak: the position may be off by {meters} m. Save it anyway?'**
  String placeWeakSignalQuestion(Object meters);

  /// No description provided for @placeDeleteQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete this saved place?'**
  String get placeDeleteQuestion;

  /// No description provided for @placeCopied.
  ///
  /// In en, this message translates to:
  /// **'Location link copied'**
  String get placeCopied;

  /// No description provided for @placeNearby.
  ///
  /// In en, this message translates to:
  /// **'You are very close'**
  String get placeNearby;

  /// No description provided for @metersAway.
  ///
  /// In en, this message translates to:
  /// **'{meters} m away'**
  String metersAway(Object meters);

  /// No description provided for @kilometersAway.
  ///
  /// In en, this message translates to:
  /// **'{km} km away'**
  String kilometersAway(Object km);

  /// No description provided for @locationAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Your position is accurate to about {meters} m'**
  String locationAccuracy(Object meters);

  /// No description provided for @noCompassDirection.
  ///
  /// In en, this message translates to:
  /// **'No compass: head {direction}'**
  String noCompassDirection(Object direction);

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get linkCopied;

  /// No description provided for @counterDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} complete'**
  String counterDoneTitle(Object name);

  /// No description provided for @counterDoneMessage.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept it from you.'**
  String get counterDoneMessage;

  /// No description provided for @nextStepInGuide.
  ///
  /// In en, this message translates to:
  /// **'Next in the guide: {step}'**
  String nextStepInGuide(Object step);

  /// No description provided for @openGuideStep.
  ///
  /// In en, this message translates to:
  /// **'Open this step'**
  String get openGuideStep;

  /// No description provided for @startSaiCounter.
  ///
  /// In en, this message translates to:
  /// **'Start the Sa\'i counter'**
  String get startSaiCounter;

  /// No description provided for @nextPillar.
  ///
  /// In en, this message translates to:
  /// **'Next: {pillar}'**
  String nextPillar(Object pillar);

  /// No description provided for @counterStartAgain.
  ///
  /// In en, this message translates to:
  /// **'Start a new count'**
  String get counterStartAgain;

  /// No description provided for @umrahCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Umrah is complete'**
  String get umrahCompleteTitle;

  /// No description provided for @umrahAcceptMessage.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept your Umrah.'**
  String get umrahAcceptMessage;

  /// No description provided for @hajjCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Your Hajj is complete'**
  String get hajjCompleteTitle;

  /// No description provided for @hajjAcceptMessage.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept your Hajj.'**
  String get hajjAcceptMessage;

  /// No description provided for @guideClearTicks.
  ///
  /// In en, this message translates to:
  /// **'Clear the ticks for next time'**
  String get guideClearTicks;

  /// No description provided for @quran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get quran;

  /// No description provided for @suraList.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get suraList;

  /// No description provided for @juzList.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get juzList;

  /// No description provided for @juzN.
  ///
  /// In en, this message translates to:
  /// **'Juz {n}'**
  String juzN(Object n);

  /// No description provided for @ayatCount.
  ///
  /// In en, this message translates to:
  /// **'{n} ayat'**
  String ayatCount(Object n);

  /// No description provided for @meccan.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get meccan;

  /// No description provided for @medinan.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get medinan;

  /// No description provided for @searchQuran.
  ///
  /// In en, this message translates to:
  /// **'Search surahs or ayat'**
  String get searchQuran;

  /// No description provided for @ayahMatches.
  ///
  /// In en, this message translates to:
  /// **'Ayat found: {n}'**
  String ayahMatches(Object n);

  /// No description provided for @khatmaTitle.
  ///
  /// In en, this message translates to:
  /// **'Khatma'**
  String get khatmaTitle;

  /// No description provided for @khatmaStart.
  ///
  /// In en, this message translates to:
  /// **'Start khatma'**
  String get khatmaStart;

  /// No description provided for @khatmaToday.
  ///
  /// In en, this message translates to:
  /// **'Today, read up to {place}'**
  String khatmaToday(Object place);

  /// No description provided for @khatmaBehind.
  ///
  /// In en, this message translates to:
  /// **'{juz} juz behind'**
  String khatmaBehind(Object juz);

  /// No description provided for @khatmaDayOf.
  ///
  /// In en, this message translates to:
  /// **'Day {day} of {days}'**
  String khatmaDayOf(Object day, Object days);

  /// No description provided for @khatmaProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the Quran read'**
  String khatmaProgress(Object percent);

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get continueReading;

  /// No description provided for @startReading.
  ///
  /// In en, this message translates to:
  /// **'Start reading'**
  String get startReading;

  /// No description provided for @khatmaStop.
  ///
  /// In en, this message translates to:
  /// **'Stop this khatma'**
  String get khatmaStop;

  /// No description provided for @khatmaStopQuestion.
  ///
  /// In en, this message translates to:
  /// **'Stop this khatma? Your bookmark stays.'**
  String get khatmaStopQuestion;

  /// No description provided for @khatmaDone.
  ///
  /// In en, this message translates to:
  /// **'Khatma complete'**
  String get khatmaDone;

  /// No description provided for @khatmaCompleted.
  ///
  /// In en, this message translates to:
  /// **'Khatmas completed: {n}'**
  String khatmaCompleted(Object n);

  /// No description provided for @khatmaNew.
  ///
  /// In en, this message translates to:
  /// **'Start a new khatma'**
  String get khatmaNew;

  /// No description provided for @playFromHere.
  ///
  /// In en, this message translates to:
  /// **'Play from this ayah'**
  String get playFromHere;

  /// No description provided for @markStoppedHere.
  ///
  /// In en, this message translates to:
  /// **'I read up to here'**
  String get markStoppedHere;

  /// No description provided for @bookmarkHere.
  ///
  /// In en, this message translates to:
  /// **'Where you stopped'**
  String get bookmarkHere;

  /// No description provided for @ayahCopied.
  ///
  /// In en, this message translates to:
  /// **'Ayah copied'**
  String get ayahCopied;

  /// No description provided for @saveAudioFailed.
  ///
  /// In en, this message translates to:
  /// **'Some audio could not be saved. Check the internet and try again.'**
  String get saveAudioFailed;

  /// No description provided for @nextSura.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String nextSura(Object name);

  /// No description provided for @previousSura.
  ///
  /// In en, this message translates to:
  /// **'Previous: {name}'**
  String previousSura(Object name);

  /// No description provided for @sajda.
  ///
  /// In en, this message translates to:
  /// **'Sajda'**
  String get sajda;

  /// No description provided for @quranSource.
  ///
  /// In en, this message translates to:
  /// **'Quran text: Tanzil Project (tanzil.net), Uthmani script, unchanged.'**
  String get quranSource;

  /// No description provided for @readerOptions.
  ///
  /// In en, this message translates to:
  /// **'Reading options'**
  String get readerOptions;

  /// No description provided for @viewPages.
  ///
  /// In en, this message translates to:
  /// **'Mushaf'**
  String get viewPages;

  /// No description provided for @viewPagesHint.
  ///
  /// In en, this message translates to:
  /// **'The pages of the Madinah mushaf, line for line. Touch an ayah for its meaning. Text size applies to the other two views.'**
  String get viewPagesHint;

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get goToPage;

  /// No description provided for @openPage.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openPage;

  /// No description provided for @reciters.
  ///
  /// In en, this message translates to:
  /// **'Reciters'**
  String get reciters;

  /// No description provided for @recitationNeedsInternet.
  ///
  /// In en, this message translates to:
  /// **'This ayah is not saved for this reciter. Connect to the internet, or save the surah first.'**
  String get recitationNeedsInternet;

  /// No description provided for @saveThisSura.
  ///
  /// In en, this message translates to:
  /// **'Save {name}'**
  String saveThisSura(String name);

  /// No description provided for @saveWholeQuran.
  ///
  /// In en, this message translates to:
  /// **'Save the whole Quran'**
  String get saveWholeQuran;

  /// No description provided for @saveWholeQuranConfirm.
  ///
  /// In en, this message translates to:
  /// **'The whole Quran by {reciter} takes about {size}. Wi-Fi is best. Keep Rafik open while it saves; if it stops, it goes on from there next time.'**
  String saveWholeQuranConfirm(String reciter, String size);

  /// No description provided for @startSaving.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get startSaving;

  /// No description provided for @stopSaving.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopSaving;

  /// No description provided for @savingAyat.
  ///
  /// In en, this message translates to:
  /// **'Saving {done} of {total} ayat'**
  String savingAyat(int done, int total);

  /// No description provided for @suraSaved.
  ///
  /// In en, this message translates to:
  /// **'{name} is saved'**
  String suraSaved(String name);

  /// No description provided for @surasSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Plays over the internet} =1{1 surah saved} other{{count} surahs saved}}'**
  String surasSaved(int count);

  /// No description provided for @wholeQuranSaved.
  ///
  /// In en, this message translates to:
  /// **'Whole Quran saved'**
  String get wholeQuranSaved;

  /// No description provided for @deleteAudio.
  ///
  /// In en, this message translates to:
  /// **'Delete saved audio'**
  String get deleteAudio;

  /// No description provided for @deleteAudioConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the saved recitation of {reciter} from this phone?'**
  String deleteAudioConfirm(String reciter);

  /// No description provided for @recitersNote.
  ///
  /// In en, this message translates to:
  /// **'Recitations: everyayah.com. A saved surah plays without internet.'**
  String get recitersNote;

  /// No description provided for @mushafSource.
  ///
  /// In en, this message translates to:
  /// **'Pages: Madinah mushaf, 1441 AH print. Text and font: DigitalKhatt.'**
  String get mushafSource;

  /// No description provided for @viewContinuous.
  ///
  /// In en, this message translates to:
  /// **'Continuous'**
  String get viewContinuous;

  /// No description provided for @viewByAyah.
  ///
  /// In en, this message translates to:
  /// **'Ayah by ayah'**
  String get viewByAyah;

  /// No description provided for @quranScript.
  ///
  /// In en, this message translates to:
  /// **'Script'**
  String get quranScript;

  /// No description provided for @scriptUthmani.
  ///
  /// In en, this message translates to:
  /// **'Uthmani'**
  String get scriptUthmani;

  /// No description provided for @scriptIndopak.
  ///
  /// In en, this message translates to:
  /// **'IndoPak'**
  String get scriptIndopak;

  /// No description provided for @indopakSource.
  ///
  /// In en, this message translates to:
  /// **'IndoPak text and font: DigitalKhatt.'**
  String get indopakSource;

  /// No description provided for @meaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get meaning;

  /// No description provided for @meaningOff.
  ///
  /// In en, this message translates to:
  /// **'Arabic only'**
  String get meaningOff;

  /// No description provided for @meaningMissing.
  ///
  /// In en, this message translates to:
  /// **'The translation could not be opened. The Arabic text is complete.'**
  String get meaningMissing;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @editionSource.
  ///
  /// In en, this message translates to:
  /// **'{title}. From {site}, version {version}, unchanged.'**
  String editionSource(String title, String site, String version);

  /// No description provided for @pageN.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String pageN(int n);

  /// No description provided for @saveAyah.
  ///
  /// In en, this message translates to:
  /// **'Save ayah'**
  String get saveAyah;

  /// No description provided for @unsaveAyah.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get unsaveAyah;

  /// No description provided for @savedAyat.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get savedAyat;

  /// No description provided for @savedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved ayat yet. Open a surah, tap an ayah and choose “Save ayah”.'**
  String get savedEmpty;

  /// No description provided for @shareAsImage.
  ///
  /// In en, this message translates to:
  /// **'Share as image'**
  String get shareAsImage;

  /// No description provided for @ayahImageSaved.
  ///
  /// In en, this message translates to:
  /// **'Image saved: {filename}'**
  String ayahImageSaved(String filename);

  /// No description provided for @meaningMatches.
  ///
  /// In en, this message translates to:
  /// **'Found in the translation: {n}'**
  String meaningMatches(String n);

  /// No description provided for @worshipTitle.
  ///
  /// In en, this message translates to:
  /// **'My worship days'**
  String get worshipTitle;

  /// No description provided for @worshipBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin with one deed today'**
  String get worshipBegin;

  /// No description provided for @worshipStreak.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} day in a row} other{{n} days in a row}}'**
  String worshipStreak(int n);

  /// No description provided for @worshipToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {done} of {total}'**
  String worshipToday(int done, int total);

  /// No description provided for @worshipCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String worshipCount(int done, int total);

  /// No description provided for @worshipDeeds.
  ///
  /// In en, this message translates to:
  /// **'Deeds of the day'**
  String get worshipDeeds;

  /// No description provided for @worshipAuto.
  ///
  /// In en, this message translates to:
  /// **'Rafik ticks what you do in the app. Tick the rest yourself.'**
  String get worshipAuto;

  /// No description provided for @deedPrayers.
  ///
  /// In en, this message translates to:
  /// **'The five prayers'**
  String get deedPrayers;

  /// No description provided for @deedPrayersHint.
  ///
  /// In en, this message translates to:
  /// **'From your prayer tracker'**
  String get deedPrayersHint;

  /// No description provided for @deedQuranHint.
  ///
  /// In en, this message translates to:
  /// **'Reading, memorizing or review'**
  String get deedQuranHint;

  /// No description provided for @deedAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Adhkar'**
  String get deedAdhkar;

  /// No description provided for @deedAdhkarHint.
  ///
  /// In en, this message translates to:
  /// **'Morning, evening or after prayer'**
  String get deedAdhkarHint;

  /// No description provided for @deedTasbihHint.
  ///
  /// In en, this message translates to:
  /// **'33 or more'**
  String get deedTasbihHint;

  /// No description provided for @deedKindness.
  ///
  /// In en, this message translates to:
  /// **'A good deed'**
  String get deedKindness;

  /// No description provided for @deedKindnessHint.
  ///
  /// In en, this message translates to:
  /// **'Charity, family, a kind word'**
  String get deedKindnessHint;

  /// No description provided for @worshipRowNow.
  ///
  /// In en, this message translates to:
  /// **'In a row'**
  String get worshipRowNow;

  /// No description provided for @worshipLongest.
  ///
  /// In en, this message translates to:
  /// **'Longest row'**
  String get worshipLongest;

  /// No description provided for @worshipAllDays.
  ///
  /// In en, this message translates to:
  /// **'Days in all'**
  String get worshipAllDays;

  /// No description provided for @worshipRest.
  ///
  /// In en, this message translates to:
  /// **'A missed day takes nothing from the palm. Days when prayer is not required do not break the row.'**
  String get worshipRest;

  /// No description provided for @worshipShowCard.
  ///
  /// In en, this message translates to:
  /// **'Show the palm on Today'**
  String get worshipShowCard;

  /// No description provided for @palmStage0.
  ///
  /// In en, this message translates to:
  /// **'Seed'**
  String get palmStage0;

  /// No description provided for @palmStage1.
  ///
  /// In en, this message translates to:
  /// **'Sprout'**
  String get palmStage1;

  /// No description provided for @palmStage2.
  ///
  /// In en, this message translates to:
  /// **'Seedling'**
  String get palmStage2;

  /// No description provided for @palmStage3.
  ///
  /// In en, this message translates to:
  /// **'Young palm'**
  String get palmStage3;

  /// No description provided for @palmStage4.
  ///
  /// In en, this message translates to:
  /// **'Tall palm'**
  String get palmStage4;

  /// No description provided for @palmStage5.
  ///
  /// In en, this message translates to:
  /// **'Palm with dates'**
  String get palmStage5;

  /// No description provided for @palmGrown.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Plant it with your first good deed} one{Grown from {n} good deed} other{Grown from {n} good deeds}}'**
  String palmGrown(int n);

  /// No description provided for @palmGarden.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} full-grown palm in your garden} other{{n} full-grown palms in your garden}}'**
  String palmGarden(int n);

  /// No description provided for @palmPicture.
  ///
  /// In en, this message translates to:
  /// **'Only a picture of your days, kept on this phone. The reward is with Allah alone.'**
  String get palmPicture;

  /// No description provided for @hifzTitle.
  ///
  /// In en, this message translates to:
  /// **'Memorization'**
  String get hifzTitle;

  /// No description provided for @hifzHint.
  ///
  /// In en, this message translates to:
  /// **'A small portion a day, with its review'**
  String get hifzHint;

  /// No description provided for @hifzStart.
  ///
  /// In en, this message translates to:
  /// **'Start memorizing'**
  String get hifzStart;

  /// No description provided for @hifzGoal.
  ///
  /// In en, this message translates to:
  /// **'What to memorize'**
  String get hifzGoal;

  /// No description provided for @hifzWhole.
  ///
  /// In en, this message translates to:
  /// **'Whole Quran'**
  String get hifzWhole;

  /// No description provided for @hifzOneJuz.
  ///
  /// In en, this message translates to:
  /// **'One juz'**
  String get hifzOneJuz;

  /// No description provided for @hifzOneSura.
  ///
  /// In en, this message translates to:
  /// **'One surah'**
  String get hifzOneSura;

  /// No description provided for @hifzOrder.
  ///
  /// In en, this message translates to:
  /// **'Begin with'**
  String get hifzOrder;

  /// No description provided for @hifzFromStart.
  ///
  /// In en, this message translates to:
  /// **'The beginning'**
  String get hifzFromStart;

  /// No description provided for @hifzFromEnd.
  ///
  /// In en, this message translates to:
  /// **'The short surahs'**
  String get hifzFromEnd;

  /// No description provided for @hifzEachDay.
  ///
  /// In en, this message translates to:
  /// **'New each day'**
  String get hifzEachDay;

  /// No description provided for @hifzQuarterPage.
  ///
  /// In en, this message translates to:
  /// **'¼ page'**
  String get hifzQuarterPage;

  /// No description provided for @hifzHalfPage.
  ///
  /// In en, this message translates to:
  /// **'½ page'**
  String get hifzHalfPage;

  /// No description provided for @hifzOnePage.
  ///
  /// In en, this message translates to:
  /// **'1 page'**
  String get hifzOnePage;

  /// No description provided for @hifzTwoPages.
  ///
  /// In en, this message translates to:
  /// **'2 pages'**
  String get hifzTwoPages;

  /// No description provided for @hifzEstimate.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{About {n} day, until {date}.} other{About {n} days, until {date}.}} If you miss a day, the plan waits for you.'**
  String hifzEstimate(int n, String date);

  /// No description provided for @hifzKnown.
  ///
  /// In en, this message translates to:
  /// **'What I know by heart'**
  String get hifzKnown;

  /// No description provided for @hifzKnownHint.
  ///
  /// In en, this message translates to:
  /// **'Tick what you already know. It joins your review and is not given to you as new.'**
  String get hifzKnownHint;

  /// No description provided for @hifzAllQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you know all of {name} by heart? The part not yet learned is added.'**
  String hifzAllQuestion(String name);

  /// No description provided for @hifzForgetQuestion.
  ///
  /// In en, this message translates to:
  /// **'Take {name} out of what you know by heart? Its review dates are lost.'**
  String hifzForgetQuestion(String name);

  /// No description provided for @hifzRemove.
  ///
  /// In en, this message translates to:
  /// **'Take out'**
  String get hifzRemove;

  /// No description provided for @hifzPages.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} pages by heart'**
  String hifzPages(int n, int total);

  /// No description provided for @hifzLessThanPage.
  ///
  /// In en, this message translates to:
  /// **'Less than a page by heart'**
  String get hifzLessThanPage;

  /// No description provided for @hifzNew.
  ///
  /// In en, this message translates to:
  /// **'New for today'**
  String get hifzNew;

  /// No description provided for @hifzMemorize.
  ///
  /// In en, this message translates to:
  /// **'Memorize'**
  String get hifzMemorize;

  /// No description provided for @hifzNewDone.
  ///
  /// In en, this message translates to:
  /// **'Today’s new portion is done'**
  String get hifzNewDone;

  /// No description provided for @hifzOneMore.
  ///
  /// In en, this message translates to:
  /// **'Take another'**
  String get hifzOneMore;

  /// No description provided for @hifzReview.
  ///
  /// In en, this message translates to:
  /// **'Review for today'**
  String get hifzReview;

  /// No description provided for @hifzNoReview.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review today'**
  String get hifzNoReview;

  /// No description provided for @hifzWaiting.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} more waits for the coming days} other{{n} more wait for the coming days}}'**
  String hifzWaiting(int n);

  /// No description provided for @hifzToReview.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{{n} to review} other{{n} to review}}'**
  String hifzToReview(int n);

  /// No description provided for @hifzTodayDone.
  ///
  /// In en, this message translates to:
  /// **'Done for today'**
  String get hifzTodayDone;

  /// No description provided for @hifzGoalDone.
  ///
  /// In en, this message translates to:
  /// **'You know all of it by heart. The reviews go on.'**
  String get hifzGoalDone;

  /// No description provided for @hifzChange.
  ///
  /// In en, this message translates to:
  /// **'Change the plan'**
  String get hifzChange;

  /// No description provided for @hifzSave.
  ///
  /// In en, this message translates to:
  /// **'Save the plan'**
  String get hifzSave;

  /// No description provided for @hifzStop.
  ///
  /// In en, this message translates to:
  /// **'Stop the plan'**
  String get hifzStop;

  /// No description provided for @hifzStopQuestion.
  ///
  /// In en, this message translates to:
  /// **'Stop the plan? What you know by heart stays in your review.'**
  String get hifzStopQuestion;

  /// No description provided for @hifzRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get hifzRead;

  /// No description provided for @hifzFirstWords.
  ///
  /// In en, this message translates to:
  /// **'First words'**
  String get hifzFirstWords;

  /// No description provided for @hifzHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get hifzHidden;

  /// No description provided for @hifzTouchToShow.
  ///
  /// In en, this message translates to:
  /// **'Recite, then touch an ayah to check it'**
  String get hifzTouchToShow;

  /// No description provided for @hifzAyahHidden.
  ///
  /// In en, this message translates to:
  /// **'Ayah {n}, hidden. Touch to show.'**
  String hifzAyahHidden(int n);

  /// No description provided for @hifzRepeatTimes.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{Play {n} time} other{Play {n} times}}'**
  String hifzRepeatTimes(int n);

  /// No description provided for @hifzRepeatOn.
  ///
  /// In en, this message translates to:
  /// **'Repeat until stopped'**
  String get hifzRepeatOn;

  /// No description provided for @hifzLearned.
  ///
  /// In en, this message translates to:
  /// **'I know it by heart'**
  String get hifzLearned;

  /// No description provided for @hifzWell.
  ///
  /// In en, this message translates to:
  /// **'I knew it well'**
  String get hifzWell;

  /// No description provided for @hifzAgain.
  ///
  /// In en, this message translates to:
  /// **'I need it again soon'**
  String get hifzAgain;

  /// No description provided for @hifzNext.
  ///
  /// In en, this message translates to:
  /// **'Next review: {date}'**
  String hifzNext(String date);

  /// No description provided for @hifzTeacher.
  ///
  /// In en, this message translates to:
  /// **'Recite to a teacher when you can. The app can’t hear mistakes.'**
  String get hifzTeacher;

  /// No description provided for @hifzJuzMap.
  ///
  /// In en, this message translates to:
  /// **'What you know, juz by juz'**
  String get hifzJuzMap;

  /// No description provided for @khatmaPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan a khatma'**
  String get khatmaPlan;

  /// No description provided for @khatmaPlanHint.
  ///
  /// In en, this message translates to:
  /// **'Finish the Quran in 3 to 240 days'**
  String get khatmaPlanHint;

  /// No description provided for @khatmaPagesADay.
  ///
  /// In en, this message translates to:
  /// **'{pages, plural, =1{About 1 page a day} other{About {pages} pages a day}}, finishing on {date}'**
  String khatmaPagesADay(String date, int pages);

  /// No description provided for @khatmaStartsOver.
  ///
  /// In en, this message translates to:
  /// **'Starts again from Al-Fatiha. Your saved ayat stay.'**
  String get khatmaStartsOver;

  /// No description provided for @khatmaWithRamadan.
  ///
  /// In en, this message translates to:
  /// **'Finish with Ramadan'**
  String get khatmaWithRamadan;

  /// No description provided for @oneDayLess.
  ///
  /// In en, this message translates to:
  /// **'One day less'**
  String get oneDayLess;

  /// No description provided for @oneDayMore.
  ///
  /// In en, this message translates to:
  /// **'One day more'**
  String get oneDayMore;

  /// No description provided for @ramadan.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get ramadan;

  /// No description provided for @ramadanTimetable.
  ///
  /// In en, this message translates to:
  /// **'Ramadan timetable'**
  String get ramadanTimetable;

  /// No description provided for @ramadanInDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{Ramadan is expected tomorrow} other{Ramadan is expected in {n} days}}'**
  String ramadanInDays(int n);

  /// No description provided for @ramadanDay.
  ///
  /// In en, this message translates to:
  /// **'Day {n} of Ramadan'**
  String ramadanDay(int n);

  /// No description provided for @suhoorEnds.
  ///
  /// In en, this message translates to:
  /// **'Suhoor ends'**
  String get suhoorEnds;

  /// No description provided for @iftar.
  ///
  /// In en, this message translates to:
  /// **'Iftar'**
  String get iftar;

  /// No description provided for @imsak.
  ///
  /// In en, this message translates to:
  /// **'Imsak'**
  String get imsak;

  /// No description provided for @showImsakTitle.
  ///
  /// In en, this message translates to:
  /// **'Show imsak'**
  String get showImsakTitle;

  /// No description provided for @showImsakHint.
  ///
  /// In en, this message translates to:
  /// **'10 minutes before Fajr, as a margin. The fast itself begins at Fajr.'**
  String get showImsakHint;

  /// No description provided for @ramadanBegins.
  ///
  /// In en, this message translates to:
  /// **'First day: {date}'**
  String ramadanBegins(String date);

  /// No description provided for @ramadanMoonHint.
  ///
  /// In en, this message translates to:
  /// **'Calculated in advance. If your country announces another day, move it here. The Hijri date changes everywhere in the app.'**
  String get ramadanMoonHint;

  /// No description provided for @oneDayEarlier.
  ///
  /// In en, this message translates to:
  /// **'One day earlier'**
  String get oneDayEarlier;

  /// No description provided for @oneDayLater.
  ///
  /// In en, this message translates to:
  /// **'One day later'**
  String get oneDayLater;

  /// No description provided for @ramadanLastDay.
  ///
  /// In en, this message translates to:
  /// **'The 30th is fasted only if the new moon is not seen on the 29th.'**
  String get ramadanLastDay;

  /// No description provided for @ramadanKhatma.
  ///
  /// In en, this message translates to:
  /// **'Read a juz a day'**
  String get ramadanKhatma;

  /// No description provided for @ramadanKhatmaHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a juz in the timetable to read it.'**
  String get ramadanKhatmaHint;

  /// No description provided for @dayColumn.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get dayColumn;

  /// No description provided for @khatmaDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String khatmaDays(int count);

  /// No description provided for @khatmaTodayDone.
  ///
  /// In en, this message translates to:
  /// **'Today\'s reading is done'**
  String get khatmaTodayDone;

  /// No description provided for @ramadanPlanTab.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get ramadanPlanTab;

  /// No description provided for @ramadanTimesTab.
  ///
  /// In en, this message translates to:
  /// **'Timetable'**
  String get ramadanTimesTab;

  /// No description provided for @ramadanPrepare.
  ///
  /// In en, this message translates to:
  /// **'Prepare for Ramadan'**
  String get ramadanPrepare;

  /// No description provided for @ramadanPlanDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String ramadanPlanDone(int done, int total);

  /// No description provided for @ramadanPlanPrivate.
  ///
  /// In en, this message translates to:
  /// **'These marks are for you alone. A blank is not counted as missed.'**
  String get ramadanPlanPrivate;

  /// No description provided for @ramadanEachDay.
  ///
  /// In en, this message translates to:
  /// **'A little each day'**
  String get ramadanEachDay;

  /// No description provided for @ramadanEachDayNote.
  ///
  /// In en, this message translates to:
  /// **'The deeds Allah loves most are the most constant, even if they are few.'**
  String get ramadanEachDayNote;

  /// No description provided for @ramadanBefore.
  ///
  /// In en, this message translates to:
  /// **'Before the month'**
  String get ramadanBefore;

  /// No description provided for @ramadanPlanAdd.
  ///
  /// In en, this message translates to:
  /// **'Add your own'**
  String get ramadanPlanAdd;

  /// No description provided for @ramadanPlanAddHint.
  ///
  /// In en, this message translates to:
  /// **'For example: call my parents'**
  String get ramadanPlanAddHint;

  /// No description provided for @ramadanPlanRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove this line from every day?'**
  String get ramadanPlanRemove;

  /// No description provided for @nightBegins.
  ///
  /// In en, this message translates to:
  /// **'This evening begins night {n}'**
  String nightBegins(int n);

  /// No description provided for @taskFast.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get taskFast;

  /// No description provided for @taskFastNote.
  ///
  /// In en, this message translates to:
  /// **'If you are ill or travelling, make it up on other days.'**
  String get taskFastNote;

  /// No description provided for @taskPrayers.
  ///
  /// In en, this message translates to:
  /// **'The five prayers on time'**
  String get taskPrayers;

  /// No description provided for @taskPrayersMarked.
  ///
  /// In en, this message translates to:
  /// **'{n} of 5 marked as prayed'**
  String taskPrayersMarked(int n);

  /// No description provided for @taskQuran.
  ///
  /// In en, this message translates to:
  /// **'Quran reading'**
  String get taskQuran;

  /// No description provided for @taskAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Morning and evening adhkar'**
  String get taskAdhkar;

  /// No description provided for @taskVoluntary.
  ///
  /// In en, this message translates to:
  /// **'A voluntary fast today'**
  String get taskVoluntary;

  /// No description provided for @taskVoluntaryNote.
  ///
  /// In en, this message translates to:
  /// **'Do not fast the last day or two before Ramadan, unless it is a day you usually fast.'**
  String get taskVoluntaryNote;

  /// No description provided for @taskIftarDua.
  ///
  /// In en, this message translates to:
  /// **'Dua at iftar'**
  String get taskIftarDua;

  /// No description provided for @taskNight.
  ///
  /// In en, this message translates to:
  /// **'Taraweeh or night prayer'**
  String get taskNight;

  /// No description provided for @taskNightNote.
  ///
  /// In en, this message translates to:
  /// **'Whoever prays in Ramadan with faith, hoping for reward, has his past sins forgiven.'**
  String get taskNightNote;

  /// No description provided for @taskCharity.
  ///
  /// In en, this message translates to:
  /// **'Give something'**
  String get taskCharity;

  /// No description provided for @taskCharityNote.
  ///
  /// In en, this message translates to:
  /// **'The Prophet ﷺ was the most generous of people, and most of all in Ramadan.'**
  String get taskCharityNote;

  /// No description provided for @taskQadr.
  ///
  /// In en, this message translates to:
  /// **'Seek Laylat al-Qadr'**
  String get taskQadr;

  /// No description provided for @taskQadrNote.
  ///
  /// In en, this message translates to:
  /// **'Seek it in the odd nights of the last ten, and say:'**
  String get taskQadrNote;

  /// No description provided for @taskQadrDua.
  ///
  /// In en, this message translates to:
  /// **'O Allah, You are Pardoning and love to pardon, so pardon me.'**
  String get taskQadrDua;

  /// No description provided for @taskZakat.
  ///
  /// In en, this message translates to:
  /// **'Zakat al-Fitr'**
  String get taskZakat;

  /// No description provided for @taskZakatNote.
  ///
  /// In en, this message translates to:
  /// **'Due before people go out to the Eid prayer, for young and old.'**
  String get taskZakatNote;

  /// No description provided for @prepMakeUp.
  ///
  /// In en, this message translates to:
  /// **'Make up fasts from last Ramadan'**
  String get prepMakeUp;

  /// No description provided for @prepMakeUpNote.
  ///
  /// In en, this message translates to:
  /// **'Aisha, may Allah be pleased with her, made hers up in Sha\'ban.'**
  String get prepMakeUpNote;

  /// No description provided for @prepTimes.
  ///
  /// In en, this message translates to:
  /// **'Check the times for your city'**
  String get prepTimes;

  /// No description provided for @prepDoctor.
  ///
  /// In en, this message translates to:
  /// **'Ask your doctor about medicine and fasting'**
  String get prepDoctor;

  /// No description provided for @prepDuas.
  ///
  /// In en, this message translates to:
  /// **'Write down the duas you want to make'**
  String get prepDuas;

  /// No description provided for @prepCharity.
  ///
  /// In en, this message translates to:
  /// **'Set aside for charity and iftar meals'**
  String get prepCharity;

  /// No description provided for @prepCharityNote.
  ///
  /// In en, this message translates to:
  /// **'Whoever gives a fasting person food to break the fast has a reward like his.'**
  String get prepCharityNote;

  /// No description provided for @ayahImageAction.
  ///
  /// In en, this message translates to:
  /// **'Image or wallpaper'**
  String get ayahImageAction;

  /// No description provided for @cardSquare.
  ///
  /// In en, this message translates to:
  /// **'Square'**
  String get cardSquare;

  /// No description provided for @cardStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get cardStory;

  /// No description provided for @cardLock.
  ///
  /// In en, this message translates to:
  /// **'Lock screen'**
  String get cardLock;

  /// No description provided for @cardBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get cardBackground;

  /// No description provided for @cardTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get cardTextSize;

  /// No description provided for @cardMeaning.
  ///
  /// In en, this message translates to:
  /// **'Show the meaning'**
  String get cardMeaning;

  /// No description provided for @cardMeaningNoRoom.
  ///
  /// In en, this message translates to:
  /// **'There is no room for the meaning on a lock screen.'**
  String get cardMeaningNoRoom;

  /// No description provided for @cardTooLong.
  ///
  /// In en, this message translates to:
  /// **'This ayah is too long for a lock screen.'**
  String get cardTooLong;

  /// No description provided for @lockSet.
  ///
  /// In en, this message translates to:
  /// **'Set as lock screen'**
  String get lockSet;

  /// No description provided for @lockAsk.
  ///
  /// In en, this message translates to:
  /// **'Replace the picture on your lock screen now?'**
  String get lockAsk;

  /// No description provided for @lockDone.
  ///
  /// In en, this message translates to:
  /// **'Your lock screen has changed.'**
  String get lockDone;

  /// No description provided for @lockFailed.
  ///
  /// In en, this message translates to:
  /// **'This phone did not allow it. Share or save the picture, then choose it in the phone\'s wallpaper settings.'**
  String get lockFailed;

  /// No description provided for @lockByHand.
  ///
  /// In en, this message translates to:
  /// **'Save the picture, then choose it in your phone\'s wallpaper settings.'**
  String get lockByHand;

  /// No description provided for @bgCloth.
  ///
  /// In en, this message translates to:
  /// **'Black cloth'**
  String get bgCloth;

  /// No description provided for @bgMarble.
  ///
  /// In en, this message translates to:
  /// **'White marble'**
  String get bgMarble;

  /// No description provided for @bgKaaba.
  ///
  /// In en, this message translates to:
  /// **'The Kaaba'**
  String get bgKaaba;

  /// No description provided for @bgStars.
  ///
  /// In en, this message translates to:
  /// **'Night sky'**
  String get bgStars;

  /// No description provided for @bgLanterns.
  ///
  /// In en, this message translates to:
  /// **'Lanterns'**
  String get bgLanterns;

  /// No description provided for @bgDunes.
  ///
  /// In en, this message translates to:
  /// **'Dunes'**
  String get bgDunes;

  /// No description provided for @bgMist.
  ///
  /// In en, this message translates to:
  /// **'Misty hills'**
  String get bgMist;

  /// No description provided for @bgSea.
  ///
  /// In en, this message translates to:
  /// **'Sea'**
  String get bgSea;

  /// No description provided for @greetingCards.
  ///
  /// In en, this message translates to:
  /// **'Greeting cards'**
  String get greetingCards;

  /// No description provided for @greetingCardsHint.
  ///
  /// In en, this message translates to:
  /// **'For Ramadan, Eid, Hajj and Umrah'**
  String get greetingCardsHint;

  /// No description provided for @greetingMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get greetingMessage;

  /// No description provided for @greetingFrom.
  ///
  /// In en, this message translates to:
  /// **'Your name (optional)'**
  String get greetingFrom;

  /// No description provided for @greetingOther.
  ///
  /// In en, this message translates to:
  /// **'Another message'**
  String get greetingOther;

  /// No description provided for @greetingFriday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get greetingFriday;

  /// No description provided for @greetingThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get greetingThanks;

  /// No description provided for @greetRamadan1.
  ///
  /// In en, this message translates to:
  /// **'May Allah bring us to Ramadan in good health, and accept our fasting and our prayers.'**
  String get greetRamadan1;

  /// No description provided for @greetRamadan2.
  ///
  /// In en, this message translates to:
  /// **'A blessed Ramadan to you and your family.'**
  String get greetRamadan2;

  /// No description provided for @greetEid.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept from us and from you.'**
  String get greetEid;

  /// No description provided for @greetEidFitr2.
  ///
  /// In en, this message translates to:
  /// **'A happy Eid to you and your family. May your joy last.'**
  String get greetEidFitr2;

  /// No description provided for @greetEidAdha2.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept your sacrifice and your good deeds.'**
  String get greetEidAdha2;

  /// No description provided for @greetHajj1.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept your Hajj, forgive you and bring you home safely.'**
  String get greetHajj1;

  /// No description provided for @greetHajj2.
  ///
  /// In en, this message translates to:
  /// **'Remember us in your duas on the day of Arafah.'**
  String get greetHajj2;

  /// No description provided for @greetUmrah1.
  ///
  /// In en, this message translates to:
  /// **'May Allah accept your Umrah and bring you back to His House again.'**
  String get greetUmrah1;

  /// No description provided for @greetUmrah2.
  ///
  /// In en, this message translates to:
  /// **'Remember us in your duas at the Kaaba.'**
  String get greetUmrah2;

  /// No description provided for @greetFriday1.
  ///
  /// In en, this message translates to:
  /// **'Send many blessings on the Prophet ﷺ today.'**
  String get greetFriday1;

  /// No description provided for @greetFriday2.
  ///
  /// In en, this message translates to:
  /// **'Today has an hour when duas are answered. Remember us in yours.'**
  String get greetFriday2;

  /// No description provided for @greetThanks1.
  ///
  /// In en, this message translates to:
  /// **'May Allah reward you with good.'**
  String get greetThanks1;

  /// No description provided for @greetThanks2.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your kindness. May Allah bless you and your family.'**
  String get greetThanks2;

  /// No description provided for @azanAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Azan & Prayer Alerts'**
  String get azanAlertsTitle;

  /// No description provided for @azanAlertsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'100% offline Azan alarms & pre-prayer reminders calculated on-device.'**
  String get azanAlertsSubtitle;

  /// No description provided for @azanMasterToggle.
  ///
  /// In en, this message translates to:
  /// **'Enable Azan at Prayer Times'**
  String get azanMasterToggle;

  /// No description provided for @azanPrayersLabel.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get azanPrayersLabel;

  /// No description provided for @prePrayerReminder.
  ///
  /// In en, this message translates to:
  /// **'Remind Before Next Prayer'**
  String get prePrayerReminder;

  /// No description provided for @prePrayerOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get prePrayerOff;

  /// No description provided for @prePrayerMins.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String prePrayerMins(int minutes);

  /// No description provided for @muadhinVoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Azan Voice (Muadhin)'**
  String get muadhinVoiceLabel;

  /// No description provided for @muadhinMakkah.
  ///
  /// In en, this message translates to:
  /// **'Makkah · Sheikh Ali Mulla'**
  String get muadhinMakkah;

  /// No description provided for @muadhinMadinah.
  ///
  /// In en, this message translates to:
  /// **'Madinah · Sheikh Essam Bukhari'**
  String get muadhinMadinah;

  /// No description provided for @muadhinAlafasy.
  ///
  /// In en, this message translates to:
  /// **'Sheikh Mishary Alafasy'**
  String get muadhinAlafasy;

  /// No description provided for @muadhinAbdulBasit.
  ///
  /// In en, this message translates to:
  /// **'Sheikh Abdul Basit'**
  String get muadhinAbdulBasit;

  /// No description provided for @muadhinRifat.
  ///
  /// In en, this message translates to:
  /// **'Sheikh Muhammad Rifat'**
  String get muadhinRifat;

  /// No description provided for @previewAzan.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewAzan;

  /// No description provided for @stopAzan.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopAzan;

  /// No description provided for @testAzanBtn.
  ///
  /// In en, this message translates to:
  /// **'Test Azan'**
  String get testAzanBtn;

  /// No description provided for @azanTestStarted.
  ///
  /// In en, this message translates to:
  /// **'Playing Azan test… tap Stop in the notification to silence.'**
  String get azanTestStarted;

  /// No description provided for @azanTestStartedIphone.
  ///
  /// In en, this message translates to:
  /// **'The azan alert comes in 5 seconds. Lock your phone to try it as it will be.'**
  String get azanTestStartedIphone;

  /// No description provided for @azanIphoneNote.
  ///
  /// In en, this message translates to:
  /// **'On iPhone, the alert plays the start of the azan, because Apple limits alert sounds to 30 seconds. Tap the alert to hear the full azan. Open Rafik every few days so that the alerts continue.'**
  String get azanIphoneNote;

  /// No description provided for @trackerTitle.
  ///
  /// In en, this message translates to:
  /// **'My prayers'**
  String get trackerTitle;

  /// No description provided for @trackerHint.
  ///
  /// In en, this message translates to:
  /// **'Touch a prayer once you have prayed it'**
  String get trackerHint;

  /// No description provided for @trackerPrivate.
  ///
  /// In en, this message translates to:
  /// **'Kept only on this phone.'**
  String get trackerPrivate;

  /// No description provided for @trackerPrayed.
  ///
  /// In en, this message translates to:
  /// **'Prayed'**
  String get trackerPrayed;

  /// No description provided for @trackerMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get trackerMissed;

  /// No description provided for @trackerNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet time'**
  String get trackerNotYet;

  /// No description provided for @trackerNotRequired.
  ///
  /// In en, this message translates to:
  /// **'Not required'**
  String get trackerNotRequired;

  /// No description provided for @trackerNotMarked.
  ///
  /// In en, this message translates to:
  /// **'Not marked'**
  String get trackerNotMarked;

  /// No description provided for @trackerDayOff.
  ///
  /// In en, this message translates to:
  /// **'Prayer is not required of me on this day'**
  String get trackerDayOff;

  /// No description provided for @trackerDayOffHint.
  ///
  /// In en, this message translates to:
  /// **'For example during menstruation. The rest of the day\'s prayers are not added to make up.'**
  String get trackerDayOffHint;

  /// No description provided for @trackerPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get trackerPreviousWeek;

  /// No description provided for @trackerNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get trackerNextWeek;

  /// No description provided for @qadaTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayers to make up'**
  String get qadaTitle;

  /// No description provided for @qadaEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing now. A prayer you mark as missed is added here.'**
  String get qadaEmpty;

  /// No description provided for @qadaMadeUp.
  ///
  /// In en, this message translates to:
  /// **'Made up one'**
  String get qadaMadeUp;

  /// No description provided for @qadaAddPeriod.
  ///
  /// In en, this message translates to:
  /// **'Add a period'**
  String get qadaAddPeriod;

  /// No description provided for @qadaAddPeriodHint.
  ///
  /// In en, this message translates to:
  /// **'How many days? Each day adds one of each of the five prayers. A Hijri year has about 354 days.'**
  String get qadaAddPeriodHint;

  /// No description provided for @qadaCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct the number'**
  String get qadaCorrect;

  /// No description provided for @qadaAdvice.
  ///
  /// In en, this message translates to:
  /// **'Scholars differ on making up the prayers of a long period. Ask a scholar about your own case.'**
  String get qadaAdvice;

  /// No description provided for @hijriCalendar.
  ///
  /// In en, this message translates to:
  /// **'Hijri calendar'**
  String get hijriCalendar;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarPreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPreviousMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @calendarFast.
  ///
  /// In en, this message translates to:
  /// **'Recommended fast'**
  String get calendarFast;

  /// No description provided for @calendarOccasion.
  ///
  /// In en, this message translates to:
  /// **'Occasion'**
  String get calendarOccasion;

  /// No description provided for @calendarComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get calendarComingUp;

  /// No description provided for @calendarTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get calendarTomorrow;

  /// No description provided for @calendarInDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{In {n} day} other{In {n} days}}'**
  String calendarInDays(int n);

  /// No description provided for @calendarCorrection.
  ///
  /// In en, this message translates to:
  /// **'Correct the Hijri date'**
  String get calendarCorrection;

  /// No description provided for @calendarDayForward.
  ///
  /// In en, this message translates to:
  /// **'Move the date one day on'**
  String get calendarDayForward;

  /// No description provided for @calendarDayBack.
  ///
  /// In en, this message translates to:
  /// **'Move the date one day back'**
  String get calendarDayBack;

  /// No description provided for @sourceMuslim.
  ///
  /// In en, this message translates to:
  /// **'Sahih Muslim {n}'**
  String sourceMuslim(int n);

  /// No description provided for @sourceBukhari.
  ///
  /// In en, this message translates to:
  /// **'Sahih al-Bukhari {n}'**
  String sourceBukhari(int n);

  /// No description provided for @sourceTirmidhi.
  ///
  /// In en, this message translates to:
  /// **'Jami\' at-Tirmidhi {n}'**
  String sourceTirmidhi(int n);

  /// No description provided for @dayNewYear.
  ///
  /// In en, this message translates to:
  /// **'Hijri new year'**
  String get dayNewYear;

  /// No description provided for @dayNewYearNote.
  ///
  /// In en, this message translates to:
  /// **'The first day of the Hijri year.'**
  String get dayNewYearNote;

  /// No description provided for @dayTasua.
  ///
  /// In en, this message translates to:
  /// **'Tasu\'a'**
  String get dayTasua;

  /// No description provided for @dayTasuaNote.
  ///
  /// In en, this message translates to:
  /// **'The Prophet ﷺ intended to fast the 9th in the year to come.'**
  String get dayTasuaNote;

  /// No description provided for @dayAshura.
  ///
  /// In en, this message translates to:
  /// **'Ashura'**
  String get dayAshura;

  /// No description provided for @dayAshuraNote.
  ///
  /// In en, this message translates to:
  /// **'Fasting it is hoped to wipe out the sins of the year before.'**
  String get dayAshuraNote;

  /// No description provided for @dayRamadanNote.
  ///
  /// In en, this message translates to:
  /// **'The month of fasting.'**
  String get dayRamadanNote;

  /// No description provided for @dayLastTen.
  ///
  /// In en, this message translates to:
  /// **'Last ten nights of Ramadan'**
  String get dayLastTen;

  /// No description provided for @dayLastTenNote.
  ///
  /// In en, this message translates to:
  /// **'The Night of Qadr is sought in them. The first begins on the evening of the 20th.'**
  String get dayLastTenNote;

  /// No description provided for @dayEidFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Fitr'**
  String get dayEidFitr;

  /// No description provided for @dayEidNote.
  ///
  /// In en, this message translates to:
  /// **'Fasting is not allowed on the day of Eid.'**
  String get dayEidNote;

  /// No description provided for @daySixShawwal.
  ///
  /// In en, this message translates to:
  /// **'Six days of Shawwal'**
  String get daySixShawwal;

  /// No description provided for @daySixShawwalNote.
  ///
  /// In en, this message translates to:
  /// **'Whoever fasts Ramadan and follows it with six days of Shawwal is as if they fasted always. They need not be in a row.'**
  String get daySixShawwalNote;

  /// No description provided for @dayDhulHijjah.
  ///
  /// In en, this message translates to:
  /// **'First ten days of Dhu al-Hijjah'**
  String get dayDhulHijjah;

  /// No description provided for @dayDhulHijjahNote.
  ///
  /// In en, this message translates to:
  /// **'Good deeds in them are better than on any other days.'**
  String get dayDhulHijjahNote;

  /// No description provided for @dayTarwiyah.
  ///
  /// In en, this message translates to:
  /// **'Day of Tarwiyah'**
  String get dayTarwiyah;

  /// No description provided for @dayTarwiyahNote.
  ///
  /// In en, this message translates to:
  /// **'Pilgrims go to Mina.'**
  String get dayTarwiyahNote;

  /// No description provided for @dayArafah.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah'**
  String get dayArafah;

  /// No description provided for @dayArafahNote.
  ///
  /// In en, this message translates to:
  /// **'Fasting it is hoped to wipe out the sins of the year before and the year after. The Prophet ﷺ did not fast it while standing at Arafah.'**
  String get dayArafahNote;

  /// No description provided for @dayEidAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Adha'**
  String get dayEidAdha;

  /// No description provided for @dayTashriq.
  ///
  /// In en, this message translates to:
  /// **'Days of Tashriq'**
  String get dayTashriq;

  /// No description provided for @dayTashriqNote.
  ///
  /// In en, this message translates to:
  /// **'Days of eating and drinking. Only a pilgrim who has no sacrificial animal may fast them.'**
  String get dayTashriqNote;

  /// No description provided for @fastWeekly.
  ///
  /// In en, this message translates to:
  /// **'Mondays and Thursdays'**
  String get fastWeekly;

  /// No description provided for @fastWeeklyNote.
  ///
  /// In en, this message translates to:
  /// **'The Prophet ﷺ used to seek out fasting on Mondays and Thursdays.'**
  String get fastWeeklyNote;

  /// No description provided for @fastWhite.
  ///
  /// In en, this message translates to:
  /// **'White days'**
  String get fastWhite;

  /// No description provided for @fastWhiteNote.
  ///
  /// In en, this message translates to:
  /// **'The 13th, 14th and 15th of the Hijri month.'**
  String get fastWhiteNote;

  /// No description provided for @fastSpecial.
  ///
  /// In en, this message translates to:
  /// **'Arafah, Ashura and Shawwal'**
  String get fastSpecial;

  /// No description provided for @fastSpecialNote.
  ///
  /// In en, this message translates to:
  /// **'Before Arafah, Tasu\'a and Ashura, and on the evening of Eid al-Fitr for the six days.'**
  String get fastSpecialNote;

  /// No description provided for @fastReminders.
  ///
  /// In en, this message translates to:
  /// **'Fasting reminders'**
  String get fastReminders;

  /// No description provided for @fastRemindersHint.
  ///
  /// In en, this message translates to:
  /// **'On the evening before, so you can intend the fast and plan suhoor.'**
  String get fastRemindersHint;

  /// No description provided for @fastRemindersPhone.
  ///
  /// In en, this message translates to:
  /// **'Reminders arrive in the Android app.'**
  String get fastRemindersPhone;

  /// No description provided for @fastReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get fastReminderTime;

  /// No description provided for @khatmaDailyReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily Khatma Reminder'**
  String get khatmaDailyReminder;

  /// No description provided for @khatmaReminderHint.
  ///
  /// In en, this message translates to:
  /// **'Reminds you of today\'s Quran target if not completed yet.'**
  String get khatmaReminderHint;

  /// No description provided for @khatmaRemainingJuz.
  ///
  /// In en, this message translates to:
  /// **'{juz} Juz'**
  String khatmaRemainingJuz(Object juz);

  /// No description provided for @shareAppBtn.
  ///
  /// In en, this message translates to:
  /// **'Share Rafik with Others'**
  String get shareAppBtn;

  /// No description provided for @shareAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share this free, ad-free offline companion with family & friends.'**
  String get shareAppSubtitle;

  /// No description provided for @shareAppMessage.
  ///
  /// In en, this message translates to:
  /// **'Try Rafik: Daily, Umrah & Hajj (100% free & offline) — Holy Quran, Khatma, {count} Duas, Prayer Times, Azan & Pilgrim Guide:\nAndroid: https://play.google.com/store/apps/details?id=com.umrahduas.umrah_duas\nWeb: https://umrah-duas-companion.web.app'**
  String shareAppMessage(int count);

  /// No description provided for @shareAppCopied.
  ///
  /// In en, this message translates to:
  /// **'App invitation & links copied to clipboard ✓'**
  String get shareAppCopied;

  /// No description provided for @sectionAfterPrayerAdhkar.
  ///
  /// In en, this message translates to:
  /// **'After-Prayer Adhkar'**
  String get sectionAfterPrayerAdhkar;

  /// No description provided for @afterPrayerPill.
  ///
  /// In en, this message translates to:
  /// **'After Prayer'**
  String get afterPrayerPill;

  /// No description provided for @afterPrayerSwitched.
  ///
  /// In en, this message translates to:
  /// **'After-Prayer Adhkar (Khatimat al-Salah) selected'**
  String get afterPrayerSwitched;

  /// No description provided for @guideNextStop.
  ///
  /// In en, this message translates to:
  /// **'Next Stop'**
  String get guideNextStop;

  /// No description provided for @guidePrevStop.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get guidePrevStop;

  /// No description provided for @guideDoneNext.
  ///
  /// In en, this message translates to:
  /// **'Done · Next Stop'**
  String get guideDoneNext;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navPilgrimage.
  ///
  /// In en, this message translates to:
  /// **'Pilgrimage'**
  String get navPilgrimage;

  /// No description provided for @navPrayer.
  ///
  /// In en, this message translates to:
  /// **'Prayer'**
  String get navPrayer;

  /// No description provided for @umrahHajjTitle.
  ///
  /// In en, this message translates to:
  /// **'Umrah & Hajj'**
  String get umrahHajjTitle;

  /// No description provided for @prayerQiblaTitle.
  ///
  /// In en, this message translates to:
  /// **'Prayer & Qibla'**
  String get prayerQiblaTitle;

  /// No description provided for @hajjLabel.
  ///
  /// In en, this message translates to:
  /// **'Hajj'**
  String get hajjLabel;

  /// No description provided for @stepsDone.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} done'**
  String stepsDone(Object done, Object total);

  /// No description provided for @inHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {h} h {m} min'**
  String inHoursMinutes(Object h, Object m);

  /// No description provided for @inMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {m} min'**
  String inMinutes(Object m);

  /// No description provided for @forRightNow.
  ///
  /// In en, this message translates to:
  /// **'For right now'**
  String get forRightNow;

  /// No description provided for @adhkarCount.
  ///
  /// In en, this message translates to:
  /// **'{n} adhkar'**
  String adhkarCount(Object n);

  /// No description provided for @startAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startAdhkar;

  /// No description provided for @guidePromoTitle.
  ///
  /// In en, this message translates to:
  /// **'Umrah and Hajj, step by step'**
  String get guidePromoTitle;

  /// No description provided for @guidePromoBody.
  ///
  /// In en, this message translates to:
  /// **'Each stop with its dua, offline'**
  String get guidePromoBody;

  /// No description provided for @yourNextStep.
  ///
  /// In en, this message translates to:
  /// **'Your next step'**
  String get yourNextStep;

  /// No description provided for @tasbihTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get tasbihTitle;

  /// No description provided for @tasbihToday.
  ///
  /// In en, this message translates to:
  /// **'Today: {n}'**
  String tasbihToday(Object n);

  /// No description provided for @tasbihTap.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere here to count'**
  String get tasbihTap;

  /// No description provided for @tasbihTarget.
  ///
  /// In en, this message translates to:
  /// **'Round of'**
  String get tasbihTarget;

  /// No description provided for @tasbihNoTarget.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get tasbihNoTarget;

  /// No description provided for @tasbihRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds: {n}'**
  String tasbihRounds(Object n);

  /// No description provided for @tasbihResetQuestion.
  ///
  /// In en, this message translates to:
  /// **'Set this phrase\'s count for today back to zero?'**
  String get tasbihResetQuestion;

  /// No description provided for @qiblaBearingShort.
  ///
  /// In en, this message translates to:
  /// **'{degrees}° {direction}'**
  String qiblaBearingShort(Object degrees, Object direction);

  /// No description provided for @adjustTimes.
  ///
  /// In en, this message translates to:
  /// **'Adjust times'**
  String get adjustTimes;

  /// No description provided for @adjustTimesHint.
  ///
  /// In en, this message translates to:
  /// **'Match your mosque\'s timetable by moving a prayer a few minutes earlier or later. The azan, reminders and widget follow these times. Kept for the city you are in.'**
  String get adjustTimesHint;

  /// No description provided for @minutesEarlier.
  ///
  /// In en, this message translates to:
  /// **'1 minute earlier'**
  String get minutesEarlier;

  /// No description provided for @minutesLater.
  ///
  /// In en, this message translates to:
  /// **'1 minute later'**
  String get minutesLater;

  /// No description provided for @minutesSigned.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesSigned(Object n);

  /// No description provided for @adjustReset.
  ///
  /// In en, this message translates to:
  /// **'Set all to zero'**
  String get adjustReset;

  /// No description provided for @setLocation.
  ///
  /// In en, this message translates to:
  /// **'Set your location'**
  String get setLocation;

  /// No description provided for @setLocationHint.
  ///
  /// In en, this message translates to:
  /// **'These are the times for Makkah.'**
  String get setLocationHint;

  /// No description provided for @sebhaCustomize.
  ///
  /// In en, this message translates to:
  /// **'Sebha style'**
  String get sebhaCustomize;

  /// No description provided for @sebhaShape.
  ///
  /// In en, this message translates to:
  /// **'Bead shape'**
  String get sebhaShape;

  /// No description provided for @sebhaColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get sebhaColor;

  /// No description provided for @sebhaRound.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get sebhaRound;

  /// No description provided for @sebhaOval.
  ///
  /// In en, this message translates to:
  /// **'Oval'**
  String get sebhaOval;

  /// No description provided for @sebhaFaceted.
  ///
  /// In en, this message translates to:
  /// **'Faceted'**
  String get sebhaFaceted;

  /// No description provided for @sebhaWood.
  ///
  /// In en, this message translates to:
  /// **'Olive wood'**
  String get sebhaWood;

  /// No description provided for @sebhaAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get sebhaAmber;

  /// No description provided for @sebhaCarnelian.
  ///
  /// In en, this message translates to:
  /// **'Carnelian'**
  String get sebhaCarnelian;

  /// No description provided for @sebhaEmerald.
  ///
  /// In en, this message translates to:
  /// **'Emerald'**
  String get sebhaEmerald;

  /// No description provided for @sebhaOnyx.
  ///
  /// In en, this message translates to:
  /// **'Onyx'**
  String get sebhaOnyx;

  /// No description provided for @sebhaPearl.
  ///
  /// In en, this message translates to:
  /// **'Pearl'**
  String get sebhaPearl;

  /// No description provided for @findDoor.
  ///
  /// In en, this message translates to:
  /// **'Nearest door'**
  String get findDoor;

  /// No description provided for @placesToVisit.
  ///
  /// In en, this message translates to:
  /// **'Places to visit'**
  String get placesToVisit;

  /// No description provided for @cityMakkah.
  ///
  /// In en, this message translates to:
  /// **'Makkah'**
  String get cityMakkah;

  /// No description provided for @cityMadinah.
  ///
  /// In en, this message translates to:
  /// **'Madinah'**
  String get cityMadinah;

  /// No description provided for @haramName.
  ///
  /// In en, this message translates to:
  /// **'Masjid al-Haram'**
  String get haramName;

  /// No description provided for @nabawiName.
  ///
  /// In en, this message translates to:
  /// **'The Prophet\'s Mosque'**
  String get nabawiName;

  /// No description provided for @gateNumber.
  ///
  /// In en, this message translates to:
  /// **'Gate {number}'**
  String gateNumber(Object number);

  /// No description provided for @womenEntrance.
  ///
  /// In en, this message translates to:
  /// **'Women\'s entrance'**
  String get womenEntrance;

  /// No description provided for @allDoors.
  ///
  /// In en, this message translates to:
  /// **'All doors'**
  String get allDoors;

  /// No description provided for @otherDoorsNearby.
  ///
  /// In en, this message translates to:
  /// **'Also near you'**
  String get otherDoorsNearby;

  /// No description provided for @rawdahTitle.
  ///
  /// In en, this message translates to:
  /// **'Al-Rawdah'**
  String get rawdahTitle;

  /// No description provided for @rawdahHint.
  ///
  /// In en, this message translates to:
  /// **'Entry needs a Nusuk permit. Men and women have separate times and entrances.'**
  String get rawdahHint;

  /// No description provided for @farFromMosque.
  ///
  /// In en, this message translates to:
  /// **'You are not near this mosque yet.'**
  String get farFromMosque;

  /// No description provided for @noDoorData.
  ///
  /// In en, this message translates to:
  /// **'Door positions for this mosque are not in the app yet.'**
  String get noDoorData;

  /// No description provided for @weakGpsHint.
  ///
  /// In en, this message translates to:
  /// **'GPS is weak here. Check the number on the door.'**
  String get weakGpsHint;

  /// No description provided for @doorsHint.
  ///
  /// In en, this message translates to:
  /// **'Works without internet. Your location stays on this phone.'**
  String get doorsHint;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @mapLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Map link copied'**
  String get mapLinkCopied;

  /// No description provided for @placesHint.
  ///
  /// In en, this message translates to:
  /// **'Check access and visiting times before you go.'**
  String get placesHint;

  /// No description provided for @todayDoorDetail.
  ///
  /// In en, this message translates to:
  /// **'Gates and Rawdah'**
  String get todayDoorDetail;

  /// No description provided for @todayPlacesDetail.
  ///
  /// In en, this message translates to:
  /// **'Makkah and Madinah'**
  String get todayPlacesDetail;

  /// No description provided for @mapDataCredit.
  ///
  /// In en, this message translates to:
  /// **'Map data © OpenStreetMap contributors, Overture Maps Foundation'**
  String get mapDataCredit;

  /// No description provided for @walkingDirections.
  ///
  /// In en, this message translates to:
  /// **'Walking directions in Maps'**
  String get walkingDirections;

  /// No description provided for @courtyardGate.
  ///
  /// In en, this message translates to:
  /// **'Courtyard gate'**
  String get courtyardGate;

  /// No description provided for @lostCard.
  ///
  /// In en, this message translates to:
  /// **'I\'m lost'**
  String get lostCard;

  /// No description provided for @lostCardHint.
  ///
  /// In en, this message translates to:
  /// **'Arabic card with your hotel and contacts'**
  String get lostCardHint;

  /// No description provided for @lostCardMeaning.
  ///
  /// In en, this message translates to:
  /// **'It says: I have lost my way. Please help me.'**
  String get lostCardMeaning;

  /// No description provided for @lostCardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add your hotel and a contact, so a helper knows where to take you and whom to call.'**
  String get lostCardEmpty;

  /// No description provided for @lostCardFill.
  ///
  /// In en, this message translates to:
  /// **'Fill in the card'**
  String get lostCardFill;

  /// No description provided for @lostCardEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit the card'**
  String get lostCardEdit;

  /// No description provided for @lostCardEditHint.
  ///
  /// In en, this message translates to:
  /// **'The people who help you will read this. If you can, copy the hotel\'s name and address in Arabic from its own card. Leave out your room number.'**
  String get lostCardEditHint;

  /// No description provided for @lostCardHotel.
  ///
  /// In en, this message translates to:
  /// **'Hotel name'**
  String get lostCardHotel;

  /// No description provided for @lostCardAddress.
  ///
  /// In en, this message translates to:
  /// **'Hotel address or nearest landmark'**
  String get lostCardAddress;

  /// No description provided for @lostCardHotelPhone.
  ///
  /// In en, this message translates to:
  /// **'Hotel phone'**
  String get lostCardHotelPhone;

  /// No description provided for @lostCardGroup.
  ///
  /// In en, this message translates to:
  /// **'Group or campaign name'**
  String get lostCardGroup;

  /// No description provided for @lostCardName.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get lostCardName;

  /// No description provided for @lostCardMapHint.
  ///
  /// In en, this message translates to:
  /// **'To add a map button to the card, save your hotel in Way back while you are at its entrance.'**
  String get lostCardMapHint;

  /// No description provided for @lostCardShow.
  ///
  /// In en, this message translates to:
  /// **'Show the card'**
  String get lostCardShow;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup file'**
  String get backupTitle;

  /// No description provided for @backupHint.
  ///
  /// In en, this message translates to:
  /// **'Moving to a new phone? Save your contacts, hotel, khatma, saved duas and settings to a file, then restore it there. The file can be read by anyone who has it, so keep it private.'**
  String get backupHint;

  /// No description provided for @backupSave.
  ///
  /// In en, this message translates to:
  /// **'Save backup'**
  String get backupSave;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestore;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get backupSaved;

  /// No description provided for @backupSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup was not saved. Choose another folder and try again.'**
  String get backupSaveFailed;

  /// No description provided for @backupRestoreQuestion.
  ///
  /// In en, this message translates to:
  /// **'Restore the backup from {date}? It replaces your contacts, progress and settings on this phone.'**
  String backupRestoreQuestion(String date);

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get backupRestored;

  /// No description provided for @backupNotValid.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Rafik backup, or it is damaged. Nothing was changed.'**
  String get backupNotValid;

  /// No description provided for @backupTooNew.
  ///
  /// In en, this message translates to:
  /// **'This backup is from a newer version of Rafik. Update the app, then restore it.'**
  String get backupTooNew;

  /// No description provided for @backupRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'The backup could not be restored. Your data is as it was.'**
  String get backupRestoreFailed;

  /// No description provided for @guidanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Rules and guidance'**
  String get guidanceTitle;

  /// No description provided for @guidanceDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft, not yet checked by a scholar'**
  String get guidanceDraft;

  /// No description provided for @guidanceDraftBody.
  ///
  /// In en, this message translates to:
  /// **'Do not rely on this. The published app hides it until a qualified reviewer approves it.'**
  String get guidanceDraftBody;

  /// No description provided for @guidanceAvoid.
  ///
  /// In en, this message translates to:
  /// **'Avoid'**
  String get guidanceAvoid;

  /// No description provided for @guidanceDiffer.
  ///
  /// In en, this message translates to:
  /// **'Scholars differ'**
  String get guidanceDiffer;

  /// No description provided for @guidanceMistake.
  ///
  /// In en, this message translates to:
  /// **'Mistake'**
  String get guidanceMistake;

  /// No description provided for @guidanceInstead.
  ///
  /// In en, this message translates to:
  /// **'Instead'**
  String get guidanceInstead;

  /// No description provided for @guidanceSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get guidanceSources;

  /// No description provided for @guidanceAskScholar.
  ///
  /// In en, this message translates to:
  /// **'This is general guidance. For your own case, ask a scholar or your group\'s guide.'**
  String get guidanceAskScholar;

  /// No description provided for @guidanceLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied'**
  String get guidanceLinkCopied;

  /// No description provided for @hajjTypeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which Hajj are you doing?'**
  String get hajjTypeQuestion;

  /// No description provided for @hajjTypeCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare the three kinds'**
  String get hajjTypeCompare;

  /// No description provided for @drawingReplay.
  ///
  /// In en, this message translates to:
  /// **'Touch the drawing to see the walk again'**
  String get drawingReplay;

  /// No description provided for @sectionSleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sectionSleep;

  /// No description provided for @sectionTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get sectionTravel;

  /// No description provided for @sectionFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get sectionFood;

  /// No description provided for @sectionFasting.
  ///
  /// In en, this message translates to:
  /// **'Suhoor & iftar'**
  String get sectionFasting;

  /// No description provided for @duaMomentSuhoor.
  ///
  /// In en, this message translates to:
  /// **'Suhoor time'**
  String get duaMomentSuhoor;

  /// No description provided for @duaMomentIftar.
  ///
  /// In en, this message translates to:
  /// **'Breaking the fast'**
  String get duaMomentIftar;

  /// No description provided for @duaMomentSleep.
  ///
  /// In en, this message translates to:
  /// **'Before you sleep'**
  String get duaMomentSleep;

  /// No description provided for @duaDailyAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Daily adhkar'**
  String get duaDailyAdhkar;

  /// No description provided for @duaTimes.
  ///
  /// In en, this message translates to:
  /// **'Through your day'**
  String get duaTimes;

  /// No description provided for @duaGroupWorship.
  ///
  /// In en, this message translates to:
  /// **'Umrah, Quran and Sunnah'**
  String get duaGroupWorship;

  /// No description provided for @duaGroupPeople.
  ///
  /// In en, this message translates to:
  /// **'Pray for others'**
  String get duaGroupPeople;

  /// No description provided for @duaCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, one{1 dua} other{{n} duas}}'**
  String duaCount(int n);

  /// No description provided for @duaContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue where you stopped'**
  String get duaContinue;

  /// No description provided for @duaAllSections.
  ///
  /// In en, this message translates to:
  /// **'All duas'**
  String get duaAllSections;

  /// No description provided for @duaList.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get duaList;

  /// No description provided for @duaAbout.
  ///
  /// In en, this message translates to:
  /// **'About this dua'**
  String get duaAbout;

  /// No description provided for @duaAboutSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get duaAboutSource;

  /// No description provided for @duaWasiyyaHint.
  ///
  /// In en, this message translates to:
  /// **'Duas that family and friends asked you to make'**
  String get duaWasiyyaHint;

  /// No description provided for @duaRamadanLink.
  ///
  /// In en, this message translates to:
  /// **'Duas for suhoor and iftar'**
  String get duaRamadanLink;

  /// No description provided for @sourceAdapted.
  ///
  /// In en, this message translates to:
  /// **'Adapted'**
  String get sourceAdapted;

  /// No description provided for @sourceWeak.
  ///
  /// In en, this message translates to:
  /// **'weak chain'**
  String get sourceWeak;

  /// No description provided for @tafsir.
  ///
  /// In en, this message translates to:
  /// **'Tafsir'**
  String get tafsir;

  /// No description provided for @tafsirRead.
  ///
  /// In en, this message translates to:
  /// **'Read the explanation of this ayah'**
  String get tafsirRead;

  /// No description provided for @tafsirChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a tafsir'**
  String get tafsirChoose;

  /// No description provided for @tafsirOtherLanguage.
  ///
  /// In en, this message translates to:
  /// **'There is no tafsir in your language yet that apps may publish. This one is in another language: {language}. You can choose a different one.'**
  String tafsirOtherLanguage(Object language);

  /// No description provided for @tafsirSharedText.
  ///
  /// In en, this message translates to:
  /// **'This tafsir has no separate text for this ayah. Shown here is its text for {ayah}.'**
  String tafsirSharedText(Object ayah);

  /// No description provided for @tafsirMissing.
  ///
  /// In en, this message translates to:
  /// **'The tafsir could not be opened.'**
  String get tafsirMissing;

  /// No description provided for @wordMeanings.
  ///
  /// In en, this message translates to:
  /// **'Word meanings'**
  String get wordMeanings;

  /// No description provided for @previousAyah.
  ///
  /// In en, this message translates to:
  /// **'Previous ayah'**
  String get previousAyah;

  /// No description provided for @nextAyah.
  ///
  /// In en, this message translates to:
  /// **'Next ayah'**
  String get nextAyah;

  /// No description provided for @sourceVersion.
  ///
  /// In en, this message translates to:
  /// **'{site}, version {version}'**
  String sourceVersion(Object site, Object version);

  /// No description provided for @namesTitle.
  ///
  /// In en, this message translates to:
  /// **'The 99 Names of Allah'**
  String get namesTitle;

  /// No description provided for @namesHint.
  ///
  /// In en, this message translates to:
  /// **'What they mean and where they are in the Quran'**
  String get namesHint;

  /// No description provided for @namesListNote.
  ///
  /// In en, this message translates to:
  /// **'This list is the one in Jami at-Tirmidhi (3507). Hadith scholars hold that a narrator gathered it, so other lists differ.'**
  String get namesListNote;

  /// No description provided for @hadithTitle.
  ///
  /// In en, this message translates to:
  /// **'Hadith library'**
  String get hadithTitle;

  /// No description provided for @hadithHint.
  ///
  /// In en, this message translates to:
  /// **'Hadiths by topic, with explanations'**
  String get hadithHint;

  /// No description provided for @hadithSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved hadiths'**
  String get hadithSaved;

  /// No description provided for @hadithSave.
  ///
  /// In en, this message translates to:
  /// **'Save hadith'**
  String get hadithSave;

  /// No description provided for @hadithUnsave.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get hadithUnsave;

  /// No description provided for @hadithExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get hadithExplanation;

  /// No description provided for @hadithLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons from the hadith'**
  String get hadithLessons;

  /// No description provided for @hadithOtherLanguage.
  ///
  /// In en, this message translates to:
  /// **'This hadith has no translation in your language yet, so it is shown in Arabic.'**
  String get hadithOtherLanguage;

  /// No description provided for @hadithMissing.
  ///
  /// In en, this message translates to:
  /// **'The hadiths could not be opened.'**
  String get hadithMissing;

  /// No description provided for @nameInAyah.
  ///
  /// In en, this message translates to:
  /// **'In the Quran'**
  String get nameInAyah;

  /// No description provided for @nameSenseInAyah.
  ///
  /// In en, this message translates to:
  /// **'Its meaning in the Quran'**
  String get nameSenseInAyah;

  /// No description provided for @nameInHadith.
  ///
  /// In en, this message translates to:
  /// **'In a hadith'**
  String get nameInHadith;

  /// No description provided for @nameOnlyInList.
  ///
  /// In en, this message translates to:
  /// **'We found no ayah for this name; it comes from the list.'**
  String get nameOnlyInList;

  /// No description provided for @openAyah.
  ///
  /// In en, this message translates to:
  /// **'Open the ayah'**
  String get openAyah;

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Read and learn'**
  String get learnTitle;

  /// No description provided for @searchApp.
  ///
  /// In en, this message translates to:
  /// **'Search the whole app'**
  String get searchApp;

  /// No description provided for @searchAppHint.
  ///
  /// In en, this message translates to:
  /// **'An ayah, dua, hadith, rite or tool'**
  String get searchAppHint;

  /// No description provided for @searchInApp.
  ///
  /// In en, this message translates to:
  /// **'In the app'**
  String get searchInApp;

  /// No description provided for @searchAyat.
  ///
  /// In en, this message translates to:
  /// **'Ayat'**
  String get searchAyat;

  /// No description provided for @searchMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning of the Quran'**
  String get searchMeaning;

  /// No description provided for @searchGuide.
  ///
  /// In en, this message translates to:
  /// **'Rites and guidance'**
  String get searchGuide;

  /// No description provided for @searchShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all ({n})'**
  String searchShowAll(Object n);

  /// No description provided for @searchNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”'**
  String searchNothing(Object query);

  /// No description provided for @searchNothingHint.
  ///
  /// In en, this message translates to:
  /// **'Try a shorter word, or another one.'**
  String get searchNothingHint;

  /// No description provided for @reciterSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get reciterSearch;

  /// No description provided for @reciterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get reciterAll;

  /// No description provided for @reciterMurattal.
  ///
  /// In en, this message translates to:
  /// **'Murattal'**
  String get reciterMurattal;

  /// No description provided for @reciterMujawwad.
  ///
  /// In en, this message translates to:
  /// **'Mujawwad'**
  String get reciterMujawwad;

  /// No description provided for @reciterTeaching.
  ///
  /// In en, this message translates to:
  /// **'Teaching'**
  String get reciterTeaching;

  /// No description provided for @reciterYours.
  ///
  /// In en, this message translates to:
  /// **'Your reciter'**
  String get reciterYours;

  /// No description provided for @reciterFavourite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get reciterFavourite;

  /// No description provided for @reciterUnfavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get reciterUnfavourite;

  /// No description provided for @reciterNoFavourites.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet. Touch the star beside a reciter.'**
  String get reciterNoFavourites;

  /// No description provided for @reciterNotFound.
  ///
  /// In en, this message translates to:
  /// **'No reciter found.'**
  String get reciterNotFound;

  /// No description provided for @reciterNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet.'**
  String get reciterNothingSaved;

  /// No description provided for @reciterPlay.
  ///
  /// In en, this message translates to:
  /// **'Play {name}'**
  String reciterPlay(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bn',
    'en',
    'fr',
    'hi',
    'id',
    'ms',
    'tr',
    'ur',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'id':
      return AppLocalizationsId();
    case 'ms':
      return AppLocalizationsMs();
    case 'tr':
      return AppLocalizationsTr();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
