// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get error => 'Fel';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Avbryt';

  @override
  String get save => 'Spara';

  @override
  String get back => 'Tillbaka';

  @override
  String get requiredField => 'Det här fältet är obligatoriskt';

  @override
  String get invalidUrl => 'Ange en giltig URL';

  @override
  String get errorActivityUploadFailed =>
      'Det gick inte att ladda upp aktiviteten';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Det gick inte att ladda upp aktiviteten: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Filformatet stöds inte';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Filen är skadad eller kunde inte läsas';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Inga aktiviteter hittades i filen';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Något gick fel när aktiviteten importerades. Försök igen.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Aktivitetsleverantören är inte tillgänglig just nu. Försök igen senare.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Uppladdning av aktiviteter är inte konfigurerad än';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Det gick inte att ta bort den tillfälliga aktivitetsfilen';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Det gick inte att förbereda filen för uppladdning av aktiviteten';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Det gick inte att hitta den här lokala aktiviteten';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Det gick inte att ta bort den lokala aktiviteten';

  @override
  String get errorLocalDataDeleteFailed =>
      'Du loggades ut, men vissa lokala data kunde inte tas bort';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Avsluta eller förkasta den pågående inspelningen innan du tar bort lokala data';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'De här uppgifterna sparades av en nyare version av Endurain. Uppdatera appen för att öppna dem.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Det här kontot håller redan på att tas bort';

  @override
  String get errorAccountDeletionFailed =>
      'Kontot kunde inte tas bort. Försök igen';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Du är serverns enda administratör. Gör en annan användare till administratör innan du tar bort ditt konto';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Det gick inte att läsa in dina kontouppgifter. Försök igen';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Lösenordet eller koden är felaktig';

  @override
  String get errorActivityLocalGpxMissing =>
      'Den lokala aktivitetsfilen är inte tillgänglig';

  @override
  String get errorActivityLocalLoadFailed =>
      'Det gick inte att läsa in lokala aktiviteter';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Det gick inte att spara den här aktiviteten';

  @override
  String get errorActivityLocalSaveFailed =>
      'Det gick inte att spara aktiviteten lokalt';

  @override
  String get errorFetchProvidersFailed =>
      'Det gick inte att läsa in inloggningsleverantörer';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Det gick inte att läsa in inloggningsleverantörer: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Det gick inte att läsa in serverinställningar';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Det gick inte att läsa in serverinställningar: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Det gick inte att konvertera träningen till en aktivitetsfil';

  @override
  String get errorHealthImportFailed =>
      'Det gick inte att importera träningspasset';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Det gick inte att importera träningspass: $details';
  }

  @override
  String get errorHealthPermissionDenied => 'Åtkomst till hälsodata nekades';

  @override
  String get errorHealthUnavailable =>
      'Hälsodata är inte tillgängliga på den här enheten';

  @override
  String get errorHealthReadFailed => 'Kunde inte läsa hälsodata';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Det gick inte att läsa in dina hälsodata. Försök igen.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Det gick inte att spara din ändring. Försök igen.';

  @override
  String get errorHealthEntryChanged =>
      'Det här har ändrats någon annanstans under tiden. Kontrollera och spara igen.';

  @override
  String get errorHealthEntryExists =>
      'Du har redan en egen post för den här dagen. Spara igen för att ändra den.';

  @override
  String get errorHealthEntryInvalid =>
      'Servern godtog inte de här värdena. Kontrollera dem och försök igen.';

  @override
  String get errorHealthFastOverlaps =>
      'Fastan överlappar en annan, eller så pågår en annan fasta fortfarande.';

  @override
  String get errorHealthSaveFailed =>
      'Det gick inte att spara träningspasset i hälsa';

  @override
  String get errorLoginError => 'Det gick inte att logga in';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Det gick inte att logga in: $details';
  }

  @override
  String get errorLoginFailed => 'Inloggningen misslyckades';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Inloggningen misslyckades: $details';
  }

  @override
  String get errorMfaVerificationError =>
      'Det gick inte att verifiera MFA-koden';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Det gick inte att verifiera MFA-koden: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA-verifieringen misslyckades';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA-verifieringen misslyckades: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Inget sessions-ID togs emot från servern';

  @override
  String get errorMfaSessionMissing =>
      'Din inloggningssession gick förlorad. Logga in igen.';

  @override
  String get errorSsoCallbackFailed =>
      'Enkel inloggning (SSO) kunde inte slutföras. Försök igen.';

  @override
  String get errorNotAuthenticated => 'Du är inte inloggad';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Inloggningsverifieraren hittades inte. Börja om inloggningen.';

  @override
  String get errorServerUrlNotConfigured => 'Server-URL är inte konfigurerad';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Den här servern kräver en säker (HTTPS-)anslutning';

  @override
  String get errorSessionExpired => 'Din session har gått ut. Logga in igen.';

  @override
  String get errorSsoTokenExchangeError =>
      'Det gick inte att slutföra SSO-inloggningen';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Det gick inte att slutföra SSO-inloggningen: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Tokenutbytet misslyckades';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Tokenutbytet misslyckades: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Begäran tog för lång tid. Kontrollera din anslutning och försök igen.';

  @override
  String get errorNetworkUnavailable =>
      'Det gick inte att nå servern. Kontrollera din anslutning och serveradressen';

  @override
  String get errorSecureConnectionFailed =>
      'Det gick inte att upprätta en säker anslutning till servern. Kontrollera att dess certifikat är giltigt och betrott av den här enheten, och att enhetens datum och tid är rätt.';

  @override
  String get errorServerUpgradeInProgress =>
      'Servern uppgraderas. Försök igen senare.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Den här servern kör en äldre version av Endurain. Appen kräver Endurain $minimumVersion eller senare.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Det går inte att ta bort från säker lagring. Enhetens lagring kanske inte är tillgänglig.';

  @override
  String get errorSecureStorageReadFailed =>
      'Det går inte att läsa från säker lagring. Enhetens lagring kanske inte är tillgänglig.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Det går inte att skriva till säker lagring. Enhetens lagring kanske inte är tillgänglig.';

  @override
  String get errorSettingSaveFailed =>
      'Det gick inte att spara den här inställningen';

  @override
  String get errorUnexpectedResponseFormat =>
      'Servern returnerade ett oväntat svar';

  @override
  String get errorUnsupportedHttpMethod => 'HTTP-metoden stöds inte';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'HTTP-metoden stöds inte: $details';
  }

  @override
  String get errorSignUpFailed => 'Kontot kunde inte skapas';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Kontot kunde inte skapas: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Verifieringsmejlet kunde inte skickas igen. Försök igen senare.';

  @override
  String get errorSignUpUsernameTaken => 'Det användarnamnet är redan upptaget';

  @override
  String get errorSignUpDisabled => 'Den här servern tar inte emot nya konton';

  @override
  String get errorSignUpStepUnsupported =>
      'Servern svarade på registreringen med ett steg som den här versionen av appen inte stöder. Uppdatera appen och försök igen.';

  @override
  String get errorLoginInvalidCredentials =>
      'Fel användarnamn eller lösenord. Om du nyss registrerade dig kan kontot fortfarande vänta på att e-postadressen bekräftas eller på en administratörs godkännande.';

  @override
  String get loginTitle => 'Logga in';

  @override
  String get login => 'Logga in';

  @override
  String get logout => 'Logga ut';

  @override
  String get logoutConfirmTitle => 'Logga ut';

  @override
  String get logoutConfirmMessage => 'Är du säker på att du vill logga ut?';

  @override
  String get legacyDataTitle => 'Aktiviteter från före serveruppdateringen';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Den här enheten har aktiviteter sparade för ett konto på den här servern från innan servern uppdaterades. Är de dina, $username? Om de är det laddas de som fortfarande väntar upp till ditt konto.';
  }

  @override
  String get legacyDataMessage =>
      'Den här enheten har aktiviteter sparade för ett konto på den här servern från innan servern uppdaterades. Hör de till kontot du just loggade in med? Om de gör det laddas de som fortfarande väntar upp till det.';

  @override
  String get legacyDataConfirm => 'De är mina';

  @override
  String get legacyDataDecline => 'Inte mina';

  @override
  String get errorActivityUploadLimit =>
      'Servern har för många av dina uppladdningar pågående. Appen försöker igen senare.';

  @override
  String get errorPasswordChangeFailed => 'Det gick inte att ändra lösenordet';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Det gick inte att ändra lösenordet: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Servern bad om ett inloggningssteg som den här versionen av appen inte stöder. Uppdatera appen och försök igen.';

  @override
  String get errorSsoEmailMissing =>
      'Din identitetsleverantör delade ingen e-postadress, vilket behövs för att skapa ditt konto.';

  @override
  String get errorSsoEmailUnverified =>
      'Din identitetsleverantör har inte verifierat din e-postadress. Verifiera den där och försök igen.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Inget konto matchar den här inloggningen, och servern skapar inte konton automatiskt. Fråga din administratör.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Ett konto använder redan den här e-postadressen, men den här leverantören kan inte logga in på det. Logga in på ett annat sätt eller fråga din administratör.';

  @override
  String get errorSsoApprovalPending =>
      'Ditt konto väntar på godkännande från en administratör.';

  @override
  String get errorSsoAccountDisabled =>
      'Det här kontot är inaktiverat. Kontakta din administratör.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Den här servern tillåter inte enkel inloggning från den här appen. Be din administratör att lägga till com.endurain.endurain:/auth/sso/callback i ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Din administratör kräver tvåstegsverifiering. Ställ in den i Endurains webbapp och försök igen.';

  @override
  String get errorActivityFileTooLarge =>
      'Aktivitetsfilen är för stor för den här servern';

  @override
  String get errorActivityUnsupportedFileType =>
      'Den här servern godtar inte den här typen av aktivitetsfil';

  @override
  String get errorTooManyRequests =>
      'För många försök. Vänta en stund och försök igen.';

  @override
  String get passwordChangeTitle => 'Välj ett nytt lösenord';

  @override
  String get passwordChangeMessage =>
      'En administratör har angett ditt lösenord. Välj ett nytt för att slutföra inloggningen.';

  @override
  String get newPassword => 'Nytt lösenord';

  @override
  String get confirmNewPassword => 'Bekräfta nytt lösenord';

  @override
  String get passwordsDoNotMatch => 'Lösenorden matchar inte';

  @override
  String get changePassword => 'Ändra lösenord';

  @override
  String get logoutServerFailedWarning =>
      'Det gick inte att logga ut från servern, men du loggades ut lokalt';

  @override
  String get logoutAndDeleteLocalData => 'Logga ut och ta bort lokala data';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Aktiviteter, rutter, hälsoimporter och klocksessioner som sparats på den här enheten tas bort, även aktiviteter som inte har laddats upp ännu. Det går inte att ångra.';

  @override
  String get deleteAccount => 'Ta bort kontot';

  @override
  String get deleteAccountWarning =>
      'Detta tar permanent bort ditt Endurain-konto och allt som servern lagrar om det: aktiviteter, hälsodata, utrustning och inställningar. Aktiviteter och hälsoimporter som är lagrade på den här enheten tas också bort.';

  @override
  String get deleteAccountInWebApp =>
      'Ditt konto loggar in via en identitetsleverantör, så borttagningen bekräftas med en ny inloggning i Endurains webbapp. Öppna webbappen och ta bort kontot i dess säkerhetsinställningar. Använd sedan ”Logga ut och ta bort lokala data” här för att ta bort det som den här enheten lagrar.';

  @override
  String get deleteAccountOpenWebApp => 'Öppna webbappen';

  @override
  String get deleteAccountConfirmTitle => 'Vill du ta bort kontot?';

  @override
  String get deleteAccountConfirmMessage =>
      'Ditt konto och alla dess data tas bort permanent. Det går inte att ångra.';

  @override
  String get deleteAccountDone => 'Ditt konto har tagits bort.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Det gick inte att öppna SSO-inloggningen i systemets webbläsare';

  @override
  String ssoSignInWith(String provider) {
    return 'Logga in med $provider';
  }

  @override
  String get ssoOrDivider => 'ELLER';

  @override
  String get next => 'Nästa';

  @override
  String get username => 'Användarnamn';

  @override
  String get usernameHint => 'Ange ditt användarnamn';

  @override
  String get password => 'Lösenord';

  @override
  String get passwordHint => 'Ange ditt lösenord';

  @override
  String get showPassword => 'Visa lösenord';

  @override
  String get mfaTitle => 'Tvåfaktorsautentisering';

  @override
  String get mfaCode => 'MFA-kod';

  @override
  String get mfaCodeHint => 'Ange den 6-siffriga koden';

  @override
  String get mfaCodeRequired => 'Ange MFA-koden';

  @override
  String get mfaBackupCode => 'Reservkod';

  @override
  String get mfaBackupCodeHint => 'Ange en av dina reservkoder på 8 tecken';

  @override
  String get mfaUseBackupCode => 'Använd en reservkod';

  @override
  String get mfaUseAuthenticatorCode =>
      'Använd en kod från autentiseringsappen';

  @override
  String get verify => 'Verifiera';

  @override
  String get signUpLink => 'Har du inget konto? Registrera dig';

  @override
  String get signUpCreateAccount => 'Skapa konto';

  @override
  String get signUpName => 'Namn';

  @override
  String get signUpEmail => 'E-post';

  @override
  String get signUpConfirmPassword => 'Bekräfta lösenord';

  @override
  String get signUpPasswordFromEmail =>
      'Du väljer ditt lösenord via länken vi skickar till dig per e-post.';

  @override
  String get signUpInvalidUsername =>
      'Använd bara bokstäverna a–z utan accenter eller å, ä och ö, siffror, punkter, bindestreck och understreck';

  @override
  String get signUpInvalidEmail => 'Ange en giltig e-postadress';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Använd minst $min tecken';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Kolla din e-post. Öppna länken vi skickade till $email för att bekräfta adressen och välja lösenord.';
  }

  @override
  String get signUpAwaitApproval =>
      'Ditt konto har skapats. En administratör måste godkänna det innan du kan logga in.';

  @override
  String get signUpReady => 'Ditt konto har skapats. Du kan logga in nu.';

  @override
  String get signUpBackToLogin => 'Tillbaka till inloggningen';

  @override
  String get signUpResendVerification => 'Skicka verifieringsmejlet igen';

  @override
  String get signUpResendSent =>
      'Om den här adressen väntar på verifiering är ett nytt mejl på väg.';

  @override
  String get activityDiscard => 'Släng';

  @override
  String get activityDiscardConfirmMessage =>
      'Detta tar bort de inspelade punkterna för den här aktiviteten.';

  @override
  String get activityDiscardConfirmTitle => 'Släng aktiviteten?';

  @override
  String get activityLocationPermissionDenied =>
      'Platsbehörighet krävs för att spela in en aktivitet.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Platsbehörigheten är blockerad. Öppna inställningarna för att tillåta platsåtkomst.';

  @override
  String get activityLocationPrecisionRequired =>
      'Inspelning kräver exakt plats. Öppna inställningarna för att tillåta exakt plats.';

  @override
  String get activityLocationServiceDisabled =>
      'Platstjänster är inaktiverade.';

  @override
  String get activityLocationStreamFailed =>
      'Platsuppdateringarna stoppades oväntat.';

  @override
  String get activityGpxGenerationFailed =>
      'Det gick inte att skapa aktivitetens GPX-fil.';

  @override
  String get activityLocalSaveFailed =>
      'Det gick inte att spara den här aktiviteten på den här enheten.';

  @override
  String get activityOpenSettings => 'Öppna inställningar';

  @override
  String get activityPause => 'Pausa';

  @override
  String get activityRecordingEmpty => 'Inga GPS-punkter spelades in.';

  @override
  String get activityRecordingFailed => 'Inspelningen misslyckades.';

  @override
  String get activityResume => 'Återuppta';

  @override
  String get activityRetryUpload => 'Försök ladda upp igen';

  @override
  String get activityDone => 'Klar';

  @override
  String get activityViewHistory => 'Visa historik';

  @override
  String get activityDeleteLocal => 'Ta bort lokal kopia';

  @override
  String get activityExportFile => 'Dela aktivitetsfil';

  @override
  String get activityExportFileSubject => 'Endurain-aktivitet';

  @override
  String get activityDeleteLocalConfirmTitle => 'Ta bort lokal aktivitet?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Detta tar bort den lokala aktivitetsposten och aktivitetsfilen från den här enheten.';

  @override
  String get activityStart => 'Starta';

  @override
  String get activityTrackingNotificationTitle => 'Spelar in aktivitet';

  @override
  String get activityTrackingNotificationText =>
      'Endurain spårar din plats för att spela in den här aktiviteten.';

  @override
  String get activityStatDistance => 'Distans';

  @override
  String get activityStatDuration => 'Tid';

  @override
  String get activityStatElapsedTime => 'Förfluten tid';

  @override
  String get activityStatSpeed => 'Hastighet';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Maxhastighet';

  @override
  String get activityStatElevationGain => 'Stigning';

  @override
  String get activityStatHeartRate => 'Puls';

  @override
  String get activityStatAvgHeartRate => 'Medelpuls';

  @override
  String get activityStatPower => 'Effekt';

  @override
  String get activityStatAvgPower => 'Medeleffekt';

  @override
  String get activityStatCadence => 'Kadens';

  @override
  String get activityStatAvgCadence => 'Medelkadens';

  @override
  String get activityStop => 'Stoppa';

  @override
  String get activityStopAndSave => 'Stoppa och spara';

  @override
  String get activityStopConfirmMessage =>
      'Välj om du vill behålla den här inspelningen eller slänga den.';

  @override
  String get activityStopConfirmTitle => 'Avsluta aktiviteten?';

  @override
  String get activityStopping => 'Stoppar';

  @override
  String get activityTypeHike => 'Vandring';

  @override
  String get activityTypeLabel => 'Aktivitetstyp';

  @override
  String get activityTypeOther => 'Annat';

  @override
  String get activityTypeRide => 'Cykling';

  @override
  String get activityTypeRun => 'Löpning';

  @override
  String get activityTypeWalk => 'Promenad';

  @override
  String get activityTypeTrailRun => 'Terränglöpning';

  @override
  String get activityTypeTrackRun => 'Banlöpning';

  @override
  String get activityTypeGravelRide => 'Gravelcykling';

  @override
  String get activityTypeMtbRide => 'Mountainbike';

  @override
  String get activityTypeCommutingRide => 'Cykelpendling';

  @override
  String get activityTypeEbikeRide => 'Elcykling';

  @override
  String get activityTypeEbikeMountainRide => 'Elmountainbike';

  @override
  String get activityTypeSnowShoeing => 'Snöskovandring';

  @override
  String get activityTypeSailing => 'Segling';

  @override
  String get activityTypeRowing => 'Rodd';

  @override
  String get activityTypeKayaking => 'Kajakpaddling';

  @override
  String get activityTypeStandUpPaddling => 'Stand up-paddling';

  @override
  String get activityTypeSurf => 'Surfing';

  @override
  String get activityTypeWindsurf => 'Vindsurfing';

  @override
  String get activityTypeOpenWaterSwimming => 'Öppet vatten-simning';

  @override
  String get activityTypeAlpineSki => 'Alpin skidåkning';

  @override
  String get activityTypeNordicSki => 'Längdskidåkning';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Skridskoåkning';

  @override
  String get activityTypeInlineSkating => 'Inlines';

  @override
  String get activityTypeGroupRunning => 'Löpning';

  @override
  String get activityTypeGroupCycling => 'Cykling';

  @override
  String get activityTypeGroupWalking => 'Promenad och vandring';

  @override
  String get activityTypeGroupWater => 'Vattensport';

  @override
  String get activityTypeGroupWinter => 'Vintersport';

  @override
  String get activityTypeMore => 'Fler aktiviteter';

  @override
  String get activityUploadFailed => 'Uppladdningen misslyckades';

  @override
  String get activityUploadCleanupFailed =>
      'Uppladdad, men rensningen misslyckades';

  @override
  String get activityUploadReady => 'Redo att laddas upp';

  @override
  String get activityUploadAwaitingSignIn =>
      'Sparad på den här enheten. Den laddas upp när du loggar in.';

  @override
  String get activityUploaded => 'Uppladdad';

  @override
  String get activityUploading => 'Laddar upp';

  @override
  String get activityUploadStatusPending => 'Väntar';

  @override
  String get activityUploadStatusUploaded => 'Uppladdad';

  @override
  String get activityUploadStatusFailed => 'Misslyckades';

  @override
  String get activityHistoryTitle => 'Aktivitetshistorik';

  @override
  String get activityHistorySettingsSubtitle =>
      'Slutförda aktiviteter sparade på den här enheten';

  @override
  String get activityRetainUploadedFiles => 'Behåll uppladdade aktivitetsfiler';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Sparar slutförda aktivitetsfiler i appens privata lagring efter uppladdning.';

  @override
  String get activityAutoPauseTitle => 'Automatisk paus';

  @override
  String get activityAutoPauseSubtitle =>
      'Pausar automatiskt när du slutar röra dig';

  @override
  String get activityAutoPauseToggleLabel => 'Pausa automatiskt';

  @override
  String get activityAutoPauseToggleDescription =>
      'Pausar inspelningen när du slutar röra dig och återupptar den när du börjar röra dig igen.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Välj hur länge utan rörelse den ska vänta innan pausning.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Wear OS-appen använder också den här inställningen. Den pausar så fort du stannar, utan fördröjningen. Automatisk paus fungerar bara för aktiviteter som klockan stöder. Ett träningspass som redan pågår på klockan behåller inställningen det startade med.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Apple Watch-appen använder också de här inställningarna. Ett träningspass som redan pågår på klockan behåller inställningen det startade med.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds sekunder';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Puls från Apple Hälsa';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Spelar in puls från enheter som AirPods Pro 3. När du startar en inspelning avslutas ett pågående träningspass i en annan app. Används inte medan en Bluetooth-pulssensor är ansluten.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Vill du använda puls från Apple Hälsa?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Då spelas pulsen in från enheter som AirPods Pro 3. iOS tillåter det bara medan Endurain kör ett träningspass, och det avslutar ett pågående träningspass i en annan app. Du kan ändra detta senare i Inställningar > Sensorer.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Använd puls';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Använd inte';

  @override
  String get activityAutoPausedIndicator => 'Automatiskt pausad';

  @override
  String get activityPausedIndicator => 'Pausad';

  @override
  String get activityLiveActivityStale =>
      'Öppna Endurain för att fortsätta inspelningen';

  @override
  String get startCountdownSettingsTitle => 'Nedräkning före start';

  @override
  String get startCountdownSettingsSubtitle =>
      'Räkna ned innan inspelningen startar';

  @override
  String get startCountdownToggleLabel => 'Räkna ned före start';

  @override
  String get startCountdownToggleDescription =>
      'Ger dig tid att lägga undan telefonen innan inspelningen börjar.';

  @override
  String get startCountdownDurationHelperText =>
      'Välj hur länge nedräkningen pågår.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds sekunder';
  }

  @override
  String get startCountdownVoiceLabel => 'Läs upp nedräkningen';

  @override
  String get startCountdownVoiceDescription =>
      'Läser upp de sista sekunderna och säger till när inspelningen har startat.';

  @override
  String get activityStartCountdownTitle => 'Inspelningen startar om';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Sekunder kvar: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Starta nu';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Inspelning startad';

  @override
  String get audioAnnouncementsAutoPaused => 'Inspelning pausad';

  @override
  String get audioAnnouncementsAutoResumed => 'Inspelning återupptagen';

  @override
  String get activityHistoryEmpty =>
      'Inga slutförda aktiviteter sparade på den här enheten.';

  @override
  String get activityHistoryLoadFailed =>
      'Det gick inte att läsa in lokala aktiviteter.';

  @override
  String get activityHistoryRefresh => 'Uppdatera';

  @override
  String get activityHistoryLocalActivities => 'Lokala aktiviteter';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Varaktighet: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distans: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Uppladdning: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Läs in mer';

  @override
  String get activityHistoryDetailsTitle => 'Aktivitetsinformation';

  @override
  String get activityHistoryDetailsMissing =>
      'Den här lokala aktiviteten är inte längre tillgänglig.';

  @override
  String get activityHistorySummary => 'Sammanfattning';

  @override
  String get activityHistoryActions => 'Åtgärder';

  @override
  String get activityHistoryType => 'Typ';

  @override
  String get activityHistoryStartedAt => 'Startade';

  @override
  String get activityHistoryEndedAt => 'Avslutades';

  @override
  String get activityHistoryDurationLabel => 'Varaktighet';

  @override
  String get activityHistoryDistanceLabel => 'Distans';

  @override
  String get activityHistoryAverageSpeed => 'Genomsnittlig hastighet';

  @override
  String get activityHistoryPointCount => 'GPS-punkter';

  @override
  String get activityHistoryUploadStatusLabel => 'Uppladdning';

  @override
  String get activityHistoryFileStatus => 'Aktivitetsfil';

  @override
  String get activityRouteMapSemanticsLabel => 'Karta över aktivitetens rutt';

  @override
  String get activityHistoryFileAvailable => 'Sparad på den här enheten';

  @override
  String get activityHistoryFileMissing =>
      'Inte tillgänglig på den här enheten';

  @override
  String get recordTab => 'Spela in';

  @override
  String get myLocation => 'Min plats';

  @override
  String get mapSemanticsLabel =>
      'Karta över din position och den inspelade rutten';

  @override
  String get settingsTab => 'Inställningar';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® är ett registrerat varumärke som tillhör João Vitória Silva';

  @override
  String get settingsScreen => 'Inställningar';

  @override
  String get settingsSectionAccount => 'Konto';

  @override
  String get settingsSectionGeneral => 'Allmänt';

  @override
  String get settingsSectionRecording => 'Inspelning';

  @override
  String get settingsSectionDevices => 'Enheter och integrationer';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsSectionPrivacySupport => 'Integritet och support';

  @override
  String get deviceAccessTitle => 'Enhetsåtkomst';

  @override
  String get deviceAccessSubtitle => 'Hantera plats- och hälsodataåtkomst';

  @override
  String get deviceAccessLocationSection => 'Plats';

  @override
  String get deviceAccessHealthSection => 'Hälsodata';

  @override
  String get deviceAccessLocationTitle => 'Platsåtkomst';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Bluetooth-åtkomst';

  @override
  String get deviceAccessBluetoothAllowed => 'Tillåten';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth är avstängt';

  @override
  String get deviceAccessBluetoothBlocked => 'Blockerad i systeminställningar';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Inte tillåtet';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Ej tillgängligt på den här enheten';

  @override
  String get deviceAccessChecking => 'Kontrollerar åtkomst…';

  @override
  String get deviceAccessLocationServicesOff => 'Platstjänster är avstängda';

  @override
  String get deviceAccessLocationAlways => 'Tillåtet hela tiden';

  @override
  String get deviceAccessLocationWhileUsing => 'Tillåtet när du använder appen';

  @override
  String get deviceAccessLocationApproximate =>
      'Tillåtet, endast ungefärlig plats';

  @override
  String get deviceAccessLocationBlocked => 'Blockerad i systeminställningar';

  @override
  String get deviceAccessLocationNotAllowed => 'Inte tillåtet';

  @override
  String get deviceAccessHealthUnavailable =>
      'Ej tillgängligt på den här enheten';

  @override
  String get deviceAccessHealthRequired => 'Health Connect krävs';

  @override
  String get deviceAccessHealthSetUp => 'Åtkomst till hälsodata konfigurerad';

  @override
  String get deviceAccessHealthNeedsAttention =>
      'Åtkomsten kräver uppmärksamhet';

  @override
  String get deviceAccessHealthNotAllowed => 'Inte tillåtet';

  @override
  String get language => 'Språk';

  @override
  String get languageSystemDefault => 'Systemstandard';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Logga in';

  @override
  String get signInConnectServerSubtitle =>
      'Spela in offline nu och synkronisera dina aktiviteter senare';

  @override
  String get serverSettingsTitle => 'Serverinställningar';

  @override
  String connectedToServer(String server) {
    return 'Ansluten till $server';
  }

  @override
  String get loggedIn => 'Inloggad';

  @override
  String get serverNotSecure => 'Inte säker (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Din Endurain-server behöver uppdateras till $minimumVersion eller senare. Till dess stannar aktiviteter på den här telefonen och laddas upp efter uppdateringen.';
  }

  @override
  String get serverSignInHintBanner =>
      'Aktiviteter sparas på den här telefonen. Logga in på din Endurain-server för att ladda upp dem.';

  @override
  String get serverSignInHintDismiss => 'Dölj';

  @override
  String get notConfigured => 'Inte konfigurerad';

  @override
  String get notLoggedIn => 'Inte inloggad';

  @override
  String get serverUrl => 'Server-URL';

  @override
  String get serverProtocol => 'Protokoll';

  @override
  String get serverUrlHint => 'exempel.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Loggar in på $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Osäker anslutning';

  @override
  String get warnHttpServerUrlMessage =>
      'Den här server-URL:en använder vanlig HTTP. Dina inloggningsuppgifter och data överförs utan kryptering. Fortsätt bara om du förstår och accepterar risken.';

  @override
  String get warnHttpServerUrlConfirm => 'Fortsätt ändå';

  @override
  String get tileServerUrl => 'URL till kartrutserver';

  @override
  String get mapTilesSettingsTitle => 'Kartrutor';

  @override
  String get mapTilesSettingsSubtitle =>
      'Kartrutserver som används för att rita kartor';

  @override
  String get mapTilesSettingsNote =>
      'Gäller medan du är ansluten till den här servern. När du loggar in igen ersätts den av serverns inställning för kartrutor, om den har någon.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Inställningen för kartrutor kunde inte läsas in.';

  @override
  String get tryAgain => 'Försök igen';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Annan värd för kartrutserver';

  @override
  String get tileServerHostWarningMessage =>
      'Värden för kartrutservern skiljer sig från din Endurain-servers värd. Rutorna läses in från en tredjepartsserver. Vill du fortsätta?';

  @override
  String get savedSuccessfully => 'Inställningarna har sparats';

  @override
  String get diagnostics => 'Diagnostik';

  @override
  String get diagnosticsSubtitle => 'Lokal kraschkontext';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Integritetspolicy';

  @override
  String get privacyPolicySubtitle => 'Så hanterar Endurain dina data';

  @override
  String get openLinkFailed => 'Det gick inte att öppna länken';

  @override
  String get diagnosticsTitle => 'Diagnostik';

  @override
  String get diagnosticsCollection => 'Insamling';

  @override
  String get diagnosticsEnable => 'Samla in diagnostik';

  @override
  String get diagnosticsEnableSubtitle =>
      'Lagra appens senaste händelser och fel på den här enheten';

  @override
  String get diagnosticsDisabled =>
      'Insamling av diagnostik är avstängd. Slå på den för att börja registrera appens händelser och fel på den här enheten.';

  @override
  String get diagnosticsEmpty => 'Ingen diagnostik har fångats ännu.';

  @override
  String get diagnosticsCopy => 'Kopiera';

  @override
  String get diagnosticsCopied => 'Diagnostik kopierad';

  @override
  String get diagnosticsClear => 'Rensa';

  @override
  String get diagnosticsCleared => 'Diagnostik rensad';

  @override
  String get diagnosticsSummary => 'Sammanfattning';

  @override
  String get diagnosticsLastUpdated => 'Senast uppdaterad';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Händelser: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Fel: $count';
  }

  @override
  String get diagnosticsEvents => 'Händelser';

  @override
  String get diagnosticsNoEvents => 'Inga händelser fångade';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Händelse: $event';
  }

  @override
  String get diagnosticsErrors => 'Fel';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Fel: $type';
  }

  @override
  String get diagnosticsActions => 'Åtgärder';

  @override
  String get diagnosticsRawReport => 'Obearbetad rapport';

  @override
  String get healthSyncSettingsTitle => 'Hälsosynk';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importera träningspass från din hälsoplattform';

  @override
  String get healthSyncScreenTitle => 'Hälsosynk';

  @override
  String get healthAccessScreenTitle => 'Åtkomst till hälsodata';

  @override
  String get healthAccessSettingsSubtitle =>
      'Spara inspelningar och importera träningspass';

  @override
  String get healthAccessSaveSection => 'Sparande';

  @override
  String get healthAccessImportSection => 'Import';

  @override
  String get healthAccessImportSignedOut =>
      'Logga in på en Endurain-server för att importera träningspass.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS berättar inte för appar om de får läsa data från Hälsa. Om träningspass saknas när du importerar, kontrollera Endurains läsbehörighet i appen Hälsa.';

  @override
  String get healthAccessHowToChange => 'Så ändrar du åtkomsten';

  @override
  String get healthAccessHowToChangeIos =>
      'Öppna appen Hälsa, tryck på din profilbild, sedan på Appar och tjänster, och välj Endurain. Slå på det Endurain får dela för att spara dina inspelningar och det den får läsa för att importera dina träningspass.';

  @override
  String get healthAccessAllow => 'Tillåt åtkomst';

  @override
  String get healthAccessWorkouts => 'Träningspass';

  @override
  String get healthAccessWorkoutRoutes => 'Träningsrutter';

  @override
  String get healthAccessHeartRate => 'Puls';

  @override
  String get healthAccessDistance => 'Distans';

  @override
  String get healthAccessEnergy => 'Förbrukad energi';

  @override
  String get healthAccessAllowed => 'Tillåtet';

  @override
  String get healthAccessNeedsAttention => 'Behöver uppmärksamhet';

  @override
  String get healthAccessManagedBySystem => 'Hanteras i systeminställningar';

  @override
  String get healthAccessBlockedTitle => 'Tillåt åtkomst i Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect slutar fråga när åtkomst har nekats två gånger. Öppna Health Connect för att låta Endurain spara och läsa träningspass, rutter, distans och puls.';

  @override
  String get healthAccessOpenHealthConnect => 'Öppna Health Connect';

  @override
  String get healthSyncAuthorize => 'Starta import';

  @override
  String get healthSyncInstallProvider => 'Installera Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect krävs för att synkronisera träningspass. Installera den för att fortsätta.';

  @override
  String get healthSyncUnsupported =>
      'Hälsosynkronisering är inte tillgänglig på den här enheten.';

  @override
  String get healthSyncSelectAll => 'Välj alla';

  @override
  String get healthSyncClearSelection => 'Rensa';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importera valda ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return '$count träningspass har importerats.';
  }

  @override
  String get healthSyncNoRouteLabel => 'Ingen GPS-rutt';

  @override
  String get healthSyncRouteWithheldLabel => 'Åtkomst till rutten krävs';

  @override
  String get healthSyncEmptyState =>
      'Inga träningspass hittades under den valda perioden.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Om ett träningspass saknas kontrollerar du i appen Hälsa att Endurain får läsa träningspass. iOS meddelar inte Endurain när den här åtkomsten är avstängd.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Vissa träningspass kan inte importeras förrän åtkomst till träningsrutter har beviljats. Öppna Health Connect → Behörigheter och tillåt träningsrutter för Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Träningspass utomhus utan GPS-rutt laddas upp utan karta. Om appen Hälsa visar en rutt för något av dem öppnar du din profil i appen Hälsa, sedan Appar och tjänster, väljer Endurain och slår på Träningsrutter.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Vissa äldre träningspass kan saknas. Om du inte tillåter ”Åtkomst till tidigare data” delar Health Connect bara träningspass från 30 dagar innan du först gav Endurain åtkomst och framåt.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Äldre träningspass visas inte eftersom Endurain bara får läsa din senaste historik i Hälsa. Om du vill importera dem öppnar du appen Hälsa, trycker på din profilbild, sedan på Appar och tjänster, väljer Endurain och låter den läsa hela din historik.';

  @override
  String get healthSyncReviewAccess => 'Granska åtkomst';

  @override
  String get healthSyncAutoSyncTitle => 'Importera automatiskt';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Nya träningspass när appen öppnas och, om det är tillåtet, i bakgrunden.';

  @override
  String get healthSyncStopImporting => 'Sluta importera';

  @override
  String get healthSyncStopImportingTitle =>
      'Vill du sluta importera träningspass?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automatisk import stängs av och den här telefonen glömmer vilka träningspass den har importerat för den här servern. Importerade aktiviteter finns kvar i din historik, och Endurain behåller sin åtkomst till hälsodata.';

  @override
  String get healthSyncBadgeNonImportable => 'Ej importerbar';

  @override
  String get healthSaveToggleLabel => 'Spara inspelningar';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Varje träningspass du spelar in på den här iPhonen läggs till i Apple Hälsa med rutt, distans och puls. Apple Watch sparar sina egna träningspass.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Varje träningspass du spelar in på den här telefonen eller på din Wear OS-klocka läggs till i Health Connect med rutt, distans och puls.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain har inte behörighet att spara träningspass.';

  @override
  String get healthSyncViewAvailable => 'Tillgängliga';

  @override
  String get healthSyncViewImported => 'Importerade';

  @override
  String get healthSyncDateRange => 'Träningsperiod';

  @override
  String get healthSyncRange30Days => 'Senaste 30 dagarna';

  @override
  String get healthSyncRange3Months => 'Senaste 3 månaderna';

  @override
  String get healthSyncRange6Months => 'Senaste 6 månaderna';

  @override
  String get healthSyncRangeYear => 'Senaste året';

  @override
  String get healthSyncRangeAll => 'Hela historiken';

  @override
  String get healthSyncRangeCustom => 'Anpassad period';

  @override
  String get healthSyncImportedEmpty =>
      'Inga importerade träningspass för denna anslutning.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importerad: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Återställ';

  @override
  String get healthTab => 'Hälsa';

  @override
  String get healthGroupRecovery => 'Återhämtning';

  @override
  String get healthGroupBody => 'Kropp';

  @override
  String get healthGroupHabits => 'Dagliga vanor';

  @override
  String get healthMetricSleep => 'Sömn';

  @override
  String get healthMetricRestingHeartRate => 'Vilopuls';

  @override
  String get healthMetricOvernightHrv => 'HRV under natten';

  @override
  String get healthMetricSkinTemperature => 'Hudtemperatur';

  @override
  String get healthMetricWeight => 'Vikt';

  @override
  String get healthMetricSteps => 'Steg';

  @override
  String get healthMetricWater => 'Vattenintag';

  @override
  String get healthMetricFasting => 'Fasta';

  @override
  String get healthMetricBowelMovements => 'Avföring';

  @override
  String get healthFromBaseline => 'Jämfört med din normalnivå';

  @override
  String get healthNoDataToday => 'Inga data i dag';

  @override
  String get healthNoDataYet => 'Inga data ännu';

  @override
  String healthTarget(String value) {
    return 'Mål: $value';
  }

  @override
  String get healthNoTarget => 'Inget mål';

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
  String get healthLastFast => 'Senaste fastan';

  @override
  String get healthNotFasting => 'Fastar inte';

  @override
  String get healthRangeWeek => '7 dagar';

  @override
  String get healthRangeMonth => '30 dagar';

  @override
  String get healthRangeQuarter => '90 dagar';

  @override
  String get healthRangeYear => 'År';

  @override
  String get healthRangeAll => 'Allt';

  @override
  String healthAveragePerDay(String period) {
    return 'Genomsnitt per dag, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Genomsnitt, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Senaste, $day';
  }

  @override
  String get healthBestDay => 'Bästa dagen';

  @override
  String get healthBestWeek => 'Bästa veckan';

  @override
  String get healthBestMonth => 'Bästa månaden';

  @override
  String get healthLongestNight => 'Längsta natten';

  @override
  String get healthLowest => 'Lägsta';

  @override
  String get healthHighest => 'Högsta';

  @override
  String get healthDaysOnTarget => 'Dagar med uppnått mål';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count av $total';
  }

  @override
  String get healthWeightChange => 'Förändring';

  @override
  String get healthBodyFat => 'Kroppsfett';

  @override
  String get healthDays => 'Dagar';

  @override
  String get healthNights => 'Nätter';

  @override
  String get healthEntries => 'Poster';

  @override
  String get healthFasts => 'Fastor';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count källor till',
      one: '$count källa till',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Angivet i Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin via $app';
  }

  @override
  String get healthSourceUnnamed => 'Namnlös källa';

  @override
  String get healthWeeklyAverages =>
      'Varje punkt är genomsnittsdagen under en vecka.';

  @override
  String get healthMonthlyAverages =>
      'Varje punkt är genomsnittsdagen under en månad.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Din server visar hälsodata för de senaste $count dagarna.',
      one: 'Din server visar hälsodata för den senaste $count dagen.',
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
    return '$metric, $period. Genomsnitt $average, lägsta $lowest, högsta $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, senaste trenden';
  }

  @override
  String get healthNoRecords => 'Inga poster under den här perioden';

  @override
  String get healthGuestTitle => 'Dina hälsodata på ett ställe';

  @override
  String get healthGuestMessage =>
      'Logga in på en Endurain-server för att se din sömn, vikt, dina steg och mer.';

  @override
  String get healthServerTooOldTitle => 'Uppdatera din server';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Dina hälsodata visas här när servern har uppdaterats. Den kör Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Inga hälsodata ännu';

  @override
  String get healthLoadFailedTitle =>
      'Det gick inte att läsa in dina hälsodata';

  @override
  String get healthRefreshFailed =>
      'Det gick inte att uppdatera. Värdena är från tidigare.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Sömn, $start till $end';
  }

  @override
  String get healthAsleep => 'Sömn';

  @override
  String healthSleepScore(String score) {
    return 'Poäng: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Poäng: $score, beräknad av Endurain';
  }

  @override
  String get healthStageAwake => 'Vaken';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Lätt';

  @override
  String get healthStageDeep => 'Djup';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gånger',
      one: '$count gång',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Sömnfaser, $start till $end';
  }

  @override
  String get healthDuringTheNight => 'Under natten';

  @override
  String get healthHeartRate => 'Puls';

  @override
  String get healthBloodOxygen => 'Blodsyre';

  @override
  String get healthBreathing => 'Andning';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low till $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Lägsta: $value';
  }

  @override
  String get healthHrvBalanced => 'Balanserad';

  @override
  String get healthHrvUnbalanced => 'Obalanserad';

  @override
  String get healthHrvLow => 'Låg';

  @override
  String get healthHrvPoor => 'Dålig';

  @override
  String get healthFastInProgress => 'Pågående fasta';

  @override
  String healthFastStarted(String time) {
    return 'Start: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Når ditt mål: $time';
  }

  @override
  String get healthFastTargetReached => 'Målet uppnått';

  @override
  String get healthFastTotal => 'Totalt antal fastor';

  @override
  String get healthFastStreak => 'Nuvarande svit';

  @override
  String get healthFastLongestStreak => 'Längsta svit';

  @override
  String get healthFastAverage => 'Genomsnittlig längd';

  @override
  String get healthFastTime => 'Total tid';

  @override
  String get healthFastCompletion => 'Genomförandegrad';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar',
      one: '$count dag',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'En måltid per dag';

  @override
  String get healthFastCustom => 'Anpassad';

  @override
  String get healthFastStatusInProgress => 'Pågår';

  @override
  String get healthFastStatusCompleted => 'Slutförd';

  @override
  String get healthFastStatusBroken => 'Bruten';

  @override
  String get healthFastStatusCancelled => 'Avbruten';

  @override
  String get healthFastsEmpty => 'Inga fastor ännu';

  @override
  String healthBristolType(String type) {
    return 'Bristoltyp $type';
  }

  @override
  String get healthStoolBrown => 'Brun';

  @override
  String get healthStoolDarkBrown => 'Mörkbrun';

  @override
  String get healthStoolLightBrown => 'Ljusbrun';

  @override
  String get healthStoolYellow => 'Gul';

  @override
  String get healthStoolGreen => 'Grön';

  @override
  String get healthStoolBlack => 'Svart';

  @override
  String get healthStoolRed => 'Röd';

  @override
  String get healthStoolWhite => 'Vit';

  @override
  String healthWaterOwnNow(String value) {
    return '$value hittills';
  }

  @override
  String get healthAddComposition => 'Lägg till kroppssammansättning';

  @override
  String get healthAddStages => 'Lägg till sömnfaser';

  @override
  String get healthEnterTotal => 'Ange en totalmängd';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Det här ligger i framtiden.';

  @override
  String get healthWaterTotal => 'Totalt för dagen';

  @override
  String get healthFastLength => 'Längd';

  @override
  String get healthOrderUnsavedTitle => 'Släng den nya ordningen?';

  @override
  String get healthOrderUnsavedMessage => 'Du har inte sparat den ännu.';

  @override
  String get healthLogTitle => 'Vad vill du logga?';

  @override
  String get healthLogEntry => 'Logga en post';

  @override
  String healthLogMetric(String metric) {
    return 'Logga: $metric';
  }

  @override
  String get healthEditEntry => 'Redigera post';

  @override
  String get healthDeleteEntry => 'Ta bort post';

  @override
  String get healthDeleteTitle => 'Vill du ta bort posten?';

  @override
  String get healthDeleteMessage =>
      'Den tas bort från din server. Det går inte att ångra.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Den tas bort från din server, inte från $source. Det går inte att ångra.';
  }

  @override
  String get healthDelete => 'Ta bort';

  @override
  String get healthDay => 'Dag';

  @override
  String get healthWokeUpOn => 'Vaknade den';

  @override
  String get healthEmptyMessage =>
      'Logga din första post eller importera det som redan finns i telefonen.';

  @override
  String healthSaveValue(String value) {
    return 'Spara $value';
  }

  @override
  String get healthFieldRequired => 'Ange ett värde.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Ange ett värde från $lowest till $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Sparas som din egen post. Endurain använder den då i stället för $source, om du inte sätter $source först i ordningen för dina källor.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value hittills, från $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Kroppsvätska';

  @override
  String get healthMuscleMass => 'Muskelmassa';

  @override
  String get healthBoneMass => 'Benmassa';

  @override
  String get healthFellAsleep => 'Somnade';

  @override
  String get healthWokeUp => 'Vaknade';

  @override
  String get healthTimeAsleep => 'Sovtid';

  @override
  String get healthHours => 'Timmar';

  @override
  String get healthMinutes => 'Minuter';

  @override
  String get healthSleepTooLong => 'Det här är längre än natten.';

  @override
  String get healthStagesTooLong =>
      'Djup sömn, lätt sömn och REM-sömn är tillsammans längre än sovtiden.';

  @override
  String get healthNotSet => 'Inte angett';

  @override
  String get healthDateTime => 'Datum och tid';

  @override
  String get healthStoolType => 'Bristol avföringstyp';

  @override
  String get healthBristol1 => '1. Separata hårda klumpar';

  @override
  String get healthBristol2 => '2. Klumpig korv';

  @override
  String get healthBristol3 => '3. Korv med sprickor';

  @override
  String get healthBristol4 => '4. Slät, mjuk korv';

  @override
  String get healthBristol5 => '5. Mjuka klumpar med tydliga kanter';

  @override
  String get healthBristol6 => '6. Grötig, med fransiga kanter';

  @override
  String get healthBristol7 => '7. Flytande';

  @override
  String get healthStoolColor => 'Färg';

  @override
  String get healthNotes => 'Anteckningar';

  @override
  String get healthStartFast => 'Starta fasta';

  @override
  String get healthEditFast => 'Redigera fasta';

  @override
  String get healthFastType => 'Typ av fasta';

  @override
  String get healthFastStart => 'Start';

  @override
  String get healthFastEnd => 'Slut';

  @override
  String get healthFastResult => 'Resultat';

  @override
  String get healthFastEndBeforeStart => 'Slutet måste vara efter starten.';

  @override
  String get healthCompleteFast => 'Slutför fastan';

  @override
  String get healthBreakFast => 'Avsluta i förtid';

  @override
  String get healthBreakFastTitle => 'Avsluta fastan i förtid?';

  @override
  String get healthBreakFastMessage =>
      'Fastan avslutas nu och sparas som bruten.';

  @override
  String get healthCancelFast => 'Avbryt fastan';

  @override
  String get healthCancelFastTitle => 'Avbryta den här fastan?';

  @override
  String get healthCancelFastMessage =>
      'Fastan avslutas nu och sparas som avbruten.';

  @override
  String get healthKeepFasting => 'Fortsätt fasta';

  @override
  String get healthSetTarget => 'Ange mål';

  @override
  String healthTargetTitle(String metric) {
    return 'Mål: $metric';
  }

  @override
  String get healthTargetPerDay => 'Per dag';

  @override
  String get healthTargetHint => 'Lämna tomt för att inte ha något mål.';

  @override
  String get healthUsed => 'Används';

  @override
  String get healthDaySourcesNote =>
      'Endurain använder den första källan i din ordning som har ett värde.';

  @override
  String get healthChangeOrder => 'Ändra källornas ordning';

  @override
  String get healthSources => 'Källor';

  @override
  String get healthSourcesSubtitle =>
      'Var dina data kommer ifrån och vad som används först';

  @override
  String get healthSourcesOrderNote =>
      'När en dag har flera värden används den första källan här som har ett. Det gäller även tidigare dagar.';

  @override
  String get healthSaveOrder => 'Spara ordningen';

  @override
  String get healthOrderSaved => 'Ordningen har sparats.';

  @override
  String get healthYourSources => 'Dina källor';

  @override
  String healthSourceSince(String date) {
    return 'Sedan $date';
  }

  @override
  String get healthRenameSource => 'Byt namn på källa';

  @override
  String get healthSourceName => 'Namn';

  @override
  String get healthSourceNameHint =>
      'Lämna tomt för att använda appens eget namn.';

  @override
  String get sensorsTitle => 'Sensorer';

  @override
  String get sensorsSettingsSubtitle => 'Pulsmätare och andra externa sensorer';

  @override
  String get sensorsHeartRateSection => 'Puls';

  @override
  String get sensorsHeartRateHelp =>
      'Parkoppla en Bluetooth-pulsmätare för att se din puls live.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth är av. Slå på det för att ansluta en sensor.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Tillåt Bluetooth-åtkomst för att ansluta en sensor.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Den här enheten stöder inte Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Sök efter sensorer';

  @override
  String get sensorsScanning => 'Söker…';

  @override
  String get sensorsStopScan => 'Stoppa';

  @override
  String get sensorsNoDevices => 'Inga pulssensorer hittades ännu.';

  @override
  String get sensorsAvailableSection => 'Tillgängliga sensorer';

  @override
  String get sensorsSavedSection => 'Sparad sensor';

  @override
  String get sensorsConnect => 'Anslut';

  @override
  String get sensorsConnecting => 'Ansluter…';

  @override
  String get sensorsConnected => 'Ansluten';

  @override
  String get sensorsDisconnect => 'Koppla från';

  @override
  String get sensorsForget => 'Glöm';

  @override
  String get sensorsConnectionFailed => 'Kunde inte ansluta. Försök igen.';

  @override
  String get sensorsPermissionRequired =>
      'Bluetooth-behörighet krävs för att hitta sensorer.';

  @override
  String get sensorsUnknownDevice => 'Okänd sensor';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Effekt';

  @override
  String get sensorsPowerHelp =>
      'Parkoppla en Bluetooth-effektmätare för att se din effekt live.';

  @override
  String get sensorsNoPowerDevices => 'Inga effektmätare hittades ännu.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadens';

  @override
  String get sensorsCadenceHelp =>
      'Parkoppla en Bluetooth-kadenssensor för att se din kadens live.';

  @override
  String get sensorsNoCadenceDevices => 'Inga kadenssensorer hittades ännu.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Fjärrkraschrapportering';

  @override
  String get diagnosticsRemoteEnable => 'Skicka kraschrapporter';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Skicka krasch- och felrapporter till en diagnostikserver. Detta är skilt från lokal diagnostik; du kan aktivera båda, en eller ingen.';

  @override
  String get diagnosticsRemoteActive => 'Kraschrapporter skickas';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Fjärrkraschrapportering är inte tillgänglig i den här versionen.';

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
    return '$hours tim $minutes min';
  }

  @override
  String durationHours(String hours) {
    return '$hours tim';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String get unitsTitle => 'Enheter';

  @override
  String get unitsSubtitle => 'Enheter för distans, hastighet, höjd och vikt';

  @override
  String get unitsSystemDefault => 'Följ enhetens region';

  @override
  String get unitsMetric => 'Metriskt (km, kg)';

  @override
  String get unitsImperial => 'Imperiellt (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Servern försökte omdirigera till en osäker anslutning. Begäran blockerades för att skydda dina inloggningsuppgifter.';

  @override
  String get errorTooManyRedirects =>
      'Servern omdirigerade för många gånger. Kontrollera serveradressen.';

  @override
  String get audioAnnouncementsTitle => 'Röstmeddelanden';

  @override
  String get audioAnnouncementsSubtitle =>
      'Röstuppdateringar om distans, tid, tempo eller hastighet';

  @override
  String get audioAnnouncementsMasterSwitch => 'Meddela aktivitetens framsteg';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Läser upp din distans, tid, tempo eller hastighet under en inspelning';

  @override
  String get audioAnnouncementsDuckSwitch => 'Sänk annat ljud medan det talas';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Sänker tillfälligt volymen på annat ljud under varje meddelande';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Meddela under dessa aktiviteter';

  @override
  String get audioAnnouncementsByDistance => 'Distans';

  @override
  String get audioAnnouncementsByTime => 'Tid';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Var $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Var $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Minska intervall';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Öka intervall';

  @override
  String get audioAnnouncementsPreview => 'Spela upp exempel';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Förhandsvisning av meddelande är inte tillgänglig på den här enheten';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Ändringarna gäller från nästa inspelning.';

  @override
  String get recordingViewStats => 'Statistik';

  @override
  String get activitySplitCurrent => 'Aktuell delsträcka';

  @override
  String get activitySplitLast => 'Senaste delsträcka';

  @override
  String get activityLap => 'Varv';

  @override
  String activityLapNumber(int number) {
    return 'Varv $number';
  }

  @override
  String get activityLapLast => 'Senaste varv';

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
  String get activityLapsHeading => 'Varv';

  @override
  String get recordingScreenSettingsTitle => 'Inspelningsvy';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Vad en inspelning visar när den startar';

  @override
  String get recordingScreenSettingsDescription =>
      'Välj vyn som en ny inspelning startar med. Du kan växla mellan statistik och karta när som helst; det ändrar inte den här inställningen.';

  @override
  String get splitSettingsTitle => 'Delsträckor';

  @override
  String get splitSettingsSubtitle =>
      'Längden på en delsträcka för varje aktivitet';

  @override
  String get splitSettingsDescription =>
      'Delsträckor visas under inspelningen och meddelanden läses upp i slutet av varje delsträcka.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Favoritaktiviteter';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Aktiviteterna som visas först';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'De här fyra aktiviteterna visas först när du väljer en aktivitet, i appen och på klockan. De andra finns under Fler aktiviteter.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favorit $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Meddelanden läses upp i slutet av varje delsträcka. Ange längden under Delsträckor.';

  @override
  String get recordingViewMap => 'Karta';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distans $distance. Tid $duration. Varv: $lapMetric. Totalt: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Inget tempo';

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
    return 'Varv $lap. Tid $duration. Distans $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Logga in igen för att importera dina hälsodata.';

  @override
  String get errorHealthDataImportFailed =>
      'Det gick inte att importera dina hälsodata. Försök igen.';

  @override
  String get errorHealthDataRefused => 'Servern godtog inte det här värdet.';

  @override
  String get errorHealthDataSourceLimit =>
      'Ditt konto har redan hälsodata från så många appar som servern tar emot. Data från en ny app kan inte importeras.';

  @override
  String get healthDataTitle => 'Dagliga hälsodata';

  @override
  String get healthDataSettingsSubtitle =>
      'Importera steg, sömn, vikt och vatten';

  @override
  String healthDataSetupIntro(String store) {
    return 'Välj vad Endurain får läsa från $store och skicka till din server. Inget skickas förrän du startar en import eller slår på automatisk import.';
  }

  @override
  String get healthDataTotalPerDay => 'Totalt per dag';

  @override
  String get healthDataSleepAndRecovery => 'Sömn och återhämtning';

  @override
  String get healthDataSleepDescription =>
      'Faser, puls, vilopuls, HRV, blodsyre, andning och hudtemperatur under natten';

  @override
  String get healthDataWeightDescription => 'Med kroppsfett, när det har mätts';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Med kroppsfett och kroppsvätska, när det har mätts';

  @override
  String get healthDataHowFarBack => 'Hur långt tillbaka';

  @override
  String get healthDataRange90Days => 'Senaste 90 dagarna';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Skickas till $server. Endurain ändrar aldrig dina data i $store här.';
  }

  @override
  String get healthDataContinue => 'Fortsätt';

  @override
  String get healthDataAutoSubtitle =>
      'När appen öppnas och, om det är tillåtet, i bakgrunden';

  @override
  String get healthDataWhatToImport => 'Vad som ska importeras';

  @override
  String get healthDataNothingSelected => 'Inget valt';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dagar med steg',
      one: 'Dag med steg',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nätter med sömn',
      one: 'Natt med sömn',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Viktmätningar',
      one: 'Viktmätning',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dagar med vatten',
      one: 'Dag med vatten',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Inte importerade än';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted steg',
      one: '$formatted steg',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration sömn';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume vatten';
  }

  @override
  String get healthDataImport => 'Importera';

  @override
  String healthDataImportFrom(String store) {
    return 'Importera från $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importera $count dagar',
      one: 'Importera $count dag',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importerar: $done av $total dagar';
  }

  @override
  String get healthDataStop => 'Stoppa';

  @override
  String get healthDataStopping => 'Stoppar…';

  @override
  String get healthDataUpToDate => 'Allt är importerat';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Senaste import: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Den senaste importen slutfördes inte';

  @override
  String get healthDataNoneFound =>
      'Inga hälsodata hittades för de här dagarna.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Endurains åtkomst kan vara avstängd. iOS berättar inte för appar när den är det.';

  @override
  String get healthDataHowToChangeIos =>
      'Öppna appen Hälsa, tryck på din profilbild, sedan på Appar och tjänster, och välj Endurain. Slå på de data du vill importera.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Inte tillåtet i Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect delar bara äldre dagar om du tillåter ”Åtkomst till tidigare data”.';

  @override
  String get healthDataHistoryLimitIos =>
      'Äldre dagar visas inte eftersom Endurain bara får läsa din senaste historik i Hälsa. Om du vill importera dem öppnar du appen Hälsa, trycker på din profilbild, sedan på Appar och tjänster, väljer Endurain och låter den läsa hela din historik.';

  @override
  String healthDataServerLimit(String date) {
    return 'Din server tar emot hälsodata från och med $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dagar från och med $date. Importen omfattar hela perioden.';
  }

  @override
  String get healthDataImportedEmpty => 'Inget har importerats än.';

  @override
  String get healthDataInstallDescription =>
      'Health Connect krävs för att importera hälsodata. Installera eller uppdatera den för att fortsätta.';

  @override
  String get healthDataSignInTitle => 'Logga in igen för att importera';

  @override
  String get healthDataSignInMessage =>
      'Din server behöver veta vilken app som skickar dessa data. Du loggade in innan Endurain började tala om det.';

  @override
  String get healthDataSignInKeepsData =>
      'Dina inspelningar och inställningar finns kvar på den här telefonen.';

  @override
  String get healthDataSignInButton => 'Logga in igen';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from till $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Förändring i hudtemperatur';
}
