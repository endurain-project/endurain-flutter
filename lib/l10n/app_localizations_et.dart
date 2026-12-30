// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Estonian (`et`).
class AppLocalizationsEt extends AppLocalizations {
  AppLocalizationsEt([String locale = 'et']) : super(locale);

  @override
  String get error => 'Viga';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Tühista';

  @override
  String get save => 'Salvesta';

  @override
  String get back => 'Tagasi';

  @override
  String get requiredField => 'See väli on kohustuslik';

  @override
  String get invalidUrl => 'Sisestage kehtiv URL';

  @override
  String get errorActivityUploadFailed => 'Tegevust ei õnnestunud üles laadida';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Tegevust ei õnnestunud üles laadida: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Failivormingut ei toetata';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Fail on rikutud või seda ei õnnestunud lugeda';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Failist ei leitud ühtegi tegevust';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Tegevuse importimisel läks midagi valesti. Proovige uuesti.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Tegevuste pakkuja ei ole praegu saadaval. Proovige hiljem uuesti.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Tegevuste üleslaadimine pole veel seadistatud';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Ajutist tegevusfaili ei õnnestunud kustutada';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Tegevuse üleslaadimisfaili ei õnnestunud ette valmistada';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Seda kohalikku tegevust ei leitud';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Kohalikku tegevust ei õnnestunud kustutada';

  @override
  String get errorLocalDataDeleteFailed =>
      'Välja logitud, kuid mõningaid kohalikke andmeid ei õnnestunud kustutada';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Lõpetage praegune salvestus või loobuge sellest enne kohalike andmete kustutamist';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Need andmed salvestas Endurain\'i uuem versioon. Nende avamiseks värskendage rakendust.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Seda kontot kustutatakse juba';

  @override
  String get errorAccountDeletionFailed =>
      'Kontot ei õnnestunud kustutada. Proovige uuesti';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Te olete selle serveri ainus administraator. Määrake enne konto kustutamist mõni teine kasutaja administraatoriks';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Teie konto andmeid ei õnnestunud laadida. Proovige uuesti';

  @override
  String get errorAccountDeletionStepUpFailed => 'Parool või kood on vale';

  @override
  String get errorActivityLocalGpxMissing =>
      'Kohalik tegevuse fail pole saadaval';

  @override
  String get errorActivityLocalLoadFailed =>
      'Kohalikke tegevusi ei õnnestunud laadida';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Seda tegevust ei õnnestunud salvestada';

  @override
  String get errorActivityLocalSaveFailed =>
      'Tegevust ei õnnestunud kohapeal salvestada';

  @override
  String get errorFetchProvidersFailed =>
      'Sisselogimispakkujaid ei õnnestunud laadida';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Sisselogimispakkujaid ei õnnestunud laadida: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Serveri sätteid ei õnnestunud laadida';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Serveri sätteid ei õnnestunud laadida: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Treeningut ei saanud tegevuse failiks teisendada';

  @override
  String get errorHealthImportFailed => 'Treeningut ei saanud importida';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Treeningut ei saanud importida: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Juurdepääs terviseandmetele keelati';

  @override
  String get errorHealthUnavailable =>
      'Terviseandmed pole selles seadmes saadaval';

  @override
  String get errorHealthReadFailed => 'Terviseandmeid ei õnnestunud lugeda';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Teie terviseandmeid ei õnnestunud laadida. Proovige uuesti.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Muudatust ei õnnestunud salvestada. Proovige uuesti.';

  @override
  String get errorHealthEntryChanged =>
      'Seda muudeti vahepeal mujal. Kontrollige üle ja salvestage uuesti.';

  @override
  String get errorHealthEntryExists =>
      'Teil on selle päeva kohta juba oma kirje. Selle muutmiseks salvestage uuesti.';

  @override
  String get errorHealthEntryInvalid =>
      'Server ei võtnud neid väärtusi vastu. Kontrollige need üle ja proovige uuesti.';

  @override
  String get errorHealthFastOverlaps =>
      'See paast kattub teisega või mõni teine paast on veel käimas.';

  @override
  String get errorHealthSaveFailed =>
      'Treeningut ei õnnestunud terviseandmetesse salvestada';

