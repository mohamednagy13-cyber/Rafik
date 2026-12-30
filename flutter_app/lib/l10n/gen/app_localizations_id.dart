// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get small => 'Ula';

  @override
  String get middle => 'Wusta';

  @override
  String get aqabah => 'Aqabah';

  @override
  String get confirmReset => 'Konfirmasi Atur Ulang';

  @override
  String resetTheCurrentCounterOf(Object activeLapCount) {
    return 'Atur ulang penghitung ($activeLapCount dari 7)?';
  }

  @override
  String get cancel => 'Batal';

  @override
  String get reset => 'Atur ulang';

  @override
  String allahuAkbarPebbleOf7(Object before) {
    return 'Allahu Akbar — Kerikil $before dari 7';
  }

  @override
  String countedLapOf7(Object before) {
    return 'Putaran $before dari 7 dihitung';
  }

  @override
  String get gpsLapTitle => 'Hitung putaran dengan GPS';

  @override
  String get gpsLapOptional => 'Opsional. Ketukan selalu bisa dipakai.';

  @override
  String get gpsLapHowTawaf =>
      'Nyalakan saat Anda sejajar dengan Hajar Aswad. Ponsel bergetar setiap kali menghitung satu putaran.';

  @override
  String get gpsLapHowSai =>
      'Nyalakan di Safa, atau di ujung tempat putaran berikutnya dimulai. Ponsel bergetar setiap kali menghitung satu putaran.';

  @override
  String get gpsLapLimit =>
      'Di dalam Masjidil Haram GPS bisa meleset puluhan meter, sehingga putaran bisa terlewat atau salah hitung. Tetap ingat hitungan Anda sendiri.';

  @override
  String get gpsLapSeventh => 'Putaran ketujuh Anda konfirmasi sendiri.';

  @override
  String get gpsLapScreenOn =>
      'Biarkan aplikasi terbuka dan layar menyala. Lokasi Anda tetap di ponsel ini.';

  @override
  String get gpsLapTurnOn => 'Nyalakan hitungan GPS';

  @override
  String get gpsLapNoSignal =>
      'Mencari sinyal GPS yang baik. Untuk sementara, ketuk tiap putaran.';

  @override
  String get gpsLapAwayTawaf =>
      'Anda terlalu jauh dari Ka\'bah untuk hitungan GPS.';

  @override
  String get gpsLapAwaySai =>
      'Anda terlalu jauh dari Safa dan Marwah untuk hitungan GPS.';

  @override
  String get gpsLapWaitTawaf => 'Hitungan GPS dimulai sejajar Hajar Aswad.';

  @override
  String get gpsLapWaitSafa => 'Hitungan GPS dimulai di Safa.';

  @override
  String get gpsLapWaitMarwah => 'Hitungan GPS dimulai di Marwah.';

  @override
  String gpsLapFollowing(int lap) {
    return 'GPS mengikuti putaran $lap.';
  }

  @override
  String gpsLapCounted(int lap) {
    return 'GPS menghitung putaran $lap. Jika salah, urungkan.';
  }

  @override
  String get gpsLapUnsure =>
      'GPS tidak yakin tentang putaran ini. Ketuk saat selesai.';

  @override
  String get gpsLapConfirmLast =>
      'Putaran 7 tampaknya selesai. Ketuk setelah Anda menyelesaikannya.';

  @override
  String get gpsLapLocationOff => 'Lokasi mati. Nyalakan, atau terus mengetuk.';

  @override
  String get gpsLapDenied =>
      'Aplikasi ini tidak diizinkan memakai lokasi. Terus mengetuk.';

  @override
  String get gpsLapUnavailable =>
      'GPS tidak dapat dibaca saat ini. Terus mengetuk.';

  @override
  String gpsLapAlready(int lap) {
    return 'GPS baru saja menghitung putaran $lap.';
  }

  @override
  String get gpsLapCountAnyway => 'Hitung lagi';

  @override
  String get undo => 'Urungkan';

  @override
  String get tawaf => 'Tawaf';

  @override
  String get saI => 'Sa\'i';

  @override
  String get jamarat => 'Jamarat';

  @override
  String get completed => 'Selesai ✓';

  @override
  String get allahuAkbarTap => 'Allahu Akbar · Ketuk';

  @override
  String get tapAfterEachLap => 'Ketuk setiap selesai satu putaran';

  @override
  String get undo2 => 'Urungkan (-1)';

  @override
  String get favorites => 'Favorit';

  @override
  String get translation => 'Terjemahan';

  @override
  String get nightMode => 'Mode Malam';

  @override
  String get duas => 'Doa';

  @override
  String get umrah => 'Umrah';

  @override
  String get counter => 'Penghitung';

  @override
  String get qibla => 'Kiblat';

  @override
  String get search => 'Cari';

  @override
  String saved(Object favoritesCount) {
    return 'Tersimpan ($favoritesCount)';
  }

  @override
  String get wasiyya => 'Titipan Doa';

  @override
  String get prayerTimesQiblaUpdatedOffline =>
      'Jadwal salat & kiblat diperbarui dari GPS Anda ✓';

  @override
  String get locationServiceGpsIsOff =>
      'Layanan lokasi (GPS) mati. Aktifkan atau pilih kota dari daftar.';

  @override
  String get locationPermissionDeclinedYouCan =>
      'Izin lokasi ditolak. Anda dapat memilih kota secara manual.';

  @override
  String get locationPermissionIsBlockedIn =>
      'Izin lokasi diblokir di pengaturan perangkat. Pilih kota atau aktifkan di pengaturan.';

  @override
  String get gpsTimedOutIndoorsTry =>
      'GPS tidak merespons di dalam ruangan. Coba dekat jendela atau pilih kota dari daftar.';

  @override
  String get couldNotReadGpsRight =>
      'GPS tidak dapat dibaca. Pastikan lokasi aktif atau pilih kota.';

  @override
  String get n100Offline => '100% Offline';

  @override
  String get locating => 'Mencari lokasi...';

  @override
  String get useMyGps => 'Gunakan GPS Saya';

  @override
  String get cityMethod => 'Kota & Metode';

  @override
  String get privacyFirstCoordinatesStayStrictly =>
      'Privasi utama: koordinat tetap di perangkat Anda — tidak pernah dikirim ke server mana pun.';

  @override
  String get nextPrayer => 'SALAT BERIKUTNYA';

  @override
  String get inLabel => 'Dalam';

  @override
  String get qiblaCompass => 'Kompas Kiblat';

  @override
  String get nearTheKaaba => 'Dekat Ka\'bah';

  @override
  String get youAreInMakkahMay =>
      'Anda berada di Makkah — semoga Allah menerima umrah Anda';

  @override
  String get alignedWithTheQibla => 'Sudah menghadap kiblat ✓';

  @override
  String turnRight(Object deltaToQibla) {
    return 'Putar ke kanan $deltaToQibla°';
  }

  @override
  String turnLeft(Object deltaToQibla) {
    return 'Putar ke kiri $deltaToQibla°';
  }

  @override
  String distanceToKaabaKmMove(Object distanceToKaabaKm) {
    return 'Jarak ke Ka\'bah: $distanceToKaabaKm km · Gerakkan ponsel membentuk ∞ untuk kalibrasi';
  }

  @override
  String get orientNorth => 'Arahkan ke Utara:';

  @override
  String get liveCompassRotatesAutomaticallyOn =>
      'Kompas langsung berputar otomatis pada ponsel yang memiliki magnetometer.';

  @override
  String get todaySPrayerTimes => 'Jadwal Salat Hari Ini';

  @override
  String get next => 'Berikutnya';

  @override
  String get midnight => 'Tengah malam';

  @override
  String get last3rdTahajjud => 'Sepertiga malam terakhir (Tahajud)';

  @override
  String get openMorningAdhkar => 'Buka Zikir Pagi';

  @override
  String get openEveningAdhkar => 'Buka Zikir Petang';

  @override
  String get authenticPropheticRemembranceForThis =>
      'Zikir dari sunnah untuk waktu ini';

  @override
  String get cityPrayerCalculation => 'Kota & Perhitungan Salat';

  @override
  String get calculationMethod => 'Metode Perhitungan';

  @override
  String get asrJuristic => 'Mazhab Asar:';

  @override
  String get searchCityMakkahCairoJakarta =>
      'Cari kota (Makkah, Kairo, Jakarta...)';

  @override
  String stepOf(Object stepNumber, Object totalSteps) {
    return 'Langkah $stepNumber dari $totalSteps';
  }

  @override
  String get counter7 => 'Penghitung (7)';

  @override
  String get done => 'Selesai ✓';

  @override
  String get mark => 'Tandai';

  @override
  String dua(Object i) {
    return 'Doa $i';
  }

  @override
  String get stopAudio => 'Hentikan Audio';

  @override
  String get listenToDua => 'Dengarkan Doa';

  @override
  String get jamarat2 => 'Jamarat';

  @override
  String get counter2 => 'Penghitung';

  @override
  String get addPrayerRequest => 'Tambah Titipan Doa';

  @override
  String get personName => 'Nama';

  @override
  String get prayerRequest => 'Isi Doa';

  @override
  String get save => 'Simpan';

  @override
  String get goodnessInThisWorldHereafter => 'Kebaikan dunia & akhirat';

  @override
  String get personalDuaListWasiyya => 'Daftar Titipan Doa';

  @override
  String get saveNamesRequestsToPray =>
      'Simpan nama & permintaan doa untuk dibaca di depan Ka\'bah — 100% offline';

  @override
  String get addPrayerRequest2 => 'Tambah Titipan Doa';

  @override
  String get uncheckAll => 'Hapus semua centang';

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
    return 'Sudah didoakan ($doneCount)';
  }

  @override
  String get addYourParentsFamilyAnd =>
      'Tambahkan orang tua, keluarga, dan orang tercinta agar tidak lupa mendoakan mereka di Ka\'bah.';

  @override
  String get noItemsInThisFilter => 'Tidak ada item pada filter ini';

  @override
  String get delete => 'Hapus';

  @override
  String index(Object sectionTitle, Object list) {
    return 'Indeks $sectionTitle ($list)';
  }

  @override
  String get close => 'Tutup';

  @override
  String get saved2 => '★ Tersimpan';

  @override
  String get save2 => '★ Simpan';

  @override
  String get share => 'Bagikan';

  @override
  String positionOfTotal(Object index, Object total) {
    return '$index dari $total';
  }

  @override
  String get listen => 'Dengarkan';

  @override
  String stop(Object currentRep, Object totalReps) {
    return 'Berhenti ($currentRep/$totalReps)';
  }

  @override
  String get stop2 => 'Berhenti';

  @override
  String get nextDua => 'Doa Berikutnya';

  @override
  String get confirmLapReset => 'Konfirmasi Atur Ulang Putaran';

  @override
  String resetCounterCurrentlyOf7(Object modeName, Object count) {
    return 'Atur ulang penghitung $modeName (saat ini $count dari 7)?';
  }

  @override
  String get lap => '+ Putaran';

  @override
  String get duaTranslationTransliteration => 'Terjemahan & Transliterasi Doa';

  @override
  String get translit => 'Latin';

  @override
  String quranTranslationSource(String source) {
    return 'Terjemahan Al-Qur\'an: $source';
  }

  @override
  String get autoSystem => 'Ikuti Sistem';

  @override
  String get adhkarRemindersAndroidWidget => 'Pengingat Zikir & Widget';

  @override
  String get n100OfflineOnDeviceReminders =>
      'Pengingat 100% offline. Untuk memasang widget: tekan lama layar utama → Widget → Rafik.';

  @override
  String get scheduledOfflineRemindersTheHome =>
      'Pengingat offline & widget layar utama aktif pada aplikasi Android yang terpasang.';

  @override
  String get morningAdhkar => 'Zikir Pagi';

  @override
  String get eveningAdhkar => 'Zikir Petang';

  @override
  String get fridayAlKahfSalawat10 => 'Jumat (Al-Kahfi & Selawat · 10.00)';

  @override
  String get homeScreenWidgetUpdatedWith =>
      'Widget diperbarui dengan doa saat ini ✓';

  @override
  String get addTheWidgetFromYour =>
      'Pasang dulu widget dari layar utama Android Anda';

  @override
  String get syncWidget => 'Sinkronkan Widget';

  @override
  String get testReminderNotificationSent => 'Notifikasi percobaan terkirim ✓';

  @override
  String get testAlert => 'Uji Notifikasi';

  @override
  String get couldNotSaveImage => 'Gambar tidak dapat disimpan';

  @override
  String get formattedDuaCopiedForSharing => 'Doa disalin untuk dibagikan';

  @override
  String get shareDuaCard => 'Bagikan Kartu Doa';

  @override
  String get saveImagePng => 'Simpan Gambar PNG';

  @override
  String get copyText => 'Salin Teks';

  @override
  String get noMatchingDuasFound => 'Doa tidak ditemukan';

  @override
  String get searchResults => 'Hasil Pencarian';

  @override
  String get tryAnotherArabicKeywordSuch =>
      'Coba kata kunci lain, misalnya ampunan, rezeki, atau kesembuhan.';

  @override
  String get clearTheSearchBoxTo =>
      'Kosongkan kotak pencarian untuk kembali ke kartu Anda.';

  @override
  String get noFavoritesYet => 'Belum Ada Favorit';

  @override
  String get tapTheStarButtonOn =>
      'Ketuk tombol bintang pada kartu doa untuk menyimpannya di sini.';

  @override
  String get tapTheFavoritesButtonAgain =>
      'Ketuk tombol Favorit lagi untuk kembali.';

  @override
  String opened(Object effectiveAdhkarMode) {
    return '$effectiveAdhkarMode dibuka';
  }

  @override
  String showingFavorites(Object favoriteKeys) {
    return 'Menampilkan Favorit ($favoriteKeys)';
  }

  @override
  String silentReadingRepeatS(
    Object repNum,
    Object totalReps,
    Object remainingSec,
  ) {
    return 'Baca senyap — ulangan ($repNum / $totalReps) • $remainingSec dtk';
  }

  @override
  String silentAutoAdvanceNextIn(Object remainingSec) {
    return 'Lanjut otomatis — berikutnya dalam $remainingSec dtk';
  }

  @override
  String finishedMovingToNextCard(Object remainingSec) {
    return 'Selesai — kartu berikutnya dalam $remainingSec dtk';
  }

  @override
  String cachingQuranRecitationsOffline0(Object items) {
    return 'Menyimpan tilawah Quran untuk offline (0 / $items)...';
  }

  @override
  String savingOfflineAudio(Object completed, Object total, Object pct) {
    return 'Menyimpan audio offline: $completed / $total ($pct%)';
  }

  @override
  String get allQuranRecitationsCachedReady =>
      'Semua tilawah tersimpan! Siap didengarkan offline.';

  @override
  String get darkGold => 'Hitam dan emas (malam)';

  @override
  String get haramEmerald => 'Zamrud Haram';

  @override
  String get pureDaylight => 'Terang';

  @override
  String get warmParchment => 'Hitam dan emas (siang)';

  @override
  String get ummAlQuraMakkah => 'Umm al-Qura (Makkah)';

  @override
  String get muslimWorldLeague => 'Liga Muslim Dunia';

  @override
  String get egyptianGeneralAuthority => 'Otoritas Umum Mesir';

  @override
  String get univOfIslamicSciencesKarachi => 'Univ. Ilmu Islam, Karachi';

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
      'Standar (Syafi\'i / Maliki / Hambali)';

  @override
  String get hanafi => 'Hanafi';

  @override
  String get standard => 'Standar';

  @override
  String get fajr => 'Subuh';

  @override
  String get sunrise => 'Terbit';

  @override
  String get dhuhr => 'Zuhur';

  @override
  String get asr => 'Asar';

  @override
  String get maghrib => 'Magrib';

  @override
  String get isha => 'Isya';

  @override
  String get zikrUmrahDuas => 'Rafik · Harian, Umrah & Haji';

  @override
  String searchAllDuas(int count) {
    return 'Cari di $count doa...';
  }

  @override
  String get settingsTheme => 'Pengaturan & Tema';

  @override
  String get language => 'Bahasa';

  @override
  String get appearance => 'Tampilan';

  @override
  String get duaTypographySize => 'Ukuran Huruf Doa';

  @override
  String get offlineQuranAudio => 'Audio Quran Offline';

  @override
  String get cacheMisharyAlafasyQuranRecitations =>
      'Simpan tilawah Mishary Alafasy agar bisa didengarkan tanpa internet.';

  @override
  String get saveAllQuranAudioOffline => 'Simpan Semua Audio Quran';

  @override
  String get allQuranAudioSavedOffline => 'Semua Audio Quran Tersimpan';

  @override
  String get previous => 'Sebelumnya';

  @override
  String get readySwipeOrTapNext =>
      'Siap — geser atau ketuk Berikutnya untuk tilawah berkelanjutan';

  @override
  String get silentModeAutoAdvancesBy =>
      'Mode senyap — lanjut otomatis sesuai durasi baca';

  @override
  String get autoAudioEnabled2 => 'Audio otomatis aktif';

  @override
  String get playbackStopped => 'Pemutaran dihentikan';

  @override
  String get recitingHolyQuranVerse => 'Melantunkan ayat Al-Quran...';

  @override
  String get recitingSupplication => 'Melantunkan doa...';

  @override
  String get finishedRecitingTapNextTo =>
      'Selesai — ketuk Berikutnya untuk melanjutkan';

  @override
  String get morning4Am11Am => 'Pagi (04.00 – 11.00)';

  @override
  String get evening4Pm11Pm => 'Petang (16.00 – 23.00)';

  @override
  String get umrahRites => 'Manasik Umrah';

  @override
  String get holyQuran => 'Al-Quran';

  @override
  String get sunnahDuas => 'Doa Sunnah';

  @override
  String get spouseKids => 'Pasangan & Anak';

  @override
  String get kinship => 'Kerabat';

  @override
  String get friends => 'Sahabat';

  @override
  String get ummahDeceased => 'Umat & Almarhum';

  @override
  String completed2(Object current, Object target) {
    return 'Selesai ($current / $target)';
  }

  @override
  String repeatCounterTap(Object current, Object target) {
    return 'Hitungan: $current / $target (Ketuk)';
  }

  @override
  String get completedAllUmrahRitesMay =>
      'Semua doa umrah selesai. Semoga Allah menerima umrah Anda!';

  @override
  String get completedAdhkarMayAllahProtect =>
      'Zikir selesai. Semoga Allah melindungi Anda.';

  @override
  String get completedAllHolyQuranDuas => 'Semua doa Al-Quran selesai.';

  @override
  String get completedAllPropheticSunnahDuas => 'Semua doa sunnah selesai.';

  @override
  String get completedAllDuasInThis => 'Semua doa di bagian ini selesai.';

  @override
  String get sectionMorningAdhkar => 'Zikir Pagi';

  @override
  String get sectionEveningAdhkar => 'Zikir Petang';

  @override
  String get morningAdhkarSwitched => 'Beralih ke Zikir Pagi';

  @override
  String get eveningAdhkarSwitched => 'Beralih ke Zikir Petang';

  @override
  String get loopOn => 'Mengulang doa ini untuk dihafal';

  @override
  String get loopOff => 'Pengulangan doa dimatikan';

  @override
  String qiblaBearingDistance(Object degrees, Object direction, Object km) {
    return 'Arah Kiblat: $degrees° ($direction) · $km km';
  }

  @override
  String get duaCardDownloaded => 'Kartu doa berhasil diunduh';

  @override
  String duaCardSaved(Object filename) {
    return 'Kartu doa disimpan: $filename';
  }

  @override
  String get shareBrand => 'Rafik · Harian, Umrah & Haji (Offline)';

  @override
  String get translationOff => 'Mati';

  @override
  String get sourceQuran => 'Al-Quran';

  @override
  String get sourceHadith => 'Hadis';

  @override
  String get sourceAthar => 'Atsar sahabat';

  @override
  String get sourceGeneral => 'Doa umum';

  @override
  String get tagHealing => 'Kesembuhan';

  @override
  String get tagProvision => 'Rezeki';

  @override
  String get tagChildren => 'Anak saleh';

  @override
  String get tagRelief => 'Kelapangan';

  @override
  String get tagMercy => 'Rahmat & Ampunan';

  @override
  String get tagSuccess => 'Kesuksesan';

  @override
  String get toolChecklist => 'Daftar Siap';

  @override
  String get toolWayBack => 'Jalan Pulang';

  @override
  String get toolEmergency => 'Darurat';

  @override
  String get checklistTitle => 'Persiapan & Bawaan';

  @override
  String get checklistResetQuestion => 'Hapus semua centang dan mulai lagi?';

  @override
  String get checklistDocuments => 'Dokumen';

  @override
  String get checklistClothing => 'Ihram & Pakaian';

  @override
  String get checklistHealth => 'Kesehatan';

  @override
  String get checklistPhoneMoney => 'Ponsel & Uang';

  @override
  String get checklistBeforeTravel => 'Sebelum Berangkat';

  @override
  String get itemPassport => 'Paspor (periksa masa berlakunya)';

  @override
  String get itemVisa => 'Visa dan izin umrah atau haji';

  @override
  String get itemCopies => 'Salinan paspor dan visa';

  @override
  String get itemVaccines => 'Sertifikat vaksin (periksa aturan terbaru)';

  @override
  String get itemBooking => 'Alamat hotel dan pemesanan perjalanan';

  @override
  String get itemIhram => 'Pakaian ihram, beserta cadangan';

  @override
  String get itemClothes => 'Pakaian nyaman dan sopan';

  @override
  String get itemFootwear => 'Alas kaki nyaman yang sudah biasa dipakai';

  @override
  String get itemBeltBag => 'Tas pinggang untuk ponsel dan uang';

  @override
  String get itemUnscented => 'Sabun dan perlengkapan mandi tanpa parfum';

  @override
  String get itemMedicines => 'Obat pribadi beserta resepnya';

  @override
  String get itemFirstAid => 'Plester dan P3K dasar';

  @override
  String get itemBottle => 'Botol minum isi ulang';

  @override
  String get itemSun => 'Pelindung matahari, misalnya payung';

  @override
  String get itemSim => 'Kartu SIM Saudi atau roaming';

  @override
  String get itemCharger => 'Pengisi daya dan power bank';

  @override
  String get itemMoney => 'Uang tunai dan kartu bank';

  @override
  String get itemOfflineAudio => 'Simpan audio untuk offline (di Pengaturan)';

  @override
  String get itemRawdah => 'Pesan kunjungan Raudhah di Nusuk';

  @override
  String get itemLearnSteps => 'Pelajari langkah umrah di panduan';

  @override
  String get itemContacts => 'Tambahkan ketua rombongan ke kontak darurat';

  @override
  String get itemFamily => 'Beri tahu keluarga rencana perjalanan';

  @override
  String get openNusuk => 'Buka Nusuk';

  @override
  String get emergencyTitle => 'Nomor Darurat';

  @override
  String get emergencyInsideSaudi =>
      'Nomor ini berlaku di dalam Arab Saudi kecuali disebutkan lain.';

  @override
  String get numberUnified =>
      'Darurat terpadu (Makkah, Madinah, Riyadh, Timur)';

  @override
  String get numberAmbulance => 'Ambulans (Bulan Sabit Merah)';

  @override
  String get numberCivilDefense =>
      'Pertahanan Sipil (kebakaran dan penyelamatan)';

  @override
  String get numberPolice => 'Polisi';

  @override
  String get numberHealth => 'Layanan Kementerian Kesehatan';

  @override
  String get numberPilgrimCare =>
      'Pusat layanan jamaah (Kementerian Haji dan Umrah)';

  @override
  String get numberPilgrimCareAbroad => 'Layanan jamaah, juga dari luar negeri';

  @override
  String get myContacts => 'Kontak Saya';

  @override
  String get myContactsHint =>
      'Ketua rombongan, keluarga, atau kedutaan negara Anda. Hanya tersimpan di ponsel ini.';

  @override
  String get addContact => 'Tambah Kontak';

  @override
  String get contactName => 'Nama';

  @override
  String get contactPhone => 'Nomor telepon';

  @override
  String contactDeleteQuestion(Object name) {
    return 'Hapus $name dari kontak Anda?';
  }

  @override
  String get call => 'Telepon';

  @override
  String numberCopied(Object number) {
    return 'Nomor disalin: $number';
  }

  @override
  String get wayBackTitle => 'Temukan Jalan Pulang';

  @override
  String get wayBackHint =>
      'Simpan tempat saat Anda berdiri di pintu masuknya. Berfungsi tanpa internet dan hanya tersimpan di ponsel ini.';

  @override
  String get placeHotel => 'Hotel';

  @override
  String get placeTent => 'Tenda atau titik kumpul';

  @override
  String get saveThisPlace => 'Simpan posisi saya sekarang';

  @override
  String get updatePlace => 'Ganti dengan posisi saya sekarang';

  @override
  String get placeReplaceQuestion =>
      'Ganti tempat tersimpan dengan posisi sekarang?';

  @override
  String placeWeakSignalQuestion(Object meters) {
    return 'Sinyal lemah: posisi bisa meleset $meters m. Tetap simpan?';
  }

  @override
  String get placeDeleteQuestion => 'Hapus tempat tersimpan ini?';

  @override
  String get placeCopied => 'Tautan lokasi disalin';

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
    return 'Akurasi posisi Anda sekitar $meters m';
  }

  @override
  String noCompassDirection(Object direction) {
    return 'Tanpa kompas: menuju arah $direction';
  }

  @override
  String get tryAgain => 'Coba lagi';

  @override
  String get linkCopied => 'Tautan disalin';

  @override
  String counterDoneTitle(Object name) {
    return '$name selesai';
  }

  @override
  String get counterDoneMessage => 'Semoga Allah menerimanya dari Anda.';

  @override
  String nextStepInGuide(Object step) {
    return 'Berikutnya di panduan: $step';
  }

  @override
  String get openGuideStep => 'Buka langkah ini';

  @override
  String get startSaiCounter => 'Mulai penghitung Sa\'i';

  @override
  String nextPillar(Object pillar) {
    return 'Berikutnya: $pillar';
  }

  @override
  String get counterStartAgain => 'Mulai hitungan baru';

  @override
  String get umrahCompleteTitle => 'Umrah Anda selesai';

  @override
  String get umrahAcceptMessage => 'Semoga Allah menerima umrah Anda.';

  @override
  String get hajjCompleteTitle => 'Haji Anda selesai';

  @override
  String get hajjAcceptMessage => 'Semoga Allah menerima haji Anda.';

  @override
  String get guideClearTicks => 'Hapus tanda untuk lain kali';

  @override
  String get quran => 'Al-Quran';

  @override
  String get suraList => 'Surah';

  @override
  String get juzList => 'Juz';

  @override
  String juzN(Object n) {
    return 'Juz $n';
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
    return 'Ayat ditemukan: $n';
  }

  @override
  String get khatmaTitle => 'Khatam Al-Quran';

  @override
  String get khatmaStart => 'Mulai khatam';

  @override
  String khatmaToday(Object place) {
    return 'Hari ini baca sampai $place';
  }

  @override
  String khatmaBehind(Object juz) {
    return 'Tertinggal $juz juz';
  }

  @override
  String khatmaDayOf(Object day, Object days) {
    return 'Hari ke-$day dari $days';
  }

  @override
  String khatmaProgress(Object percent) {
    return '$percent% Al-Quran terbaca';
  }

  @override
  String get continueReading => 'Lanjutkan membaca';

  @override
  String get startReading => 'Mulai membaca';

  @override
  String get khatmaStop => 'Hentikan khatam ini';

  @override
  String get khatmaStopQuestion =>
      'Hentikan khatam ini? Penanda Anda tetap tersimpan.';

  @override
  String get khatmaDone => 'Khatam selesai';

  @override
  String khatmaCompleted(Object n) {
    return 'Khatam selesai: $n';
  }

  @override
  String get khatmaNew => 'Mulai khatam baru';

  @override
  String get playFromHere => 'Putar dari ayat ini';

  @override
  String get markStoppedHere => 'Saya membaca sampai sini';

  @override
  String get bookmarkHere => 'Tempat Anda berhenti';

  @override
  String get ayahCopied => 'Ayat disalin';

  @override
  String get saveAudioFailed =>
      'Sebagian audio gagal disimpan. Periksa internet lalu coba lagi.';

  @override
  String nextSura(Object name) {
    return 'Berikutnya: $name';
  }

  @override
  String previousSura(Object name) {
    return 'Sebelumnya: $name';
  }

  @override
  String get sajda => 'Sajdah';

  @override
  String get quranSource =>
      'Teks Al-Quran: Tanzil Project (tanzil.net), rasm Utsmani, tanpa perubahan.';

  @override
  String get readerOptions => 'Opsi bacaan';

  @override
  String get viewPages => 'Mushaf';

  @override
  String get viewPagesHint =>
      'Halaman mushaf Madinah, baris demi baris. Sentuh ayat untuk membaca artinya. Ukuran teks berlaku untuk dua tampilan lainnya.';

  @override
  String get goToPage => 'Buka halaman';

  @override
  String get openPage => 'Buka';

  @override
  String get reciters => 'Qari';

  @override
  String get recitationNeedsInternet =>
      'Ayat ini belum tersimpan untuk qari ini. Sambungkan internet, atau simpan surahnya dulu.';

  @override
  String saveThisSura(String name) {
    return 'Simpan $name';
  }

  @override
  String get saveWholeQuran => 'Simpan seluruh Al-Quran';

  @override
  String saveWholeQuranConfirm(String reciter, String size) {
    return 'Seluruh Al-Quran oleh $reciter memerlukan sekitar $size. Sebaiknya pakai Wi-Fi. Biarkan Rafik terbuka selama menyimpan; jika terhenti, nanti dilanjutkan dari situ.';
  }

  @override
  String get startSaving => 'Simpan';

  @override
  String get stopSaving => 'Hentikan';

  @override
  String savingAyat(int done, int total) {
    return 'Menyimpan $done dari $total ayat';
  }

  @override
  String suraSaved(String name) {
    return '$name tersimpan';
  }

  @override
  String surasSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count surah tersimpan',
      zero: 'Diputar lewat internet',
    );
    return '$_temp0';
  }

  @override
  String get wholeQuranSaved => 'Seluruh Al-Quran tersimpan';

  @override
  String get deleteAudio => 'Hapus audio tersimpan';

  @override
  String deleteAudioConfirm(String reciter) {
    return 'Hapus tilawah $reciter yang tersimpan dari ponsel ini?';
  }

  @override
  String get recitersNote =>
      'Tilawah: everyayah.com. Surah yang tersimpan diputar tanpa internet.';

  @override
  String get mushafSource =>
      'Halaman: mushaf Madinah, cetakan 1441 H. Teks dan font: DigitalKhatt.';

  @override
  String get viewContinuous => 'Bersambung';

  @override
  String get viewByAyah => 'Per ayat';

  @override
  String get quranScript => 'Rasm';

  @override
  String get scriptUthmani => 'Utsmani';

  @override
  String get scriptIndopak => 'IndoPak';

  @override
  String get indopakSource => 'Teks dan font IndoPak: DigitalKhatt.';

  @override
  String get meaning => 'Makna';

  @override
  String get meaningOff => 'Arab saja';

  @override
  String get meaningMissing =>
      'Terjemahan tidak dapat dibuka. Teks Arab tetap lengkap.';

  @override
  String get textSize => 'Ukuran huruf';

  @override
  String editionSource(String title, String site, String version) {
    return '$title. Dari $site, versi $version, tanpa perubahan.';
  }

  @override
  String pageN(int n) {
    return 'Halaman $n';
  }

  @override
  String get saveAyah => 'Simpan ayat';

  @override
  String get unsaveAyah => 'Hapus dari simpanan';

  @override
  String get savedAyat => 'Tersimpan';

  @override
  String get savedEmpty =>
      'Belum ada ayat tersimpan. Buka surah, sentuh ayat, lalu pilih “Simpan ayat”.';

  @override
  String get shareAsImage => 'Bagikan sebagai gambar';

  @override
  String ayahImageSaved(String filename) {
    return 'Gambar tersimpan: $filename';
  }

  @override
  String meaningMatches(String n) {
    return 'Ditemukan di terjemahan: $n';
  }

  @override
  String get worshipTitle => 'Hari ibadahku';

  @override
  String get worshipBegin => 'Mulai dengan satu amal hari ini';

  @override
  String worshipStreak(int n) {
    return '$n hari berturut-turut';
  }

  @override
  String worshipToday(int done, int total) {
    return 'Hari ini: $done dari $total';
  }

  @override
  String worshipCount(int done, int total) {
    return '$done dari $total';
  }

  @override
  String get worshipDeeds => 'Amal hari ini';

  @override
  String get worshipAuto =>
      'Rafik menandai yang kamu lakukan di aplikasi. Tandai sendiri sisanya.';

  @override
  String get deedPrayers => 'Salat lima waktu';

  @override
  String get deedPrayersHint => 'Dari catatan salatmu';

  @override
  String get deedQuranHint => 'Membaca, menghafal, atau mengulang';

  @override
  String get deedAdhkar => 'Zikir harian';

  @override
  String get deedAdhkarHint => 'Pagi, petang, atau setelah salat';

  @override
  String get deedTasbihHint => '33 atau lebih';

  @override
  String get deedKindness => 'Satu kebaikan';

  @override
  String get deedKindnessHint => 'Sedekah, silaturahmi, kata yang baik';

  @override
  String get worshipRowNow => 'Berturut-turut';

  @override
  String get worshipLongest => 'Terpanjang';

  @override
  String get worshipAllDays => 'Semua hari';

  @override
  String get worshipRest =>
      'Hari yang terlewat tidak mengurangi pohon kurma. Hari saat salat tidak wajib tidak memutus urutan.';

  @override
  String get worshipShowCard => 'Tampilkan pohon kurma di Hari Ini';

  @override
  String get palmStage0 => 'Benih';

  @override
  String get palmStage1 => 'Tunas';

  @override
  String get palmStage2 => 'Bibit';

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
      other: 'Tumbuh dari $n amal baik',
      zero: 'Tanamlah dengan amal baik pertamamu',
    );
    return '$_temp0';
  }

  @override
  String palmGarden(int n) {
    return '$n pohon kurma dewasa di kebunmu';
  }

  @override
  String get palmPicture =>
      'Hanya gambaran hari-harimu, tersimpan di ponsel ini. Pahala hanya di sisi Allah.';

  @override
  String get hifzTitle => 'Hafalan Quran';

  @override
  String get hifzHint => 'Sedikit setiap hari, beserta ulangannya';

  @override
  String get hifzStart => 'Mulai menghafal';

  @override
  String get hifzGoal => 'Yang dihafal';

  @override
  String get hifzWhole => 'Seluruh Quran';

  @override
  String get hifzOneJuz => 'Satu juz';

  @override
  String get hifzOneSura => 'Satu surah';

  @override
  String get hifzOrder => 'Mulai dari';

  @override
  String get hifzFromStart => 'Awal';

  @override
  String get hifzFromEnd => 'Surah pendek';

  @override
  String get hifzEachDay => 'Hafalan baru per hari';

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
    return 'Sekitar $n hari, sampai $date. Jika terlewat sehari, rencana menunggumu.';
  }

  @override
  String get hifzKnown => 'Yang sudah kuhafal';

  @override
  String get hifzKnownHint =>
      'Tandai yang sudah kamu hafal. Itu masuk ulangan dan tidak diberikan sebagai hafalan baru.';

  @override
  String hifzAllQuestion(String name) {
    return 'Apakah kamu hafal seluruh $name? Sisanya akan ditambahkan.';
  }

  @override
  String hifzForgetQuestion(String name) {
    return 'Keluarkan $name dari hafalanmu? Jadwal ulangannya hilang.';
  }

  @override
  String get hifzRemove => 'Keluarkan';

  @override
  String hifzPages(int n, int total) {
    return '$n dari $total halaman dihafal';
  }

  @override
  String get hifzLessThanPage => 'Kurang dari satu halaman dihafal';

  @override
  String get hifzNew => 'Hafalan baru hari ini';

  @override
  String get hifzMemorize => 'Hafalkan';

  @override
  String get hifzNewDone => 'Hafalan baru hari ini selesai';

  @override
  String get hifzOneMore => 'Ambil lagi';

  @override
  String get hifzReview => 'Ulangan hari ini';

  @override
  String get hifzNoReview => 'Tidak ada ulangan hari ini';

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
  String get hifzGoalDone =>
      'Semuanya sudah kamu hafal. Ulangan tetap berlanjut.';

  @override
  String get hifzChange => 'Ubah rencana';

  @override
  String get hifzSave => 'Simpan rencana';

  @override
  String get hifzStop => 'Hentikan rencana';

  @override
  String get hifzStopQuestion =>
      'Hentikan rencana? Yang sudah kamu hafal tetap diulang.';

  @override
  String get hifzRead => 'Baca';

  @override
  String get hifzFirstWords => 'Kata awal';

  @override
  String get hifzHidden => 'Tersembunyi';

  @override
  String get hifzTouchToShow => 'Lafalkan, lalu sentuh ayat untuk memeriksa';

  @override
  String hifzAyahHidden(int n) {
    return 'Ayat $n, tersembunyi. Sentuh untuk menampilkan.';
  }

  @override
  String hifzRepeatTimes(int n) {
    return 'Putar $n kali';
  }

  @override
  String get hifzRepeatOn => 'Ulangi sampai dihentikan';

  @override
  String get hifzLearned => 'Aku sudah hafal';

  @override
  String get hifzWell => 'Lancar';

  @override
  String get hifzAgain => 'Perlu diulang lagi';

  @override
  String hifzNext(String date) {
    return 'Ulangan berikutnya: $date';
  }

  @override
  String get hifzTeacher =>
      'Setorkan hafalan kepada guru bila bisa. Aplikasi tidak bisa mendengar kesalahan.';

  @override
  String get hifzJuzMap => 'Hafalanmu per juz';

  @override
  String get khatmaPlan => 'Rencanakan khatam';

  @override
  String get khatmaPlanHint => 'Khatamkan Al-Quran dalam 3 sampai 240 hari';

  @override
  String khatmaPagesADay(String date, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages halaman',
    );
    return 'Sekitar $_temp0 sehari, selesai pada $date';
  }

  @override
  String get khatmaStartsOver =>
      'Mulai lagi dari Al-Fatihah. Ayat tersimpan tetap ada.';

  @override
  String get khatmaWithRamadan => 'Selesai bersama Ramadan';

  @override
  String get oneDayLess => 'Kurangi satu hari';

  @override
  String get oneDayMore => 'Tambah satu hari';

  @override
  String get ramadan => 'Ramadan';

  @override
  String get ramadanTimetable => 'Jadwal Ramadan';

  @override
  String ramadanInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ramadan diperkirakan $n hari lagi',
      one: 'Ramadan diperkirakan besok',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int n) {
    return 'Ramadan hari ke-$n';
  }

  @override
  String get suhoorEnds => 'Sahur berakhir';

  @override
  String get iftar => 'Buka puasa';

  @override
  String get imsak => 'Imsak';

  @override
  String get showImsakTitle => 'Tampilkan imsak';

  @override
  String get showImsakHint =>
      '10 menit sebelum Subuh, sebagai kehati-hatian. Puasa dimulai saat Subuh.';

  @override
  String ramadanBegins(String date) {
    return 'Hari pertama: $date';
  }

  @override
  String get ramadanMoonHint =>
      'Dihitung lebih awal. Jika negara Anda mengumumkan hari lain, geser di sini. Tanggal Hijriah berubah di seluruh aplikasi.';

  @override
  String get oneDayEarlier => 'Sehari lebih awal';

  @override
  String get oneDayLater => 'Sehari lebih lambat';

  @override
  String get ramadanLastDay =>
      'Hari ke-30 berpuasa hanya jika hilal tidak terlihat pada tanggal 29.';

  @override
  String get ramadanKhatma => 'Baca satu juz sehari';

  @override
  String get ramadanKhatmaHint => 'Sentuh juz di jadwal untuk membacanya.';

  @override
  String get dayColumn => 'Hari';

  @override
  String khatmaDays(int count) {
    return '$count hari';
  }

  @override
  String get khatmaTodayDone => 'Bacaan hari ini selesai';

  @override
  String get ramadanPlanTab => 'Rencana';

  @override
  String get ramadanTimesTab => 'Jadwal';

  @override
  String get ramadanPrepare => 'Persiapan Ramadan';

  @override
  String ramadanPlanDone(int done, int total) {
    return '$done dari $total selesai';
  }

  @override
  String get ramadanPlanPrivate =>
      'Tanda ini hanya untuk Anda. Yang kosong tidak dihitung terlewat.';

  @override
  String get ramadanEachDay => 'Sedikit setiap hari';

  @override
  String get ramadanEachDayNote =>
      'Amalan yang paling dicintai Allah adalah yang paling terus-menerus, meskipun sedikit.';

  @override
  String get ramadanBefore => 'Sebelum bulan tiba';

  @override
  String get ramadanPlanAdd => 'Tambah milik Anda';

  @override
  String get ramadanPlanAddHint => 'Misalnya: menelepon orang tua';

  @override
  String get ramadanPlanRemove => 'Hapus baris ini dari setiap hari?';

  @override
  String nightBegins(int n) {
    return 'Petang ini mulai malam ke-$n';
  }

  @override
  String get taskFast => 'Puasa';

  @override
  String get taskFastNote =>
      'Jika sakit atau bepergian, gantilah pada hari lain.';

  @override
  String get taskPrayers => 'Salat lima waktu tepat waktu';

  @override
  String taskPrayersMarked(int n) {
    return '$n dari 5 ditandai sudah salat';
  }

  @override
  String get taskQuran => 'Membaca Al-Qur\'an';

  @override
  String get taskAdhkar => 'Zikir pagi dan petang';

  @override
  String get taskVoluntary => 'Puasa sunah hari ini';

  @override
  String get taskVoluntaryNote =>
      'Jangan berpuasa sehari atau dua hari sebelum Ramadan, kecuali jika itu hari puasa kebiasaan Anda.';

  @override
  String get taskIftarDua => 'Doa berbuka';

  @override
  String get taskNight => 'Tarawih atau salat malam';

  @override
  String get taskNightNote =>
      'Siapa yang salat malam di bulan Ramadan dengan iman dan mengharap pahala, dosanya yang lalu diampuni.';

  @override
  String get taskCharity => 'Bersedekah';

  @override
  String get taskCharityNote =>
      'Nabi ﷺ adalah orang yang paling dermawan, terlebih lagi di bulan Ramadan.';

  @override
  String get taskQadr => 'Mencari Lailatulqadar';

  @override
  String get taskQadrNote =>
      'Carilah pada malam ganjil di sepuluh malam terakhir, dan ucapkan:';

  @override
  String get taskQadrDua =>
      'Ya Allah, Engkau Maha Pemaaf dan menyukai maaf, maka maafkanlah aku.';

  @override
  String get taskZakat => 'Zakat fitrah';

  @override
  String get taskZakatNote =>
      'Ditunaikan sebelum orang berangkat salat Id, untuk yang kecil dan yang dewasa.';

  @override
  String get prepMakeUp => 'Mengganti puasa Ramadan lalu';

  @override
  String get prepMakeUpNote =>
      'Aisyah radhiyallahu ‘anha mengganti puasanya pada bulan Syakban.';

  @override
  String get prepTimes => 'Periksa jadwal kota Anda';

  @override
  String get prepDoctor => 'Tanyakan dokter soal obat dan puasa';

  @override
  String get prepDuas => 'Tulis doa yang ingin Anda panjatkan';

  @override
  String get prepCharity => 'Sisihkan untuk sedekah dan memberi buka puasa';

  @override
  String get prepCharityNote =>
      'Siapa yang memberi buka orang berpuasa, baginya pahala seperti orang itu.';

  @override
  String get ayahImageAction => 'Gambar atau wallpaper';

  @override
  String get cardSquare => 'Persegi';

  @override
  String get cardStory => 'Story';

  @override
  String get cardLock => 'Layar kunci';

  @override
  String get cardBackground => 'Latar';

  @override
  String get cardTextSize => 'Ukuran teks';

  @override
  String get cardMeaning => 'Tampilkan arti';

  @override
  String get cardMeaningNoRoom => 'Tidak ada ruang untuk arti di layar kunci.';

  @override
  String get cardTooLong => 'Ayat ini terlalu panjang untuk layar kunci.';

  @override
  String get lockSet => 'Pasang di layar kunci';

  @override
  String get lockAsk => 'Ganti gambar layar kunci sekarang?';

  @override
  String get lockDone => 'Layar kunci Anda sudah diganti.';

  @override
  String get lockFailed =>
      'Ponsel tidak mengizinkannya. Simpan gambar, lalu pilih di pengaturan wallpaper.';

  @override
  String get lockByHand =>
      'Simpan gambar, lalu pilih di pengaturan wallpaper ponsel.';

  @override
  String get bgCloth => 'Kain hitam';

  @override
  String get bgMarble => 'Marmer putih';

  @override
  String get bgKaaba => 'Ka\'bah';

  @override
  String get bgStars => 'Langit malam';

  @override
  String get bgLanterns => 'Lentera';

  @override
  String get bgDunes => 'Bukit pasir';

  @override
  String get bgMist => 'Bukit berkabut';

  @override
  String get bgSea => 'Laut';

  @override
  String get greetingCards => 'Kartu ucapan';

  @override
  String get greetingCardsHint => 'Untuk Ramadan, Id, Haji, dan Umrah';

  @override
  String get greetingMessage => 'Pesan';

  @override
  String get greetingFrom => 'Nama Anda (opsional)';

  @override
  String get greetingOther => 'Pesan lain';

  @override
  String get greetingFriday => 'Jumat';

  @override
  String get greetingThanks => 'Terima kasih';

  @override
  String get greetRamadan1 =>
      'Semoga Allah menyampaikan kita ke Ramadan dalam keadaan sehat, serta menerima puasa dan salat kita.';

  @override
  String get greetRamadan2 =>
      'Selamat menjalani Ramadan yang penuh berkah untuk Anda dan keluarga.';

  @override
  String get greetEid => 'Semoga Allah menerima amal kami dan Anda.';

  @override
  String get greetEidFitr2 =>
      'Selamat Idulfitri untuk Anda dan keluarga. Semoga kebahagiaan Anda langgeng.';

  @override
  String get greetEidAdha2 =>
      'Semoga Allah menerima kurban dan amal baik Anda.';

  @override
  String get greetHajj1 =>
      'Semoga Allah menerima haji Anda, mengampuni Anda, dan memulangkan Anda dengan selamat.';

  @override
  String get greetHajj2 => 'Ingatlah kami dalam doa Anda di hari Arafah.';

  @override
  String get greetUmrah1 =>
      'Semoga Allah menerima umrah Anda dan mengundang Anda kembali ke Rumah-Nya.';

  @override
  String get greetUmrah2 => 'Ingatlah kami dalam doa Anda di dekat Ka\'bah.';

  @override
  String get greetFriday1 => 'Perbanyaklah selawat kepada Nabi ﷺ hari ini.';

  @override
  String get greetFriday2 =>
      'Hari ini ada satu waktu dikabulkannya doa. Ingatlah kami dalam doa Anda.';

  @override
  String get greetThanks1 => 'Semoga Allah membalas Anda dengan kebaikan.';

  @override
  String get greetThanks2 =>
      'Terima kasih atas kebaikan Anda. Semoga Allah memberkahi Anda dan keluarga.';

  @override
  String get azanAlertsTitle => 'Azan & Pengingat Salat';

  @override
  String get azanAlertsSubtitle =>
      'Alarm Azan & pengingat sebelum salat 100% offline di perangkat Anda.';

  @override
  String get azanMasterToggle => 'Aktifkan Azan saat Waktu Salat';

  @override
  String get azanPrayersLabel => 'Salat';

  @override
  String get prePrayerReminder => 'Ingatkan Sebelum Salat Berikutnya';

  @override
  String get prePrayerOff => 'Mati';

  @override
  String prePrayerMins(int minutes) {
    return '$minutes mnt';
  }

  @override
  String get muadhinVoiceLabel => 'Suara Azan (Muazin)';

  @override
  String get muadhinMakkah => 'Makkah · Syekh Ali Mulla';

  @override
  String get muadhinMadinah => 'Madinah · Syekh Essam Bukhari';

  @override
  String get muadhinAlafasy => 'Syekh Mishary Alafasy';

  @override
  String get muadhinAbdulBasit => 'Syekh Abdul Basit';

  @override
  String get muadhinRifat => 'Syekh Muhammad Rifat';

  @override
  String get previewAzan => 'Pratinjau';

  @override
  String get stopAzan => 'Berhenti';

  @override
  String get testAzanBtn => 'Uji Azan';

  @override
  String get azanTestStarted =>
      'Memutar uji Azan… ketuk Berhenti di notifikasi untuk mematikan.';

  @override
  String get azanTestStartedIphone =>
      'Pengingat azan muncul dalam 5 detik. Kunci ponsel Anda untuk mencobanya seperti sebenarnya.';

  @override
  String get azanIphoneNote =>
      'Di iPhone, pengingat memutar awal azan karena Apple membatasi suara pengingat hingga 30 detik. Ketuk pengingat untuk mendengar azan lengkap. Buka Rafik setiap beberapa hari agar pengingat terus berjalan.';

  @override
  String get trackerTitle => 'Salat saya';

  @override
  String get trackerHint => 'Sentuh salat setelah Anda mengerjakannya';

  @override
  String get trackerPrivate => 'Hanya disimpan di ponsel ini.';

  @override
  String get trackerPrayed => 'Sudah salat';

  @override
  String get trackerMissed => 'Terlewat';

  @override
  String get trackerNotYet => 'Belum waktunya';

  @override
  String get trackerNotRequired => 'Tidak wajib';

  @override
  String get trackerNotMarked => 'Belum ditandai';

  @override
  String get trackerDayOff => 'Salat tidak wajib bagi saya pada hari ini';

  @override
  String get trackerDayOffHint =>
      'Misalnya saat haid. Sisa salat hari itu tidak ditambahkan ke qada.';

  @override
  String get trackerPreviousWeek => 'Pekan sebelumnya';

  @override
  String get trackerNextWeek => 'Pekan berikutnya';

  @override
  String get qadaTitle => 'Salat yang perlu diqada';

  @override
  String get qadaEmpty =>
      'Belum ada. Salat yang Anda tandai terlewat ditambahkan di sini.';

  @override
  String get qadaMadeUp => 'Sudah qada satu';

  @override
  String get qadaAddPeriod => 'Tambah satu masa';

  @override
  String get qadaAddPeriodHint =>
      'Berapa hari? Setiap hari menambah satu dari masing-masing lima salat. Satu tahun Hijriah sekitar 354 hari.';

  @override
  String get qadaCorrect => 'Perbaiki jumlah';

  @override
  String get qadaAdvice =>
      'Ulama berbeda pendapat tentang mengqada salat dari masa yang panjang. Tanyakan keadaan Anda kepada ulama.';

  @override
  String get hijriCalendar => 'Kalender Hijriah';

  @override
  String get calendarToday => 'Hari ini';

  @override
  String get calendarPreviousMonth => 'Bulan sebelumnya';

  @override
  String get calendarNextMonth => 'Bulan berikutnya';

  @override
  String get calendarFast => 'Puasa sunah';

  @override
  String get calendarOccasion => 'Hari penting';

  @override
  String get calendarComingUp => 'Yang akan datang';

  @override
  String get calendarTomorrow => 'Besok';

  @override
  String calendarInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hari lagi',
    );
    return '$_temp0';
  }

  @override
  String get calendarCorrection => 'Perbaiki tanggal Hijriah';

  @override
  String get calendarDayForward => 'Majukan tanggal satu hari';

  @override
  String get calendarDayBack => 'Mundurkan tanggal satu hari';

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
    return 'Jami\' at-Tirmidzi $n';
  }

  @override
  String get dayNewYear => 'Tahun baru Hijriah';

  @override
  String get dayNewYearNote => 'Hari pertama tahun Hijriah.';

  @override
  String get dayTasua => 'Tasua';

  @override
  String get dayTasuaNote =>
      'Nabi ﷺ berniat berpuasa pada tanggal 9 di tahun berikutnya.';

  @override
  String get dayAshura => 'Asyura';

  @override
  String get dayAshuraNote =>
      'Puasanya diharapkan menghapus dosa setahun sebelumnya.';

  @override
  String get dayRamadanNote => 'Bulan puasa.';

  @override
  String get dayLastTen => 'Sepuluh malam terakhir Ramadan';

  @override
  String get dayLastTenNote =>
      'Lailatulqadar dicari pada malam-malam ini. Malam pertama dimulai pada petang tanggal 20.';

  @override
  String get dayEidFitr => 'Idulfitri';

  @override
  String get dayEidNote => 'Tidak boleh berpuasa pada hari raya.';

  @override
  String get daySixShawwal => 'Enam hari Syawal';

  @override
  String get daySixShawwalNote =>
      'Siapa berpuasa Ramadan lalu enam hari Syawal, seakan-akan berpuasa sepanjang masa. Tidak harus berturut-turut.';

  @override
  String get dayDhulHijjah => 'Sepuluh hari pertama Zulhijah';

  @override
  String get dayDhulHijjahNote =>
      'Amal saleh pada hari-hari ini lebih utama daripada hari lain.';

  @override
  String get dayTarwiyah => 'Hari Tarwiyah';

  @override
  String get dayTarwiyahNote => 'Jemaah haji menuju Mina.';

  @override
  String get dayArafah => 'Hari Arafah';

  @override
  String get dayArafahNote =>
      'Puasanya diharapkan menghapus dosa setahun sebelum dan sesudahnya. Nabi ﷺ tidak berpuasa saat wukuf di Arafah.';

  @override
  String get dayEidAdha => 'Iduladha';

  @override
  String get dayTashriq => 'Hari Tasyrik';

  @override
  String get dayTashriqNote =>
      'Hari makan dan minum. Hanya jemaah haji yang tidak mendapat hewan hadyu yang boleh berpuasa.';

  @override
  String get fastWeekly => 'Senin dan Kamis';

  @override
  String get fastWeeklyNote =>
      'Nabi ﷺ biasa mengutamakan puasa Senin dan Kamis.';

  @override
  String get fastWhite => 'Ayyamul Bidh';

  @override
  String get fastWhiteNote => 'Tanggal 13, 14 dan 15 bulan Hijriah.';

  @override
  String get fastSpecial => 'Arafah, Asyura dan Syawal';

  @override
  String get fastSpecialNote =>
      'Sebelum Arafah, Tasua dan Asyura, serta pada malam setelah Idulfitri untuk enam hari Syawal.';

  @override
  String get fastReminders => 'Pengingat puasa';

  @override
  String get fastRemindersHint =>
      'Pada petang sebelumnya, agar Anda dapat berniat dan menyiapkan sahur.';

  @override
  String get fastRemindersPhone => 'Pengingat muncul di aplikasi Android.';

  @override
  String get fastReminderTime => 'Waktu pengingat';

  @override
  String get khatmaDailyReminder => 'Pengingat Khatam Harian';

  @override
  String get khatmaReminderHint =>
      'Mengingatkan target bacaan harian jika belum selesai.';

  @override
  String khatmaRemainingJuz(Object juz) {
    return '$juz Juz';
  }

  @override
  String get shareAppBtn => 'Bagikan Aplikasi Rafik';

  @override
  String get shareAppSubtitle =>
      'Bagikan aplikasi gratis, bebas iklan, dan offline ini ke keluarga & teman.';

  @override
  String shareAppMessage(int count) {
    return 'Coba Rafik: Harian, Umrah & Haji (100% gratis & offline) — Al-Qur\'an, Khatam, Azan, $count Doa & Panduan Umrah/Haji:\nAndroid: https://play.google.com/store/apps/details?id=com.umrahduas.umrah_duas\nWeb: https://umrah-duas-companion.web.app';
  }

  @override
  String get shareAppCopied => 'Pesan & tautan aplikasi disalin ✓';

  @override
  String get sectionAfterPrayerAdhkar => 'Zikir Setelah Salat';

  @override
  String get afterPrayerPill => 'Setelah Salat';

  @override
  String get afterPrayerSwitched => 'Zikir Setelah Salat dipilih';

  @override
  String get guideNextStop => 'Tahap Berikutnya';

  @override
  String get guidePrevStop => 'Sebelumnya';

  @override
  String get guideDoneNext => 'Selesai · Lanjut';

  @override
  String get navToday => 'Hari ini';

  @override
  String get navPilgrimage => 'Manasik';

  @override
  String get navPrayer => 'Salat';

  @override
  String get umrahHajjTitle => 'Umrah & Haji';

  @override
  String get prayerQiblaTitle => 'Salat & Kiblat';

  @override
  String get hajjLabel => 'Haji';

  @override
  String stepsDone(Object done, Object total) {
    return '$done dari $total selesai';
  }

  @override
  String inHoursMinutes(Object h, Object m) {
    return 'dalam $h j $m mnt';
  }

  @override
  String inMinutes(Object m) {
    return 'dalam $m mnt';
  }

  @override
  String get forRightNow => 'Untuk saat ini';

  @override
  String adhkarCount(Object n) {
    return '$n zikir';
  }

  @override
  String get startAdhkar => 'Mulai';

  @override
  String get guidePromoTitle => 'Umrah dan Haji, langkah demi langkah';

  @override
  String get guidePromoBody => 'Tiap tahap dengan doanya, tanpa internet';

  @override
  String get yourNextStep => 'Langkah Anda berikutnya';

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String tasbihToday(Object n) {
    return 'Hari ini: $n';
  }

  @override
  String get tasbihTap => 'Ketuk di sini untuk menghitung';

  @override
  String get tasbihTarget => 'Putaran';

  @override
  String get tasbihNoTarget => 'Tanpa batas';

  @override
  String tasbihRounds(Object n) {
    return 'Putaran: $n';
  }

  @override
  String get tasbihResetQuestion =>
      'Kembalikan hitungan zikir ini hari ini ke nol?';

  @override
  String qiblaBearingShort(Object degrees, Object direction) {
    return '$degrees° $direction';
  }

  @override
  String get adjustTimes => 'Sesuaikan waktu';

  @override
  String get adjustTimesHint =>
      'Cocokkan dengan jadwal masjid Anda dengan memajukan atau memundurkan salat beberapa menit. Azan, pengingat, dan widget mengikuti waktu ini. Disimpan untuk kota Anda saat ini.';

  @override
  String get minutesEarlier => 'Lebih awal 1 menit';

  @override
  String get minutesLater => 'Lebih lambat 1 menit';

  @override
  String minutesSigned(Object n) {
    return '$n mnt';
  }

  @override
  String get adjustReset => 'Kembalikan semua ke nol';

  @override
  String get setLocation => 'Atur lokasi Anda';

  @override
  String get setLocationHint => 'Ini waktu salat untuk Makkah.';

  @override
  String get sebhaCustomize => 'Gaya tasbih';

  @override
  String get sebhaShape => 'Bentuk butir';

  @override
  String get sebhaColor => 'Warna';

  @override
  String get sebhaRound => 'Bulat';

  @override
  String get sebhaOval => 'Oval';

  @override
  String get sebhaFaceted => 'Berfaset';

  @override
  String get sebhaWood => 'Kayu zaitun';

  @override
  String get sebhaAmber => 'Ambar';

  @override
  String get sebhaCarnelian => 'Akik merah';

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
  String get otherDoorsNearby => 'Juga di dekat Anda';

  @override
  String get rawdahTitle => 'Raudhah';

  @override
  String get rawdahHint =>
      'Masuk perlu izin dari aplikasi Nusuk. Waktu dan pintu untuk pria dan wanita terpisah.';

  @override
  String get farFromMosque => 'Anda belum berada di dekat masjid ini.';

  @override
  String get noDoorData => 'Posisi pintu masjid ini belum ada di aplikasi.';

  @override
  String get weakGpsHint => 'Sinyal GPS lemah di sini. Periksa nomor di pintu.';

  @override
  String get doorsHint =>
      'Berfungsi tanpa internet. Lokasi Anda tetap di ponsel ini.';

  @override
  String get openInMaps => 'Buka di Peta';

  @override
  String get mapLinkCopied => 'Tautan peta disalin';

  @override
  String get placesHint => 'Periksa akses dan jam kunjungan sebelum pergi.';

  @override
  String get todayDoorDetail => 'Pintu dan Raudhah';

  @override
  String get todayPlacesDetail => 'Makkah dan Madinah';

  @override
  String get mapDataCredit =>
      'Data peta © kontributor OpenStreetMap, Overture Maps Foundation';

  @override
  String get walkingDirections => 'Rute jalan kaki di Peta';

  @override
  String get courtyardGate => 'Gerbang pelataran';

  @override
  String get lostCard => 'Saya tersesat';

  @override
  String get lostCardHint => 'Kartu berbahasa Arab: hotel dan kontak Anda';

  @override
  String get lostCardMeaning => 'Artinya: Saya tersesat. Mohon bantu saya.';

  @override
  String get lostCardEmpty =>
      'Tambahkan hotel dan kontak agar penolong tahu ke mana mengantar Anda dan siapa yang harus dihubungi.';

  @override
  String get lostCardFill => 'Isi kartu';

  @override
  String get lostCardEdit => 'Ubah kartu';

  @override
  String get lostCardEditHint =>
      'Data ini akan dibaca oleh orang yang menolong Anda. Jika bisa, salin nama dan alamat hotel dalam bahasa Arab dari kartu hotel. Jangan tulis nomor kamar.';

  @override
  String get lostCardHotel => 'Nama hotel';

  @override
  String get lostCardAddress => 'Alamat hotel atau patokan terdekat';

  @override
  String get lostCardHotelPhone => 'Telepon hotel';

  @override
  String get lostCardGroup => 'Nama rombongan atau travel';

  @override
  String get lostCardName => 'Nama Anda';

  @override
  String get lostCardMapHint =>
      'Untuk menambah tombol peta di kartu, simpan hotel di Jalan Pulang saat Anda di pintu masuknya.';

  @override
  String get lostCardShow => 'Tampilkan kartu';

  @override
  String get backupTitle => 'File cadangan';

  @override
  String get backupHint =>
      'Pindah ke ponsel baru? Simpan kontak, hotel, khatam, doa tersimpan, dan pengaturan ke file, lalu pulihkan di sana. Siapa pun yang memegang file ini dapat membacanya, jadi jaga kerahasiaannya.';

  @override
  String get backupSave => 'Simpan cadangan';

  @override
  String get backupRestore => 'Pulihkan';

  @override
  String get backupSaved => 'Cadangan tersimpan';

  @override
  String get backupSaveFailed =>
      'Cadangan tidak tersimpan. Pilih folder lain lalu coba lagi.';

  @override
  String backupRestoreQuestion(String date) {
    return 'Pulihkan cadangan tanggal $date? Kontak, kemajuan, dan pengaturan di ponsel ini akan diganti.';
  }

  @override
  String get backupRestored => 'Cadangan dipulihkan';

  @override
  String get backupNotValid =>
      'File ini bukan cadangan Rafik atau rusak. Tidak ada yang diubah.';

  @override
  String get backupTooNew =>
      'Cadangan ini dari versi Rafik yang lebih baru. Perbarui aplikasi, lalu pulihkan.';

  @override
  String get backupRestoreFailed =>
      'Cadangan tidak dapat dipulihkan. Data Anda tetap seperti semula.';

  @override
  String get guidanceTitle => 'Hukum dan panduan';

  @override
  String get guidanceDraft => 'Draf, belum diperiksa ulama';

  @override
  String get guidanceDraftBody =>
      'Jangan dijadikan pegangan. Aplikasi yang diterbitkan menyembunyikannya sampai disetujui peninjau yang ahli.';

  @override
  String get guidanceAvoid => 'Hindari';

  @override
  String get guidanceDiffer => 'Ulama berbeda pendapat';

  @override
  String get guidanceMistake => 'Kesalahan';

  @override
  String get guidanceInstead => 'Yang benar';

  @override
  String get guidanceSources => 'Sumber';

  @override
  String get guidanceAskScholar =>
      'Ini panduan umum. Untuk keadaan Anda sendiri, tanyakan kepada ulama atau pembimbing rombongan.';

  @override
  String get guidanceLinkCopied => 'Tautan disalin';

  @override
  String get hajjTypeQuestion => 'Haji apa yang Anda lakukan?';

  @override
  String get hajjTypeCompare => 'Bandingkan ketiganya';

  @override
  String get drawingReplay => 'Sentuh gambar untuk mengulang gerakan';

  @override
  String get sectionSleep => 'Tidur';

  @override
  String get sectionTravel => 'Perjalanan';

  @override
  String get sectionFood => 'Makan & minum';

  @override
  String get sectionFasting => 'Sahur & berbuka';

  @override
  String get duaMomentSuhoor => 'Waktu sahur';

  @override
  String get duaMomentIftar => 'Saat berbuka';

  @override
  String get duaMomentSleep => 'Sebelum tidur';

  @override
  String get duaDailyAdhkar => 'Zikir harian';

  @override
  String get duaTimes => 'Untuk setiap saat';

  @override
  String get duaGroupWorship => 'Umrah, Al-Qur\'an, dan Sunnah';

  @override
  String get duaGroupPeople => 'Doakan orang lain';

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
  String get duaContinue => 'Lanjutkan dari tempat berhenti';

  @override
  String get duaAllSections => 'Semua doa';

  @override
  String get duaList => 'Daftar';

  @override
  String get duaAbout => 'Tentang doa ini';

  @override
  String get duaAboutSource => 'Sumber';

  @override
  String get duaWasiyyaHint => 'Doa titipan keluarga dan teman';

  @override
  String get duaRamadanLink => 'Doa sahur dan berbuka';

  @override
  String get sourceAdapted => 'Disadur';

  @override
  String get sourceWeak => 'sanad lemah';

  @override
  String get tafsir => 'Tafsir';

  @override
  String get tafsirRead => 'Baca tafsir ayat ini';

  @override
  String get tafsirChoose => 'Pilih tafsir';

  @override
  String tafsirOtherLanguage(Object language) {
    return 'Belum ada tafsir dalam bahasa Anda yang boleh diterbitkan aplikasi. Tafsir ini dalam bahasa lain: $language. Anda dapat memilih bahasa lain.';
  }

  @override
  String tafsirSharedText(Object ayah) {
    return 'Tafsir ini tidak memiliki teks tersendiri untuk ayat ini. Yang ditampilkan adalah teksnya untuk $ayah.';
  }

  @override
  String get tafsirMissing => 'Tafsir tidak dapat dibuka.';

  @override
  String get wordMeanings => 'Arti kata';

  @override
  String get previousAyah => 'Ayat sebelumnya';

  @override
  String get nextAyah => 'Ayat berikutnya';

  @override
  String sourceVersion(Object site, Object version) {
    return '$site, versi $version';
  }

  @override
  String get namesTitle => '99 Nama Allah';

  @override
  String get namesHint => 'Maknanya dan tempatnya dalam Al-Qur’an';

  @override
  String get namesListNote =>
      'Daftar ini berasal dari Jami’ at-Tirmidzi (3507). Menurut para ahli hadis, daftar ini dihimpun oleh seorang perawi, sehingga daftar lain berbeda.';

  @override
  String get hadithTitle => 'Perpustakaan hadis';

  @override
  String get hadithHint => 'Hadis menurut topik, beserta penjelasannya';

  @override
  String get hadithSaved => 'Hadis tersimpan';

  @override
  String get hadithSave => 'Simpan hadis';

  @override
  String get hadithUnsave => 'Hapus dari tersimpan';

  @override
  String get hadithExplanation => 'Penjelasan';

  @override
  String get hadithLessons => 'Pelajaran dari hadis';

  @override
  String get hadithOtherLanguage =>
      'Hadis ini belum diterjemahkan ke bahasa Anda, jadi ditampilkan dalam bahasa Arab.';

  @override
  String get hadithMissing => 'Hadis tidak dapat dibuka.';

  @override
  String get nameInAyah => 'Dalam Al-Qur’an';

  @override
  String get nameSenseInAyah => 'Maknanya dalam Al-Qur’an';

  @override
  String get nameInHadith => 'Dalam hadis';

  @override
  String get nameOnlyInList =>
      'Kami tidak menemukan ayat untuk nama ini; sumbernya daftar tersebut.';

  @override
  String get openAyah => 'Buka ayat';

  @override
  String get learnTitle => 'Baca dan pelajari';

  @override
  String get searchApp => 'Cari di seluruh aplikasi';

  @override
  String get searchAppHint => 'Ayat, doa, hadis, manasik, atau alat';

  @override
  String get searchInApp => 'Di aplikasi';

  @override
  String get searchAyat => 'Ayat';

  @override
  String get searchMeaning => 'Terjemahan Al-Qur’an';

  @override
  String get searchGuide => 'Manasik dan panduan';

  @override
  String searchShowAll(Object n) {
    return 'Tampilkan semua ($n)';
  }

  @override
  String searchNothing(Object query) {
    return 'Tidak ada hasil untuk “$query”';
  }

  @override
  String get searchNothingHint => 'Coba kata yang lebih pendek atau kata lain.';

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
  String get reciterYours => 'Qari Anda';

  @override
  String get reciterFavourite => 'Tambah ke favorit';

  @override
  String get reciterUnfavourite => 'Hapus dari favorit';

  @override
  String get reciterNoFavourites =>
      'Belum ada favorit. Sentuh bintang di samping qari.';

  @override
  String get reciterNotFound => 'Qari tidak ditemukan.';

  @override
  String get reciterNothingSaved => 'Belum ada yang tersimpan.';

  @override
  String reciterPlay(String name) {
    return 'Putar $name';
  }
}
