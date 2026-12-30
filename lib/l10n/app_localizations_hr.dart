// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Croatian (`hr`).
class AppLocalizationsHr extends AppLocalizations {
  AppLocalizationsHr([String locale = 'hr']) : super(locale);

  @override
  String get error => 'Pogreška';

  @override
  String get ok => 'U redu';

  @override
  String get cancel => 'Odustani';

  @override
  String get save => 'Spremi';

  @override
  String get back => 'Natrag';

  @override
  String get requiredField => 'Ovo je polje obavezno';

  @override
  String get invalidUrl => 'Unesite valjani URL';

  @override
  String get errorActivityUploadFailed => 'Aktivnost nije moguće prenijeti';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Aktivnost nije moguće prenijeti: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Format datoteke nije podržan';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Datoteka je oštećena ili se nije mogla pročitati';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'U datoteci nisu pronađene aktivnosti';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Nešto je pošlo po zlu prilikom uvoza aktivnosti. Pokušajte ponovno.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Pružatelj aktivnosti trenutačno nije dostupan. Pokušajte ponovno kasnije.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Prijenos aktivnosti još nije konfiguriran';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Privremenu datoteku aktivnosti nije moguće izbrisati';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Datoteku za prijenos aktivnosti nije moguće pripremiti';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Ovu lokalnu aktivnost nije moguće pronaći';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Lokalnu aktivnost nije moguće izbrisati';

  @override
  String get errorLocalDataDeleteFailed =>
      'Odjavljeni ste, ali neke lokalne podatke nije bilo moguće izbrisati';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Završite ili odbacite trenutačno snimanje prije brisanja lokalnih podataka';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Ove je podatke spremila novija verzija Enduraina. Ažurirajte aplikaciju da biste ih otvorili.';

  @override
  String get errorAccountDeletionAlreadyPending => 'Ovaj se račun već briše';

  @override
  String get errorAccountDeletionFailed =>
      'Račun nije moguće izbrisati. Pokušajte ponovno';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Vi ste jedini administrator ovog poslužitelja. Postavite drugog korisnika za administratora prije brisanja računa';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Podatke o vašem računu nije moguće učitati. Pokušajte ponovno';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Lozinka ili kôd nisu ispravni';

  @override
  String get errorActivityLocalGpxMissing =>
      'Lokalna datoteka aktivnosti nije dostupna';

  @override
  String get errorActivityLocalLoadFailed =>
      'Lokalne aktivnosti nije moguće učitati';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Ovu aktivnost nije moguće spremiti';

  @override
  String get errorActivityLocalSaveFailed =>
      'Aktivnost nije moguće spremiti lokalno';

  @override
  String get errorFetchProvidersFailed =>
      'Davatelje prijave nije moguće učitati';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Davatelje prijave nije moguće učitati: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Postavke poslužitelja nije moguće učitati';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Postavke poslužitelja nije moguće učitati: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Nije moguće pretvoriti trening u datoteku aktivnosti';

  @override
  String get errorHealthImportFailed => 'Nije moguće uvesti trening';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Nije moguće uvesti trening: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Pristup zdravstvenim podacima je odbijen';

  @override
  String get errorHealthUnavailable =>
      'Zdravstveni podaci nisu dostupni na ovom uređaju';

  @override
  String get errorHealthReadFailed =>
      'Nije moguće pročitati zdravstvene podatke';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Vaše zdravstvene podatke nije moguće učitati. Pokušajte ponovno.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Promjenu nije moguće spremiti. Pokušajte ponovno.';

  @override
  String get errorHealthEntryChanged =>
      'Ovo je u međuvremenu promijenjeno na drugom mjestu. Provjerite i ponovno spremite.';

  @override
  String get errorHealthEntryExists =>
      'Već imate vlastiti unos za ovaj dan. Ponovno spremite da biste ga promijenili.';

  @override
  String get errorHealthEntryInvalid =>
      'Poslužitelj nije prihvatio ove vrijednosti. Provjerite ih i pokušajte ponovno.';

  @override
  String get errorHealthFastOverlaps =>
      'Ovaj se post preklapa s drugim ili je drugi post još u tijeku.';

  @override
  String get errorHealthSaveFailed =>
      'Trening nije moguće spremiti u zdravstvene podatke';

