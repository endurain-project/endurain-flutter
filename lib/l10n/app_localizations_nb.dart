// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get error => 'Feil';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Avbryt';

  @override
  String get save => 'Lagre';

  @override
  String get back => 'Tilbake';

  @override
  String get requiredField => 'Dette feltet er påkrevd';

  @override
  String get invalidUrl => 'Skriv inn en gyldig URL';

  @override
  String get errorActivityUploadFailed => 'Kunne ikke laste opp aktiviteten';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Kunne ikke laste opp aktiviteten: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Filformatet støttes ikke';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Filen er ødelagt eller kunne ikke leses';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Fant ingen aktiviteter i filen';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Noe gikk galt under importen av aktiviteten. Prøv igjen.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Aktivitetsleverandøren er ikke tilgjengelig akkurat nå. Prøv igjen senere.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Opplasting av aktiviteter er ikke konfigurert ennå';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Kunne ikke slette den midlertidige aktivitetsfilen';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Kunne ikke forberede filen for opplasting av aktiviteten';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Fant ikke denne lokale aktiviteten';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Kunne ikke slette den lokale aktiviteten';

  @override
  String get errorLocalDataDeleteFailed =>
      'Logget ut, men noen lokale data kunne ikke slettes';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Fullfør eller forkast det gjeldende opptaket før du sletter lokale data';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Disse dataene ble lagret av en nyere versjon av Endurain. Oppdater appen for å åpne dem.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Denne kontoen slettes allerede';

  @override
  String get errorAccountDeletionFailed =>
      'Kontoen kunne ikke slettes. Prøv igjen';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Du er den eneste administratoren på denne serveren. Gjør en annen bruker til administrator før du sletter kontoen din';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Kunne ikke laste inn kontodetaljene dine. Prøv igjen';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Passordet eller koden er feil';

  @override
  String get errorActivityLocalGpxMissing =>
      'Den lokale aktivitetsfilen er ikke tilgjengelig';

  @override
  String get errorActivityLocalLoadFailed =>
      'Kunne ikke laste inn lokale aktiviteter';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Kunne ikke lagre denne aktiviteten';

  @override
  String get errorActivityLocalSaveFailed =>
      'Kunne ikke lagre aktiviteten lokalt';

  @override
  String get errorFetchProvidersFailed =>
      'Kunne ikke laste inn påloggingsleverandører';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Kunne ikke laste inn påloggingsleverandører: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Kunne ikke laste inn serverinnstillinger';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Kunne ikke laste inn serverinnstillinger: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Kunne ikke konvertere treningen til en aktivitetsfil';

  @override
  String get errorHealthImportFailed => 'Kunne ikke importere treningsøkten';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Kunne ikke importere treningsøkten: $details';
  }

  @override
  String get errorHealthPermissionDenied => 'Helsedatatilgang ble nektet';

  @override
  String get errorHealthUnavailable =>
      'Helsedata er ikke tilgjengelig på denne enheten';

  @override
  String get errorHealthReadFailed => 'Kunne ikke lese helsedata';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Kunne ikke laste inn helsedataene dine. Prøv igjen.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Kunne ikke lagre endringen. Prøv igjen.';

  @override
  String get errorHealthEntryChanged =>
      'Dette ble endret et annet sted i mellomtiden. Kontroller det og lagre på nytt.';

  @override
  String get errorHealthEntryExists =>
      'Du har allerede en egen oppføring for denne dagen. Lagre på nytt for å endre den.';

  @override
  String get errorHealthEntryInvalid =>
      'Serveren godtok ikke disse verdiene. Kontroller dem og prøv igjen.';

  @override
  String get errorHealthFastOverlaps =>
      'Denne fasten overlapper med en annen, eller en annen faste pågår fortsatt.';

  @override
  String get errorHealthSaveFailed => 'Kunne ikke lagre økten i helse';

  @override
  String get errorLoginError => 'Kunne ikke logge inn';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Kunne ikke logge inn: $details';
  }

  @override
  String get errorLoginFailed => 'Pålogging mislyktes';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Pålogging mislyktes: $details';
  }

  @override
  String get errorMfaVerificationError => 'Kunne ikke verifisere MFA-koden';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Kunne ikke verifisere MFA-koden: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA-verifisering mislyktes';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA-verifisering mislyktes: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Ingen økt-ID ble mottatt fra serveren';

  @override
  String get errorMfaSessionMissing =>
      'Påloggingsøkten din gikk tapt. Logg inn på nytt.';

  @override
  String get errorSsoCallbackFailed =>
      'Enkel pålogging (SSO) kunne ikke fullføres. Prøv igjen.';

  @override
  String get errorNotAuthenticated => 'Du er ikke pålogget';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Påloggingsverifikatoren ble ikke funnet. Start påloggingen på nytt.';

  @override
  String get errorServerUrlNotConfigured => 'Server-URL er ikke konfigurert';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Denne serveren krever en sikker (HTTPS-)tilkobling';

  @override
  String get errorSessionExpired => 'Økten din er utløpt. Logg inn på nytt.';

  @override
  String get errorSsoTokenExchangeError => 'Kunne ikke fullføre SSO-pålogging';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Kunne ikke fullføre SSO-pålogging: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Tokenutveksling mislyktes';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Tokenutveksling mislyktes: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Forespørselen ble tidsavbrutt. Sjekk tilkoblingen og prøv igjen.';

  @override
  String get errorNetworkUnavailable =>
      'Kunne ikke nå serveren. Sjekk tilkoblingen og serveradressen';

  @override
  String get errorSecureConnectionFailed =>
      'Kunne ikke opprette en sikker tilkobling til serveren. Sjekk at sertifikatet er gyldig og klarert på denne enheten, og at dato og klokkeslett på enheten er riktig.';

  @override
  String get errorServerUpgradeInProgress =>
      'Serveren oppgraderes. Prøv igjen senere.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Denne serveren kjører en eldre versjon av Endurain. Appen krever Endurain $minimumVersion eller nyere.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Kan ikke slette fra sikker lagring. Enhetens lagring er kanskje ikke tilgjengelig.';

  @override
  String get errorSecureStorageReadFailed =>
      'Kan ikke lese fra sikker lagring. Enhetens lagring er kanskje ikke tilgjengelig.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Kan ikke skrive til sikker lagring. Enhetens lagring er kanskje ikke tilgjengelig.';

  @override
  String get errorSettingSaveFailed => 'Kunne ikke lagre denne innstillingen';

  @override
  String get errorUnexpectedResponseFormat =>
      'Serveren returnerte et uventet svar';

  @override
  String get errorUnsupportedHttpMethod => 'HTTP-metoden støttes ikke';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'HTTP-metoden støttes ikke: $details';
  }

  @override
  String get errorSignUpFailed => 'Kunne ikke opprette kontoen';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Kunne ikke opprette kontoen: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Kunne ikke sende bekreftelses-e-posten på nytt. Prøv igjen senere.';

  @override
  String get errorSignUpUsernameTaken => 'Det brukernavnet er allerede tatt';

  @override
  String get errorSignUpDisabled => 'Denne serveren tar ikke imot nye kontoer';

  @override
  String get errorSignUpStepUnsupported =>
      'Serveren svarte på registreringen med et trinn denne versjonen av appen ikke støtter. Oppdater appen og prøv igjen.';

  @override
  String get errorLoginInvalidCredentials =>
      'Feil brukernavn eller passord. Hvis du nylig registrerte deg, venter kontoen kanskje fortsatt på bekreftelse av e-posten eller godkjenning fra en administrator.';

  @override
  String get loginTitle => 'Logg inn';

  @override
  String get login => 'Logg inn';

  @override
  String get logout => 'Logg ut';

  @override
  String get logoutConfirmTitle => 'Logg ut';

  @override
  String get logoutConfirmMessage => 'Er du sikker på at du vil logge ut?';

  @override
  String get legacyDataTitle => 'Aktiviteter fra før serveroppdateringen';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Denne enheten har aktiviteter lagret for en konto på denne serveren fra før serveren ble oppdatert. Er de dine, $username? Hvis de er det, blir de som fortsatt venter lastet opp til kontoen din.';
  }

  @override
  String get legacyDataMessage =>
      'Denne enheten har aktiviteter lagret for en konto på denne serveren fra før serveren ble oppdatert. Tilhører de kontoen du nettopp logget inn med? Hvis de gjør det, blir de som fortsatt venter lastet opp til den.';

  @override
  String get legacyDataConfirm => 'De er mine';

  @override
  String get legacyDataDecline => 'Ikke mine';

  @override
  String get errorActivityUploadLimit =>
      'Serveren har for mange av opplastingene dine i gang. Appen prøver igjen senere.';

  @override
  String get errorPasswordChangeFailed => 'Kunne ikke endre passordet';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Kunne ikke endre passordet: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Serveren ba om et påloggingstrinn denne versjonen av appen ikke støtter. Oppdater appen og prøv igjen.';

  @override
  String get errorSsoEmailMissing =>
      'Identitetsleverandøren din delte ikke en e-postadresse, som trengs for å opprette kontoen din.';

  @override
  String get errorSsoEmailUnverified =>
      'Identitetsleverandøren din har ikke bekreftet e-postadressen din. Bekreft den der, og prøv igjen.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Ingen konto samsvarer med denne påloggingen, og serveren oppretter ikke kontoer automatisk. Spør administratoren din.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'En konto bruker allerede denne e-postadressen, men denne leverandøren kan ikke logge inn på den. Logg inn på en annen måte, eller spør administratoren din.';

  @override
  String get errorSsoApprovalPending =>
      'Kontoen din venter på godkjenning fra en administrator.';

  @override
  String get errorSsoAccountDisabled =>
      'Denne kontoen er deaktivert. Kontakt administratoren din.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Denne serveren tillater ikke enkel pålogging fra denne appen. Be administratoren din om å legge til com.endurain.endurain:/auth/sso/callback i ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Administratoren din krever tostegsbekreftelse. Sett den opp i Endurains nettapp, og prøv igjen.';

  @override
  String get errorActivityFileTooLarge =>
      'Aktivitetsfilen er for stor for denne serveren';

  @override
  String get errorActivityUnsupportedFileType =>
      'Denne serveren godtar ikke denne typen aktivitetsfil';

  @override
  String get errorTooManyRequests =>
      'For mange forsøk. Vent litt og prøv igjen.';

  @override
  String get passwordChangeTitle => 'Velg et nytt passord';

  @override
  String get passwordChangeMessage =>
      'En administrator har angitt passordet ditt. Velg et nytt for å fullføre påloggingen.';

  @override
  String get newPassword => 'Nytt passord';

  @override
  String get confirmNewPassword => 'Bekreft nytt passord';

  @override
  String get passwordsDoNotMatch => 'Passordene er ikke like';

  @override
  String get changePassword => 'Endre passord';

  @override
  String get logoutServerFailedWarning =>
      'Kunne ikke logge ut fra serveren, men logget ut lokalt';

  @override
  String get logoutAndDeleteLocalData => 'Logg ut og slett lokale data';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Aktiviteter, ruter, helseimporter og klokkeøkter lagret på denne enheten blir slettet, også aktiviteter som ikke er lastet opp ennå. Dette kan ikke angres.';

  @override
  String get deleteAccount => 'Slett konto';

  @override
  String get deleteAccountWarning =>
      'Dette sletter Endurain-kontoen din permanent, sammen med alt serveren lagrer om den: aktiviteter, helsedata, utstyr og innstillinger. Aktiviteter og helseimporter som er lagret på denne enheten, slettes også.';

  @override
  String get deleteAccountInWebApp =>
      'Kontoen din logger på via en identitetsleverandør, så slettingen bekreftes med en ny pålogging i Endurain-nettappen. Åpne nettappen og slett kontoen i sikkerhetsinnstillingene. Bruk deretter «Logg ut og slett lokale data» her for å fjerne det denne enheten lagrer.';

  @override
  String get deleteAccountOpenWebApp => 'Åpne nettappen';

  @override
  String get deleteAccountConfirmTitle => 'Vil du slette kontoen din?';

  @override
  String get deleteAccountConfirmMessage =>
      'Kontoen din og alle dataene i den slettes permanent. Dette kan ikke angres.';

  @override
  String get deleteAccountDone => 'Kontoen din er slettet.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Kunne ikke åpne SSO-pålogging i systemnettleseren';

  @override
  String ssoSignInWith(String provider) {
    return 'Logg inn med $provider';
  }

  @override
  String get ssoOrDivider => 'ELLER';

  @override
  String get next => 'Neste';

  @override
  String get username => 'Brukernavn';

  @override
  String get usernameHint => 'Skriv inn brukernavnet ditt';

  @override
  String get password => 'Passord';

  @override
  String get passwordHint => 'Skriv inn passordet ditt';

  @override
  String get showPassword => 'Vis passord';

  @override
  String get mfaTitle => 'Tofaktorautentisering';

  @override
  String get mfaCode => 'MFA-kode';

  @override
  String get mfaCodeHint => 'Skriv inn den 6-sifrede koden';

  @override
  String get mfaCodeRequired => 'Skriv inn MFA-koden';

  @override
  String get mfaBackupCode => 'Reservekode';

  @override
  String get mfaBackupCodeHint =>
      'Skriv inn en av reservekodene dine på 8 tegn';

  @override
  String get mfaUseBackupCode => 'Bruk en reservekode';

  @override
  String get mfaUseAuthenticatorCode => 'Bruk en kode fra autentiseringsappen';

  @override
  String get verify => 'Verifiser';

  @override
  String get signUpLink => 'Har du ikke en konto? Registrer deg';

  @override
  String get signUpCreateAccount => 'Opprett konto';

  @override
  String get signUpName => 'Navn';

  @override
  String get signUpEmail => 'E-post';

  @override
  String get signUpConfirmPassword => 'Bekreft passord';

  @override
  String get signUpPasswordFromEmail =>
      'Du velger passordet ditt via lenken vi sender deg på e-post.';

  @override
  String get signUpInvalidUsername =>
      'Bruk bare bokstavene a–z uten aksenter eller æ, ø og å, tall, punktum, bindestrek og understrek';

  @override
  String get signUpInvalidEmail => 'Skriv inn en gyldig e-postadresse';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Bruk minst $min tegn';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Sjekk e-posten din. Åpne lenken vi sendte til $email for å bekrefte adressen og velge passord.';
  }

  @override
  String get signUpAwaitApproval =>
      'Kontoen din er opprettet. En administrator må godkjenne den før du kan logge inn.';

  @override
  String get signUpReady => 'Kontoen din er opprettet. Du kan logge inn nå.';

  @override
  String get signUpBackToLogin => 'Tilbake til innlogging';

  @override
  String get signUpResendVerification => 'Send bekreftelses-e-posten på nytt';

  @override
  String get signUpResendSent =>
      'Hvis denne adressen venter på bekreftelse, er en ny e-post på vei.';

  @override
  String get activityDiscard => 'Forkast';

  @override
  String get activityDiscardConfirmMessage =>
      'Dette sletter de registrerte punktene for denne aktiviteten.';

  @override
  String get activityDiscardConfirmTitle => 'Forkaste aktiviteten?';

  @override
  String get activityLocationPermissionDenied =>
      'Posisjonstillatelse kreves for å registrere en aktivitet.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Posisjonstillatelsen er blokkert. Åpne innstillingene for å tillate posisjonstilgang.';

  @override
  String get activityLocationPrecisionRequired =>
      'Registrering krever nøyaktig posisjon. Åpne innstillingene for å tillate nøyaktig posisjon.';

  @override
  String get activityLocationServiceDisabled =>
      'Posisjonstjenester er deaktivert.';

  @override
  String get activityLocationStreamFailed =>
      'Posisjonsoppdateringene stoppet uventet.';

  @override
  String get activityGpxGenerationFailed =>
      'Kunne ikke opprette aktivitetens GPX-fil.';

  @override
  String get activityLocalSaveFailed =>
      'Kunne ikke lagre denne aktiviteten på denne enheten.';

  @override
  String get activityOpenSettings => 'Åpne innstillinger';

  @override
  String get activityPause => 'Pause';

  @override
  String get activityRecordingEmpty => 'Ingen GPS-punkter ble registrert.';

  @override
  String get activityRecordingFailed => 'Registreringen mislyktes.';

  @override
  String get activityResume => 'Fortsett';

  @override
  String get activityRetryUpload => 'Prøv opplasting på nytt';

  @override
  String get activityDone => 'Ferdig';

  @override
  String get activityViewHistory => 'Vis historikk';

  @override
  String get activityDeleteLocal => 'Slett lokal kopi';

  @override
  String get activityExportFile => 'Del aktivitetsfil';

  @override
  String get activityExportFileSubject => 'Endurain-aktivitet';

  @override
  String get activityDeleteLocalConfirmTitle => 'Slette lokal aktivitet?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Dette fjerner den lokale aktivitetsoppføringen og aktivitetsfilen fra denne enheten.';

  @override
  String get activityStart => 'Start';

  @override
  String get activityTrackingNotificationTitle => 'Registrerer aktivitet';

  @override
  String get activityTrackingNotificationText =>
      'Endurain sporer posisjonen din for å registrere denne aktiviteten.';

  @override
  String get activityStatDistance => 'Distanse';

  @override
  String get activityStatDuration => 'Tid';

  @override
  String get activityStatElapsedTime => 'Forløpt tid';

  @override
  String get activityStatSpeed => 'Fart';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Maks. fart';

  @override
  String get activityStatElevationGain => 'Stigning';

  @override
  String get activityStatHeartRate => 'Puls';

  @override
  String get activityStatAvgHeartRate => 'Gj.sn. puls';

  @override
  String get activityStatPower => 'Effekt';

  @override
  String get activityStatAvgPower => 'Gj.sn. effekt';

  @override
  String get activityStatCadence => 'Kadens';

  @override
  String get activityStatAvgCadence => 'Gj.sn. kadens';

  @override
  String get activityStop => 'Stopp';

  @override
  String get activityStopAndSave => 'Stopp og lagre';

  @override
  String get activityStopConfirmMessage =>
      'Velg om du vil beholde dette opptaket eller forkaste det.';

  @override
  String get activityStopConfirmTitle => 'Avslutte aktiviteten?';

  @override
  String get activityStopping => 'Stopper';

  @override
  String get activityTypeHike => 'Fottur';

  @override
  String get activityTypeLabel => 'Aktivitetstype';

  @override
  String get activityTypeOther => 'Annet';

  @override
  String get activityTypeRide => 'Sykling';

  @override
  String get activityTypeRun => 'Løping';

  @override
  String get activityTypeWalk => 'Gåtur';

  @override
  String get activityTypeTrailRun => 'Terrengløping';

  @override
  String get activityTypeTrackRun => 'Baneløping';

  @override
  String get activityTypeGravelRide => 'Gravelsykling';

  @override
  String get activityTypeMtbRide => 'Terrengsykling';

  @override
  String get activityTypeCommutingRide => 'Sykling til jobb';

  @override
  String get activityTypeEbikeRide => 'Elsykling';

  @override
  String get activityTypeEbikeMountainRide => 'Elektrisk terrengsykling';

  @override
  String get activityTypeSnowShoeing => 'Truger';

  @override
  String get activityTypeSailing => 'Seiling';

  @override
  String get activityTypeRowing => 'Roing';

  @override
  String get activityTypeKayaking => 'Kajakkpadling';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddling';

  @override
  String get activityTypeSurf => 'Surfing';

  @override
  String get activityTypeWindsurf => 'Windsurfing';

  @override
  String get activityTypeOpenWaterSwimming => 'Åpent vann-svømming';

  @override
  String get activityTypeAlpineSki => 'Alpint';

  @override
  String get activityTypeNordicSki => 'Langrenn';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Skøyter';

  @override
  String get activityTypeInlineSkating => 'Rulleskøyter';

  @override
  String get activityTypeGroupRunning => 'Løping';

  @override
  String get activityTypeGroupCycling => 'Sykling';

  @override
  String get activityTypeGroupWalking => 'Gåing og fotturer';

  @override
  String get activityTypeGroupWater => 'Vannsport';

  @override
  String get activityTypeGroupWinter => 'Vintersport';

  @override
  String get activityTypeMore => 'Flere aktiviteter';

  @override
  String get activityUploadFailed => 'Opplasting mislyktes';

  @override
  String get activityUploadCleanupFailed =>
      'Lastet opp, men opprydding mislyktes';

  @override
  String get activityUploadReady => 'Klar til opplasting';

  @override
  String get activityUploadAwaitingSignIn =>
      'Lagret på denne enheten. Den lastes opp når du logger på.';

  @override
  String get activityUploaded => 'Lastet opp';

  @override
  String get activityUploading => 'Laster opp';

  @override
  String get activityUploadStatusPending => 'Venter';

  @override
  String get activityUploadStatusUploaded => 'Lastet opp';

  @override
  String get activityUploadStatusFailed => 'Mislyktes';

  @override
  String get activityHistoryTitle => 'Aktivitetshistorikk';

  @override
  String get activityHistorySettingsSubtitle =>
      'Fullførte aktiviteter lagret på denne enheten';

  @override
  String get activityRetainUploadedFiles => 'Behold opplastede aktivitetsfiler';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Lagrer fullførte aktivitetsfiler i appens private lagring etter opplasting.';

  @override
  String get activityAutoPauseTitle => 'Automatisk pause';

  @override
  String get activityAutoPauseSubtitle =>
      'Setter automatisk pause når du slutter å bevege deg';

  @override
  String get activityAutoPauseToggleLabel => 'Sett automatisk pause';

  @override
  String get activityAutoPauseToggleDescription =>
      'Setter opptaket på pause når du slutter å bevege deg, og gjenopptar det når du beveger deg igjen.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Velg hvor lenge uten bevegelse det skal gå før pause.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Wear OS-appen bruker også denne innstillingen. Den setter på pause så snart du stopper, uten forsinkelsen. Automatisk pause fungerer bare for aktiviteter klokken støtter. En økt som allerede er i gang på klokken, beholder innstillingen den startet med.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Apple Watch-appen bruker også disse innstillingene. En økt som allerede er i gang på klokken, beholder innstillingen den startet med.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds sekunder';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Puls fra Apple Helse';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Tar opp puls fra enheter som AirPods Pro 3. Når du starter et opptak, avsluttes en økt som er i gang i en annen app. Brukes ikke mens en Bluetooth-pulsmåler er tilkoblet.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Vil du bruke puls fra Apple Helse?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Da tas pulsen opp fra enheter som AirPods Pro 3. iOS tillater det bare mens Endurain kjører en økt, og det avslutter en økt som er i gang i en annen app. Du kan endre dette senere i Innstillinger > Sensorer.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Bruk puls';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Ikke bruk';

  @override
  String get activityAutoPausedIndicator => 'Automatisk pause';

  @override
  String get activityPausedIndicator => 'Satt på pause';

  @override
  String get activityLiveActivityStale =>
      'Åpne Endurain for å fortsette opptaket';

  @override
  String get startCountdownSettingsTitle => 'Nedtelling før start';

  @override
  String get startCountdownSettingsSubtitle => 'Tell ned før opptaket starter';

  @override
  String get startCountdownToggleLabel => 'Tell ned før start';

  @override
  String get startCountdownToggleDescription =>
      'Gir deg tid til å legge bort telefonen før opptaket begynner.';

  @override
  String get startCountdownDurationHelperText =>
      'Velg hvor lenge nedtellingen varer.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds sekunder';
  }

  @override
  String get startCountdownVoiceLabel => 'Les opp nedtellingen';

  @override
  String get startCountdownVoiceDescription =>
      'Leser opp de siste sekundene og sier fra når opptaket har startet.';

  @override
  String get activityStartCountdownTitle => 'Opptaket starter om';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Sekunder igjen: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Start nå';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Opptak startet';

  @override
  String get audioAnnouncementsAutoPaused => 'Opptak satt på pause';

  @override
  String get audioAnnouncementsAutoResumed => 'Opptak gjenopptatt';

  @override
  String get activityHistoryEmpty =>
      'Ingen fullførte aktiviteter lagret på denne enheten.';

  @override
  String get activityHistoryLoadFailed =>
      'Kunne ikke laste inn lokale aktiviteter.';

  @override
  String get activityHistoryRefresh => 'Oppdater';

  @override
  String get activityHistoryLocalActivities => 'Lokale aktiviteter';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Varighet: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distanse: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Opplasting: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Last inn mer';

  @override
  String get activityHistoryDetailsTitle => 'Aktivitetsdetaljer';

  @override
  String get activityHistoryDetailsMissing =>
      'Denne lokale aktiviteten er ikke lenger tilgjengelig.';

  @override
  String get activityHistorySummary => 'Sammendrag';

  @override
  String get activityHistoryActions => 'Handlinger';

  @override
  String get activityHistoryType => 'Type';

  @override
  String get activityHistoryStartedAt => 'Startet';

  @override
  String get activityHistoryEndedAt => 'Avsluttet';

  @override
  String get activityHistoryDurationLabel => 'Varighet';

  @override
  String get activityHistoryDistanceLabel => 'Distanse';

  @override
  String get activityHistoryAverageSpeed => 'Gjennomsnittsfart';

  @override
  String get activityHistoryPointCount => 'GPS-punkter';

  @override
  String get activityHistoryUploadStatusLabel => 'Opplasting';

  @override
  String get activityHistoryFileStatus => 'Aktivitetsfil';

  @override
  String get activityRouteMapSemanticsLabel => 'Kart over aktivitetens rute';

  @override
  String get activityHistoryFileAvailable => 'Lagret på denne enheten';

  @override
  String get activityHistoryFileMissing => 'Ikke tilgjengelig på denne enheten';

  @override
  String get recordTab => 'Ta opp';

  @override
  String get myLocation => 'Min posisjon';

  @override
  String get mapSemanticsLabel =>
      'Kart over posisjonen din og den registrerte ruten';

  @override
  String get settingsTab => 'Innstillinger';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® er et registrert varemerke som tilhører João Vitória Silva';

  @override
  String get settingsScreen => 'Innstillinger';

  @override
  String get settingsSectionAccount => 'Konto';

  @override
  String get settingsSectionGeneral => 'Generelt';

  @override
  String get settingsSectionRecording => 'Opptak';

  @override
  String get settingsSectionDevices => 'Enheter og integrasjoner';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsSectionPrivacySupport => 'Personvern og støtte';

  @override
  String get deviceAccessTitle => 'Enhetstilgang';

  @override
  String get deviceAccessSubtitle =>
      'Administrer tilgang til posisjon og helsedata';

  @override
  String get deviceAccessLocationSection => 'Posisjon';

  @override
  String get deviceAccessHealthSection => 'Helsedata';

  @override
  String get deviceAccessLocationTitle => 'Posisjonstilgang';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Tilgang til Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Tillatt';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth er slått av';

  @override
  String get deviceAccessBluetoothBlocked => 'Blokkert i systeminnstillingene';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Ikke tillatt';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Ikke tilgjengelig på denne enheten';

  @override
  String get deviceAccessChecking => 'Sjekker tilgang …';

  @override
  String get deviceAccessLocationServicesOff =>
      'Posisjonstjenester er slått av';

  @override
  String get deviceAccessLocationAlways => 'Tillatt hele tiden';

  @override
  String get deviceAccessLocationWhileUsing => 'Tillatt mens du bruker appen';

  @override
  String get deviceAccessLocationApproximate =>
      'Tillatt, bare omtrentlig posisjon';

  @override
  String get deviceAccessLocationBlocked => 'Blokkert i systeminnstillingene';

  @override
  String get deviceAccessLocationNotAllowed => 'Ikke tillatt';

  @override
  String get deviceAccessHealthUnavailable =>
      'Ikke tilgjengelig på denne enheten';

  @override
  String get deviceAccessHealthRequired => 'Health Connect er påkrevd';

  @override
  String get deviceAccessHealthSetUp => 'Tilgang til helsedata er konfigurert';

  @override
  String get deviceAccessHealthNeedsAttention =>
      'Tilgang trenger oppmerksomhet';

  @override
  String get deviceAccessHealthNotAllowed => 'Ikke tillatt';

  @override
  String get language => 'Språk';

  @override
  String get languageSystemDefault => 'Systemstandard';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Logg inn';

  @override
  String get signInConnectServerSubtitle =>
      'Registrer offline nå og synkroniser aktivitetene senere';

  @override
  String get serverSettingsTitle => 'Serverinnstillinger';

  @override
  String connectedToServer(String server) {
    return 'Koblet til $server';
  }

  @override
  String get loggedIn => 'Pålogget';

  @override
  String get serverNotSecure => 'Ikke sikker (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Endurain-serveren din må oppdateres til $minimumVersion eller nyere. Inntil da blir aktivitetene på denne telefonen og lastes opp etter oppdateringen.';
  }

  @override
  String get serverSignInHintBanner =>
      'Aktiviteter lagres på denne telefonen. Logg inn på Endurain-serveren din for å laste dem opp.';

  @override
  String get serverSignInHintDismiss => 'Skjul';

  @override
  String get notConfigured => 'Ikke konfigurert';

  @override
  String get notLoggedIn => 'Ikke pålogget';

  @override
  String get serverUrl => 'Server-URL';

  @override
  String get serverProtocol => 'Protokoll';

  @override
  String get serverUrlHint => 'eksempel.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Logger på $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Usikker tilkobling';

  @override
  String get warnHttpServerUrlMessage =>
      'Denne server-URL-en bruker vanlig HTTP. Påloggingsinformasjonen og dataene dine overføres uten kryptering. Fortsett bare hvis du forstår og godtar risikoen.';

  @override
  String get warnHttpServerUrlConfirm => 'Fortsett likevel';

  @override
  String get tileServerUrl => 'URL for kartflisserver';

  @override
  String get mapTilesSettingsTitle => 'Kartfliser';

  @override
  String get mapTilesSettingsSubtitle =>
      'Flisserver som brukes til å tegne kart';

  @override
  String get mapTilesSettingsNote =>
      'Gjelder mens du er koblet til denne serveren. Når du logger inn igjen, erstattes den av serverens flisinnstilling, hvis den har en.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Kunne ikke laste inn innstillingen for kartfliser.';

  @override
  String get tryAgain => 'Prøv igjen';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Annen flisserververt';

  @override
  String get tileServerHostWarningMessage =>
      'Verten til flisserveren er forskjellig fra verten til Endurain-serveren din. Fliser lastes fra en tredjepartsserver. Vil du fortsette?';

  @override
  String get savedSuccessfully => 'Innstillingene ble lagret';

  @override
  String get diagnostics => 'Diagnostikk';

  @override
  String get diagnosticsSubtitle => 'Lokal krasjkontekst';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Personvernerklæring';

  @override
  String get privacyPolicySubtitle => 'Hvordan Endurain behandler dataene dine';

  @override
  String get openLinkFailed => 'Kunne ikke åpne lenken';

  @override
  String get diagnosticsTitle => 'Diagnostikk';

  @override
  String get diagnosticsCollection => 'Innsamling';

  @override
  String get diagnosticsEnable => 'Samle inn diagnostikk';

  @override
  String get diagnosticsEnableSubtitle =>
      'Lagre nylige apphendelser og feil på denne enheten';

  @override
  String get diagnosticsDisabled =>
      'Innsamling av diagnostikk er av. Slå den på for å begynne å registrere apphendelser og feil på denne enheten.';

  @override
  String get diagnosticsEmpty => 'Ingen diagnostikk er fanget opp ennå.';

  @override
  String get diagnosticsCopy => 'Kopier';

  @override
  String get diagnosticsCopied => 'Diagnostikk kopiert';

  @override
  String get diagnosticsClear => 'Tøm';

  @override
  String get diagnosticsCleared => 'Diagnostikk tømt';

  @override
  String get diagnosticsSummary => 'Sammendrag';

  @override
  String get diagnosticsLastUpdated => 'Sist oppdatert';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Hendelser: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Feil: $count';
  }

  @override
  String get diagnosticsEvents => 'Hendelser';

  @override
  String get diagnosticsNoEvents => 'Ingen hendelser fanget opp';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Hendelse: $event';
  }

  @override
  String get diagnosticsErrors => 'Feil';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Feil: $type';
  }

  @override
  String get diagnosticsActions => 'Handlinger';

  @override
  String get diagnosticsRawReport => 'Rårapport';

  @override
  String get healthSyncSettingsTitle => 'Helsesynkronisering';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importer treningsøkter fra helseplattformen din';

  @override
  String get healthSyncScreenTitle => 'Helsesynkronisering';

  @override
  String get healthAccessScreenTitle => 'Tilgang til helsedata';

  @override
  String get healthAccessSettingsSubtitle =>
      'Lagre opptak og importer treningsøkter';

  @override
  String get healthAccessSaveSection => 'Lagring';

  @override
  String get healthAccessImportSection => 'Import';

  @override
  String get healthAccessImportSignedOut =>
      'Logg på en Endurain-server for å importere treningsøkter.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS forteller ikke apper om de får lese data fra Helse. Hvis treningsøkter mangler når du importerer, sjekk Endurains lesetilgang i Helse-appen.';

  @override
  String get healthAccessHowToChange => 'Slik endrer du tilgangen';

  @override
  String get healthAccessHowToChangeIos =>
      'Åpne Helse-appen, trykk på profilbildet ditt, deretter Apper og tjenester, og velg Endurain. Slå på det Endurain får dele for å lagre opptakene dine, og det den får lese for å importere treningsøktene dine.';

  @override
  String get healthAccessAllow => 'Tillat tilgang';

  @override
  String get healthAccessWorkouts => 'Treningsøkter';

  @override
  String get healthAccessWorkoutRoutes => 'Treningsruter';

  @override
  String get healthAccessHeartRate => 'Puls';

  @override
  String get healthAccessDistance => 'Distanse';

  @override
  String get healthAccessEnergy => 'Forbrent energi';

  @override
  String get healthAccessAllowed => 'Tillatt';

  @override
  String get healthAccessNeedsAttention => 'Trenger oppmerksomhet';

  @override
  String get healthAccessManagedBySystem =>
      'Administrert i systeminnstillinger';

  @override
  String get healthAccessBlockedTitle => 'Tillat tilgang i Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect slutter å spørre etter at tilgang er avslått to ganger. Åpne Health Connect for å la Endurain lagre og lese treningsøkter, ruter, distanse og puls.';

  @override
  String get healthAccessOpenHealthConnect => 'Åpne Health Connect';

  @override
  String get healthSyncAuthorize => 'Start import';

  @override
  String get healthSyncInstallProvider => 'Installer Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect kreves for å synkronisere treningsøkter. Installer den for å fortsette.';

  @override
  String get healthSyncUnsupported =>
      'Helsesynkronisering er ikke tilgjengelig på denne enheten.';

  @override
  String get healthSyncSelectAll => 'Velg alle';

  @override
  String get healthSyncClearSelection => 'Fjern valg';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importer valgte ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treningsøkter importert.',
      one: '$count treningsøkt importert.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Ingen GPS-rute';

  @override
  String get healthSyncRouteWithheldLabel => 'Krever tilgang til ruten';

  @override
  String get healthSyncEmptyState =>
      'Ingen treningsøkter funnet i den valgte perioden.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Hvis en treningsøkt mangler, kontrollerer du i Helse-appen at Endurain har tillatelse til å lese treningsøkter. iOS sier ikke fra til Endurain når denne tilgangen er slått av.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Noen treningsøkter kan ikke importeres før tilgang til treningsruter er gitt. Åpne Health Connect → Tillatelser og tillat treningsruter for Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Utendørs treningsøkter uten GPS-rute lastes opp uten kart. Hvis Helse-appen viser en rute for en av dem, åpner du profilen din i Helse-appen, deretter Apper og tjenester, velger Endurain og slår på Treningsruter.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Noen eldre økter kan mangle. Hvis du ikke tillater «Tilgang til tidligere data», deler Health Connect bare økter fra 30 dager før du første gang ga Endurain tilgang, og fremover.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Eldre treningsøkter vises ikke fordi Endurain bare får lese den nyeste historikken din i Helse. For å importere dem åpner du Helse-appen, trykker på profilbildet ditt, deretter Apper og tjenester, velger Endurain og lar den lese hele historikken din.';

  @override
  String get healthSyncReviewAccess => 'Gjennomgå tilgang';

  @override
  String get healthSyncAutoSyncTitle => 'Importer automatisk';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Nye treningsøkter når appen åpnes og, hvis det er tillatt, i bakgrunnen.';

  @override
  String get healthSyncStopImporting => 'Stopp import';

  @override
  String get healthSyncStopImportingTitle =>
      'Vil du stoppe import av treningsøkter?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automatisk import slås av, og denne telefonen glemmer hvilke treningsøkter den har importert for denne serveren. Importerte aktiviteter blir værende i historikken din, og Endurain beholder tilgangen til helsedata.';

  @override
  String get healthSyncBadgeNonImportable => 'Kan ikke importeres';

  @override
  String get healthSaveToggleLabel => 'Lagre opptak';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Hver økt du tar opp på denne iPhonen, legges til i Apple Helse med rute, distanse og puls. Apple Watch lagrer sine egne økter.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Hver økt du tar opp på denne telefonen eller på Wear OS-klokken, legges til i Health Connect med rute, distanse og puls.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain har ikke tillatelse til å lagre økter.';

  @override
  String get healthSyncViewAvailable => 'Tilgjengelige';

  @override
  String get healthSyncViewImported => 'Importerte';

  @override
  String get healthSyncDateRange => 'Treningsperiode';

  @override
  String get healthSyncRange30Days => 'Siste 30 dager';

  @override
  String get healthSyncRange3Months => 'Siste 3 måneder';

  @override
  String get healthSyncRange6Months => 'Siste 6 måneder';

  @override
  String get healthSyncRangeYear => 'Siste år';

  @override
  String get healthSyncRangeAll => 'Hele historikken';

  @override
  String get healthSyncRangeCustom => 'Egendefinert periode';

  @override
  String get healthSyncImportedEmpty =>
      'Ingen importerte treningsøkter for denne tilkoblingen.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importert: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Gjenopprett';

  @override
  String get healthTab => 'Helse';

  @override
  String get healthGroupRecovery => 'Restitusjon';

  @override
  String get healthGroupBody => 'Kropp';

  @override
  String get healthGroupHabits => 'Daglige vaner';

  @override
  String get healthMetricSleep => 'Søvn';

  @override
  String get healthMetricRestingHeartRate => 'Hvilepuls';

  @override
  String get healthMetricOvernightHrv => 'HRV om natten';

  @override
  String get healthMetricSkinTemperature => 'Hudtemperatur';

  @override
  String get healthMetricWeight => 'Vekt';

  @override
  String get healthMetricSteps => 'Skritt';

  @override
  String get healthMetricWater => 'Vann';

  @override
  String get healthMetricFasting => 'Faste';

  @override
  String get healthMetricBowelMovements => 'Avføring';

  @override
  String get healthFromBaseline => 'Fra ditt normalnivå';

  @override
  String get healthNoDataToday => 'Ingen data i dag';

  @override
  String get healthNoDataYet => 'Ingen data ennå';

  @override
  String healthTarget(String value) {
    return 'Mål: $value';
  }

  @override
  String get healthNoTarget => 'Ingen mål';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent av $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'I dag';

  @override
  String get healthYesterday => 'I går';

  @override
  String healthCountToday(String count) {
    return '$count i dag';
  }

  @override
  String get healthLastFast => 'Siste faste';

  @override
  String get healthNotFasting => 'Faster ikke';

  @override
  String get healthRangeWeek => '7 dager';

  @override
  String get healthRangeMonth => '30 dager';

  @override
  String get healthRangeQuarter => '90 dager';

  @override
  String get healthRangeYear => 'År';

  @override
  String get healthRangeAll => 'Alt';

  @override
  String healthAveragePerDay(String period) {
    return 'Gjennomsnitt per dag, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Gjennomsnitt, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Siste, $day';
  }

  @override
  String get healthBestDay => 'Beste dag';

  @override
  String get healthBestWeek => 'Beste uke';

  @override
  String get healthBestMonth => 'Beste måned';

  @override
  String get healthLongestNight => 'Lengste natt';

  @override
  String get healthLowest => 'Laveste';

  @override
  String get healthHighest => 'Høyeste';

  @override
  String get healthDaysOnTarget => 'Dager med nådd mål';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count av $total';
  }

  @override
  String get healthWeightChange => 'Endring';

  @override
  String get healthBodyFat => 'Kroppsfett';

  @override
  String get healthDays => 'Dager';

  @override
  String get healthNights => 'Netter';

  @override
  String get healthEntries => 'Oppføringer';

  @override
  String get healthFasts => 'Faster';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kilder til',
      one: '$count kilde til',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Registrert i Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin via $app';
  }

  @override
  String get healthSourceUnnamed => 'Kilde uten navn';

  @override
  String get healthWeeklyAverages =>
      'Hvert punkt er gjennomsnittsdagen i en uke.';

  @override
  String get healthMonthlyAverages =>
      'Hvert punkt er gjennomsnittsdagen i en måned.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Serveren din viser helsedata for de siste $count dagene.',
      one: 'Serveren din viser helsedata for den siste $count dagen.',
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
    return '$metric, $period. Gjennomsnitt $average, laveste $lowest, høyeste $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, nylig utvikling';
  }

  @override
  String get healthNoRecords => 'Ingen registreringer i denne perioden';

  @override
  String get healthGuestTitle => 'Helsedataene dine på ett sted';

  @override
  String get healthGuestMessage =>
      'Logg inn på en Endurain-server for å se søvn, vekt, skritt og mer.';

  @override
  String get healthServerTooOldTitle => 'Oppdater serveren din';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Helsedataene dine vises her når serveren er oppdatert. Den kjører Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Ingen helsedata ennå';

  @override
  String get healthLoadFailedTitle => 'Kunne ikke laste inn helsedataene dine';

  @override
  String get healthRefreshFailed =>
      'Kunne ikke oppdatere. Disse verdiene er fra tidligere.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Sovet fra $start til $end';
  }

  @override
  String get healthAsleep => 'Sovet';

  @override
  String healthSleepScore(String score) {
    return 'Poengsum: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Poengsum: $score, beregnet av Endurain';
  }

  @override
  String get healthStageAwake => 'Våken';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Lett';

  @override
  String get healthStageDeep => 'Dyp';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ganger',
      one: '$count gang',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Søvnstadier, $start til $end';
  }

  @override
  String get healthDuringTheNight => 'I løpet av natten';

  @override
  String get healthHeartRate => 'Puls';

  @override
  String get healthBloodOxygen => 'Oksygenmetning';

  @override
  String get healthBreathing => 'Respirasjon';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low til $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Laveste: $value';
  }

  @override
  String get healthHrvBalanced => 'Balansert';

  @override
  String get healthHrvUnbalanced => 'Ubalansert';

  @override
  String get healthHrvLow => 'Lav';

  @override
  String get healthHrvPoor => 'Dårlig';

  @override
  String get healthFastInProgress => 'Faste pågår';

  @override
  String healthFastStarted(String time) {
    return 'Startet: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Målet nås: $time';
  }

  @override
  String get healthFastTargetReached => 'Målet er nådd';

  @override
  String get healthFastTotal => 'Faster';

  @override
  String get healthFastStreak => 'Nåværende rekke';

  @override
  String get healthFastLongestStreak => 'Lengste rekke';

  @override
  String get healthFastAverage => 'Gjennomsnittlig varighet';

  @override
  String get healthFastTime => 'Total tid';

  @override
  String get healthFastCompletion => 'Fullført';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dager',
      one: '$count dag',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Ett måltid om dagen';

  @override
  String get healthFastCustom => 'Egendefinert';

  @override
  String get healthFastStatusInProgress => 'Pågår';

  @override
  String get healthFastStatusCompleted => 'Fullført';

  @override
  String get healthFastStatusBroken => 'Brutt';

  @override
  String get healthFastStatusCancelled => 'Avbrutt';

  @override
  String get healthFastsEmpty => 'Ingen faster ennå';

  @override
  String healthBristolType(String type) {
    return 'Bristol type $type';
  }

  @override
  String get healthStoolBrown => 'Brun';

  @override
  String get healthStoolDarkBrown => 'Mørkebrun';

  @override
  String get healthStoolLightBrown => 'Lysebrun';

  @override
  String get healthStoolYellow => 'Gul';

  @override
  String get healthStoolGreen => 'Grønn';

  @override
  String get healthStoolBlack => 'Svart';

  @override
  String get healthStoolRed => 'Rød';

  @override
  String get healthStoolWhite => 'Hvit';

  @override
  String healthWaterOwnNow(String value) {
    return '$value så langt';
  }

  @override
  String get healthAddComposition => 'Legg til kroppssammensetning';

  @override
  String get healthAddStages => 'Legg til søvnstadier';

  @override
  String get healthEnterTotal => 'Skriv inn totalen';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Dette tidspunktet ligger frem i tid.';

  @override
  String get healthWaterTotal => 'Totalt for dagen';

  @override
  String get healthFastLength => 'Varighet';

  @override
  String get healthOrderUnsavedTitle => 'Forkaste den nye rekkefølgen?';

  @override
  String get healthOrderUnsavedMessage => 'Du har ikke lagret den ennå.';

  @override
  String get healthLogTitle => 'Hva vil du registrere?';

  @override
  String get healthLogEntry => 'Legg til oppføring';

  @override
  String healthLogMetric(String metric) {
    return 'Registrer: $metric';
  }

  @override
  String get healthEditEntry => 'Rediger oppføring';

  @override
  String get healthDeleteEntry => 'Slett oppføring';

  @override
  String get healthDeleteTitle => 'Slette denne oppføringen?';

  @override
  String get healthDeleteMessage =>
      'Den slettes fra serveren din. Dette kan ikke angres.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Den slettes fra serveren din, men ikke fra $source. Dette kan ikke angres.';
  }

  @override
  String get healthDelete => 'Slett';

  @override
  String get healthDay => 'Dag';

  @override
  String get healthWokeUpOn => 'Våknet den';

  @override
  String get healthEmptyMessage =>
      'Legg til din første oppføring, eller importer det telefonen din allerede har.';

  @override
  String healthSaveValue(String value) {
    return 'Lagre $value';
  }

  @override
  String get healthFieldRequired => 'Skriv inn en verdi.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Skriv inn en verdi fra $lowest til $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Lagres som din egen oppføring. Endurain bruker den da i stedet for $source, med mindre du setter $source først i rekkefølgen på kildene.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value så langt, fra $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Kroppsvann';

  @override
  String get healthMuscleMass => 'Muskelmasse';

  @override
  String get healthBoneMass => 'Beinmasse';

  @override
  String get healthFellAsleep => 'Sovnet';

  @override
  String get healthWokeUp => 'Våknet';

  @override
  String get healthTimeAsleep => 'Søvntid';

  @override
  String get healthHours => 'Timer';

  @override
  String get healthMinutes => 'Minutter';

  @override
  String get healthSleepTooLong => 'Dette er lengre enn natten.';

  @override
  String get healthStagesTooLong =>
      'Dyp, lett og REM-søvn er til sammen mer enn søvntiden.';

  @override
  String get healthNotSet => 'Ikke angitt';

  @override
  String get healthDateTime => 'Dato og klokkeslett';

  @override
  String get healthStoolType => 'Bristol avføringstype';

  @override
  String get healthBristol1 => '1. Separate harde klumper';

  @override
  String get healthBristol2 => '2. Pølseformet og klumpete';

  @override
  String get healthBristol3 => '3. Pølseformet med sprekker';

  @override
  String get healthBristol4 => '4. Pølseformet, glatt og myk';

  @override
  String get healthBristol5 => '5. Myke klumper med tydelige kanter';

  @override
  String get healthBristol6 => '6. Grøtaktig med frynsete kanter';

  @override
  String get healthBristol7 => '7. Flytende';

  @override
  String get healthStoolColor => 'Farge';

  @override
  String get healthNotes => 'Notater';

  @override
  String get healthStartFast => 'Start en faste';

  @override
  String get healthEditFast => 'Rediger faste';

  @override
  String get healthFastType => 'Type faste';

  @override
  String get healthFastStart => 'Start';

  @override
  String get healthFastEnd => 'Slutt';

  @override
  String get healthFastResult => 'Resultat';

  @override
  String get healthFastEndBeforeStart => 'Slutten må være etter starten.';

  @override
  String get healthCompleteFast => 'Fullfør fasten';

  @override
  String get healthBreakFast => 'Avslutt før tiden';

  @override
  String get healthBreakFastTitle => 'Avslutte denne fasten før tiden?';

  @override
  String get healthBreakFastMessage => 'Den avsluttes nå og lagres som brutt.';

  @override
  String get healthCancelFast => 'Avbryt fasten';

  @override
  String get healthCancelFastTitle => 'Avbryte denne fasten?';

  @override
  String get healthCancelFastMessage =>
      'Den avsluttes nå og lagres som avbrutt.';

  @override
  String get healthKeepFasting => 'Fortsett å faste';

  @override
  String get healthSetTarget => 'Angi mål';

  @override
  String healthTargetTitle(String metric) {
    return 'Mål: $metric';
  }

  @override
  String get healthTargetPerDay => 'Per dag';

  @override
  String get healthTargetHint => 'La stå tomt for å ikke ha noe mål.';

  @override
  String get healthUsed => 'Brukes';

  @override
  String get healthDaySourcesNote =>
      'Endurain bruker den første kilden i rekkefølgen din som har en verdi.';

  @override
  String get healthChangeOrder => 'Endre rekkefølgen på kildene';

  @override
  String get healthSources => 'Kilder';

  @override
  String get healthSourcesSubtitle =>
      'Hvor dataene dine kommer fra, og hva som brukes først';

  @override
  String get healthSourcesOrderNote =>
      'Når en dag har flere verdier, brukes den første kilden her som har en. Dette gjelder også tidligere dager.';

  @override
  String get healthSaveOrder => 'Lagre rekkefølgen';

  @override
  String get healthOrderSaved => 'Rekkefølgen er lagret.';

  @override
  String get healthYourSources => 'Kildene dine';

  @override
  String healthSourceSince(String date) {
    return 'Siden $date';
  }

  @override
  String get healthRenameSource => 'Gi kilden nytt navn';

  @override
  String get healthSourceName => 'Navn';

  @override
  String get healthSourceNameHint =>
      'La stå tomt for å bruke appens eget navn.';

  @override
  String get sensorsTitle => 'Sensorer';

  @override
  String get sensorsSettingsSubtitle => 'Pulsmålere og andre eksterne sensorer';

  @override
  String get sensorsHeartRateSection => 'Puls';

  @override
  String get sensorsHeartRateHelp =>
      'Koble til en Bluetooth-pulsmåler for å se pulsen din live.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth er av. Slå det på for å koble til en sensor.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Tillat Bluetooth-tilgang for å koble til en sensor.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Denne enheten støtter ikke Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Søk etter sensorer';

  @override
  String get sensorsScanning => 'Søker…';

  @override
  String get sensorsStopScan => 'Stopp';

  @override
  String get sensorsNoDevices => 'Ingen pulssensorer funnet ennå.';

  @override
  String get sensorsAvailableSection => 'Tilgjengelige sensorer';

  @override
  String get sensorsSavedSection => 'Lagret sensor';

  @override
  String get sensorsConnect => 'Koble til';

  @override
  String get sensorsConnecting => 'Kobler til…';

  @override
  String get sensorsConnected => 'Tilkoblet';

  @override
  String get sensorsDisconnect => 'Koble fra';

  @override
  String get sensorsForget => 'Glem';

  @override
  String get sensorsConnectionFailed => 'Kunne ikke koble til. Prøv igjen.';

  @override
  String get sensorsPermissionRequired =>
      'Bluetooth-tillatelse kreves for å finne sensorer.';

  @override
  String get sensorsUnknownDevice => 'Ukjent sensor';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Effekt';

  @override
  String get sensorsPowerHelp =>
      'Koble til en Bluetooth-effektmåler for å se effekten din live.';

  @override
  String get sensorsNoPowerDevices => 'Ingen effektmålere funnet ennå.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadens';

  @override
  String get sensorsCadenceHelp =>
      'Koble til en Bluetooth-kadenssensor for å se kadensen din live.';

  @override
  String get sensorsNoCadenceDevices => 'Ingen kadenssensorer funnet ennå.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Ekstern krasjrapportering';

  @override
  String get diagnosticsRemoteEnable => 'Send krasjrapporter';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Send krasj- og feilrapporter til en diagnoseserver. Dette er atskilt fra lokal diagnostikk; du kan slå på begge, én eller ingen.';

  @override
  String get diagnosticsRemoteActive => 'Krasjrapporter sendes';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Ekstern krasjrapportering er ikke tilgjengelig i denne versjonen.';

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
  String get unitsTitle => 'Enheter';

  @override
  String get unitsSubtitle => 'Enheter for distanse, hastighet, høyde og vekt';

  @override
  String get unitsSystemDefault => 'Følg enhetens region';

  @override
  String get unitsMetric => 'Metrisk (km, kg)';

  @override
  String get unitsImperial => 'Imperisk (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Serveren prøvde å omdirigere til en usikker tilkobling. Forespørselen ble blokkert for å beskytte påloggingsinformasjonen din.';

  @override
  String get errorTooManyRedirects =>
      'Serveren omdirigerte for mange ganger. Sjekk serveradressen.';

  @override
  String get audioAnnouncementsTitle => 'Lydmeldinger';

  @override
  String get audioAnnouncementsSubtitle =>
      'Talemeldinger om distanse, tid, tempo eller fart';

  @override
  String get audioAnnouncementsMasterSwitch => 'Les opp aktivitetsfremgang';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Sier distansen, tiden, tempoet eller farten din høyt under et opptak';

  @override
  String get audioAnnouncementsDuckSwitch => 'Demp annen lyd mens det snakkes';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Reduserer midlertidig volumet på annen lyd under hver melding';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Meld under disse aktivitetene';

  @override
  String get audioAnnouncementsByDistance => 'Distanse';

  @override
  String get audioAnnouncementsByTime => 'Tid';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Hver $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Hvert $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Reduser intervall';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Øk intervall';

  @override
  String get audioAnnouncementsPreview => 'Spill av eksempel';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Forhåndsvisning av kunngjøring er ikke tilgjengelig på denne enheten';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Endringene gjelder fra neste opptak.';

  @override
  String get recordingViewStats => 'Statistikk';

  @override
  String get activitySplitCurrent => 'Gjeldende delstrekning';

  @override
  String get activitySplitLast => 'Forrige delstrekning';

  @override
  String get activityLap => 'Runde';

  @override
  String activityLapNumber(int number) {
    return 'Runde $number';
  }

  @override
  String get activityLapLast => 'Forrige runde';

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
  String get activityLapsHeading => 'Runder';

  @override
  String get recordingScreenSettingsTitle => 'Opptaksskjerm';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Hva et opptak viser når det starter';

  @override
  String get recordingScreenSettingsDescription =>
      'Velg visningen et nytt opptak starter med. Du kan bytte mellom statistikk og kart når som helst; det endrer ikke denne innstillingen.';

  @override
  String get splitSettingsTitle => 'Delstrekninger';

  @override
  String get splitSettingsSubtitle =>
      'Lengden på en delstrekning for hver aktivitet';

  @override
  String get splitSettingsDescription =>
      'Delstrekninger vises under opptaket, og lydmeldinger leses opp ved slutten av hver delstrekning.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Favorittaktiviteter';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Aktivitetene som vises først';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Disse fire aktivitetene vises først når du velger en aktivitet, i appen og på klokken. De andre finner du under Flere aktiviteter.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favoritt $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Lydmeldinger leses opp ved slutten av hver delstrekning. Angi lengden under Delstrekninger.';

  @override
  String get recordingViewMap => 'Kart';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distanse $distance. Tid $duration. Runde: $lapMetric. Totalt: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Intet tempo';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value per kilometer';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value per engelsk mil';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Runde $lap. Tid $duration. Distanse $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Logg inn på nytt for å importere helsedataene dine.';

  @override
  String get errorHealthDataImportFailed =>
      'Kunne ikke importere helsedataene dine. Prøv på nytt.';

  @override
  String get errorHealthDataRefused => 'Serveren godtok ikke denne verdien.';

  @override
  String get errorHealthDataSourceLimit =>
      'Kontoen din har allerede helsedata fra så mange apper som serveren tar imot. Data fra en ny app kan ikke importeres.';

  @override
  String get healthDataTitle => 'Daglige helsedata';

  @override
  String get healthDataSettingsSubtitle =>
      'Importer skritt, søvn, vekt og vann';

  @override
  String healthDataSetupIntro(String store) {
    return 'Velg hva Endurain får lese fra $store og sende til serveren din. Ingenting sendes før du starter en import eller slår på automatisk import.';
  }

  @override
  String get healthDataTotalPerDay => 'Totalt per dag';

  @override
  String get healthDataSleepAndRecovery => 'Søvn og restitusjon';

  @override
  String get healthDataSleepDescription =>
      'Stadier, puls, hvilepuls, HRV, oksygenmetning, respirasjon og hudtemperatur gjennom natten';

  @override
  String get healthDataWeightDescription => 'Med kroppsfett, når det er målt';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Med kroppsfett og kroppsvann, når det er målt';

  @override
  String get healthDataHowFarBack => 'Hvor langt tilbake';

  @override
  String get healthDataRange90Days => 'Siste 90 dager';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Sendes til $server. Endurain endrer aldri dataene dine i $store her.';
  }

  @override
  String get healthDataContinue => 'Fortsett';

  @override
  String get healthDataAutoSubtitle =>
      'Når appen åpnes og, hvis det er tillatt, i bakgrunnen';

  @override
  String get healthDataWhatToImport => 'Hva som skal importeres';

  @override
  String get healthDataNothingSelected => 'Ingenting valgt';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dager med skritt',
      one: 'Dag med skritt',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Netter med søvn',
      one: 'Natt med søvn',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vektmålinger',
      one: 'Vektmåling',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dager med vann',
      one: 'Dag med vann',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Ikke importert ennå';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted skritt',
      one: '$formatted skritt',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration søvn';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume vann';
  }

  @override
  String get healthDataImport => 'Importer';

  @override
  String healthDataImportFrom(String store) {
    return 'Importer fra $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importer $count dager',
      one: 'Importer $count dag',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importerer: $done av $total dager';
  }

  @override
  String get healthDataStop => 'Stopp';

  @override
  String get healthDataStopping => 'Stopper…';

  @override
  String get healthDataUpToDate => 'Oppdatert';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Siste import: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Den siste importen ble ikke fullført';

  @override
  String get healthDataNoneFound => 'Fant ingen helsedata for disse dagene.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Tilgangen til Endurain kan være slått av. iOS sier ikke fra til apper når den er det.';

  @override
  String get healthDataHowToChangeIos =>
      'Åpne Helse-appen, trykk på profilbildet ditt, deretter Apper og tjenester, og velg Endurain. Slå på dataene du vil importere.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Ikke tillatt i Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect deler bare eldre dager hvis du tillater «Tilgang til tidligere data».';

  @override
  String get healthDataHistoryLimitIos =>
      'Eldre dager vises ikke fordi Endurain bare får lese den nyeste historikken din i Helse. For å importere dem åpner du Helse-appen, trykker på profilbildet ditt, deretter Apper og tjenester, velger Endurain og lar den lese hele historikken din.';

  @override
  String healthDataServerLimit(String date) {
    return 'Serveren din tar imot helsedata fra og med $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dager siden $date. Importen omfatter hele perioden.';
  }

  @override
  String get healthDataImportedEmpty => 'Ingenting er importert ennå.';

  @override
  String get healthDataInstallDescription =>
      'Health Connect kreves for å importere helsedata. Installer eller oppdater den for å fortsette.';

  @override
  String get healthDataSignInTitle => 'Logg inn på nytt for å importere';

  @override
  String get healthDataSignInMessage =>
      'Serveren din må vite hvilken app som sender disse dataene. Du logget inn før Endurain begynte å oppgi det.';

  @override
  String get healthDataSignInKeepsData =>
      'Opptakene og innstillingene dine blir værende på denne telefonen.';

  @override
  String get healthDataSignInButton => 'Logg inn på nytt';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from til $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Endring i hudtemperatur';
}