  @override
  String get errorLoginError => 'Sisselogimine ebaõnnestus';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Sisselogimine ebaõnnestus: $details';
  }

  @override
  String get errorLoginFailed => 'Sisselogimine ebaõnnestus';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Sisselogimine ebaõnnestus: $details';
  }

  @override
  String get errorMfaVerificationError => 'MFA-koodi ei õnnestunud kinnitada';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'MFA-koodi ei õnnestunud kinnitada: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA kinnitamine ebaõnnestus';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA kinnitamine ebaõnnestus: $details';
  }

  @override
  String get errorNoSessionIdReceived => 'Serverilt ei saadud seansi ID-d';

  @override
  String get errorMfaSessionMissing =>
      'Teie sisselogimissessioon läks kaotsi. Palun logige uuesti sisse.';

  @override
  String get errorSsoCallbackFailed =>
      'Ühekordset sisselogimist (SSO) ei õnnestunud lõpetada. Proovige uuesti.';

  @override
  String get errorNotAuthenticated => 'Te pole sisse logitud';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Sisselogimise kinnitajat ei leitud. Alustage sisselogimist uuesti.';

  @override
  String get errorServerUrlNotConfigured => 'Serveri URL pole seadistatud';

  @override
  String get errorInsecureTransportNotAllowed =>
      'See server nõuab turvalist (HTTPS) ühendust';

  @override
  String get errorSessionExpired =>
      'Teie seanss on aegunud. Logige uuesti sisse.';

  @override
  String get errorSsoTokenExchangeError =>
      'SSO-sisselogimist ei õnnestunud lõpule viia';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'SSO-sisselogimist ei õnnestunud lõpule viia: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Lubade vahetus ebaõnnestus';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Lubade vahetus ebaõnnestus: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Päring aegus. Kontrollige ühendust ja proovige uuesti.';

  @override
  String get errorNetworkUnavailable =>
      'Serveriga ei saanud ühendust. Kontrollige ühendust ja serveri aadressi';

  @override
  String get errorSecureConnectionFailed =>
      'Serveriga ei saanud turvalist ühendust luua. Kontrollige, et selle sertifikaat on kehtiv ja selles seadmes usaldusväärne ning et seadme kuupäev ja kellaaeg on õiged.';

  @override
  String get errorServerUpgradeInProgress =>
      'Serverit uuendatakse. Proovige hiljem uuesti.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'See server kasutab Endurain\'i vanemat versiooni. Rakendus vajab Endurain\'i versiooni $minimumVersion või uuemat.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Turvamälust ei saa kustutada. Seadme mälu ei pruugi olla saadaval.';

  @override
  String get errorSecureStorageReadFailed =>
      'Turvamälust ei saa lugeda. Seadme mälu ei pruugi olla saadaval.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Turvamällu ei saa kirjutada. Seadme mälu ei pruugi olla saadaval.';

  @override
  String get errorSettingSaveFailed => 'Seda sätet ei õnnestunud salvestada';

  @override
  String get errorUnexpectedResponseFormat =>
      'Server tagastas ootamatu vastuse';

  @override
  String get errorUnsupportedHttpMethod => 'Toetamata HTTP-meetod';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Toetamata HTTP-meetod: $details';
  }

  @override
  String get errorSignUpFailed => 'Kontot ei õnnestunud luua';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Kontot ei õnnestunud luua: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Kinnituskirja ei õnnestunud uuesti saata. Proovige hiljem uuesti.';

  @override
  String get errorSignUpUsernameTaken => 'See kasutajanimi on juba võetud';

  @override
  String get errorSignUpDisabled => 'See server ei võta uusi kontosid vastu';

  @override
  String get errorSignUpStepUnsupported =>
      'Server vastas registreerumisele sammuga, mida see rakenduse versioon ei toeta. Värskendage rakendust ja proovige uuesti.';

  @override
  String get errorLoginInvalidCredentials =>
      'Vale kasutajanimi või parool. Kui registreerusite hiljuti, võib teie konto alles oodata e-posti kinnitamist või administraatori heakskiitu.';

  @override
  String get loginTitle => 'Sisselogimine';

  @override
  String get login => 'Logi sisse';

  @override
  String get logout => 'Logi välja';

  @override
  String get logoutConfirmTitle => 'Logi välja';

  @override
  String get logoutConfirmMessage => 'Kas soovite kindlasti välja logida?';

  @override
  String get legacyDataTitle => 'Tegevused enne serveri uuendamist';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Selles seadmes on tegevusi, mis on salvestatud selle serveri kontole enne serveri uuendamist. Kas need on teie omad, $username? Kui on, laaditakse veel ootel olevad teie kontole üles.';
  }

  @override
  String get legacyDataMessage =>
      'Selles seadmes on tegevusi, mis on salvestatud selle serveri kontole enne serveri uuendamist. Kas need kuuluvad kontole, millega just sisse logisite? Kui jah, laaditakse veel ootel olevad sinna üles.';

  @override
  String get legacyDataConfirm => 'Need on minu omad';

  @override
  String get legacyDataDecline => 'Pole minu omad';

  @override
  String get errorActivityUploadLimit =>
      'Serveris on liiga palju teie üleslaadimisi pooleli. Rakendus proovib hiljem uuesti.';

  @override
  String get errorPasswordChangeFailed => 'Parooli ei saanud muuta';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Parooli ei saanud muuta: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Server küsis sisselogimise sammu, mida see rakenduse versioon ei toeta. Uuendage rakendust ja proovige uuesti.';

  @override
  String get errorSsoEmailMissing =>
      'Teie identiteedipakkuja ei jaganud e-posti aadressi, mis on konto loomiseks vajalik.';

  @override
  String get errorSsoEmailUnverified =>
      'Teie identiteedipakkuja pole teie e-posti aadressi kinnitanud. Kinnitage see seal ja proovige uuesti.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Ükski konto ei vasta sellele sisselogimisele ja see server ei loo kontosid automaatselt. Küsige oma administraatorilt.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Seda e-posti aadressi kasutab juba üks konto, kuid see pakkuja ei saa sellesse sisse logida. Logige sisse muul viisil või küsige oma administraatorilt.';

  @override
  String get errorSsoApprovalPending =>
      'Teie konto ootab administraatori kinnitust.';

  @override
  String get errorSsoAccountDisabled =>
      'See konto on keelatud. Võtke ühendust oma administraatoriga.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'See server ei luba sellest rakendusest ühekordset sisselogimist. Paluge administraatoril lisada com.endurain.endurain:/auth/sso/callback loendisse ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Teie administraator nõuab kaheastmelist kinnitust. Seadistage see Enduraini veebirakenduses ja proovige uuesti.';

  @override
  String get errorActivityFileTooLarge =>
      'Tegevuse fail on sellele serverile liiga suur';

  @override
  String get errorActivityUnsupportedFileType =>
      'See server ei võta seda tüüpi tegevuse faili vastu';

  @override
  String get errorTooManyRequests =>
      'Liiga palju katseid. Oodake hetk ja proovige uuesti.';

  @override
  String get passwordChangeTitle => 'Valige uus parool';

  @override
  String get passwordChangeMessage =>
      'Administraator määras teie parooli. Sisselogimise lõpetamiseks valige uus.';

  @override
  String get newPassword => 'Uus parool';

  @override
  String get confirmNewPassword => 'Kinnitage uus parool';

  @override
  String get passwordsDoNotMatch => 'Paroolid ei ühti';

  @override
  String get changePassword => 'Muuda parooli';

  @override
  String get logoutServerFailedWarning =>
      'Serverist väljalogimine ebaõnnestus, kuid väljalogimine tehti kohapeal';

  @override
  String get logoutAndDeleteLocalData =>
      'Logi välja ja kustuta kohalikud andmed';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Selles seadmes salvestatud tegevused, marsruudid, terviseandmete impordid ja kella seansid kustutatakse, sealhulgas veel üles laadimata tegevused. Seda ei saa tagasi võtta.';

  @override
  String get deleteAccount => 'Kustuta konto';

  @override
  String get deleteAccountWarning =>
      'See kustutab jäädavalt teie Enduraini konto ja kõik, mida server selle kohta hoiab: tegevused, terviseandmed, varustus ja seaded. Kustutatakse ka sellesse seadmesse salvestatud tegevused ja terviseimpordid.';

  @override
  String get deleteAccountInWebApp =>
      'Teie konto logib sisse identiteediteenuse pakkuja kaudu, seega kinnitatakse kustutamine uue sisselogimisega Enduraini veebirakenduses. Avage veebirakendus ja kustutage konto selle turvaseadetes. Seejärel kasutage siin valikut „Logi välja ja kustuta kohalikud andmed“, et eemaldada see, mida see seade hoiab.';

  @override
  String get deleteAccountOpenWebApp => 'Ava veebirakendus';

  @override
  String get deleteAccountConfirmTitle => 'Kas kustutada teie konto?';

  @override
  String get deleteAccountConfirmMessage =>
      'Teie konto ja kõik selle andmed kustutatakse jäädavalt. Seda ei saa tagasi võtta.';

  @override
  String get deleteAccountDone => 'Teie konto kustutati.';

  @override
  String get ssoBrowserLaunchFailed =>
      'SSO-sisselogimist ei õnnestunud süsteemibrauseris avada';

  @override
  String ssoSignInWith(String provider) {
    return 'Logi sisse teenusega $provider';
  }

  @override
  String get ssoOrDivider => 'VÕI';

  @override
  String get next => 'Edasi';

  @override
  String get username => 'Kasutajanimi';

  @override
  String get usernameHint => 'Sisestage oma kasutajanimi';

  @override
  String get password => 'Parool';

  @override
  String get passwordHint => 'Sisestage oma parool';

  @override
  String get showPassword => 'Näita parooli';

  @override
  String get mfaTitle => 'Kaheastmeline autentimine';

  @override
  String get mfaCode => 'MFA-kood';

  @override
  String get mfaCodeHint => 'Sisestage 6-kohaline kood';

  @override
  String get mfaCodeRequired => 'Sisestage MFA-kood';

  @override
  String get mfaBackupCode => 'Varukood';

  @override
  String get mfaBackupCodeHint =>
      'Sisestage üks oma 8-märgilistest varukoodidest';

  @override
  String get mfaUseBackupCode => 'Kasuta varukoodi';

  @override
  String get mfaUseAuthenticatorCode => 'Kasuta autentimisrakenduse koodi';

  @override
  String get verify => 'Kinnita';

  @override
  String get signUpLink => 'Pole kontot? Registreeru';

  @override
  String get signUpCreateAccount => 'Loo konto';

  @override
  String get signUpName => 'Nimi';

  @override
  String get signUpEmail => 'E-post';

  @override
  String get signUpConfirmPassword => 'Kinnitage parool';

  @override
  String get signUpPasswordFromEmail =>
      'Valite parooli lingi kaudu, mille saadame teile e-postiga.';

  @override
  String get signUpInvalidUsername =>
      'Kasutage ainult tähti a–z ilma täppide ja märkideta, numbreid, punkte, sidekriipse ja alakriipse';

  @override
  String get signUpInvalidEmail => 'Sisestage kehtiv e-posti aadress';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Kasutage vähemalt $min märki';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Kontrollige oma e-posti. Avage link, mille saatsime aadressile $email, et aadress kinnitada ja parool valida.';
  }

  @override
  String get signUpAwaitApproval =>
      'Teie konto on loodud. Administraator peab selle kinnitama, enne kui saate sisse logida.';

  @override
  String get signUpReady => 'Teie konto on loodud. Nüüd saate sisse logida.';

  @override
  String get signUpBackToLogin => 'Tagasi sisselogimisse';

  @override
  String get signUpResendVerification => 'Saada kinnituskiri uuesti';

  @override
  String get signUpResendSent =>
      'Kui see aadress ootab kinnitamist, on uus e-kiri teel.';

  @override
  String get activityDiscard => 'Loobu';

  @override
  String get activityDiscardConfirmMessage =>
      'See kustutab selle tegevuse salvestatud punktid.';

  @override
  String get activityDiscardConfirmTitle => 'Loobuda tegevusest?';

  @override
  String get activityLocationPermissionDenied =>
      'Tegevuse salvestamiseks on vaja asukohaluba.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Asukohaluba on blokeeritud. Avage sätted, et lubada juurdepääs asukohale.';

  @override
  String get activityLocationPrecisionRequired =>
      'Salvestamiseks on vaja täpset asukohta. Avage sätted, et lubada täpne asukoht.';

  @override
  String get activityLocationServiceDisabled => 'Asukohateenused on keelatud.';

  @override
  String get activityLocationStreamFailed =>
      'Asukohavärskendused peatusid ootamatult.';

  @override
  String get activityGpxGenerationFailed =>
      'Tegevuse GPX-faili ei õnnestunud luua.';

  @override
  String get activityLocalSaveFailed =>
      'Seda tegevust ei õnnestunud sellesse seadmesse salvestada.';

  @override
  String get activityOpenSettings => 'Ava sätted';

  @override
  String get activityPause => 'Peata';

  @override
  String get activityRecordingEmpty => 'Ühtegi GPS-punkti ei salvestatud.';

  @override
  String get activityRecordingFailed => 'Salvestamine ebaõnnestus.';

  @override
  String get activityResume => 'Jätka';

  @override
  String get activityRetryUpload => 'Proovi üleslaadimist uuesti';

  @override
  String get activityDone => 'Valmis';

  @override
  String get activityViewHistory => 'Vaata ajalugu';

  @override
  String get activityDeleteLocal => 'Kustuta kohalik koopia';

  @override
  String get activityExportFile => 'Jaga tegevuse faili';

  @override
  String get activityExportFileSubject => 'Enduraini tegevus';

  @override
  String get activityDeleteLocalConfirmTitle => 'Kustutada kohalik tegevus?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'See eemaldab kohaliku tegevuse kirje ja tegevuse faili sellest seadmest.';

  @override
  String get activityStart => 'Alusta';

  @override
  String get activityTrackingNotificationTitle => 'Tegevuse salvestamine';

  @override
  String get activityTrackingNotificationText =>
      'Endurain jälgib teie asukohta, et seda tegevust salvestada.';

  @override
  String get activityStatDistance => 'Vahemaa';

  @override
  String get activityStatDuration => 'Aeg';

  @override
  String get activityStatElapsedTime => 'Kulunud aeg';

  @override
  String get activityStatSpeed => 'Kiirus';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Maks. kiirus';

  @override
  String get activityStatElevationGain => 'Tõus';

  @override
  String get activityStatHeartRate => 'Pulss';

  @override
  String get activityStatAvgHeartRate => 'Keskm. pulss';

  @override
  String get activityStatPower => 'Võimsus';

  @override
  String get activityStatAvgPower => 'Keskm. võimsus';

  @override
  String get activityStatCadence => 'Kadents';

  @override
  String get activityStatAvgCadence => 'Keskm. kadents';

  @override
  String get activityStop => 'Lõpeta';

  @override
  String get activityStopAndSave => 'Lõpeta ja salvesta';

  @override
  String get activityStopConfirmMessage =>
      'Valige, kas soovite selle salvestuse säilitada või sellest loobuda.';

  @override
  String get activityStopConfirmTitle => 'Kas lõpetada tegevus?';

  @override
  String get activityStopping => 'Lõpetamine';

  @override
  String get activityTypeHike => 'Matk';

  @override
  String get activityTypeLabel => 'Tegevuse tüüp';

  @override
  String get activityTypeOther => 'Muu';

  @override
  String get activityTypeRide => 'Rattasõit';

  @override
  String get activityTypeRun => 'Jooks';

  @override
  String get activityTypeWalk => 'Kõnd';

  @override
  String get activityTypeTrailRun => 'Rajajooks';

  @override
  String get activityTypeTrackRun => 'Staadionijooks';

  @override
  String get activityTypeGravelRide => 'Gravel-rattasõit';

  @override
  String get activityTypeMtbRide => 'Maastikurattasõit';

  @override
  String get activityTypeCommutingRide => 'Pendeldamine rattaga';

  @override
  String get activityTypeEbikeRide => 'Elektrijalgratas';

  @override
  String get activityTypeEbikeMountainRide => 'Elektriline maastikuratas';

  @override
  String get activityTypeSnowShoeing => 'Lumekingadega matk';

  @override
  String get activityTypeSailing => 'Purjetamine';

  @override
  String get activityTypeRowing => 'Sõudmine';

  @override
  String get activityTypeKayaking => 'Süstasõit';

  @override
  String get activityTypeStandUpPaddling => 'SUP-laud';

  @override
  String get activityTypeSurf => 'Surfamine';

  @override
  String get activityTypeWindsurf => 'Purjelauasõit';

  @override
  String get activityTypeOpenWaterSwimming => 'Avaveeujumine';

  @override
  String get activityTypeAlpineSki => 'Mäesuusatamine';

  @override
  String get activityTypeNordicSki => 'Murdmaasuusatamine';

  @override
  String get activityTypeSnowboard => 'Lumelauasõit';

  @override
  String get activityTypeIceSkate => 'Uisutamine';

  @override
  String get activityTypeInlineSkating => 'Rulluisutamine';

  @override
  String get activityTypeGroupRunning => 'Jooks';

  @override
  String get activityTypeGroupCycling => 'Rattasõit';

  @override
  String get activityTypeGroupWalking => 'Kõnd ja matkamine';

  @override
  String get activityTypeGroupWater => 'Veespordid';

  @override
  String get activityTypeGroupWinter => 'Talispordid';

  @override
  String get activityTypeMore => 'Rohkem tegevusi';

  @override
  String get activityUploadFailed => 'Üleslaadimine ebaõnnestus';

  @override
  String get activityUploadCleanupFailed =>
      'Üles laaditud, kuid puhastamine ebaõnnestus';

  @override
  String get activityUploadReady => 'Üleslaadimiseks valmis';

  @override
  String get activityUploadAwaitingSignIn =>
      'Salvestatud sellesse seadmesse. See laaditakse üles pärast sisselogimist.';

  @override
  String get activityUploaded => 'Üles laaditud';

  @override
  String get activityUploading => 'Üleslaadimine';

  @override
  String get activityUploadStatusPending => 'Ootel';

  @override
  String get activityUploadStatusUploaded => 'Üles laaditud';

  @override
  String get activityUploadStatusFailed => 'Ebaõnnestus';

  @override
  String get activityHistoryTitle => 'Tegevuste ajalugu';

  @override
  String get activityHistorySettingsSubtitle =>
      'Sellesse seadmesse salvestatud lõpetatud tegevused';

  @override
  String get activityRetainUploadedFiles =>
      'Säilita üleslaaditud tegevuse failid';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Salvestab lõpetatud tegevuse failid pärast üleslaadimist rakenduse privaatsesse mällu.';

  @override
  String get activityAutoPauseTitle => 'Automaatne paus';

  @override
  String get activityAutoPauseSubtitle =>
      'Peatab automaatselt, kui lõpetate liikumise';

  @override
  String get activityAutoPauseToggleLabel => 'Automaatne peatamine';

  @override
  String get activityAutoPauseToggleDescription =>
      'Salvestus peatub automaatselt, kui lõpetate liikumise, ja jätkub, kui hakkate uuesti liikuma.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Valige, kui kaua ilma liikumiseta enne peatamist oodata.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Wear OS-i rakendus kasutab samuti seda sätet. See peatub kohe, kui seisma jääte, ilma viivituseta. Automaatne paus töötab ainult tegevustega, mida kell toetab. Kellas juba käiv treening säilitab sätte, millega see algas.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Apple Watchi rakendus kasutab samuti neid sätteid. Kellas juba käiv treening säilitab sätte, millega see algas.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds sekundit';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Pulss Apple Healthist';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Salvestab pulsi seadmetest nagu AirPods Pro 3. Salvestamise alustamine lõpetab siis teises rakenduses käiva treeningu. Ei kasutata, kui Bluetooth-pulsiandur on ühendatud.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Kas kasutada Apple Healthi pulssi?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Nii salvestatakse pulss seadmetest nagu AirPods Pro 3. iOS lubab seda ainult siis, kui Endurainis käib treening, ja see lõpetab teises rakenduses käiva treeningu. Saate seda hiljem muuta: Sätted > Andurid.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Kasuta pulssi';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Ära kasuta';

  @override
  String get activityAutoPausedIndicator => 'Automaatselt peatatud';

  @override
  String get activityPausedIndicator => 'Peatatud';

  @override
  String get activityLiveActivityStale =>
      'Avage Endurain, et salvestamist jätkata';

  @override
  String get startCountdownSettingsTitle => 'Alguse loendus';

  @override
  String get startCountdownSettingsSubtitle =>
      'Loenda enne salvestamise algust';

  @override
  String get startCountdownToggleLabel => 'Loenda enne alustamist';

  @override
  String get startCountdownToggleDescription =>
      'Annab aega telefon ära panna enne, kui salvestamine algab.';

  @override
  String get startCountdownDurationHelperText =>
      'Valige, kui kaua loendus kestab.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds sekundit';
  }

  @override
  String get startCountdownVoiceLabel => 'Loe loendus ette';

  @override
  String get startCountdownVoiceDescription =>
      'Loeb viimased sekundid ette ja teatab, kui salvestamine on alanud.';

  @override
  String get activityStartCountdownTitle => 'Salvestamise alguseni';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Sekundeid jäänud: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Alusta kohe';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Salvestamine alustatud';

  @override
  String get audioAnnouncementsAutoPaused => 'Salvestamine peatatud';

  @override
  String get audioAnnouncementsAutoResumed => 'Salvestamine jätkatud';

  @override
  String get activityHistoryEmpty =>
      'Sellesse seadmesse pole salvestatud ühtegi lõpetatud tegevust.';

  @override
  String get activityHistoryLoadFailed =>
      'Kohalikke tegevusi ei õnnestunud laadida.';

  @override
  String get activityHistoryRefresh => 'Värskenda';

  @override
  String get activityHistoryLocalActivities => 'Kohalikud tegevused';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Kestus: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Vahemaa: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Üleslaadimine: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Laadi rohkem';

  @override
  String get activityHistoryDetailsTitle => 'Tegevuse üksikasjad';

  @override
  String get activityHistoryDetailsMissing =>
      'See kohalik tegevus pole enam saadaval.';

  @override
  String get activityHistorySummary => 'Kokkuvõte';

  @override
  String get activityHistoryActions => 'Toimingud';

  @override
  String get activityHistoryType => 'Tüüp';

  @override
  String get activityHistoryStartedAt => 'Alustatud';

  @override
  String get activityHistoryEndedAt => 'Lõpetatud';

  @override
  String get activityHistoryDurationLabel => 'Kestus';

  @override
  String get activityHistoryDistanceLabel => 'Vahemaa';

  @override
  String get activityHistoryAverageSpeed => 'Keskmine kiirus';

  @override
  String get activityHistoryPointCount => 'GPS-punktid';

  @override
  String get activityHistoryUploadStatusLabel => 'Üleslaadimine';

  @override
  String get activityHistoryFileStatus => 'Tegevuse fail';

  @override
  String get activityRouteMapSemanticsLabel => 'Tegevuse teekonna kaart';

  @override
  String get activityHistoryFileAvailable => 'Salvestatud sellesse seadmesse';

  @override
  String get activityHistoryFileMissing => 'Selles seadmes pole saadaval';

  @override
  String get recordTab => 'Salvesta';

  @override
  String get myLocation => 'Minu asukoht';

  @override
  String get mapSemanticsLabel =>
      'Kaart teie asukoha ja salvestatud teekonnaga';

  @override
  String get settingsTab => 'Sätted';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® on João Vitória Silva registreeritud kaubamärk.';

  @override
  String get settingsScreen => 'Sätted';

  @override
  String get settingsSectionAccount => 'Konto';

  @override
  String get settingsSectionGeneral => 'Üldine';

  @override
  String get settingsSectionRecording => 'Salvestamine';

  @override
  String get settingsSectionDevices => 'Seadmed ja integratsioonid';

  @override
  String get settingsSectionData => 'Andmed';

  @override
  String get settingsSectionPrivacySupport => 'Privaatsus ja tugi';

  @override
  String get deviceAccessTitle => 'Seadme juurdepääs';

  @override
  String get deviceAccessSubtitle =>
      'Hallake juurdepääsu asukoha- ja terviseandmetele';

  @override
  String get deviceAccessLocationSection => 'Asukoht';

  @override
  String get deviceAccessHealthSection => 'Terviseandmed';

  @override
  String get deviceAccessLocationTitle => 'Juurdepääs asukohale';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Juurdepääs Bluetoothile';

  @override
  String get deviceAccessBluetoothAllowed => 'Lubatud';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth on välja lülitatud';

  @override
  String get deviceAccessBluetoothBlocked => 'Süsteemi seadetes blokeeritud';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Pole lubatud';

  @override
  String get deviceAccessBluetoothUnavailable => 'Pole selles seadmes saadaval';

  @override
  String get deviceAccessChecking => 'Juurdepääsu kontrollimine…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Asukohateenused on välja lülitatud';

  @override
  String get deviceAccessLocationAlways => 'Lubatud kogu aeg';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Rakenduse kasutamise ajal lubatud';

  @override
  String get deviceAccessLocationApproximate =>
      'Lubatud, ainult ligikaudne asukoht';

  @override
  String get deviceAccessLocationBlocked => 'Süsteemi seadetes blokeeritud';

  @override
  String get deviceAccessLocationNotAllowed => 'Pole lubatud';

  @override
  String get deviceAccessHealthUnavailable => 'Pole selles seadmes saadaval';

  @override
  String get deviceAccessHealthRequired => 'Nõutav on Health Connect';

  @override
  String get deviceAccessHealthSetUp =>
      'Juurdepääs terviseandmetele seadistatud';

  @override
  String get deviceAccessHealthNeedsAttention => 'Juurdepääs vajab tähelepanu';

  @override
  String get deviceAccessHealthNotAllowed => 'Pole lubatud';

  @override
  String get language => 'Keel';

  @override
  String get languageSystemDefault => 'Süsteemi vaikeväärtus';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Logi sisse';

  @override
  String get signInConnectServerSubtitle =>
      'Salvestage nüüd võrguühenduseta ja sünkroonige tegevused hiljem';

  @override
  String get serverSettingsTitle => 'Serveri sätted';

  @override
  String connectedToServer(String server) {
    return 'Ühendatud serveriga $server';
  }

  @override
  String get loggedIn => 'Sisse logitud';

  @override
  String get serverNotSecure => 'Pole turvaline (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Teie Endurain\'i server tuleb uuendada versioonile $minimumVersion või uuemale. Seni jäävad tegevused sellesse telefoni ja laaditakse üles pärast uuendamist.';
  }

  @override
  String get serverSignInHintBanner =>
      'Tegevused salvestatakse sellesse telefoni. Logige oma Endurain\'i serverisse sisse, et need üles laadida.';

  @override
  String get serverSignInHintDismiss => 'Peida';

  @override
  String get notConfigured => 'Pole seadistatud';

  @override
  String get notLoggedIn => 'Pole sisse logitud';

  @override
  String get serverUrl => 'Serveri URL';

  @override
  String get serverProtocol => 'Protokoll';

  @override
  String get serverUrlHint => 'naide.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Sisselogimine serverisse $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Ebaturvaline ühendus';

  @override
  String get warnHttpServerUrlMessage =>
      'See serveri URL kasutab tavalist HTTP-d. Teie sisselogimisandmed ja andmed edastatakse ilma krüptimiseta. Jätkake ainult siis, kui mõistate ja aktsepteerite riski.';

  @override
  String get warnHttpServerUrlConfirm => 'Jätka sellegipoolest';

  @override
  String get tileServerUrl => 'Kaardipaanide serveri URL';

  @override
  String get mapTilesSettingsTitle => 'Kaardipaanid';

  @override
  String get mapTilesSettingsSubtitle =>
      'Paaniserver, millega kaarte joonistatakse';

  @override
  String get mapTilesSettingsNote =>
      'Kehtib, kuni olete selle serveriga ühendatud. Uuesti sisselogimisel asendatakse see teie serveri paaniseadega, kui serveril see on.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Kaardipaanide seadet ei õnnestunud laadida.';

  @override
  String get tryAgain => 'Proovi uuesti';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Erinev paaniserveri host';

  @override
  String get tileServerHostWarningMessage =>
      'Paaniserveri host erineb teie Enduraini serveri hostist. Paanid laaditakse kolmanda osapoole serverist. Kas soovite jätkata?';

  @override
  String get savedSuccessfully => 'Sätted edukalt salvestatud';

  @override
  String get diagnostics => 'Diagnostika';

  @override
  String get diagnosticsSubtitle => 'Kohalik krahhikontekst';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Privaatsuspoliitika';

  @override
  String get privacyPolicySubtitle => 'Kuidas Endurain teie andmeid käsitleb';

  @override
  String get openLinkFailed => 'Lingi avamine ebaõnnestus';

  @override
  String get diagnosticsTitle => 'Diagnostika';

  @override
  String get diagnosticsCollection => 'Kogumine';

  @override
  String get diagnosticsEnable => 'Kogu diagnostikat';

  @override
  String get diagnosticsEnableSubtitle =>
      'Salvesta rakenduse hiljutised sündmused ja vead sellesse seadmesse';

  @override
  String get diagnosticsDisabled =>
      'Diagnostika kogumine on välja lülitatud. Lülitage see sisse, et hakata salvestama rakenduse sündmusi ja vigu sellesse seadmesse.';

  @override
  String get diagnosticsEmpty => 'Diagnostikaandmeid pole veel jäädvustatud.';

  @override
  String get diagnosticsCopy => 'Kopeeri';

  @override
  String get diagnosticsCopied => 'Diagnostika kopeeritud';

  @override
  String get diagnosticsClear => 'Tühjenda';

  @override
  String get diagnosticsCleared => 'Diagnostika tühjendatud';

  @override
  String get diagnosticsSummary => 'Kokkuvõte';

  @override
  String get diagnosticsLastUpdated => 'Viimati uuendatud';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Sündmused: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Vead: $count';
  }

  @override
  String get diagnosticsEvents => 'Sündmused';

  @override
  String get diagnosticsNoEvents => 'Sündmusi pole jäädvustatud';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Sündmus: $event';
  }

  @override
  String get diagnosticsErrors => 'Vead';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Viga: $type';
  }

  @override
  String get diagnosticsActions => 'Toimingud';

  @override
  String get diagnosticsRawReport => 'Töötlemata aruanne';

  @override
  String get healthSyncSettingsTitle => 'Tervise sünkroonimine';

  @override
  String get healthSyncSettingsSubtitle =>
      'Treeningute importimine teie terviseplatvormilt';

  @override
  String get healthSyncScreenTitle => 'Tervise sünkroonimine';

  @override
  String get healthAccessScreenTitle => 'Juurdepääs terviseandmetele';

  @override
  String get healthAccessSettingsSubtitle =>
      'Salvesta treeningud ja impordi treeninguid';

  @override
  String get healthAccessSaveSection => 'Salvestamine';

  @override
  String get healthAccessImportSection => 'Importimine';

  @override
  String get healthAccessImportSignedOut =>
      'Treeningute importimiseks logige sisse Endurain\'i serverisse.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS ei ütle rakendustele, kas need tohivad Health\'i andmeid lugeda. Kui importimisel puuduvad treeningud, kontrollige rakenduses Health Endurain\'i lugemisõigust.';

  @override
  String get healthAccessHowToChange => 'Kuidas juurdepääsu muuta';

  @override
  String get healthAccessHowToChangeIos =>
      'Avage rakendus Health, puudutage oma profiilipilti, seejärel valikut Rakendused ja teenused ning valige Endurain. Lülitage sisse, mida Endurain tohib jagada teie treeningute salvestamiseks ja mida lugeda teie treeningute importimiseks.';

  @override
  String get healthAccessAllow => 'Luba juurdepääs';

  @override
  String get healthAccessWorkouts => 'Treeningud';

  @override
  String get healthAccessWorkoutRoutes => 'Treeningmarsruudid';

  @override
  String get healthAccessHeartRate => 'Pulss';

  @override
  String get healthAccessDistance => 'Vahemaa';

  @override
  String get healthAccessEnergy => 'Kulutatud energia';

  @override
  String get healthAccessAllowed => 'Lubatud';

  @override
  String get healthAccessNeedsAttention => 'Vajab tähelepanu';

  @override
  String get healthAccessManagedBySystem => 'Hallatakse süsteemiseadetes';

  @override
  String get healthAccessBlockedTitle =>
      'Luba juurdepääs rakenduses Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect lõpetab küsimise, kui juurdepääsust on kaks korda keeldutud. Avage Health Connect ja lubage Endurain\'il salvestada ning lugeda treeninguid, marsruute, vahemaad ja pulssi.';

  @override
  String get healthAccessOpenHealthConnect => 'Ava Health Connect';

  @override
  String get healthSyncAuthorize => 'Alusta importimist';

  @override
  String get healthSyncInstallProvider => 'Installi Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Treeningute sünkroonimiseks on vaja Health Connecti. Jätkamiseks installige see.';

  @override
  String get healthSyncUnsupported =>
      'Tervise sünkroonimine pole selles seadmes saadaval.';

  @override
  String get healthSyncSelectAll => 'Vali kõik';

  @override
  String get healthSyncClearSelection => 'Tühjenda valik';

  @override
  String healthSyncImportSelected(int count) {
    return 'Impordi valitud ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imporditud $count treeningut.',
      one: 'Imporditud $count treening.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'GPS-i marsruuti pole';

  @override
  String get healthSyncRouteWithheldLabel => 'Vaja on juurdepääsu marsruudile';

  @override
  String get healthSyncEmptyState =>
      'Valitud ajavahemikus ei leitud ühtegi treeningut.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Kui mõni treening on puudu, kontrollige rakenduses Health, kas Endurainil on lubatud treeninguid lugeda. iOS ei anna Endurainile teada, kui see juurdepääs on välja lülitatud.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Mõnda treeningut ei saa importida enne, kui on antud juurdepääs treeningmarsruutidele. Avage Health Connect → Load ja lubage Endurainile treeningmarsruudid.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Õues tehtud treeningud ilma GPS-marsruudita laaditakse üles ilma kaardita. Kui rakendus Health näitab mõne treeningu marsruuti, avage rakenduses Health oma profiil, seejärel Rakendused ja teenused, valige Endurain ja lülitage sisse treeningmarsruudid.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Mõned vanemad treeningud võivad puududa. Kui te ei luba valikut „Juurdepääs varasematele andmetele“, jagab Health Connect ainult treeninguid alates 30 päevast enne seda, kui andsite Endurainile esimest korda juurdepääsu.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Vanemaid treeninguid ei kuvata, sest Endurain tohib lugeda ainult teie hiljutist Health-i ajalugu. Nende importimiseks avage rakendus Health, puudutage oma profiilipilti, seejärel valikut Rakendused ja teenused, valige Endurain ja lubage tal lugeda kogu teie ajalugu.';

  @override
  String get healthSyncReviewAccess => 'Vaata juurdepääs üle';

  @override
  String get healthSyncAutoSyncTitle => 'Impordi automaatselt';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Uued treeningud rakenduse avamisel ja, kui see on lubatud, taustal.';

  @override
  String get healthSyncStopImporting => 'Lõpeta importimine';

  @override
  String get healthSyncStopImportingTitle =>
      'Kas lõpetada treeningute importimine?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automaatne importimine lülitatakse välja ja see telefon unustab, milliseid treeninguid see selle serveri jaoks importis. Imporditud tegevused jäävad teie ajalukku ja Endurain säilitab juurdepääsu terviseandmetele.';

  @override
  String get healthSyncBadgeNonImportable => 'Pole imporditav';

  @override
  String get healthSaveToggleLabel => 'Salvesta treeningud';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Iga selles iPhone\'is salvestatud treening lisatakse Apple Healthi koos marsruudi, distantsi ja pulsiga. Apple Watch salvestab oma treeningud ise.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Iga selles telefonis või Wear OS-i kellas salvestatud treening lisatakse Health Connecti koos marsruudi, distantsi ja pulsiga.';

  @override
  String get healthSaveAccessMissing =>
      'Endurainil pole luba treeninguid salvestada.';

  @override
  String get healthSyncViewAvailable => 'Saadaval';

  @override
  String get healthSyncViewImported => 'Imporditud';

  @override
  String get healthSyncDateRange => 'Treeningute ajavahemik';

  @override
  String get healthSyncRange30Days => 'Viimased 30 päeva';

  @override
  String get healthSyncRange3Months => 'Viimased 3 kuud';

  @override
  String get healthSyncRange6Months => 'Viimased 6 kuud';

  @override
  String get healthSyncRangeYear => 'Viimane aasta';

  @override
  String get healthSyncRangeAll => 'Kogu ajalugu';

  @override
  String get healthSyncRangeCustom => 'Kohandatud ajavahemik';

  @override
  String get healthSyncImportedEmpty =>
      'Selle ühenduse jaoks pole imporditud treeninguid.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Imporditud: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Taasta';

  @override
  String get healthTab => 'Tervis';

  @override
  String get healthGroupRecovery => 'Taastumine';

  @override
  String get healthGroupBody => 'Keha';

  @override
  String get healthGroupHabits => 'Igapäevased harjumused';

  @override
  String get healthMetricSleep => 'Uni';

  @override
  String get healthMetricRestingHeartRate => 'Puhkeoleku pulss';

  @override
  String get healthMetricOvernightHrv => 'Öine HRV';

  @override
  String get healthMetricSkinTemperature => 'Nahatemperatuur';

  @override
  String get healthMetricWeight => 'Kaal';

  @override
  String get healthMetricSteps => 'Sammud';

  @override
  String get healthMetricWater => 'Vesi';

  @override
  String get healthMetricFasting => 'Paastumine';

  @override
  String get healthMetricBowelMovements => 'Soolekäigud';

  @override
  String get healthFromBaseline => 'Võrreldes teie tavapärasega';

  @override
  String get healthNoDataToday => 'Täna andmed puuduvad';

  @override
  String get healthNoDataYet => 'Andmeid veel pole';

  @override
  String healthTarget(String value) {
    return 'Eesmärk: $value';
  }

  @override
  String get healthNoTarget => 'Eesmärk puudub';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent eesmärgist $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Täna';

  @override
  String get healthYesterday => 'Eile';

  @override
  String healthCountToday(String count) {
    return 'Täna: $count';
  }

  @override
  String get healthLastFast => 'Viimane paast';

  @override
  String get healthNotFasting => 'Ei paastu';

  @override
  String get healthRangeWeek => '7 p';

  @override
  String get healthRangeMonth => '30 p';

  @override
  String get healthRangeQuarter => '90 p';

  @override
  String get healthRangeYear => 'Aasta';

  @override
  String get healthRangeAll => 'Kõik';

  @override
  String healthAveragePerDay(String period) {
    return 'Keskmine päevas, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Keskmine, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Viimane, $day';
  }

  @override
  String get healthBestDay => 'Parim päev';

  @override
  String get healthBestWeek => 'Parim nädal';

  @override
  String get healthBestMonth => 'Parim kuu';

  @override
  String get healthLongestNight => 'Pikim öö';

  @override
  String get healthLowest => 'Madalaim';

  @override
  String get healthHighest => 'Kõrgeim';

  @override
  String get healthDaysOnTarget => 'Eesmärgile jõutud päevad';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count / $total';
  }

  @override
  String get healthWeightChange => 'Muutus';

  @override
  String get healthBodyFat => 'Keharasv';

  @override
  String get healthDays => 'Päevad';

  @override
  String get healthNights => 'Ööd';

  @override
  String get healthEntries => 'Kirjed';

  @override
  String get healthFasts => 'Paastud';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lisaallikat',
      one: '$count lisaallikas',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Sisestatud Endurainis';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin rakenduse $app kaudu';
  }

  @override
  String get healthSourceUnnamed => 'Nimeta allikas';

  @override
  String get healthWeeklyAverages => 'Iga punkt on ühe nädala keskmine päev.';

  @override
  String get healthMonthlyAverages => 'Iga punkt on ühe kuu keskmine päev.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Teie server näitab viimase $count päeva terviseandmeid.',
      one: 'Teie server näitab viimase $count päeva terviseandmeid.',
    );
    return '$_temp0';
  }

  @override
  String healthChartSummary(
    String metric,
    String period,
    String average,
    String lowest,
    String highest,
  ) {
    return '$metric, $period. Keskmine $average, madalaim $lowest, kõrgeim $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, hiljutine suundumus';
  }

  @override
  String get healthNoRecords => 'Selles ajavahemikus kirjed puuduvad';

  @override
  String get healthGuestTitle => 'Teie terviseandmed ühes kohas';

  @override
  String get healthGuestMessage =>
      'Logige sisse Endurain\'i serverisse, et näha oma und, kaalu, samme ja muud.';

  @override
  String get healthServerTooOldTitle => 'Uuendage oma serverit';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Teie terviseandmed kuvatakse siin pärast serveri uuendamist. Praegu töötab serveris Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Terviseandmeid veel pole';

  @override
  String get healthLoadFailedTitle =>
      'Teie terviseandmeid ei õnnestunud laadida';

  @override
  String get healthRefreshFailed =>
      'Värskendamine ebaõnnestus. Need väärtused on varasemad.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Unes, $start–$end';
  }

  @override
  String get healthAsleep => 'Unes';

  @override
  String healthSleepScore(String score) {
    return 'Skoor: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Skoor: $score, arvutanud Endurain';
  }

  @override
  String get healthStageAwake => 'Ärkvel';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Kerge';

  @override
  String get healthStageDeep => 'Sügav';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count korda',
      one: '$count kord',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Unefaasid, $start–$end';
  }

  @override
  String get healthDuringTheNight => 'Öö jooksul';

  @override
  String get healthHeartRate => 'Pulss';

  @override
  String get healthBloodOxygen => 'Vere hapnikusisaldus';

  @override
  String get healthBreathing => 'Hingamine';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low – $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Madalaim: $value';
  }

  @override
  String get healthHrvBalanced => 'Tasakaalus';

  @override
  String get healthHrvUnbalanced => 'Tasakaalust väljas';

  @override
  String get healthHrvLow => 'Madal';

  @override
  String get healthHrvPoor => 'Kehv';

  @override
  String get healthFastInProgress => 'Paast käib';

  @override
  String healthFastStarted(String time) {
    return 'Alustatud: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Eesmärgini jõuate: $time';
  }

  @override
  String get healthFastTargetReached => 'Eesmärk saavutatud';

  @override
  String get healthFastTotal => 'Paastud';

  @override
  String get healthFastStreak => 'Praegune seeria';

  @override
  String get healthFastLongestStreak => 'Pikim seeria';

  @override
  String get healthFastAverage => 'Keskmine kestus';

  @override
  String get healthFastTime => 'Koguaeg';

  @override
  String get healthFastCompletion => 'Lõpetatud';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count päeva',
      one: '$count päev',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Üks toidukord päevas';

  @override
  String get healthFastCustom => 'Kohandatud';

  @override
  String get healthFastStatusInProgress => 'Käib';

  @override
  String get healthFastStatusCompleted => 'Lõpetatud';

  @override
  String get healthFastStatusBroken => 'Katkestatud';

  @override
  String get healthFastStatusCancelled => 'Tühistatud';

  @override
  String get healthFastsEmpty => 'Veel pole ühtegi paastu';

  @override
  String healthBristolType(String type) {
    return 'Bristoli tüüp $type';
  }

  @override
  String get healthStoolBrown => 'Pruun';

  @override
  String get healthStoolDarkBrown => 'Tumepruun';

  @override
  String get healthStoolLightBrown => 'Helepruun';

  @override
  String get healthStoolYellow => 'Kollane';

  @override
  String get healthStoolGreen => 'Roheline';

  @override
  String get healthStoolBlack => 'Must';

  @override
  String get healthStoolRed => 'Punane';

  @override
  String get healthStoolWhite => 'Valge';

  @override
  String healthWaterOwnNow(String value) {
    return 'Seni $value';
  }

  @override
  String get healthAddComposition => 'Lisa keha koostis';

  @override
  String get healthAddStages => 'Lisa unefaasid';

  @override
  String get healthEnterTotal => 'Sisesta koguhulk';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'See aeg on tulevikus.';

  @override
  String get healthWaterTotal => 'Päeva koguhulk';

  @override
  String get healthFastLength => 'Kestus';

  @override
  String get healthOrderUnsavedTitle => 'Loobuda uuest järjekorrast?';

  @override
  String get healthOrderUnsavedMessage => 'Te pole seda veel salvestanud.';

  @override
  String get healthLogTitle => 'Mida soovite kirja panna?';

  @override
  String get healthLogEntry => 'Lisa kirje';

  @override
  String healthLogMetric(String metric) {
    return 'Logi: $metric';
  }

  @override
  String get healthEditEntry => 'Muuda kirjet';

  @override
  String get healthDeleteEntry => 'Kustuta kirje';

  @override
  String get healthDeleteTitle => 'Kustutada see kirje?';

  @override
  String get healthDeleteMessage =>
      'See kustutatakse teie serverist. Seda ei saa tagasi võtta.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'See kustutatakse teie serverist, kuid mitte allikast $source. Seda ei saa tagasi võtta.';
  }

  @override
  String get healthDelete => 'Kustuta';

  @override
  String get healthDay => 'Päev';

  @override
  String get healthWokeUpOn => 'Ärkamise päev';

  @override
  String get healthEmptyMessage =>
      'Lisage esimene kirje või importige see, mis teie telefonis juba olemas on.';

  @override
  String healthSaveValue(String value) {
    return 'Salvesta $value';
  }

  @override
  String get healthFieldRequired => 'Sisestage väärtus.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Sisestage väärtus vahemikus $lowest kuni $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Salvestatakse teie enda kirjena. Siis kasutab Endurain seda allika $source asemel, välja arvatud juhul, kui tõstate allika $source allikate järjekorras esimeseks.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Seni $value, allikas: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Kehavesi';

  @override
  String get healthMuscleMass => 'Lihasmass';

  @override
  String get healthBoneMass => 'Luumass';

  @override
  String get healthFellAsleep => 'Uinumine';

  @override
  String get healthWokeUp => 'Ärkamine';

  @override
  String get healthTimeAsleep => 'Uneaeg';

  @override
  String get healthHours => 'Tunnid';

  @override
  String get healthMinutes => 'Minutid';

  @override
  String get healthSleepTooLong => 'See on pikem kui öö.';

  @override
  String get healthStagesTooLong =>
      'Sügav, kerge ja REM-uni kokku on pikemad kui uneaeg.';

  @override
  String get healthNotSet => 'Määramata';

  @override
  String get healthDateTime => 'Kuupäev ja kellaaeg';

  @override
  String get healthStoolType => 'Bristoli väljaheite tüüp';

  @override
  String get healthBristol1 => '1. Eraldi kõvad tükid';

  @override
  String get healthBristol2 => '2. Vorstikujuline, klombiline';

  @override
  String get healthBristol3 => '3. Vorstikujuline, pragudega';

  @override
  String get healthBristol4 => '4. Vorstikujuline, sile ja pehme';

  @override
  String get healthBristol5 => '5. Pehmed selgete servadega tükid';

  @override
  String get healthBristol6 => '6. Pudrune, ebaühtlaste servadega';

  @override
  String get healthBristol7 => '7. Vedel';

  @override
  String get healthStoolColor => 'Värv';

  @override
  String get healthNotes => 'Märkmed';

  @override
  String get healthStartFast => 'Alusta paastu';

  @override
  String get healthEditFast => 'Muuda paastu';

  @override
  String get healthFastType => 'Paastu tüüp';

  @override
  String get healthFastStart => 'Algus';

  @override
  String get healthFastEnd => 'Lõpp';

  @override
  String get healthFastResult => 'Tulemus';

  @override
  String get healthFastEndBeforeStart => 'Lõpp peab olema pärast algust.';

  @override
  String get healthCompleteFast => 'Lõpeta paast';

  @override
  String get healthBreakFast => 'Lõpeta varem';

  @override
  String get healthBreakFastTitle => 'Lõpetada see paast varem?';

  @override
  String get healthBreakFastMessage =>
      'See lõpeb nüüd ja salvestatakse katkestatuna.';

  @override
  String get healthCancelFast => 'Tühista paast';

  @override
  String get healthCancelFastTitle => 'Tühistada see paast?';

  @override
  String get healthCancelFastMessage =>
      'See lõpeb nüüd ja salvestatakse tühistatuna.';

  @override
  String get healthKeepFasting => 'Jätka paastumist';

  @override
  String get healthSetTarget => 'Määra eesmärk';

  @override
  String healthTargetTitle(String metric) {
    return 'Eesmärk: $metric';
  }

  @override
  String get healthTargetPerDay => 'Päevas';

  @override
  String get healthTargetHint => 'Kui eesmärki ei soovi, jätke tühjaks.';

  @override
  String get healthUsed => 'Kasutusel';

  @override
  String get healthDaySourcesNote =>
      'Endurain kasutab teie järjekorras esimest allikat, millel on väärtus.';

  @override
  String get healthChangeOrder => 'Muuda allikate järjekorda';

  @override
  String get healthSources => 'Allikad';

  @override
  String get healthSourcesSubtitle =>
      'Kust teie andmed pärinevad ja mida kasutatakse esimesena';

  @override
  String get healthSourcesOrderNote =>
      'Kui päeval on mitu väärtust, kasutatakse siin esimest allikat, millel on väärtus. See kehtib ka möödunud päevade kohta.';

  @override
  String get healthSaveOrder => 'Salvesta järjekord';

  @override
  String get healthOrderSaved => 'Järjekord on salvestatud.';

  @override
  String get healthYourSources => 'Teie allikad';

  @override
  String healthSourceSince(String date) {
    return 'Alates: $date';
  }

  @override
  String get healthRenameSource => 'Nimeta allikas ümber';

  @override
  String get healthSourceName => 'Nimi';

  @override
  String get healthSourceNameHint =>
      'Rakenduse enda nime kasutamiseks jätke tühjaks.';

  @override
  String get sensorsTitle => 'Andurid';

  @override
  String get sensorsSettingsSubtitle => 'Pulsimõõdikud ja muud välised andurid';

  @override
  String get sensorsHeartRateSection => 'Pulss';

  @override
  String get sensorsHeartRateHelp =>
      'Ühendage Bluetooth-pulsimõõdik, et näha oma pulssi reaalajas.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth on väljas. Lülitage see sisse anduri ühendamiseks.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Lubage anduri ühendamiseks Bluetoothi juurdepääs.';

  @override
  String get sensorsBluetoothUnsupported =>
      'See seade ei toeta Bluetooth Low Energy\'t.';

  @override
  String get sensorsScan => 'Otsi andureid';

  @override
  String get sensorsScanning => 'Otsimine…';

  @override
  String get sensorsStopScan => 'Peata';

  @override
  String get sensorsNoDevices => 'Pulsiandureid pole veel leitud.';

  @override
  String get sensorsAvailableSection => 'Saadaolevad andurid';

  @override
  String get sensorsSavedSection => 'Salvestatud andur';

  @override
  String get sensorsConnect => 'Ühenda';

  @override
  String get sensorsConnecting => 'Ühendamine…';

  @override
  String get sensorsConnected => 'Ühendatud';

  @override
  String get sensorsDisconnect => 'Katkesta ühendus';

  @override
  String get sensorsForget => 'Unusta';

  @override
  String get sensorsConnectionFailed =>
      'Ühendamine ebaõnnestus. Proovige uuesti.';

  @override
  String get sensorsPermissionRequired =>
      'Andurite leidmiseks on vaja Bluetoothi luba.';

  @override
  String get sensorsUnknownDevice => 'Tundmatu andur';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Võimsus';

  @override
  String get sensorsPowerHelp =>
      'Ühendage Bluetooth-võimsusmõõdik, et näha oma võimsust reaalajas.';

  @override
  String get sensorsNoPowerDevices => 'Võimsusmõõdikuid pole veel leitud.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadents';

  @override
  String get sensorsCadenceHelp =>
      'Ühendage Bluetooth-kadentsiandur, et näha oma kadentsi reaalajas.';

  @override
  String get sensorsNoCadenceDevices => 'Kadentsiandureid pole veel leitud.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Kaug-krahhiraportid';

  @override
  String get diagnosticsRemoteEnable => 'Saada krahhiraporteid';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Saada krahhi- ja vearaporteid diagnostikaserverisse. See on eraldi kohalikust diagnostikast; võite lubada mõlemad, ühe või mitte kumbagi.';

  @override
  String get diagnosticsRemoteActive => 'Krahhiraporteid saadetakse';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Kaug-krahhiraportid pole selles versioonis saadaval.';

  @override
  String unitMeter(String value) {
    return '$value m';
  }

  @override
  String unitKilometer(String value) {
    return '$value km';
  }

  @override
  String unitFoot(String value) {
    return '$value ft';
  }

  @override
  String unitMile(String value) {
    return '$value mi';
  }

  @override
  String unitKilometersPerHour(String value) {
    return '$value km/h';
  }

  @override
  String unitMilesPerHour(String value) {
    return '$value mph';
  }

  @override
  String unitMinutesPerKilometer(String value) {
    return '$value min/km';
  }

  @override
  String unitMinutesPerMile(String value) {
    return '$value min/mi';
  }

  @override
  String unitBpm(String value) {
    return '$value bpm';
  }

  @override
  String unitWatt(String value) {
    return '$value W';
  }

  @override
  String unitRpm(String value) {
    return '$value rpm';
  }

  @override
  String unitKilogram(String value) {
    return '$value kg';
  }

  @override
  String unitPound(String value) {
    return '$value lb';
  }

  @override
  String unitMilliliter(String value) {
    return '$value ml';
  }

  @override
  String unitFluidOunce(String value) {
    return '$value fl oz';
  }

  @override
  String unitMilliseconds(String value) {
    return '$value ms';
  }

  @override
  String unitDegreeCelsius(String value) {
    return '$value °C';
  }

  @override
  String unitDegreeFahrenheit(String value) {
    return '$value °F';
  }

  @override
  String unitPerMinute(String value) {
    return '$value/min';
  }

  @override
  String durationHoursMinutes(String hours, String minutes) {
    return '$hours t $minutes min';
  }

  @override
  String durationHours(String hours) {
    return '$hours t';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String get unitsTitle => 'Ühikud';

  @override
  String get unitsSubtitle => 'Vahemaa, kiiruse, kõrguse ja kaalu ühikud';

  @override
  String get unitsSystemDefault => 'Järgi seadme piirkonda';

  @override
  String get unitsMetric => 'Meetermõõdustik (km, kg)';

  @override
  String get unitsImperial => 'Imperiaalne (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Server püüdis suunata ümber ebaturvalisele ühendusele. Päring blokeeriti teie volituste kaitsmiseks.';

  @override
  String get errorTooManyRedirects =>
      'Server suunas liiga mitu korda ümber. Kontrollige serveri aadressi.';

  @override
  String get audioAnnouncementsTitle => 'Häälteated';

  @override
  String get audioAnnouncementsSubtitle =>
      'Häälteated vahemaa, aja, tempo või kiiruse kohta';

  @override
  String get audioAnnouncementsMasterSwitch => 'Teata tegevuse edenemisest';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Ütleb salvestamise ajal valjusti teie vahemaa, aja, tempo või kiiruse';

  @override
  String get audioAnnouncementsDuckSwitch => 'Vaigista muu heli teatamise ajal';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Vähendab ajutiselt muu heli valjust iga teate ajal';

  @override
  String get audioAnnouncementsActivitiesHeader => 'Teata nende tegevuste ajal';

  @override
  String get audioAnnouncementsByDistance => 'Vahemaa';

  @override
  String get audioAnnouncementsByTime => 'Aeg';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Iga $value $unit järel';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Iga $minutes min järel';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Vähenda intervalli';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Suurenda intervalli';

  @override
  String get audioAnnouncementsPreview => 'Kuula näidet';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Teate näidis ei ole selles seadmes saadaval';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Muudatused rakenduvad järgmisel salvestusel.';

  @override
  String get recordingViewStats => 'Statistika';

  @override
  String get activitySplitCurrent => 'Praegune lõik';

  @override
  String get activitySplitLast => 'Eelmine lõik';

  @override
  String get activityLap => 'Ring';

  @override
  String activityLapNumber(int number) {
    return 'Ring $number';
  }

  @override
  String get activityLapLast => 'Eelmine ring';

  @override
  String activityLapProgress(String duration, String distance) {
    return '$duration · $distance';
  }

  @override
  String activityLapSummary(
    String duration,
    String distance,
    String paceOrSpeed,
  ) {
    return '$duration · $distance · $paceOrSpeed';
  }

  @override
  String get activityLapsHeading => 'Ringid';

  @override
  String get recordingScreenSettingsTitle => 'Salvestuse ekraan';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Mida salvestus alustades näitab';

  @override
  String get recordingScreenSettingsDescription =>
      'Valige vaade, millega uus salvestus algab. Statistika ja kaardi vahel saate igal ajal vahetada; vahetamine ei muuda seda sätet.';

  @override
  String get splitSettingsTitle => 'Lõigud';

  @override
  String get splitSettingsSubtitle => 'Lõigu pikkus iga tegevuse jaoks';

  @override
  String get splitSettingsDescription =>
      'Lõike kuvatakse salvestamise ajal ja teated öeldakse iga lõigu lõpus.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Lemmiktegevused';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Esimesena kuvatavad tegevused';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Need neli tegevust kuvatakse esimesena, kui valite tegevust, rakenduses ja kellas. Ülejäänud leiate jaotisest Rohkem tegevusi.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Lemmik $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Teated öeldakse iga lõigu lõpus. Lõigu pikkuse saate määrata jaotises Lõigud.';

  @override
  String get recordingViewMap => 'Kaart';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Vahemaa $distance. Aeg $duration. Ring: $lapMetric. Kokku: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Tempo puudub';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value kilomeetri kohta';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value miili kohta';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Ring $lap. Aeg $duration. Vahemaa $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Terviseandmete importimiseks logige uuesti sisse.';

  @override
  String get errorHealthDataImportFailed =>
      'Teie terviseandmeid ei õnnestunud importida. Proovige uuesti.';

  @override
  String get errorHealthDataRefused => 'Server ei võtnud seda väärtust vastu.';

  @override
  String get errorHealthDataSourceLimit =>
      'Teie kontol on terviseandmeid juba nii paljudest rakendustest, kui server lubab. Uue rakenduse andmeid ei saa importida.';

  @override
  String get healthDataTitle => 'Igapäevased terviseandmed';

  @override
  String get healthDataSettingsSubtitle =>
      'Sammude, une, kaalu ja vee importimine';

  @override
  String healthDataSetupIntro(String store) {
    return 'Valige, mida Endurain tohib rakendusest $store lugeda ja teie serverisse saata. Midagi ei saadeta enne, kui alustate importimist või lülitate automaatse importimise sisse.';
  }

  @override
  String get healthDataTotalPerDay => 'Päeva koguhulk';

  @override
  String get healthDataSleepAndRecovery => 'Uni ja taastumine';

  @override
  String get healthDataSleepDescription =>
      'Unefaasid, pulss, puhkeoleku pulss, HRV, vere hapnikusisaldus, hingamine ja nahatemperatuur öö jooksul';

  @override
  String get healthDataWeightDescription =>
      'Koos keharasvaga, kui see on mõõdetud';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Koos keharasva ja keha veega, kui need on mõõdetud';

  @override
  String get healthDataHowFarBack => 'Kui kaugele tagasi';

  @override
  String get healthDataRange90Days => 'Viimased 90 päeva';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Saadetakse serverisse $server. Endurain ei muuda siin kunagi rakenduse $store andmeid.';
  }

  @override
  String get healthDataContinue => 'Jätka';

  @override
  String get healthDataAutoSubtitle =>
      'Rakenduse avamisel ja, kui see on lubatud, taustal';

  @override
  String get healthDataWhatToImport => 'Mida importida';

  @override
  String get healthDataNothingSelected => 'Midagi pole valitud';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sammudega päeva',
      one: 'Sammudega päev',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uneööd',
      one: 'Uneöö',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kaalumist',
      one: 'Kaalumine',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Veetarbimisega päeva',
      one: 'Veetarbimisega päev',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Veel importimata';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted sammu',
      one: '$formatted samm',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration und';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume vett';
  }

  @override
  String get healthDataImport => 'Impordi';

  @override
  String healthDataImportFrom(String store) {
    return 'Impordi rakendusest $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impordi $count päeva',
      one: 'Impordi $count päev',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importimine: $done/$total päeva';
  }

  @override
  String get healthDataStop => 'Lõpeta';

  @override
  String get healthDataStopping => 'Lõpetamine…';

  @override
  String get healthDataUpToDate => 'Ajakohane';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Viimane importimine: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Viimane importimine jäi lõpetamata';

  @override
  String get healthDataNoneFound =>
      'Nendest päevadest terviseandmeid ei leitud.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Endurain\'i juurdepääs võib olla välja lülitatud. iOS ei anna rakendustele sellest teada.';

  @override
  String get healthDataHowToChangeIos =>
      'Avage rakendus Health, puudutage oma profiilipilti, seejärel valikut Rakendused ja teenused ning valige Endurain. Lülitage sisse andmed, mida soovite importida.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Health Connectis pole lubatud: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect jagab vanemaid päevi ainult siis, kui lubate valiku „Juurdepääs varasematele andmetele“.';

  @override
  String get healthDataHistoryLimitIos =>
      'Vanemaid päevi ei kuvata, sest Endurain tohib lugeda ainult teie hiljutist Health-i ajalugu. Nende importimiseks avage rakendus Health, puudutage oma profiilipilti, seejärel valikut Rakendused ja teenused, valige Endurain ja lubage tal lugeda kogu teie ajalugu.';

  @override
  String healthDataServerLimit(String date) {
    return 'Teie server võtab terviseandmeid vastu alates kuupäevast $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Päevad alates kuupäevast $date. Import hõlmab kogu vahemikku.';
  }

  @override
  String get healthDataImportedEmpty => 'Veel pole midagi imporditud.';

  @override
  String get healthDataInstallDescription =>
      'Terviseandmete importimiseks on vaja Health Connecti. Jätkamiseks installige või uuendage see.';

  @override
  String get healthDataSignInTitle => 'Importimiseks logige uuesti sisse';

  @override
  String get healthDataSignInMessage =>
      'Teie server peab teadma, milline rakendus neid andmeid saadab. Logisite sisse enne, kui Endurain hakkas seda serverile teatama.';

  @override
  String get healthDataSignInKeepsData =>
      'Teie salvestised ja seaded jäävad sellesse telefoni.';

  @override
  String get healthDataSignInButton => 'Logi uuesti sisse';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Nahatemperatuuri muutus';
}
