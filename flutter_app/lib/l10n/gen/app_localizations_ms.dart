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
  String get gpsLapTitle => 'Kira pusingan dengan GPS';

  @override
  String get gpsLapOptional =>
      'Pilihan. Mengetik untuk mengira sentiasa berfungsi.';

  @override
  String get gpsLapHowTawaf =>
      'Hidupkan apabila anda selari dengan Hajar Aswad. Telefon bergetar setiap kali satu pusingan dikira.';

  @override
  String get gpsLapHowSai =>
      'Hidupkan di Safa, atau di hujung tempat pusingan anda yang seterusnya bermula. Telefon bergetar setiap kali satu pusingan dikira.';

  @override
  String get gpsLapLimit =>
      'Di dalam Haram, GPS boleh tersasar berpuluh meter dan mungkin terlepas atau tersalah kira pusingan. Kira sendiri juga.';

  @override
  String get gpsLapSeventh => 'Anda sendiri mengesahkan pusingan ketujuh.';

  @override
  String get gpsLapScreenOn =>
      'Pastikan aplikasi terbuka dan skrin menyala. Lokasi anda kekal pada telefon ini.';

  @override
  String get gpsLapTurnOn => 'Hidupkan kiraan GPS';

  @override
  String get gpsLapNoSignal =>
      'Mencari isyarat GPS yang baik. Buat masa ini, ketik pada setiap pusingan.';

  @override
  String get gpsLapAwayTawaf =>
      'Anda terlalu jauh dari Kaabah untuk kiraan GPS.';

  @override
  String get gpsLapAwaySai =>
      'Anda terlalu jauh dari Safa dan Marwah untuk kiraan GPS.';

  @override
  String get gpsLapWaitTawaf => 'Kiraan GPS bermula selari dengan Hajar Aswad.';

  @override
  String get gpsLapWaitSafa => 'Kiraan GPS bermula di Safa.';

  @override
  String get gpsLapWaitMarwah => 'Kiraan GPS bermula di Marwah.';

  @override
  String gpsLapFollowing(int lap) {
    return 'GPS sedang mengikuti pusingan $lap.';
  }

  @override
  String gpsLapCounted(int lap) {
    return 'GPS telah mengira pusingan $lap. Jika salah, buat asal.';
  }

  @override
  String get gpsLapUnsure =>
      'GPS tidak pasti tentang pusingan ini. Ketik apabila anda selesai.';

  @override
  String get gpsLapConfirmLast =>
      'Pusingan 7 nampaknya selesai. Ketik sekali setelah anda menyempurnakannya.';

  @override
  String get gpsLapLocationOff =>
      'Lokasi dimatikan. Hidupkan, atau terus mengetik.';

  @override
  String get gpsLapDenied =>
      'Lokasi tidak dibenarkan untuk aplikasi ini. Teruskan mengetik.';

  @override
  String get gpsLapUnavailable =>
      'GPS tidak dapat dibaca sekarang. Teruskan mengetik.';

  @override
  String gpsLapAlready(int lap) {
    return 'GPS baru sahaja mengira pusingan $lap.';
  }

  @override
  String get gpsLapCountAnyway => 'Kira satu lagi';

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
  String get darkGold => 'Hitam dan emas (malam)';

  @override
  String get haramEmerald => 'Zamrud Haram';

  @override
  String get pureDaylight => 'Cahaya siang';

  @override
  String get warmParchment => 'Hitam dan emas (siang)';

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
  String get viewPages => 'Mushaf';

  @override
  String get viewPagesHint =>
      'Halaman mushaf Madinah, baris demi baris. Sentuh satu ayat untuk maknanya. Saiz teks digunakan pada dua paparan yang lain.';

  @override
  String get goToPage => 'Pergi ke halaman';

  @override
  String get openPage => 'Buka';

  @override
  String get reciters => 'Qari';

  @override
  String get recitationNeedsInternet =>
      'Ayat ini belum disimpan untuk qari ini. Sambung ke internet, atau simpan surah dahulu.';

  @override
  String saveThisSura(String name) {
    return 'Simpan $name';
  }

  @override
  String get saveWholeQuran => 'Simpan seluruh Al-Quran';

  @override
  String saveWholeQuranConfirm(String reciter, String size) {
    return 'Seluruh Al-Quran oleh $reciter mengambil kira-kira $size. Wi-Fi paling sesuai. Biarkan Rafik terbuka semasa menyimpan; jika terhenti, ia akan disambung dari situ pada kali berikutnya.';
  }

  @override
  String get startSaving => 'Simpan';

  @override
  String get stopSaving => 'Henti';

  @override
  String savingAyat(int done, int total) {
    return 'Menyimpan $done daripada $total ayat';
  }

  @override
  String suraSaved(String name) {
    return '$name telah disimpan';
  }

  @override
  String surasSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count surah disimpan',
      one: '1 surah disimpan',
      zero: 'Dimainkan melalui internet',
    );
    return '$_temp0';
  }

  @override
  String get wholeQuranSaved => 'Seluruh Al-Quran disimpan';

  @override
  String get deleteAudio => 'Padam audio yang disimpan';

  @override
  String deleteAudioConfirm(String reciter) {
    return 'Padam bacaan $reciter yang disimpan daripada telefon ini?';
  }

  @override
  String get recitersNote =>
      'Bacaan: everyayah.com. Surah yang disimpan boleh dimainkan tanpa internet.';

  @override
  String get mushafSource =>
      'Halaman: mushaf Madinah, cetakan 1441H. Teks dan fon: DigitalKhatt.';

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
  String get worshipTitle => 'Hari ibadah saya';

  @override
  String get worshipBegin => 'Mulakan dengan satu amalan hari ini';

  @override
  String worshipStreak(int n) {
    return '$n hari berturut-turut';
  }

  @override
  String worshipToday(int done, int total) {
    return 'Hari ini: $done daripada $total';
  }

  @override
  String worshipCount(int done, int total) {
    return '$done daripada $total';
  }

  @override
  String get worshipDeeds => 'Amalan hari ini';

  @override
  String get worshipAuto =>
      'Rafik menanda apa yang anda buat dalam aplikasi. Tandakan yang lain sendiri.';

  @override
  String get deedPrayers => 'Solat lima waktu';

  @override
  String get deedPrayersHint => 'Daripada catatan solat anda';

  @override
  String get deedQuranHint => 'Membaca, menghafaz atau mengulang';

  @override
  String get deedAdhkar => 'Zikir harian';

  @override
  String get deedAdhkarHint => 'Pagi, petang atau selepas solat';

  @override
  String get deedTasbihHint => '33 atau lebih';

  @override
  String get deedKindness => 'Satu kebaikan';

  @override
  String get deedKindnessHint => 'Sedekah, silaturahim, kata yang baik';

  @override
  String get worshipRowNow => 'Berturut-turut';

  @override
  String get worshipLongest => 'Terpanjang';

  @override
  String get worshipAllDays => 'Jumlah hari';

  @override
  String get worshipRest =>
      'Hari yang tertinggal tidak mengurangkan pokok kurma. Hari yang tidak wajib solat tidak memutuskan turutan.';

  @override
  String get worshipShowCard => 'Tunjukkan pokok kurma di Hari Ini';

  @override
  String get palmStage0 => 'Benih';

  @override
  String get palmStage1 => 'Tunas';

  @override
  String get palmStage2 => 'Anak pokok';

  @override
  String get palmStage3 => 'Kurma muda';

  @override
  String get palmStage4 => 'Kurma tinggi';

  @override
  String get palmStage5 => 'Kurma berbuah';

  @override
  String palmGrown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tumbuh daripada $n amalan baik',
      zero: 'Tanamlah dengan amalan baik pertama anda',
    );
    return '$_temp0';
  }

  @override
  String palmGarden(int n) {
    return '$n pokok kurma dewasa di kebun anda';
  }

  @override
  String get palmPicture =>
      'Hanya gambaran hari-hari anda, disimpan dalam telefon ini. Ganjaran hanya di sisi Allah.';

  @override
  String get hifzTitle => 'Hafazan Quran';

  @override
  String get hifzHint => 'Sedikit setiap hari, berserta ulangan';

  @override
  String get hifzStart => 'Mula menghafaz';

  @override
  String get hifzGoal => 'Apa yang dihafaz';

  @override
  String get hifzWhole => 'Seluruh Quran';

  @override
  String get hifzOneJuz => 'Satu juzuk';

  @override
  String get hifzOneSura => 'Satu surah';

  @override
  String get hifzOrder => 'Mula dari';

  @override
  String get hifzFromStart => 'Awal';

  @override
  String get hifzFromEnd => 'Surah pendek';

  @override
  String get hifzEachDay => 'Baharu setiap hari';

  @override
  String get hifzQuarterPage => '¼ halaman';

  @override
  String get hifzHalfPage => '½ halaman';

  @override
  String get hifzOnePage => '1 halaman';

  @override
  String get hifzTwoPages => '2 halaman';

  @override
  String hifzEstimate(int n, String date) {
    return 'Kira-kira $n hari, hingga $date. Jika tertinggal sehari, pelan menunggu anda.';
  }

  @override
  String get hifzKnown => 'Yang sudah saya hafaz';

  @override
  String get hifzKnownHint =>
      'Tandakan yang sudah anda hafaz. Ia masuk ulangan dan tidak diberi sebagai hafazan baharu.';

  @override
  String hifzAllQuestion(String name) {
    return 'Adakah anda hafaz keseluruhan $name? Bakinya akan ditambah.';
  }

  @override
  String hifzForgetQuestion(String name) {
    return 'Keluarkan $name daripada hafazan anda? Tarikh ulangannya akan hilang.';
  }

  @override
  String get hifzRemove => 'Keluarkan';

  @override
  String hifzPages(int n, int total) {
    return '$n daripada $total halaman dihafaz';
  }

  @override
  String get hifzLessThanPage => 'Kurang satu halaman dihafaz';

  @override
  String get hifzNew => 'Hafazan baharu hari ini';

  @override
  String get hifzMemorize => 'Hafaz';

  @override
  String get hifzNewDone => 'Hafazan baharu hari ini selesai';

  @override
  String get hifzOneMore => 'Ambil lagi';

  @override
  String get hifzReview => 'Ulangan hari ini';

  @override
  String get hifzNoReview => 'Tiada ulangan hari ini';

  @override
  String hifzWaiting(int n) {
    return '$n lagi menunggu hari-hari berikutnya';
  }

  @override
  String hifzToReview(int n) {
    return '$n untuk diulang';
  }

  @override
  String get hifzTodayDone => 'Selesai untuk hari ini';

  @override
  String get hifzGoalDone => 'Semuanya sudah anda hafaz. Ulangan diteruskan.';

  @override
  String get hifzChange => 'Ubah pelan';

  @override
  String get hifzSave => 'Simpan pelan';

  @override
  String get hifzStop => 'Hentikan pelan';

  @override
  String get hifzStopQuestion =>
      'Hentikan pelan? Yang sudah anda hafaz kekal dalam ulangan.';

  @override
  String get hifzRead => 'Baca';

  @override
  String get hifzFirstWords => 'Kata awal';

  @override
  String get hifzHidden => 'Tersembunyi';

  @override
  String get hifzTouchToShow => 'Bacalah, kemudian sentuh ayat untuk menyemak';

  @override
  String hifzAyahHidden(int n) {
    return 'Ayat $n, tersembunyi. Sentuh untuk tunjuk.';
  }

  @override
  String hifzRepeatTimes(int n) {
    return 'Main $n kali';
  }

  @override
  String get hifzRepeatOn => 'Ulang hingga dihentikan';

  @override
  String get hifzLearned => 'Saya sudah hafaz';

  @override
  String get hifzWell => 'Lancar';

  @override
  String get hifzAgain => 'Perlu ulang lagi';

  @override
  String hifzNext(String date) {
    return 'Ulangan seterusnya: $date';
  }

  @override
  String get hifzTeacher =>
      'Perdengarkan kepada guru apabila boleh. Aplikasi tidak dapat mendengar kesilapan.';

  @override
  String get hifzJuzMap => 'Hafazan anda mengikut juzuk';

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
  String get ramadanPlanTab => 'Pelan';

  @override
  String get ramadanTimesTab => 'Jadual';

  @override
  String get ramadanPrepare => 'Persediaan Ramadan';

  @override
  String ramadanPlanDone(int done, int total) {
    return '$done daripada $total selesai';
  }

  @override
  String get ramadanPlanPrivate =>
      'Tanda ini untuk anda sahaja. Yang kosong tidak dikira tertinggal.';

  @override
  String get ramadanEachDay => 'Sedikit setiap hari';

  @override
  String get ramadanEachDayNote =>
      'Amalan yang paling dicintai Allah ialah yang paling berterusan, walaupun sedikit.';

  @override
  String get ramadanBefore => 'Sebelum bulan tiba';

  @override
  String get ramadanPlanAdd => 'Tambah sendiri';

  @override
  String get ramadanPlanAddHint => 'Contohnya: menelefon ibu bapa';

  @override
  String get ramadanPlanRemove => 'Buang baris ini daripada setiap hari?';

  @override
  String nightBegins(int n) {
    return 'Petang ini bermula malam ke-$n';
  }

  @override
  String get taskFast => 'Puasa';

  @override
  String get taskFastNote =>
      'Jika sakit atau bermusafir, gantikan pada hari lain.';

  @override
  String get taskPrayers => 'Solat lima waktu pada waktunya';

  @override
  String taskPrayersMarked(int n) {
    return '$n daripada 5 ditanda sudah solat';
  }

  @override
  String get taskQuran => 'Bacaan al-Quran';

  @override
  String get taskAdhkar => 'Zikir pagi dan petang';

  @override
  String get taskVoluntary => 'Puasa sunat hari ini';

  @override
  String get taskVoluntaryNote =>
      'Jangan berpuasa sehari dua sebelum Ramadan, kecuali itu hari puasa kebiasaan anda.';

  @override
  String get taskIftarDua => 'Doa berbuka';

  @override
  String get taskNight => 'Tarawih atau solat malam';

  @override
  String get taskNightNote =>
      'Sesiapa yang solat malam pada bulan Ramadan dengan iman dan mengharap pahala, diampunkan dosanya yang lalu.';

  @override
  String get taskCharity => 'Bersedekah';

  @override
  String get taskCharityNote =>
      'Nabi ﷺ ialah insan paling pemurah, lebih-lebih lagi pada bulan Ramadan.';

  @override
  String get taskQadr => 'Mencari Lailatulqadar';

  @override
  String get taskQadrNote =>
      'Carilah pada malam ganjil sepuluh malam terakhir, dan ucapkan:';

  @override
  String get taskQadrDua =>
      'Ya Allah, Engkau Maha Pemaaf dan suka memaafkan, maka maafkanlah aku.';

  @override
  String get taskZakat => 'Zakat fitrah';

  @override
  String get taskZakatNote =>
      'Ditunaikan sebelum keluar solat hari raya, bagi yang kecil dan dewasa.';

  @override
  String get prepMakeUp => 'Ganti puasa Ramadan yang lalu';

  @override
  String get prepMakeUpNote =>
      'Aisyah radhiyallahu ‘anha menggantikan puasanya pada bulan Syaaban.';

  @override
  String get prepTimes => 'Semak waktu bandar anda';

  @override
  String get prepDoctor => 'Tanya doktor tentang ubat dan puasa';

  @override
  String get prepDuas => 'Tulis doa yang anda mahu panjatkan';

  @override
  String get prepCharity => 'Asingkan untuk sedekah dan juadah berbuka';

  @override
  String get prepCharityNote =>
      'Sesiapa memberi makan orang berpuasa untuk berbuka, baginya pahala seperti orang itu.';

  @override
  String get ayahImageAction => 'Imej atau kertas dinding';

  @override
  String get cardSquare => 'Segi empat';

  @override
  String get cardStory => 'Story';

  @override
  String get cardLock => 'Skrin kunci';

  @override
  String get cardBackground => 'Latar belakang';

  @override
  String get cardTextSize => 'Saiz teks';

  @override
  String get cardMeaning => 'Tunjukkan makna';

  @override
  String get cardMeaningNoRoom => 'Tiada ruang untuk makna pada skrin kunci.';

  @override
  String get cardTooLong => 'Ayat ini terlalu panjang untuk skrin kunci.';

  @override
  String get lockSet => 'Tetapkan pada skrin kunci';

  @override
  String get lockAsk => 'Gantikan gambar skrin kunci sekarang?';

  @override
  String get lockDone => 'Skrin kunci anda telah ditukar.';

  @override
  String get lockFailed =>
      'Telefon tidak membenarkannya. Simpan gambar, kemudian pilih dalam tetapan kertas dinding.';

  @override
  String get lockByHand =>
      'Simpan gambar, kemudian pilih dalam tetapan kertas dinding telefon.';

  @override
  String get bgCloth => 'Kain hitam';

  @override
  String get bgMarble => 'Marmar putih';

  @override
  String get bgKaaba => 'Kaabah';

  @override
  String get bgStars => 'Langit malam';

  @override
  String get bgLanterns => 'Tanglung';

  @override
  String get bgDunes => 'Bukit pasir';

  @override
  String get bgMist => 'Bukit berkabus';

  @override
  String get bgSea => 'Laut';

  @override
  String get greetingCards => 'Kad ucapan';

  @override
  String get greetingCardsHint => 'Untuk Ramadan, hari raya, haji dan umrah';

  @override
  String get greetingMessage => 'Mesej';

  @override
  String get greetingFrom => 'Nama anda (pilihan)';

  @override
  String get greetingOther => 'Mesej lain';

  @override
  String get greetingFriday => 'Jumaat';

  @override
  String get greetingThanks => 'Terima kasih';

  @override
  String get greetRamadan1 =>
      'Semoga Allah menyampaikan kita ke Ramadan dalam keadaan sihat, dan menerima puasa serta solat kita.';

  @override
  String get greetRamadan2 =>
      'Selamat menyambut Ramadan yang diberkati buat anda sekeluarga.';

  @override
  String get greetEid => 'Semoga Allah menerima amalan kami dan anda.';

  @override
  String get greetEidFitr2 =>
      'Selamat hari raya buat anda sekeluarga. Semoga kegembiraan anda berkekalan.';

  @override
  String get greetEidAdha2 =>
      'Semoga Allah menerima korban dan amalan baik anda.';

  @override
  String get greetHajj1 =>
      'Semoga Allah menerima haji anda, mengampuni anda dan membawa anda pulang dengan selamat.';

  @override
  String get greetHajj2 => 'Ingatlah kami dalam doa anda pada hari Arafah.';

  @override
  String get greetUmrah1 =>
      'Semoga Allah menerima umrah anda dan membawa anda kembali ke Rumah-Nya.';

  @override
  String get greetUmrah2 => 'Ingatlah kami dalam doa anda di sisi Kaabah.';

  @override
  String get greetFriday1 => 'Perbanyakkan selawat ke atas Nabi ﷺ hari ini.';

  @override
  String get greetFriday2 =>
      'Hari ini ada satu saat doa dimakbulkan. Ingatlah kami dalam doa anda.';

  @override
  String get greetThanks1 => 'Semoga Allah membalas anda dengan kebaikan.';

  @override
  String get greetThanks2 =>
      'Terima kasih atas kebaikan anda. Semoga Allah memberkati anda sekeluarga.';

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
  String get azanTestStartedIphone =>
      'Makluman azan akan tiba dalam 5 saat. Kunci telefon anda untuk mencubanya seperti keadaan sebenar.';

  @override
  String get azanIphoneNote =>
      'Pada iPhone, makluman memainkan permulaan azan sahaja kerana Apple mengehadkan bunyi makluman kepada 30 saat. Ketik makluman untuk mendengar azan penuh. Buka Rafik setiap beberapa hari supaya makluman berterusan.';

  @override
  String get trackerTitle => 'Solat saya';

  @override
  String get trackerHint => 'Sentuh solat setelah anda menunaikannya';

  @override
  String get trackerPrivate => 'Disimpan pada telefon ini sahaja.';

  @override
  String get trackerPrayed => 'Sudah solat';

  @override
  String get trackerMissed => 'Terlepas';

  @override
  String get trackerNotYet => 'Belum masuk waktu';

  @override
  String get trackerNotRequired => 'Tidak wajib';

  @override
  String get trackerNotMarked => 'Belum ditanda';

  @override
  String get trackerDayOff => 'Solat tidak wajib ke atas saya pada hari ini';

  @override
  String get trackerDayOffHint =>
      'Contohnya semasa haid. Baki solat pada hari itu tidak ditambah kepada qada.';

  @override
  String get trackerPreviousWeek => 'Minggu sebelumnya';

  @override
  String get trackerNextWeek => 'Minggu berikutnya';

  @override
  String get qadaTitle => 'Solat yang perlu diqada';

  @override
  String get qadaEmpty =>
      'Tiada buat masa ini. Solat yang anda tanda terlepas ditambah di sini.';

  @override
  String get qadaMadeUp => 'Sudah qada satu';

  @override
  String get qadaAddPeriod => 'Tambah satu tempoh';

  @override
  String get qadaAddPeriodHint =>
      'Berapa hari? Setiap hari menambah satu bagi setiap solat lima waktu. Setahun Hijrah kira-kira 354 hari.';

  @override
  String get qadaCorrect => 'Betulkan bilangan';

  @override
  String get qadaAdvice =>
      'Ulama berbeza pendapat tentang qada solat bagi tempoh yang panjang. Tanyalah ulama tentang keadaan anda sendiri.';

  @override
  String get hijriCalendar => 'Kalendar Hijrah';

  @override
  String get calendarToday => 'Hari ini';

  @override
  String get calendarPreviousMonth => 'Bulan sebelumnya';

  @override
  String get calendarNextMonth => 'Bulan berikutnya';

  @override
  String get calendarFast => 'Puasa sunat';

  @override
  String get calendarOccasion => 'Hari istimewa';

  @override
  String get calendarComingUp => 'Akan datang';

  @override
  String get calendarTomorrow => 'Esok';

  @override
  String calendarInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hari lagi',
      one: '$n hari lagi',
    );
    return '$_temp0';
  }

  @override
  String get calendarCorrection => 'Betulkan tarikh Hijrah';

  @override
  String get calendarDayForward => 'Majukan tarikh satu hari';

  @override
  String get calendarDayBack => 'Undurkan tarikh satu hari';

  @override
  String sourceMuslim(int n) {
    return 'Sahih Muslim $n';
  }

  @override
  String sourceBukhari(int n) {
    return 'Sahih al-Bukhari $n';
  }

  @override
  String sourceTirmidhi(int n) {
    return 'Jami\' at-Tirmizi $n';
  }

  @override
  String get dayNewYear => 'Awal Muharam';

  @override
  String get dayNewYearNote => 'Hari pertama tahun Hijrah.';

  @override
  String get dayTasua => 'Tasu\'a';

  @override
  String get dayTasuaNote =>
      'Nabi ﷺ berniat untuk berpuasa pada hari ke-9 pada tahun berikutnya.';

  @override
  String get dayAshura => 'Asyura';

  @override
  String get dayAshuraNote =>
      'Puasanya diharapkan menghapuskan dosa setahun yang lalu.';

  @override
  String get dayRamadanNote => 'Bulan puasa.';

  @override
  String get dayLastTen => 'Sepuluh malam terakhir Ramadan';

  @override
  String get dayLastTenNote =>
      'Lailatulqadar dicari pada malam-malam ini. Malam pertama bermula pada petang hari ke-20.';

  @override
  String get dayEidFitr => 'Aidilfitri';

  @override
  String get dayEidNote => 'Tidak boleh berpuasa pada hari raya.';

  @override
  String get daySixShawwal => 'Enam hari Syawal';

  @override
  String get daySixShawwalNote =>
      'Sesiapa berpuasa Ramadan lalu mengikutinya dengan enam hari Syawal, seolah-olah dia berpuasa sepanjang masa. Tidak semestinya berturut-turut.';

  @override
  String get dayDhulHijjah => 'Sepuluh hari pertama Zulhijah';

  @override
  String get dayDhulHijjahNote =>
      'Amal soleh pada hari-hari ini lebih baik daripada hari-hari lain.';

  @override
  String get dayTarwiyah => 'Hari Tarwiyah';

  @override
  String get dayTarwiyahNote => 'Jemaah haji menuju ke Mina.';

  @override
  String get dayArafah => 'Hari Arafah';

  @override
  String get dayArafahNote =>
      'Puasanya diharapkan menghapuskan dosa setahun sebelum dan setahun selepasnya. Nabi ﷺ tidak berpuasa semasa wukuf di Arafah.';

  @override
  String get dayEidAdha => 'Aidiladha';

  @override
  String get dayTashriq => 'Hari Tasyrik';

  @override
  String get dayTashriqNote =>
      'Hari makan dan minum. Hanya jemaah haji yang tidak mendapat haiwan hadyu boleh berpuasa.';

  @override
  String get fastWeekly => 'Isnin dan Khamis';

  @override
  String get fastWeeklyNote =>
      'Nabi ﷺ sentiasa mengutamakan puasa pada hari Isnin dan Khamis.';

  @override
  String get fastWhite => 'Hari-hari putih';

  @override
  String get fastWhiteNote => 'Hari ke-13, 14 dan 15 bulan Hijrah.';

  @override
  String get fastSpecial => 'Arafah, Asyura dan Syawal';

  @override
  String get fastSpecialNote =>
      'Sebelum Arafah, Tasu\'a dan Asyura, dan pada petang Aidilfitri bagi enam hari Syawal.';

  @override
  String get fastReminders => 'Peringatan puasa';

  @override
  String get fastRemindersHint =>
      'Pada petang sebelumnya, supaya anda dapat berniat dan merancang sahur.';

  @override
  String get fastRemindersPhone => 'Peringatan tiba dalam aplikasi Android.';

  @override
  String get fastReminderTime => 'Masa peringatan';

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

  @override
  String get sectionSleep => 'Tidur';

  @override
  String get sectionTravel => 'Perjalanan';

  @override
  String get sectionFood => 'Makanan';

  @override
  String get sectionFasting => 'Sahur dan iftar';

  @override
  String get duaMomentSuhoor => 'Waktu sahur';

  @override
  String get duaMomentIftar => 'Berbuka puasa';

  @override
  String get duaMomentSleep => 'Sebelum tidur';

  @override
  String get duaDailyAdhkar => 'Zikir harian';

  @override
  String get duaTimes => 'Sepanjang hari anda';

  @override
  String get duaGroupWorship => 'Umrah, Al-Quran dan Sunnah';

  @override
  String get duaGroupPeople => 'Doa untuk orang lain';

  @override
  String duaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n doa',
    );
    return '$_temp0';
  }

  @override
  String get duaContinue => 'Sambung dari tempat anda berhenti';

  @override
  String get duaAllSections => 'Semua doa';

  @override
  String get duaList => 'Senarai';

  @override
  String get duaAbout => 'Tentang doa ini';

  @override
  String get duaAboutSource => 'Sumber';

  @override
  String get duaWasiyyaHint => 'Doa yang diminta oleh keluarga dan rakan anda';

  @override
  String get duaRamadanLink => 'Doa sahur dan iftar';

  @override
  String get sourceAdapted => 'Disesuaikan';

  @override
  String get sourceWeak => 'sanad daif';

  @override
  String get tafsir => 'Tafsir';

  @override
  String get tafsirRead => 'Baca tafsir ayat ini';

  @override
  String get tafsirChoose => 'Pilih tafsir';

  @override
  String tafsirOtherLanguage(Object language) {
    return 'Belum ada tafsir dalam bahasa anda yang boleh diterbitkan oleh aplikasi. Tafsir ini dalam bahasa lain: $language. Anda boleh memilih bahasa yang lain.';
  }

  @override
  String tafsirSharedText(Object ayah) {
    return 'Tafsir ini tiada teks berasingan untuk ayat ini. Yang dipaparkan ialah teksnya untuk $ayah.';
  }

  @override
  String get tafsirMissing => 'Tafsir tidak dapat dibuka.';

  @override
  String get wordMeanings => 'Makna perkataan';

  @override
  String get previousAyah => 'Ayat sebelumnya';

  @override
  String get nextAyah => 'Ayat seterusnya';

  @override
  String sourceVersion(Object site, Object version) {
    return '$site, versi $version';
  }

  @override
  String get namesTitle => '99 Nama Allah';

  @override
  String get namesHint => 'Maknanya dan tempatnya dalam al-Quran';

  @override
  String get namesListNote =>
      'Senarai ini daripada Jami’ at-Tirmizi (3507). Menurut ulama hadis, ia dihimpunkan oleh seorang perawi, maka senarai lain berbeza.';

  @override
  String get hadithTitle => 'Perpustakaan hadis';

  @override
  String get hadithHint => 'Hadis mengikut topik, beserta penjelasannya';

  @override
  String get hadithSaved => 'Hadis disimpan';

  @override
  String get hadithSave => 'Simpan hadis';

  @override
  String get hadithUnsave => 'Buang daripada simpanan';

  @override
  String get hadithExplanation => 'Penjelasan';

  @override
  String get hadithLessons => 'Pengajaran daripada hadis';

  @override
  String get hadithOtherLanguage =>
      'Hadis ini belum diterjemahkan ke bahasa anda, jadi dipaparkan dalam bahasa Arab.';

  @override
  String get hadithMissing => 'Hadis tidak dapat dibuka.';

  @override
  String get nameInAyah => 'Dalam al-Quran';

  @override
  String get nameSenseInAyah => 'Maknanya dalam al-Quran';

  @override
  String get nameInHadith => 'Dalam hadis';

  @override
  String get nameOnlyInList =>
      'Kami tidak menemui ayat untuk nama ini; sumbernya senarai tersebut.';

  @override
  String get openAyah => 'Buka ayat';

  @override
  String get learnTitle => 'Baca dan pelajari';

  @override
  String get searchApp => 'Cari di seluruh aplikasi';

  @override
  String get searchAppHint => 'Ayat, doa, hadis, manasik atau alat';

  @override
  String get searchInApp => 'Dalam aplikasi';

  @override
  String get searchAyat => 'Ayat';

  @override
  String get searchMeaning => 'Terjemahan al-Quran';

  @override
  String get searchGuide => 'Manasik dan panduan';

  @override
  String searchShowAll(Object n) {
    return 'Tunjukkan semua ($n)';
  }

  @override
  String searchNothing(Object query) {
    return 'Tiada hasil untuk “$query”';
  }

  @override
  String get searchNothingHint =>
      'Cuba perkataan yang lebih pendek atau perkataan lain.';

  @override
  String get reciterSearch => 'Cari nama';

  @override
  String get reciterAll => 'Semua';

  @override
  String get reciterMurattal => 'Murattal';

  @override
  String get reciterMujawwad => 'Mujawwad';

  @override
  String get reciterTeaching => 'Pengajaran';

  @override
  String get reciterYours => 'Qari anda';

  @override
  String get reciterFavourite => 'Tambah ke kegemaran';

  @override
  String get reciterUnfavourite => 'Buang daripada kegemaran';

  @override
  String get reciterNoFavourites =>
      'Belum ada kegemaran. Sentuh bintang di sebelah qari.';

  @override
  String get reciterNotFound => 'Qari tidak ditemui.';

  @override
  String get reciterNothingSaved => 'Belum ada yang disimpan.';

  @override
  String reciterPlay(String name) {
    return 'Mainkan $name';
  }
}
