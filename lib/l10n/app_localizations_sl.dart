// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovenian (`sl`).
class AppLocalizationsSl extends AppLocalizations {
  AppLocalizationsSl([String locale = 'sl']) : super(locale);

  @override
  String get error => 'Napaka';

  @override
  String get ok => 'V redu';

  @override
  String get cancel => 'Prekliči';

  @override
  String get save => 'Shrani';

  @override
  String get back => 'Nazaj';

  @override
  String get requiredField => 'To polje je obvezno';

  @override
  String get invalidUrl => 'Vnesite veljaven URL';

  @override
  String get errorActivityUploadFailed => 'Aktivnosti ni bilo mogoče naložiti';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Aktivnosti ni bilo mogoče naložiti: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Oblika datoteke ni podprta';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Datoteka je poškodovana ali je ni bilo mogoče prebrati';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'V datoteki ni bilo najdenih aktivnosti';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Pri uvozu aktivnosti je prišlo do napake. Poskusite znova.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Ponudnik aktivnosti trenutno ni na voljo. Poskusite znova pozneje.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Nalaganje aktivnosti še ni nastavljeno';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Začasne datoteke aktivnosti ni bilo mogoče izbrisati';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Datoteke za nalaganje aktivnosti ni bilo mogoče pripraviti';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Te lokalne aktivnosti ni bilo mogoče najti';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Lokalne aktivnosti ni bilo mogoče izbrisati';

  @override
  String get errorLocalDataDeleteFailed =>
      'Odjavljeni ste, vendar nekaterih lokalnih podatkov ni bilo mogoče izbrisati';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Pred izbrisom lokalnih podatkov dokončajte ali zavrzite trenutno snemanje';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Te podatke je shranila novejša različica aplikacije Endurain. Posodobite aplikacijo, da jih odprete.';

  @override
  String get errorAccountDeletionAlreadyPending => 'Ta račun se že briše';

  @override
  String get errorAccountDeletionFailed =>
      'Računa ni bilo mogoče izbrisati. Poskusite znova';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Ste edini skrbnik tega strežnika. Pred brisanjem računa nastavite drugega uporabnika za skrbnika';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Podatkov vašega računa ni bilo mogoče naložiti. Poskusite znova';

  @override
  String get errorAccountDeletionStepUpFailed => 'Geslo ali koda ni pravilna';

  @override
  String get errorActivityLocalGpxMissing =>
      'Lokalna datoteka aktivnosti ni na voljo';

  @override
  String get errorActivityLocalLoadFailed =>
      'Lokalnih aktivnosti ni bilo mogoče naložiti';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Te aktivnosti ni bilo mogoče shraniti';

  @override
  String get errorActivityLocalSaveFailed =>
      'Aktivnosti ni bilo mogoče shraniti lokalno';

  @override
  String get errorFetchProvidersFailed =>
      'Ponudnikov prijave ni bilo mogoče naložiti';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Ponudnikov prijave ni bilo mogoče naložiti: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Nastavitev strežnika ni bilo mogoče naložiti';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Nastavitev strežnika ni bilo mogoče naložiti: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Vadbe ni bilo mogoče pretvoriti v datoteko aktivnosti';

  @override
  String get errorHealthImportFailed => 'Vadbe ni bilo mogoče uvoziti';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Ni bilo mogoče uvoziti vadbe: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Dostop do zdravstvenih podatkov je bil zavrnjen';

  @override
  String get errorHealthUnavailable =>
      'Zdravstveni podatki v tej napravi niso na voljo';

  @override
  String get errorHealthReadFailed =>
      'Ni bilo mogoče prebrati zdravstvenih podatkov';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Vaših zdravstvenih podatkov ni bilo mogoče naložiti. Poskusite znova.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Vaše spremembe ni bilo mogoče shraniti. Poskusite znova.';

  @override
  String get errorHealthEntryChanged =>
      'Vnos je bil medtem spremenjen drugje. Preverite ga in ga znova shranite.';

  @override
  String get errorHealthEntryExists =>
      'Za ta dan že imate svoj vnos. Shranite znova, da ga spremenite.';

  @override
  String get errorHealthEntryInvalid =>
      'Strežnik teh vrednosti ni sprejel. Preverite jih in poskusite znova.';

  @override
  String get errorHealthFastOverlaps =>
      'Ta post se prekriva z drugim ali pa drug post še poteka.';

  @override
  String get errorHealthSaveFailed =>
      'Vadbe ni bilo mogoče shraniti med zdravstvene podatke';

