// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get error => 'Fejl';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Annuller';

  @override
  String get save => 'Gem';

  @override
  String get back => 'Tilbage';

  @override
  String get requiredField => 'Dette felt er påkrævet';

  @override
  String get invalidUrl => 'Indtast en gyldig URL';

  @override
  String get errorActivityUploadFailed => 'Aktiviteten kunne ikke uploades';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Aktiviteten kunne ikke uploades: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Filformatet understøttes ikke';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Filen er beskadiget eller kunne ikke læses';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Der blev ikke fundet nogen aktiviteter i filen';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Noget gik galt under importen af aktiviteten. Prøv igen.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Aktivitetsudbyderen er ikke tilgængelig lige nu. Prøv igen senere.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Upload af aktiviteter er endnu ikke konfigureret';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Den midlertidige aktivitetsfil kunne ikke slettes';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Filen til upload af aktiviteten kunne ikke forberedes';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Denne lokale aktivitet kunne ikke findes';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Den lokale aktivitet kunne ikke slettes';

  @override
  String get errorLocalDataDeleteFailed =>
      'Logget ud, men nogle lokale data kunne ikke slettes';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Afslut eller kassér den aktuelle optagelse, før du sletter lokale data';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Disse data blev gemt af en nyere version af Endurain. Opdater appen for at åbne dem.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Denne konto er allerede ved at blive slettet';

  @override
  String get errorAccountDeletionFailed =>
      'Kontoen kunne ikke slettes. Prøv igen';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Du er serverens eneste administrator. Gør en anden bruger til administrator, før du sletter din konto';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Kontooplysningerne kunne ikke indlæses. Prøv igen';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Adgangskoden eller koden er forkert';

  @override
  String get errorActivityLocalGpxMissing =>
      'Den lokale aktivitetsfil er ikke tilgængelig';

  @override
  String get errorActivityLocalLoadFailed =>
      'Lokale aktiviteter kunne ikke indlæses';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Denne aktivitet kunne ikke gemmes';

  @override
  String get errorActivityLocalSaveFailed =>
      'Aktiviteten kunne ikke gemmes lokalt';

  @override
  String get errorFetchProvidersFailed => 'Loginudbydere kunne ikke indlæses';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Loginudbydere kunne ikke indlæses: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Serverindstillinger kunne ikke indlæses';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Serverindstillinger kunne ikke indlæses: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Kunne ikke konvertere træningen til en aktivitetsfil';

  @override
  String get errorHealthImportFailed => 'Kunne ikke importere træning';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Kunne ikke importere træning: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Adgang til sundhedsdata blev nægtet';

  @override
  String get errorHealthUnavailable =>
      'Sundhedsdata er ikke tilgængelige på denne enhed';

  @override
  String get errorHealthReadFailed => 'Kunne ikke læse sundhedsdata';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Dine helbredsdata kunne ikke indlæses. Prøv igen.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Din ændring kunne ikke gemmes. Prøv igen.';

  @override
  String get errorHealthEntryChanged =>
      'Dette er i mellemtiden blevet ændret et andet sted. Tjek det, og gem igen.';

  @override
  String get errorHealthEntryExists =>
      'Du har allerede din egen post for denne dag. Gem igen for at ændre den.';

  @override
  String get errorHealthEntryInvalid =>
      'Serveren accepterede ikke disse værdier. Tjek dem, og prøv igen.';

  @override
  String get errorHealthFastOverlaps =>
      'Denne faste overlapper en anden, eller en anden faste er stadig i gang.';

  @override
  String get errorHealthSaveFailed => 'Træningen kunne ikke gemmes i sundhed';

  @override
  String get errorLoginError => 'Kunne ikke logge ind';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Kunne ikke logge ind: $details';
  }

  @override
  String get errorLoginFailed => 'Login mislykkedes';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Login mislykkedes: $details';
  }

  @override
  String get errorMfaVerificationError => 'MFA-koden kunne ikke bekræftes';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'MFA-koden kunne ikke bekræftes: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA-bekræftelse mislykkedes';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA-bekræftelse mislykkedes: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Der blev ikke modtaget noget sessions-id fra serveren';

  @override
  String get errorMfaSessionMissing =>
      'Din login-session gik tabt. Log ind igen.';

  @override
  String get errorSsoCallbackFailed =>
      'Single sign-on kunne ikke gennemføres. Prøv igen.';

  @override
  String get errorNotAuthenticated => 'Du er ikke logget ind';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Loginverifikatoren blev ikke fundet. Start login forfra.';

  @override
  String get errorServerUrlNotConfigured => 'Server-URL er ikke konfigureret';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Denne server kræver en sikker (HTTPS-)forbindelse';

  @override
  String get errorSessionExpired => 'Din session er udløbet. Log ind igen.';

  @override
  String get errorSsoTokenExchangeError => 'SSO-login kunne ikke fuldføres';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'SSO-login kunne ikke fuldføres: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Tokenudveksling mislykkedes';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Tokenudveksling mislykkedes: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Anmodningen fik timeout. Tjek din forbindelse, og prøv igen.';

  @override
  String get errorNetworkUnavailable =>
      'Kunne ikke nå serveren. Tjek din forbindelse og serveradressen';

  @override
  String get errorSecureConnectionFailed =>
      'Kunne ikke oprette en sikker forbindelse til serveren. Tjek, at dens certifikat er gyldigt og godkendt af denne enhed, og at enhedens dato og klokkeslæt er korrekte.';

  @override
  String get errorServerUpgradeInProgress =>
      'Serveren er ved at blive opgraderet. Prøv igen senere.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Denne server kører en ældre version af Endurain. Appen kræver Endurain $minimumVersion eller nyere.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Kan ikke slette fra sikker lagring. Enhedens lagring er muligvis ikke tilgængelig.';

  @override
  String get errorSecureStorageReadFailed =>
      'Kan ikke læse fra sikker lagring. Enhedens lagring er muligvis ikke tilgængelig.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Kan ikke skrive til sikker lagring. Enhedens lagring er muligvis ikke tilgængelig.';

  @override
  String get errorSettingSaveFailed => 'Denne indstilling kunne ikke gemmes';

  @override
  String get errorUnexpectedResponseFormat =>
      'Serveren returnerede et uventet svar';

  @override
  String get errorUnsupportedHttpMethod => 'HTTP-metoden understøttes ikke';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'HTTP-metoden understøttes ikke: $details';
  }

  @override
  String get errorSignUpFailed => 'Kontoen kunne ikke oprettes';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Kontoen kunne ikke oprettes: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Bekræftelsesmailen kunne ikke sendes igen. Prøv igen senere.';

  @override
  String get errorSignUpUsernameTaken => 'Det brugernavn er allerede taget';

  @override
  String get errorSignUpDisabled => 'Denne server tager ikke imod nye konti';

  @override
  String get errorSignUpStepUnsupported =>
      'Serveren svarede på tilmeldingen med et trin, som denne version af appen ikke understøtter. Opdater appen, og prøv igen.';

  @override
  String get errorLoginInvalidCredentials =>
      'Forkert brugernavn eller adgangskode. Hvis du har tilmeldt dig for nylig, venter din konto måske stadig på bekræftelse af e-mailen eller godkendelse fra en administrator.';

  @override
  String get loginTitle => 'Log ind';

  @override
  String get login => 'Log ind';

  @override
  String get logout => 'Log ud';

  @override
  String get logoutConfirmTitle => 'Log ud';

  @override
  String get logoutConfirmMessage => 'Er du sikker på, at du vil logge ud?';

  @override
  String get legacyDataTitle => 'Aktiviteter fra før serveropdateringen';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Denne enhed har aktiviteter gemt for en konto på denne server fra før serveren blev opdateret. Er de dine, $username? Hvis de er, bliver dem, der stadig venter, uploadet til din konto.';
  }

  @override
  String get legacyDataMessage =>
      'Denne enhed har aktiviteter gemt for en konto på denne server fra før serveren blev opdateret. Tilhører de den konto, du lige har logget ind med? Hvis de gør, bliver dem, der stadig venter, uploadet til den.';

  @override
  String get legacyDataConfirm => 'De er mine';

  @override
  String get legacyDataDecline => 'Ikke mine';

  @override
  String get errorActivityUploadLimit =>
      'Serveren har for mange af dine uploads i gang. Appen prøver igen senere.';

  @override
  String get errorPasswordChangeFailed => 'Adgangskoden kunne ikke ændres';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Adgangskoden kunne ikke ændres: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Serveren bad om et login-trin, som denne version af appen ikke understøtter. Opdater appen, og prøv igen.';

  @override
  String get errorSsoEmailMissing =>
      'Din identitetsudbyder delte ikke en e-mailadresse, som er nødvendig for at oprette din konto.';

  @override
  String get errorSsoEmailUnverified =>
      'Din identitetsudbyder har ikke bekræftet din e-mailadresse. Bekræft den der, og prøv igen.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Ingen konto matcher dette login, og serveren opretter ikke konti automatisk. Spørg din administrator.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'En konto bruger allerede denne e-mailadresse, men denne udbyder kan ikke logge ind på den. Log ind på en anden måde, eller spørg din administrator.';

  @override
  String get errorSsoApprovalPending =>
      'Din konto venter på godkendelse fra en administrator.';

  @override
  String get errorSsoAccountDisabled =>
      'Denne konto er deaktiveret. Kontakt din administrator.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Denne server tillader ikke single sign-on fra denne app. Bed din administrator om at tilføje com.endurain.endurain:/auth/sso/callback til ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Din administrator kræver totrinsbekræftelse. Opsæt det i Endurains webapp, og prøv igen.';

  @override
  String get errorActivityFileTooLarge =>
      'Aktivitetsfilen er for stor til denne server';

  @override
  String get errorActivityUnsupportedFileType =>
      'Denne server accepterer ikke denne type aktivitetsfil';

  @override
  String get errorTooManyRequests =>
      'For mange forsøg. Vent lidt, og prøv igen.';

  @override
  String get passwordChangeTitle => 'Vælg en ny adgangskode';

  @override
  String get passwordChangeMessage =>
      'En administrator har angivet din adgangskode. Vælg en ny for at afslutte login.';

  @override
  String get newPassword => 'Ny adgangskode';

  @override
  String get confirmNewPassword => 'Bekræft ny adgangskode';

  @override
  String get passwordsDoNotMatch => 'Adgangskoderne er ikke ens';

  @override
  String get changePassword => 'Skift adgangskode';

  @override
  String get logoutServerFailedWarning =>
      'Kunne ikke logge ud fra serveren, men loggede ud lokalt';

  @override
  String get logoutAndDeleteLocalData => 'Log ud og slet lokale data';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Aktiviteter, ruter, sundhedsimporter og ursessioner gemt på denne enhed bliver slettet, også aktiviteter, der endnu ikke er uploadet. Dette kan ikke fortrydes.';

  @override
  String get deleteAccount => 'Slet konto';

  @override
  String get deleteAccountWarning =>
      'Dette sletter permanent din Endurain-konto og alt, hvad serveren gemmer om den: aktiviteter, sundhedsdata, udstyr og indstillinger. Aktiviteter og sundhedsimporter, der er gemt på denne enhed, slettes også.';

  @override
  String get deleteAccountInWebApp =>
      'Din konto logger ind via en identitetsudbyder, så sletningen bekræftes med et nyt login i Endurain-webappen. Åbn webappen, og slet kontoen i dens sikkerhedsindstillinger. Brug derefter »Log ud og slet lokale data« her for at fjerne det, denne enhed gemmer.';

  @override
  String get deleteAccountOpenWebApp => 'Åbn webappen';

  @override
  String get deleteAccountConfirmTitle => 'Vil du slette din konto?';

  @override
  String get deleteAccountConfirmMessage =>
      'Din konto og alle dens data slettes permanent. Dette kan ikke fortrydes.';

  @override
  String get deleteAccountDone => 'Din konto er slettet.';

  @override
  String get ssoBrowserLaunchFailed =>
      'SSO-login kunne ikke åbnes i systembrowseren';

  @override
  String ssoSignInWith(String provider) {
    return 'Log ind med $provider';
  }

  @override
  String get ssoOrDivider => 'ELLER';

  @override
  String get next => 'Næste';

  @override
  String get username => 'Brugernavn';

  @override
  String get usernameHint => 'Indtast dit brugernavn';

  @override
  String get password => 'Adgangskode';

  @override
  String get passwordHint => 'Indtast din adgangskode';

  @override
  String get showPassword => 'Vis adgangskode';

  @override
  String get mfaTitle => 'Tofaktorgodkendelse';

  @override
  String get mfaCode => 'MFA-kode';

  @override
  String get mfaCodeHint => 'Indtast den 6-cifrede kode';

  @override
  String get mfaCodeRequired => 'Indtast MFA-koden';

  @override
  String get mfaBackupCode => 'Backupkode';

  @override
  String get mfaBackupCodeHint => 'Indtast en af dine backupkoder på 8 tegn';

  @override
  String get mfaUseBackupCode => 'Brug en backupkode';

  @override
  String get mfaUseAuthenticatorCode => 'Brug en kode fra godkendelsesappen';

  @override
  String get verify => 'Bekræft';

  @override
  String get signUpLink => 'Har du ikke en konto? Tilmeld dig';

  @override
  String get signUpCreateAccount => 'Opret konto';

  @override
  String get signUpName => 'Navn';

  @override
  String get signUpEmail => 'E-mail';

  @override
  String get signUpConfirmPassword => 'Bekræft adgangskode';

  @override
  String get signUpPasswordFromEmail =>
      'Du vælger din adgangskode via det link, vi sender dig på e-mail.';

  @override
  String get signUpInvalidUsername =>
      'Brug kun bogstaverne a–z uden accenter, tal, punktummer, bindestreger og understregninger';

  @override
  String get signUpInvalidEmail => 'Indtast en gyldig e-mailadresse';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Brug mindst $min tegn';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Tjek din e-mail. Åbn linket, vi sendte til $email, for at bekræfte adressen og vælge din adgangskode.';
  }

  @override
  String get signUpAwaitApproval =>
      'Din konto er oprettet. En administrator skal godkende den, før du kan logge ind.';

  @override
  String get signUpReady => 'Din konto er oprettet. Du kan logge ind nu.';

  @override
  String get signUpBackToLogin => 'Tilbage til login';

  @override
  String get signUpResendVerification => 'Send bekræftelsesmail igen';

  @override
  String get signUpResendSent =>
      'Hvis denne adresse venter på bekræftelse, er en ny e-mail på vej.';

  @override
  String get activityDiscard => 'Kassér';

  @override
  String get activityDiscardConfirmMessage =>
      'Dette sletter de registrerede punkter for denne aktivitet.';

  @override
  String get activityDiscardConfirmTitle => 'Kassér aktiviteten?';

  @override
  String get activityLocationPermissionDenied =>
      'Placeringstilladelse er påkrævet for at registrere en aktivitet.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Placeringstilladelsen er blokeret. Åbn indstillingerne for at tillade placeringsadgang.';

  @override
  String get activityLocationPrecisionRequired =>
      'Registrering kræver præcis placering. Åbn indstillingerne for at tillade præcis placering.';

  @override
  String get activityLocationServiceDisabled =>
      'Placeringstjenester er deaktiveret.';

  @override
  String get activityLocationStreamFailed =>
      'Placeringsopdateringerne stoppede uventet.';

  @override
  String get activityGpxGenerationFailed =>
      'Aktivitetens GPX-fil kunne ikke oprettes.';

  @override
  String get activityLocalSaveFailed =>
      'Denne aktivitet kunne ikke gemmes på denne enhed.';

  @override
  String get activityOpenSettings => 'Åbn indstillinger';

  @override
  String get activityPause => 'Pause';

  @override
  String get activityRecordingEmpty =>
      'Der blev ikke registreret nogen GPS-punkter.';

  @override
  String get activityRecordingFailed => 'Registreringen mislykkedes.';

  @override
  String get activityResume => 'Genoptag';

  @override
  String get activityRetryUpload => 'Prøv upload igen';

  @override
  String get activityDone => 'Færdig';

  @override
  String get activityViewHistory => 'Vis historik';

  @override
  String get activityDeleteLocal => 'Slet lokal kopi';

  @override
  String get activityExportFile => 'Del aktivitetsfil';

  @override
  String get activityExportFileSubject => 'Endurain-aktivitet';

  @override
  String get activityDeleteLocalConfirmTitle => 'Slet lokal aktivitet?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Dette fjerner den lokale aktivitetspost og aktivitetsfilen fra denne enhed.';

  @override
  String get activityStart => 'Start';

  @override
  String get activityTrackingNotificationTitle => 'Registrerer aktivitet';

  @override
  String get activityTrackingNotificationText =>
      'Endurain sporer din placering for at registrere denne aktivitet.';

  @override
  String get activityStatDistance => 'Distance';

  @override
  String get activityStatDuration => 'Tid';

  @override
  String get activityStatElapsedTime => 'Forløbet tid';

  @override
  String get activityStatSpeed => 'Hastighed';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Maks. hastighed';

  @override
  String get activityStatElevationGain => 'Stigning';

  @override
  String get activityStatHeartRate => 'Puls';

  @override
  String get activityStatAvgHeartRate => 'Gns. puls';

  @override
  String get activityStatPower => 'Effekt';

  @override
  String get activityStatAvgPower => 'Gns. effekt';

  @override
  String get activityStatCadence => 'Kadence';

  @override
  String get activityStatAvgCadence => 'Gns. kadence';

  @override
  String get activityStop => 'Stop';

  @override
  String get activityStopAndSave => 'Stop og gem';

  @override
  String get activityStopConfirmMessage =>
      'Vælg, om du vil beholde denne registrering eller kassere den.';

  @override
  String get activityStopConfirmTitle => 'Afslut aktiviteten?';

  @override
  String get activityStopping => 'Stopper';

  @override
  String get activityTypeHike => 'Vandretur';

  @override
  String get activityTypeLabel => 'Aktivitetstype';

  @override
  String get activityTypeOther => 'Andet';

  @override
  String get activityTypeRide => 'Cykling';

  @override
  String get activityTypeRun => 'Løb';

  @override
  String get activityTypeWalk => 'Gåtur';

  @override
  String get activityTypeTrailRun => 'Trailløb';

  @override
  String get activityTypeTrackRun => 'Baneløb';

  @override
  String get activityTypeGravelRide => 'Gravelcykling';

  @override
  String get activityTypeMtbRide => 'Mountainbike';

  @override
  String get activityTypeCommutingRide => 'Pendlercykling';

  @override
  String get activityTypeEbikeRide => 'El-cykel';

  @override
  String get activityTypeEbikeMountainRide => 'El-mountainbike';

  @override
  String get activityTypeSnowShoeing => 'Snesko';

  @override
  String get activityTypeSailing => 'Sejlads';

  @override
  String get activityTypeRowing => 'Roning';

  @override
  String get activityTypeKayaking => 'Kajak';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddling';

  @override
  String get activityTypeSurf => 'Surfing';

  @override
  String get activityTypeWindsurf => 'Windsurfing';

  @override
  String get activityTypeOpenWaterSwimming => 'Åbent vand-svømning';

  @override
  String get activityTypeAlpineSki => 'Alpint skiløb';

  @override
  String get activityTypeNordicSki => 'Langrend';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Skøjteløb';

  @override
  String get activityTypeInlineSkating => 'Rulleskøjteløb';

  @override
  String get activityTypeGroupRunning => 'Løb';

  @override
  String get activityTypeGroupCycling => 'Cykling';

  @override
  String get activityTypeGroupWalking => 'Gåtur og vandring';

  @override
  String get activityTypeGroupWater => 'Vandsport';

  @override
  String get activityTypeGroupWinter => 'Vintersport';

  @override
  String get activityTypeMore => 'Flere aktiviteter';

  @override
  String get activityUploadFailed => 'Upload mislykkedes';

  @override
  String get activityUploadCleanupFailed =>
      'Uploadet, men oprydning mislykkedes';

  @override
  String get activityUploadReady => 'Klar til upload';

  @override
  String get activityUploadAwaitingSignIn =>
      'Gemt på denne enhed. Den uploades, når du logger ind.';

  @override
  String get activityUploaded => 'Uploadet';

  @override
  String get activityUploading => 'Uploader';

  @override
  String get activityUploadStatusPending => 'Afventer';

  @override
  String get activityUploadStatusUploaded => 'Uploadet';

  @override
  String get activityUploadStatusFailed => 'Mislykkedes';

  @override
  String get activityHistoryTitle => 'Aktivitetshistorik';

  @override
  String get activityHistorySettingsSubtitle =>
      'Gennemførte aktiviteter gemt på denne enhed';

  @override
  String get activityRetainUploadedFiles => 'Behold uploadede aktivitetsfiler';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Gemmer gennemførte aktivitetsfiler i appens private lagring efter upload.';

  @override
  String get activityAutoPauseTitle => 'Automatisk pause';

  @override
  String get activityAutoPauseSubtitle =>
      'Sætter automatisk pause, når du holder op med at bevæge dig';

  @override
  String get activityAutoPauseToggleLabel => 'Sæt automatisk pause';

  @override
  String get activityAutoPauseToggleDescription =>
      'Sætter optagelsen på pause, når du holder op med at bevæge dig, og genoptager den, når du bevæger dig igen.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Vælg, hvor længe der skal gå uden bevægelse, før der sættes pause.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Wear OS-appen bruger også denne indstilling. Den sætter på pause, så snart du stopper, uden forsinkelsen. Automatisk pause virker kun for aktiviteter, som uret understøtter. En træning, der allerede er i gang på uret, beholder den indstilling, den startede med.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Apple Watch-appen bruger også disse indstillinger. En træning, der allerede er i gang på uret, beholder den indstilling, den startede med.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds sekunder';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Puls fra Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Optager puls fra enheder som AirPods Pro 3. Når du starter en optagelse, afsluttes en træning, der er i gang i en anden app. Bruges ikke, mens en Bluetooth-pulsmåler er tilsluttet.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Vil du bruge puls fra Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Så optages puls fra enheder som AirPods Pro 3. iOS tillader det kun, mens Endurain kører en træning, og det afslutter en træning, der er i gang i en anden app. Du kan ændre det senere i Indstillinger > Sensorer.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Brug puls';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Brug ikke';

  @override
  String get activityAutoPausedIndicator => 'Automatisk pause';

  @override
  String get activityPausedIndicator => 'Sat på pause';

  @override
  String get activityLiveActivityStale =>
      'Åbn Endurain for at fortsætte optagelsen';

  @override
  String get startCountdownSettingsTitle => 'Nedtælling før start';

  @override
  String get startCountdownSettingsSubtitle =>
      'Tæl ned, før optagelsen starter';

  @override
  String get startCountdownToggleLabel => 'Tæl ned før start';

  @override
  String get startCountdownToggleDescription =>
      'Giver dig tid til at lægge telefonen væk, før optagelsen begynder.';

  @override
  String get startCountdownDurationHelperText =>
      'Vælg, hvor længe nedtællingen varer.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds sekunder';
  }

  @override
  String get startCountdownVoiceLabel => 'Læs nedtællingen op';

  @override
  String get startCountdownVoiceDescription =>
      'Læser de sidste sekunder op og siger, når optagelsen er startet.';

  @override
  String get activityStartCountdownTitle => 'Optagelsen starter om';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Sekunder tilbage: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Start nu';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Optagelse startet';

  @override
  String get audioAnnouncementsAutoPaused => 'Optagelse sat på pause';

  @override
  String get audioAnnouncementsAutoResumed => 'Optagelse genoptaget';

  @override
  String get activityHistoryEmpty =>
      'Ingen gennemførte aktiviteter gemt på denne enhed.';

  @override
  String get activityHistoryLoadFailed =>
      'Lokale aktiviteter kunne ikke indlæses.';

  @override
  String get activityHistoryRefresh => 'Opdater';

  @override
  String get activityHistoryLocalActivities => 'Lokale aktiviteter';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Varighed: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distance: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Upload: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Indlæs mere';

  @override
  String get activityHistoryDetailsTitle => 'Aktivitetsoplysninger';

  @override
  String get activityHistoryDetailsMissing =>
      'Denne lokale aktivitet er ikke længere tilgængelig.';

  @override
  String get activityHistorySummary => 'Oversigt';

  @override
  String get activityHistoryActions => 'Handlinger';

  @override
  String get activityHistoryType => 'Type';

  @override
  String get activityHistoryStartedAt => 'Startet';

  @override
  String get activityHistoryEndedAt => 'Afsluttet';

  @override
  String get activityHistoryDurationLabel => 'Varighed';

  @override
  String get activityHistoryDistanceLabel => 'Distance';

  @override
  String get activityHistoryAverageSpeed => 'Gennemsnitshastighed';

  @override
  String get activityHistoryPointCount => 'GPS-punkter';

  @override
  String get activityHistoryUploadStatusLabel => 'Upload';

  @override
  String get activityHistoryFileStatus => 'Aktivitetsfil';

  @override
  String get activityRouteMapSemanticsLabel => 'Kort over aktivitetens rute';

  @override
  String get activityHistoryFileAvailable => 'Gemt på denne enhed';

  @override
  String get activityHistoryFileMissing => 'Ikke tilgængelig på denne enhed';

  @override
  String get recordTab => 'Optag';

  @override
  String get myLocation => 'Min placering';

  @override
  String get mapSemanticsLabel => 'Kort over din position og den optagede rute';

  @override
  String get settingsTab => 'Indstillinger';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® er et registreret varemærke tilhørende João Vitória Silva';

  @override
  String get settingsScreen => 'Indstillinger';

  @override
  String get settingsSectionAccount => 'Konto';

  @override
  String get settingsSectionGeneral => 'Generelt';

  @override
  String get settingsSectionRecording => 'Optagelse';

  @override
  String get settingsSectionDevices => 'Enheder og integrationer';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsSectionPrivacySupport => 'Privatliv og support';

  @override
  String get deviceAccessTitle => 'Enhedsadgang';

  @override
  String get deviceAccessSubtitle =>
      'Administrer adgang til placering og sundhedsdata';

  @override
  String get deviceAccessLocationSection => 'Placering';

  @override
  String get deviceAccessHealthSection => 'Sundhedsdata';

  @override
  String get deviceAccessLocationTitle => 'Placeringsadgang';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Adgang til Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Tilladt';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth er slået fra';

  @override
  String get deviceAccessBluetoothBlocked => 'Blokeret i systemindstillinger';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Ikke tilladt';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Ikke tilgængelig på denne enhed';

  @override
  String get deviceAccessChecking => 'Kontrollerer adgang…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Placeringstjenester er slået fra';

  @override
  String get deviceAccessLocationAlways => 'Tilladt hele tiden';

  @override
  String get deviceAccessLocationWhileUsing => 'Tilladt, mens du bruger appen';

  @override
  String get deviceAccessLocationApproximate =>
      'Tilladt, kun omtrentlig placering';

  @override
  String get deviceAccessLocationBlocked => 'Blokeret i systemindstillinger';

  @override
  String get deviceAccessLocationNotAllowed => 'Ikke tilladt';

  @override
  String get deviceAccessHealthUnavailable => 'Ikke tilgængelig på denne enhed';

  @override
  String get deviceAccessHealthRequired => 'Health Connect er påkrævet';

  @override
  String get deviceAccessHealthSetUp => 'Adgang til sundhedsdata konfigureret';

  @override
  String get deviceAccessHealthNeedsAttention => 'Adgang kræver opmærksomhed';

  @override
  String get deviceAccessHealthNotAllowed => 'Ikke tilladt';

  @override
  String get language => 'Sprog';

  @override
  String get languageSystemDefault => 'Systemstandard';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Log ind';

  @override
  String get signInConnectServerSubtitle =>
      'Registrer offline nu, og synkroniser dine aktiviteter senere';

  @override
  String get serverSettingsTitle => 'Serverindstillinger';

  @override
  String connectedToServer(String server) {
    return 'Forbundet til $server';
  }

  @override
  String get loggedIn => 'Logget ind';

  @override
  String get serverNotSecure => 'Ikke sikker (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Din Endurain-server skal opdateres til $minimumVersion eller nyere. Indtil da bliver aktiviteter på denne telefon og uploades efter opdateringen.';
  }

  @override
  String get serverSignInHintBanner =>
      'Aktiviteter gemmes på denne telefon. Log ind på din Endurain-server for at uploade dem.';

  @override
  String get serverSignInHintDismiss => 'Skjul';

  @override
  String get notConfigured => 'Ikke konfigureret';

  @override
  String get notLoggedIn => 'Ikke logget ind';

  @override
  String get serverUrl => 'Server-URL';

  @override
  String get serverProtocol => 'Protokol';

  @override
  String get serverUrlHint => 'eksempel.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Logger ind på $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Usikker forbindelse';

  @override
  String get warnHttpServerUrlMessage =>
      'Denne server-URL bruger almindelig HTTP. Dine loginoplysninger og data overføres uden kryptering. Fortsæt kun, hvis du forstår og accepterer risikoen.';

  @override
  String get warnHttpServerUrlConfirm => 'Fortsæt alligevel';

  @override
  String get tileServerUrl => 'URL til kortfliseserver';

  @override
  String get mapTilesSettingsTitle => 'Kortfliser';

  @override
  String get mapTilesSettingsSubtitle =>
      'Fliseserver, der bruges til at tegne kort';

  @override
  String get mapTilesSettingsNote =>
      'Gælder, mens du er forbundet til denne server. Når du logger ind igen, erstattes den af din servers fliseindstilling, hvis den har en.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Indstillingen for kortfliser kunne ikke indlæses.';

  @override
  String get tryAgain => 'Prøv igen';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Anden fliseservervært';

  @override
  String get tileServerHostWarningMessage =>
      'Fliseserverens vært er forskellig fra din Endurain-servers vært. Fliser indlæses fra en tredjepartsserver. Vil du fortsætte?';

  @override
  String get savedSuccessfully => 'Indstillingerne blev gemt';

  @override
  String get diagnostics => 'Diagnostik';

  @override
  String get diagnosticsSubtitle => 'Lokal nedbrudskontekst';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Privatlivspolitik';

  @override
  String get privacyPolicySubtitle => 'Sådan håndterer Endurain dine data';

  @override
  String get openLinkFailed => 'Linket kunne ikke åbnes';

  @override
  String get diagnosticsTitle => 'Diagnostik';

  @override
  String get diagnosticsCollection => 'Indsamling';

  @override
  String get diagnosticsEnable => 'Indsaml diagnostik';

  @override
  String get diagnosticsEnableSubtitle =>
      'Gem seneste app-hændelser og fejl på denne enhed';

  @override
  String get diagnosticsDisabled =>
      'Indsamling af diagnostik er slået fra. Slå den til for at begynde at registrere app-hændelser og fejl på denne enhed.';

  @override
  String get diagnosticsEmpty =>
      'Der er endnu ikke indsamlet nogen diagnostik.';

  @override
  String get diagnosticsCopy => 'Kopiér';

  @override
  String get diagnosticsCopied => 'Diagnostik kopieret';

  @override
  String get diagnosticsClear => 'Ryd';

  @override
  String get diagnosticsCleared => 'Diagnostik ryddet';

  @override
  String get diagnosticsSummary => 'Oversigt';

  @override
  String get diagnosticsLastUpdated => 'Senest opdateret';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Hændelser: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Fejl: $count';
  }

  @override
  String get diagnosticsEvents => 'Hændelser';

  @override
  String get diagnosticsNoEvents => 'Ingen hændelser indsamlet';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Hændelse: $event';
  }

  @override
  String get diagnosticsErrors => 'Fejl';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Fejl: $type';
  }

  @override
  String get diagnosticsActions => 'Handlinger';

  @override
  String get diagnosticsRawReport => 'Rårapport';

  @override
  String get healthSyncSettingsTitle => 'Sundhedssynkronisering';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importer træning fra din sundhedsplatform';

  @override
  String get healthSyncScreenTitle => 'Sundhedssynkronisering';

  @override
  String get healthAccessScreenTitle => 'Adgang til sundhedsdata';

  @override
  String get healthAccessSettingsSubtitle =>
      'Gem optagelser og importer træninger';

  @override
  String get healthAccessSaveSection => 'Gemning';

  @override
  String get healthAccessImportSection => 'Import';

  @override
  String get healthAccessImportSignedOut =>
      'Log ind på en Endurain-server for at importere træninger.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS fortæller ikke apps, om de må læse data fra Sundhed. Hvis der mangler træninger, når du importerer, så tjek Endurains læseadgang i appen Sundhed.';

  @override
  String get healthAccessHowToChange => 'Sådan ændrer du adgangen';

  @override
  String get healthAccessHowToChangeIos =>
      'Åbn appen Sundhed, tryk på dit profilbillede, derefter på Apps og tjenester, og vælg Endurain. Slå til, hvad Endurain må dele for at gemme dine optagelser, og hvad den må læse for at importere dine træninger.';

  @override
  String get healthAccessAllow => 'Tillad adgang';

  @override
  String get healthAccessWorkouts => 'Træning';

  @override
  String get healthAccessWorkoutRoutes => 'Træningsruter';

  @override
  String get healthAccessHeartRate => 'Puls';

  @override
  String get healthAccessDistance => 'Distance';

  @override
  String get healthAccessEnergy => 'Forbrændt energi';

  @override
  String get healthAccessAllowed => 'Tilladt';

  @override
  String get healthAccessNeedsAttention => 'Kræver opmærksomhed';

  @override
  String get healthAccessManagedBySystem =>
      'Administreret i systemindstillinger';

  @override
  String get healthAccessBlockedTitle => 'Tillad adgang i Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect holder op med at spørge, når adgang er blevet afvist to gange. Åbn Health Connect for at give Endurain lov til at gemme og læse træninger, ruter, distance og puls.';

  @override
  String get healthAccessOpenHealthConnect => 'Åbn Health Connect';

  @override
  String get healthSyncAuthorize => 'Start import';

  @override
  String get healthSyncInstallProvider => 'Installer Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect er påkrævet for at synkronisere træning. Installer det for at fortsætte.';

  @override
  String get healthSyncUnsupported =>
      'Sundhedssynkronisering er ikke tilgængelig på denne enhed.';

  @override
  String get healthSyncSelectAll => 'Vælg alle';

  @override
  String get healthSyncClearSelection => 'Ryd';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importer valgte ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return '$count træningspas importeret.';
  }

  @override
  String get healthSyncNoRouteLabel => 'Ingen GPS-rute';

  @override
  String get healthSyncRouteWithheldLabel => 'Adgang til rute påkrævet';

  @override
  String get healthSyncEmptyState =>
      'Ingen træning fundet i den valgte periode.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Hvis en træning mangler, skal du kontrollere i appen Sundhed, at Endurain har tilladelse til at læse træninger. iOS fortæller ikke Endurain, når denne adgang er slået fra.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Nogle træningspas kan ikke importeres, før der gives adgang til træningsruter. Åbn Health Connect → Tilladelser og tillad træningsruter for Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Udendørs træningspas uden GPS-rute uploades uden kort. Hvis appen Sundhed viser en rute for et af dem, skal du åbne din profil i appen Sundhed, derefter Apps og tjenester, vælge Endurain og slå Træningsruter til.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Nogle ældre træninger mangler måske. Medmindre du tillader \"Adgang til tidligere data\", deler Health Connect kun træninger fra 30 dage før, du første gang gav Endurain adgang, og frem.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Ældre træninger vises ikke, fordi Endurain kun må læse din seneste historik i Sundhed. For at importere dem skal du åbne appen Sundhed, trykke på dit profilbillede, derefter på Apps og tjenester, vælge Endurain og lade den læse hele din historik.';

  @override
  String get healthSyncReviewAccess => 'Gennemgå adgang';

  @override
  String get healthSyncAutoSyncTitle => 'Importer automatisk';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Nye træningspas, når appen åbnes og, hvis det er tilladt, i baggrunden.';

  @override
  String get healthSyncStopImporting => 'Stop import';

  @override
  String get healthSyncStopImportingTitle =>
      'Vil du stoppe med at importere træninger?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automatisk import slås fra, og denne telefon glemmer, hvilke træninger den har importeret for denne server. Importerede aktiviteter bliver i din historik, og Endurain beholder sin adgang til sundhedsdata.';

  @override
  String get healthSyncBadgeNonImportable => 'Kan ikke importeres';

  @override
  String get healthSaveToggleLabel => 'Gem optagelser';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Hver træning, du optager på denne iPhone, føjes til Apple Health med rute, distance og puls. Apple Watch gemmer selv sine træninger.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Hver træning, du optager på denne telefon eller på dit Wear OS-ur, føjes til Health Connect med rute, distance og puls.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain har ikke tilladelse til at gemme træninger.';

  @override
  String get healthSyncViewAvailable => 'Tilgængelige';

  @override
  String get healthSyncViewImported => 'Importerede';

  @override
  String get healthSyncDateRange => 'Træningsperiode';

  @override
  String get healthSyncRange30Days => 'Seneste 30 dage';

  @override
  String get healthSyncRange3Months => 'Seneste 3 måneder';

  @override
  String get healthSyncRange6Months => 'Seneste 6 måneder';

  @override
  String get healthSyncRangeYear => 'Seneste år';

  @override
  String get healthSyncRangeAll => 'Hele historikken';

  @override
  String get healthSyncRangeCustom => 'Tilpasset periode';

  @override
  String get healthSyncImportedEmpty =>
      'Ingen importerede træninger for denne forbindelse.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importeret: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Gendan';

  @override
  String get healthTab => 'Helbred';

  @override
  String get healthGroupRecovery => 'Restitution';

  @override
  String get healthGroupBody => 'Krop';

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
  String get healthMetricWeight => 'Vægt';

  @override
  String get healthMetricSteps => 'Skridt';

  @override
  String get healthMetricWater => 'Vand';

  @override
  String get healthMetricFasting => 'Faste';

  @override
  String get healthMetricBowelMovements => 'Afføring';

  @override
  String get healthFromBaseline => 'I forhold til dit normale niveau';

  @override
  String get healthNoDataToday => 'Ingen data i dag';

  @override
  String get healthNoDataYet => 'Ingen data endnu';

  @override
  String healthTarget(String value) {
    return 'Mål: $value';
  }

  @override
  String get healthNoTarget => 'Intet mål';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent af $target';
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
  String get healthLastFast => 'Seneste faste';

  @override
  String get healthNotFasting => 'Ingen faste';

  @override
  String get healthRangeWeek => '7 dage';

  @override
  String get healthRangeMonth => '30 dage';

  @override
  String get healthRangeQuarter => '90 dage';

  @override
  String get healthRangeYear => 'År';

  @override
  String get healthRangeAll => 'Alt';

  @override
  String healthAveragePerDay(String period) {
    return 'Gennemsnit pr. dag, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Gennemsnit, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Seneste, $day';
  }

  @override
  String get healthBestDay => 'Bedste dag';

  @override
  String get healthBestWeek => 'Bedste uge';

  @override
  String get healthBestMonth => 'Bedste måned';

  @override
  String get healthLongestNight => 'Længste nat';

  @override
  String get healthLowest => 'Laveste';

  @override
  String get healthHighest => 'Højeste';

  @override
  String get healthDaysOnTarget => 'Dage med nået mål';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count af $total';
  }

  @override
  String get healthWeightChange => 'Ændring';

  @override
  String get healthBodyFat => 'Kropsfedt';

  @override
  String get healthDays => 'Dage';

  @override
  String get healthNights => 'Nætter';

  @override
  String get healthEntries => 'Poster';

  @override
  String get healthFasts => 'Faster';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andre kilder',
      one: '$count anden kilde',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Indtastet i Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin via $app';
  }

  @override
  String get healthSourceUnnamed => 'Unavngivet kilde';

  @override
  String get healthWeeklyAverages =>
      'Hvert punkt er den gennemsnitlige dag i en uge.';

  @override
  String get healthMonthlyAverages =>
      'Hvert punkt er den gennemsnitlige dag i en måned.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Din server viser helbredsdata for de seneste $count dage.',
      one: 'Din server viser helbredsdata for den seneste $count dag.',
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
    return '$metric, $period. Gennemsnit $average, laveste $lowest, højeste $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, seneste tendens';
  }

  @override
  String get healthNoRecords => 'Ingen registreringer i denne periode';

  @override
  String get healthGuestTitle => 'Dine helbredsdata samlet ét sted';

  @override
  String get healthGuestMessage =>
      'Log ind på en Endurain-server for at se din søvn, vægt, dine skridt og meget mere.';

  @override
  String get healthServerTooOldTitle => 'Opdater din server';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Dine helbredsdata vises her, når din server er opdateret. Den kører Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Ingen helbredsdata endnu';

  @override
  String get healthLoadFailedTitle => 'Dine helbredsdata kunne ikke indlæses';

  @override
  String get healthRefreshFailed =>
      'Kunne ikke opdatere. Disse værdier er fra tidligere.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Søvn, $start–$end';
  }

  @override
  String get healthAsleep => 'Søvn';

  @override
  String healthSleepScore(String score) {
    return 'Score: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Score: $score, beregnet af Endurain';
  }

  @override
  String get healthStageAwake => 'Vågen';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Let';

  @override
  String get healthStageDeep => 'Dyb';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gange',
      one: '$count gang',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Søvnstadier, fra $start til $end';
  }

  @override
  String get healthDuringTheNight => 'I løbet af natten';

  @override
  String get healthHeartRate => 'Puls';

  @override
  String get healthBloodOxygen => 'Blodets iltindhold';

  @override
  String get healthBreathing => 'Respiration';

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
  String get healthHrvBalanced => 'Balanceret';

  @override
  String get healthHrvUnbalanced => 'Ubalanceret';

  @override
  String get healthHrvLow => 'Lav';

  @override
  String get healthHrvPoor => 'Dårlig';

  @override
  String get healthFastInProgress => 'Faste i gang';

  @override
  String healthFastStarted(String time) {
    return 'Startet: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Du når dit mål: $time';
  }

  @override
  String get healthFastTargetReached => 'Målet er nået';

  @override
  String get healthFastTotal => 'Faster';

  @override
  String get healthFastStreak => 'Nuværende stime';

  @override
  String get healthFastLongestStreak => 'Længste stime';

  @override
  String get healthFastAverage => 'Gns. varighed';

  @override
  String get healthFastTime => 'Samlet tid';

  @override
  String get healthFastCompletion => 'Fuldført';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dage',
      one: '$count dag',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Ét måltid om dagen';

  @override
  String get healthFastCustom => 'Tilpasset';

  @override
  String get healthFastStatusInProgress => 'I gang';

  @override
  String get healthFastStatusCompleted => 'Fuldført';

  @override
  String get healthFastStatusBroken => 'Brudt';

  @override
  String get healthFastStatusCancelled => 'Annulleret';

  @override
  String get healthFastsEmpty => 'Ingen faster endnu';

  @override
  String healthBristolType(String type) {
    return 'Bristol-type $type';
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
  String get healthStoolGreen => 'Grøn';

  @override
  String get healthStoolBlack => 'Sort';

  @override
  String get healthStoolRed => 'Rød';

  @override
  String get healthStoolWhite => 'Hvid';

  @override
  String healthWaterOwnNow(String value) {
    return '$value indtil nu';
  }

  @override
  String get healthAddComposition => 'Tilføj kropssammensætning';

  @override
  String get healthAddStages => 'Tilføj søvnstadier';

  @override
  String get healthEnterTotal => 'Indtast en total';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Det er i fremtiden.';

  @override
  String get healthWaterTotal => 'I alt for dagen';

  @override
  String get healthFastLength => 'Varighed';

  @override
  String get healthOrderUnsavedTitle => 'Kassér den nye rækkefølge?';

  @override
  String get healthOrderUnsavedMessage => 'Du har ikke gemt den endnu.';

  @override
  String get healthLogTitle => 'Hvad vil du registrere?';

  @override
  String get healthLogEntry => 'Tilføj en post';

  @override
  String healthLogMetric(String metric) {
    return 'Registrer: $metric';
  }

  @override
  String get healthEditEntry => 'Rediger post';

  @override
  String get healthDeleteEntry => 'Slet post';

  @override
  String get healthDeleteTitle => 'Slet denne post?';

  @override
  String get healthDeleteMessage =>
      'Den slettes fra din server. Dette kan ikke fortrydes.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Den slettes fra din server, ikke fra $source. Dette kan ikke fortrydes.';
  }

  @override
  String get healthDelete => 'Slet';

  @override
  String get healthDay => 'Dag';

  @override
  String get healthWokeUpOn => 'Vågnede den';

  @override
  String get healthEmptyMessage =>
      'Tilføj din første post, eller importér det, din telefon allerede har.';

  @override
  String healthSaveValue(String value) {
    return 'Gem $value';
  }

  @override
  String get healthFieldRequired => 'Indtast en værdi.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Indtast en værdi fra $lowest til $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Gemmes som din egen post. Endurain bruger den så i stedet for $source, medmindre du sætter $source først i rækkefølgen af dine kilder.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value indtil nu, fra $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Kropsvand';

  @override
  String get healthMuscleMass => 'Muskelmasse';

  @override
  String get healthBoneMass => 'Knoglemasse';

  @override
  String get healthFellAsleep => 'Faldt i søvn';

  @override
  String get healthWokeUp => 'Vågnede';

  @override
  String get healthTimeAsleep => 'Søvntid';

  @override
  String get healthHours => 'Timer';

  @override
  String get healthMinutes => 'Minutter';

  @override
  String get healthSleepTooLong => 'Det er længere end natten.';

  @override
  String get healthStagesTooLong =>
      'Dyb søvn, let søvn og REM-søvn er tilsammen mere end søvntiden.';

  @override
  String get healthNotSet => 'Ikke angivet';

  @override
  String get healthDateTime => 'Dato og klokkeslæt';

  @override
  String get healthStoolType => 'Bristol-afføringstype';

  @override
  String get healthBristol1 => '1. Separate hårde klumper';

  @override
  String get healthBristol2 => '2. Pølseformet og knoldet';

  @override
  String get healthBristol3 => '3. Pølseformet med revner';

  @override
  String get healthBristol4 => '4. Pølseformet, glat og blød';

  @override
  String get healthBristol5 => '5. Bløde klumper med tydelige kanter';

  @override
  String get healthBristol6 => '6. Grødet, med flossede kanter';

  @override
  String get healthBristol7 => '7. Flydende';

  @override
  String get healthStoolColor => 'Farve';

  @override
  String get healthNotes => 'Noter';

  @override
  String get healthStartFast => 'Start en faste';

  @override
  String get healthEditFast => 'Rediger faste';

  @override
  String get healthFastType => 'Fastetype';

  @override
  String get healthFastStart => 'Start';

  @override
  String get healthFastEnd => 'Slut';

  @override
  String get healthFastResult => 'Resultat';

  @override
  String get healthFastEndBeforeStart =>
      'Sluttidspunktet skal ligge efter starttidspunktet.';

  @override
  String get healthCompleteFast => 'Fuldfør fasten';

  @override
  String get healthBreakFast => 'Afslut før tid';

  @override
  String get healthBreakFastTitle => 'Afslut denne faste før tid?';

  @override
  String get healthBreakFastMessage => 'Den slutter nu og gemmes som brudt.';

  @override
  String get healthCancelFast => 'Annuller fasten';

  @override
  String get healthCancelFastTitle => 'Annuller denne faste?';

  @override
  String get healthCancelFastMessage =>
      'Den slutter nu og gemmes som annulleret.';

  @override
  String get healthKeepFasting => 'Fortsæt fasten';

  @override
  String get healthSetTarget => 'Angiv mål';

  @override
  String healthTargetTitle(String metric) {
    return 'Mål: $metric';
  }

  @override
  String get healthTargetPerDay => 'Pr. dag';

  @override
  String get healthTargetHint => 'Lad feltet være tomt for intet mål.';

  @override
  String get healthUsed => 'Bruges';

  @override
  String get healthDaySourcesNote =>
      'Endurain bruger den første kilde i din rækkefølge, der har en værdi.';

  @override
  String get healthChangeOrder => 'Skift kildernes rækkefølge';

  @override
  String get healthSources => 'Kilder';

  @override
  String get healthSourcesSubtitle =>
      'Hvor dine data kommer fra, og hvad der bruges først';

  @override
  String get healthSourcesOrderNote =>
      'Når en dag har flere værdier, bruges den første kilde her, der har en. Det gælder også tidligere dage.';

  @override
  String get healthSaveOrder => 'Gem rækkefølgen';

  @override
  String get healthOrderSaved => 'Rækkefølgen er gemt.';

  @override
  String get healthYourSources => 'Dine kilder';

  @override
  String healthSourceSince(String date) {
    return 'Siden $date';
  }

  @override
  String get healthRenameSource => 'Omdøb kilde';

  @override
  String get healthSourceName => 'Navn';

  @override
  String get healthSourceNameHint =>
      'Lad feltet være tomt for at bruge appens eget navn.';

  @override
  String get sensorsTitle => 'Sensorer';

  @override
  String get sensorsSettingsSubtitle => 'Pulsmålere og andre eksterne sensorer';

  @override
  String get sensorsHeartRateSection => 'Puls';

  @override
  String get sensorsHeartRateHelp =>
      'Par en Bluetooth-pulsmåler for at se din puls live.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth er slået fra. Slå det til for at forbinde en sensor.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Tillad Bluetooth-adgang for at forbinde en sensor.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Denne enhed understøtter ikke Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Søg efter sensorer';

  @override
  String get sensorsScanning => 'Søger…';

  @override
  String get sensorsStopScan => 'Stop';

  @override
  String get sensorsNoDevices => 'Ingen pulssensorer fundet endnu.';

  @override
  String get sensorsAvailableSection => 'Tilgængelige sensorer';

  @override
  String get sensorsSavedSection => 'Gemt sensor';

  @override
  String get sensorsConnect => 'Forbind';

  @override
  String get sensorsConnecting => 'Forbinder…';

  @override
  String get sensorsConnected => 'Forbundet';

  @override
  String get sensorsDisconnect => 'Afbryd';

  @override
  String get sensorsForget => 'Glem';

  @override
  String get sensorsConnectionFailed => 'Kunne ikke forbinde. Prøv igen.';

  @override
  String get sensorsPermissionRequired =>
      'Der kræves Bluetooth-tilladelse for at finde sensorer.';

  @override
  String get sensorsUnknownDevice => 'Ukendt sensor';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Effekt';

  @override
  String get sensorsPowerHelp =>
      'Par en Bluetooth-effektmåler for at se din effekt live.';

  @override
  String get sensorsNoPowerDevices => 'Ingen effektmålere fundet endnu.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadence';

  @override
  String get sensorsCadenceHelp =>
      'Par en Bluetooth-kadencesensor for at se din kadence live.';

  @override
  String get sensorsNoCadenceDevices => 'Ingen kadencesensorer fundet endnu.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Ekstern nedbrudsrapportering';

  @override
  String get diagnosticsRemoteEnable => 'Send nedbrudsrapporter';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Send nedbruds- og fejlrapporter til en diagnosticeringsserver. Dette er adskilt fra lokal diagnostik; du kan slå begge, én eller ingen til.';

  @override
  String get diagnosticsRemoteActive => 'Nedbrudsrapporter bliver sendt';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Ekstern nedbrudsrapportering er ikke tilgængelig i denne version.';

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
  String get unitsTitle => 'Enheder';

  @override
  String get unitsSubtitle => 'Enheder for distance, hastighed, højde og vægt';

  @override
  String get unitsSystemDefault => 'Følg enhedens region';

  @override
  String get unitsMetric => 'Metrisk (km, kg)';

  @override
  String get unitsImperial => 'Imperialt (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Serveren forsøgte at omdirigere til en usikker forbindelse. Anmodningen blev blokeret for at beskytte dine loginoplysninger.';

  @override
  String get errorTooManyRedirects =>
      'Serveren omdirigerede for mange gange. Tjek serveradressen.';

  @override
  String get audioAnnouncementsTitle => 'Lydmeddelelser';

  @override
  String get audioAnnouncementsSubtitle =>
      'Talebeskeder om distance, tid, tempo eller hastighed';

  @override
  String get audioAnnouncementsMasterSwitch => 'Meddel aktivitetens fremgang';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Siger din distance, tid, tempo eller hastighed højt under en optagelse';

  @override
  String get audioAnnouncementsDuckSwitch => 'Dæmp anden lyd, mens der tales';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Sænker midlertidigt lydstyrken for anden lyd under hver meddelelse';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Annoncér under disse aktiviteter';

  @override
  String get audioAnnouncementsByDistance => 'Distance';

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
  String get audioAnnouncementsDecreaseInterval => 'Reducer interval';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Øg interval';

  @override
  String get audioAnnouncementsPreview => 'Afspil eksempel';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Eksempel på lydmeddelelse er ikke tilgængeligt på denne enhed';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Ændringer træder i kraft ved din næste optagelse.';

  @override
  String get recordingViewStats => 'Statistik';

  @override
  String get activitySplitCurrent => 'Nuværende split';

  @override
  String get activitySplitLast => 'Seneste split';

  @override
  String get activityLap => 'Omgang';

  @override
  String activityLapNumber(int number) {
    return 'Omgang $number';
  }

  @override
  String get activityLapLast => 'Seneste omgang';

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
  String get activityLapsHeading => 'Omgange';

  @override
  String get recordingScreenSettingsTitle => 'Optagelsesskærm';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Hvad en optagelse viser, når den starter';

  @override
  String get recordingScreenSettingsDescription =>
      'Vælg den visning, en ny optagelse starter med. Du kan til enhver tid skifte mellem statistik og kort; det ændrer ikke denne indstilling.';

  @override
  String get splitSettingsTitle => 'Splits';

  @override
  String get splitSettingsSubtitle => 'Længden af et split for hver aktivitet';

  @override
  String get splitSettingsDescription =>
      'Splits vises under optagelsen, og lydmeldinger tales i slutningen af hvert split.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Foretrukne aktiviteter';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'De aktiviteter, der vises først';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Disse fire aktiviteter vises først, når du vælger en aktivitet, i appen og på dit ur. De andre findes under Flere aktiviteter.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favorit $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Lydmeldinger tales i slutningen af hvert split. Indstil splitlængden under Splits.';

  @override
  String get recordingViewMap => 'Kort';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distance $distance. Tid $duration. Omgang: $lapMetric. Samlet: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Intet tempo';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value per kilometer';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value per mile';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Omgang $lap. Tid $duration. Distance $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Log ind igen for at importere dine sundhedsdata.';

  @override
  String get errorHealthDataImportFailed =>
      'Dine sundhedsdata kunne ikke importeres. Prøv igen.';

  @override
  String get errorHealthDataRefused => 'Serveren accepterede ikke denne værdi.';

  @override
  String get errorHealthDataSourceLimit =>
      'Din konto har allerede sundhedsdata fra så mange apps, som serveren tillader. Data fra en ny app kan ikke importeres.';

  @override
  String get healthDataTitle => 'Daglige sundhedsdata';

  @override
  String get healthDataSettingsSubtitle =>
      'Importer skridt, søvn, vægt og vand';

  @override
  String healthDataSetupIntro(String store) {
    return 'Vælg, hvad Endurain må læse fra $store og sende til din server. Intet sendes, før du starter en import eller slår automatisk import til.';
  }

  @override
  String get healthDataTotalPerDay => 'I alt pr. dag';

  @override
  String get healthDataSleepAndRecovery => 'Søvn og restitution';

  @override
  String get healthDataSleepDescription =>
      'Søvnstadier, puls, hvilepuls, HRV, blodets iltindhold, respiration og hudtemperatur om natten';

  @override
  String get healthDataWeightDescription => 'Med kropsfedt, når det er målt';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Med kropsfedt og kropsvand, når det er målt';

  @override
  String get healthDataHowFarBack => 'Hvor langt tilbage';

  @override
  String get healthDataRange90Days => 'Seneste 90 dage';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Sendes til $server. Endurain ændrer aldrig dine data i $store her.';
  }

  @override
  String get healthDataContinue => 'Fortsæt';

  @override
  String get healthDataAutoSubtitle =>
      'Når appen åbnes og, hvis det er tilladt, i baggrunden';

  @override
  String get healthDataWhatToImport => 'Hvad der skal importeres';

  @override
  String get healthDataNothingSelected => 'Intet valgt';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dage med skridt',
      one: 'Dag med skridt',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nætter med søvn',
      one: 'Nat med søvn',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vægtmålinger',
      one: 'Vægtmåling',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dage med vand',
      one: 'Dag med vand',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Endnu ikke importeret';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted skridt',
      one: '$formatted skridt',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration søvn';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume vand';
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
      other: 'Importer $count dage',
      one: 'Importer $count dag',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importerer: $done af $total dage';
  }

  @override
  String get healthDataStop => 'Stop';

  @override
  String get healthDataStopping => 'Stopper…';

  @override
  String get healthDataUpToDate => 'Opdateret';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Seneste import: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Den seneste import blev ikke færdig';

  @override
  String get healthDataNoneFound =>
      'Der blev ikke fundet sundhedsdata for disse dage.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Endurains adgang er måske slået fra. iOS fortæller ikke apps, når den er det.';

  @override
  String get healthDataHowToChangeIos =>
      'Åbn appen Sundhed, tryk på dit profilbillede, derefter på Apps og tjenester, og vælg Endurain. Slå de data til, du vil importere.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Ikke tilladt i Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect deler kun ældre dage, hvis du tillader \"Adgang til tidligere data\".';

  @override
  String get healthDataHistoryLimitIos =>
      'Ældre dage vises ikke, fordi Endurain kun må læse din seneste historik i Sundhed. For at importere dem skal du åbne appen Sundhed, trykke på dit profilbillede, derefter på Apps og tjenester, vælge Endurain og lade den læse hele din historik.';

  @override
  String healthDataServerLimit(String date) {
    return 'Din server modtager sundhedsdata fra $date og frem.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dage siden $date. Importen omfatter hele perioden.';
  }

  @override
  String get healthDataImportedEmpty => 'Intet er importeret endnu.';

  @override
  String get healthDataInstallDescription =>
      'Import af sundhedsdata kræver Health Connect. Installer eller opdater det for at fortsætte.';

  @override
  String get healthDataSignInTitle => 'Log ind igen for at importere';

  @override
  String get healthDataSignInMessage =>
      'Din server skal vide, hvilken app der sender disse data. Du loggede ind, før Endurain oplyste det.';

  @override
  String get healthDataSignInKeepsData =>
      'Dine optagelser og indstillinger bliver på denne telefon.';

  @override
  String get healthDataSignInButton => 'Log ind igen';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from til $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Ændring i hudtemperatur';
}
