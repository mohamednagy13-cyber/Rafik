// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get small => 'Küçük';

  @override
  String get middle => 'Orta';

  @override
  String get aqabah => 'Akabe';

  @override
  String get confirmReset => 'Sıfırlamayı onayla';

  @override
  String resetTheCurrentCounterOf(Object activeLapCount) {
    return 'Şu anki sayaç sıfırlansın mı ($activeLapCount / 7)?';
  }

  @override
  String get cancel => 'İptal';

  @override
  String get reset => 'Sıfırla';

  @override
  String allahuAkbarPebbleOf7(Object before) {
    return 'Allahu Ekber — $before / 7. taş';
  }

  @override
  String countedLapOf7(Object before) {
    return '$before / 7. şavt sayıldı';
  }

  @override
  String get undo => 'Geri al';

  @override
  String get tawaf => 'Tavaf';

  @override
  String get saI => 'Sa\'y';

  @override
  String get jamarat => 'Cemreler';

  @override
  String get completed => 'Tamamlandı ✓';

  @override
  String get allahuAkbarTap => 'Allahu Ekber · Dokun';

  @override
  String get tapAfterEachLap => 'Her şavttan sonra dokunun';

  @override
  String get undo2 => 'Geri al';

  @override
  String get favorites => 'Favoriler';

  @override
  String get translation => 'Çeviri';

  @override
  String get nightMode => 'Gece modu';

  @override
  String get duas => 'Dualar';

  @override
  String get umrah => 'Umre';

  @override
  String get counter => 'Sayaç';

  @override
  String get qibla => 'Kıble';

  @override
  String chooseDuaSection(int count) {
    return 'Dua bölümü seçin ($count)';
  }

  @override
  String get search => 'Ara';

  @override
  String saved(Object favoritesCount) {
    return 'Kayıtlı ($favoritesCount)';
  }

  @override
  String get wasiyya => 'Vasiyet';

  @override
  String get prayerTimesQiblaUpdatedOffline =>
      'Namaz vakitleri ve kıble GPS konumunuza göre çevrimdışı güncellendi ✓';

  @override
  String get locationServiceGpsIsOff =>
      'Konum servisi (GPS) kapalı. Açın veya listeden bir şehir seçin.';

  @override
  String get locationPermissionDeclinedYouCan =>
      'Konum izni verilmedi. İstediğiniz şehri elle seçebilirsiniz.';

  @override
  String get locationPermissionIsBlockedIn =>
      'Konum izni cihaz ayarlarında engellenmiş. Bir şehir seçin veya ayarlardan izin verin.';

  @override
  String get gpsTimedOutIndoorsTry =>
      'GPS kapalı alanda zaman aşımına uğradı. Pencere kenarında deneyin veya listeden şehir seçin.';

  @override
  String get couldNotReadGpsRight =>
      'Şu anda GPS okunamadı. Konumun açık olduğundan emin olun veya bir şehir seçin.';

  @override
  String get n100Offline => '%100 çevrimdışı';

  @override
  String get locating => 'Konum bulunuyor...';

  @override
  String get useMyGps => 'GPS konumumu kullan';

  @override
  String get cityMethod => 'Şehir ve yöntem';

  @override
  String get privacyFirstCoordinatesStayStrictly =>
      'Gizlilik önceliğimiz: koordinatlar yalnızca cihazınızda kalır, hiçbir sunucuya gönderilmez.';

  @override
  String get nextPrayer => 'Sonraki namaz';

  @override
  String get inLabel => 'Kalan';

  @override
  String get qiblaCompass => 'Kıble pusulası';

  @override
  String get nearTheKaaba => 'Kâbe yakınında';

  @override
  String get youAreInMakkahMay => 'Mekke\'desiniz — Allah umrenizi kabul etsin';

  @override
  String get alignedWithTheQibla => 'Kıbleye döndünüz ✓';

  @override
  String turnRight(Object deltaToQibla) {
    return '$deltaToQibla° sağa dönün';
  }

  @override
  String turnLeft(Object deltaToQibla) {
    return '$deltaToQibla° sola dönün';
  }

  @override
  String distanceToKaabaKmMove(Object distanceToKaabaKm) {
    return 'Kâbe\'ye uzaklık: $distanceToKaabaKm km · Ayarlamak için telefonu ∞ şeklinde hareket ettirin';
  }

  @override
  String get orientNorth => 'Kuzeye dönün:';

  @override
  String get liveCompassRotatesAutomaticallyOn =>
      'Manyetometresi olan telefonlarda pusula kendiliğinden döner.';

  @override
  String get todaySPrayerTimes => 'Bugünün namaz vakitleri';

  @override
  String get next => 'Sonraki';

  @override
  String get midnight => 'Gece yarısı';

  @override
  String get last3rdTahajjud => 'Son üçte bir (teheccüd)';

  @override
  String get openMorningAdhkar => 'Sabah zikirlerini aç';

  @override
  String get openEveningAdhkar => 'Akşam zikirlerini aç';

  @override
  String get authenticPropheticRemembranceForThis =>
      'Günün bu vakti için sahih nebevî zikirler';

  @override
  String get cityPrayerCalculation => 'Şehir ve namaz hesaplama';

  @override
  String get calculationMethod => 'Hesaplama yöntemi';

  @override
  String get asrJuristic => 'İkindi içtihadı:';

  @override
  String get searchCityMakkahCairoJakarta =>
      'Şehir ara (Mekke, Kahire, Cakarta...)';

  @override
  String stepOf(Object stepNumber, Object totalSteps) {
    return 'Adım $stepNumber / $totalSteps';
  }

  @override
  String get counter7 => 'Sayaç (7)';

  @override
  String get done => 'Tamam ✓';

  @override
  String get mark => 'İşaretle';

  @override
  String dua(Object i) {
    return 'Dua $i';
  }

  @override
  String get stopAudio => 'Sesi durdur';

  @override
  String get listenToDua => 'Duayı dinle';

  @override
  String get jamarat2 => 'Cemreler';

  @override
  String get counter2 => 'Sayaç';

  @override
  String get addPrayerRequest => 'Dua isteği ekle';

  @override
  String get personName => 'Kişinin adı';

  @override
  String get prayerRequest => 'Dua isteği';

  @override
  String get save => 'Kaydet';

  @override
  String get goodnessInThisWorldHereafter => 'Dünyada ve ahirette iyilik';

  @override
  String get personalDuaListWasiyya => 'Kişisel dua listesi (Vasiyet)';

  @override
  String get saveNamesRequestsToPray =>
      'Kâbe\'de dua edeceğiniz isimleri ve istekleri kaydedin — %100 çevrimdışı';

  @override
  String get addPrayerRequest2 => 'Dua isteği ekle';

  @override
  String get uncheckAll => 'Tüm işaretleri kaldır';

  @override
  String all(Object all) {
    return 'Tümü ($all)';
  }

  @override
  String pending(Object pendingCount) {
    return 'Bekleyen ($pendingCount)';
  }

  @override
  String prayed(Object doneCount) {
    return 'Dua edilen ($doneCount)';
  }

  @override
  String get addYourParentsFamilyAnd =>
      'Anne babanızı, ailenizi ve sevdiklerinizi ekleyin; Kâbe\'de onlara dua etmeyi unutmayın.';

  @override
  String get noItemsInThisFilter => 'Bu filtrede kayıt yok';

  @override
  String get delete => 'Sil';

  @override
  String index(Object sectionTitle, Object list) {
    return '$sectionTitle dizini ($list)';
  }

  @override
  String get close => 'Kapat';

  @override
  String get saved2 => '★ Kayıtlı';

  @override
  String get save2 => '★ Kaydet';

  @override
  String get share => 'Paylaş';

  @override
  String positionOfTotal(Object index, Object total) {
    return '$index / $total';
  }

  @override
  String get listen => 'Dinle';

  @override
  String stop(Object currentRep, Object totalReps) {
    return 'Durdur ($currentRep/$totalReps)';
  }

  @override
  String get stop2 => 'Durdur';

  @override
  String get nextDua => 'Sonraki dua';

  @override
  String get confirmLapReset => 'Şavt sıfırlamayı onayla';

  @override
  String resetCounterCurrentlyOf7(Object modeName, Object count) {
    return '$modeName sayacı sıfırlansın mı (şu an $count / 7)?';
  }

  @override
  String get lap => '+ Şavt';

  @override
  String get duaTranslationTransliteration => 'Dua çevirisi ve okunuşu';

  @override
  String get translit => 'Okunuş';

  @override
  String quranTranslationSource(String source) {
    return 'Kur\'an meali: $source';
  }

  @override
  String get autoSystem => 'Sisteme uy';

  @override
  String get adhkarRemindersAndroidWidget =>
      'Zikir hatırlatıcıları ve Android widget\'ı';

  @override
  String get n100OfflineOnDeviceReminders =>
      '%100 çevrimdışı, cihaz üzerinde hatırlatıcılar. Widget eklemek için: ana ekrana uzun basın → Widget\'lar → Rafik.';

  @override
  String get scheduledOfflineRemindersTheHome =>
      'Zamanlanmış çevrimdışı hatırlatıcılar ve ana ekran widget\'ı, yüklü Android uygulamasında çalışır.';

  @override
  String get morningAdhkar => 'Sabah zikirleri';

  @override
  String get eveningAdhkar => 'Akşam zikirleri';

  @override
  String get fridayAlKahfSalawat10 => 'Cuma (Kehf ve salavat · 10.00)';

  @override
  String get homeScreenWidgetUpdatedWith =>
      'Ana ekran widget\'ı şu anki duayla güncellendi ✓';

  @override
  String get addTheWidgetFromYour =>
      'Önce Android ana ekranınızdan widget\'ı ekleyin';

  @override
  String get syncWidget => 'Widget\'ı eşitle';

  @override
  String get testReminderNotificationSent =>
      'Deneme hatırlatma bildirimi gönderildi ✓';

  @override
  String get testAlert => 'Bildirimi dene';

  @override
  String get couldNotSaveImage => 'Görsel kaydedilemedi';

  @override
  String get formattedDuaCopiedForSharing => 'Dua, paylaşmak üzere kopyalandı';

  @override
  String get shareDuaCard => 'Dua kartını paylaş';

  @override
  String get saveImagePng => 'Görseli kaydet (PNG)';

  @override
  String get copyText => 'Metni kopyala';

  @override
  String get noMatchingDuasFound => 'Eşleşen dua bulunamadı';

  @override
  String get searchResults => 'Arama sonuçları';

  @override
  String get tryAnotherArabicKeywordSuch =>
      'Mağfiret, rızık veya şifa gibi başka bir Arapça kelime deneyin.';

  @override
  String get clearTheSearchBoxTo =>
      'Kartlarınıza dönmek için arama kutusunu temizleyin.';

  @override
  String get noFavoritesYet => 'Henüz favori yok';

  @override
  String get tapTheStarButtonOn =>
      'Hızlı erişim için herhangi bir dua kartındaki yıldıza dokunup buraya kaydedin.';

  @override
  String get tapTheFavoritesButtonAgain =>
      'Dönmek için Favoriler düğmesine tekrar dokunun.';

  @override
  String opened(Object effectiveAdhkarMode) {
    return '$effectiveAdhkarMode açıldı';
  }

  @override
  String showingFavorites(Object favoriteKeys) {
    return 'Favoriler gösteriliyor ($favoriteKeys)';
  }

  @override
  String silentReadingRepeatS(
    Object repNum,
    Object totalReps,
    Object remainingSec,
  ) {
    return 'Sessiz okuma — tekrar ($repNum / $totalReps) • $remainingSec sn';
  }

  @override
  String silentAutoAdvanceNextIn(Object remainingSec) {
    return 'Sessiz otomatik geçiş — sonraki $remainingSec sn içinde';
  }

  @override
  String finishedMovingToNextCard(Object remainingSec) {
    return 'Bitti — $remainingSec sn içinde sonraki karta geçiliyor';
  }

  @override
  String cachingQuranRecitationsOffline0(Object items) {
    return 'Kur\'an tilavetleri çevrimdışı kaydediliyor (0 / $items)...';
  }

  @override
  String savingOfflineAudio(Object completed, Object total, Object pct) {
    return 'Çevrimdışı ses kaydediliyor: $completed / $total (%$pct)';
  }

  @override
  String get allQuranRecitationsCachedReady =>
      'Tüm Kur\'an tilavetleri kaydedildi! Çevrimdışı dinlemeye hazır.';

  @override
  String get darkGold => 'Koyu altın';

  @override
  String get haramEmerald => 'Harem zümrüdü';

  @override
  String get pureDaylight => 'Saf gün ışığı';

  @override
  String get warmParchment => 'Sıcak parşömen';

  @override
  String get ummAlQuraMakkah => 'Ümmü\'l-Kura (Mekke)';

  @override
  String get muslimWorldLeague => 'Dünya İslam Birliği';

  @override
  String get egyptianGeneralAuthority => 'Mısır Genel Kurumu';

  @override
  String get univOfIslamicSciencesKarachi =>
      'İslami İlimler Üniversitesi, Karaçi';

  @override
  String get isnaNorthAmerica => 'ISNA (Kuzey Amerika)';

  @override
  String get kemenagIndonesia => 'KEMENAG (Endonezya)';

  @override
  String get diyanetTurkey => 'Diyanet (Türkiye)';

  @override
  String get ummAlQura => 'Ümmü\'l-Kura';

  @override
  String get mwl => 'DİB (Rabıta)';

  @override
  String get egypt => 'Mısır';

  @override
  String get karachi => 'Karaçi';

  @override
  String get standardShafiIMalikiHanbali =>
      'Standart (Şafii / Maliki / Hanbeli)';

  @override
  String get hanafi => 'Hanefi';

  @override
  String get standard => 'Standart';

  @override
  String get fajr => 'Sabah';

  @override
  String get sunrise => 'Güneş';

  @override
  String get dhuhr => 'Öğle';

  @override
  String get asr => 'İkindi';

  @override
  String get maghrib => 'Akşam';

  @override
  String get isha => 'Yatsı';

  @override
  String get zikrUmrahDuas => 'Rafik: Günlük, Umre ve Hac';

  @override
  String searchAllDuas(int count) {
    return '$count duanın tamamında ara...';
  }

  @override
  String get settingsTheme => 'Ayarlar ve tema';

  @override
  String get language => 'Dil';

  @override
  String get appearance => 'Görünüm';

  @override
  String get duaTypographySize => 'Dua yazı boyutu';

  @override
  String get offlineQuranAudio => 'Çevrimdışı Kur\'an sesi';

  @override
  String get cacheMisharyAlafasyQuranRecitations =>
      '%100 çevrimdışı dinlemek için Mişari el-Afasi\'nin Kur\'an tilavetlerini kaydedin.';

  @override
  String get saveAllQuranAudioOffline =>
      'Tüm Kur\'an seslerini çevrimdışı kaydet';

  @override
  String get allQuranAudioSavedOffline =>
      'Tüm Kur\'an sesleri çevrimdışı kayıtlı';

  @override
  String get previous => 'Önceki';

  @override
  String get readySwipeOrTapNext =>
      'Hazır — kesintisiz okuma için kaydırın veya Sonraki\'ne dokunun';

  @override
  String get silentModeAutoAdvancesBy =>
      'Sessiz mod — okuma süresine göre kendiliğinden ilerler';

  @override
  String get autoAudioEnabled2 => 'Otomatik ses açık';

  @override
  String get playbackStopped => 'Oynatma durduruldu';

  @override
  String get recitingHolyQuranVerse => 'Kur\'an-ı Kerim ayeti okunuyor...';

  @override
  String get recitingSupplication => 'Dua okunuyor...';

  @override
  String get finishedRecitingTapNextTo =>
      'Okuma bitti — devam için Sonraki\'ne dokunun';

  @override
  String get morning4Am11Am => 'Sabah (04.00 – 11.00)';

  @override
  String get evening4Pm11Pm => 'Akşam (16.00 – 23.00)';

  @override
  String get umrahRites => 'Umre menasiki';

  @override
  String get holyQuran => 'Kur\'an-ı Kerim';

  @override
  String get sunnahDuas => 'Sünnetten dualar';

  @override
  String get spouseKids => 'Eş ve çocuklar';

  @override
  String get kinship => 'Akrabalar';

  @override
  String get friends => 'Arkadaşlar';

  @override
  String get ummahDeceased => 'Ümmet ve vefat edenler';

  @override
  String completed2(Object current, Object target) {
    return 'Tamamlandı ($current / $target)';
  }

  @override
  String repeatCounterTap(Object current, Object target) {
    return 'Tekrar sayacı: $current / $target (dokunun)';
  }

  @override
  String get completedAllUmrahRitesMay =>
      'Umre menasikinin tamamı bitti. Allah umrenizi kabul etsin!';

  @override
  String get completedAdhkarMayAllahProtect =>
      'Zikirler tamamlandı. Allah sizi korusun.';

  @override
  String get completedAllHolyQuranDuas =>
      'Kur\'an-ı Kerim dualarının tamamı bitti.';

  @override
  String get completedAllPropheticSunnahDuas =>
      'Sünnetten duaların tamamı bitti.';

  @override
  String get completedAllDuasInThis => 'Bu bölümdeki duaların tamamı bitti.';

  @override
  String get sectionMorningAdhkar => 'Sabah zikirleri';

  @override
  String get sectionEveningAdhkar => 'Akşam zikirleri';

  @override
  String get morningAdhkarSwitched => 'Sabah zikirlerine geçildi';

  @override
  String get eveningAdhkarSwitched => 'Akşam zikirlerine geçildi';

  @override
  String get loopOn => 'Ezberlemek için bu dua tekrarlanıyor';

  @override
  String get loopOff => 'Tek dua tekrarı kapatıldı';

  @override
  String qiblaBearingDistance(Object degrees, Object direction, Object km) {
    return 'Kıble yönü: $degrees° ($direction) · $km km';
  }

  @override
  String get duaCardDownloaded => 'Dua kartı PNG olarak indirildi';

  @override
  String duaCardSaved(Object filename) {
    return 'Dua kartı görseli kaydedildi: $filename';
  }

  @override
  String get shareBrand => 'Rafik · Günlük, Umre ve Hac (çevrimdışı)';

  @override
  String get translationOff => 'Kapalı';

  @override
  String get sourceQuran => 'Kur\'an';

  @override
  String get sourceHadith => 'Hadis';

  @override
  String get sourceAthar => 'Sahabe sözü (eser)';

  @override
  String get sourceGeneral => 'Genel dua';

  @override
  String get tagHealing => 'Şifa';

  @override
  String get tagProvision => 'Rızık';

  @override
  String get tagChildren => 'Salih evlat';

  @override
  String get tagRelief => 'Ferahlık';

  @override
  String get tagMercy => 'Rahmet ve mağfiret';

  @override
  String get tagSuccess => 'Başarı';

  @override
  String get toolChecklist => 'Kontrol listesi';

  @override
  String get toolWayBack => 'Dönüş yolu';

  @override
  String get toolEmergency => 'Acil durum';

  @override
  String get checklistTitle => 'Hazırlık ve bavul';

  @override
  String get checklistResetQuestion =>
      'Tüm işaretler silinip baştan başlansın mı?';

  @override
  String get checklistDocuments => 'Belgeler';

  @override
  String get checklistClothing => 'İhram ve giysiler';

  @override
  String get checklistHealth => 'Sağlık';

  @override
  String get checklistPhoneMoney => 'Telefon ve para';

  @override
  String get checklistBeforeTravel => 'Yolculuktan önce';

  @override
  String get itemPassport => 'Pasaport (geçerlilik tarihini kontrol edin)';

  @override
  String get itemVisa => 'Vize ve umre veya hac izni';

  @override
  String get itemCopies => 'Pasaport ve vize fotokopileri';

  @override
  String get itemVaccines => 'Aşı belgesi (güncel kuralları kontrol edin)';

  @override
  String get itemBooking => 'Otel adresi ve seyahat rezervasyonları';

  @override
  String get itemIhram => 'İhram örtüleri ve bir yedek takım';

  @override
  String get itemClothes => 'Rahat ve tesettüre uygun giysiler';

  @override
  String get itemFootwear => 'Önceden giyilip alışılmış rahat ayakkabı';

  @override
  String get itemBeltBag => 'Telefon ve para için bel çantası';

  @override
  String get itemUnscented => 'Kokusuz sabun ve bakım ürünleri';

  @override
  String get itemMedicines => 'İlaçlarınız ve reçeteleri';

  @override
  String get itemFirstAid => 'Yara bandı ve temel ilk yardım malzemesi';

  @override
  String get itemBottle => 'Tekrar doldurulabilir su şişesi';

  @override
  String get itemSun => 'Şemsiye gibi güneşten koruyucular';

  @override
  String get itemSim => 'Suudi SIM kart veya dolaşım paketi';

  @override
  String get itemCharger => 'Şarj aleti ve taşınabilir batarya';

  @override
  String get itemMoney => 'Nakit para ve banka kartı';

  @override
  String get itemOfflineAudio =>
      'Sesleri çevrimdışı kullanım için kaydedin (Ayarlar)';

  @override
  String get itemRawdah => 'Nusuk\'tan Ravza ziyareti randevusu alın';

  @override
  String get itemLearnSteps => 'Rehberdeki umre adımlarını baştan sona okuyun';

  @override
  String get itemContacts => 'Kafile başkanınızı acil durum kişilerine ekleyin';

  @override
  String get itemFamily => 'Seyahat planınızı ailenizle paylaşın';

  @override
  String get openNusuk => 'Nusuk\'u aç';

  @override
  String get emergencyTitle => 'Acil durum numaraları';

  @override
  String get emergencyInsideSaudi =>
      'Aksi belirtilmedikçe bu numaralar Suudi Arabistan içinde çalışır.';

  @override
  String get numberUnified =>
      'Birleşik acil çağrı (Mekke, Medine, Riyad, Doğu Bölgesi)';

  @override
  String get numberAmbulance => 'Ambulans (Kızılay)';

  @override
  String get numberCivilDefense => 'Sivil Savunma (itfaiye ve kurtarma)';

  @override
  String get numberPolice => 'Polis';

  @override
  String get numberHealth => 'Sağlık Bakanlığı danışma hattı';

  @override
  String get numberPilgrimCare => 'Hacı hizmet merkezi (Hac ve Umre Bakanlığı)';

  @override
  String get numberPilgrimCareAbroad =>
      'Hacı hizmet merkezi, yurt dışından da aranır';

  @override
  String get myContacts => 'Kişilerim';

  @override
  String get myContactsHint =>
      'Kafile başkanı, aile veya ülkenizin büyükelçiliği. Yalnızca bu telefonda saklanır.';

  @override
  String get addContact => 'Kişi ekle';

  @override
  String get contactName => 'Ad';

  @override
  String get contactPhone => 'Telefon numarası';

  @override
  String contactDeleteQuestion(Object name) {
    return '$name kişilerinizden kaldırılsın mı?';
  }

  @override
  String get call => 'Ara';

  @override
  String numberCopied(Object number) {
    return 'Numara kopyalandı: $number';
  }

  @override
  String get wayBackTitle => 'Dönüş yolunuzu bulun';

  @override
  String get wayBackHint =>
      'Bir yeri, girişinde dururken kaydedin. İnternetsiz çalışır ve bu telefonda kalır.';

  @override
  String get placeHotel => 'Otel';

  @override
  String get placeTent => 'Çadır veya buluşma noktası';

  @override
  String get saveThisPlace => 'Bulunduğum yeri kaydet';

  @override
  String get updatePlace => 'Bulunduğum yerle değiştir';

  @override
  String get placeReplaceQuestion =>
      'Kayıtlı yer, şu an bulunduğunuz yerle değiştirilsin mi?';

  @override
  String placeWeakSignalQuestion(Object meters) {
    return 'Sinyal zayıf: konum $meters m kadar sapabilir. Yine de kaydedilsin mi?';
  }

  @override
  String get placeDeleteQuestion => 'Bu kayıtlı yer silinsin mi?';

  @override
  String get placeCopied => 'Konum bağlantısı kopyalandı';

  @override
  String get placeNearby => 'Çok yakınsınız';

  @override
  String metersAway(Object meters) {
    return '$meters m uzakta';
  }

  @override
  String kilometersAway(Object km) {
    return '$km km uzakta';
  }

  @override
  String locationAccuracy(Object meters) {
    return 'Konumunuzun doğruluğu yaklaşık $meters m';
  }

  @override
  String noCompassDirection(Object direction) {
    return 'Pusula yok: $direction yönüne gidin';
  }

  @override
  String get tryAgain => 'Tekrar dene';

  @override
  String get linkCopied => 'Bağlantı kopyalandı';

  @override
  String counterDoneTitle(Object name) {
    return '$name tamamlandı';
  }

  @override
  String get counterDoneMessage => 'Allah kabul etsin.';

  @override
  String nextStepInGuide(Object step) {
    return 'Rehberde sıradaki: $step';
  }

  @override
  String get openGuideStep => 'Bu adımı aç';

  @override
  String get startSaiCounter => 'Sa\'y sayacını başlat';

  @override
  String nextPillar(Object pillar) {
    return 'Sonraki: $pillar';
  }

  @override
  String get counterStartAgain => 'Yeni sayım başlat';

  @override
  String get umrahCompleteTitle => 'Umreniz tamamlandı';

  @override
  String get umrahAcceptMessage => 'Allah umrenizi kabul etsin.';

  @override
  String get hajjCompleteTitle => 'Haccınız tamamlandı';

  @override
  String get hajjAcceptMessage => 'Allah haccınızı kabul etsin.';

  @override
  String get guideClearTicks => 'Bir dahaki sefer için işaretleri temizle';

  @override
  String get quran => 'Kur\'an';

  @override
  String get suraList => 'Sureler';

  @override
  String get juzList => 'Cüz';

  @override
  String juzN(Object n) {
    return '$n. cüz';
  }

  @override
  String ayatCount(Object n) {
    return '$n ayet';
  }

  @override
  String get meccan => 'Mekkî';

  @override
  String get medinan => 'Medenî';

  @override
  String get searchQuran => 'Sure veya ayet ara';

  @override
  String ayahMatches(Object n) {
    return 'Bulunan ayet: $n';
  }

  @override
  String get khatmaTitle => 'Hatim';

  @override
  String get khatmaStart => 'Hatme başla';

  @override
  String khatmaToday(Object place) {
    return 'Bugün $place dahil oraya kadar okuyun';
  }

  @override
  String khatmaBehind(Object juz) {
    return '$juz cüz geridesiniz';
  }

  @override
  String khatmaDayOf(Object day, Object days) {
    return 'Gün $day / $days';
  }

  @override
  String khatmaProgress(Object percent) {
    return 'Kur\'an\'ın %$percent kadarı okundu';
  }

  @override
  String get continueReading => 'Okumaya devam et';

  @override
  String get startReading => 'Okumaya başla';

  @override
  String get khatmaStop => 'Bu hatmi durdur';

  @override
  String get khatmaStopQuestion =>
      'Bu hatim durdurulsun mu? Kaldığınız yer korunur.';

  @override
  String get khatmaDone => 'Hatim tamamlandı';

  @override
  String khatmaCompleted(Object n) {
    return 'Tamamlanan hatim: $n';
  }

  @override
  String get khatmaNew => 'Yeni hatme başla';

  @override
  String get playFromHere => 'Bu ayetten itibaren dinle';

  @override
  String get markStoppedHere => 'Buraya kadar okudum';

  @override
  String get bookmarkHere => 'Kaldığınız yer';

  @override
  String get ayahCopied => 'Ayet kopyalandı';

  @override
  String get saveSuraAudio => 'Bu surenin sesini kaydet';

  @override
  String get suraAudioSaved => 'Ses kaydedildi: internetsiz çalışır';

  @override
  String get saveAudioFailed =>
      'Bazı sesler kaydedilemedi. İnterneti kontrol edip tekrar deneyin.';

  @override
  String nextSura(Object name) {
    return 'Sonraki: $name';
  }

  @override
  String previousSura(Object name) {
    return 'Önceki: $name';
  }

  @override
  String get sajda => 'Secde';

  @override
  String get quranSource =>
      'Kur\'an metni: Tanzil Project (tanzil.net), Osmanî hat, değiştirilmemiştir. Tilavet: Mişari el-Afasi (everyayah.com).';

  @override
  String get readerOptions => 'Okuma seçenekleri';

  @override
  String get viewContinuous => 'Kesintisiz';

  @override
  String get viewByAyah => 'Ayet ayet';

  @override
  String get quranScript => 'Yazı';

  @override
  String get scriptUthmani => 'Osmanî';

  @override
  String get scriptIndopak => 'Hint-Pakistan';

  @override
  String get indopakSource => 'Hint-Pakistan metni ve yazı tipi: DigitalKhatt.';

  @override
  String get meaning => 'Meal';

  @override
  String get meaningOff => 'Yalnızca Arapça';

  @override
  String get meaningMissing => 'Meal açılamadı. Arapça metin eksiksizdir.';

  @override
  String get textSize => 'Yazı boyutu';

  @override
  String editionSource(String title, String site, String version) {
    return '$title. $site, sürüm $version, değiştirilmemiştir.';
  }

  @override
  String pageN(int n) {
    return 'Sayfa $n';
  }

  @override
  String get saveAyah => 'Ayeti kaydet';

  @override
  String get unsaveAyah => 'Kayıtlılardan çıkar';

  @override
  String get savedAyat => 'Kayıtlı';

  @override
  String get savedEmpty =>
      'Henüz kayıtlı ayet yok. Bir sure açın, ayete dokunun ve “Ayeti kaydet”i seçin.';

  @override
  String get shareAsImage => 'Görsel olarak paylaş';

  @override
  String ayahImageSaved(String filename) {
    return 'Görsel kaydedildi: $filename';
  }

  @override
  String meaningMatches(String n) {
    return 'Mealde bulunan: $n';
  }

  @override
  String get khatmaPlan => 'Hatim planla';

  @override
  String get khatmaPlanHint => 'Kur\'an\'ı 3 ila 240 günde bitirin';

  @override
  String khatmaPagesADay(String date, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'Günde yaklaşık $pages sayfa',
      one: 'Günde yaklaşık 1 sayfa',
    );
    return '$_temp0, bitiş $date';
  }

  @override
  String get khatmaStartsOver =>
      'Fâtiha\'dan yeniden başlar. Kayıtlı ayetleriniz kalır.';

  @override
  String get khatmaWithRamadan => 'Ramazanla birlikte bitir';

  @override
  String get oneDayLess => 'Bir gün eksilt';

  @override
  String get oneDayMore => 'Bir gün artır';

  @override
  String get ramadan => 'Ramazan';

  @override
  String get ramadanTimetable => 'Ramazan imsakiyesi';

  @override
  String ramadanInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ramazan $n gün sonra bekleniyor',
      one: 'Ramazan yarın bekleniyor',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int n) {
    return 'Ramazanın $n. günü';
  }

  @override
  String get suhoorEnds => 'Sahurun sonu';

  @override
  String get iftar => 'İftar';

  @override
  String get imsak => 'İmsak (temkin)';

  @override
  String get showImsakTitle => 'İmsak temkinini göster';

  @override
  String get showImsakHint =>
      'Tedbir olarak sabah vaktinden 10 dakika önce. Oruç, sabah vaktinin girmesiyle başlar.';

  @override
  String ramadanBegins(String date) {
    return 'İlk gün: $date';
  }

  @override
  String get ramadanMoonHint =>
      'Önceden hesaplanmıştır. Ülkeniz başka bir gün ilan ederse buradan değiştirin. Hicri tarih uygulamanın her yerinde değişir.';

  @override
  String get oneDayEarlier => 'Bir gün önce';

  @override
  String get oneDayLater => 'Bir gün sonra';

  @override
  String get ramadanLastDay =>
      '30. gün yalnızca 29\'unda hilal görülmezse oruç tutulur.';

  @override
  String get ramadanKhatma => 'Günde bir cüz okuyun';

  @override
  String get ramadanKhatmaHint => 'Okumak için imsakiyede bir cüze dokunun.';

  @override
  String get dayColumn => 'Gün';

  @override
  String khatmaDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün',
      one: '1 gün',
    );
    return '$_temp0';
  }

  @override
  String get khatmaTodayDone => 'Bugünün okuması tamam';

  @override
  String get azanAlertsTitle => 'Ezan ve namaz bildirimleri';

  @override
  String get azanAlertsSubtitle =>
      '%100 çevrimdışı ezan ve namaz öncesi hatırlatmalar, cihazınızda hesaplanır.';

  @override
  String get azanMasterToggle => 'Namaz vakitlerinde ezanı aç';

  @override
  String get azanPrayersLabel => 'Namazlar';

  @override
  String get prePrayerReminder => 'Sonraki namazdan önce hatırlat';

  @override
  String get prePrayerOff => 'Kapalı';

  @override
  String prePrayerMins(int minutes) {
    return '$minutes dk';
  }

  @override
  String get muadhinVoiceLabel => 'Ezan sesi (müezzin)';

  @override
  String get muadhinMakkah => 'Mekke · Şeyh Ali Molla';

  @override
  String get muadhinMadinah => 'Medine · Şeyh İsam Buhari';

  @override
  String get muadhinAlafasy => 'Şeyh Mişari el-Afasi';

  @override
  String get muadhinAbdulBasit => 'Şeyh Abdulbasit';

  @override
  String get muadhinRifat => 'Şeyh Muhammed Rıfat';

  @override
  String get previewAzan => 'Dinle';

  @override
  String get stopAzan => 'Durdur';

  @override
  String get testAzanBtn => 'Ezanı dene';

  @override
  String get azanTestStarted =>
      'Deneme ezanı çalıyor… Susturmak için bildirimdeki Durdur\'a dokunun.';

  @override
  String get khatmaDailyReminder => 'Günlük hatim hatırlatıcısı';

  @override
  String get khatmaReminderHint =>
      'Tamamlamadıysanız bugünkü Kur\'an hedefinizi hatırlatır.';

  @override
  String khatmaRemainingJuz(Object juz) {
    return '$juz cüz';
  }

  @override
  String get shareAppBtn => 'Rafik\'i başkalarıyla paylaş';

  @override
  String get shareAppSubtitle =>
      'Bu ücretsiz, reklamsız ve çevrimdışı uygulamayı aileniz ve arkadaşlarınızla paylaşın.';

  @override
  String shareAppMessage(int count) {
    return 'Rafik: Günlük, Umre ve Hac uygulamasını deneyin (%100 ücretsiz ve çevrimdışı) — Kur\'an-ı Kerim, hatim, $count dua, namaz vakitleri, ezan ve hac rehberi:\nAndroid: https://play.google.com/store/apps/details?id=com.umrahduas.umrah_duas\nWeb: https://umrah-duas-companion.web.app';
  }

  @override
  String get shareAppCopied => 'Uygulama daveti ve bağlantıları kopyalandı ✓';

  @override
  String get sectionAfterPrayerAdhkar => 'Namaz sonrası zikirler';

  @override
  String get afterPrayerPill => 'Namaz sonrası';

  @override
  String get afterPrayerSwitched => 'Namaz sonrası zikirler seçildi';

  @override
  String get guideNextStop => 'Sonraki durak';

  @override
  String get guidePrevStop => 'Önceki';

  @override
  String get guideDoneNext => 'Tamam · Sonraki durak';

  @override
  String get navToday => 'Bugün';

  @override
  String get navPilgrimage => 'Hac ve umre';

  @override
  String get navPrayer => 'Namaz';

  @override
  String get umrahHajjTitle => 'Umre ve Hac';

  @override
  String get prayerQiblaTitle => 'Namaz ve Kıble';

  @override
  String get hajjLabel => 'Hac';

  @override
  String stepsDone(Object done, Object total) {
    return '$done / $total tamamlandı';
  }

  @override
  String inHoursMinutes(Object h, Object m) {
    return '$h sa $m dk sonra';
  }

  @override
  String inMinutes(Object m) {
    return '$m dk sonra';
  }

  @override
  String get forRightNow => 'Şu an için';

  @override
  String adhkarCount(Object n) {
    return '$n zikir';
  }

  @override
  String get startAdhkar => 'Başla';

  @override
  String get guidePromoTitle => 'Adım adım umre ve hac';

  @override
  String get guidePromoBody => 'Her durak, duasıyla birlikte, çevrimdışı';

  @override
  String get yourNextStep => 'Sıradaki adımınız';

  @override
  String get tasbihTitle => 'Tesbih';

  @override
  String tasbihToday(Object n) {
    return 'Bugün: $n';
  }

  @override
  String get tasbihTap => 'Saymak için herhangi bir yere dokunun';

  @override
  String get tasbihTarget => 'Tur sayısı';

  @override
  String get tasbihNoTarget => 'Sınırsız';

  @override
  String tasbihRounds(Object n) {
    return 'Tur: $n';
  }

  @override
  String get tasbihResetQuestion => 'Bu zikrin bugünkü sayısı sıfırlansın mı?';

  @override
  String qiblaBearingShort(Object degrees, Object direction) {
    return '$degrees° $direction';
  }

  @override
  String get adjustTimes => 'Vakitleri ayarla';

  @override
  String get adjustTimesHint =>
      'Bir vakti birkaç dakika öne veya sonraya alarak caminizin takvimine uydurun. Ezan, hatırlatmalar ve widget bu vakitleri izler. Bulunduğunuz şehir için saklanır.';

  @override
  String get minutesEarlier => '1 dakika önce';

  @override
  String get minutesLater => '1 dakika sonra';

  @override
  String minutesSigned(Object n) {
    return '$n dk';
  }

  @override
  String get adjustReset => 'Hepsini sıfırla';

  @override
  String get setLocation => 'Konumunuzu ayarlayın';

  @override
  String get setLocationHint => 'Bunlar Mekke\'nin vakitleridir.';

  @override
  String get sebhaCustomize => 'Tesbih görünümü';

  @override
  String get sebhaShape => 'Tane biçimi';

  @override
  String get sebhaColor => 'Renk';

  @override
  String get sebhaRound => 'Yuvarlak';

  @override
  String get sebhaOval => 'Oval';

  @override
  String get sebhaFaceted => 'Yüzlü kesim';

  @override
  String get sebhaWood => 'Zeytin ağacı';

  @override
  String get sebhaAmber => 'Kehribar';

  @override
  String get sebhaCarnelian => 'Akik';

  @override
  String get sebhaEmerald => 'Zümrüt';

  @override
  String get sebhaOnyx => 'Oniks';

  @override
  String get sebhaPearl => 'İnci';

  @override
  String get findDoor => 'En yakın kapı';

  @override
  String get placesToVisit => 'Ziyaret yerleri';

  @override
  String get cityMakkah => 'Mekke';

  @override
  String get cityMadinah => 'Medine';

  @override
  String get haramName => 'Mescid-i Haram';

  @override
  String get nabawiName => 'Mescid-i Nebevî';

  @override
  String gateNumber(Object number) {
    return '$number numaralı kapı';
  }

  @override
  String get womenEntrance => 'Kadınlar girişi';

  @override
  String get allDoors => 'Tüm kapılar';

  @override
  String get otherDoorsNearby => 'Yakınınızdaki diğerleri';

  @override
  String get rawdahTitle => 'Ravza';

  @override
  String get rawdahHint =>
      'Giriş için Nusuk izni gerekir. Erkekler ve kadınlar için ayrı saatler ve girişler vardır.';

  @override
  String get farFromMosque => 'Henüz bu mescidin yakınında değilsiniz.';

  @override
  String get noDoorData => 'Bu mescidin kapı konumları henüz uygulamada yok.';

  @override
  String get weakGpsHint => 'GPS burada zayıf. Kapıdaki numarayı kontrol edin.';

  @override
  String get doorsHint => 'İnternetsiz çalışır. Konumunuz bu telefonda kalır.';

  @override
  String get openInMaps => 'Haritalar\'da aç';

  @override
  String get mapLinkCopied => 'Harita bağlantısı kopyalandı';

  @override
  String get placesHint =>
      'Gitmeden önce giriş ve ziyaret saatlerini kontrol edin.';

  @override
  String get todayDoorDetail => 'Kapılar ve Ravza';

  @override
  String get todayPlacesDetail => 'Mekke ve Medine';

  @override
  String get mapDataCredit =>
      'Harita verileri © OpenStreetMap katkıcıları, Overture Maps Foundation';

  @override
  String get walkingDirections => 'Haritalar\'da yürüyüş tarifi';

  @override
  String get courtyardGate => 'Avlu kapısı';

  @override
  String get lostCard => 'Kayboldum';

  @override
  String get lostCardHint => 'Otelinizi ve kişilerinizi gösteren Arapça kart';

  @override
  String get lostCardMeaning =>
      'Kartta şu yazıyor: Yolumu kaybettim. Lütfen bana yardım edin.';

  @override
  String get lostCardEmpty =>
      'Yardım eden kişi sizi nereye götüreceğini ve kimi arayacağını bilsin diye otelinizi ve bir kişi ekleyin.';

  @override
  String get lostCardFill => 'Kartı doldur';

  @override
  String get lostCardEdit => 'Kartı düzenle';

  @override
  String get lostCardEditHint =>
      'Bunu size yardım edecek kişiler okuyacak. Mümkünse otelin adını ve adresini kendi kartından Arapça olarak yazın. Oda numaranızı yazmayın.';

  @override
  String get lostCardHotel => 'Otel adı';

  @override
  String get lostCardAddress => 'Otel adresi veya en yakın bilinen yer';

  @override
  String get lostCardHotelPhone => 'Otel telefonu';

  @override
  String get lostCardGroup => 'Grup veya kafile adı';

  @override
  String get lostCardName => 'Adınız';

  @override
  String get lostCardMapHint =>
      'Karta harita düğmesi eklemek için, otelinizin girişindeyken onu Dönüş yolu bölümüne kaydedin.';

  @override
  String get lostCardShow => 'Kartı göster';

  @override
  String get backupTitle => 'Yedek dosyası';

  @override
  String get backupHint =>
      'Yeni telefona mı geçiyorsunuz? Kişilerinizi, otelinizi, hatminizi, kayıtlı dualarınızı ve ayarlarınızı bir dosyaya kaydedip orada geri yükleyin. Dosyayı eline geçiren herkes okuyabilir; kimseyle paylaşmayın.';

  @override
  String get backupSave => 'Yedeği kaydet';

  @override
  String get backupRestore => 'Geri yükle';

  @override
  String get backupSaved => 'Yedek kaydedildi';

  @override
  String get backupSaveFailed =>
      'Yedek kaydedilemedi. Başka bir klasör seçip tekrar deneyin.';

  @override
  String backupRestoreQuestion(String date) {
    return '$date tarihli yedek geri yüklensin mi? Bu telefondaki kişilerinizin, ilerlemenizin ve ayarlarınızın yerini alır.';
  }

  @override
  String get backupRestored => 'Yedek geri yüklendi';

  @override
  String get backupNotValid =>
      'Bu dosya bir Rafik yedeği değil veya hasarlı. Hiçbir şey değiştirilmedi.';

  @override
  String get backupTooNew =>
      'Bu yedek Rafik\'in daha yeni bir sürümünden. Uygulamayı güncelleyip geri yükleyin.';

  @override
  String get backupRestoreFailed =>
      'Yedek geri yüklenemedi. Verileriniz olduğu gibi duruyor.';

  @override
  String get guidanceTitle => 'Hükümler ve rehberlik';

  @override
  String get guidanceDraft => 'Taslak, henüz bir âlim tarafından incelenmedi';

  @override
  String get guidanceDraftBody =>
      'Buna göre hareket etmeyin. Yetkili bir incelemeci onaylayana kadar yayımlanan uygulamada görünmez.';

  @override
  String get guidanceAvoid => 'Kaçının';

  @override
  String get guidanceDiffer => 'Âlimler farklı görüştedir';

  @override
  String get guidanceMistake => 'Hata';

  @override
  String get guidanceInstead => 'Doğrusu';

  @override
  String get guidanceSources => 'Kaynaklar';

  @override
  String get guidanceAskScholar =>
      'Bu genel bir rehberdir. Kendi durumunuz için bir âlime veya kafile rehberinize sorun.';

  @override
  String get guidanceLinkCopied => 'Bağlantı kopyalandı';

  @override
  String get hajjTypeQuestion => 'Hangi haccı yapıyorsunuz?';

  @override
  String get hajjTypeCompare => 'Üç çeşidi karşılaştır';

  @override
  String get drawingReplay => 'Yürüyüşü yeniden görmek için çizime dokunun';
}
