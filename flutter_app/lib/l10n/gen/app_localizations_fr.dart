// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get small => 'Petite';

  @override
  String get middle => 'Moyenne';

  @override
  String get aqabah => 'Aqabah';

  @override
  String get confirmReset => 'Confirmer la remise à zéro';

  @override
  String resetTheCurrentCounterOf(Object activeLapCount) {
    return 'Remettre à zéro le compteur actuel ($activeLapCount sur 7) ?';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get reset => 'Remettre à zéro';

  @override
  String allahuAkbarPebbleOf7(Object before) {
    return 'Allahu Akbar — Caillou $before sur 7';
  }

  @override
  String countedLapOf7(Object before) {
    return 'Tour $before sur 7 compté';
  }

  @override
  String get gpsLapTitle => 'Compter les tours par GPS';

  @override
  String get gpsLapOptional =>
      'Facultatif. Le comptage au toucher marche toujours.';

  @override
  String get gpsLapHowTawaf =>
      'Activez-le lorsque vous êtes aligné avec la Pierre noire. Le téléphone vibre à chaque tour compté.';

  @override
  String get gpsLapHowSai =>
      'Activez-le à Safa, ou à l\'extrémité où commence votre prochain trajet. Le téléphone vibre à chaque trajet compté.';

  @override
  String get gpsLapLimit =>
      'Dans le Haram, le GPS peut se tromper de plusieurs dizaines de mètres, manquer un tour ou mal le compter. Gardez aussi votre propre compte.';

  @override
  String get gpsLapSeventh => 'Vous confirmez vous-même le septième tour.';

  @override
  String get gpsLapScreenOn =>
      'Gardez l\'application ouverte et l\'écran allumé. Votre position reste sur ce téléphone.';

  @override
  String get gpsLapTurnOn => 'Activer le comptage GPS';

  @override
  String get gpsLapNoSignal =>
      'Recherche d\'un bon signal GPS. Pour l\'instant, touchez à chaque tour.';

  @override
  String get gpsLapAwayTawaf =>
      'Vous êtes trop loin de la Kaaba pour le comptage GPS.';

  @override
  String get gpsLapAwaySai =>
      'Vous êtes trop loin de Safa et Marwah pour le comptage GPS.';

  @override
  String get gpsLapWaitTawaf =>
      'Le comptage GPS commence à l\'alignement de la Pierre noire.';

  @override
  String get gpsLapWaitSafa => 'Le comptage GPS commence à Safa.';

  @override
  String get gpsLapWaitMarwah => 'Le comptage GPS commence à Marwah.';

  @override
  String gpsLapFollowing(int lap) {
    return 'Le GPS suit le tour $lap.';
  }

  @override
  String gpsLapCounted(int lap) {
    return 'Le GPS a compté le tour $lap. Si c\'est faux, annulez-le.';
  }

  @override
  String get gpsLapUnsure =>
      'Le GPS n\'est pas sûr de ce tour. Touchez quand vous l\'avez terminé.';

  @override
  String get gpsLapConfirmLast =>
      'Le tour 7 semble terminé. Touchez une fois que vous l\'avez accompli.';

  @override
  String get gpsLapLocationOff =>
      'La localisation est désactivée. Activez-la, ou continuez à toucher.';

  @override
  String get gpsLapDenied =>
      'La localisation n\'est pas autorisée pour cette application. Continuez à toucher.';

  @override
  String get gpsLapUnavailable =>
      'Le GPS ne peut pas être lu pour le moment. Continuez à toucher.';

  @override
  String gpsLapAlready(int lap) {
    return 'Le GPS vient de compter le tour $lap.';
  }

  @override
  String get gpsLapCountAnyway => 'En compter un autre';

  @override
  String get undo => 'Annuler';

  @override
  String get tawaf => 'Tawaf';

  @override
  String get saI => 'Sa\'i';

  @override
  String get jamarat => 'Jamarat';

  @override
  String get completed => 'Terminé ✓';

  @override
  String get allahuAkbarTap => 'Allahu Akbar · Touchez';

  @override
  String get tapAfterEachLap => 'Touchez après chaque tour';

  @override
  String get undo2 => 'Annuler';

  @override
  String get favorites => 'Favoris';

  @override
  String get translation => 'Traduction';

  @override
  String get nightMode => 'Mode nuit';

  @override
  String get duas => 'Douas';

  @override
  String get umrah => 'Omra';

  @override
  String get counter => 'Compteur';

  @override
  String get qibla => 'Qibla';

  @override
  String get search => 'Rechercher';

  @override
  String saved(Object favoritesCount) {
    return 'Enregistrées ($favoritesCount)';
  }

  @override
  String get wasiyya => 'Wasiyya';

  @override
  String get prayerTimesQiblaUpdatedOffline =>
      'Heures de prière et Qibla mises à jour hors ligne depuis votre GPS ✓';

  @override
  String get locationServiceGpsIsOff =>
      'La localisation (GPS) est désactivée. Activez-la ou choisissez une ville dans la liste.';

  @override
  String get locationPermissionDeclinedYouCan =>
      'Accès à la position refusé. Vous pouvez choisir une ville vous-même.';

  @override
  String get locationPermissionIsBlockedIn =>
      'L\'accès à la position est bloqué dans les réglages. Choisissez une ville ou autorisez-le dans les réglages.';

  @override
  String get gpsTimedOutIndoorsTry =>
      'Le GPS ne répond pas à l\'intérieur. Essayez près d\'une fenêtre ou choisissez votre ville dans la liste.';

  @override
  String get couldNotReadGpsRight =>
      'Position GPS illisible pour le moment. Vérifiez que la localisation est activée ou choisissez une ville.';

  @override
  String get n100Offline => '100 % hors ligne';

  @override
  String get locating => 'Localisation...';

  @override
  String get useMyGps => 'Utiliser mon GPS';

  @override
  String get cityMethod => 'Ville et méthode';

  @override
  String get privacyFirstCoordinatesStayStrictly =>
      'Vie privée d\'abord : vos coordonnées restent sur votre appareil et ne sont jamais envoyées à un serveur.';

  @override
  String get nextPrayer => 'Prochaine prière';

  @override
  String get inLabel => 'Dans';

  @override
  String get qiblaCompass => 'Boussole de la Qibla';

  @override
  String get nearTheKaaba => 'Près de la Kaaba';

  @override
  String get youAreInMakkahMay =>
      'Vous êtes à La Mecque — qu\'Allah accepte votre omra';

  @override
  String get alignedWithTheQibla => 'Vous êtes face à la Qibla ✓';

  @override
  String turnRight(Object deltaToQibla) {
    return 'Tournez à droite de $deltaToQibla°';
  }

  @override
  String turnLeft(Object deltaToQibla) {
    return 'Tournez à gauche de $deltaToQibla°';
  }

  @override
  String distanceToKaabaKmMove(Object distanceToKaabaKm) {
    return 'Distance de la Kaaba : $distanceToKaabaKm km · Bougez le téléphone en ∞ pour calibrer';
  }

  @override
  String get orientNorth => 'Orientez-vous au nord :';

  @override
  String get liveCompassRotatesAutomaticallyOn =>
      'La boussole tourne d\'elle-même sur les téléphones équipés d\'un magnétomètre.';

  @override
  String get todaySPrayerTimes => 'Heures de prière du jour';

  @override
  String get next => 'Suivant';

  @override
  String get midnight => 'Minuit';

  @override
  String get last3rdTahajjud => 'Dernier tiers (Tahajjud)';

  @override
  String get openMorningAdhkar => 'Ouvrir les adhkar du matin';

  @override
  String get openEveningAdhkar => 'Ouvrir les adhkar du soir';

  @override
  String get authenticPropheticRemembranceForThis =>
      'Invocations prophétiques authentiques pour ce moment de la journée';

  @override
  String get cityPrayerCalculation => 'Ville et calcul des prières';

  @override
  String get calculationMethod => 'Méthode de calcul';

  @override
  String get asrJuristic => 'École pour l\'Asr :';

  @override
  String get searchCityMakkahCairoJakarta =>
      'Chercher une ville (La Mecque, Le Caire, Jakarta...)';

  @override
  String stepOf(Object stepNumber, Object totalSteps) {
    return 'Étape $stepNumber sur $totalSteps';
  }

  @override
  String get counter7 => 'Compteur (7)';

  @override
  String get done => 'Fait ✓';

  @override
  String get mark => 'Cocher';

  @override
  String dua(Object i) {
    return 'Doua $i';
  }

  @override
  String get stopAudio => 'Arrêter l\'audio';

  @override
  String get listenToDua => 'Écouter la doua';

  @override
  String get jamarat2 => 'Jamarat';

  @override
  String get counter2 => 'Compteur';

  @override
  String get addPrayerRequest => 'Ajouter une demande de doua';

  @override
  String get personName => 'Nom de la personne';

  @override
  String get prayerRequest => 'Demande de doua';

  @override
  String get save => 'Enregistrer';

  @override
  String get goodnessInThisWorldHereafter =>
      'Le bien ici-bas et dans l\'au-delà';

  @override
  String get personalDuaListWasiyya => 'Liste personnelle de douas (Wasiyya)';

  @override
  String get saveNamesRequestsToPray =>
      'Notez les noms et les demandes pour prier à la Kaaba — 100 % hors ligne';

  @override
  String get addPrayerRequest2 => 'Ajouter une demande de doua';

  @override
  String get uncheckAll => 'Tout décocher';

  @override
  String all(Object all) {
    return 'Toutes ($all)';
  }

  @override
  String pending(Object pendingCount) {
    return 'À faire ($pendingCount)';
  }

  @override
  String prayed(Object doneCount) {
    return 'Faites ($doneCount)';
  }

  @override
  String get addYourParentsFamilyAnd =>
      'Ajoutez vos parents, votre famille et vos proches pour ne jamais oublier de prier pour eux à la Kaaba.';

  @override
  String get noItemsInThisFilter => 'Aucun élément dans ce filtre';

  @override
  String get delete => 'Supprimer';

  @override
  String index(Object sectionTitle, Object list) {
    return 'Index $sectionTitle ($list)';
  }

  @override
  String get close => 'Fermer';

  @override
  String get saved2 => '★ Enregistrée';

  @override
  String get save2 => '★ Enregistrer';

  @override
  String get share => 'Partager';

  @override
  String positionOfTotal(Object index, Object total) {
    return '$index sur $total';
  }

  @override
  String get listen => 'Écouter';

  @override
  String stop(Object currentRep, Object totalReps) {
    return 'Arrêter ($currentRep/$totalReps)';
  }

  @override
  String get stop2 => 'Arrêter';

  @override
  String get nextDua => 'Doua suivante';

  @override
  String get confirmLapReset => 'Confirmer la remise à zéro des tours';

  @override
  String resetCounterCurrentlyOf7(Object modeName, Object count) {
    return 'Remettre à zéro le compteur $modeName (actuellement $count sur 7) ?';
  }

  @override
  String get lap => '+ Tour';

  @override
  String get duaTranslationTransliteration =>
      'Traduction et translittération des douas';

  @override
  String get translit => 'Translit.';

  @override
  String quranTranslationSource(String source) {
    return 'Traduction du Coran : $source';
  }

  @override
  String get autoSystem => 'Selon le système';

  @override
  String get adhkarRemindersAndroidWidget =>
      'Rappels d\'adhkar et widget Android';

  @override
  String get n100OfflineOnDeviceReminders =>
      'Rappels 100 % hors ligne sur l\'appareil. Pour ajouter le widget : appui long sur l\'écran d\'accueil → Widgets → Rafik.';

  @override
  String get scheduledOfflineRemindersTheHome =>
      'Les rappels hors ligne et le widget d\'écran d\'accueil fonctionnent dans l\'application Android installée.';

  @override
  String get morningAdhkar => 'Adhkar du matin';

  @override
  String get eveningAdhkar => 'Adhkar du soir';

  @override
  String get fridayAlKahfSalawat10 => 'Vendredi (Al-Kahf et salawat · 10 h)';

  @override
  String get homeScreenWidgetUpdatedWith =>
      'Widget mis à jour avec la doua actuelle ✓';

  @override
  String get addTheWidgetFromYour =>
      'Ajoutez d\'abord le widget depuis l\'écran d\'accueil Android';

  @override
  String get syncWidget => 'Synchroniser le widget';

  @override
  String get testReminderNotificationSent => 'Notification d\'essai envoyée ✓';

  @override
  String get testAlert => 'Tester la notification';

  @override
  String get couldNotSaveImage => 'Impossible d\'enregistrer l\'image';

  @override
  String get formattedDuaCopiedForSharing => 'Doua copiée, prête à partager';

  @override
  String get shareDuaCard => 'Partager la carte de doua';

  @override
  String get saveImagePng => 'Enregistrer l\'image PNG';

  @override
  String get copyText => 'Copier le texte';

  @override
  String get noMatchingDuasFound => 'Aucune doua trouvée';

  @override
  String get searchResults => 'Résultats de la recherche';

  @override
  String get tryAnotherArabicKeywordSuch =>
      'Essayez un autre mot arabe, comme pardon, subsistance ou guérison.';

  @override
  String get clearTheSearchBoxTo =>
      'Effacez la recherche pour revenir à vos cartes.';

  @override
  String get noFavoritesYet => 'Pas encore de favoris';

  @override
  String get tapTheStarButtonOn =>
      'Touchez l\'étoile d\'une carte de doua pour l\'enregistrer ici et la retrouver vite.';

  @override
  String get tapTheFavoritesButtonAgain =>
      'Touchez de nouveau le bouton Favoris pour revenir.';

  @override
  String opened(Object effectiveAdhkarMode) {
    return '$effectiveAdhkarMode : ouvert';
  }

  @override
  String showingFavorites(Object favoriteKeys) {
    return 'Favoris affichés ($favoriteKeys)';
  }

  @override
  String silentReadingRepeatS(
    Object repNum,
    Object totalReps,
    Object remainingSec,
  ) {
    return 'Lecture silencieuse — répétez ($repNum / $totalReps) • $remainingSec s';
  }

  @override
  String silentAutoAdvanceNextIn(Object remainingSec) {
    return 'Défilement silencieux — suivante dans $remainingSec s';
  }

  @override
  String finishedMovingToNextCard(Object remainingSec) {
    return 'Terminé — carte suivante dans $remainingSec s';
  }

  @override
  String cachingQuranRecitationsOffline0(Object items) {
    return 'Enregistrement des récitations hors ligne (0 / $items)...';
  }

  @override
  String savingOfflineAudio(Object completed, Object total, Object pct) {
    return 'Enregistrement de l\'audio hors ligne : $completed / $total ($pct %)';
  }

  @override
  String get allQuranRecitationsCachedReady =>
      'Toutes les récitations du Coran sont enregistrées ! Prêtes à écouter hors ligne.';

  @override
  String get darkGold => 'Noir et or (nuit)';

  @override
  String get haramEmerald => 'Émeraude du Haram';

  @override
  String get pureDaylight => 'Lumière du jour';

  @override
  String get warmParchment => 'Noir et or (jour)';

  @override
  String get ummAlQuraMakkah => 'Umm al-Qura (La Mecque)';

  @override
  String get muslimWorldLeague => 'Ligue islamique mondiale';

  @override
  String get egyptianGeneralAuthority => 'Autorité générale égyptienne';

  @override
  String get univOfIslamicSciencesKarachi =>
      'Univ. des sciences islamiques, Karachi';

  @override
  String get isnaNorthAmerica => 'ISNA (Amérique du Nord)';

  @override
  String get kemenagIndonesia => 'KEMENAG (Indonésie)';

  @override
  String get diyanetTurkey => 'Diyanet (Turquie)';

  @override
  String get ummAlQura => 'Umm al-Qura';

  @override
  String get mwl => 'LIM';

  @override
  String get egypt => 'Égypte';

  @override
  String get karachi => 'Karachi';

  @override
  String get standardShafiIMalikiHanbali =>
      'Standard (chaféite / malikite / hanbalite)';

  @override
  String get hanafi => 'Hanafite';

  @override
  String get standard => 'Standard';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Lever du soleil';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String get zikrUmrahDuas => 'Rafik : quotidien, omra et hajj';

  @override
  String searchAllDuas(int count) {
    return 'Rechercher parmi les $count douas...';
  }

  @override
  String get settingsTheme => 'Réglages et thème';

  @override
  String get language => 'Langue';

  @override
  String get appearance => 'Apparence';

  @override
  String get duaTypographySize => 'Taille du texte des douas';

  @override
  String get offlineQuranAudio => 'Audio du Coran hors ligne';

  @override
  String get cacheMisharyAlafasyQuranRecitations =>
      'Enregistrez les récitations du Coran de Mishary Alafasy pour les écouter 100 % hors ligne.';

  @override
  String get saveAllQuranAudioOffline => 'Enregistrer tout l\'audio du Coran';

  @override
  String get allQuranAudioSavedOffline =>
      'Tout l\'audio du Coran est enregistré';

  @override
  String get previous => 'Précédent';

  @override
  String get readySwipeOrTapNext =>
      'Prêt — glissez ou touchez Suivant pour une récitation continue';

  @override
  String get silentModeAutoAdvancesBy =>
      'Mode silencieux — avance selon la durée de lecture';

  @override
  String get autoAudioEnabled2 => 'Audio automatique activé';

  @override
  String get playbackStopped => 'Lecture arrêtée';

  @override
  String get recitingHolyQuranVerse => 'Récitation d\'un verset du Coran...';

  @override
  String get recitingSupplication => 'Récitation de la doua...';

  @override
  String get finishedRecitingTapNextTo =>
      'Récitation terminée — touchez Suivant pour continuer';

  @override
  String get morning4Am11Am => 'Matin (4 h – 11 h)';

  @override
  String get evening4Pm11Pm => 'Soir (16 h – 23 h)';

  @override
  String get umrahRites => 'Rites de l\'omra';

  @override
  String get holyQuran => 'Saint Coran';

  @override
  String get sunnahDuas => 'Douas de la Sunna';

  @override
  String get spouseKids => 'Conjoint et enfants';

  @override
  String get kinship => 'Famille proche';

  @override
  String get friends => 'Amis';

  @override
  String get ummahDeceased => 'Oumma et défunts';

  @override
  String completed2(Object current, Object target) {
    return 'Terminé ($current / $target)';
  }

  @override
  String repeatCounterTap(Object current, Object target) {
    return 'Répétitions : $current / $target (touchez)';
  }

  @override
  String get completedAllUmrahRitesMay =>
      'Tous les rites de l\'omra sont terminés. Qu\'Allah accepte votre omra !';

  @override
  String get completedAdhkarMayAllahProtect =>
      'Adhkar terminés. Qu\'Allah vous protège.';

  @override
  String get completedAllHolyQuranDuas =>
      'Toutes les douas du Saint Coran sont terminées.';

  @override
  String get completedAllPropheticSunnahDuas =>
      'Toutes les douas de la Sunna sont terminées.';

  @override
  String get completedAllDuasInThis =>
      'Toutes les douas de cette section sont terminées.';

  @override
  String get sectionMorningAdhkar => 'Adhkar du matin';

  @override
  String get sectionEveningAdhkar => 'Adhkar du soir';

  @override
  String get morningAdhkarSwitched => 'Passage aux adhkar du matin';

  @override
  String get eveningAdhkarSwitched => 'Passage aux adhkar du soir';

  @override
  String get loopOn => 'Doua répétée en boucle pour la mémoriser';

  @override
  String get loopOff => 'Répétition en boucle désactivée';

  @override
  String qiblaBearingDistance(Object degrees, Object direction, Object km) {
    return 'Direction de la Qibla : $degrees° ($direction) · $km km';
  }

  @override
  String get duaCardDownloaded => 'Carte de doua téléchargée en PNG';

  @override
  String duaCardSaved(Object filename) {
    return 'Image de la carte enregistrée : $filename';
  }

  @override
  String get shareBrand => 'Rafik · Quotidien, omra et hajj (hors ligne)';

  @override
  String get translationOff => 'Non';

  @override
  String get sourceQuran => 'Coran';

  @override
  String get sourceHadith => 'Hadith';

  @override
  String get sourceAthar => 'Parole d\'un Compagnon';

  @override
  String get sourceGeneral => 'Invocation générale';

  @override
  String get tagHealing => 'Guérison';

  @override
  String get tagProvision => 'Subsistance (Rizq)';

  @override
  String get tagChildren => 'Enfants pieux';

  @override
  String get tagRelief => 'Soulagement';

  @override
  String get tagMercy => 'Miséricorde et pardon';

  @override
  String get tagSuccess => 'Réussite';

  @override
  String get toolChecklist => 'Liste';

  @override
  String get toolWayBack => 'Retour';

  @override
  String get toolEmergency => 'Urgence';

  @override
  String get checklistTitle => 'Préparatifs et bagages';

  @override
  String get checklistResetQuestion => 'Tout décocher et recommencer ?';

  @override
  String get checklistDocuments => 'Documents';

  @override
  String get checklistClothing => 'Ihram et vêtements';

  @override
  String get checklistHealth => 'Santé';

  @override
  String get checklistPhoneMoney => 'Téléphone et argent';

  @override
  String get checklistBeforeTravel => 'Avant le départ';

  @override
  String get itemPassport => 'Passeport (vérifiez la date d\'expiration)';

  @override
  String get itemVisa => 'Visa et permis d\'omra ou de hajj';

  @override
  String get itemCopies => 'Copies du passeport et du visa';

  @override
  String get itemVaccines =>
      'Carnet de vaccination (vérifiez les règles en vigueur)';

  @override
  String get itemBooking => 'Adresse de l\'hôtel et réservations';

  @override
  String get itemIhram => 'Tenue d\'ihram, avec une de rechange';

  @override
  String get itemClothes => 'Vêtements confortables et pudiques';

  @override
  String get itemFootwear => 'Chaussures confortables déjà portées';

  @override
  String get itemBeltBag => 'Ceinture-pochette pour téléphone et argent';

  @override
  String get itemUnscented => 'Savon et produits de toilette sans parfum';

  @override
  String get itemMedicines => 'Vos médicaments, avec les ordonnances';

  @override
  String get itemFirstAid => 'Pansements et premiers soins';

  @override
  String get itemBottle => 'Gourde réutilisable';

  @override
  String get itemSun => 'Protection solaire, par exemple un parapluie';

  @override
  String get itemSim => 'Carte SIM saoudienne ou itinérance';

  @override
  String get itemCharger => 'Chargeur et batterie externe';

  @override
  String get itemMoney => 'Espèces et carte bancaire';

  @override
  String get itemOfflineAudio =>
      'Enregistrer l\'audio pour l\'écouter hors ligne (Réglages)';

  @override
  String get itemRawdah => 'Réserver la visite de la Rawdah dans Nusuk';

  @override
  String get itemLearnSteps =>
      'Lire toutes les étapes de l\'omra dans le guide';

  @override
  String get itemContacts =>
      'Ajouter le responsable du groupe aux contacts d\'urgence';

  @override
  String get itemFamily => 'Communiquer votre itinéraire à la famille';

  @override
  String get openNusuk => 'Ouvrir Nusuk';

  @override
  String get emergencyTitle => 'Numéros d\'urgence';

  @override
  String get emergencyInsideSaudi =>
      'Sauf mention contraire, ces numéros fonctionnent en Arabie saoudite.';

  @override
  String get numberUnified =>
      'Urgences unifiées (La Mecque, Médine, Riyad, province de l\'Est)';

  @override
  String get numberAmbulance => 'Ambulance (Croissant-Rouge)';

  @override
  String get numberCivilDefense => 'Défense civile (incendie et secours)';

  @override
  String get numberPolice => 'Police';

  @override
  String get numberHealth => 'Ligne de conseil du ministère de la Santé';

  @override
  String get numberPilgrimCare =>
      'Centre d\'assistance aux pèlerins (ministère du Hajj et de l\'Omra)';

  @override
  String get numberPilgrimCareAbroad =>
      'Centre d\'assistance aux pèlerins, aussi depuis l\'étranger';

  @override
  String get myContacts => 'Mes contacts';

  @override
  String get myContactsHint =>
      'Responsable du groupe, famille ou ambassade de votre pays. Conservés uniquement sur ce téléphone.';

  @override
  String get addContact => 'Ajouter un contact';

  @override
  String get contactName => 'Nom';

  @override
  String get contactPhone => 'Numéro de téléphone';

  @override
  String contactDeleteQuestion(Object name) {
    return 'Retirer $name de vos contacts ?';
  }

  @override
  String get call => 'Appeler';

  @override
  String numberCopied(Object number) {
    return 'Numéro copié : $number';
  }

  @override
  String get wayBackTitle => 'Retrouver votre chemin';

  @override
  String get wayBackHint =>
      'Enregistrez un lieu quand vous êtes devant son entrée. Cela marche sans internet et reste sur ce téléphone.';

  @override
  String get placeHotel => 'Hôtel';

  @override
  String get placeTent => 'Tente ou point de rendez-vous';

  @override
  String get saveThisPlace => 'Enregistrer ma position';

  @override
  String get updatePlace => 'Remplacer par ma position';

  @override
  String get placeReplaceQuestion =>
      'Remplacer le lieu enregistré par votre position actuelle ?';

  @override
  String placeWeakSignalQuestion(Object meters) {
    return 'Le signal est faible : la position peut être décalée de $meters m. L\'enregistrer quand même ?';
  }

  @override
  String get placeDeleteQuestion => 'Supprimer ce lieu enregistré ?';

  @override
  String get placeCopied => 'Lien de position copié';

  @override
  String get placeNearby => 'Vous êtes tout près';

  @override
  String metersAway(Object meters) {
    return 'À $meters m';
  }

  @override
  String kilometersAway(Object km) {
    return 'À $km km';
  }

  @override
  String locationAccuracy(Object meters) {
    return 'Votre position est précise à environ $meters m';
  }

  @override
  String noCompassDirection(Object direction) {
    return 'Pas de boussole : allez vers $direction';
  }

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get linkCopied => 'Lien copié';

  @override
  String counterDoneTitle(Object name) {
    return '$name : terminé';
  }

  @override
  String get counterDoneMessage => 'Qu\'Allah l\'accepte de vous.';

  @override
  String nextStepInGuide(Object step) {
    return 'Ensuite dans le guide : $step';
  }

  @override
  String get openGuideStep => 'Ouvrir cette étape';

  @override
  String get startSaiCounter => 'Lancer le compteur du Sa\'i';

  @override
  String nextPillar(Object pillar) {
    return 'Ensuite : $pillar';
  }

  @override
  String get counterStartAgain => 'Recommencer un décompte';

  @override
  String get umrahCompleteTitle => 'Votre omra est terminée';

  @override
  String get umrahAcceptMessage => 'Qu\'Allah accepte votre omra.';

  @override
  String get hajjCompleteTitle => 'Votre hajj est terminé';

  @override
  String get hajjAcceptMessage => 'Qu\'Allah accepte votre hajj.';

  @override
  String get guideClearTicks => 'Tout décocher pour la prochaine fois';

  @override
  String get quran => 'Coran';

  @override
  String get suraList => 'Sourates';

  @override
  String get juzList => 'Juz';

  @override
  String juzN(Object n) {
    return 'Juz $n';
  }

  @override
  String ayatCount(Object n) {
    return '$n versets';
  }

  @override
  String get meccan => 'Mecquoise';

  @override
  String get medinan => 'Médinoise';

  @override
  String get searchQuran => 'Rechercher une sourate ou un verset';

  @override
  String ayahMatches(Object n) {
    return 'Versets trouvés : $n';
  }

  @override
  String get khatmaTitle => 'Khatma';

  @override
  String get khatmaStart => 'Commencer une khatma';

  @override
  String khatmaToday(Object place) {
    return 'Aujourd\'hui, lisez jusqu\'à $place';
  }

  @override
  String khatmaBehind(Object juz) {
    return '$juz juz de retard';
  }

  @override
  String khatmaDayOf(Object day, Object days) {
    return 'Jour $day sur $days';
  }

  @override
  String khatmaProgress(Object percent) {
    return '$percent % du Coran lu';
  }

  @override
  String get continueReading => 'Reprendre la lecture';

  @override
  String get startReading => 'Commencer la lecture';

  @override
  String get khatmaStop => 'Arrêter cette khatma';

  @override
  String get khatmaStopQuestion =>
      'Arrêter cette khatma ? Votre marque-page est conservé.';

  @override
  String get khatmaDone => 'Khatma terminée';

  @override
  String khatmaCompleted(Object n) {
    return 'Khatmas terminées : $n';
  }

  @override
  String get khatmaNew => 'Commencer une nouvelle khatma';

  @override
  String get playFromHere => 'Écouter à partir de ce verset';

  @override
  String get markStoppedHere => 'J\'ai lu jusqu\'ici';

  @override
  String get bookmarkHere => 'Arrêté ici';

  @override
  String get ayahCopied => 'Verset copié';

  @override
  String get saveAudioFailed =>
      'Une partie de l\'audio n\'a pas pu être enregistrée. Vérifiez internet et réessayez.';

  @override
  String nextSura(Object name) {
    return 'Suivante : $name';
  }

  @override
  String previousSura(Object name) {
    return 'Précédente : $name';
  }

  @override
  String get sajda => 'Prosternation';

  @override
  String get quranSource =>
      'Texte du Coran : Tanzil Project (tanzil.net), graphie uthmani, non modifié. Récitation : Mishary Alafasy (everyayah.com).';

  @override
  String get readerOptions => 'Options de lecture';

  @override
  String get viewPages => 'Mushaf';

  @override
  String get viewPagesHint =>
      'Les pages du mushaf de Médine, ligne pour ligne. Touchez un verset pour en voir le sens. La taille du texte s\'applique aux deux autres affichages.';

  @override
  String get goToPage => 'Aller à la page';

  @override
  String get openPage => 'Ouvrir';

  @override
  String get reciters => 'Récitateurs';

  @override
  String get recitationNeedsInternet =>
      'Ce verset n\'est pas enregistré pour ce récitateur. Connectez-vous à internet, ou enregistrez d\'abord la sourate.';

  @override
  String saveThisSura(String name) {
    return 'Enregistrer $name';
  }

  @override
  String get saveWholeQuran => 'Enregistrer tout le Coran';

  @override
  String saveWholeQuranConfirm(String reciter, String size) {
    return 'Le Coran entier par $reciter occupe environ $size. Le Wi-Fi est préférable. Gardez Rafik ouvert pendant l\'enregistrement ; s\'il s\'arrête, il reprendra au même endroit la prochaine fois.';
  }

  @override
  String get startSaving => 'Enregistrer';

  @override
  String get stopSaving => 'Arrêter';

  @override
  String savingAyat(int done, int total) {
    return 'Enregistrement : $done versets sur $total';
  }

  @override
  String suraSaved(String name) {
    return '$name est enregistrée';
  }

  @override
  String surasSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sourates enregistrées',
      one: '1 sourate enregistrée',
      zero: 'Lecture par internet',
    );
    return '$_temp0';
  }

  @override
  String get wholeQuranSaved => 'Coran entier enregistré';

  @override
  String get deleteAudio => 'Supprimer l\'audio enregistré';

  @override
  String deleteAudioConfirm(String reciter) {
    return 'Supprimer de ce téléphone la récitation enregistrée de $reciter ?';
  }

  @override
  String get recitersNote =>
      'Récitations : everyayah.com. Une sourate enregistrée se lit sans internet.';

  @override
  String get mushafSource =>
      'Pages : mushaf de Médine, édition 1441 H. Texte et police : DigitalKhatt.';

  @override
  String get viewContinuous => 'Continu';

  @override
  String get viewByAyah => 'Verset par verset';

  @override
  String get quranScript => 'Graphie';

  @override
  String get scriptUthmani => 'Uthmani';

  @override
  String get scriptIndopak => 'Indo-pakistanaise';

  @override
  String get indopakSource =>
      'Texte et police indo-pakistanais : DigitalKhatt.';

  @override
  String get meaning => 'Sens';

  @override
  String get meaningOff => 'Arabe seulement';

  @override
  String get meaningMissing =>
      'La traduction n\'a pas pu s\'ouvrir. Le texte arabe est complet.';

  @override
  String get textSize => 'Taille du texte';

  @override
  String editionSource(String title, String site, String version) {
    return '$title. Source : $site, version $version, non modifiée.';
  }

  @override
  String pageN(int n) {
    return 'Page $n';
  }

  @override
  String get saveAyah => 'Enregistrer le verset';

  @override
  String get unsaveAyah => 'Retirer des enregistrés';

  @override
  String get savedAyat => 'Enregistrés';

  @override
  String get savedEmpty =>
      'Aucun verset enregistré. Ouvrez une sourate, touchez un verset et choisissez « Enregistrer le verset ».';

  @override
  String get shareAsImage => 'Partager en image';

  @override
  String ayahImageSaved(String filename) {
    return 'Image enregistrée : $filename';
  }

  @override
  String meaningMatches(String n) {
    return 'Trouvés dans la traduction : $n';
  }

  @override
  String get worshipTitle => 'Mes jours d’adoration';

  @override
  String get worshipBegin => 'Commencez par une œuvre aujourd’hui';

  @override
  String worshipStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours de suite',
      one: '$n jour',
    );
    return '$_temp0';
  }

  @override
  String worshipToday(int done, int total) {
    return 'Aujourd’hui : $done sur $total';
  }

  @override
  String worshipCount(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get worshipDeeds => 'Œuvres du jour';

  @override
  String get worshipAuto =>
      'Rafik coche ce que vous faites dans l’application. Cochez le reste vous-même.';

  @override
  String get deedPrayers => 'Les cinq prières';

  @override
  String get deedPrayersHint => 'D’après votre suivi des prières';

  @override
  String get deedQuranHint => 'Lecture, mémorisation ou révision';

  @override
  String get deedAdhkar => 'Adhkar';

  @override
  String get deedAdhkarHint => 'Matin, soir ou après la prière';

  @override
  String get deedTasbihHint => '33 ou plus';

  @override
  String get deedKindness => 'Une bonne action';

  @override
  String get deedKindnessHint => 'Aumône, famille, une bonne parole';

  @override
  String get worshipRowNow => 'De suite';

  @override
  String get worshipLongest => 'Plus longue série';

  @override
  String get worshipAllDays => 'Jours en tout';

  @override
  String get worshipRest =>
      'Un jour manqué n’enlève rien au palmier. Les jours où la prière n’est pas requise n’interrompent pas la série.';

  @override
  String get worshipShowCard => 'Afficher le palmier dans Aujourd’hui';

  @override
  String get palmStage0 => 'Graine';

  @override
  String get palmStage1 => 'Pousse';

  @override
  String get palmStage2 => 'Jeune plant';

  @override
  String get palmStage3 => 'Jeune palmier';

  @override
  String get palmStage4 => 'Grand palmier';

  @override
  String get palmStage5 => 'Palmier chargé de dattes';

  @override
  String palmGrown(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Né de $n bonnes œuvres',
      one: 'Né de $n bonne œuvre',
      zero: 'Plantez-le avec votre première bonne œuvre',
    );
    return '$_temp0';
  }

  @override
  String palmGarden(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n palmiers adultes dans votre jardin',
      one: '$n palmier adulte dans votre jardin',
    );
    return '$_temp0';
  }

  @override
  String get palmPicture =>
      'Une simple image de vos jours, gardée sur ce téléphone. La récompense est auprès d’Allah seul.';

  @override
  String get hifzTitle => 'Mémorisation';

  @override
  String get hifzHint => 'Une petite part chaque jour, avec sa révision';

  @override
  String get hifzStart => 'Commencer';

  @override
  String get hifzGoal => 'Que mémoriser';

  @override
  String get hifzWhole => 'Tout le Coran';

  @override
  String get hifzOneJuz => 'Un juz';

  @override
  String get hifzOneSura => 'Une sourate';

  @override
  String get hifzOrder => 'Commencer par';

  @override
  String get hifzFromStart => 'Le début';

  @override
  String get hifzFromEnd => 'Les sourates courtes';

  @override
  String get hifzEachDay => 'Nouveau chaque jour';

  @override
  String get hifzQuarterPage => '¼ page';

  @override
  String get hifzHalfPage => '½ page';

  @override
  String get hifzOnePage => '1 page';

  @override
  String get hifzTwoPages => '2 pages';

  @override
  String hifzEstimate(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Environ $n jours, jusqu’au $date.',
      one: 'Environ $n jour, jusqu’au $date.',
    );
    return '$_temp0 Si vous manquez un jour, le plan vous attend.';
  }

  @override
  String get hifzKnown => 'Ce que je connais par cœur';

  @override
  String get hifzKnownHint =>
      'Cochez ce que vous savez déjà. Cela rejoint la révision et n’est plus proposé comme nouveau.';

  @override
  String hifzAllQuestion(String name) {
    return 'Savez-vous $name en entier par cœur ? Le reste sera ajouté.';
  }

  @override
  String hifzForgetQuestion(String name) {
    return 'Retirer $name de ce que vous savez ? Ses dates de révision seront perdues.';
  }

  @override
  String get hifzRemove => 'Retirer';

  @override
  String hifzPages(int n, int total) {
    return '$n pages sur $total par cœur';
  }

  @override
  String get hifzLessThanPage => 'Moins d’une page par cœur';

  @override
  String get hifzNew => 'Nouveau pour aujourd’hui';

  @override
  String get hifzMemorize => 'Mémoriser';

  @override
  String get hifzNewDone => 'La part du jour est faite';

  @override
  String get hifzOneMore => 'En prendre une autre';

  @override
  String get hifzReview => 'Révision du jour';

  @override
  String get hifzNoReview => 'Rien à réviser aujourd’hui';

  @override
  String hifzWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n autres attendent les prochains jours',
      one: '$n autre attend les prochains jours',
    );
    return '$_temp0';
  }

  @override
  String hifzToReview(int n) {
    return '$n à réviser';
  }

  @override
  String get hifzTodayDone => 'Terminé pour aujourd’hui';

  @override
  String get hifzGoalDone =>
      'Vous savez tout par cœur. Les révisions continuent.';

  @override
  String get hifzChange => 'Modifier le plan';

  @override
  String get hifzSave => 'Enregistrer le plan';

  @override
  String get hifzStop => 'Arrêter le plan';

  @override
  String get hifzStopQuestion =>
      'Arrêter le plan ? Ce que vous savez reste en révision.';

  @override
  String get hifzRead => 'Lire';

  @override
  String get hifzFirstWords => 'Premiers mots';

  @override
  String get hifzHidden => 'Caché';

  @override
  String get hifzTouchToShow => 'Récitez, puis touchez un verset pour vérifier';

  @override
  String hifzAyahHidden(int n) {
    return 'Verset $n, caché. Touchez pour l’afficher.';
  }

  @override
  String hifzRepeatTimes(int n) {
    return 'Écouter $n fois';
  }

  @override
  String get hifzRepeatOn => 'Répéter jusqu’à l’arrêt';

  @override
  String get hifzLearned => 'Je le sais par cœur';

  @override
  String get hifzWell => 'Je le savais bien';

  @override
  String get hifzAgain => 'À revoir bientôt';

  @override
  String hifzNext(String date) {
    return 'Prochaine révision : $date';
  }

  @override
  String get hifzTeacher =>
      'Récitez à un enseignant quand vous le pouvez. L’application n’entend pas les erreurs.';

  @override
  String get hifzJuzMap => 'Ce que vous savez, juz par juz';

  @override
  String get khatmaPlan => 'Planifier une khatma';

  @override
  String get khatmaPlanHint => 'Terminez le Coran en 3 à 240 jours';

  @override
  String khatmaPagesADay(String date, int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: 'Environ $pages pages par jour',
      one: 'Environ 1 page par jour',
    );
    return '$_temp0, fin le $date';
  }

  @override
  String get khatmaStartsOver =>
      'Reprend depuis Al-Fatiha. Vos versets enregistrés sont conservés.';

  @override
  String get khatmaWithRamadan => 'Terminer avec le ramadan';

  @override
  String get oneDayLess => 'Un jour de moins';

  @override
  String get oneDayMore => 'Un jour de plus';

  @override
  String get ramadan => 'Ramadan';

  @override
  String get ramadanTimetable => 'Calendrier du ramadan';

  @override
  String ramadanInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Le ramadan est attendu dans $n jours',
      one: 'Le ramadan est attendu demain',
    );
    return '$_temp0';
  }

  @override
  String ramadanDay(int n) {
    return 'Jour $n du ramadan';
  }

  @override
  String get suhoorEnds => 'Fin du suhur';

  @override
  String get iftar => 'Iftar';

  @override
  String get imsak => 'Imsak';

  @override
  String get showImsakTitle => 'Afficher l\'imsak';

  @override
  String get showImsakHint =>
      '10 minutes avant le Fajr, par précaution. Le jeûne lui-même commence au Fajr.';

  @override
  String ramadanBegins(String date) {
    return 'Premier jour : $date';
  }

  @override
  String get ramadanMoonHint =>
      'Calculé à l\'avance. Si votre pays annonce un autre jour, décalez-le ici. La date hégirienne change partout dans l\'application.';

  @override
  String get oneDayEarlier => 'Un jour plus tôt';

  @override
  String get oneDayLater => 'Un jour plus tard';

  @override
  String get ramadanLastDay =>
      'Le 30e jour n\'est jeûné que si le croissant n\'est pas vu le 29.';

  @override
  String get ramadanKhatma => 'Lire un juz par jour';

  @override
  String get ramadanKhatmaHint => 'Touchez un juz du calendrier pour le lire.';

  @override
  String get dayColumn => 'Jour';

  @override
  String khatmaDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String get khatmaTodayDone => 'Lecture du jour terminée';

  @override
  String get ramadanPlanTab => 'Programme';

  @override
  String get ramadanTimesTab => 'Horaires';

  @override
  String get ramadanPrepare => 'Se préparer au Ramadan';

  @override
  String ramadanPlanDone(int done, int total) {
    return '$done sur $total faits';
  }

  @override
  String get ramadanPlanPrivate =>
      'Ces marques ne sont que pour vous. Une case vide ne compte pas comme manquée.';

  @override
  String get ramadanEachDay => 'Un peu chaque jour';

  @override
  String get ramadanEachDayNote =>
      'Les œuvres qu’Allah aime le plus sont les plus régulières, même si elles sont peu nombreuses.';

  @override
  String get ramadanBefore => 'Avant le mois';

  @override
  String get ramadanPlanAdd => 'Ajouter le vôtre';

  @override
  String get ramadanPlanAddHint => 'Par exemple : appeler mes parents';

  @override
  String get ramadanPlanRemove => 'Retirer cette ligne de tous les jours ?';

  @override
  String nightBegins(int n) {
    return 'Ce soir commence la nuit $n';
  }

  @override
  String get taskFast => 'Jeûne';

  @override
  String get taskFastNote => 'Malade ou en voyage, rattrapez-le un autre jour.';

  @override
  String get taskPrayers => 'Les cinq prières à l’heure';

  @override
  String taskPrayersMarked(int n) {
    return '$n sur 5 marquées comme faites';
  }

  @override
  String get taskQuran => 'Lecture du Coran';

  @override
  String get taskAdhkar => 'Invocations du matin et du soir';

  @override
  String get taskVoluntary => 'Un jeûne volontaire aujourd’hui';

  @override
  String get taskVoluntaryNote =>
      'Ne jeûnez pas un ou deux jours avant le Ramadan, sauf si c’est votre habitude.';

  @override
  String get taskIftarDua => 'Invocation à l’iftar';

  @override
  String get taskNight => 'Tarawih ou prière de nuit';

  @override
  String get taskNightNote =>
      'Qui prie la nuit en Ramadan avec foi, en espérant la récompense, voit ses péchés passés pardonnés.';

  @override
  String get taskCharity => 'Donner une aumône';

  @override
  String get taskCharityNote =>
      'Le Prophète ﷺ était le plus généreux des hommes, plus encore en Ramadan.';

  @override
  String get taskQadr => 'Rechercher Laylat al-Qadr';

  @override
  String get taskQadrNote =>
      'Cherchez-la dans les nuits impaires des dix dernières, et dites :';

  @override
  String get taskQadrDua =>
      'Ô Allah, Tu es Pardonneur et Tu aimes le pardon, pardonne-moi donc.';

  @override
  String get taskZakat => 'Zakat al-Fitr';

  @override
  String get taskZakatNote =>
      'À donner avant la sortie pour la prière de l’Aïd, pour petits et grands.';

  @override
  String get prepMakeUp => 'Rattraper les jeûnes du dernier Ramadan';

  @override
  String get prepMakeUpNote =>
      'Aïcha, qu’Allah l’agrée, rattrapait les siens en Cha‘ban.';

  @override
  String get prepTimes => 'Vérifier les horaires de votre ville';

  @override
  String get prepDoctor =>
      'Demander à votre médecin pour les médicaments et le jeûne';

  @override
  String get prepDuas => 'Noter les invocations que vous voulez faire';

  @override
  String get prepCharity => 'Mettre de côté pour l’aumône et des repas d’iftar';

  @override
  String get prepCharityNote =>
      'Qui donne à un jeûneur de quoi rompre le jeûne a une récompense semblable à la sienne.';

  @override
  String get ayahImageAction => 'Image ou fond d’écran';

  @override
  String get cardSquare => 'Carré';

  @override
  String get cardStory => 'Story';

  @override
  String get cardLock => 'Écran verrouillé';

  @override
  String get cardBackground => 'Arrière-plan';

  @override
  String get cardTextSize => 'Taille du texte';

  @override
  String get cardMeaning => 'Afficher le sens';

  @override
  String get cardMeaningNoRoom =>
      'Pas assez de place pour le sens sur l’écran verrouillé.';

  @override
  String get cardTooLong => 'Ce verset est trop long pour un écran verrouillé.';

  @override
  String get lockSet => 'Mettre en écran verrouillé';

  @override
  String get lockAsk => 'Remplacer l’image actuelle de l’écran verrouillé ?';

  @override
  String get lockDone => 'Votre écran verrouillé a changé.';

  @override
  String get lockFailed =>
      'Le téléphone ne l’a pas permis. Enregistrez l’image, puis choisissez-la dans les réglages du fond d’écran.';

  @override
  String get lockByHand =>
      'Enregistrez l’image, puis choisissez-la dans les réglages du fond d’écran.';

  @override
  String get bgCloth => 'Étoffe noire';

  @override
  String get bgMarble => 'Marbre blanc';

  @override
  String get bgKaaba => 'La Kaaba';

  @override
  String get bgStars => 'Ciel de nuit';

  @override
  String get bgLanterns => 'Lanternes';

  @override
  String get bgDunes => 'Dunes';

  @override
  String get bgMist => 'Collines dans la brume';

  @override
  String get bgSea => 'Mer';

  @override
  String get greetingCards => 'Cartes de vœux';

  @override
  String get greetingCardsHint => 'Pour le Ramadan, l’Aïd, le Hajj et la Omra';

  @override
  String get greetingMessage => 'Message';

  @override
  String get greetingFrom => 'Votre nom (facultatif)';

  @override
  String get greetingOther => 'Autre message';

  @override
  String get greetingFriday => 'Vendredi';

  @override
  String get greetingThanks => 'Merci';

  @override
  String get greetRamadan1 =>
      'Qu’Allah nous fasse atteindre le Ramadan en bonne santé et accepte nos jeûnes et nos prières.';

  @override
  String get greetRamadan2 => 'Un Ramadan béni à vous et à votre famille.';

  @override
  String get greetEid => 'Qu’Allah accepte de nous et de vous.';

  @override
  String get greetEidFitr2 =>
      'Bonne fête de l’Aïd à vous et à votre famille. Que votre joie dure.';

  @override
  String get greetEidAdha2 =>
      'Qu’Allah accepte votre sacrifice et vos bonnes œuvres.';

  @override
  String get greetHajj1 =>
      'Qu’Allah accepte votre Hajj, vous pardonne et vous ramène sain et sauf.';

  @override
  String get greetHajj2 =>
      'Ne nous oubliez pas dans vos invocations le jour d’Arafat.';

  @override
  String get greetUmrah1 =>
      'Qu’Allah accepte votre Omra et vous ramène à Sa Maison.';

  @override
  String get greetUmrah2 =>
      'Ne nous oubliez pas dans vos invocations près de la Kaaba.';

  @override
  String get greetFriday1 => 'Priez beaucoup sur le Prophète ﷺ aujourd’hui.';

  @override
  String get greetFriday2 =>
      'Il y a aujourd’hui une heure où l’invocation est exaucée. Ne nous oubliez pas.';

  @override
  String get greetThanks1 => 'Qu’Allah vous récompense en bien.';

  @override
  String get greetThanks2 =>
      'Merci pour votre gentillesse. Qu’Allah vous bénisse, vous et votre famille.';

  @override
  String get azanAlertsTitle => 'Adhan et alertes de prière';

  @override
  String get azanAlertsSubtitle =>
      'Adhan et rappels avant la prière, 100 % hors ligne, calculés sur l\'appareil.';

  @override
  String get azanMasterToggle => 'Activer l\'adhan aux heures de prière';

  @override
  String get azanPrayersLabel => 'Prières';

  @override
  String get prePrayerReminder => 'Rappel avant la prochaine prière';

  @override
  String get prePrayerOff => 'Non';

  @override
  String prePrayerMins(int minutes) {
    return '$minutes min';
  }

  @override
  String get muadhinVoiceLabel => 'Voix de l\'adhan (muezzin)';

  @override
  String get muadhinMakkah => 'La Mecque · Cheikh Ali Mulla';

  @override
  String get muadhinMadinah => 'Médine · Cheikh Essam Bukhari';

  @override
  String get muadhinAlafasy => 'Cheikh Mishary Alafasy';

  @override
  String get muadhinAbdulBasit => 'Cheikh Abdul Basit';

  @override
  String get muadhinRifat => 'Cheikh Muhammad Rifat';

  @override
  String get previewAzan => 'Écouter';

  @override
  String get stopAzan => 'Arrêter';

  @override
  String get testAzanBtn => 'Tester l\'adhan';

  @override
  String get azanTestStarted =>
      'Essai de l\'adhan en cours… Touchez Arrêter dans la notification pour couper le son.';

  @override
  String get azanTestStartedIphone =>
      'L\'alerte de l\'adhan arrive dans 5 secondes. Verrouillez votre téléphone pour l\'essayer en conditions réelles.';

  @override
  String get azanIphoneNote =>
      'Sur iPhone, l\'alerte joue le début de l\'adhan, car Apple limite les sons d\'alerte à 30 secondes. Touchez l\'alerte pour entendre l\'adhan complet. Ouvrez Rafik tous les quelques jours pour que les alertes continuent.';

  @override
  String get trackerTitle => 'Mes prières';

  @override
  String get trackerHint => 'Touchez une prière une fois accomplie';

  @override
  String get trackerPrivate => 'Conservé uniquement sur ce téléphone.';

  @override
  String get trackerPrayed => 'Accomplie';

  @override
  String get trackerMissed => 'Manquée';

  @override
  String get trackerNotYet => 'Pas encore l\'heure';

  @override
  String get trackerNotRequired => 'Non requise';

  @override
  String get trackerNotMarked => 'Non marquée';

  @override
  String get trackerDayOff => 'La prière ne m\'est pas requise ce jour-là';

  @override
  String get trackerDayOffHint =>
      'Par exemple pendant les règles. Les autres prières du jour ne sont pas ajoutées aux prières à rattraper.';

  @override
  String get trackerPreviousWeek => 'Semaine précédente';

  @override
  String get trackerNextWeek => 'Semaine suivante';

  @override
  String get qadaTitle => 'Prières à rattraper';

  @override
  String get qadaEmpty =>
      'Rien pour l\'instant. Une prière marquée comme manquée s\'ajoute ici.';

  @override
  String get qadaMadeUp => 'Une rattrapée';

  @override
  String get qadaAddPeriod => 'Ajouter une période';

  @override
  String get qadaAddPeriodHint =>
      'Combien de jours ? Chaque jour ajoute une prière de chacune des cinq. Une année hégirienne compte environ 354 jours.';

  @override
  String get qadaCorrect => 'Corriger le nombre';

  @override
  String get qadaAdvice =>
      'Les savants divergent sur le rattrapage des prières d\'une longue période. Interrogez un savant sur votre propre cas.';

  @override
  String get hijriCalendar => 'Calendrier hégirien';

  @override
  String get calendarToday => 'Aujourd\'hui';

  @override
  String get calendarPreviousMonth => 'Mois précédent';

  @override
  String get calendarNextMonth => 'Mois suivant';

  @override
  String get calendarFast => 'Jeûne recommandé';

  @override
  String get calendarOccasion => 'Occasion';

  @override
  String get calendarComingUp => 'À venir';

  @override
  String get calendarTomorrow => 'Demain';

  @override
  String calendarInDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Dans $n jours',
      one: 'Dans $n jour',
    );
    return '$_temp0';
  }

  @override
  String get calendarCorrection => 'Corriger la date hégirienne';

  @override
  String get calendarDayForward => 'Avancer la date d\'un jour';

  @override
  String get calendarDayBack => 'Reculer la date d\'un jour';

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
    return 'Jami\' at-Tirmidhi $n';
  }

  @override
  String get dayNewYear => 'Nouvel an hégirien';

  @override
  String get dayNewYearNote => 'Le premier jour de l\'année hégirienne.';

  @override
  String get dayTasua => 'Tassou\'a';

  @override
  String get dayTasuaNote =>
      'Le Prophète ﷺ avait l\'intention de jeûner le 9 l\'année suivante.';

  @override
  String get dayAshura => 'Achoura';

  @override
  String get dayAshuraNote =>
      'On espère que son jeûne efface les péchés de l\'année précédente.';

  @override
  String get dayRamadanNote => 'Le mois du jeûne.';

  @override
  String get dayLastTen => 'Les dix dernières nuits du ramadan';

  @override
  String get dayLastTenNote =>
      'On y recherche la Nuit du Destin. La première commence au soir du 20.';

  @override
  String get dayEidFitr => 'Aïd al-Fitr';

  @override
  String get dayEidNote => 'Il n\'est pas permis de jeûner le jour de l\'Aïd.';

  @override
  String get daySixShawwal => 'Six jours de Chawwal';

  @override
  String get daySixShawwalNote =>
      'Celui qui jeûne le ramadan puis le fait suivre de six jours de Chawwal est comme s\'il avait jeûné tout le temps. Ils n\'ont pas à être consécutifs.';

  @override
  String get dayDhulHijjah => 'Les dix premiers jours de Dhoul-Hijja';

  @override
  String get dayDhulHijjahNote =>
      'Les bonnes œuvres y sont meilleures que tout autre jour.';

  @override
  String get dayTarwiyah => 'Jour de Tarwiya';

  @override
  String get dayTarwiyahNote => 'Les pèlerins se rendent à Mina.';

  @override
  String get dayArafah => 'Jour d\'Arafat';

  @override
  String get dayArafahNote =>
      'On espère que son jeûne efface les péchés de l\'année précédente et de l\'année suivante. Le Prophète ﷺ ne l\'a pas jeûné lorsqu\'il se tenait à Arafat.';

  @override
  String get dayEidAdha => 'Aïd al-Adha';

  @override
  String get dayTashriq => 'Jours de Tachriq';

  @override
  String get dayTashriqNote =>
      'Jours où l\'on mange et boit. Seul le pèlerin qui n\'a pas trouvé de bête à sacrifier peut les jeûner.';

  @override
  String get fastWeekly => 'Lundis et jeudis';

  @override
  String get fastWeeklyNote =>
      'Le Prophète ﷺ s\'attachait à jeûner les lundis et jeudis.';

  @override
  String get fastWhite => 'Jours blancs';

  @override
  String get fastWhiteNote => 'Les 13, 14 et 15 du mois hégirien.';

  @override
  String get fastSpecial => 'Arafat, Achoura et Chawwal';

  @override
  String get fastSpecialNote =>
      'Avant Arafat, Tassou\'a et Achoura, et au soir de l\'Aïd al-Fitr pour les six jours.';

  @override
  String get fastReminders => 'Rappels de jeûne';

  @override
  String get fastRemindersHint =>
      'La veille au soir, pour formuler l\'intention et prévoir le suhur.';

  @override
  String get fastRemindersPhone =>
      'Les rappels arrivent dans l\'application Android.';

  @override
  String get fastReminderTime => 'Heure du rappel';

  @override
  String get khatmaDailyReminder => 'Rappel quotidien de la khatma';

  @override
  String get khatmaReminderHint =>
      'Vous rappelle l\'objectif du jour s\'il n\'est pas encore atteint.';

  @override
  String khatmaRemainingJuz(Object juz) {
    return '$juz juz';
  }

  @override
  String get shareAppBtn => 'Partager Rafik';

  @override
  String get shareAppSubtitle =>
      'Partagez avec vos proches ce compagnon gratuit, sans publicité et hors ligne.';

  @override
  String shareAppMessage(int count) {
    return 'Essayez Rafik : quotidien, omra et hajj (100 % gratuit et hors ligne) — Saint Coran, khatma, $count douas, heures de prière, adhan et guide du pèlerin :\nAndroid : https://play.google.com/store/apps/details?id=com.umrahduas.umrah_duas\nWeb : https://umrah-duas-companion.web.app';
  }

  @override
  String get shareAppCopied => 'Invitation et liens copiés ✓';

  @override
  String get sectionAfterPrayerAdhkar => 'Adhkar après la prière';

  @override
  String get afterPrayerPill => 'Après la prière';

  @override
  String get afterPrayerSwitched => 'Adhkar après la prière sélectionnés';

  @override
  String get guideNextStop => 'Étape suivante';

  @override
  String get guidePrevStop => 'Précédent';

  @override
  String get guideDoneNext => 'Fait · Étape suivante';

  @override
  String get navToday => 'Aujourd\'hui';

  @override
  String get navPilgrimage => 'Pèlerinage';

  @override
  String get navPrayer => 'Prière';

  @override
  String get umrahHajjTitle => 'Omra et hajj';

  @override
  String get prayerQiblaTitle => 'Prière et Qibla';

  @override
  String get hajjLabel => 'Hajj';

  @override
  String stepsDone(Object done, Object total) {
    return '$done sur $total faites';
  }

  @override
  String inHoursMinutes(Object h, Object m) {
    return 'dans $h h $m min';
  }

  @override
  String inMinutes(Object m) {
    return 'dans $m min';
  }

  @override
  String get forRightNow => 'Pour maintenant';

  @override
  String adhkarCount(Object n) {
    return '$n adhkar';
  }

  @override
  String get startAdhkar => 'Commencer';

  @override
  String get guidePromoTitle => 'L\'omra et le hajj, étape par étape';

  @override
  String get guidePromoBody => 'Chaque étape avec sa doua, hors ligne';

  @override
  String get yourNextStep => 'Votre prochaine étape';

  @override
  String get tasbihTitle => 'Tasbih';

  @override
  String tasbihToday(Object n) {
    return 'Aujourd\'hui : $n';
  }

  @override
  String get tasbihTap => 'Touchez n\'importe où ici pour compter';

  @override
  String get tasbihTarget => 'Série de';

  @override
  String get tasbihNoTarget => 'Sans limite';

  @override
  String tasbihRounds(Object n) {
    return 'Séries : $n';
  }

  @override
  String get tasbihResetQuestion =>
      'Remettre à zéro le compte du jour pour cette formule ?';

  @override
  String qiblaBearingShort(Object degrees, Object direction) {
    return '$degrees° $direction';
  }

  @override
  String get adjustTimes => 'Ajuster';

  @override
  String get adjustTimesHint =>
      'Suivez les horaires de votre mosquée en avançant ou en retardant une prière de quelques minutes. L\'adhan, les rappels et le widget suivent ces heures. Conservé pour la ville où vous êtes.';

  @override
  String get minutesEarlier => '1 minute plus tôt';

  @override
  String get minutesLater => '1 minute plus tard';

  @override
  String minutesSigned(Object n) {
    return '$n min';
  }

  @override
  String get adjustReset => 'Tout remettre à zéro';

  @override
  String get setLocation => 'Indiquez votre position';

  @override
  String get setLocationHint => 'Ce sont les heures de La Mecque.';

  @override
  String get sebhaCustomize => 'Style du chapelet';

  @override
  String get sebhaShape => 'Forme des perles';

  @override
  String get sebhaColor => 'Couleur';

  @override
  String get sebhaRound => 'Ronde';

  @override
  String get sebhaOval => 'Ovale';

  @override
  String get sebhaFaceted => 'Facettée';

  @override
  String get sebhaWood => 'Bois d\'olivier';

  @override
  String get sebhaAmber => 'Ambre';

  @override
  String get sebhaCarnelian => 'Cornaline';

  @override
  String get sebhaEmerald => 'Émeraude';

  @override
  String get sebhaOnyx => 'Onyx';

  @override
  String get sebhaPearl => 'Perle';

  @override
  String get findDoor => 'Porte la plus proche';

  @override
  String get placesToVisit => 'Lieux à visiter';

  @override
  String get cityMakkah => 'La Mecque';

  @override
  String get cityMadinah => 'Médine';

  @override
  String get haramName => 'Masjid al-Haram';

  @override
  String get nabawiName => 'Mosquée du Prophète';

  @override
  String gateNumber(Object number) {
    return 'Porte $number';
  }

  @override
  String get womenEntrance => 'Entrée des femmes';

  @override
  String get allDoors => 'Toutes les portes';

  @override
  String get otherDoorsNearby => 'Aussi près de vous';

  @override
  String get rawdahTitle => 'Ar-Rawdah';

  @override
  String get rawdahHint =>
      'L\'entrée exige un permis Nusuk. Hommes et femmes ont des horaires et des entrées séparés.';

  @override
  String get farFromMosque => 'Vous n\'êtes pas encore près de cette mosquée.';

  @override
  String get noDoorData =>
      'Les portes de cette mosquée ne sont pas encore dans l\'application.';

  @override
  String get weakGpsHint =>
      'Le GPS est faible ici. Vérifiez le numéro sur la porte.';

  @override
  String get doorsHint =>
      'Fonctionne sans internet. Votre position reste sur ce téléphone.';

  @override
  String get openInMaps => 'Ouvrir dans Maps';

  @override
  String get mapLinkCopied => 'Lien de la carte copié';

  @override
  String get placesHint =>
      'Vérifiez l\'accès et les horaires avant d\'y aller.';

  @override
  String get todayDoorDetail => 'Portes et Rawdah';

  @override
  String get todayPlacesDetail => 'La Mecque et Médine';

  @override
  String get mapDataCredit =>
      'Données cartographiques © contributeurs OpenStreetMap, Overture Maps Foundation';

  @override
  String get walkingDirections => 'Itinéraire à pied dans Maps';

  @override
  String get courtyardGate => 'Porte de l\'esplanade';

  @override
  String get lostCard => 'Je suis perdu';

  @override
  String get lostCardHint => 'Carte en arabe avec votre hôtel et vos contacts';

  @override
  String get lostCardMeaning =>
      'Elle dit : J\'ai perdu mon chemin. Aidez-moi, s\'il vous plaît.';

  @override
  String get lostCardEmpty =>
      'Ajoutez votre hôtel et un contact, pour que la personne qui vous aide sache où vous conduire et qui appeler.';

  @override
  String get lostCardFill => 'Remplir la carte';

  @override
  String get lostCardEdit => 'Modifier la carte';

  @override
  String get lostCardEditHint =>
      'Les personnes qui vous aideront liront ceci. Si possible, copiez en arabe le nom et l\'adresse de l\'hôtel depuis sa propre carte. N\'indiquez pas votre numéro de chambre.';

  @override
  String get lostCardHotel => 'Nom de l\'hôtel';

  @override
  String get lostCardAddress => 'Adresse de l\'hôtel ou repère le plus proche';

  @override
  String get lostCardHotelPhone => 'Téléphone de l\'hôtel';

  @override
  String get lostCardGroup => 'Nom du groupe ou de l\'agence';

  @override
  String get lostCardName => 'Votre nom';

  @override
  String get lostCardMapHint =>
      'Pour ajouter un bouton de carte, enregistrez votre hôtel dans Retour quand vous êtes devant son entrée.';

  @override
  String get lostCardShow => 'Afficher la carte';

  @override
  String get backupTitle => 'Fichier de sauvegarde';

  @override
  String get backupHint =>
      'Vous changez de téléphone ? Enregistrez vos contacts, hôtel, khatma, douas et réglages dans un fichier, puis restaurez-le sur le nouveau. Toute personne qui a ce fichier peut le lire : gardez-le pour vous.';

  @override
  String get backupSave => 'Sauvegarder';

  @override
  String get backupRestore => 'Restaurer';

  @override
  String get backupSaved => 'Sauvegarde enregistrée';

  @override
  String get backupSaveFailed =>
      'La sauvegarde n\'a pas été enregistrée. Choisissez un autre dossier et réessayez.';

  @override
  String backupRestoreQuestion(String date) {
    return 'Restaurer la sauvegarde du $date ? Elle remplace vos contacts, votre progression et vos réglages sur ce téléphone.';
  }

  @override
  String get backupRestored => 'Sauvegarde restaurée';

  @override
  String get backupNotValid =>
      'Ce fichier n\'est pas une sauvegarde Rafik, ou il est endommagé. Rien n\'a été modifié.';

  @override
  String get backupTooNew =>
      'Cette sauvegarde vient d\'une version plus récente de Rafik. Mettez l\'application à jour, puis restaurez-la.';

  @override
  String get backupRestoreFailed =>
      'La sauvegarde n\'a pas pu être restaurée. Vos données sont inchangées.';

  @override
  String get guidanceTitle => 'Règles et conseils';

  @override
  String get guidanceDraft => 'Brouillon, pas encore vérifié par un savant';

  @override
  String get guidanceDraftBody =>
      'Ne vous y fiez pas. L\'application publiée le masque tant qu\'un relecteur qualifié ne l\'a pas approuvé.';

  @override
  String get guidanceAvoid => 'À éviter';

  @override
  String get guidanceDiffer => 'Les savants divergent';

  @override
  String get guidanceMistake => 'Erreur';

  @override
  String get guidanceInstead => 'À faire plutôt';

  @override
  String get guidanceSources => 'Sources';

  @override
  String get guidanceAskScholar =>
      'Ce sont des conseils généraux. Pour votre cas, demandez à un savant ou au guide de votre groupe.';

  @override
  String get guidanceLinkCopied => 'Lien copié';

  @override
  String get hajjTypeQuestion => 'Quel hajj faites-vous ?';

  @override
  String get hajjTypeCompare => 'Comparer les trois formes';

  @override
  String get drawingReplay => 'Touchez le dessin pour revoir le parcours';

  @override
  String get sectionSleep => 'Sommeil';

  @override
  String get sectionTravel => 'Voyage';

  @override
  String get sectionFood => 'Repas';

  @override
  String get sectionFasting => 'Suhur et iftar';

  @override
  String get duaMomentSuhoor => 'Heure du suhur';

  @override
  String get duaMomentIftar => 'Rupture du jeûne';

  @override
  String get duaMomentSleep => 'Avant de dormir';

  @override
  String get duaDailyAdhkar => 'Adhkar quotidiens';

  @override
  String get duaTimes => 'Au fil de la journée';

  @override
  String get duaGroupWorship => 'Omra, Coran et Sunna';

  @override
  String get duaGroupPeople => 'Prier pour les autres';

  @override
  String duaCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n douas',
      one: '$n doua',
    );
    return '$_temp0';
  }

  @override
  String get duaContinue => 'Reprendre où vous vous êtes arrêté';

  @override
  String get duaAllSections => 'Toutes les douas';

  @override
  String get duaList => 'Liste';

  @override
  String get duaAbout => 'À propos de cette doua';

  @override
  String get duaAboutSource => 'Source';

  @override
  String get duaWasiyyaHint =>
      'Les douas que vos proches vous ont demandé de faire';

  @override
  String get duaRamadanLink => 'Douas du suhur et de l\'iftar';

  @override
  String get sourceAdapted => 'Adaptée';

  @override
  String get sourceWeak => 'chaîne faible';

  @override
  String get tafsir => 'Tafsir';

  @override
  String get tafsirRead => 'Lire l’explication de ce verset';

  @override
  String get tafsirChoose => 'Choisir un tafsir';

  @override
  String tafsirOtherLanguage(Object language) {
    return 'Il n’existe pas encore dans votre langue de tafsir que les applications puissent publier. Celui-ci est dans une autre langue : $language. Vous pouvez en choisir une autre.';
  }

  @override
  String tafsirSharedText(Object ayah) {
    return 'Ce tafsir n’a pas de texte propre à ce verset. Le texte affiché est celui de $ayah.';
  }

  @override
  String get tafsirMissing => 'Le tafsir n’a pas pu être ouvert.';

  @override
  String get wordMeanings => 'Sens des mots';

  @override
  String get previousAyah => 'Verset précédent';

  @override
  String get nextAyah => 'Verset suivant';

  @override
  String sourceVersion(Object site, Object version) {
    return '$site, version $version';
  }

  @override
  String get namesTitle => 'Les 99 Noms d’Allah';

  @override
  String get namesHint => 'Leur sens et leur place dans le Coran';

  @override
  String get namesListNote =>
      'Cette liste est celle du Jami’ d’at-Tirmidhi (3507). Selon les spécialistes du hadith, un rapporteur l’a réunie ; d’autres listes diffèrent donc.';

  @override
  String get hadithTitle => 'Bibliothèque de hadiths';

  @override
  String get hadithHint => 'Des hadiths par thème, avec leur explication';

  @override
  String get hadithSaved => 'Hadiths enregistrés';

  @override
  String get hadithSave => 'Enregistrer le hadith';

  @override
  String get hadithUnsave => 'Retirer des enregistrés';

  @override
  String get hadithExplanation => 'Explication';

  @override
  String get hadithLessons => 'Enseignements du hadith';

  @override
  String get hadithOtherLanguage =>
      'Ce hadith n’est pas encore traduit dans votre langue ; il est affiché en arabe.';

  @override
  String get hadithMissing => 'Impossible d’ouvrir les hadiths.';

  @override
  String get nameInAyah => 'Dans le Coran';

  @override
  String get nameSenseInAyah => 'Son sens dans le Coran';

  @override
  String get nameInHadith => 'Dans un hadith';

  @override
  String get nameOnlyInList =>
      'Nous n’avons pas trouvé de verset pour ce nom ; il vient de la liste.';

  @override
  String get openAyah => 'Ouvrir le verset';

  @override
  String get learnTitle => 'Lire et apprendre';

  @override
  String get searchApp => 'Rechercher dans toute l’application';

  @override
  String get searchAppHint => 'Verset, invocation, hadith, rite ou outil';

  @override
  String get searchInApp => 'Dans l’application';

  @override
  String get searchAyat => 'Versets';

  @override
  String get searchMeaning => 'Sens du Coran';

  @override
  String get searchGuide => 'Rites et conseils';

  @override
  String searchShowAll(Object n) {
    return 'Tout afficher ($n)';
  }

  @override
  String searchNothing(Object query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get searchNothingHint => 'Essayez un mot plus court ou un autre mot.';

  @override
  String get reciterSearch => 'Rechercher par nom';

  @override
  String get reciterAll => 'Tous';

  @override
  String get reciterMurattal => 'Mourattal';

  @override
  String get reciterMujawwad => 'Moujawwad';

  @override
  String get reciterTeaching => 'Enseignement';

  @override
  String get reciterYours => 'Votre récitateur';

  @override
  String get reciterFavourite => 'Ajouter aux favoris';

  @override
  String get reciterUnfavourite => 'Retirer des favoris';

  @override
  String get reciterNoFavourites =>
      'Pas encore de favori. Touchez l\'étoile à côté d\'un récitateur.';

  @override
  String get reciterNotFound => 'Aucun récitateur trouvé.';

  @override
  String get reciterNothingSaved => 'Rien n’est encore enregistré.';

  @override
  String reciterPlay(String name) {
    return 'Écouter $name';
  }
}