  @override
  String get errorLoginError => 'Prijava ni mogoča';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Prijava ni mogoča: $details';
  }

  @override
  String get errorLoginFailed => 'Prijava ni uspela';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Prijava ni uspela: $details';
  }

  @override
  String get errorMfaVerificationError => 'Kode MFA ni bilo mogoče preveriti';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Kode MFA ni bilo mogoče preveriti: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Preverjanje MFA ni uspelo';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Preverjanje MFA ni uspelo: $details';
  }

  @override
  String get errorNoSessionIdReceived => 'Strežnik ni vrnil ID-ja seje';

  @override
  String get errorMfaSessionMissing =>
      'Vaša prijavna seja je bila izgubljena. Prijavite se znova.';

  @override
  String get errorSsoCallbackFailed =>
      'Enotne prijave (SSO) ni bilo mogoče dokončati. Poskusite znova.';

  @override
  String get errorNotAuthenticated => 'Niste prijavljeni';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Preverjevalnika prijave ni bilo mogoče najti. Znova začnite prijavo.';

  @override
  String get errorServerUrlNotConfigured => 'URL strežnika ni nastavljen';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Ta strežnik zahteva varno povezavo (HTTPS)';

  @override
  String get errorSessionExpired => 'Vaša seja je potekla. Znova se prijavite.';

  @override
  String get errorSsoTokenExchangeError =>
      'Prijave SSO ni bilo mogoče dokončati';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Prijave SSO ni bilo mogoče dokončati: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Izmenjava žetonov ni uspela';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Izmenjava žetonov ni uspela: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Zahteva je potekla. Preverite povezavo in poskusite znova.';

  @override
  String get errorNetworkUnavailable =>
      'Strežnika ni bilo mogoče doseči. Preverite povezavo in naslov strežnika';

  @override
  String get errorSecureConnectionFailed =>
      'Varne povezave s strežnikom ni bilo mogoče vzpostaviti. Preverite, ali je njegovo potrdilo veljavno in mu ta naprava zaupa ter ali sta datum in ura naprave pravilna.';

  @override
  String get errorServerUpgradeInProgress =>
      'Strežnik se nadgrajuje. Poskusite znova pozneje.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Ta strežnik uporablja starejšo različico Enduraina. Aplikacija potrebuje Endurain $minimumVersion ali novejšo.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Iz varne shrambe ni mogoče izbrisati. Shramba naprave morda ni na voljo.';

  @override
  String get errorSecureStorageReadFailed =>
      'Iz varne shrambe ni mogoče brati. Shramba naprave morda ni na voljo.';

  @override
  String get errorSecureStorageWriteFailed =>
      'V varno shrambo ni mogoče pisati. Shramba naprave morda ni na voljo.';

  @override
  String get errorSettingSaveFailed => 'Te nastavitve ni bilo mogoče shraniti';

  @override
  String get errorUnexpectedResponseFormat =>
      'Strežnik je vrnil nepričakovan odgovor';

  @override
  String get errorUnsupportedHttpMethod => 'Nepodprta metoda HTTP';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Nepodprta metoda HTTP: $details';
  }

  @override
  String get errorSignUpFailed => 'Računa ni bilo mogoče ustvariti';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Računa ni bilo mogoče ustvariti: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Potrditvene e-pošte ni bilo mogoče znova poslati. Poskusite znova pozneje.';

  @override
  String get errorSignUpUsernameTaken => 'To uporabniško ime je že zasedeno';

  @override
  String get errorSignUpDisabled => 'Ta strežnik ne sprejema novih računov';

  @override
  String get errorSignUpStepUnsupported =>
      'Strežnik je na registracijo odgovoril s korakom, ki ga ta različica aplikacije ne podpira. Posodobite aplikacijo in poskusite znova.';

  @override
  String get errorLoginInvalidCredentials =>
      'Napačno uporabniško ime ali geslo. Če ste se nedavno registrirali, vaš račun morda še čaka na potrditev e-pošte ali odobritev skrbnika.';

  @override
  String get loginTitle => 'Prijava';

  @override
  String get login => 'Prijava';

  @override
  String get logout => 'Odjava';

  @override
  String get logoutConfirmTitle => 'Odjava';

  @override
  String get logoutConfirmMessage => 'Ali se res želite odjaviti?';

  @override
  String get legacyDataTitle => 'Dejavnosti izpred posodobitve strežnika';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'V tej napravi so dejavnosti, shranjene za račun na tem strežniku izpred njegove posodobitve. Ali so vaše, $username? Če so, bodo tiste, ki še čakajo, naložene v vaš račun.';
  }

  @override
  String get legacyDataMessage =>
      'V tej napravi so dejavnosti, shranjene za račun na tem strežniku izpred njegove posodobitve. Ali pripadajo računu, s katerim ste se pravkar prijavili? Če da, bodo tiste, ki še čakajo, naložene vanj.';

  @override
  String get legacyDataConfirm => 'So moje';

  @override
  String get legacyDataDecline => 'Niso moje';

  @override
  String get errorActivityUploadLimit =>
      'Na strežniku poteka preveč vaših nalaganj. Aplikacija bo poskusila znova pozneje.';

  @override
  String get errorPasswordChangeFailed => 'Gesla ni bilo mogoče spremeniti';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Gesla ni bilo mogoče spremeniti: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Strežnik je zahteval korak prijave, ki ga ta različica aplikacije ne podpira. Posodobite aplikacijo in poskusite znova.';

  @override
  String get errorSsoEmailMissing =>
      'Vaš ponudnik identitete ni delil e-poštnega naslova, ki je potreben za ustvarjanje računa.';

  @override
  String get errorSsoEmailUnverified =>
      'Vaš ponudnik identitete ni potrdil vašega e-poštnega naslova. Potrdite ga tam in poskusite znova.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Tej prijavi ne ustreza noben račun, ta strežnik pa računov ne ustvarja samodejno. Vprašajte skrbnika.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Ta e-poštni naslov že uporablja račun, vendar se ta ponudnik vanj ne more prijaviti. Prijavite se drugače ali vprašajte skrbnika.';

  @override
  String get errorSsoApprovalPending => 'Vaš račun čaka na odobritev skrbnika.';

  @override
  String get errorSsoAccountDisabled =>
      'Ta račun je onemogočen. Obrnite se na skrbnika.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Ta strežnik ne dovoljuje enotne prijave iz te aplikacije. Prosite skrbnika, naj doda com.endurain.endurain:/auth/sso/callback v ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Vaš skrbnik zahteva dvostopenjsko preverjanje. Nastavite ga v spletni aplikaciji Endurain in poskusite znova.';

  @override
  String get errorActivityFileTooLarge =>
      'Datoteka dejavnosti je za ta strežnik prevelika';

  @override
  String get errorActivityUnsupportedFileType =>
      'Ta strežnik te vrste datoteke dejavnosti ne sprejema';

  @override
  String get errorTooManyRequests =>
      'Preveč poskusov. Počakajte trenutek in poskusite znova.';

  @override
  String get passwordChangeTitle => 'Izberite novo geslo';

  @override
  String get passwordChangeMessage =>
      'Skrbnik vam je nastavil geslo. Za dokončanje prijave izberite novo.';

  @override
  String get newPassword => 'Novo geslo';

  @override
  String get confirmNewPassword => 'Potrdite novo geslo';

  @override
  String get passwordsDoNotMatch => 'Gesli se ne ujemata';

  @override
  String get changePassword => 'Spremeni geslo';

  @override
  String get logoutServerFailedWarning =>
      'Odjava s strežnika ni uspela, vendar ste odjavljeni lokalno';

  @override
  String get logoutAndDeleteLocalData => 'Odjava in izbris lokalnih podatkov';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Dejavnosti, poti, uvoženi zdravstveni podatki in seje z ure, shranjeni v tej napravi, bodo izbrisani, vključno z dejavnostmi, ki še niso naložene. Tega ni mogoče razveljaviti.';

  @override
  String get deleteAccount => 'Izbriši račun';

  @override
  String get deleteAccountWarning =>
      'S tem boste trajno izbrisali svoj račun Endurain in vse, kar strežnik hrani zanj: dejavnosti, zdravstvene podatke, opremo in nastavitve. Izbrisane bodo tudi dejavnosti in zdravstveni uvozi, shranjeni v tej napravi.';

  @override
  String get deleteAccountInWebApp =>
      'Vaš račun se prijavlja prek ponudnika identitete, zato se izbris potrdi z novo prijavo v spletni aplikaciji Endurain. Odprite spletno aplikacijo in izbrišite račun v njenih varnostnih nastavitvah. Nato tukaj uporabite »Odjava in izbris lokalnih podatkov«, da odstranite, kar hrani ta naprava.';

  @override
  String get deleteAccountOpenWebApp => 'Odpri spletno aplikacijo';

  @override
  String get deleteAccountConfirmTitle => 'Želite izbrisati svoj račun?';

  @override
  String get deleteAccountConfirmMessage =>
      'Vaš račun in vsi njegovi podatki bodo trajno izbrisani. Tega ni mogoče razveljaviti.';

  @override
  String get deleteAccountDone => 'Vaš račun je izbrisan.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Prijave SSO ni bilo mogoče odpreti v sistemskem brskalniku';

  @override
  String ssoSignInWith(String provider) {
    return 'Prijava z $provider';
  }

  @override
  String get ssoOrDivider => 'ALI';

  @override
  String get next => 'Naprej';

  @override
  String get username => 'Uporabniško ime';

  @override
  String get usernameHint => 'Vnesite svoje uporabniško ime';

  @override
  String get password => 'Geslo';

  @override
  String get passwordHint => 'Vnesite svoje geslo';

  @override
  String get showPassword => 'Pokaži geslo';

  @override
  String get mfaTitle => 'Dvostopenjsko preverjanje pristnosti';

  @override
  String get mfaCode => 'Koda MFA';

  @override
  String get mfaCodeHint => 'Vnesite 6-mestno kodo';

  @override
  String get mfaCodeRequired => 'Vnesite kodo MFA';

  @override
  String get mfaBackupCode => 'Rezervna koda';

  @override
  String get mfaBackupCodeHint =>
      'Vnesite eno od svojih 8-mestnih rezervnih kod';

  @override
  String get mfaUseBackupCode => 'Uporabi rezervno kodo';

  @override
  String get mfaUseAuthenticatorCode =>
      'Uporabi kodo iz aplikacije za preverjanje pristnosti';

  @override
  String get verify => 'Preveri';

  @override
  String get signUpLink => 'Še nimate računa? Registrirajte se';

  @override
  String get signUpCreateAccount => 'Ustvari račun';

  @override
  String get signUpName => 'Ime';

  @override
  String get signUpEmail => 'E-pošta';

  @override
  String get signUpConfirmPassword => 'Potrdite geslo';

  @override
  String get signUpPasswordFromEmail =>
      'Geslo boste izbrali prek povezave, ki vam jo bomo poslali po e-pošti.';

  @override
  String get signUpInvalidUsername =>
      'Uporabite samo črke a–z brez strešic, številke, pike, vezaje in podčrtaje';

  @override
  String get signUpInvalidEmail => 'Vnesite veljaven e-poštni naslov';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Uporabite vsaj $min znakov';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Preverite e-pošto. Odprite povezavo, ki smo jo poslali na $email, da potrdite naslov in izberete geslo.';
  }

  @override
  String get signUpAwaitApproval =>
      'Račun je ustvarjen. Preden se lahko prijavite, ga mora odobriti skrbnik.';

  @override
  String get signUpReady => 'Račun je ustvarjen. Zdaj se lahko prijavite.';

  @override
  String get signUpBackToLogin => 'Nazaj na prijavo';

  @override
  String get signUpResendVerification => 'Znova pošlji potrditveno e-pošto';

  @override
  String get signUpResendSent =>
      'Če ta naslov čaka na potrditev, je novo sporočilo na poti.';

  @override
  String get activityDiscard => 'Zavrzi';

  @override
  String get activityDiscardConfirmMessage =>
      'S tem boste izbrisali zabeležene točke te aktivnosti.';

  @override
  String get activityDiscardConfirmTitle => 'Želite zavreči aktivnost?';

  @override
  String get activityLocationPermissionDenied =>
      'Za snemanje aktivnosti je potrebno dovoljenje za lokacijo.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Dovoljenje za lokacijo je blokirano. Odprite nastavitve, da omogočite dostop do lokacije.';

  @override
  String get activityLocationPrecisionRequired =>
      'Snemanje zahteva natančno lokacijo. Odprite nastavitve, da omogočite natančno lokacijo.';

  @override
  String get activityLocationServiceDisabled =>
      'Lokacijske storitve so onemogočene.';

  @override
  String get activityLocationStreamFailed =>
      'Posodobitve lokacije so se nepričakovano ustavile.';

  @override
  String get activityGpxGenerationFailed =>
      'Datoteke GPX aktivnosti ni bilo mogoče ustvariti.';

  @override
  String get activityLocalSaveFailed =>
      'Te aktivnosti ni bilo mogoče shraniti v to napravo.';

  @override
  String get activityOpenSettings => 'Odpri nastavitve';

  @override
  String get activityPause => 'Premor';

  @override
  String get activityRecordingEmpty => 'Zabeležena ni bila nobena točka GPS.';

  @override
  String get activityRecordingFailed => 'Snemanje ni uspelo.';

  @override
  String get activityResume => 'Nadaljuj';

  @override
  String get activityRetryUpload => 'Znova poskusi naložiti';

  @override
  String get activityDone => 'Končano';

  @override
  String get activityViewHistory => 'Prikaži zgodovino';

  @override
  String get activityDeleteLocal => 'Izbriši lokalno kopijo';

  @override
  String get activityExportFile => 'Deli datoteko aktivnosti';

  @override
  String get activityExportFileSubject => 'Aktivnost Endurain';

  @override
  String get activityDeleteLocalConfirmTitle =>
      'Želite izbrisati lokalno aktivnost?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'S tem boste iz te naprave odstranili zapis lokalne aktivnosti in datoteko aktivnosti.';

  @override
  String get activityStart => 'Začni';

  @override
  String get activityTrackingNotificationTitle => 'Snemanje aktivnosti';

  @override
  String get activityTrackingNotificationText =>
      'Endurain sledi vaši lokaciji za snemanje te aktivnosti.';

  @override
  String get activityStatDistance => 'Razdalja';

  @override
  String get activityStatDuration => 'Čas';

  @override
  String get activityStatElapsedTime => 'Pretečeni čas';

  @override
  String get activityStatSpeed => 'Hitrost';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Najv. hitrost';

  @override
  String get activityStatElevationGain => 'Vzpon';

  @override
  String get activityStatHeartRate => 'Srčni utrip';

  @override
  String get activityStatAvgHeartRate => 'Povpr. srčni utrip';

  @override
  String get activityStatPower => 'Moč';

  @override
  String get activityStatAvgPower => 'Povpr. moč';

  @override
  String get activityStatCadence => 'Kadenca';

  @override
  String get activityStatAvgCadence => 'Povpr. kadenca';

  @override
  String get activityStop => 'Ustavi';

  @override
  String get activityStopAndSave => 'Ustavi in shrani';

  @override
  String get activityStopConfirmMessage =>
      'Izberite, ali želite ta posnetek obdržati ali zavreči.';

  @override
  String get activityStopConfirmTitle => 'Želite končati aktivnost?';

  @override
  String get activityStopping => 'Ustavljanje';

  @override
  String get activityTypeHike => 'Pohod';

  @override
  String get activityTypeLabel => 'Vrsta aktivnosti';

  @override
  String get activityTypeOther => 'Drugo';

  @override
  String get activityTypeRide => 'Kolesarjenje';

  @override
  String get activityTypeRun => 'Tek';

  @override
  String get activityTypeWalk => 'Hoja';

  @override
  String get activityTypeTrailRun => 'Gorski tek';

  @override
  String get activityTypeTrackRun => 'Tek na stezi';

  @override
  String get activityTypeGravelRide => 'Gravel kolesarjenje';

  @override
  String get activityTypeMtbRide => 'Gorsko kolesarjenje';

  @override
  String get activityTypeCommutingRide => 'Kolesarjenje v službo';

  @override
  String get activityTypeEbikeRide => 'Električno kolesarjenje';

  @override
  String get activityTypeEbikeMountainRide => 'Električno gorsko kolesarjenje';

  @override
  String get activityTypeSnowShoeing => 'Hoja s krpljami';

  @override
  String get activityTypeSailing => 'Jadranje';

  @override
  String get activityTypeRowing => 'Veslanje';

  @override
  String get activityTypeKayaking => 'Kajak';

  @override
  String get activityTypeStandUpPaddling => 'Veslanje na deski (SUP)';

  @override
  String get activityTypeSurf => 'Deskanje na valovih';

  @override
  String get activityTypeWindsurf => 'Jadralno deskanje';

  @override
  String get activityTypeOpenWaterSwimming => 'Plavanje v odprti vodi';

  @override
  String get activityTypeAlpineSki => 'Alpsko smučanje';

  @override
  String get activityTypeNordicSki => 'Tek na smučeh';

  @override
  String get activityTypeSnowboard => 'Deskanje na snegu';

  @override
  String get activityTypeIceSkate => 'Drsanje';

  @override
  String get activityTypeInlineSkating => 'Rolanje';

  @override
  String get activityTypeGroupRunning => 'Tek';

  @override
  String get activityTypeGroupCycling => 'Kolesarjenje';

  @override
  String get activityTypeGroupWalking => 'Hoja in pohodništvo';

  @override
  String get activityTypeGroupWater => 'Vodni športi';

  @override
  String get activityTypeGroupWinter => 'Zimski športi';

  @override
  String get activityTypeMore => 'Več dejavnosti';

  @override
  String get activityUploadFailed => 'Nalaganje ni uspelo';

  @override
  String get activityUploadCleanupFailed =>
      'Naloženo, vendar čiščenje ni uspelo';

  @override
  String get activityUploadReady => 'Pripravljeno za nalaganje';

  @override
  String get activityUploadAwaitingSignIn =>
      'Shranjeno v tej napravi. Naložena bo, ko se prijavite.';

  @override
  String get activityUploaded => 'Naloženo';

  @override
  String get activityUploading => 'Nalaganje';

  @override
  String get activityUploadStatusPending => 'V čakanju';

  @override
  String get activityUploadStatusUploaded => 'Naloženo';

  @override
  String get activityUploadStatusFailed => 'Ni uspelo';

  @override
  String get activityHistoryTitle => 'Zgodovina aktivnosti';

  @override
  String get activityHistorySettingsSubtitle =>
      'Dokončane aktivnosti, shranjene v tej napravi';

  @override
  String get activityRetainUploadedFiles =>
      'Obdrži naložene datoteke aktivnosti';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Po nalaganju shrani dokončane datoteke aktivnosti v zasebno shrambo aplikacije.';

  @override
  String get activityAutoPauseTitle => 'Samodejni premor';

  @override
  String get activityAutoPauseSubtitle =>
      'Samodejno začasno ustavi, ko se prenehate premikati';

  @override
  String get activityAutoPauseToggleLabel => 'Samodejno začasno ustavi';

  @override
  String get activityAutoPauseToggleDescription =>
      'Snemanje se samodejno začasno ustavi, ko se prenehate premikati, in nadaljuje, ko se znova začnete premikati.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Izberite, kako dolgo brez gibanja počakati pred premorom.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Tudi aplikacija za Wear OS uporablja to nastavitev. Začasno ustavi takoj, ko se ustavite, brez zamika. Samodejni premor deluje le pri aktivnostih, ki jih ura podpira. Trening, ki na uri že poteka, ohrani nastavitev, s katero se je začel.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Tudi aplikacija za Apple Watch uporablja te nastavitve. Trening, ki na uri že poteka, ohrani nastavitev, s katero se je začel.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekund',
      few: '$seconds sekunde',
      two: '$seconds sekundi',
      one: '$seconds sekunda',
    );
    return '$_temp0';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Srčni utrip iz Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Snema srčni utrip iz naprav, kot so AirPods Pro 3. Začetek snemanja nato konča trening, ki poteka v drugi aplikaciji. Ne uporablja se, dokler je povezan senzor srčnega utripa Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Želite uporabiti srčni utrip iz Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Tako se snema srčni utrip iz naprav, kot so AirPods Pro 3. iOS to dovoli samo, ko v Endurainu poteka trening, to pa konča trening, ki poteka v drugi aplikaciji. To lahko pozneje spremenite v Nastavitve > Senzorji.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Uporabi srčni utrip';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Ne uporabi';

  @override
  String get activityAutoPausedIndicator => 'Samodejni premor';

  @override
  String get activityPausedIndicator => 'Začasno ustavljeno';

  @override
  String get activityLiveActivityStale =>
      'Odprite Endurain za nadaljevanje snemanja';

  @override
  String get startCountdownSettingsTitle => 'Odštevanje pred začetkom';

  @override
  String get startCountdownSettingsSubtitle =>
      'Odštevaj pred začetkom snemanja';

  @override
  String get startCountdownToggleLabel => 'Odštevaj pred začetkom';

  @override
  String get startCountdownToggleDescription =>
      'Vam da čas, da pospravite telefon, preden se snemanje začne.';

  @override
  String get startCountdownDurationHelperText =>
      'Izberite, kako dolgo traja odštevanje.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekund',
      few: '$seconds sekunde',
      two: '$seconds sekundi',
      one: '$seconds sekunda',
    );
    return '$_temp0';
  }

  @override
  String get startCountdownVoiceLabel => 'Odštevaj na glas';

  @override
  String get startCountdownVoiceDescription =>
      'Na glas prebere zadnje sekunde in sporoči, ko se snemanje začne.';

  @override
  String get activityStartCountdownTitle => 'Snemanje se začne čez';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Preostale sekunde: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Začni zdaj';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Snemanje se je začelo';

  @override
  String get audioAnnouncementsAutoPaused => 'Snemanje začasno ustavljeno';

  @override
  String get audioAnnouncementsAutoResumed => 'Snemanje nadaljevano';

  @override
  String get activityHistoryEmpty =>
      'V tej napravi ni shranjenih dokončanih aktivnosti.';

  @override
  String get activityHistoryLoadFailed =>
      'Lokalnih aktivnosti ni bilo mogoče naložiti.';

  @override
  String get activityHistoryRefresh => 'Osveži';

  @override
  String get activityHistoryLocalActivities => 'Lokalne aktivnosti';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Trajanje: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Razdalja: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Nalaganje: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Naloži več';

  @override
  String get activityHistoryDetailsTitle => 'Podrobnosti aktivnosti';

  @override
  String get activityHistoryDetailsMissing =>
      'Ta lokalna aktivnost ni več na voljo.';

  @override
  String get activityHistorySummary => 'Povzetek';

  @override
  String get activityHistoryActions => 'Dejanja';

  @override
  String get activityHistoryType => 'Vrsta';

  @override
  String get activityHistoryStartedAt => 'Začeto';

  @override
  String get activityHistoryEndedAt => 'Končano';

  @override
  String get activityHistoryDurationLabel => 'Trajanje';

  @override
  String get activityHistoryDistanceLabel => 'Razdalja';

  @override
  String get activityHistoryAverageSpeed => 'Povprečna hitrost';

  @override
  String get activityHistoryPointCount => 'Točke GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Nalaganje';

  @override
  String get activityHistoryFileStatus => 'Datoteka aktivnosti';

  @override
  String get activityRouteMapSemanticsLabel => 'Zemljevid poti dejavnosti';

  @override
  String get activityHistoryFileAvailable => 'Shranjeno v tej napravi';

  @override
  String get activityHistoryFileMissing => 'Ni na voljo v tej napravi';

  @override
  String get recordTab => 'Snemaj';

  @override
  String get myLocation => 'Moja lokacija';

  @override
  String get mapSemanticsLabel => 'Zemljevid vaše lokacije in posnete poti';

  @override
  String get settingsTab => 'Nastavitve';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® je registrirana blagovna znamka João Vitória Silva';

  @override
  String get settingsScreen => 'Nastavitve';

  @override
  String get settingsSectionAccount => 'Račun';

  @override
  String get settingsSectionGeneral => 'Splošno';

  @override
  String get settingsSectionRecording => 'Snemanje';

  @override
  String get settingsSectionDevices => 'Naprave in integracije';

  @override
  String get settingsSectionData => 'Podatki';

  @override
  String get settingsSectionPrivacySupport => 'Zasebnost in podpora';

  @override
  String get deviceAccessTitle => 'Dostop do naprave';

  @override
  String get deviceAccessSubtitle =>
      'Upravljajte dostop do lokacije in zdravstvenih podatkov';

  @override
  String get deviceAccessLocationSection => 'Lokacija';

  @override
  String get deviceAccessHealthSection => 'Zdravstveni podatki';

  @override
  String get deviceAccessLocationTitle => 'Dostop do lokacije';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Dostop do Bluetootha';

  @override
  String get deviceAccessBluetoothAllowed => 'Dovoljeno';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth je izklopljen';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Blokirano v sistemskih nastavitvah';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Ni dovoljeno';

  @override
  String get deviceAccessBluetoothUnavailable => 'Ni na voljo v tej napravi';

  @override
  String get deviceAccessChecking => 'Preverjanje dostopa ...';

  @override
  String get deviceAccessLocationServicesOff =>
      'Lokacijske storitve so izklopljene';

  @override
  String get deviceAccessLocationAlways => 'Dovoljeno ves čas';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Dovoljeno med uporabo aplikacije';

  @override
  String get deviceAccessLocationApproximate =>
      'Dovoljeno, samo približna lokacija';

  @override
  String get deviceAccessLocationBlocked =>
      'Blokirano v sistemskih nastavitvah';

  @override
  String get deviceAccessLocationNotAllowed => 'Ni dovoljeno';

  @override
  String get deviceAccessHealthUnavailable => 'Ni na voljo v tej napravi';

  @override
  String get deviceAccessHealthRequired => 'Potreben je Health Connect';

  @override
  String get deviceAccessHealthSetUp =>
      'Dostop do zdravstvenih podatkov je nastavljen';

  @override
  String get deviceAccessHealthNeedsAttention => 'Dostop zahteva pozornost';

  @override
  String get deviceAccessHealthNotAllowed => 'Ni dovoljeno';

  @override
  String get language => 'Jezik';

  @override
  String get languageSystemDefault => 'Privzeto za sistem';

  @override
  String get serverSettings => 'Strežnik';

  @override
  String get signInConnectServer => 'Prijava';

  @override
  String get signInConnectServerSubtitle =>
      'Snemajte brez povezave zdaj in sinhronizirajte aktivnosti pozneje';

  @override
  String get serverSettingsTitle => 'Nastavitve strežnika';

  @override
  String connectedToServer(String server) {
    return 'Povezano s strežnikom $server';
  }

  @override
  String get loggedIn => 'Prijavljeni';

  @override
  String get serverNotSecure => 'Ni varno (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Vaš strežnik Endurain je treba posodobiti na različico $minimumVersion ali novejšo. Do takrat dejavnosti ostanejo v tem telefonu in bodo naložene po posodobitvi.';
  }

  @override
  String get serverSignInHintBanner =>
      'Dejavnosti se shranjujejo v ta telefon. Prijavite se v svoj strežnik Endurain, da jih naložite.';

  @override
  String get serverSignInHintDismiss => 'Skrij';

  @override
  String get notConfigured => 'Ni nastavljeno';

  @override
  String get notLoggedIn => 'Niste prijavljeni';

  @override
  String get serverUrl => 'URL strežnika';

  @override
  String get serverProtocol => 'Protokol';

  @override
  String get serverUrlHint => 'primer.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Prijava v $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Nezaščitena povezava';

  @override
  String get warnHttpServerUrlMessage =>
      'Ta URL strežnika uporablja navadni HTTP. Vaši podatki za prijavo in podatki bodo posredovani brez šifriranja. Nadaljujte le, če razumete in sprejemate tveganje.';

  @override
  String get warnHttpServerUrlConfirm => 'Vseeno nadaljuj';

  @override
  String get tileServerUrl => 'URL strežnika ploščic zemljevida';

  @override
  String get mapTilesSettingsTitle => 'Ploščice zemljevida';

  @override
  String get mapTilesSettingsSubtitle =>
      'Strežnik ploščic za risanje zemljevidov';

  @override
  String get mapTilesSettingsNote =>
      'Velja, dokler ste povezani s tem strežnikom. Ob ponovni prijavi jo nadomesti nastavitev ploščic vašega strežnika, če jo ima.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Nastavitve ploščic zemljevida ni bilo mogoče naložiti.';

  @override
  String get tryAgain => 'Poskusi znova';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Drug gostitelj strežnika ploščic';

  @override
  String get tileServerHostWarningMessage =>
      'Gostitelj strežnika ploščic se razlikuje od gostitelja vašega strežnika Endurain. Ploščice bodo naložene s strežnika tretje osebe. Želite nadaljevati?';

  @override
  String get savedSuccessfully => 'Nastavitve so uspešno shranjene';

  @override
  String get diagnostics => 'Diagnostika';

  @override
  String get diagnosticsSubtitle => 'Lokalni kontekst sesutij';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Pravilnik o zasebnosti';

  @override
  String get privacyPolicySubtitle => 'Kako Endurain ravna z vašimi podatki';

  @override
  String get openLinkFailed => 'Povezave ni mogoče odpreti';

  @override
  String get diagnosticsTitle => 'Diagnostika';

  @override
  String get diagnosticsCollection => 'Zbiranje';

  @override
  String get diagnosticsEnable => 'Zbiraj diagnostiko';

  @override
  String get diagnosticsEnableSubtitle =>
      'Shrani nedavne dogodke in napake aplikacije v tej napravi';

  @override
  String get diagnosticsDisabled =>
      'Zbiranje diagnostike je izklopljeno. Vklopite ga, da začnete beležiti dogodke in napake aplikacije v tej napravi.';

  @override
  String get diagnosticsEmpty => 'Zajet ni bil še noben diagnostični podatek.';

  @override
  String get diagnosticsCopy => 'Kopiraj';

  @override
  String get diagnosticsCopied => 'Diagnostika kopirana';

  @override
  String get diagnosticsClear => 'Počisti';

  @override
  String get diagnosticsCleared => 'Diagnostika počiščena';

  @override
  String get diagnosticsSummary => 'Povzetek';

  @override
  String get diagnosticsLastUpdated => 'Nazadnje posodobljeno';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Dogodki: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Napake: $count';
  }

  @override
  String get diagnosticsEvents => 'Dogodki';

  @override
  String get diagnosticsNoEvents => 'Zajetih ni nobenih dogodkov';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Dogodek: $event';
  }

  @override
  String get diagnosticsErrors => 'Napake';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Napaka: $type';
  }

  @override
  String get diagnosticsActions => 'Dejanja';

  @override
  String get diagnosticsRawReport => 'Neobdelano poročilo';

  @override
  String get healthSyncSettingsTitle => 'Sinhronizacija zdravstvenih podatkov';

  @override
  String get healthSyncSettingsSubtitle =>
      'Uvozite vadbe iz svoje zdravstvene platforme';

  @override
  String get healthSyncScreenTitle => 'Sinhronizacija zdravstvenih podatkov';

  @override
  String get healthAccessScreenTitle => 'Dostop do zdravstvenih podatkov';

  @override
  String get healthAccessSettingsSubtitle =>
      'Shranjuj posnetke in uvažaj vadbe';

  @override
  String get healthAccessSaveSection => 'Shranjevanje';

  @override
  String get healthAccessImportSection => 'Uvoz';

  @override
  String get healthAccessImportSignedOut =>
      'Za uvoz vadb se prijavite v strežnik Endurain.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS aplikacijam ne pove, ali smejo brati podatke iz Zdravja. Če pri uvozu manjkajo vadbe, preverite Endurainov dostop za branje v aplikaciji Zdravje.';

  @override
  String get healthAccessHowToChange => 'Kako spremeniti dostop';

  @override
  String get healthAccessHowToChangeIos =>
      'Odprite aplikacijo Zdravje, tapnite svojo profilno sliko, nato Aplikacije in storitve ter izberite Endurain. Vklopite, kaj sme Endurain deliti za shranjevanje vaših posnetkov in kaj sme brati za uvoz vaših vadb.';

  @override
  String get healthAccessAllow => 'Dovoli dostop';

  @override
  String get healthAccessWorkouts => 'Vadbe';

  @override
  String get healthAccessWorkoutRoutes => 'Vadbene poti';

  @override
  String get healthAccessHeartRate => 'Srčni utrip';

  @override
  String get healthAccessDistance => 'Razdalja';

  @override
  String get healthAccessEnergy => 'Porabljena energija';

  @override
  String get healthAccessAllowed => 'Dovoljeno';

  @override
  String get healthAccessNeedsAttention => 'Zahteva pozornost';

  @override
  String get healthAccessManagedBySystem =>
      'Upravlja se v sistemskih nastavitvah';

  @override
  String get healthAccessBlockedTitle => 'Dovolite dostop v Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect po dveh zavrnitvah dostopa ne sprašuje več. Odprite Health Connect in Endurainu dovolite shranjevanje in branje vadb, poti, razdalje in srčnega utripa.';

  @override
  String get healthAccessOpenHealthConnect => 'Odpri Health Connect';

  @override
  String get healthSyncAuthorize => 'Začni uvoz';

  @override
  String get healthSyncInstallProvider => 'Namesti Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Za sinhronizacijo vadb je potreben Health Connect. Namestite ga za nadaljevanje.';

  @override
  String get healthSyncUnsupported =>
      'Sinhronizacija zdravstvenih podatkov ni na voljo v tej napravi.';

  @override
  String get healthSyncSelectAll => 'Izberi vse';

  @override
  String get healthSyncClearSelection => 'Počisti izbiro';

  @override
  String healthSyncImportSelected(int count) {
    return 'Uvozi izbrane ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uvoženih je $count vadb.',
      few: 'Uvožene so $count vadbe.',
      two: 'Uvoženi sta $count vadbi.',
      one: 'Uvožena je $count vadba.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Brez poti GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Potreben je dostop do poti';

  @override
  String get healthSyncEmptyState =>
      'V izbranem obdobju ni bilo najdenih vadb.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Če kakšna vadba manjka, v aplikaciji Zdravje preverite, ali ima Endurain dovoljenje za branje vadb. iOS Enduraina ne obvesti, ko je ta dostop izklopljen.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Nekaterih vadb ni mogoče uvoziti, dokler ni odobren dostop do vadbenih poti. Odprite Health Connect → Dovoljenja in za Endurain dovolite vadbene poti.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Vadbe na prostem brez poti GPS se naložijo brez zemljevida. Če aplikacija Zdravje za katero prikazuje pot, v aplikaciji Zdravje odprite svoj profil, nato Aplikacije in storitve, izberite Endurain in vklopite Vadbene poti.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Nekatere starejše vadbe morda manjkajo. Če ne dovolite možnosti »Dostop do preteklih podatkov«, Health Connect deli samo vadbe od 30 dni pred tem, ko ste Endurainu prvič dovolili dostop.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Starejše vadbe niso prikazane, ker sme Endurain brati samo vašo nedavno zgodovino v aplikaciji Zdravje. Če jih želite uvoziti, odprite aplikacijo Zdravje, tapnite svojo profilno sliko, nato Aplikacije in storitve, izberite Endurain in mu dovolite branje celotne zgodovine.';

  @override
  String get healthSyncReviewAccess => 'Preglej dostop';

  @override
  String get healthSyncAutoSyncTitle => 'Samodejno uvozi';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Nove vadbe, ko se aplikacija odpre in, če je dovoljeno, v ozadju.';

  @override
  String get healthSyncStopImporting => 'Ustavi uvoz';

  @override
  String get healthSyncStopImportingTitle => 'Želite ustaviti uvoz vadb?';

  @override
  String get healthSyncStopImportingMessage =>
      'Samodejni uvoz se izklopi in ta telefon pozabi, katere vadbe je uvozil za ta strežnik. Uvožene dejavnosti ostanejo v vaši zgodovini, Endurain pa obdrži dostop do zdravstvenih podatkov.';

  @override
  String get healthSyncBadgeNonImportable => 'Ni mogoče uvoziti';

  @override
  String get healthSaveToggleLabel => 'Shranjuj posnetke';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Vsak trening, posnet na tem iPhonu, se doda v Apple Health s potjo, razdaljo in srčnim utripom. Apple Watch svoje treninge shrani sam.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Vsak trening, posnet na tem telefonu ali na uri Wear OS, se doda v Health Connect s potjo, razdaljo in srčnim utripom.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain nima dovoljenja za shranjevanje treningov.';

  @override
  String get healthSyncViewAvailable => 'Na voljo';

  @override
  String get healthSyncViewImported => 'Uvoženo';

  @override
  String get healthSyncDateRange => 'Obdobje vadb';

  @override
  String get healthSyncRange30Days => 'Zadnjih 30 dni';

  @override
  String get healthSyncRange3Months => 'Zadnji 3 meseci';

  @override
  String get healthSyncRange6Months => 'Zadnjih 6 mesecev';

  @override
  String get healthSyncRangeYear => 'Zadnje leto';

  @override
  String get healthSyncRangeAll => 'Celotna zgodovina';

  @override
  String get healthSyncRangeCustom => 'Obdobje po meri';

  @override
  String get healthSyncImportedEmpty => 'Za to povezavo ni uvoženih vadb.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Uvoženo: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Obnovi';

  @override
  String get healthTab => 'Zdravje';

  @override
  String get healthGroupRecovery => 'Regeneracija';

  @override
  String get healthGroupBody => 'Telo';

  @override
  String get healthGroupHabits => 'Dnevne navade';

  @override
  String get healthMetricSleep => 'Spanje';

  @override
  String get healthMetricRestingHeartRate => 'Srčni utrip v mirovanju';

  @override
  String get healthMetricOvernightHrv => 'Nočni HRV';

  @override
  String get healthMetricSkinTemperature => 'Temperatura kože';

  @override
  String get healthMetricWeight => 'Teža';

  @override
  String get healthMetricSteps => 'Koraki';

  @override
  String get healthMetricWater => 'Vnos vode';

  @override
  String get healthMetricFasting => 'Post';

  @override
  String get healthMetricBowelMovements => 'Odvajanje blata';

  @override
  String get healthFromBaseline => 'Glede na vaše običajno';

  @override
  String get healthNoDataToday => 'Danes ni podatkov';

  @override
  String get healthNoDataYet => 'Še ni podatkov';

  @override
  String healthTarget(String value) {
    return 'Cilj: $value';
  }

  @override
  String get healthNoTarget => 'Ni cilja';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent od $target';
  }

  @override
  String get healthBmi => 'ITM';

  @override
  String healthBmiValue(String value) {
    return 'ITM $value';
  }

  @override
  String get healthToday => 'Danes';

  @override
  String get healthYesterday => 'Včeraj';

  @override
  String healthCountToday(String count) {
    return 'Danes: $count';
  }

  @override
  String get healthLastFast => 'Zadnji post';

  @override
  String get healthNotFasting => 'Brez posta';

  @override
  String get healthRangeWeek => '7 dni';

  @override
  String get healthRangeMonth => '30 dni';

  @override
  String get healthRangeQuarter => '90 dni';

  @override
  String get healthRangeYear => 'Leto';

  @override
  String get healthRangeAll => 'Vse';

  @override
  String healthAveragePerDay(String period) {
    return 'Dnevno povprečje, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Povprečje, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Zadnja meritev, $day';
  }

  @override
  String get healthBestDay => 'Najboljši dan';

  @override
  String get healthBestWeek => 'Najboljši teden';

  @override
  String get healthBestMonth => 'Najboljši mesec';

  @override
  String get healthLongestNight => 'Najdaljša noč';

  @override
  String get healthLowest => 'Najnižje';

  @override
  String get healthHighest => 'Najvišje';

  @override
  String get healthDaysOnTarget => 'Dnevi z doseženim ciljem';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count od $total';
  }

  @override
  String get healthWeightChange => 'Sprememba';

  @override
  String get healthBodyFat => 'Telesna maščoba';

  @override
  String get healthDays => 'Dnevi';

  @override
  String get healthNights => 'Noči';

  @override
  String get healthEntries => 'Vnosi';

  @override
  String get healthFasts => 'Posti';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dodatnih virov',
      few: '$count dodatni viri',
      two: '$count dodatna vira',
      one: '$count dodaten vir',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Vneseno v Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin prek $app';
  }

  @override
  String get healthSourceUnnamed => 'Neimenovan vir';

  @override
  String get healthWeeklyAverages =>
      'Vsaka točka je povprečen dan enega tedna.';

  @override
  String get healthMonthlyAverages =>
      'Vsaka točka je povprečen dan enega meseca.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Strežnik prikazuje zdravstvene podatke za zadnjih $count dni.',
      few: 'Strežnik prikazuje zdravstvene podatke za zadnje $count dni.',
      two: 'Strežnik prikazuje zdravstvene podatke za zadnja $count dneva.',
      one: 'Strežnik prikazuje zdravstvene podatke za zadnji $count dan.',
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
    return '$metric, $period. Povprečje $average, najnižje $lowest, najvišje $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, nedavni trend';
  }

  @override
  String get healthNoRecords => 'V tem obdobju ni vnosov';

  @override
  String get healthGuestTitle => 'Vaši zdravstveni podatki na enem mestu';

  @override
  String get healthGuestMessage =>
      'Prijavite se v strežnik Endurain, da si ogledate spanje, težo, korake in drugo.';

  @override
  String get healthServerTooOldTitle => 'Posodobite strežnik';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Vaši zdravstveni podatki bodo prikazani tukaj, ko bo strežnik posodobljen. Na njem teče Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Še ni zdravstvenih podatkov';

  @override
  String get healthLoadFailedTitle =>
      'Zdravstvenih podatkov ni bilo mogoče naložiti';

  @override
  String get healthRefreshFailed =>
      'Osvežitev ni uspela. Te vrednosti so od prej.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Spanje od $start do $end';
  }

  @override
  String get healthAsleep => 'Spanje';

  @override
  String healthSleepScore(String score) {
    return 'Ocena: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Ocena: $score (izračunal Endurain)';
  }

  @override
  String get healthStageAwake => 'Budno';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Lahko';

  @override
  String get healthStageDeep => 'Globoko';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-krat',
      few: '$count-krat',
      two: '$count-krat',
      one: '$count-krat',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Faze spanja od $start do $end';
  }

  @override
  String get healthDuringTheNight => 'Ponoči';

  @override
  String get healthHeartRate => 'Srčni utrip';

  @override
  String get healthBloodOxygen => 'Kisik v krvi';

  @override
  String get healthBreathing => 'Dihanje';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return 'od $low do $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Najnižje: $value';
  }

  @override
  String get healthHrvBalanced => 'Uravnotežen';

  @override
  String get healthHrvUnbalanced => 'Neuravnotežen';

  @override
  String get healthHrvLow => 'Nizek';

  @override
  String get healthHrvPoor => 'Slab';

  @override
  String get healthFastInProgress => 'Post v teku';

  @override
  String healthFastStarted(String time) {
    return 'Začetek: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Cilj bo dosežen: $time';
  }

  @override
  String get healthFastTargetReached => 'Cilj dosežen';

  @override
  String get healthFastTotal => 'Skupaj postov';

  @override
  String get healthFastStreak => 'Trenutni niz';

  @override
  String get healthFastLongestStreak => 'Najdaljši niz';

  @override
  String get healthFastAverage => 'Povprečno trajanje';

  @override
  String get healthFastTime => 'Skupni čas';

  @override
  String get healthFastCompletion => 'Stopnja dokončanja';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      few: '$count dnevi',
      two: '$count dneva',
      one: '$count dan',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'En obrok na dan';

  @override
  String get healthFastCustom => 'Po meri';

  @override
  String get healthFastStatusInProgress => 'V teku';

  @override
  String get healthFastStatusCompleted => 'Zaključeno';

  @override
  String get healthFastStatusBroken => 'Prekinjeno';

  @override
  String get healthFastStatusCancelled => 'Preklicano';

  @override
  String get healthFastsEmpty => 'Še ni postov';

  @override
  String healthBristolType(String type) {
    return 'Bristolska vrsta $type';
  }

  @override
  String get healthStoolBrown => 'Rjava';

  @override
  String get healthStoolDarkBrown => 'Temno rjava';

  @override
  String get healthStoolLightBrown => 'Svetlo rjava';

  @override
  String get healthStoolYellow => 'Rumena';

  @override
  String get healthStoolGreen => 'Zelena';

  @override
  String get healthStoolBlack => 'Črna';

  @override
  String get healthStoolRed => 'Rdeča';

  @override
  String get healthStoolWhite => 'Bela';

  @override
  String healthWaterOwnNow(String value) {
    return '$value doslej';
  }

  @override
  String get healthAddComposition => 'Dodaj sestavo telesa';

  @override
  String get healthAddStages => 'Dodaj faze spanja';

  @override
  String get healthEnterTotal => 'Vnesi skupno količino';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Ta čas je v prihodnosti.';

  @override
  String get healthWaterTotal => 'Skupaj za dan';

  @override
  String get healthFastLength => 'Trajanje';

  @override
  String get healthOrderUnsavedTitle => 'Želite zavreči novi vrstni red?';

  @override
  String get healthOrderUnsavedMessage => 'Še ni shranjen.';

  @override
  String get healthLogTitle => 'Kaj želite zabeležiti?';

  @override
  String get healthLogEntry => 'Zabeleži vnos';

  @override
  String healthLogMetric(String metric) {
    return 'Zabeleži: $metric';
  }

  @override
  String get healthEditEntry => 'Uredi vnos';

  @override
  String get healthDeleteEntry => 'Izbriši vnos';

  @override
  String get healthDeleteTitle => 'Želite izbrisati ta vnos?';

  @override
  String get healthDeleteMessage =>
      'Vnos bo izbrisan z vašega strežnika. Tega ni mogoče razveljaviti.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Vnos bo izbrisan z vašega strežnika, ne pa iz vira $source. Tega ni mogoče razveljaviti.';
  }

  @override
  String get healthDelete => 'Izbriši';

  @override
  String get healthDay => 'Dan';

  @override
  String get healthWokeUpOn => 'Dan prebujanja';

  @override
  String get healthEmptyMessage =>
      'Zabeležite prvi vnos ali uvozite, kar vaš telefon že ima.';

  @override
  String healthSaveValue(String value) {
    return 'Shrani $value';
  }

  @override
  String get healthFieldRequired => 'Vnesite vrednost.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Vnesite vrednost od $lowest do $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Shranilo se bo kot vaš vnos. Endurain ga nato uporablja namesto podatkov vira $source, razen če v vrstnem redu virov na prvo mesto postavite vir $source.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value doslej, vir: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Telesna voda';

  @override
  String get healthMuscleMass => 'Mišična masa';

  @override
  String get healthBoneMass => 'Kostna masa';

  @override
  String get healthFellAsleep => 'Začetek spanja';

  @override
  String get healthWokeUp => 'Prebujanje';

  @override
  String get healthTimeAsleep => 'Čas spanja';

  @override
  String get healthHours => 'Ure';

  @override
  String get healthMinutes => 'Minute';

  @override
  String get healthSleepTooLong => 'To je daljše od noči.';

  @override
  String get healthStagesTooLong =>
      'Globoko, lahko in REM spanje skupaj presegajo čas spanja.';

  @override
  String get healthNotSet => 'Ni nastavljeno';

  @override
  String get healthDateTime => 'Datum in ura';

  @override
  String get healthStoolType => 'Bristolska vrsta blata';

  @override
  String get healthBristol1 => '1. Ločene trde grudice';

  @override
  String get healthBristol2 => '2. Grudasta klobasica';

  @override
  String get healthBristol3 => '3. Klobasica z razpokami';

  @override
  String get healthBristol4 => '4. Gladka, mehka klobasica';

  @override
  String get healthBristol5 => '5. Mehki koščki z jasnimi robovi';

  @override
  String get healthBristol6 => '6. Kašasto, z razcefranimi robovi';

  @override
  String get healthBristol7 => '7. Tekoče';

  @override
  String get healthStoolColor => 'Barva';

  @override
  String get healthNotes => 'Opombe';

  @override
  String get healthStartFast => 'Začni post';

  @override
  String get healthEditFast => 'Uredi post';

  @override
  String get healthFastType => 'Vrsta posta';

  @override
  String get healthFastStart => 'Začetek';

  @override
  String get healthFastEnd => 'Konec';

  @override
  String get healthFastResult => 'Izid';

  @override
  String get healthFastEndBeforeStart => 'Konec mora biti po začetku.';

  @override
  String get healthCompleteFast => 'Zaključi post';

  @override
  String get healthBreakFast => 'Končaj predčasno';

  @override
  String get healthBreakFastTitle => 'Želite ta post končati predčasno?';

  @override
  String get healthBreakFastMessage =>
      'Post se zdaj konča in shrani kot prekinjen.';

  @override
  String get healthCancelFast => 'Prekliči post';

  @override
  String get healthCancelFastTitle => 'Želite preklicati ta post?';

  @override
  String get healthCancelFastMessage =>
      'Post se zdaj konča in shrani kot preklican.';

  @override
  String get healthKeepFasting => 'Nadaljuj s postom';

  @override
  String get healthSetTarget => 'Nastavi cilj';

  @override
  String healthTargetTitle(String metric) {
    return 'Cilj: $metric';
  }

  @override
  String get healthTargetPerDay => 'Na dan';

  @override
  String get healthTargetHint => 'Pustite prazno, če ne želite cilja.';

  @override
  String get healthUsed => 'V uporabi';

  @override
  String get healthDaySourcesNote =>
      'Endurain uporabi prvi vir v vašem vrstnem redu, ki ima vrednost.';

  @override
  String get healthChangeOrder => 'Spremeni vrstni red virov';

  @override
  String get healthSources => 'Viri';

  @override
  String get healthSourcesSubtitle =>
      'Od kod prihajajo vaši podatki in kaj se uporabi najprej';

  @override
  String get healthSourcesOrderNote =>
      'Kadar ima dan več vrednosti, se uporabi prvi vir na tem seznamu, ki ima vrednost. To velja tudi za pretekle dni.';

  @override
  String get healthSaveOrder => 'Shrani vrstni red';

  @override
  String get healthOrderSaved => 'Vrstni red shranjen.';

  @override
  String get healthYourSources => 'Vaši viri';

  @override
  String healthSourceSince(String date) {
    return 'Od $date';
  }

  @override
  String get healthRenameSource => 'Preimenuj vir';

  @override
  String get healthSourceName => 'Ime';

  @override
  String get healthSourceNameHint =>
      'Pustite prazno, da se uporabi ime aplikacije.';

  @override
  String get sensorsTitle => 'Senzorji';

  @override
  String get sensorsSettingsSubtitle =>
      'Merilniki srčnega utripa in drugi zunanji senzorji';

  @override
  String get sensorsHeartRateSection => 'Srčni utrip';

  @override
  String get sensorsHeartRateHelp =>
      'Povežite merilnik srčnega utripa Bluetooth za ogled srčnega utripa v živo.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth je izklopljen. Vklopite ga za povezavo senzorja.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Dovolite dostop do Bluetootha za povezavo senzorja.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Ta naprava ne podpira Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Poišči senzorje';

  @override
  String get sensorsScanning => 'Iskanje…';

  @override
  String get sensorsStopScan => 'Ustavi';

  @override
  String get sensorsNoDevices =>
      'Zaenkrat ni najdenih senzorjev srčnega utripa.';

  @override
  String get sensorsAvailableSection => 'Razpoložljivi senzorji';

  @override
  String get sensorsSavedSection => 'Shranjen senzor';

  @override
  String get sensorsConnect => 'Poveži';

  @override
  String get sensorsConnecting => 'Povezovanje…';

  @override
  String get sensorsConnected => 'Povezano';

  @override
  String get sensorsDisconnect => 'Prekini povezavo';

  @override
  String get sensorsForget => 'Pozabi';

  @override
  String get sensorsConnectionFailed => 'Povezava ni uspela. Poskusite znova.';

  @override
  String get sensorsPermissionRequired =>
      'Za iskanje senzorjev je potrebno dovoljenje za Bluetooth.';

  @override
  String get sensorsUnknownDevice => 'Neznan senzor';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Moč';

  @override
  String get sensorsPowerHelp =>
      'Povežite merilnik moči Bluetooth za ogled moči v živo.';

  @override
  String get sensorsNoPowerDevices => 'Zaenkrat ni najdenih merilnikov moči.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadenca';

  @override
  String get sensorsCadenceHelp =>
      'Povežite senzor kadence Bluetooth za ogled kadence v živo.';

  @override
  String get sensorsNoCadenceDevices =>
      'Zaenkrat ni najdenih senzorjev kadence.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Oddaljeno poročanje o zrušitvah';

  @override
  String get diagnosticsRemoteEnable => 'Pošiljaj poročila o zrušitvah';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Pošiljaj poročila o zrušitvah in napakah na diagnostični strežnik. To je ločeno od lokalne diagnostike; omogočite lahko oboje, eno ali nič.';

  @override
  String get diagnosticsRemoteActive => 'Poročila o zrušitvah se pošiljajo';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Oddaljeno poročanje o zrušitvah v tej različici ni na voljo.';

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
    return '$hours h $minutes min';
  }

  @override
  String durationHours(String hours) {
    return '$hours h';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String get unitsTitle => 'Enote';

  @override
  String get unitsSubtitle => 'Enote za razdaljo, hitrost, višino in težo';

  @override
  String get unitsSystemDefault => 'Sledi regiji naprave';

  @override
  String get unitsMetric => 'Metrične (km, kg)';

  @override
  String get unitsImperial => 'Imperialne (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Strežnik je poskušal preusmeriti na nezavarovano povezavo. Zahteva je bila blokirana za zaščito vaših poverilnic.';

  @override
  String get errorTooManyRedirects =>
      'Strežnik je preusmeril preveč krat. Preverite naslov strežnika.';

  @override
  String get audioAnnouncementsTitle => 'Zvočna obvestila';

  @override
  String get audioAnnouncementsSubtitle =>
      'Govorne posodobitve o razdalji, času, tempu ali hitrosti';

  @override
  String get audioAnnouncementsMasterSwitch => 'Naznani napredek dejavnosti';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Med snemanjem naglas pove razdaljo, čas, tempo ali hitrost';

  @override
  String get audioAnnouncementsDuckSwitch => 'Utišaj drug zvok med govorjenjem';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Začasno zniža glasnost drugega zvoka med vsakim obvestilom';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Obveščaj med temi dejavnostmi';

  @override
  String get audioAnnouncementsByDistance => 'Razdalja';

  @override
  String get audioAnnouncementsByTime => 'Čas';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Vsakih $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Vsakih $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Zmanjšaj interval';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Povečaj interval';

  @override
  String get audioAnnouncementsPreview => 'Predvajaj vzorec';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Predogled napovedi v tej napravi ni na voljo';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Spremembe bodo veljale pri naslednjem snemanju.';

  @override
  String get recordingViewStats => 'Statistika';

  @override
  String get activitySplitCurrent => 'Trenutni odsek';

  @override
  String get activitySplitLast => 'Zadnji odsek';

  @override
  String get activityLap => 'Krog';

  @override
  String activityLapNumber(int number) {
    return 'Krog $number';
  }

  @override
  String get activityLapLast => 'Zadnji krog';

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
  String get activityLapsHeading => 'Krogi';

  @override
  String get recordingScreenSettingsTitle => 'Zaslon snemanja';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Kaj snemanje prikaže ob zagonu';

  @override
  String get recordingScreenSettingsDescription =>
      'Izberite pogled, s katerim se začne novo snemanje. Kadar koli lahko preklopite med statistiko in zemljevidom; preklop te nastavitve ne spremeni.';

  @override
  String get splitSettingsTitle => 'Odseki';

  @override
  String get splitSettingsSubtitle => 'Dolžina odseka za vsako dejavnost';

  @override
  String get splitSettingsDescription =>
      'Odseki so prikazani med snemanjem, obvestila pa se izgovorijo ob koncu vsakega odseka.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Priljubljene dejavnosti';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Dejavnosti, prikazane najprej';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Te štiri dejavnosti so prikazane najprej, ko izberete dejavnost, v aplikaciji in na uri. Druge so pod Več dejavnosti.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Priljubljena $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Obvestila se izgovorijo ob koncu vsakega odseka. Dolžino odseka nastavite v razdelku Odseki.';

  @override
  String get recordingViewMap => 'Zemljevid';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Razdalja $distance. Čas $duration. Krog: $lapMetric. Skupaj: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Ni tempa';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value na kilometer';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value na miljo';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Krog $lap. Čas $duration. Razdalja $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Za uvoz zdravstvenih podatkov se znova prijavite.';

  @override
  String get errorHealthDataImportFailed =>
      'Zdravstvenih podatkov ni bilo mogoče uvoziti. Poskusite znova.';

  @override
  String get errorHealthDataRefused => 'Strežnik te vrednosti ni sprejel.';

  @override
  String get errorHealthDataSourceLimit =>
      'V vašem računu so že zdravstveni podatki iz toliko aplikacij, kot jih strežnik največ sprejme. Podatkov iz nove aplikacije ni mogoče uvoziti.';

  @override
  String get healthDataTitle => 'Dnevni zdravstveni podatki';

  @override
  String get healthDataSettingsSubtitle =>
      'Uvozite korake, spanje, težo in vodo';

  @override
  String healthDataSetupIntro(String store) {
    return 'Izberite, kaj sme Endurain brati iz $store in poslati na vaš strežnik. Nič se ne pošlje, dokler ne začnete uvoza ali ne vklopite samodejnega uvoza.';
  }

  @override
  String get healthDataTotalPerDay => 'Skupaj na dan';

  @override
  String get healthDataSleepAndRecovery => 'Spanje in regeneracija';

  @override
  String get healthDataSleepDescription =>
      'Faze, srčni utrip, srčni utrip v mirovanju, HRV, kisik v krvi, dihanje in temperatura kože ponoči';

  @override
  String get healthDataWeightDescription =>
      'S telesno maščobo, če je izmerjena';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'S telesno maščobo in telesno vodo, če sta izmerjeni';

  @override
  String get healthDataHowFarBack => 'Kako daleč nazaj';

  @override
  String get healthDataRange90Days => 'Zadnjih 90 dni';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Podatki se pošljejo na $server. Endurain tukaj nikoli ne spreminja vaših podatkov v $store.';
  }

  @override
  String get healthDataContinue => 'Nadaljuj';

  @override
  String get healthDataAutoSubtitle =>
      'Ko se aplikacija odpre in, če je dovoljeno, v ozadju';

  @override
  String get healthDataWhatToImport => 'Kaj uvoziti';

  @override
  String get healthDataNothingSelected => 'Nič ni izbrano';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dni s koraki',
      few: 'Dnevi s koraki',
      two: 'Dneva s koraki',
      one: 'Dan s koraki',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noči spanja',
      few: 'Noči spanja',
      two: 'Noči spanja',
      one: 'Noč spanja',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Meritev teže',
      few: 'Meritve teže',
      two: 'Meritvi teže',
      one: 'Meritev teže',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dni z vnosom vode',
      few: 'Dnevi z vnosom vode',
      two: 'Dneva z vnosom vode',
      one: 'Dan z vnosom vode',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Še neuvoženo';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted korakov',
      few: '$formatted koraki',
      two: '$formatted koraka',
      one: '$formatted korak',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration spanja';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume vode';
  }

  @override
  String get healthDataImport => 'Uvozi';

  @override
  String healthDataImportFrom(String store) {
    return 'Uvozi iz $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uvozi $count dni',
      few: 'Uvozi $count dni',
      two: 'Uvozi $count dneva',
      one: 'Uvozi $count dan',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Uvažanje, dnevi: $done od $total';
  }

  @override
  String get healthDataStop => 'Ustavi';

  @override
  String get healthDataStopping => 'Ustavljanje…';

  @override
  String get healthDataUpToDate => 'Vse je uvoženo';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Zadnji uvoz: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Zadnji uvoz se ni dokončal';

  @override
  String get healthDataNoneFound =>
      'V teh dneh ni bilo najdenih zdravstvenih podatkov.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Dostop za Endurain je morda izklopljen. iOS aplikacijam ne pove, kdaj je izklopljen.';

  @override
  String get healthDataHowToChangeIos =>
      'Odprite aplikacijo Zdravje, tapnite svojo profilno sliko, nato Aplikacije in storitve ter izberite Endurain. Vklopite podatke, ki jih želite uvoziti.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Brez dovoljenja v Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect deli starejše dni samo, če dovolite »Dostop do preteklih podatkov«.';

  @override
  String get healthDataHistoryLimitIos =>
      'Starejši dnevi niso prikazani, ker sme Endurain brati samo vašo nedavno zgodovino v aplikaciji Zdravje. Če jih želite uvoziti, odprite aplikacijo Zdravje, tapnite svojo profilno sliko, nato Aplikacije in storitve, izberite Endurain in mu dovolite branje celotne zgodovine.';

  @override
  String healthDataServerLimit(String date) {
    return 'Vaš strežnik sprejema zdravstvene podatke od $date naprej.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Prikazani so dnevi od $date. Uvoz zajame celotno obdobje.';
  }

  @override
  String get healthDataImportedEmpty => 'Uvoženega še ni nič.';

  @override
  String get healthDataInstallDescription =>
      'Za uvoz zdravstvenih podatkov je potreben Health Connect. Za nadaljevanje ga namestite ali posodobite.';

  @override
  String get healthDataSignInTitle => 'Za uvoz se znova prijavite';

  @override
  String get healthDataSignInMessage =>
      'Vaš strežnik mora vedeti, katera aplikacija pošilja te podatke. Prijavili ste se, preden mu je Endurain to začel sporočati.';

  @override
  String get healthDataSignInKeepsData =>
      'Vaši posnetki in nastavitve ostanejo v tem telefonu.';

  @override
  String get healthDataSignInButton => 'Znova se prijavite';

  @override
  String healthDataFromTo(String from, String to) {
    return 'Od $from do $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Sprememba temperature kože';
}