  @override
  String get errorLoginError => 'Prijava nije uspjela';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Prijava nije uspjela: $details';
  }

  @override
  String get errorLoginFailed => 'Neuspješna prijava';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Neuspješna prijava: $details';
  }

  @override
  String get errorMfaVerificationError => 'MFA kôd nije moguće provjeriti';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'MFA kôd nije moguće provjeriti: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Provjera MFA nije uspjela';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Provjera MFA nije uspjela: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Od poslužitelja nije primljen ID sesije';

  @override
  String get errorMfaSessionMissing =>
      'Vaša sesija prijave je izgubljena. Prijavite se ponovno.';

  @override
  String get errorSsoCallbackFailed =>
      'Jedinstvenu prijavu (SSO) nije bilo moguće dovršiti. Pokušajte ponovno.';

  @override
  String get errorNotAuthenticated => 'Niste prijavljeni';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Verifikator prijave nije pronađen. Ponovno započnite prijavu.';

  @override
  String get errorServerUrlNotConfigured =>
      'URL poslužitelja nije konfiguriran';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Ovaj poslužitelj zahtijeva sigurnu (HTTPS) vezu';

  @override
  String get errorSessionExpired =>
      'Vaša je sesija istekla. Ponovno se prijavite.';

  @override
  String get errorSsoTokenExchangeError =>
      'Prijavu putem SSO-a nije moguće dovršiti';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Prijavu putem SSO-a nije moguće dovršiti: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Razmjena tokena nije uspjela';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Razmjena tokena nije uspjela: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Zahtjev je istekao. Provjerite vezu i pokušajte ponovno.';

  @override
  String get errorNetworkUnavailable =>
      'Poslužitelj nije dostupan. Provjerite vezu i adresu poslužitelja';

  @override
  String get errorSecureConnectionFailed =>
      'Nije moguće uspostaviti sigurnu vezu s poslužiteljem. Provjerite je li njegov certifikat valjan i pouzdan na ovom uređaju te jesu li datum i vrijeme uređaja točni.';

  @override
  String get errorServerUpgradeInProgress =>
      'Poslužitelj se nadograđuje. Pokušajte ponovno kasnije.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Ovaj poslužitelj koristi stariju verziju Enduraina. Aplikacija zahtijeva Endurain $minimumVersion ili noviji.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Nije moguće izbrisati iz sigurne pohrane. Pohrana uređaja možda nije dostupna.';

  @override
  String get errorSecureStorageReadFailed =>
      'Nije moguće čitati iz sigurne pohrane. Pohrana uređaja možda nije dostupna.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Nije moguće pisati u sigurnu pohranu. Pohrana uređaja možda nije dostupna.';

  @override
  String get errorSettingSaveFailed => 'Ovu postavku nije moguće spremiti';

  @override
  String get errorUnexpectedResponseFormat =>
      'Poslužitelj je vratio neočekivani odgovor';

  @override
  String get errorUnsupportedHttpMethod => 'Nepodržana HTTP metoda';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Nepodržana HTTP metoda: $details';
  }

  @override
  String get errorSignUpFailed => 'Račun nije moguće izraditi';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Račun nije moguće izraditi: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'E-poštu za potvrdu nije moguće ponovno poslati. Pokušajte ponovno kasnije.';

  @override
  String get errorSignUpUsernameTaken => 'To korisničko ime je već zauzeto';

  @override
  String get errorSignUpDisabled => 'Ovaj poslužitelj ne prima nove račune';

  @override
  String get errorSignUpStepUnsupported =>
      'Poslužitelj je na registraciju odgovorio korakom koji ova verzija aplikacije ne podržava. Ažurirajte aplikaciju i pokušajte ponovno.';

  @override
  String get errorLoginInvalidCredentials =>
      'Pogrešno korisničko ime ili lozinka. Ako ste se nedavno registrirali, vaš račun možda još čeka potvrdu e-pošte ili odobrenje administratora.';

  @override
  String get loginTitle => 'Prijava';

  @override
  String get login => 'Prijava';

  @override
  String get logout => 'Odjava';

  @override
  String get logoutConfirmTitle => 'Odjava';

  @override
  String get logoutConfirmMessage => 'Jeste li sigurni da se želite odjaviti?';

  @override
  String get legacyDataTitle => 'Aktivnosti od prije ažuriranja poslužitelja';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Na ovom uređaju postoje aktivnosti spremljene za račun na ovom poslužitelju od prije njegova ažuriranja. Jesu li vaše, $username? Ako jesu, one koje još čekaju bit će prenesene na vaš račun.';
  }

  @override
  String get legacyDataMessage =>
      'Na ovom uređaju postoje aktivnosti spremljene za račun na ovom poslužitelju od prije njegova ažuriranja. Pripadaju li računu s kojim ste se upravo prijavili? Ako da, one koje još čekaju bit će prenesene na njega.';

  @override
  String get legacyDataConfirm => 'Moje su';

  @override
  String get legacyDataDecline => 'Nisu moje';

  @override
  String get errorActivityUploadLimit =>
      'Poslužitelj ima previše vaših prijenosa u tijeku. Aplikacija će pokušati ponovno kasnije.';

  @override
  String get errorPasswordChangeFailed => 'Lozinku nije moguće promijeniti';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Lozinku nije moguće promijeniti: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Poslužitelj je zatražio korak prijave koji ova verzija aplikacije ne podržava. Ažurirajte aplikaciju i pokušajte ponovno.';

  @override
  String get errorSsoEmailMissing =>
      'Vaš pružatelj identiteta nije podijelio adresu e-pošte, koja je potrebna za izradu računa.';

  @override
  String get errorSsoEmailUnverified =>
      'Vaš pružatelj identiteta nije potvrdio vašu adresu e-pošte. Potvrdite je ondje i pokušajte ponovno.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Nijedan račun ne odgovara ovoj prijavi, a ovaj poslužitelj ne izrađuje račune automatski. Obratite se administratoru.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Račun već koristi ovu adresu e-pošte, ali ovaj pružatelj se ne može prijaviti u njega. Prijavite se na drugi način ili se obratite administratoru.';

  @override
  String get errorSsoApprovalPending =>
      'Vaš račun čeka odobrenje administratora.';

  @override
  String get errorSsoAccountDisabled =>
      'Ovaj račun je onemogućen. Obratite se administratoru.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Ovaj poslužitelj ne dopušta jedinstvenu prijavu iz ove aplikacije. Zamolite administratora da doda com.endurain.endurain:/auth/sso/callback u ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Vaš administrator zahtijeva provjeru u dva koraka. Postavite je u web-aplikaciji Endurain i pokušajte ponovno.';

  @override
  String get errorActivityFileTooLarge =>
      'Datoteka aktivnosti prevelika je za ovaj poslužitelj';

  @override
  String get errorActivityUnsupportedFileType =>
      'Ovaj poslužitelj ne prihvaća ovu vrstu datoteke aktivnosti';

  @override
  String get errorTooManyRequests =>
      'Previše pokušaja. Pričekajte trenutak i pokušajte ponovno.';

  @override
  String get passwordChangeTitle => 'Odaberite novu lozinku';

  @override
  String get passwordChangeMessage =>
      'Administrator vam je postavio lozinku. Odaberite novu da biste dovršili prijavu.';

  @override
  String get newPassword => 'Nova lozinka';

  @override
  String get confirmNewPassword => 'Potvrdite novu lozinku';

  @override
  String get passwordsDoNotMatch => 'Lozinke se ne podudaraju';

  @override
  String get changePassword => 'Promijeni lozinku';

  @override
  String get logoutServerFailedWarning =>
      'Odjava s poslužitelja nije uspjela, ali ste odjavljeni lokalno';

  @override
  String get logoutAndDeleteLocalData => 'Odjava i brisanje lokalnih podataka';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Aktivnosti, rute, uvezeni zdravstveni podaci i sesije sa sata spremljeni na ovom uređaju bit će izbrisani, uključujući aktivnosti koje još nisu prenesene. Ovo se ne može poništiti.';

  @override
  String get deleteAccount => 'Izbriši račun';

  @override
  String get deleteAccountWarning =>
      'Ovo trajno briše vaš Endurain račun i sve što poslužitelj čuva o njemu: aktivnosti, zdravstvene podatke, opremu i postavke. Brišu se i aktivnosti i zdravstveni uvozi pohranjeni na ovom uređaju.';

  @override
  String get deleteAccountInWebApp =>
      'Vaš se račun prijavljuje putem pružatelja identiteta, pa se brisanje potvrđuje novom prijavom u Endurain web aplikaciji. Otvorite web aplikaciju i izbrišite račun u njezinim sigurnosnim postavkama. Zatim ovdje upotrijebite „Odjava i brisanje lokalnih podataka“ za uklanjanje onoga što ovaj uređaj pohranjuje.';

  @override
  String get deleteAccountOpenWebApp => 'Otvori web aplikaciju';

  @override
  String get deleteAccountConfirmTitle => 'Izbrisati vaš račun?';

  @override
  String get deleteAccountConfirmMessage =>
      'Vaš račun i svi njegovi podaci bit će trajno izbrisani. Ovo se ne može poništiti.';

  @override
  String get deleteAccountDone => 'Vaš račun je izbrisan.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Prijavu putem SSO-a nije moguće otvoriti u sistemskom pregledniku';

  @override
  String ssoSignInWith(String provider) {
    return 'Prijava putem $provider';
  }

  @override
  String get ssoOrDivider => 'ILI';

  @override
  String get next => 'Dalje';

  @override
  String get username => 'Korisničko ime';

  @override
  String get usernameHint => 'Unesite svoje korisničko ime';

  @override
  String get password => 'Lozinka';

  @override
  String get passwordHint => 'Unesite svoju lozinku';

  @override
  String get showPassword => 'Prikaži lozinku';

  @override
  String get mfaTitle => 'Dvofaktorska autentifikacija';

  @override
  String get mfaCode => 'MFA kôd';

  @override
  String get mfaCodeHint => 'Unesite 6-znamenkasti kôd';

  @override
  String get mfaCodeRequired => 'Unesite MFA kôd';

  @override
  String get mfaBackupCode => 'Rezervni kôd';

  @override
  String get mfaBackupCodeHint =>
      'Unesite jedan od svojih rezervnih kôdova od 8 znakova';

  @override
  String get mfaUseBackupCode => 'Koristi rezervni kôd';

  @override
  String get mfaUseAuthenticatorCode =>
      'Koristi kôd iz aplikacije za autentifikaciju';

  @override
  String get verify => 'Provjeri';

  @override
  String get signUpLink => 'Nemate račun? Registrirajte se';

  @override
  String get signUpCreateAccount => 'Izradi račun';

  @override
  String get signUpName => 'Ime';

  @override
  String get signUpEmail => 'E-pošta';

  @override
  String get signUpConfirmPassword => 'Potvrdite lozinku';

  @override
  String get signUpPasswordFromEmail =>
      'Lozinku ćete odabrati putem poveznice koju ćemo vam poslati e-poštom.';

  @override
  String get signUpInvalidUsername =>
      'Koristite samo slova a–z bez dijakritičkih znakova, brojke, točke, crtice i podvlake';

  @override
  String get signUpInvalidEmail => 'Unesite valjanu adresu e-pošte';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Koristite barem $min znakova';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Provjerite e-poštu. Otvorite poveznicu koju smo poslali na $email kako biste potvrdili adresu i odabrali lozinku.';
  }

  @override
  String get signUpAwaitApproval =>
      'Račun je izrađen. Administrator ga mora odobriti prije nego što se možete prijaviti.';

  @override
  String get signUpReady => 'Račun je izrađen. Sada se možete prijaviti.';

  @override
  String get signUpBackToLogin => 'Natrag na prijavu';

  @override
  String get signUpResendVerification => 'Ponovno pošalji e-poštu za potvrdu';

  @override
  String get signUpResendSent =>
      'Ako ova adresa čeka potvrdu, nova poruka je na putu.';

  @override
  String get activityDiscard => 'Odbaci';

  @override
  String get activityDiscardConfirmMessage =>
      'Time će se izbrisati zabilježene točke ove aktivnosti.';

  @override
  String get activityDiscardConfirmTitle => 'Odbaciti aktivnost?';

  @override
  String get activityLocationPermissionDenied =>
      'Za snimanje aktivnosti potrebno je dopuštenje za lokaciju.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Dopuštenje za lokaciju je blokirano. Otvorite postavke da biste dopustili pristup lokaciji.';

  @override
  String get activityLocationPrecisionRequired =>
      'Za snimanje je potrebna precizna lokacija. Otvorite postavke da biste dopustili preciznu lokaciju.';

  @override
  String get activityLocationServiceDisabled =>
      'Lokacijske usluge su onemogućene.';

  @override
  String get activityLocationStreamFailed =>
      'Ažuriranja lokacije neočekivano su prestala.';

  @override
  String get activityGpxGenerationFailed =>
      'GPX datoteku aktivnosti nije moguće stvoriti.';

  @override
  String get activityLocalSaveFailed =>
      'Ovu aktivnost nije moguće spremiti na ovaj uređaj.';

  @override
  String get activityOpenSettings => 'Otvori postavke';

  @override
  String get activityPause => 'Pauziraj';

  @override
  String get activityRecordingEmpty => 'Nije zabilježena nijedna GPS točka.';

  @override
  String get activityRecordingFailed => 'Snimanje nije uspjelo.';

  @override
  String get activityResume => 'Nastavi';

  @override
  String get activityRetryUpload => 'Pokušaj prijenos ponovno';

  @override
  String get activityDone => 'Gotovo';

  @override
  String get activityViewHistory => 'Prikaži povijest';

  @override
  String get activityDeleteLocal => 'Izbriši lokalnu kopiju';

  @override
  String get activityExportFile => 'Podijeli datoteku aktivnosti';

  @override
  String get activityExportFileSubject => 'Aktivnost Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => 'Izbrisati lokalnu aktivnost?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Time se s ovog uređaja uklanjaju zapis lokalne aktivnosti i datoteka aktivnosti.';

  @override
  String get activityStart => 'Započni';

  @override
  String get activityTrackingNotificationTitle => 'Snimanje aktivnosti';

  @override
  String get activityTrackingNotificationText =>
      'Endurain prati vašu lokaciju kako bi snimio ovu aktivnost.';

  @override
  String get activityStatDistance => 'Udaljenost';

  @override
  String get activityStatDuration => 'Vrijeme';

  @override
  String get activityStatElapsedTime => 'Proteklo vrijeme';

  @override
  String get activityStatSpeed => 'Brzina';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Maks. brzina';

  @override
  String get activityStatElevationGain => 'Uspon';

  @override
  String get activityStatHeartRate => 'Puls';

  @override
  String get activityStatAvgHeartRate => 'Prosj. puls';

  @override
  String get activityStatPower => 'Snaga';

  @override
  String get activityStatAvgPower => 'Prosj. snaga';

  @override
  String get activityStatCadence => 'Kadenca';

  @override
  String get activityStatAvgCadence => 'Prosj. kadenca';

  @override
  String get activityStop => 'Zaustavi';

  @override
  String get activityStopAndSave => 'Zaustavi i spremi';

  @override
  String get activityStopConfirmMessage =>
      'Odaberite želite li zadržati ovo snimanje ili ga odbaciti.';

  @override
  String get activityStopConfirmTitle => 'Završiti aktivnost?';

  @override
  String get activityStopping => 'Zaustavljanje';

  @override
  String get activityTypeHike => 'Planinarenje';

  @override
  String get activityTypeLabel => 'Vrsta aktivnosti';

  @override
  String get activityTypeOther => 'Ostalo';

  @override
  String get activityTypeRide => 'Biciklizam';

  @override
  String get activityTypeRun => 'Trčanje';

  @override
  String get activityTypeWalk => 'Hodanje';

  @override
  String get activityTypeTrailRun => 'Trail trčanje';

  @override
  String get activityTypeTrackRun => 'Trčanje na stazi';

  @override
  String get activityTypeGravelRide => 'Gravel biciklizam';

  @override
  String get activityTypeMtbRide => 'Brdski biciklizam';

  @override
  String get activityTypeCommutingRide => 'Biciklizam do posla';

  @override
  String get activityTypeEbikeRide => 'Električni bicikl';

  @override
  String get activityTypeEbikeMountainRide => 'Električni brdski bicikl';

  @override
  String get activityTypeSnowShoeing => 'Hodanje na krpljama';

  @override
  String get activityTypeSailing => 'Jedrenje';

  @override
  String get activityTypeRowing => 'Veslanje';

  @override
  String get activityTypeKayaking => 'Kajak';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddling';

  @override
  String get activityTypeSurf => 'Surfanje';

  @override
  String get activityTypeWindsurf => 'Jedrenje na dasci';

  @override
  String get activityTypeOpenWaterSwimming => 'Plivanje na otvorenom';

  @override
  String get activityTypeAlpineSki => 'Alpsko skijanje';

  @override
  String get activityTypeNordicSki => 'Nordijsko skijanje';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Klizanje';

  @override
  String get activityTypeInlineSkating => 'Rolanje';

  @override
  String get activityTypeGroupRunning => 'Trčanje';

  @override
  String get activityTypeGroupCycling => 'Biciklizam';

  @override
  String get activityTypeGroupWalking => 'Hodanje i planinarenje';

  @override
  String get activityTypeGroupWater => 'Vodeni sportovi';

  @override
  String get activityTypeGroupWinter => 'Zimski sportovi';

  @override
  String get activityTypeMore => 'Više aktivnosti';

  @override
  String get activityUploadFailed => 'Prijenos nije uspio';

  @override
  String get activityUploadCleanupFailed =>
      'Preneseno, ali čišćenje nije uspjelo';

  @override
  String get activityUploadReady => 'Spremno za prijenos';

  @override
  String get activityUploadAwaitingSignIn =>
      'Spremljeno na ovom uređaju. Prenijet će se nakon prijave.';

  @override
  String get activityUploaded => 'Preneseno';

  @override
  String get activityUploading => 'Prijenos';

  @override
  String get activityUploadStatusPending => 'Na čekanju';

  @override
  String get activityUploadStatusUploaded => 'Preneseno';

  @override
  String get activityUploadStatusFailed => 'Neuspješno';

  @override
  String get activityHistoryTitle => 'Povijest aktivnosti';

  @override
  String get activityHistorySettingsSubtitle =>
      'Dovršene aktivnosti spremljene na ovom uređaju';

  @override
  String get activityRetainUploadedFiles =>
      'Zadrži prenesene datoteke aktivnosti';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Sprema dovršene datoteke aktivnosti u privatnu pohranu aplikacije nakon prijenosa.';

  @override
  String get activityAutoPauseTitle => 'Automatska pauza';

  @override
  String get activityAutoPauseSubtitle =>
      'Automatski pauzira kada prestanete s kretanjem';

  @override
  String get activityAutoPauseToggleLabel => 'Automatski pauziraj';

  @override
  String get activityAutoPauseToggleDescription =>
      'Snimanje se automatski pauzira kada prestanete s kretanjem, a nastavlja se čim se ponovno počnete kretati.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Odaberite koliko dugo bez kretanja treba pričekati prije pauze.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Aplikacija za Wear OS također koristi ovu postavku. Pauzira čim stanete, bez odgode. Automatska pauza radi samo za aktivnosti koje sat podržava. Trening koji je već u tijeku na satu zadržava postavku s kojom je započeo.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Aplikacija za Apple Watch također koristi ove postavke. Trening koji je već u tijeku na satu zadržava postavku s kojom je započeo.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekundi',
      few: '$seconds sekunde',
      one: '$seconds sekunda',
    );
    return '$_temp0';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Puls iz aplikacije Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Snima puls s uređaja kao što su AirPods Pro 3. Pokretanje snimanja tada završava trening koji je u tijeku u drugoj aplikaciji. Ne koristi se dok je povezan Bluetooth senzor pulsa.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Koristiti puls iz aplikacije Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Tako se snima puls s uređaja kao što su AirPods Pro 3. iOS to dopušta samo dok je u Endurainu trening u tijeku, a to završava trening u drugoj aplikaciji. To kasnije možete promijeniti u Postavke > Senzori.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Koristi puls';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Ne koristi';

  @override
  String get activityAutoPausedIndicator => 'Automatski pauzirano';

  @override
  String get activityPausedIndicator => 'Pauzirano';

  @override
  String get activityLiveActivityStale =>
      'Otvorite Endurain da biste nastavili snimanje';

  @override
  String get startCountdownSettingsTitle => 'Odbrojavanje prije početka';

  @override
  String get startCountdownSettingsSubtitle =>
      'Odbrojavaj prije početka snimanja';

  @override
  String get startCountdownToggleLabel => 'Odbrojavaj prije početka';

  @override
  String get startCountdownToggleDescription =>
      'Daje vam vremena da spremite telefon prije nego što snimanje počne.';

  @override
  String get startCountdownDurationHelperText =>
      'Odaberite koliko dugo traje odbrojavanje.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekundi',
      few: '$seconds sekunde',
      one: '$seconds sekunda',
    );
    return '$_temp0';
  }

  @override
  String get startCountdownVoiceLabel => 'Odbrojavaj naglas';

  @override
  String get startCountdownVoiceDescription =>
      'Naglas čita zadnje sekunde i javlja kada je snimanje počelo.';

  @override
  String get activityStartCountdownTitle => 'Snimanje počinje za';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Preostalo sekundi: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Počni odmah';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Snimanje je počelo';

  @override
  String get audioAnnouncementsAutoPaused => 'Snimanje pauzirano';

  @override
  String get audioAnnouncementsAutoResumed => 'Snimanje nastavljeno';

  @override
  String get activityHistoryEmpty =>
      'Nema dovršenih aktivnosti spremljenih na ovom uređaju.';

  @override
  String get activityHistoryLoadFailed =>
      'Lokalne aktivnosti nije moguće učitati.';

  @override
  String get activityHistoryRefresh => 'Osvježi';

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
    return 'Udaljenost: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Prijenos: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Učitaj više';

  @override
  String get activityHistoryDetailsTitle => 'Pojedinosti aktivnosti';

  @override
  String get activityHistoryDetailsMissing =>
      'Ova lokalna aktivnost više nije dostupna.';

  @override
  String get activityHistorySummary => 'Sažetak';

  @override
  String get activityHistoryActions => 'Radnje';

  @override
  String get activityHistoryType => 'Vrsta';

  @override
  String get activityHistoryStartedAt => 'Početak';

  @override
  String get activityHistoryEndedAt => 'Završetak';

  @override
  String get activityHistoryDurationLabel => 'Trajanje';

  @override
  String get activityHistoryDistanceLabel => 'Udaljenost';

  @override
  String get activityHistoryAverageSpeed => 'Prosječna brzina';

  @override
  String get activityHistoryPointCount => 'GPS točke';

  @override
  String get activityHistoryUploadStatusLabel => 'Prijenos';

  @override
  String get activityHistoryFileStatus => 'Datoteka aktivnosti';

  @override
  String get activityRouteMapSemanticsLabel => 'Karta rute aktivnosti';

  @override
  String get activityHistoryFileAvailable => 'Spremljeno na ovom uređaju';

  @override
  String get activityHistoryFileMissing => 'Nije dostupno na ovom uređaju';

  @override
  String get recordTab => 'Snimaj';

  @override
  String get myLocation => 'Moja lokacija';

  @override
  String get mapSemanticsLabel => 'Karta vaše lokacije i snimljene rute';

  @override
  String get settingsTab => 'Postavke';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® je registrirani žig čiji je nositelj João Vitória Silva';

  @override
  String get settingsScreen => 'Postavke';

  @override
  String get settingsSectionAccount => 'Račun';

  @override
  String get settingsSectionGeneral => 'Općenito';

  @override
  String get settingsSectionRecording => 'Snimanje';

  @override
  String get settingsSectionDevices => 'Uređaji i integracije';

  @override
  String get settingsSectionData => 'Podaci';

  @override
  String get settingsSectionPrivacySupport => 'Privatnost i podrška';

  @override
  String get deviceAccessTitle => 'Pristup uređaju';

  @override
  String get deviceAccessSubtitle =>
      'Upravljanje pristupom lokaciji i zdravstvenim podacima';

  @override
  String get deviceAccessLocationSection => 'Lokacija';

  @override
  String get deviceAccessHealthSection => 'Zdravstveni podaci';

  @override
  String get deviceAccessLocationTitle => 'Pristup lokaciji';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Pristup Bluetoothu';

  @override
  String get deviceAccessBluetoothAllowed => 'Dopušteno';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth je isključen';

  @override
  String get deviceAccessBluetoothBlocked => 'Blokirano u postavkama sustava';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Nije dopušteno';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Nije dostupno na ovom uređaju';

  @override
  String get deviceAccessChecking => 'Provjera pristupa...';

  @override
  String get deviceAccessLocationServicesOff => 'Usluge lokacije su isključene';

  @override
  String get deviceAccessLocationAlways => 'Dopušteno cijelo vrijeme';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Dopušteno tijekom korištenja aplikacije';

  @override
  String get deviceAccessLocationApproximate =>
      'Dopušteno, samo približna lokacija';

  @override
  String get deviceAccessLocationBlocked => 'Blokirano u postavkama sustava';

  @override
  String get deviceAccessLocationNotAllowed => 'Nije dopušteno';

  @override
  String get deviceAccessHealthUnavailable => 'Nije dostupno na ovom uređaju';

  @override
  String get deviceAccessHealthRequired => 'Potreban je Health Connect';

  @override
  String get deviceAccessHealthSetUp =>
      'Pristup zdravstvenim podacima postavljen';

  @override
  String get deviceAccessHealthNeedsAttention => 'Pristup zahtijeva pažnju';

  @override
  String get deviceAccessHealthNotAllowed => 'Nije dopušteno';

  @override
  String get language => 'Jezik';

  @override
  String get languageSystemDefault => 'Zadano prema sustavu';

  @override
  String get serverSettings => 'Poslužitelj';

  @override
  String get signInConnectServer => 'Prijava';

  @override
  String get signInConnectServerSubtitle =>
      'Snimajte izvanmrežno sada i sinkronizirajte aktivnosti kasnije';

  @override
  String get serverSettingsTitle => 'Postavke poslužitelja';

  @override
  String connectedToServer(String server) {
    return 'Povezano s poslužiteljem $server';
  }

  @override
  String get loggedIn => 'Prijavljeni';

  @override
  String get serverNotSecure => 'Nije sigurno (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Vaš Endurain poslužitelj treba ažurirati na verziju $minimumVersion ili noviju. Do tada aktivnosti ostaju na ovom telefonu i bit će prenesene nakon ažuriranja.';
  }

  @override
  String get serverSignInHintBanner =>
      'Aktivnosti se spremaju na ovaj telefon. Prijavite se na svoj Endurain poslužitelj da biste ih prenijeli.';

  @override
  String get serverSignInHintDismiss => 'Sakrij';

  @override
  String get notConfigured => 'Nije konfigurirano';

  @override
  String get notLoggedIn => 'Niste prijavljeni';

  @override
  String get serverUrl => 'URL poslužitelja';

  @override
  String get serverProtocol => 'Protokol';

  @override
  String get serverUrlHint => 'primjer.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Prijava na $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Nesigurna veza';

  @override
  String get warnHttpServerUrlMessage =>
      'Ovaj URL poslužitelja koristi obični HTTP. Vaši podaci za prijavu i podaci prenosit će se bez enkripcije. Nastavite samo ako razumijete i prihvaćate rizik.';

  @override
  String get warnHttpServerUrlConfirm => 'Ipak nastavi';

  @override
  String get tileServerUrl => 'URL poslužitelja pločica karte';

  @override
  String get mapTilesSettingsTitle => 'Pločice karte';

  @override
  String get mapTilesSettingsSubtitle =>
      'Poslužitelj pločica za crtanje karata';

  @override
  String get mapTilesSettingsNote =>
      'Vrijedi dok ste povezani s ovim poslužiteljem. Ponovnom prijavom zamjenjuje se postavkom pločica vašeg poslužitelja, ako je ima.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Postavka pločica karte nije se mogla učitati.';

  @override
  String get tryAgain => 'Pokušaj ponovno';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle =>
      'Drugačiji host poslužitelja pločica';

  @override
  String get tileServerHostWarningMessage =>
      'Host poslužitelja pločica razlikuje se od hosta vašeg Endurain poslužitelja. Pločice će se učitati s poslužitelja treće strane. Želite li nastaviti?';

  @override
  String get savedSuccessfully => 'Postavke su uspješno spremljene';

  @override
  String get diagnostics => 'Dijagnostika';

  @override
  String get diagnosticsSubtitle => 'Lokalni kontekst rušenja';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Pravila privatnosti';

  @override
  String get privacyPolicySubtitle => 'Kako Endurain postupa s vašim podacima';

  @override
  String get openLinkFailed => 'Poveznicu nije moguće otvoriti';

  @override
  String get diagnosticsTitle => 'Dijagnostika';

  @override
  String get diagnosticsCollection => 'Prikupljanje';

  @override
  String get diagnosticsEnable => 'Prikupljaj dijagnostiku';

  @override
  String get diagnosticsEnableSubtitle =>
      'Pohrani nedavne događaje i pogreške aplikacije na ovom uređaju';

  @override
  String get diagnosticsDisabled =>
      'Prikupljanje dijagnostike je isključeno. Uključite ga da biste počeli bilježiti događaje i pogreške aplikacije na ovom uređaju.';

  @override
  String get diagnosticsEmpty => 'Još nije zabilježena nijedna dijagnostika.';

  @override
  String get diagnosticsCopy => 'Kopiraj';

  @override
  String get diagnosticsCopied => 'Dijagnostika kopirana';

  @override
  String get diagnosticsClear => 'Očisti';

  @override
  String get diagnosticsCleared => 'Dijagnostika očišćena';

  @override
  String get diagnosticsSummary => 'Sažetak';

  @override
  String get diagnosticsLastUpdated => 'Zadnje ažurirano';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Događaji: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Pogreške: $count';
  }

  @override
  String get diagnosticsEvents => 'Događaji';

  @override
  String get diagnosticsNoEvents => 'Nema zabilježenih događaja';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Događaj: $event';
  }

  @override
  String get diagnosticsErrors => 'Pogreške';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Pogreška: $type';
  }

  @override
  String get diagnosticsActions => 'Radnje';

  @override
  String get diagnosticsRawReport => 'Neobrađeno izvješće';

  @override
  String get healthSyncSettingsTitle => 'Sinkronizacija zdravstvenih podataka';

  @override
  String get healthSyncSettingsSubtitle =>
      'Uvezite treninge sa svoje zdravstvene platforme';

  @override
  String get healthSyncScreenTitle => 'Sinkronizacija zdravstvenih podataka';

  @override
  String get healthAccessScreenTitle => 'Pristup zdravstvenim podacima';

  @override
  String get healthAccessSettingsSubtitle => 'Spremi snimke i uvezi treninge';

  @override
  String get healthAccessSaveSection => 'Spremanje';

  @override
  String get healthAccessImportSection => 'Uvoz';

  @override
  String get healthAccessImportSignedOut =>
      'Prijavite se na Endurain poslužitelj za uvoz treninga.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS ne govori aplikacijama smiju li čitati podatke iz Zdravlja. Ako pri uvozu nedostaju treninzi, provjerite Endurainov pristup čitanju u aplikaciji Zdravlje.';

  @override
  String get healthAccessHowToChange => 'Kako promijeniti pristup';

  @override
  String get healthAccessHowToChangeIos =>
      'Otvorite aplikaciju Zdravlje, dodirnite svoju profilnu sliku, zatim Aplikacije i usluge te odaberite Endurain. Uključite što Endurain smije dijeliti za spremanje vaših snimki i što smije čitati za uvoz vaših treninga.';

  @override
  String get healthAccessAllow => 'Dopusti pristup';

  @override
  String get healthAccessWorkouts => 'Treninzi';

  @override
  String get healthAccessWorkoutRoutes => 'Rute treninga';

  @override
  String get healthAccessHeartRate => 'Otkucaji srca';

  @override
  String get healthAccessDistance => 'Udaljenost';

  @override
  String get healthAccessEnergy => 'Potrošena energija';

  @override
  String get healthAccessAllowed => 'Dopušteno';

  @override
  String get healthAccessNeedsAttention => 'Zahtijeva pažnju';

  @override
  String get healthAccessManagedBySystem => 'Upravlja se u postavkama sustava';

  @override
  String get healthAccessBlockedTitle => 'Dopustite pristup u Health Connectu';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect prestaje pitati nakon što je pristup dvaput odbijen. Otvorite Health Connect kako biste Endurainu dopustili spremanje i čitanje treninga, ruta, udaljenosti i otkucaja srca.';

  @override
  String get healthAccessOpenHealthConnect => 'Otvori Health Connect';

  @override
  String get healthSyncAuthorize => 'Pokreni uvoz';

  @override
  String get healthSyncInstallProvider => 'Instaliraj Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Za sinkronizaciju treninga potreban je Health Connect. Instalirajte ga za nastavak.';

  @override
  String get healthSyncUnsupported =>
      'Sinkronizacija zdravstvenih podataka nije dostupna na ovom uređaju.';

  @override
  String get healthSyncSelectAll => 'Odaberi sve';

  @override
  String get healthSyncClearSelection => 'Poništi odabir';

  @override
  String healthSyncImportSelected(int count) {
    return 'Uvezi odabrane ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uvezeno je $count treninga.',
      few: 'Uvezena su $count treninga.',
      one: 'Uvezen je $count trening.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Bez GPS rute';

  @override
  String get healthSyncRouteWithheldLabel => 'Potreban je pristup ruti';

  @override
  String get healthSyncEmptyState =>
      'Nije pronađen nijedan trening u odabranom razdoblju.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Ako neki trening nedostaje, provjerite u aplikaciji Zdravlje ima li Endurain dopuštenje za čitanje treninga. iOS ne obavještava Endurain kada je taj pristup isključen.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Neki se treninzi ne mogu uvesti dok se ne odobri pristup rutama vježbanja. Otvorite Health Connect → Dopuštenja i dopustite rute vježbanja za Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Treninzi na otvorenom bez GPS rute prenose se bez karte. Ako aplikacija Zdravlje prikazuje rutu za neki od njih, u aplikaciji Zdravlje otvorite svoj profil, zatim Aplikacije i usluge, odaberite Endurain i uključite Rute treninga.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Neki stariji treninzi možda nedostaju. Ako ne dopustite „Pristup prošlim podacima”, Health Connect dijeli samo treninge od 30 dana prije nego što ste Endurainu prvi put dali pristup.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Stariji treninzi nisu prikazani jer Endurain smije čitati samo vašu nedavnu povijest u aplikaciji Zdravlje. Da biste ih uvezli, otvorite aplikaciju Zdravlje, dodirnite svoju profilnu sliku, zatim Aplikacije i usluge, odaberite Endurain i dopustite mu čitanje cijele povijesti.';

  @override
  String get healthSyncReviewAccess => 'Pregledaj pristup';

  @override
  String get healthSyncAutoSyncTitle => 'Uvezi automatski';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Nove treninge, kada se aplikacija otvori i, ako je dopušteno, u pozadini.';

  @override
  String get healthSyncStopImporting => 'Prekini uvoz';

  @override
  String get healthSyncStopImportingTitle => 'Prekinuti uvoz treninga?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automatski uvoz se isključuje i ovaj telefon zaboravlja koje je treninge uvezao za ovaj poslužitelj. Uvezene aktivnosti ostaju u vašoj povijesti, a Endurain zadržava pristup zdravstvenim podacima.';

  @override
  String get healthSyncBadgeNonImportable => 'Nije moguće uvesti';

  @override
  String get healthSaveToggleLabel => 'Spremi snimke';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Svaki trening snimljen na ovom iPhoneu dodaje se u Apple Health, s rutom, udaljenošću i otkucajima srca. Apple Watch sam sprema svoje treninge.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Svaki trening snimljen na ovom telefonu ili na satu s Wear OS-om dodaje se u Health Connect, s rutom, udaljenošću i otkucajima srca.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain nema dopuštenje za spremanje treninga.';

  @override
  String get healthSyncViewAvailable => 'Dostupno';

  @override
  String get healthSyncViewImported => 'Uvezeno';

  @override
  String get healthSyncDateRange => 'Razdoblje treninga';

  @override
  String get healthSyncRange30Days => 'Zadnjih 30 dana';

  @override
  String get healthSyncRange3Months => 'Zadnja 3 mjeseca';

  @override
  String get healthSyncRange6Months => 'Zadnjih 6 mjeseci';

  @override
  String get healthSyncRangeYear => 'Zadnja godina';

  @override
  String get healthSyncRangeAll => 'Cijela povijest';

  @override
  String get healthSyncRangeCustom => 'Prilagođeno razdoblje';

  @override
  String get healthSyncImportedEmpty => 'Nema uvezenih treninga za ovu vezu.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Uvezeno: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Vrati';

  @override
  String get healthTab => 'Zdravlje';

  @override
  String get healthGroupRecovery => 'Oporavak';

  @override
  String get healthGroupBody => 'Tijelo';

  @override
  String get healthGroupHabits => 'Dnevne navike';

  @override
  String get healthMetricSleep => 'San';

  @override
  String get healthMetricRestingHeartRate => 'Puls u mirovanju';

  @override
  String get healthMetricOvernightHrv => 'Noćni HRV';

  @override
  String get healthMetricSkinTemperature => 'Temperatura kože';

  @override
  String get healthMetricWeight => 'Težina';

  @override
  String get healthMetricSteps => 'Koraci';

  @override
  String get healthMetricWater => 'Voda';

  @override
  String get healthMetricFasting => 'Post';

  @override
  String get healthMetricBowelMovements => 'Pražnjenje crijeva';

  @override
  String get healthFromBaseline => 'U odnosu na vašu uobičajenu vrijednost';

  @override
  String get healthNoDataToday => 'Danas nema podataka';

  @override
  String get healthNoDataYet => 'Još nema podataka';

  @override
  String healthTarget(String value) {
    return 'Cilj: $value';
  }

  @override
  String get healthNoTarget => 'Nema cilja';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent od $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Danas';

  @override
  String get healthYesterday => 'Jučer';

  @override
  String healthCountToday(String count) {
    return 'Danas: $count';
  }

  @override
  String get healthLastFast => 'Posljednji post';

  @override
  String get healthNotFasting => 'Bez posta';

  @override
  String get healthRangeWeek => '7 dana';

  @override
  String get healthRangeMonth => '30 dana';

  @override
  String get healthRangeQuarter => '90 dana';

  @override
  String get healthRangeYear => 'Godina';

  @override
  String get healthRangeAll => 'Sve';

  @override
  String healthAveragePerDay(String period) {
    return 'Dnevni prosjek, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Prosjek, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Najnovije, $day';
  }

  @override
  String get healthBestDay => 'Najbolji dan';

  @override
  String get healthBestWeek => 'Najbolji tjedan';

  @override
  String get healthBestMonth => 'Najbolji mjesec';

  @override
  String get healthLongestNight => 'Najdulja noć';

  @override
  String get healthLowest => 'Najniže';

  @override
  String get healthHighest => 'Najviše';

  @override
  String get healthDaysOnTarget => 'Dani s ostvarenim ciljem';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count od $total';
  }

  @override
  String get healthWeightChange => 'Promjena';

  @override
  String get healthBodyFat => 'Tjelesna mast';

  @override
  String get healthDays => 'Dani';

  @override
  String get healthNights => 'Noći';

  @override
  String get healthEntries => 'Unosi';

  @override
  String get healthFasts => 'Postovi';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dodatnih izvora',
      few: '$count dodatna izvora',
      one: '$count dodatni izvor',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Uneseno u Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin putem aplikacije $app';
  }

  @override
  String get healthSourceUnnamed => 'Izvor bez naziva';

  @override
  String get healthWeeklyAverages =>
      'Svaka točka prosječan je dan jednog tjedna.';

  @override
  String get healthMonthlyAverages =>
      'Svaka točka prosječan je dan jednog mjeseca.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vaš poslužitelj prikazuje zdravstvene podatke za posljednjih $count dana.',
      few:
          'Vaš poslužitelj prikazuje zdravstvene podatke za posljednja $count dana.',
      one:
          'Vaš poslužitelj prikazuje zdravstvene podatke za posljednji $count dan.',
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
    return '$metric, $period. Prosjek $average, najniže $lowest, najviše $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, nedavni trend';
  }

  @override
  String get healthNoRecords => 'Nema zapisa u ovom razdoblju';

  @override
  String get healthGuestTitle => 'Vaši zdravstveni podaci na jednom mjestu';

  @override
  String get healthGuestMessage =>
      'Prijavite se na Endurain poslužitelj da biste vidjeli svoj san, težinu, korake i još mnogo toga.';

  @override
  String get healthServerTooOldTitle => 'Ažurirajte svoj poslužitelj';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Vaši zdravstveni podaci prikazat će se ovdje kada poslužitelj bude ažuriran. Na njemu je Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Još nema zdravstvenih podataka';

  @override
  String get healthLoadFailedTitle =>
      'Vaše zdravstvene podatke nije moguće učitati';

  @override
  String get healthRefreshFailed =>
      'Osvježavanje nije uspjelo. Ove su vrijednosti od ranije.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Spavanje, od $start do $end';
  }

  @override
  String get healthAsleep => 'Spavanje';

  @override
  String healthSleepScore(String score) {
    return 'Ocjena: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Ocjena: $score, izračunao Endurain';
  }

  @override
  String get healthStageAwake => 'Budnost';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Lagani';

  @override
  String get healthStageDeep => 'Duboki';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puta',
      few: '$count puta',
      one: '$count put',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Faze sna, od $start do $end';
  }

  @override
  String get healthDuringTheNight => 'Tijekom noći';

  @override
  String get healthHeartRate => 'Puls';

  @override
  String get healthBloodOxygen => 'Kisik u krvi';

  @override
  String get healthBreathing => 'Disanje';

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
    return 'Najniže: $value';
  }

  @override
  String get healthHrvBalanced => 'Uravnoteženo';

  @override
  String get healthHrvUnbalanced => 'Neuravnoteženo';

  @override
  String get healthHrvLow => 'Nisko';

  @override
  String get healthHrvPoor => 'Loše';

  @override
  String get healthFastInProgress => 'Post u tijeku';

  @override
  String healthFastStarted(String time) {
    return 'Početak: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Cilj dosežete: $time';
  }

  @override
  String get healthFastTargetReached => 'Cilj dosegnut';

  @override
  String get healthFastTotal => 'Postovi';

  @override
  String get healthFastStreak => 'Trenutni niz';

  @override
  String get healthFastLongestStreak => 'Najduži niz';

  @override
  String get healthFastAverage => 'Prosječno trajanje';

  @override
  String get healthFastTime => 'Ukupno vrijeme';

  @override
  String get healthFastCompletion => 'Dovršeni';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dana',
      few: '$count dana',
      one: '$count dan',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Jedan obrok dnevno';

  @override
  String get healthFastCustom => 'Prilagođeno';

  @override
  String get healthFastStatusInProgress => 'U tijeku';

  @override
  String get healthFastStatusCompleted => 'Dovršeno';

  @override
  String get healthFastStatusBroken => 'Prekinuto';

  @override
  String get healthFastStatusCancelled => 'Otkazano';

  @override
  String get healthFastsEmpty => 'Još nema postova';

  @override
  String healthBristolType(String type) {
    return 'Bristolski tip $type';
  }

  @override
  String get healthStoolBrown => 'Smeđa';

  @override
  String get healthStoolDarkBrown => 'Tamnosmeđa';

  @override
  String get healthStoolLightBrown => 'Svijetlosmeđa';

  @override
  String get healthStoolYellow => 'Žuta';

  @override
  String get healthStoolGreen => 'Zelena';

  @override
  String get healthStoolBlack => 'Crna';

  @override
  String get healthStoolRed => 'Crvena';

  @override
  String get healthStoolWhite => 'Bijela';

  @override
  String healthWaterOwnNow(String value) {
    return 'Dosad $value';
  }

  @override
  String get healthAddComposition => 'Dodaj tjelesni sastav';

  @override
  String get healthAddStages => 'Dodaj faze sna';

  @override
  String get healthEnterTotal => 'Unesi ukupnu količinu';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'To je u budućnosti.';

  @override
  String get healthWaterTotal => 'Ukupno za dan';

  @override
  String get healthFastLength => 'Trajanje';

  @override
  String get healthOrderUnsavedTitle => 'Odbaciti novi redoslijed?';

  @override
  String get healthOrderUnsavedMessage => 'Još ga niste spremili.';

  @override
  String get healthLogTitle => 'Što želite zabilježiti?';

  @override
  String get healthLogEntry => 'Dodaj unos';

  @override
  String healthLogMetric(String metric) {
    return 'Zabilježi: $metric';
  }

  @override
  String get healthEditEntry => 'Uredi unos';

  @override
  String get healthDeleteEntry => 'Izbriši unos';

  @override
  String get healthDeleteTitle => 'Izbrisati ovaj unos?';

  @override
  String get healthDeleteMessage =>
      'Bit će izbrisan s vašeg poslužitelja. Ovo se ne može poništiti.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Briše se s vašeg poslužitelja, ali ne iz izvora $source. Ovo se ne može poništiti.';
  }

  @override
  String get healthDelete => 'Izbriši';

  @override
  String get healthDay => 'Dan';

  @override
  String get healthWokeUpOn => 'Dan buđenja';

  @override
  String get healthEmptyMessage =>
      'Dodajte svoj prvi unos ili uvezite ono što vaš telefon već ima.';

  @override
  String healthSaveValue(String value) {
    return 'Spremi $value';
  }

  @override
  String get healthFieldRequired => 'Unesite vrijednost.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Unesite vrijednost od $lowest do $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Sprema se kao vaš vlastiti unos. Endurain ga tada koristi umjesto izvora $source, osim ako izvor $source stavite na prvo mjesto u redoslijedu izvora.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Dosad $value, izvor: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Tjelesna voda';

  @override
  String get healthMuscleMass => 'Mišićna masa';

  @override
  String get healthBoneMass => 'Koštana masa';

  @override
  String get healthFellAsleep => 'Usnivanje';

  @override
  String get healthWokeUp => 'Buđenje';

  @override
  String get healthTimeAsleep => 'Vrijeme spavanja';

  @override
  String get healthHours => 'Sati';

  @override
  String get healthMinutes => 'Minute';

  @override
  String get healthSleepTooLong => 'To je dulje od noći.';

  @override
  String get healthStagesTooLong =>
      'Duboki, lagani i REM san zajedno traju dulje od vremena spavanja.';

  @override
  String get healthNotSet => 'Nije postavljeno';

  @override
  String get healthDateTime => 'Datum i vrijeme';

  @override
  String get healthStoolType => 'Bristolski tip stolice';

  @override
  String get healthBristol1 => '1. Odvojene tvrde grudice';

  @override
  String get healthBristol2 => '2. Kobasičasta i grudasta';

  @override
  String get healthBristol3 => '3. Kobasičasta s pukotinama';

  @override
  String get healthBristol4 => '4. Kobasičasta, glatka i mekana';

  @override
  String get healthBristol5 => '5. Mekani komadići jasnih rubova';

  @override
  String get healthBristol6 => '6. Kašasta, s neravnim rubovima';

  @override
  String get healthBristol7 => '7. Tekuća';

  @override
  String get healthStoolColor => 'Boja';

  @override
  String get healthNotes => 'Bilješke';

  @override
  String get healthStartFast => 'Započni post';

  @override
  String get healthEditFast => 'Uredi post';

  @override
  String get healthFastType => 'Vrsta posta';

  @override
  String get healthFastStart => 'Početak';

  @override
  String get healthFastEnd => 'Završetak';

  @override
  String get healthFastResult => 'Ishod';

  @override
  String get healthFastEndBeforeStart => 'Završetak mora biti nakon početka.';

  @override
  String get healthCompleteFast => 'Dovrši post';

  @override
  String get healthBreakFast => 'Završi ranije';

  @override
  String get healthBreakFastTitle => 'Završiti ovaj post ranije?';

  @override
  String get healthBreakFastMessage =>
      'Završava sada i sprema se kao prekinut.';

  @override
  String get healthCancelFast => 'Otkaži post';

  @override
  String get healthCancelFastTitle => 'Otkazati ovaj post?';

  @override
  String get healthCancelFastMessage =>
      'Završava sada i sprema se kao otkazan.';

  @override
  String get healthKeepFasting => 'Nastavi post';

  @override
  String get healthSetTarget => 'Postavi cilj';

  @override
  String healthTargetTitle(String metric) {
    return 'Cilj: $metric';
  }

  @override
  String get healthTargetPerDay => 'Po danu';

  @override
  String get healthTargetHint => 'Ostavite prazno ako ne želite cilj.';

  @override
  String get healthUsed => 'Koristi se';

  @override
  String get healthDaySourcesNote =>
      'Endurain koristi prvi izvor u vašem redoslijedu koji ima vrijednost.';

  @override
  String get healthChangeOrder => 'Promijeni redoslijed izvora';

  @override
  String get healthSources => 'Izvori';

  @override
  String get healthSourcesSubtitle =>
      'Odakle dolaze vaši podaci i što se koristi prvo';

  @override
  String get healthSourcesOrderNote =>
      'Kada dan ima više vrijednosti, koristi se prvi izvor s ovog popisa koji ima vrijednost. To vrijedi i za prošle dane.';

  @override
  String get healthSaveOrder => 'Spremi redoslijed';

  @override
  String get healthOrderSaved => 'Redoslijed je spremljen.';

  @override
  String get healthYourSources => 'Vaši izvori';

  @override
  String healthSourceSince(String date) {
    return 'Od: $date';
  }

  @override
  String get healthRenameSource => 'Preimenuj izvor';

  @override
  String get healthSourceName => 'Naziv';

  @override
  String get healthSourceNameHint =>
      'Ostavite prazno za korištenje naziva same aplikacije.';

  @override
  String get sensorsTitle => 'Senzori';

  @override
  String get sensorsSettingsSubtitle => 'Mjerači pulsa i drugi vanjski senzori';

  @override
  String get sensorsHeartRateSection => 'Puls';

  @override
  String get sensorsHeartRateHelp =>
      'Uparite Bluetooth mjerač pulsa da biste vidjeli svoj puls uživo.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth je isključen. Uključite ga za povezivanje senzora.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Dopustite pristup Bluetoothu za povezivanje senzora.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Ovaj uređaj ne podržava Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Traži senzore';

  @override
  String get sensorsScanning => 'Traženje…';

  @override
  String get sensorsStopScan => 'Zaustavi';

  @override
  String get sensorsNoDevices => 'Još nema pronađenih senzora pulsa.';

  @override
  String get sensorsAvailableSection => 'Dostupni senzori';

  @override
  String get sensorsSavedSection => 'Spremljeni senzor';

  @override
  String get sensorsConnect => 'Poveži';

  @override
  String get sensorsConnecting => 'Povezivanje…';

  @override
  String get sensorsConnected => 'Povezano';

  @override
  String get sensorsDisconnect => 'Prekini vezu';

  @override
  String get sensorsForget => 'Zaboravi';

  @override
  String get sensorsConnectionFailed =>
      'Povezivanje nije uspjelo. Pokušajte ponovno.';

  @override
  String get sensorsPermissionRequired =>
      'Za pronalazak senzora potrebna je dozvola za Bluetooth.';

  @override
  String get sensorsUnknownDevice => 'Nepoznat senzor';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Snaga';

  @override
  String get sensorsPowerHelp =>
      'Uparite Bluetooth mjerač snage da biste vidjeli svoju snagu uživo.';

  @override
  String get sensorsNoPowerDevices => 'Još nema pronađenih mjerača snage.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadenca';

  @override
  String get sensorsCadenceHelp =>
      'Uparite Bluetooth senzor kadence da biste vidjeli svoju kadencu uživo.';

  @override
  String get sensorsNoCadenceDevices => 'Još nema pronađenih senzora kadence.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Udaljeno prijavljivanje rušenja';

  @override
  String get diagnosticsRemoteEnable => 'Šalji izvješća o rušenju';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Šalji izvješća o rušenjima i pogreškama na dijagnostički poslužitelj. Neovisno je o lokalnoj dijagnostici; možete uključiti oboje, jedno ili ništa.';

  @override
  String get diagnosticsRemoteActive => 'Izvješća o rušenju se šalju';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Udaljeno prijavljivanje rušenja nije dostupno u ovoj verziji.';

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
  String get unitsTitle => 'Jedinice';

  @override
  String get unitsSubtitle => 'Jedinice udaljenosti, brzine, visine i težine';

  @override
  String get unitsSystemDefault => 'Prati regiju uređaja';

  @override
  String get unitsMetric => 'Metričke (km, kg)';

  @override
  String get unitsImperial => 'Imperijalne (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Poslužitelj je pokušao preusmjeriti na nesigurnu vezu. Zahtjev je blokiran radi zaštite vaših vjerodajnica.';

  @override
  String get errorTooManyRedirects =>
      'Poslužitelj je preusmjeravao previše puta. Provjerite adresu poslužitelja.';

  @override
  String get audioAnnouncementsTitle => 'Govorne najave';

  @override
  String get audioAnnouncementsSubtitle =>
      'Govorne obavijesti o udaljenosti, vremenu, tempu ili brzini';

  @override
  String get audioAnnouncementsMasterSwitch => 'Najavi napredak aktivnosti';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Izgovara vašu udaljenost, vrijeme, tempo ili brzinu tijekom snimanja';

  @override
  String get audioAnnouncementsDuckSwitch => 'Utišaj drugi zvuk tijekom govora';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Privremeno smanjuje glasnoću drugog zvuka tijekom svake najave';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Obavijesti tijekom ovih aktivnosti';

  @override
  String get audioAnnouncementsByDistance => 'Udaljenost';

  @override
  String get audioAnnouncementsByTime => 'Vrijeme';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Svakih $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Svakih $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Smanji interval';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Povećaj interval';

  @override
  String get audioAnnouncementsPreview => 'Poslušaj primjer';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Primjer najave nije dostupan na ovom uređaju';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Promjene se primjenjuju na sljedeće snimanje.';

  @override
  String get recordingViewStats => 'Statistika';

  @override
  String get activitySplitCurrent => 'Trenutačni split';

  @override
  String get activitySplitLast => 'Zadnji split';

  @override
  String get activityLap => 'Krug';

  @override
  String activityLapNumber(int number) {
    return 'Krug $number';
  }

  @override
  String get activityLapLast => 'Zadnji krug';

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
  String get activityLapsHeading => 'Krugovi';

  @override
  String get recordingScreenSettingsTitle => 'Zaslon snimanja';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Što snimanje prikazuje pri pokretanju';

  @override
  String get recordingScreenSettingsDescription =>
      'Odaberite prikaz kojim počinje novo snimanje. U svakom trenutku možete prebacivati između statistike i karte; prebacivanje ne mijenja ovu postavku.';

  @override
  String get splitSettingsTitle => 'Splitovi';

  @override
  String get splitSettingsSubtitle => 'Duljina splita za svaku aktivnost';

  @override
  String get splitSettingsDescription =>
      'Splitovi se prikazuju tijekom snimanja, a obavijesti se izgovaraju na kraju svakog splita.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Omiljene aktivnosti';

  @override
  String get favoriteActivitiesSettingsSubtitle => 'Aktivnosti prikazane prve';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Ove četiri aktivnosti prikazuju se prve kada odabirete aktivnost, u aplikaciji i na satu. Ostale su pod Više aktivnosti.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Omiljena $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Obavijesti se izgovaraju na kraju svakog splita. Duljinu splita postavite u Splitovi.';

  @override
  String get recordingViewMap => 'Karta';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Udaljenost $distance. Vrijeme $duration. Krug: $lapMetric. Ukupno: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Nema tempa';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value po kilometru';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value po milji';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Krug $lap. Vrijeme $duration. Udaljenost $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Ponovno se prijavite da biste uvezli svoje zdravstvene podatke.';

  @override
  String get errorHealthDataImportFailed =>
      'Vaše zdravstvene podatke nije moguće uvesti. Pokušajte ponovno.';

  @override
  String get errorHealthDataRefused =>
      'Poslužitelj nije prihvatio ovu vrijednost.';

  @override
  String get errorHealthDataSourceLimit =>
      'Vaš račun već ima zdravstvene podatke iz najvećeg broja aplikacija koji poslužitelj prihvaća. Podatke iz nove aplikacije nije moguće uvesti.';

  @override
  String get healthDataTitle => 'Dnevni zdravstveni podaci';

  @override
  String get healthDataSettingsSubtitle => 'Uvoz koraka, sna, težine i vode';

  @override
  String healthDataSetupIntro(String store) {
    return 'Odaberite što Endurain smije čitati iz aplikacije $store i slati na vaš poslužitelj. Ništa se ne šalje dok ne pokrenete uvoz ili ne uključite automatski uvoz.';
  }

  @override
  String get healthDataTotalPerDay => 'Ukupno po danu';

  @override
  String get healthDataSleepAndRecovery => 'San i oporavak';

  @override
  String get healthDataSleepDescription =>
      'Faze, puls, puls u mirovanju, HRV, kisik u krvi, disanje i temperatura kože tijekom noći';

  @override
  String get healthDataWeightDescription =>
      'S tjelesnom masti, ako je izmjerena';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'S tjelesnom masti i tjelesnom vodom, ako su izmjerene';

  @override
  String get healthDataHowFarBack => 'Koliko unatrag';

  @override
  String get healthDataRange90Days => 'Posljednjih 90 dana';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Šalje se na $server. Endurain ovdje nikada ne mijenja vaše podatke u aplikaciji $store.';
  }

  @override
  String get healthDataContinue => 'Nastavi';

  @override
  String get healthDataAutoSubtitle =>
      'Kada se aplikacija otvori i, ako je dopušteno, u pozadini';

  @override
  String get healthDataWhatToImport => 'Što uvesti';

  @override
  String get healthDataNothingSelected => 'Ništa nije odabrano';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dana s koracima',
      few: 'Dana s koracima',
      one: 'Dan s koracima',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noći sna',
      few: 'Noći sna',
      one: 'Noć sna',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mjerenja težine',
      few: 'Mjerenja težine',
      one: 'Mjerenje težine',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dana s vodom',
      few: 'Dana s vodom',
      one: 'Dan s vodom',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Još nije uvezeno';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted koraka',
      few: '$formatted koraka',
      one: '$formatted korak',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration sna';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume vode';
  }

  @override
  String get healthDataImport => 'Uvezi';

  @override
  String healthDataImportFrom(String store) {
    return 'Uvezi iz aplikacije $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uvezi $count dana',
      few: 'Uvezi $count dana',
      one: 'Uvezi $count dan',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Uvoz: $done od $total dana';
  }

  @override
  String get healthDataStop => 'Zaustavi';

  @override
  String get healthDataStopping => 'Zaustavljanje…';

  @override
  String get healthDataUpToDate => 'Ažurno';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Posljednji uvoz: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Posljednji uvoz nije dovršen';

  @override
  String get healthDataNoneFound =>
      'Za ove dane nisu pronađeni zdravstveni podaci.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Endurainov pristup možda je isključen. iOS to ne govori aplikacijama.';

  @override
  String get healthDataHowToChangeIos =>
      'Otvorite aplikaciju Zdravlje, dodirnite svoju profilnu sliku, zatim Aplikacije i usluge te odaberite Endurain. Uključite podatke koje želite uvesti.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Nije dopušteno u Health Connectu: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect dijeli starije dane samo ako dopustite „Pristup prošlim podacima”.';

  @override
  String get healthDataHistoryLimitIos =>
      'Stariji dani nisu prikazani jer Endurain smije čitati samo vašu nedavnu povijest u aplikaciji Zdravlje. Da biste ih uvezli, otvorite aplikaciju Zdravlje, dodirnite svoju profilnu sliku, zatim Aplikacije i usluge, odaberite Endurain i dopustite mu čitanje cijele povijesti.';

  @override
  String healthDataServerLimit(String date) {
    return 'Od $date nadalje vaš poslužitelj prima zdravstvene podatke.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Prikazani su dani od $date do danas. Uvoz obuhvaća cijelo razdoblje.';
  }

  @override
  String get healthDataImportedEmpty => 'Još ništa nije uvezeno.';

  @override
  String get healthDataInstallDescription =>
      'Za uvoz zdravstvenih podataka potreban je Health Connect. Instalirajte ga ili ažurirajte za nastavak.';

  @override
  String get healthDataSignInTitle => 'Za uvoz se ponovno prijavite';

  @override
  String get healthDataSignInMessage =>
      'Vaš poslužitelj mora znati koja aplikacija šalje ove podatke. Prijavili ste se prije nego što mu je Endurain to počeo javljati.';

  @override
  String get healthDataSignInKeepsData =>
      'Vaše snimke i postavke ostaju na ovom telefonu.';

  @override
  String get healthDataSignInButton => 'Ponovna prijava';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Promjena temperature kože';
}
