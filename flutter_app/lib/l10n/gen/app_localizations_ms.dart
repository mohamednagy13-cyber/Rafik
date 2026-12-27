// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get small => 'Kecil';

  @override
  String get middle => 'Tengah';

  @override
  String get aqabah => 'Aqabah';

  @override
  String get confirmReset => 'Sahkan set semula';

  @override
  String resetTheCurrentCounterOf(Object activeLapCount) {
    return 'Set semula pembilang semasa ($activeLapCount daripada 7)?';
  }

  @override
  String get cancel => 'Batal';

  @override
  String get reset => 'Set semula';

  @override
  String allahuAkbarPebbleOf7(Object before) {
    return 'Allahu Akbar — Batu $before daripada 7';
  }

  @override
  String countedLapOf7(Object before) {
    return 'Pusingan $before daripada 7 dikira';
  }

  @override
  String get undo => 'Buat asal';

  @override
  String get tawaf => 'Tawaf';

  @override
  String get saI => 'Saie';

  @override
  String get jamarat => 'Jamrah';

  @override
  String get completed => 'Selesai ✓';

  @override
  String get allahuAkbarTap => 'Allahu Akbar · Ketik';

  @override
  String get tapAfterEachLap => 'Ketik selepas setiap pusingan';

  @override
  String get undo2 => 'Buat asal';

  @override
  String get favorites => 'Kegemaran';

  @override
  String get translation => 'Terjemahan';

  @override
  String get nightMode => 'Mod malam';

  @override
  String get duas => 'Doa';

  @override
  String get umrah => 'Umrah';

  @override
  String get counter => 'Pembilang';

  @override
  String get qibla => 'Kiblat';

  @override
  String chooseDuaSection(int count) {
    return 'Pilih bahagian doa ($count)';
  }

  @override
  String get search => 'Cari';

  @override
  String saved(Object favoritesCount) {
    return 'Disimpan ($favoritesCount)';
  }

  @override
  String get wasiyya => 'Wasiat';

  @override
  String get prayerTimesQiblaUpdatedOffline =>
      'Waktu solat & kiblat dikemas kini luar talian daripada GPS anda ✓';

  @override
  String get locationServiceGpsIsOff =>
      'Perkhidmatan lokasi (GPS) dimatikan. Hidupkannya atau pilih bandar daripada senarai.';

  @override
  String get locationPermissionDeclinedYouCan =>
      'Kebenaran lokasi ditolak. Anda boleh memilih bandar sendiri.';

  @override
  String get locationPermissionIsBlockedIn =>
      'Kebenaran lokasi disekat dalam tetapan peranti. Pilih bandar atau benarkannya dalam tetapan.';

  @override
  String get gpsTimedOutIndoorsTry =>
      'GPS tamat masa di dalam bangunan. Cuba berhampiran tingkap atau pilih bandar daripada senarai.';

  @override
  String get couldNotReadGpsRight =>
      'GPS tidak dapat dibaca sekarang. Pastikan lokasi dihidupkan atau pilih bandar.';

  @override
  String get n100Offline => '100% luar talian';

  @override
  String get locating => 'Mencari lokasi...';

  @override
  String get useMyGps => 'Guna GPS saya';

  @override
  String get cityMethod => 'Bandar & kaedah';

  @override
  String get privacyFirstCoordinatesStayStrictly =>
      'Privasi diutamakan: koordinat kekal pada peranti anda dan tidak pernah dihantar ke mana-mana pelayan.';

  @override
  String get nextPrayer => 'Solat seterusnya';

  @override
  String get inLabel => 'Dalam';

  @override
  String get qiblaCompass => 'Kompas kiblat';

  @override
  String get nearTheKaaba => 'Berhampiran Kaabah';

  @override
  String get youAreInMakkahMay =>
      'Anda berada di Makkah — semoga Allah menerima umrah anda';

  @override
  String get alignedWithTheQibla => 'Anda menghadap kiblat ✓';

  @override
  String turnRight(Object deltaToQibla) {
    return 'Pusing kanan $deltaToQibla°';
  }

  @override
  String turnLeft(Object deltaToQibla) {
    return 'Pusing kiri $deltaToQibla°';
  }

  @override
  String distanceToKaabaKmMove(Object distanceToKaabaKm) {
    return 'Jarak ke Kaabah: $distanceToKaabaKm km · Gerakkan telefon dalam bentuk ∞ untuk menentukur';
  }

  @override
  String get orientNorth => 'Hadap ke utara:';

  @override
  String get liveCompassRotatesAutomaticallyOn =>
      'Kompas berpusing sendiri pada telefon yang mempunyai magnetometer.';

  @override
  String get todaySPrayerTimes => 'Waktu solat hari ini';

  @override
  String get next => 'Seterusnya';

  @override
  String get midnight => 'Tengah malam';

  @override
  String get last3rdTahajjud => '1/3 akhir (Tahajud)';

  @override
  String get openMorningAdhkar => 'Buka zikir pagi';

  @override
  String get openEveningAdhkar => 'Buka zikir petang';

  @override
  String get authenticPropheticRemembranceForThis =>
      'Zikir sahih daripada Nabi untuk waktu ini';

  @override
  String get cityPrayerCalculation => 'Bandar & pengiraan waktu solat';

  @override
  String get calculationMethod => 'Kaedah pengiraan';

  @override
  String get asrJuristic => 'Mazhab bagi Asar:';

  @override
  String get searchCityMakkahCairoJakarta =>
      'Cari bandar (Makkah, Kaherah, Jakarta...)';

  @override
  String stepOf(Object stepNumber, Object totalSteps) {
    return 'Langkah $stepNumber daripada $totalSteps';
  }

  @override
  String get counter7 => 'Pembilang (7)';

  @override
  String get done => 'Selesai ✓';

  @override
  String get mark => 'Tanda';

  @override
  String dua(Object i) {
    return 'Doa $i';
  }

  @override
  String get stopAudio => 'Hentikan audio';

  @override
  String get listenToDua => 'Dengar doa';

  @override
  String get jamarat2 => 'Jamrah';

  @override
  String get counter2 => 'Pembilang';

  @override
  String get addPrayerRequest => 'Tambah permintaan doa';

  @override
  String get personName => 'Nama orang';

  @override
  String get prayerRequest => 'Permintaan doa';

  @override
  String get save => 'Simpan';

  @override
  String get goodnessInThisWorldHereafter => 'Kebaikan di dunia & akhirat';

  @override
  String get personalDuaListWasiyya => 'Senarai doa peribadi (Wasiat)';

  @override
  String get saveNamesRequestsToPray =>
      'Simpan nama & permintaan untuk didoakan di Kaabah — 100% luar talian';

  @override
  String get addPrayerRequest2 => 'Tambah permintaan doa';

  @override
  String get uncheckAll => 'Nyahtanda semua';

  @override
  String all(Object all) {
    return 'Semua ($all)';
  }

  @override
  String pending(Object pendingCount) {
    return 'Belum ($pendingCount)';
  }

  @override
  String prayed(Object doneCount) {
    return 'Didoakan ($doneCount)';
  }

  @override
  String get addYourParentsFamilyAnd =>
      'Tambah ibu bapa, keluarga dan orang tersayang supaya anda tidak lupa mendoakan mereka di Kaabah.';

  @override
  String get noItemsInThisFilter => 'Tiada item dalam tapisan ini';

  @override
  String get delete => 'Padam';

  @override
  String index(Object sectionTitle, Object list) {
    return 'Indeks $sectionTitle ($list)';
  }

  @override
  String get close => 'Tutup';

  @override
  String get saved2 => '★ Disimpan';

  @override
  String get save2 => '★ Simpan';

  @override
  String get share => 'Kongsi';

  @override
  String positionOfTotal(Object index, Object total) {
    return '$index daripada $total';
  }

  @override
  String get listen => 'Dengar';

  @override
  String stop(Object currentRep, Object totalReps) {
    return 'Henti ($currentRep/$totalReps)';
  }

  @override
  String get stop2 => 'Henti';

  @override
  String get nextDua => 'Doa seterusnya';

  @override
  String get confirmLapReset => 'Sahkan set semula pusingan';

  @override
  String resetCounterCurrentlyOf7(Object modeName, Object count) {
    return 'Set semula pembilang $modeName (kini $count daripada 7)?';
  }

  @override
  String get lap => '+ Pusingan';

  @override
  String get duaTranslationTransliteration => 'Terjemahan & transliterasi doa';

  @override
  String get translit => 'Translit';

  @override
  String quranTranslationSource(String source) {
    return 'Terjemahan Al-Quran: $source';
  }

  @override
  String get autoSystem => 'Ikut sistem';

  @override
  String get adhkarRemindersAndroidWidget =>
      'Peringatan zikir & widget Android';

  @override
  String get n100OfflineOnDeviceReminders =>
      'Peringatan pada peranti, 100% luar talian. Untuk menambah widget: tekan lama skrin utama → Widget → Rafik.';

  @override
  String get scheduledOfflineRemindersTheHome =>
      'Peringatan luar talian berjadual & widget skrin utama berfungsi dalam aplikasi Android yang dipasang.';

  @override
  String get morningAdhkar => 'Zikir pagi';

  @override
  String get eveningAdhkar => 'Zikir petang';

  @override
  String get fridayAlKahfSalawat10 => 'Jumaat (Al-Kahfi & selawat · 10 pagi)';

  @override
  String get homeScreenWidgetUpdatedWith =>
      'Widget skrin utama dikemas kini dengan doa semasa ✓';

  @override
  String get addTheWidgetFromYour =>
      'Tambah widget dari skrin utama Android anda dahulu';

  @override
  String get syncWidget => 'Segerakkan widget';

  @override
  String get testReminderNotificationSent =>
      'Pemberitahuan percubaan dihantar ✓';

  @override
  String get testAlert => 'Uji pemberitahuan';

  @override
  String get couldNotSaveImage => 'Imej tidak dapat disimpan';

  @override
  String get formattedDuaCopiedForSharing => 'Doa disalin untuk dikongsi';

  @override
  String get shareDuaCard => 'Kongsi kad doa';

  @override
  String get saveImagePng => 'Simpan imej PNG';

  @override
  String get copyText => 'Salin teks';

  @override
  String get noMatchingDuasFound => 'Tiada doa yang sepadan';

  @override
  String get searchResults => 'Hasil carian';

  @override
  String get tryAnotherArabicKeywordSuch =>
      'Cuba kata kunci Arab lain seperti keampunan, rezeki atau penyembuhan.';

  @override
  String get clearTheSearchBoxTo =>
      'Kosongkan kotak carian untuk kembali ke kad anda.';

  @override
  String get noFavoritesYet => 'Belum ada kegemaran';

  @override
  String get tapTheStarButtonOn =>
      'Ketik bintang pada mana-mana kad doa untuk menyimpannya di sini.';

  @override
  String get tapTheFavoritesButtonAgain =>
      'Ketik butang Kegemaran sekali lagi untuk kembali.';

  @override
  String opened(Object effectiveAdhkarMode) {
    return '$effectiveAdhkarMode dibuka';
  }

  @override
  String showingFavorites(Object favoriteKeys) {
    return 'Menunjukkan kegemaran ($favoriteKeys)';
  }

  @override
  String silentReadingRepeatS(
    Object repNum,
    Object totalReps,
    Object remainingSec,
  ) {
    return 'Bacaan senyap — ulang ($repNum / $totalReps) • ${remainingSec}s';
  }

  @override
  String silentAutoAdvanceNextIn(Object remainingSec) {
    return 'Maju sendiri tanpa bunyi — seterusnya dalam ${remainingSec}s';
  }

  @override
  String finishedMovingToNextCard(Object remainingSec) {
    return 'Selesai — ke kad seterusnya dalam ${remainingSec}s';
  }

  @override
  String cachingQuranRecitationsOffline0(Object items) {
    return 'Menyimpan bacaan Al-Quran untuk luar talian (0 / $items)...';
  }

  @override
  String savingOfflineAudio(Object completed, Object total, Object pct) {
    return 'Menyimpan audio luar talian: $completed / $total ($pct%)';
  }

  @override
  String get allQuranRecitationsCachedReady =>
      'Semua bacaan Al-Quran telah disimpan! Sedia didengar luar talian.';

  @override
  String get darkGold => 'Emas gelap';

  @override
  String get haramEmerald => 'Zamrud Haram';

  @override
  String get pureDaylight => 'Cahaya siang';

  @override
  String get warmParchment => 'Kertas kulit hangat';

  @override
  String get ummAlQuraMakkah => 'Umm al-Qura (Makkah)';

  @override
  String get muslimWorldLeague => 'Liga Dunia Islam';

  @override
  String get egyptianGeneralAuthority => 'Pihak Berkuasa Am Mesir';

  @override
  String get univOfIslamicSciencesKarachi => 'Univ. Sains Islam, Karachi';

  @override
  String get isnaNorthAmerica => 'ISNA (Amerika Utara)';

  @override
  String get kemenagIndonesia => 'KEMENAG (Indonesia)';

  @override
  String get diyanetTurkey => 'Diyanet (Turki)';

  @override
  String get ummAlQura => 'Umm al-Qura';

  @override
  String get mwl => 'MWL';

  @override
  String get egypt => 'Mesir';

  @override
  String get karachi => 'Karachi';

  @override
  String get standardShafiIMalikiHanbali =>
      'Standard (Syafii / Maliki / Hanbali)';

  @override
  String get hanafi => 'Hanafi';

  @override
  String get standard => 'Standard';

  @override
  String get fajr => 'Subuh';

  @override
  String get sunrise => 'Syuruk';

  @override
  String get dhuhr => 'Zohor';

  @override
  String get asr => 'Asar';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isyak';

  @override
  String get zikrUmrahDuas => 'Rafik: Harian, Umrah & Haji';

  @override
  String searchAllDuas(int count) {
    return 'Cari dalam semua $count doa...';
  }

  @override
  String get settingsTheme => 'Tetapan & tema';

  @override
  String get language => 'Bahasa';

  @override
  String get appearance => 'Penampilan';

  @override
  String get duaTypographySize => 'Saiz tulisan doa';

  @override
  String get offlineQuranAudio => 'Audio Al-Quran luar talian';

  @override
  String get cacheMisharyAlafasyQuranRecitations =>
      'Simpan bacaan Al-Quran Mishary Alafasy untuk didengar 100% luar talian.';

  @override
  String get saveAllQuranAudioOffline => 'Simpan semua audio Al-Quran';

  @override
  String get allQuranAudioSavedOffline => 'Semua audio Al-Quran telah disimpan';

  @override
  String get previous => 'Sebelumnya';

  @override
  String get readySwipeOrTapNext =>
      'Sedia — leret atau ketik Seterusnya untuk bacaan berterusan';

  @override
  String get silentModeAutoAdvancesBy =>
      'Mod senyap — maju sendiri mengikut tempoh bacaan';

  @override
  String get autoAudioEnabled2 => 'Audio automatik dihidupkan';

  @override
  String get playbackStopped => 'Main balik dihentikan';

  @override
  String get recitingHolyQuranVerse => 'Membaca ayat Al-Quran...';

  @override
  String get recitingSupplication => 'Membaca doa...';

  @override
  String get finishedRecitingTapNextTo =>
      'Bacaan selesai — ketik Seterusnya untuk sambung';

  @override
  String get morning4Am11Am => 'Pagi (4 pagi – 11 pagi)';

  @override
  String get evening4Pm11Pm => 'Petang (4 petang – 11 malam)';

  @override
  String get umrahRites => 'Amalan umrah';

  @override
  String get holyQuran => 'Al-Quran';

  @override
  String get sunnahDuas => 'Doa sunnah';

  @override
  String get spouseKids => 'Pasangan & anak';

  @override
  String get kinship => 'Kaum kerabat';

  @override
  String get friends => 'Sahabat';

  @override
  String get ummahDeceased => 'Umat & arwah';

  @override
  String completed2(Object current, Object target) {
    return 'Selesai ($current / $target)';
  }

  @override
  String repeatCounterTap(Object current, Object target) {
    return 'Pembilang ulangan: $current / $target (ketik)';
  }

  @override
  String get completedAllUmrahRitesMay =>
      'Semua amalan umrah selesai. Semoga Allah menerima umrah anda!';

  @override
  String get completedAdhkarMayAllahProtect =>
      'Zikir selesai. Semoga Allah melindungi anda.';

  @override
  String get completedAllHolyQuranDuas => 'Semua doa Al-Quran selesai.';

  @override
  String get completedAllPropheticSunnahDuas => 'Semua doa sunnah selesai.';

  @override
  String get completedAllDuasInThis => 'Semua doa dalam bahagian ini selesai.';

  @override
  String get sectionMorningAdhkar => 'Zikir pagi';

  @override
  String get sectionEveningAdhkar => 'Zikir petang';

  @override
  String get morningAdhkarSwitched => 'Bertukar ke zikir pagi';

  @override
  String get eveningAdhkarSwitched => 'Bertukar ke zikir petang';

  @override
  String get loopOn => 'Doa ini diulang untuk hafazan';

  @override
  String get loopOff => 'Ulangan satu doa dimatikan';

  @override
  String qiblaBearingDistance(Object degrees, Object direction, Object km) {
    return 'Arah kiblat: $degrees° ($direction) · $km km';
  }

  @override
  String get duaCardDownloaded => 'Kad doa PNG telah dimuat turun';

  @override
  String duaCardSaved(Object filename) {
    return 'Imej kad doa disimpan: $filename';
  }

  @override
  String get shareBrand => 'Rafik · Harian, Umrah & Haji (luar talian)';

  @override
  String get translationOff => 'Tutup';

  @override
  String get sourceQuran => 'Al-Quran';

  @override
  String get sourceHadith => 'Hadis';

  @override
  String get sourceAthar => 'Athar sahabat';

  @override
  String get sourceGeneral => 'Doa umum';

  @override
  String get tagHealing => 'Penyembuhan';

  @override
  String get tagProvision => 'Rezeki';

  @override
  String get tagChildren => 'Anak soleh';

  @override
  String get tagRelief => 'Kelapangan';

  @override
  String get tagMercy => 'Rahmat & keampunan';

  @override
  String get tagSuccess => 'Kejayaan';

  @override
  String get toolChecklist => 'Senarai semak';

  @override
  String get toolWayBack => 'Jalan pulang';

  @override
  String get toolEmergency => 'Kecemasan';

  @override
  String get checklistTitle => 'Persediaan & pembungkusan';

  @override
  String get checklistResetQuestion => 'Buang semua tanda dan mula semula?';

  @override
  String get checklistDocuments => 'Dokumen';

  @override
  String get checklistClothing => 'Ihram & pakaian';

  @override
  String get checklistHealth => 'Kesihatan';

  @override
  String get checklistPhoneMoney => 'Telefon & wang';

  @override
  String get checklistBeforeTravel => 'Sebelum berlepas';

  @override
  String get itemPassport => 'Pasport (semak tarikh luput)';

  @override
  String get itemVisa => 'Visa dan permit umrah atau haji';

  @override
  String get itemCopies => 'Salinan pasport dan visa';

  @override
  String get itemVaccines => 'Sijil vaksinasi (semak peraturan semasa)';

  @override
  String get itemBooking => 'Alamat hotel dan tempahan perjalanan';

  @override
  String get itemIhram => 'Pakaian ihram, dengan satu set simpanan';

  @override
  String get itemClothes => 'Pakaian selesa yang menutup aurat';

  @override
  String get itemFootwear => 'Kasut selesa yang sudah biasa dipakai';

  @override
  String get itemBeltBag => 'Beg pinggang untuk telefon dan wang';

  @override
  String get itemUnscented => 'Sabun dan kelengkapan diri tanpa wangian';

  @override
  String get itemMedicines => 'Ubat anda, dengan preskripsi';

  @override
  String get itemFirstAid => 'Plaster dan alat bantuan awal asas';

  @override
  String get itemBottle => 'Botol air yang boleh diisi semula';

  @override
  String get itemSun => 'Pelindung matahari, seperti payung';

  @override
  String get itemSim => 'Kad SIM Saudi atau perayauan';

  @override
  String get itemCharger => 'Pengecas dan bank kuasa';

  @override
  String get itemMoney => 'Wang tunai dan kad bank';

  @override
  String get itemOfflineAudio =>
      'Simpan audio untuk kegunaan luar talian (Tetapan)';

  @override
  String get itemRawdah => 'Tempah lawatan Raudhah dalam Nusuk';

  @override
  String get itemLearnSteps => 'Baca semua langkah umrah dalam panduan';

  @override
  String get itemContacts => 'Tambah ketua kumpulan ke kenalan kecemasan';

  @override
  String get itemFamily => 'Kongsi pelan perjalanan dengan keluarga';

  @override
  String get openNusuk => 'Buka Nusuk';

  @override
  String get emergencyTitle => 'Nombor kecemasan';

  @override
  String get emergencyInsideSaudi =>
      'Nombor ini berfungsi di dalam Arab Saudi kecuali dinyatakan sebaliknya.';

  @override
  String get numberUnified =>
      'Kecemasan bersepadu (Makkah, Madinah, Riyadh, Wilayah Timur)';

  @override
  String get numberAmbulance => 'Ambulans (Bulan Sabit Merah)';

  @override
  String get numberCivilDefense => 'Pertahanan Awam (bomba dan penyelamat)';

  @override
  String get numberPolice => 'Polis';

  @override
  String get numberHealth => 'Talian nasihat Kementerian Kesihatan';

  @override
  String get numberPilgrimCare =>
      'Pusat khidmat jemaah (Kementerian Haji dan Umrah)';

  @override
  String get numberPilgrimCareAbroad =>
      'Pusat khidmat jemaah, juga dari luar negara';

  @override
  String get myContacts => 'Kenalan saya';

  @override
  String get myContactsHint =>
      'Ketua kumpulan, keluarga atau kedutaan negara anda. Disimpan pada telefon ini sahaja.';

  @override
  String get addContact => 'Tambah kenalan';

  @override
  String get contactName => 'Nama';

  @override
  String get contactPhone => 'Nombor telefon';

  @override
  String contactDeleteQuestion(Object name) {
    return 'Buang $name daripada kenalan anda?';
  }

  @override
  String get call => 'Panggil';

  @override
  String numberCopied(Object number) {
    return 'Nombor disalin: $number';
  }

  @override
  String get wayBackTitle => 'Cari jalan pulang';

  @override
  String get wayBackHint =>
      'Simpan sesuatu tempat semasa anda berdiri di pintu masuknya. Ia berfungsi tanpa internet dan kekal pada telefon ini.';

  @override
  String get placeHotel => 'Hotel';

  @override
  String get placeTent => 'Khemah atau tempat berkumpul';

  @override
  String get saveThisPlace => 'Simpan tempat saya sekarang';

  @override
  String get updatePlace => 'Ganti dengan tempat saya sekarang';

  @override
  String get placeReplaceQuestion =>
      'Ganti tempat yang disimpan dengan tempat anda sekarang?';

  @override
  String placeWeakSignalQuestion(Object meters) {
    return 'Isyarat lemah: kedudukan mungkin tersasar $meters m. Simpan juga?';
  }

  @override
  String get placeDeleteQuestion => 'Padam tempat yang disimpan ini?';

  @override
  String get placeCopied => 'Pautan lokasi disalin';

  @override
  String get placeNearby => 'Anda sudah sangat dekat';

  @override
  String metersAway(Object meters) {
    return '$meters m lagi';
  }

  @override
  String kilometersAway(Object km) {
    return '$km km lagi';
  }

  @override
  String locationAccuracy(Object meters) {
    return 'Kedudukan anda tepat dalam lingkungan $meters m';
  }

  @override
  String noCompassDirection(Object direction) {
    return 'Tiada kompas: tuju ke $direction';
  }

  @override
  String get tryAgain => 'Cuba lagi';

  @override
  String get linkCopied => 'Pautan disalin';

  @override
  String counterDoneTitle(Object name) {
    return '$name selesai';
  }

  @override
  String get counterDoneMessage => 'Semoga Allah menerimanya daripada anda.';

  @override
  String nextStepInGuide(Object step) {
    return 'Seterusnya dalam panduan: $step';
  }

  @override
  String get openGuideStep => 'Buka langkah ini';

  @override
  String get startSaiCounter => 'Mulakan pembilang saie';

  @override
  String nextPillar(Object pillar) {
    return 'Seterusnya: $pillar';
  }

  @override
  String get counterStartAgain => 'Mulakan kiraan baharu';

  @override
  String get umrahCompleteTitle => 'Umrah anda telah selesai';

  @override
  String get umrahAcceptMessage => 'Semoga Allah menerima umrah anda.';

  @override
  String get hajjCompleteTitle => 'Haji anda telah selesai';

  @override
  String get hajjAcceptMessage => 'Semoga Allah menerima haji anda.';

  @override
  String get guideClearTicks => 'Buang tanda untuk lain kali';

  @override
  String get quran => 'Al-Quran';

  @override
  String get suraList => 'Surah';

  @override
  String get juzList => 'Juzuk';

  @override
  String juzN(Object n) {
    return 'Juzuk $n';
  }

  @override
  String ayatCount(Object n) {
    return '$n ayat';
  }

  @override
  String get meccan => 'Makkiyah';

  @override
  String get medinan => 'Madaniyah';

  @override
  String get searchQuran => 'Cari surah atau ayat';

  @override
  String ayahMatches(Object n) {
    return 'Ayat ditemui: $n';
  }

  @override
  String get khatmaTitle => 'Khatam';

  @override
  String get khatmaStart => 'Mula khatam';

  @override
  String khatmaToday(Object place) {
    return 'Hari ini, baca hingga $place';
  }

  @override
  String khatmaBehind(Object juz) {
    return 'Tertinggal $juz juzuk';
  }

  @override
  String khatmaDayOf(Object day, Object days) {
    return 'Hari $day daripada $days';
  }

  @override
  String khatmaProgress(Object percent) {
    return '$percent% Al-Quran telah dibaca';
  }

  @override
  String get continueReading => 'Sambung bacaan';

  @override
  String get startReading => 'Mula membaca';

  @override
  String get khatmaStop => 'Hentikan khatam ini';

  @override
  String get khatmaStopQuestion => 'Hentikan khatam ini? Penanda anda kekal.';

  @override
  String get khatmaDone => 'Khatam selesai';

  @override
  String khatmaCompleted(Object n) {
    return 'Khatam yang selesai: $n';
  }

  @override
  String get khatmaNew => 'Mula khatam baharu';

  @override
  String get playFromHere => 'Main dari ayat ini';

  @override
  String get markStoppedHere => 'Saya baca hingga sini';

  @override
  String get bookmarkHere => 'Tempat anda berhenti';

  @override
  String get ayahCopied => 'Ayat disalin';

  @override
  String get saveSuraAudio => 'Simpan audio surah ini';

  @override
  String get suraAudioSaved => 'Audio disimpan: berfungsi tanpa internet';

  @override
  String get saveAudioFailed =>
      'Sebahagian audio tidak dapat disimpan. Semak internet dan cuba lagi.';

  @override
  String nextSura(Object name) {
    return 'Seterusnya: $name';
  }

  @override
  String previousSura(Object name) {
    return 'Sebelumnya: $name';
  }

  @override
  String get sajda => 'Sajdah';

  @override
  String get quranSource =>
      'Teks Al-Quran: Tanzil Project (tanzil.net), rasm Uthmani, tidak diubah. Bacaan: Mishary Alafasy (everyayah.com).';

  @override
  String get readerOptions => 'Pilihan bacaan';

  @override
  String get viewContinuous => 'Berterusan';

  @override
  String get viewByAyah => 'Ayat demi ayat';

  @override
  String get quranScript => 'Tulisan';

  @override
  String get scriptUthmani => 'Uthmani';

  @override
  String get scriptIndopak => 'IndoPak';

  @override
  String get indopakSource => 'Teks dan fon IndoPak: DigitalKhatt.';

  @override
  String get meaning => 'Makna';

  @override
  String get meaningOff => 'Arab sahaja';

  @override
  String get meaningMissing =>
      'Terjemahan tidak dapat dibuka. Teks Arab adalah lengkap.';

  @override
  String get textSize => 'Saiz tulisan';

  @override
  String editionSource(String title, String site, String version) {
    return '$title. Daripada $site, versi $version, tidak diubah.';
  }

  @override
  String pageN(int n) {
    return 'Halaman $n';
  }

  @override
  String get saveAyah => 'Simpan ayat';

  @override
  String get unsaveAyah => 'Buang daripada simpanan';

  @override
  String get savedAyat => 'Disimpan';

  @override
  String get savedEmpty =>
      'Belum ada ayat disimpan. Buka surah, ketik ayat dan pilih “Simpan ayat”.';

  @override
  String get shareAsImage => 'Kongsi sebagai imej';

  @override
  String ayahImageSaved(String filename) {
    return 'Imej disimpan: $filename';
  }

  @override
  String meaningMatches(String n) {
    return 'Ditemui dalam terjemahan: $n';
  }

  @override
  String get khatmaPlan => 'Rancang khatam';

  @override
  String get khatmaPlanHint => 'Khatam Al-Quran dalam 3 hingga 240 hari';

  @override
  String khatmaPagesADay(String date, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'Kira-kira $pages halaman sehari',
      one: 'Kira-kira 1 halaman sehari',
    );
    return '$_temp0, tamat pada $date';
  }

  @override
  String get khatmaStartsOver =>
      'Bermula semula dari Al-Fatihah. Ayat yang disimpan kekal.';

  @override
  String get khatmaWithRamadan => 'Tamat bersama Ramadan';

  @override
  String get oneDayLess => 'Kurang sehari';

  @override
  String get oneDayMore => 'Tambah sehari';

  @override
  String get ramadan => 'Ramadan';

  @override
  String get ramadanTimetable => 'Jadual waktu Ramadan';

  @override
  String ramadanInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ramadan dijangka dalam $n hari',
      one: 'Ramadan dijangka esok',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int n) {
    return 'Hari ke-$n Ramadan';
  }

  @override
  String get suhoorEnds => 'Sahur tamat';

  @override
  String get iftar => 'Berbuka';

  @override
  String get imsak => 'Imsak';

  @override
  String get showImsakTitle => 'Tunjukkan imsak';

  @override
  String get showImsakHint =>
      '10 minit sebelum Subuh, sebagai berjaga-jaga. Puasa bermula pada waktu Subuh.';

  @override
  String ramadanBegins(String date) {
    return 'Hari pertama: $date';
  }

  @override
  String get ramadanMoonHint =>
      'Dikira lebih awal. Jika negara anda mengumumkan hari lain, ubahnya di sini. Tarikh Hijrah berubah di seluruh aplikasi.';

  @override
  String get oneDayEarlier => 'Sehari lebih awal';

  @override
  String get oneDayLater => 'Sehari lebih lewat';

  @override
  String get ramadanLastDay =>
      'Hari ke-30 hanya dipuasakan jika anak bulan tidak kelihatan pada 29 Ramadan.';

  @override
  String get ramadanKhatma => 'Baca satu juzuk sehari';

  @override
  String get ramadanKhatmaHint => 'Ketik juzuk dalam jadual untuk membacanya.';

  @override
  String get dayColumn => 'Hari';

  @override
  String khatmaDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari',
      one: '1 hari',
    );
    return '$_temp0';
  }

  @override
  String get khatmaTodayDone => 'Bacaan hari ini selesai';

  @override
  String get azanAlertsTitle => 'Azan & peringatan solat';

  @override
  String get azanAlertsSubtitle =>
      'Azan & peringatan sebelum solat, 100% luar talian dan dikira pada peranti.';

  @override
  String get azanMasterToggle => 'Hidupkan azan pada waktu solat';

  @override
  String get azanPrayersLabel => 'Solat';

  @override
  String get prePrayerReminder => 'Ingatkan sebelum solat seterusnya';

  @override
  String get prePrayerOff => 'Tutup';

  @override
  String prePrayerMins(int minutes) {
    return '$minutes min';
  }

  @override
  String get muadhinVoiceLabel => 'Suara azan (muazin)';

  @override
  String get muadhinMakkah => 'Makkah · Sheikh Ali Mulla';

  @override
  String get muadhinMadinah => 'Madinah · Sheikh Essam Bukhari';

  @override
  String get muadhinAlafasy => 'Sheikh Mishary Alafasy';

  @override
  String get muadhinAbdulBasit => 'Sheikh Abdul Basit';

  @override
  String get muadhinRifat => 'Sheikh Muhammad Rifat';

  @override
  String get previewAzan => 'Dengar';

  @override
  String get stopAzan => 'Henti';

  @override
  String get testAzanBtn => 'Uji azan';

  @override
  String get azanTestStarted =>
      'Azan percubaan dimainkan… ketik Henti pada pemberitahuan untuk mendiamkannya.';

  @override
  String get khatmaDailyReminder => 'Peringatan khatam harian';

  @override
  String get khatmaReminderHint =>
      'Mengingatkan sasaran Al-Quran hari ini jika belum selesai.';

  @override
  String khatmaRemainingJuz(Object juz) {
    return '$juz juzuk';
  }

  @override
  String get shareAppBtn => 'Kongsi Rafik';

  @override
  String get shareAppSubtitle =>
      'Kongsi aplikasi luar talian yang percuma dan tanpa iklan ini dengan keluarga & sahabat.';

  @override
  String shareAppMessage(int count) {
    return 'Cuba Rafik: Harian, Umrah & Haji (100% percuma & luar talian) — Al-Quran, khatam, $count doa, waktu solat, azan & panduan jemaah:\nAndroid: https://play.google.com/store/apps/details?id=com.umrahduas.umrah_duas\nWeb: https://umrah-duas-companion.web.app';
  }

  @override
  String get shareAppCopied => 'Jemputan & pautan aplikasi disalin ✓';

  @override
  String get sectionAfterPrayerAdhkar => 'Zikir selepas solat';

  @override
  String get afterPrayerPill => 'Selepas solat';

  @override
  String get afterPrayerSwitched => 'Zikir selepas solat dipilih';

  @override
  String get guideNextStop => 'Hentian seterusnya';

  @override
  String get guidePrevStop => 'Sebelumnya';

  @override
  String get guideDoneNext => 'Selesai · Seterusnya';

  @override
  String get navToday => 'Hari ini';

  @override
  String get navPilgrimage => 'Ibadah haji';

  @override
  String get navPrayer => 'Solat';

  @override
  String get umrahHajjTitle => 'Umrah & Haji';

  @override
  String get prayerQiblaTitle => 'Solat & Kiblat';

  @override
  String get hajjLabel => 'Haji';

  @override
  String stepsDone(Object done, Object total) {
    return '$done daripada $total selesai';
  }

  @override
  String inHoursMinutes(Object h, Object m) {
    return 'dalam $h j $m min';
  }

  @override
  String inMinutes(Object m) {
    return 'dalam $m min';
  }

  @override
  String get forRightNow => 'Untuk waktu ini';

  @override
  String adhkarCount(Object n) {
    return '$n zikir';
  }

  @override
  String get startAdhkar => 'Mula';

  @override
  String get guidePromoTitle => 'Umrah dan haji, langkah demi langkah';

  @override
  String get guidePromoBody => 'Setiap hentian dengan doanya, luar talian';

  @override
  String get yourNextStep => 'Langkah anda seterusnya';

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String tasbihToday(Object n) {
    return 'Hari ini: $n';
  }

  @override
  String get tasbihTap => 'Ketik di mana-mana di sini untuk mengira';

  @override
  String get tasbihTarget => 'Pusingan sebanyak';

  @override
  String get tasbihNoTarget => 'Tiada had';

  @override
  String tasbihRounds(Object n) {
    return 'Pusingan: $n';
  }

  @override
  String get tasbihResetQuestion =>
      'Set semula kiraan hari ini bagi zikir ini kepada sifar?';

  @override
  String qiblaBearingShort(Object degrees, Object direction) {
    return '$degrees° $direction';
  }

  @override
  String get adjustTimes => 'Laraskan waktu';

  @override
  String get adjustTimesHint =>
      'Samakan dengan jadual masjid anda dengan mengawalkan atau melewatkan waktu solat beberapa minit. Azan, peringatan dan widget mengikut waktu ini. Disimpan untuk bandar anda sekarang.';

  @override
  String get minutesEarlier => '1 minit lebih awal';

  @override
  String get minutesLater => '1 minit lebih lewat';

  @override
  String minutesSigned(Object n) {
    return '$n min';
  }

  @override
  String get adjustReset => 'Set semua kepada sifar';

  @override
  String get setLocation => 'Tetapkan lokasi anda';

  @override
  String get setLocationHint => 'Ini ialah waktu solat Makkah.';

  @override
  String get sebhaCustomize => 'Gaya tasbih';

  @override
  String get sebhaShape => 'Bentuk biji';

  @override
  String get sebhaColor => 'Warna';

  @override
  String get sebhaRound => 'Bulat';

  @override
  String get sebhaOval => 'Bujur';

  @override
  String get sebhaFaceted => 'Bersegi';

  @override
  String get sebhaWood => 'Kayu zaitun';

  @override
  String get sebhaAmber => 'Ambar';

  @override
  String get sebhaCarnelian => 'Akik';

  @override
  String get sebhaEmerald => 'Zamrud';

  @override
  String get sebhaOnyx => 'Oniks';

  @override
  String get sebhaPearl => 'Mutiara';

  @override
  String get findDoor => 'Pintu terdekat';

  @override
  String get placesToVisit => 'Tempat ziarah';

  @override
  String get cityMakkah => 'Makkah';

  @override
  String get cityMadinah => 'Madinah';

  @override
  String get haramName => 'Masjidil Haram';

  @override
  String get nabawiName => 'Masjid Nabawi';

  @override
  String gateNumber(Object number) {
    return 'Pintu $number';
  }

  @override
  String get womenEntrance => 'Pintu masuk wanita';

  @override
  String get allDoors => 'Semua pintu';

  @override
  String get otherDoorsNearby => 'Lain yang berhampiran';

  @override
  String get rawdahTitle => 'Raudhah';

  @override
  String get rawdahHint =>
      'Kemasukan memerlukan permit Nusuk. Lelaki dan wanita mempunyai waktu dan pintu masuk berasingan.';

  @override
  String get farFromMosque => 'Anda belum berada berhampiran masjid ini.';

  @override
  String get noDoorData =>
      'Kedudukan pintu masjid ini belum ada dalam aplikasi.';

  @override
  String get weakGpsHint => 'GPS lemah di sini. Semak nombor pada pintu.';

  @override
  String get doorsHint =>
      'Berfungsi tanpa internet. Lokasi anda kekal pada telefon ini.';

  @override
  String get openInMaps => 'Buka dalam Peta';

  @override
  String get mapLinkCopied => 'Pautan peta disalin';

  @override
  String get placesHint => 'Semak akses dan waktu lawatan sebelum pergi.';

  @override
  String get todayDoorDetail => 'Pintu dan Raudhah';

  @override
  String get todayPlacesDetail => 'Makkah dan Madinah';

  @override
  String get mapDataCredit =>
      'Data peta © penyumbang OpenStreetMap, Overture Maps Foundation';

  @override
  String get walkingDirections => 'Arah berjalan kaki dalam Peta';

  @override
  String get courtyardGate => 'Pintu dataran';

  @override
  String get lostCard => 'Saya sesat jalan';

  @override
  String get lostCardHint => 'Kad Arab dengan hotel dan kenalan anda';

  @override
  String get lostCardMeaning =>
      'Ia bermaksud: Saya tersesat jalan. Tolong bantu saya.';

  @override
  String get lostCardEmpty =>
      'Tambah hotel dan seorang kenalan, supaya orang yang membantu tahu ke mana hendak membawa anda dan siapa perlu dihubungi.';

  @override
  String get lostCardFill => 'Isi kad';

  @override
  String get lostCardEdit => 'Sunting kad';

  @override
  String get lostCardEditHint =>
      'Orang yang membantu anda akan membaca ini. Jika boleh, salin nama dan alamat hotel dalam bahasa Arab daripada kad hotel itu. Jangan tulis nombor bilik anda.';

  @override
  String get lostCardHotel => 'Nama hotel';

  @override
  String get lostCardAddress => 'Alamat hotel atau mercu tanda terdekat';

  @override
  String get lostCardHotelPhone => 'Telefon hotel';

  @override
  String get lostCardGroup => 'Nama kumpulan atau agensi';

  @override
  String get lostCardName => 'Nama anda';

  @override
  String get lostCardMapHint =>
      'Untuk menambah butang peta pada kad, simpan hotel anda dalam Jalan pulang semasa berada di pintu masuknya.';

  @override
  String get lostCardShow => 'Tunjukkan kad';

  @override
  String get backupTitle => 'Fail sandaran';

  @override
  String get backupHint =>
      'Bertukar telefon? Simpan kenalan, hotel, khatam, doa dan tetapan anda ke dalam fail, kemudian pulihkannya di telefon baharu. Sesiapa yang memiliki fail itu boleh membacanya, jadi simpan dengan selamat.';

  @override
  String get backupSave => 'Simpan sandaran';

  @override
  String get backupRestore => 'Pulihkan';

  @override
  String get backupSaved => 'Sandaran disimpan';

  @override
  String get backupSaveFailed =>
      'Sandaran tidak disimpan. Pilih folder lain dan cuba lagi.';

  @override
  String backupRestoreQuestion(String date) {
    return 'Pulihkan sandaran bertarikh $date? Ia menggantikan kenalan, kemajuan dan tetapan pada telefon ini.';
  }

  @override
  String get backupRestored => 'Sandaran dipulihkan';

  @override
  String get backupNotValid =>
      'Fail ini bukan sandaran Rafik, atau ia rosak. Tiada apa-apa yang diubah.';

  @override
  String get backupTooNew =>
      'Sandaran ini daripada versi Rafik yang lebih baharu. Kemas kini aplikasi, kemudian pulihkannya.';

  @override
  String get backupRestoreFailed =>
      'Sandaran tidak dapat dipulihkan. Data anda kekal seperti sedia ada.';

  @override
  String get guidanceTitle => 'Hukum dan panduan';

  @override
  String get guidanceDraft => 'Draf, belum disemak oleh ulama';

  @override
  String get guidanceDraftBody =>
      'Jangan bergantung padanya. Aplikasi yang diterbitkan menyembunyikannya sehingga penyemak bertauliah meluluskannya.';

  @override
  String get guidanceAvoid => 'Elakkan';

  @override
  String get guidanceDiffer => 'Ulama berbeza pendapat';

  @override
  String get guidanceMistake => 'Kesilapan';

  @override
  String get guidanceInstead => 'Sebaliknya';

  @override
  String get guidanceSources => 'Sumber';

  @override
  String get guidanceAskScholar =>
      'Ini panduan umum. Bagi keadaan anda sendiri, tanya ulama atau pembimbing kumpulan anda.';

  @override
  String get guidanceLinkCopied => 'Pautan disalin';

  @override
  String get hajjTypeQuestion => 'Haji jenis apakah yang anda lakukan?';

  @override
  String get hajjTypeCompare => 'Bandingkan ketiga-tiga jenis';

  @override
  String get drawingReplay => 'Sentuh lukisan untuk melihat laluan sekali lagi';
}
