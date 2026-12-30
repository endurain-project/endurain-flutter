// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get error => 'Fout';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Annuleren';

  @override
  String get save => 'Opslaan';

  @override
  String get back => 'Terug';

  @override
  String get requiredField => 'Dit veld is verplicht';

  @override
  String get invalidUrl => 'Voer een geldige URL in';

  @override
  String get errorActivityUploadFailed => 'Kan activiteit niet uploaden';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Kan activiteit niet uploaden: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Het bestandsformaat wordt niet ondersteund';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Het bestand is beschadigd of kon niet worden gelezen';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Er zijn geen activiteiten gevonden in het bestand';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Er is iets misgegaan bij het importeren van de activiteit. Probeer het opnieuw.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'De activiteitenprovider is momenteel niet beschikbaar. Probeer het later opnieuw.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Het uploaden van activiteiten is nog niet geconfigureerd';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Kan het tijdelijke activiteitsbestand niet verwijderen';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Kan het bestand voor het uploaden van de activiteit niet voorbereiden';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Kan deze lokale activiteit niet vinden';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Kan de lokale activiteit niet verwijderen';

  @override
  String get errorLocalDataDeleteFailed =>
      'Afgemeld, maar sommige lokale gegevens konden niet worden verwijderd';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Voltooi of verwijder de huidige opname voordat je lokale gegevens verwijdert';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Deze gegevens zijn opgeslagen door een nieuwere versie van Endurain. Werk de app bij om ze te openen.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Dit account wordt al verwijderd';

  @override
  String get errorAccountDeletionFailed =>
      'Het account kan niet worden verwijderd. Probeer het opnieuw';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Je bent de enige beheerder van deze server. Maak een andere gebruiker beheerder voordat je je account verwijdert';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Je accountgegevens konden niet worden geladen. Probeer het opnieuw';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Het wachtwoord of de code is onjuist';

  @override
  String get errorActivityLocalGpxMissing =>
      'Het lokale activiteitsbestand is niet beschikbaar';

  @override
  String get errorActivityLocalLoadFailed =>
      'Kan lokale activiteiten niet laden';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Kan deze activiteit niet opslaan';

  @override
  String get errorActivityLocalSaveFailed =>
      'Kan de activiteit niet lokaal opslaan';

  @override
  String get errorFetchProvidersFailed => 'Kan aanmeldproviders niet laden';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Kan aanmeldproviders niet laden: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Kan serverinstellingen niet laden';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Kan serverinstellingen niet laden: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Kan training niet converteren naar een activiteitsbestand';

  @override
  String get errorHealthImportFailed => 'Kan training niet importeren';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Kan training niet importeren: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Toegang tot gezondheidsgegevens werd geweigerd';

  @override
  String get errorHealthUnavailable =>
      'Gezondheidsgegevens zijn niet beschikbaar op dit apparaat';

  @override
  String get errorHealthReadFailed => 'Kan gezondheidsgegevens niet lezen';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Je gezondheidsgegevens konden niet worden geladen. Probeer het opnieuw.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Je wijziging kon niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String get errorHealthEntryChanged =>
      'Dit is intussen ergens anders gewijzigd. Controleer het en sla opnieuw op.';

  @override
  String get errorHealthEntryExists =>
      'Je hebt al een eigen vermelding voor deze dag. Sla opnieuw op om die te wijzigen.';

  @override
  String get errorHealthEntryInvalid =>
      'De server heeft deze waarden niet geaccepteerd. Controleer ze en probeer het opnieuw.';

  @override
  String get errorHealthFastOverlaps =>
      'Deze vastenperiode overlapt met een andere, of er is nog een andere bezig.';

  @override
  String get errorHealthSaveFailed =>
      'Kan de training niet opslaan in gezondheid';

  @override
  String get errorLoginError => 'Kan niet aanmelden';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Kan niet aanmelden: $details';
  }

  @override
  String get errorLoginFailed => 'Aanmelden mislukt';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Aanmelden mislukt: $details';
  }

  @override
  String get errorMfaVerificationError => 'Kan MFA-code niet verifiëren';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Kan MFA-code niet verifiëren: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA-verificatie mislukt';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA-verificatie mislukt: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Er is geen sessie-ID van de server ontvangen';

  @override
  String get errorMfaSessionMissing =>
      'Je inlogsessie is verloren gegaan. Meld je opnieuw aan.';

  @override
  String get errorSsoCallbackFailed =>
      'Eenmalige aanmelding (SSO) kon niet worden voltooid. Probeer het opnieuw.';

  @override
  String get errorNotAuthenticated => 'Je bent niet aangemeld';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'De aanmeldverifier is niet gevonden. Start het aanmelden opnieuw.';

  @override
  String get errorServerUrlNotConfigured => 'Server-URL is niet geconfigureerd';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Deze server vereist een beveiligde (HTTPS-)verbinding';

  @override
  String get errorSessionExpired =>
      'Je sessie is verlopen. Meld je opnieuw aan.';

  @override
  String get errorSsoTokenExchangeError => 'Kan SSO-aanmelding niet voltooien';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Kan SSO-aanmelding niet voltooien: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Tokenuitwisseling mislukt';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Tokenuitwisseling mislukt: $details';
  }

  @override
  String get errorRequestTimeout =>
      'De aanvraag is verlopen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get errorNetworkUnavailable =>
      'Kan de server niet bereiken. Controleer je verbinding en het serveradres';

  @override
  String get errorSecureConnectionFailed =>
      'Kan geen beveiligde verbinding met de server maken. Controleer of het certificaat geldig is en door dit apparaat wordt vertrouwd, en of de datum en tijd van het apparaat kloppen.';

  @override
  String get errorServerUpgradeInProgress =>
      'De server wordt bijgewerkt. Probeer het later opnieuw.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Deze server draait een oudere versie van Endurain. De app heeft Endurain $minimumVersion of nieuwer nodig.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Kan niet verwijderen uit beveiligde opslag. De opslag van je apparaat is mogelijk niet beschikbaar.';

  @override
  String get errorSecureStorageReadFailed =>
      'Kan niet lezen uit beveiligde opslag. De opslag van je apparaat is mogelijk niet beschikbaar.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Kan niet schrijven naar beveiligde opslag. De opslag van je apparaat is mogelijk niet beschikbaar.';

  @override
  String get errorSettingSaveFailed => 'Kan deze instelling niet opslaan';

  @override
  String get errorUnexpectedResponseFormat =>
      'De server gaf een onverwacht antwoord';

  @override
  String get errorUnsupportedHttpMethod => 'Niet-ondersteunde HTTP-methode';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Niet-ondersteunde HTTP-methode: $details';
  }

  @override
  String get errorSignUpFailed => 'Het account kon niet worden aangemaakt';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Het account kon niet worden aangemaakt: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'De verificatie-e-mail kon niet opnieuw worden verstuurd. Probeer het later opnieuw.';

  @override
  String get errorSignUpUsernameTaken => 'Die gebruikersnaam is al in gebruik';

  @override
  String get errorSignUpDisabled =>
      'Deze server accepteert geen nieuwe accounts';

  @override
  String get errorSignUpStepUnsupported =>
      'De server beantwoordde de registratie met een stap die deze versie van de app niet ondersteunt. Werk de app bij en probeer het opnieuw.';

  @override
  String get errorLoginInvalidCredentials =>
      'Onjuiste gebruikersnaam of wachtwoord. Als je je net hebt geregistreerd, wacht je account misschien nog op bevestiging van het e-mailadres of goedkeuring door een beheerder.';

  @override
  String get loginTitle => 'Aanmelden';

  @override
  String get login => 'Aanmelden';

  @override
  String get logout => 'Afmelden';

  @override
  String get logoutConfirmTitle => 'Afmelden';

  @override
  String get logoutConfirmMessage => 'Weet je zeker dat je je wilt afmelden?';

  @override
  String get legacyDataTitle => 'Activiteiten van vóór de serverupdate';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Op dit apparaat staan activiteiten die zijn opgeslagen voor een account op deze server van vóór de update van de server. Zijn ze van jou, $username? Zo ja, dan worden de activiteiten die nog wachten naar je account geüpload.';
  }

  @override
  String get legacyDataMessage =>
      'Op dit apparaat staan activiteiten die zijn opgeslagen voor een account op deze server van vóór de update van de server. Horen ze bij het account waarmee je net bent ingelogd? Zo ja, dan worden de activiteiten die nog wachten daarnaar geüpload.';

  @override
  String get legacyDataConfirm => 'Ze zijn van mij';

  @override
  String get legacyDataDecline => 'Niet van mij';

  @override
  String get errorActivityUploadLimit =>
      'De server heeft te veel uploads van je in behandeling. De app probeert het later opnieuw.';

  @override
  String get errorPasswordChangeFailed => 'Kan het wachtwoord niet wijzigen';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Kan het wachtwoord niet wijzigen: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Deze server vroeg om een inlogstap die deze versie van de app niet ondersteunt. Werk de app bij en probeer het opnieuw.';

  @override
  String get errorSsoEmailMissing =>
      'Je identiteitsprovider heeft geen e-mailadres gedeeld, en dat is nodig om je account aan te maken.';

  @override
  String get errorSsoEmailUnverified =>
      'Je identiteitsprovider heeft je e-mailadres niet geverifieerd. Verifieer het daar en probeer het opnieuw.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Geen enkel account past bij deze aanmelding en deze server maakt niet automatisch accounts aan. Vraag het je beheerder.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Een account gebruikt dit e-mailadres al, maar deze provider kan daarop niet inloggen. Log op een andere manier in of vraag het je beheerder.';

  @override
  String get errorSsoApprovalPending =>
      'Je account wacht op goedkeuring door een beheerder.';

  @override
  String get errorSsoAccountDisabled =>
      'Dit account is uitgeschakeld. Neem contact op met je beheerder.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Deze server staat single sign-on vanuit deze app niet toe. Vraag je beheerder om com.endurain.endurain:/auth/sso/callback toe te voegen aan ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Je beheerder vereist verificatie in twee stappen. Stel die in via de Endurain-webapp en probeer het opnieuw.';

  @override
  String get errorActivityFileTooLarge =>
      'Het activiteitsbestand is te groot voor deze server';

  @override
  String get errorActivityUnsupportedFileType =>
      'Deze server accepteert dit soort activiteitsbestand niet';

  @override
  String get errorTooManyRequests =>
      'Te veel pogingen. Wacht even en probeer het opnieuw.';

  @override
  String get passwordChangeTitle => 'Kies een nieuw wachtwoord';

  @override
  String get passwordChangeMessage =>
      'Een beheerder heeft je wachtwoord ingesteld. Kies een nieuw wachtwoord om het inloggen af te ronden.';

  @override
  String get newPassword => 'Nieuw wachtwoord';

  @override
  String get confirmNewPassword => 'Bevestig nieuw wachtwoord';

  @override
  String get passwordsDoNotMatch => 'De wachtwoorden komen niet overeen';

  @override
  String get changePassword => 'Wachtwoord wijzigen';

  @override
  String get logoutServerFailedWarning =>
      'Kan niet afmelden bij de server, maar lokaal afgemeld';

  @override
  String get logoutAndDeleteLocalData =>
      'Afmelden en lokale gegevens verwijderen';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Activiteiten, routes, gezondheidsimports en horlogesessies die op dit apparaat zijn opgeslagen, worden verwijderd, ook activiteiten die nog niet zijn geüpload. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get deleteAccount => 'Account verwijderen';

  @override
  String get deleteAccountWarning =>
      'Hiermee worden je Endurain-account en alles wat de server ervoor bewaart definitief verwijderd: activiteiten, gezondheidsgegevens, uitrusting en instellingen. De activiteiten en gezondheidsimports die op dit apparaat zijn opgeslagen, worden ook verwijderd.';

  @override
  String get deleteAccountInWebApp =>
      'Je account meldt zich aan via een identiteitsprovider, dus het verwijderen wordt bevestigd met een nieuwe aanmelding in de Endurain-webapp. Open de webapp en verwijder het account in de beveiligingsinstellingen. Gebruik hier daarna “Afmelden en lokale gegevens verwijderen” om te wissen wat dit apparaat bewaart.';

  @override
  String get deleteAccountOpenWebApp => 'Webapp openen';

  @override
  String get deleteAccountConfirmTitle => 'Je account verwijderen?';

  @override
  String get deleteAccountConfirmMessage =>
      'Je account en alle bijbehorende gegevens worden definitief verwijderd. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get deleteAccountDone => 'Je account is verwijderd.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Kan SSO-aanmelding niet openen in de systeembrowser';

  @override
  String ssoSignInWith(String provider) {
    return 'Aanmelden met $provider';
  }

  @override
  String get ssoOrDivider => 'OF';

  @override
  String get next => 'Volgende';

  @override
  String get username => 'Gebruikersnaam';

  @override
  String get usernameHint => 'Voer je gebruikersnaam in';

  @override
  String get password => 'Wachtwoord';

  @override
  String get passwordHint => 'Voer je wachtwoord in';

  @override
  String get showPassword => 'Wachtwoord tonen';

  @override
  String get mfaTitle => 'Tweestapsverificatie';

  @override
  String get mfaCode => 'MFA-code';

  @override
  String get mfaCodeHint => 'Voer de 6-cijferige code in';

  @override
  String get mfaCodeRequired => 'Voer de MFA-code in';

  @override
  String get mfaBackupCode => 'Back-upcode';

  @override
  String get mfaBackupCodeHint =>
      'Voer een van je back-upcodes van 8 tekens in';

  @override
  String get mfaUseBackupCode => 'Een back-upcode gebruiken';

  @override
  String get mfaUseAuthenticatorCode =>
      'Een code uit je authenticator-app gebruiken';

  @override
  String get verify => 'Verifiëren';

  @override
  String get signUpLink => 'Nog geen account? Registreer je';

  @override
  String get signUpCreateAccount => 'Account aanmaken';

  @override
  String get signUpName => 'Naam';

  @override
  String get signUpEmail => 'E-mail';

  @override
  String get signUpConfirmPassword => 'Wachtwoord bevestigen';

  @override
  String get signUpPasswordFromEmail =>
      'Je kiest je wachtwoord via de link die we je per e-mail sturen.';

  @override
  String get signUpInvalidUsername =>
      'Gebruik alleen de letters a–z zonder accenten, cijfers, punten, koppeltekens en underscores';

  @override
  String get signUpInvalidEmail => 'Voer een geldig e-mailadres in';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Gebruik minstens $min tekens';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Controleer je e-mail. Open de link die we naar $email hebben gestuurd om je adres te bevestigen en je wachtwoord te kiezen.';
  }

  @override
  String get signUpAwaitApproval =>
      'Je account is aangemaakt. Een beheerder moet het goedkeuren voordat je je kunt aanmelden.';

  @override
  String get signUpReady =>
      'Je account is aangemaakt. Je kunt je nu aanmelden.';

  @override
  String get signUpBackToLogin => 'Terug naar aanmelden';

  @override
  String get signUpResendVerification => 'Verificatie-e-mail opnieuw sturen';

  @override
  String get signUpResendSent =>
      'Als dit adres op verificatie wacht, is er een nieuwe e-mail onderweg.';

  @override
  String get activityDiscard => 'Weggooien';

  @override
  String get activityDiscardConfirmMessage =>
      'Hiermee worden de opgenomen punten van deze activiteit verwijderd.';

  @override
  String get activityDiscardConfirmTitle => 'Activiteit weggooien?';

  @override
  String get activityLocationPermissionDenied =>
      'Locatietoestemming is vereist om een activiteit op te nemen.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Locatietoestemming is geblokkeerd. Open de instellingen om locatietoegang toe te staan.';

  @override
  String get activityLocationPrecisionRequired =>
      'Opnemen vereist een exacte locatie. Open de instellingen om exacte locatie toe te staan.';

  @override
  String get activityLocationServiceDisabled =>
      'Locatievoorzieningen zijn uitgeschakeld.';

  @override
  String get activityLocationStreamFailed =>
      'Locatie-updates zijn onverwacht gestopt.';

  @override
  String get activityGpxGenerationFailed =>
      'Kan het GPX-bestand van de activiteit niet aanmaken.';

  @override
  String get activityLocalSaveFailed =>
      'Kan deze activiteit niet op dit apparaat opslaan.';

  @override
  String get activityOpenSettings => 'Instellingen openen';

  @override
  String get activityPause => 'Pauzeren';

  @override
  String get activityRecordingEmpty => 'Er zijn geen GPS-punten opgenomen.';

  @override
  String get activityRecordingFailed => 'Opname mislukt.';

  @override
  String get activityResume => 'Hervatten';

  @override
  String get activityRetryUpload => 'Upload opnieuw proberen';

  @override
  String get activityDone => 'Klaar';

  @override
  String get activityViewHistory => 'Geschiedenis bekijken';

  @override
  String get activityDeleteLocal => 'Lokale kopie verwijderen';

  @override
  String get activityExportFile => 'Activiteitsbestand delen';

  @override
  String get activityExportFileSubject => 'Endurain-activiteit';

  @override
  String get activityDeleteLocalConfirmTitle =>
      'Lokale activiteit verwijderen?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Hiermee worden het lokale activiteitsrecord en het activiteitsbestand van dit apparaat verwijderd.';

  @override
  String get activityStart => 'Starten';

  @override
  String get activityTrackingNotificationTitle => 'Activiteit opnemen';

  @override
  String get activityTrackingNotificationText =>
      'Endurain volgt je locatie om deze activiteit op te nemen.';

  @override
  String get activityStatDistance => 'Afstand';

  @override
  String get activityStatDuration => 'Tijd';

  @override
  String get activityStatElapsedTime => 'Verstreken tijd';

  @override
  String get activityStatSpeed => 'Snelheid';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Max. snelheid';

  @override
  String get activityStatElevationGain => 'Stijging';

  @override
  String get activityStatHeartRate => 'Hartslag';

  @override
  String get activityStatAvgHeartRate => 'Gem. hartslag';

  @override
  String get activityStatPower => 'Vermogen';

  @override
  String get activityStatAvgPower => 'Gem. vermogen';

  @override
  String get activityStatCadence => 'Cadans';

  @override
  String get activityStatAvgCadence => 'Gem. cadans';

  @override
  String get activityStop => 'Stoppen';

  @override
  String get activityStopAndSave => 'Stoppen en opslaan';

  @override
  String get activityStopConfirmMessage =>
      'Kies of je deze opname wilt bewaren of weggooien.';

  @override
  String get activityStopConfirmTitle => 'Activiteit beëindigen?';

  @override
  String get activityStopping => 'Bezig met stoppen';

  @override
  String get activityTypeHike => 'Wandeltocht';

  @override
  String get activityTypeLabel => 'Activiteitstype';

  @override
  String get activityTypeOther => 'Overig';

  @override
  String get activityTypeRide => 'Fietsen';

  @override
  String get activityTypeRun => 'Hardlopen';

  @override
  String get activityTypeWalk => 'Wandelen';

  @override
  String get activityTypeTrailRun => 'Traillopen';

  @override
  String get activityTypeTrackRun => 'Baanlopen';

  @override
  String get activityTypeGravelRide => 'Gravelfietsen';

  @override
  String get activityTypeMtbRide => 'Mountainbiken';

  @override
  String get activityTypeCommutingRide => 'Woon-werkfietsen';

  @override
  String get activityTypeEbikeRide => 'E-biken';

  @override
  String get activityTypeEbikeMountainRide => 'E-mountainbiken';

  @override
  String get activityTypeSnowShoeing => 'Sneeuwschoenwandelen';

  @override
  String get activityTypeSailing => 'Zeilen';

  @override
  String get activityTypeRowing => 'Roeien';

  @override
  String get activityTypeKayaking => 'Kajakken';

  @override
  String get activityTypeStandUpPaddling => 'Suppen';

  @override
  String get activityTypeSurf => 'Surfen';

  @override
  String get activityTypeWindsurf => 'Windsurfen';

  @override
  String get activityTypeOpenWaterSwimming => 'Openwaterzwemmen';

  @override
  String get activityTypeAlpineSki => 'Alpineskiën';

  @override
  String get activityTypeNordicSki => 'Langlaufen';

  @override
  String get activityTypeSnowboard => 'Snowboarden';

  @override
  String get activityTypeIceSkate => 'Schaatsen';

  @override
  String get activityTypeInlineSkating => 'Skeeleren';

  @override
  String get activityTypeGroupRunning => 'Hardlopen';

  @override
  String get activityTypeGroupCycling => 'Fietsen';

  @override
  String get activityTypeGroupWalking => 'Wandelen';

  @override
  String get activityTypeGroupWater => 'Watersport';

  @override
  String get activityTypeGroupWinter => 'Wintersport';

  @override
  String get activityTypeMore => 'Meer activiteiten';

  @override
  String get activityUploadFailed => 'Uploaden mislukt';

  @override
  String get activityUploadCleanupFailed => 'Geüpload, maar opschonen mislukt';

  @override
  String get activityUploadReady => 'Klaar om te uploaden';

  @override
  String get activityUploadAwaitingSignIn =>
      'Opgeslagen op dit apparaat. Wordt geüpload nadat je bent ingelogd.';

  @override
  String get activityUploaded => 'Geüpload';

  @override
  String get activityUploading => 'Bezig met uploaden';

  @override
  String get activityUploadStatusPending => 'In behandeling';

  @override
  String get activityUploadStatusUploaded => 'Geüpload';

  @override
  String get activityUploadStatusFailed => 'Mislukt';

  @override
  String get activityHistoryTitle => 'Activiteitengeschiedenis';

  @override
  String get activityHistorySettingsSubtitle =>
      'Voltooide activiteiten opgeslagen op dit apparaat';

  @override
  String get activityRetainUploadedFiles =>
      'Geüploade activiteitsbestanden bewaren';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Bewaart voltooide activiteitsbestanden na het uploaden in de privéopslag van de app.';

  @override
  String get activityAutoPauseTitle => 'Automatisch pauzeren';

  @override
  String get activityAutoPauseSubtitle =>
      'Pauzeert automatisch wanneer je stopt met bewegen';

  @override
  String get activityAutoPauseToggleLabel => 'Automatisch pauzeren';

  @override
  String get activityAutoPauseToggleDescription =>
      'Pauzeert de opname wanneer je stopt met bewegen en hervat zodra je weer beweegt.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Kies hoe lang zonder beweging gewacht moet worden voordat er wordt gepauzeerd.';

  @override
  String get activityAutoPauseWearOsNote =>
      'De Wear OS-app gebruikt deze instelling ook. Die pauzeert zodra je stilstaat, zonder de vertraging. Automatisch pauzeren werkt alleen bij activiteiten die het horloge ondersteunt. Een training die al op het horloge loopt, houdt de instelling waarmee die begon.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'De Apple Watch-app gebruikt deze instellingen ook. Een training die al op het horloge loopt, houdt de instelling waarmee die begon.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds seconden';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Hartslag uit Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Neemt de hartslag op van apparaten zoals AirPods Pro 3. Als je een opname start, eindigt een training die in een andere app loopt. Wordt niet gebruikt zolang er een bluetooth-hartslagsensor is verbonden.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Hartslag uit Apple Health gebruiken?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Zo wordt de hartslag van apparaten zoals AirPods Pro 3 opgenomen. iOS staat dit alleen toe terwijl er in Endurain een training loopt, en dat beëindigt een training in een andere app. Je kunt dit later wijzigen in Instellingen > Sensoren.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Hartslag gebruiken';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Niet gebruiken';

  @override
  String get activityAutoPausedIndicator => 'Automatisch gepauzeerd';

  @override
  String get activityPausedIndicator => 'Gepauzeerd';

  @override
  String get activityLiveActivityStale =>
      'Open Endurain om de opname voort te zetten';

  @override
  String get startCountdownSettingsTitle => 'Startaftelling';

  @override
  String get startCountdownSettingsSubtitle =>
      'Aftellen voordat de opname begint';

  @override
  String get startCountdownToggleLabel => 'Aftellen voor het starten';

  @override
  String get startCountdownToggleDescription =>
      'Geeft je tijd om je telefoon weg te stoppen voordat de opname begint.';

  @override
  String get startCountdownDurationHelperText =>
      'Kies hoe lang het aftellen duurt.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds seconden';
  }

  @override
  String get startCountdownVoiceLabel => 'Aftellen uitspreken';

  @override
  String get startCountdownVoiceDescription =>
      'Spreekt de laatste seconden uit en meldt wanneer de opname is begonnen.';

  @override
  String get activityStartCountdownTitle => 'Opname begint over';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Resterende seconden: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Nu starten';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Opname gestart';

  @override
  String get audioAnnouncementsAutoPaused => 'Opname gepauzeerd';

  @override
  String get audioAnnouncementsAutoResumed => 'Opname hervat';

  @override
  String get activityHistoryEmpty =>
      'Geen voltooide activiteiten opgeslagen op dit apparaat.';

  @override
  String get activityHistoryLoadFailed => 'Kan lokale activiteiten niet laden.';

  @override
  String get activityHistoryRefresh => 'Vernieuwen';

  @override
  String get activityHistoryLocalActivities => 'Lokale activiteiten';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Duur: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Afstand: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Upload: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Meer laden';

  @override
  String get activityHistoryDetailsTitle => 'Activiteitsdetails';

  @override
  String get activityHistoryDetailsMissing =>
      'Deze lokale activiteit is niet meer beschikbaar.';

  @override
  String get activityHistorySummary => 'Samenvatting';

  @override
  String get activityHistoryActions => 'Acties';

  @override
  String get activityHistoryType => 'Type';

  @override
  String get activityHistoryStartedAt => 'Gestart';

  @override
  String get activityHistoryEndedAt => 'Beëindigd';

  @override
  String get activityHistoryDurationLabel => 'Duur';

  @override
  String get activityHistoryDistanceLabel => 'Afstand';

  @override
  String get activityHistoryAverageSpeed => 'Gemiddelde snelheid';

  @override
  String get activityHistoryPointCount => 'GPS-punten';

  @override
  String get activityHistoryUploadStatusLabel => 'Upload';

  @override
  String get activityHistoryFileStatus => 'Activiteitsbestand';

  @override
  String get activityRouteMapSemanticsLabel =>
      'Kaart van de route van de activiteit';

  @override
  String get activityHistoryFileAvailable => 'Opgeslagen op dit apparaat';

  @override
  String get activityHistoryFileMissing => 'Niet beschikbaar op dit apparaat';

  @override
  String get recordTab => 'Opnemen';

  @override
  String get myLocation => 'Mijn locatie';

  @override
  String get mapSemanticsLabel => 'Kaart van je locatie en de opgenomen route';

  @override
  String get settingsTab => 'Instellingen';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® is een geregistreerd handelsmerk van João Vitória Silva';

  @override
  String get settingsScreen => 'Instellingen';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsSectionGeneral => 'Algemeen';

  @override
  String get settingsSectionRecording => 'Opnemen';

  @override
  String get settingsSectionDevices => 'Apparaten en integraties';

  @override
  String get settingsSectionData => 'Gegevens';

  @override
  String get settingsSectionPrivacySupport => 'Privacy en ondersteuning';

  @override
  String get deviceAccessTitle => 'Toegang tot apparaat';

  @override
  String get deviceAccessSubtitle =>
      'Toegang tot locatie- en gezondheidsgegevens beheren';

  @override
  String get deviceAccessLocationSection => 'Locatie';

  @override
  String get deviceAccessHealthSection => 'Gezondheidsgegevens';

  @override
  String get deviceAccessLocationTitle => 'Toegang tot locatie';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Toegang tot Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Toegestaan';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth staat uit';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Geblokkeerd in systeeminstellingen';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Niet toegestaan';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Niet beschikbaar op dit apparaat';

  @override
  String get deviceAccessChecking => 'Toegang wordt gecontroleerd…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Locatieservices zijn uitgeschakeld';

  @override
  String get deviceAccessLocationAlways => 'Altijd toegestaan';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Toegestaan tijdens het gebruik van de app';

  @override
  String get deviceAccessLocationApproximate =>
      'Toegestaan, alleen geschatte locatie';

  @override
  String get deviceAccessLocationBlocked =>
      'Geblokkeerd in systeeminstellingen';

  @override
  String get deviceAccessLocationNotAllowed => 'Niet toegestaan';

  @override
  String get deviceAccessHealthUnavailable =>
      'Niet beschikbaar op dit apparaat';

  @override
  String get deviceAccessHealthRequired => 'Health Connect is vereist';

  @override
  String get deviceAccessHealthSetUp =>
      'Toegang tot gezondheidsgegevens ingesteld';

  @override
  String get deviceAccessHealthNeedsAttention => 'Toegang heeft aandacht nodig';

  @override
  String get deviceAccessHealthNotAllowed => 'Niet toegestaan';

  @override
  String get language => 'Taal';

  @override
  String get languageSystemDefault => 'Systeemstandaard';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Aanmelden';

  @override
  String get signInConnectServerSubtitle =>
      'Neem nu offline op en synchroniseer je activiteiten later';

  @override
  String get serverSettingsTitle => 'Serverinstellingen';

  @override
  String connectedToServer(String server) {
    return 'Verbonden met $server';
  }

  @override
  String get loggedIn => 'Aangemeld';

  @override
  String get serverNotSecure => 'Niet beveiligd (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Je Endurain-server moet worden bijgewerkt naar $minimumVersion of nieuwer. Tot die tijd blijven activiteiten op deze telefoon en worden ze na de update geüpload.';
  }

  @override
  String get serverSignInHintBanner =>
      'Activiteiten worden op deze telefoon opgeslagen. Meld je aan bij je Endurain-server om ze te uploaden.';

  @override
  String get serverSignInHintDismiss => 'Verbergen';

  @override
  String get notConfigured => 'Niet geconfigureerd';

  @override
  String get notLoggedIn => 'Niet aangemeld';

  @override
  String get serverUrl => 'Server-URL';

  @override
  String get serverProtocol => 'Serverprotocol';

  @override
  String get serverUrlHint => 'voorbeeld.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Inloggen bij $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Onveilige verbinding';

  @override
  String get warnHttpServerUrlMessage =>
      'Deze server-URL gebruikt gewone HTTP. Je aanmeldgegevens en gegevens worden zonder versleuteling verzonden. Ga alleen door als je het risico begrijpt en accepteert.';

  @override
  String get warnHttpServerUrlConfirm => 'Toch doorgaan';

  @override
  String get tileServerUrl => 'URL van kaarttegelserver';

  @override
  String get mapTilesSettingsTitle => 'Kaarttegels';

  @override
  String get mapTilesSettingsSubtitle =>
      'Tegelserver voor het tekenen van kaarten';

  @override
  String get mapTilesSettingsNote =>
      'Geldt zolang je met deze server verbonden bent. Opnieuw inloggen vervangt deze door de tegelinstelling van je server, als die er een heeft.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'De kaarttegelinstelling kon niet worden geladen.';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Andere tegelserverhost';

  @override
  String get tileServerHostWarningMessage =>
      'De host van de tegelserver verschilt van de host van je Endurain-server. Tegels worden geladen van een externe server. Wil je doorgaan?';

  @override
  String get savedSuccessfully => 'Instellingen opgeslagen';

  @override
  String get diagnostics => 'Diagnostiek';

  @override
  String get diagnosticsSubtitle => 'Lokale crashcontext';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Privacybeleid';

  @override
  String get privacyPolicySubtitle => 'Hoe Endurain met je gegevens omgaat';

  @override
  String get openLinkFailed => 'Kan de link niet openen';

  @override
  String get diagnosticsTitle => 'Diagnostiek';

  @override
  String get diagnosticsCollection => 'Verzameling';

  @override
  String get diagnosticsEnable => 'Diagnostiek verzamelen';

  @override
  String get diagnosticsEnableSubtitle =>
      'Recente app-gebeurtenissen en fouten op dit apparaat opslaan';

  @override
  String get diagnosticsDisabled =>
      'Het verzamelen van diagnostiek staat uit. Schakel het in om app-gebeurtenissen en fouten op dit apparaat vast te leggen.';

  @override
  String get diagnosticsEmpty =>
      'Er is nog geen diagnostische informatie vastgelegd.';

  @override
  String get diagnosticsCopy => 'Kopiëren';

  @override
  String get diagnosticsCopied => 'Diagnostiek gekopieerd';

  @override
  String get diagnosticsClear => 'Wissen';

  @override
  String get diagnosticsCleared => 'Diagnostiek gewist';

  @override
  String get diagnosticsSummary => 'Samenvatting';

  @override
  String get diagnosticsLastUpdated => 'Laatst bijgewerkt';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Gebeurtenissen: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Fouten: $count';
  }

  @override
  String get diagnosticsEvents => 'Gebeurtenissen';

  @override
  String get diagnosticsNoEvents => 'Geen gebeurtenissen vastgelegd';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Gebeurtenis: $event';
  }

  @override
  String get diagnosticsErrors => 'Fouten';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Fout: $type';
  }

  @override
  String get diagnosticsActions => 'Acties';

  @override
  String get diagnosticsRawReport => 'Ruw rapport';

  @override
  String get healthSyncSettingsTitle => 'Gezondheidssynchronisatie';

  @override
  String get healthSyncSettingsSubtitle =>
      'Trainingen importeren van je gezondheidsplatform';

  @override
  String get healthSyncScreenTitle => 'Gezondheidssynchronisatie';

  @override
  String get healthAccessScreenTitle => 'Toegang tot gezondheidsgegevens';

  @override
  String get healthAccessSettingsSubtitle =>
      'Opnames opslaan en trainingen importeren';

  @override
  String get healthAccessSaveSection => 'Opslaan';

  @override
  String get healthAccessImportSection => 'Importeren';

  @override
  String get healthAccessImportSignedOut =>
      'Log in op een Endurain-server om trainingen te importeren.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS vertelt apps niet of ze Gezondheid-gegevens mogen lezen. Ontbreken er trainingen bij het importeren, controleer dan de leestoegang van Endurain in de Gezondheid-app.';

  @override
  String get healthAccessHowToChange => 'Toegang wijzigen';

  @override
  String get healthAccessHowToChangeIos =>
      'Open de Gezondheid-app, tik op je profielfoto, dan op Apps en services, en selecteer Endurain. Zet aan wat Endurain mag delen om je opnames op te slaan en wat het mag lezen om je trainingen te importeren.';

  @override
  String get healthAccessAllow => 'Toegang toestaan';

  @override
  String get healthAccessWorkouts => 'Trainingen';

  @override
  String get healthAccessWorkoutRoutes => 'Trainingsroutes';

  @override
  String get healthAccessHeartRate => 'Hartslag';

  @override
  String get healthAccessDistance => 'Afstand';

  @override
  String get healthAccessEnergy => 'Verbrande energie';

  @override
  String get healthAccessAllowed => 'Toegestaan';

  @override
  String get healthAccessNeedsAttention => 'Heeft aandacht nodig';

  @override
  String get healthAccessManagedBySystem => 'Beheerd in systeeminstellingen';

  @override
  String get healthAccessBlockedTitle => 'Sta toegang toe in Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect vraagt niet meer nadat toegang twee keer is geweigerd. Open Health Connect om Endurain toe te staan trainingen, routes, afstand en hartslag op te slaan en te lezen.';

  @override
  String get healthAccessOpenHealthConnect => 'Health Connect openen';

  @override
  String get healthSyncAuthorize => 'Importeren starten';

  @override
  String get healthSyncInstallProvider => 'Health Connect installeren';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect is vereist om trainingen te synchroniseren. Installeer het om door te gaan.';

  @override
  String get healthSyncUnsupported =>
      'Gezondheidssynchronisatie is niet beschikbaar op dit apparaat.';

  @override
  String get healthSyncSelectAll => 'Alles selecteren';

  @override
  String get healthSyncClearSelection => 'Selectie wissen';

  @override
  String healthSyncImportSelected(int count) {
    return 'Selectie importeren ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trainingen geïmporteerd.',
      one: '$count training geïmporteerd.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Geen GPS-route';

  @override
  String get healthSyncRouteWithheldLabel => 'Toegang tot route vereist';

  @override
  String get healthSyncEmptyState =>
      'Geen trainingen gevonden in de geselecteerde periode.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Als er een training ontbreekt, controleer dan in de Gezondheid-app of Endurain trainingen mag lezen. iOS laat Endurain niet weten wanneer deze toegang uitstaat.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Sommige trainingen kunnen niet worden geïmporteerd totdat toegang tot trainingsroutes is verleend. Open Health Connect → Rechten en sta trainingsroutes toe voor Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Buitentrainingen zonder GPS-route worden zonder kaart geüpload. Als de Gezondheid-app voor een training wel een route toont, open je in de Gezondheid-app je profiel en vervolgens Apps en services, selecteer je Endurain en zet je Trainingsroutes aan.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Sommige oudere trainingen ontbreken mogelijk. Als je \'Toegang tot eerdere gegevens\' niet toestaat, deelt Health Connect alleen trainingen vanaf 30 dagen voordat je Endurain voor het eerst toegang gaf.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Oudere trainingen worden niet getoond omdat Endurain alleen je recente Gezondheid-geschiedenis mag lezen. Om ze te importeren, open je de Gezondheid-app, tik je op je profielfoto, dan op Apps en services, selecteer je Endurain en laat je het je hele geschiedenis lezen.';

  @override
  String get healthSyncReviewAccess => 'Toegang controleren';

  @override
  String get healthSyncAutoSyncTitle => 'Automatisch importeren';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Nieuwe trainingen bij het openen van de app en, indien toegestaan, op de achtergrond.';

  @override
  String get healthSyncStopImporting => 'Stoppen met importeren';

  @override
  String get healthSyncStopImportingTitle =>
      'Stoppen met het importeren van trainingen?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automatisch importeren wordt uitgeschakeld en deze telefoon vergeet welke trainingen hij voor deze server heeft geïmporteerd. Geïmporteerde activiteiten blijven in je geschiedenis en Endurain behoudt zijn toegang tot gezondheidsgegevens.';

  @override
  String get healthSyncBadgeNonImportable => 'Niet-importeerbaar';

  @override
  String get healthSaveToggleLabel => 'Opnames opslaan';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Elke training die je op deze iPhone opneemt, wordt met route, afstand en hartslag aan Apple Health toegevoegd. De Apple Watch slaat zijn eigen trainingen op.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Elke training die je op deze telefoon of op je Wear OS-horloge opneemt, wordt met route, afstand en hartslag aan Health Connect toegevoegd.';

  @override
  String get healthSaveAccessMissing => 'Endurain mag geen trainingen opslaan.';

  @override
  String get healthSyncViewAvailable => 'Beschikbaar';

  @override
  String get healthSyncViewImported => 'Geïmporteerd';

  @override
  String get healthSyncDateRange => 'Trainingsperiode';

  @override
  String get healthSyncRange30Days => 'Laatste 30 dagen';

  @override
  String get healthSyncRange3Months => 'Laatste 3 maanden';

  @override
  String get healthSyncRange6Months => 'Laatste 6 maanden';

  @override
  String get healthSyncRangeYear => 'Afgelopen jaar';

  @override
  String get healthSyncRangeAll => 'Volledige geschiedenis';

  @override
  String get healthSyncRangeCustom => 'Aangepaste periode';

  @override
  String get healthSyncImportedEmpty =>
      'Geen geïmporteerde trainingen voor deze verbinding.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Geïmporteerd: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Herstellen';

  @override
  String get healthTab => 'Gezondheid';

  @override
  String get healthGroupRecovery => 'Herstel';

  @override
  String get healthGroupBody => 'Lichaam';

  @override
  String get healthGroupHabits => 'Dagelijkse gewoonten';

  @override
  String get healthMetricSleep => 'Slaap';

  @override
  String get healthMetricRestingHeartRate => 'Rusthartslag';

  @override
  String get healthMetricOvernightHrv => 'Nachtelijke HRV';

  @override
  String get healthMetricSkinTemperature => 'Huidtemperatuur';

  @override
  String get healthMetricWeight => 'Gewicht';

  @override
  String get healthMetricSteps => 'Stappen';

  @override
  String get healthMetricWater => 'Water';

  @override
  String get healthMetricFasting => 'Vasten';

  @override
  String get healthMetricBowelMovements => 'Stoelgang';

  @override
  String get healthFromBaseline => 'Ten opzichte van je basiswaarde';

  @override
  String get healthNoDataToday => 'Geen gegevens vandaag';

  @override
  String get healthNoDataYet => 'Nog geen gegevens';

  @override
  String healthTarget(String value) {
    return 'Doel: $value';
  }

  @override
  String get healthNoTarget => 'Geen doel';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent van $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Vandaag';

  @override
  String get healthYesterday => 'Gisteren';

  @override
  String healthCountToday(String count) {
    return '$count vandaag';
  }

  @override
  String get healthLastFast => 'Laatste vasten';

  @override
  String get healthNotFasting => 'Niet aan het vasten';

  @override
  String get healthRangeWeek => '7 dagen';

  @override
  String get healthRangeMonth => '30 dagen';

  @override
  String get healthRangeQuarter => '90 dagen';

  @override
  String get healthRangeYear => 'Jaar';

  @override
  String get healthRangeAll => 'Alles';

  @override
  String healthAveragePerDay(String period) {
    return 'Gemiddeld per dag, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Gemiddelde, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Meest recent, $day';
  }

  @override
  String get healthBestDay => 'Beste dag';

  @override
  String get healthBestWeek => 'Beste week';

  @override
  String get healthBestMonth => 'Beste maand';

  @override
  String get healthLongestNight => 'Langste nacht';

  @override
  String get healthLowest => 'Laagste';

  @override
  String get healthHighest => 'Hoogste';

  @override
  String get healthDaysOnTarget => 'Dagen op doel';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count van $total';
  }

  @override
  String get healthWeightChange => 'Verandering';

  @override
  String get healthBodyFat => 'Lichaamsvet';

  @override
  String get healthDays => 'Dagen';

  @override
  String get healthNights => 'Nachten';

  @override
  String get healthEntries => 'Registraties';

  @override
  String get healthFasts => 'Vastenperiodes';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andere bronnen',
      one: '$count andere bron',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Ingevoerd in Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin via $app';
  }

  @override
  String get healthSourceUnnamed => 'Naamloze bron';

  @override
  String get healthWeeklyAverages =>
      'Elk punt is de gemiddelde dag van een week.';

  @override
  String get healthMonthlyAverages =>
      'Elk punt is de gemiddelde dag van een maand.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Je server toont gezondheidsgegevens van de afgelopen $count dagen.',
      one: 'Je server toont gezondheidsgegevens van de afgelopen $count dag.',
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
    return '$metric, $period. Gemiddelde $average, laagste $lowest, hoogste $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, recente trend';
  }

  @override
  String get healthNoRecords => 'Geen registraties in deze periode';

  @override
  String get healthGuestTitle => 'Je gezondheidsgegevens op één plek';

  @override
  String get healthGuestMessage =>
      'Meld je aan bij een Endurain-server om je slaap, gewicht, stappen en meer te zien.';

  @override
  String get healthServerTooOldTitle => 'Werk je server bij';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Je gezondheidsgegevens verschijnen hier zodra je server is bijgewerkt. Deze draait Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Nog geen gezondheidsgegevens';

  @override
  String get healthLoadFailedTitle =>
      'Je gezondheidsgegevens konden niet worden geladen';

  @override
  String get healthRefreshFailed =>
      'Vernieuwen is mislukt. Dit zijn eerdere waarden.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Geslapen van $start tot $end';
  }

  @override
  String get healthAsleep => 'Geslapen';

  @override
  String healthSleepScore(String score) {
    return 'Score: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Score: $score, berekend door Endurain';
  }

  @override
  String get healthStageAwake => 'Wakker';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Licht';

  @override
  String get healthStageDeep => 'Diep';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keer',
      one: '$count keer',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Slaapfasen, $start tot $end';
  }

  @override
  String get healthDuringTheNight => 'Tijdens de nacht';

  @override
  String get healthHeartRate => 'Hartslag';

  @override
  String get healthBloodOxygen => 'Bloedzuurstof';

  @override
  String get healthBreathing => 'Ademhaling';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low tot $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Laagste: $value';
  }

  @override
  String get healthHrvBalanced => 'Gebalanceerd';

  @override
  String get healthHrvUnbalanced => 'Ongebalanceerd';

  @override
  String get healthHrvLow => 'Laag';

  @override
  String get healthHrvPoor => 'Slecht';

  @override
  String get healthFastInProgress => 'Vasten bezig';

  @override
  String healthFastStarted(String time) {
    return 'Gestart: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Je bereikt je doel: $time';
  }

  @override
  String get healthFastTargetReached => 'Doel bereikt';

  @override
  String get healthFastTotal => 'Vastenperiodes';

  @override
  String get healthFastStreak => 'Huidige reeks';

  @override
  String get healthFastLongestStreak => 'Langste reeks';

  @override
  String get healthFastAverage => 'Gemiddelde duur';

  @override
  String get healthFastTime => 'Totale tijd';

  @override
  String get healthFastCompletion => 'Voltooid';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '$count dag',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Eén maaltijd per dag';

  @override
  String get healthFastCustom => 'Aangepast';

  @override
  String get healthFastStatusInProgress => 'Bezig';

  @override
  String get healthFastStatusCompleted => 'Voltooid';

  @override
  String get healthFastStatusBroken => 'Verbroken';

  @override
  String get healthFastStatusCancelled => 'Geannuleerd';

  @override
  String get healthFastsEmpty => 'Nog geen vastenperiodes';

  @override
  String healthBristolType(String type) {
    return 'Bristol-type $type';
  }

  @override
  String get healthStoolBrown => 'Bruin';

  @override
  String get healthStoolDarkBrown => 'Donkerbruin';

  @override
  String get healthStoolLightBrown => 'Lichtbruin';

  @override
  String get healthStoolYellow => 'Geel';

  @override
  String get healthStoolGreen => 'Groen';

  @override
  String get healthStoolBlack => 'Zwart';

  @override
  String get healthStoolRed => 'Rood';

  @override
  String get healthStoolWhite => 'Wit';

  @override
  String healthWaterOwnNow(String value) {
    return '$value tot nu toe';
  }

  @override
  String get healthAddComposition => 'Lichaamssamenstelling toevoegen';

  @override
  String get healthAddStages => 'Slaapfasen toevoegen';

  @override
  String get healthEnterTotal => 'Totaal invoeren';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Dit ligt in de toekomst.';

  @override
  String get healthWaterTotal => 'Totaal van de dag';

  @override
  String get healthFastLength => 'Duur';

  @override
  String get healthOrderUnsavedTitle => 'Nieuwe volgorde weggooien?';

  @override
  String get healthOrderUnsavedMessage => 'Je hebt die nog niet opgeslagen.';

  @override
  String get healthLogTitle => 'Wat wil je registreren?';

  @override
  String get healthLogEntry => 'Vermelding toevoegen';

  @override
  String healthLogMetric(String metric) {
    return 'Registreren: $metric';
  }

  @override
  String get healthEditEntry => 'Vermelding bewerken';

  @override
  String get healthDeleteEntry => 'Vermelding verwijderen';

  @override
  String get healthDeleteTitle => 'Deze vermelding verwijderen?';

  @override
  String get healthDeleteMessage =>
      'Deze wordt van je server verwijderd. Dit kan niet ongedaan worden gemaakt.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Deze wordt van je server verwijderd, maar niet uit $source. Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get healthDelete => 'Verwijderen';

  @override
  String get healthDay => 'Dag';

  @override
  String get healthWokeUpOn => 'Wakker geworden op';

  @override
  String get healthEmptyMessage =>
      'Voeg je eerste vermelding toe, of importeer wat al op je telefoon staat.';

  @override
  String healthSaveValue(String value) {
    return '$value opslaan';
  }

  @override
  String get healthFieldRequired => 'Voer een waarde in.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Voer een waarde in van $lowest tot en met $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Wordt opgeslagen als je eigen vermelding. Endurain gebruikt die dan in plaats van $source, tenzij je $source bovenaan zet in de volgorde van je bronnen.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value tot nu toe, van $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Lichaamswater';

  @override
  String get healthMuscleMass => 'Spiermassa';

  @override
  String get healthBoneMass => 'Botmassa';

  @override
  String get healthFellAsleep => 'In slaap gevallen';

  @override
  String get healthWokeUp => 'Wakker geworden';

  @override
  String get healthTimeAsleep => 'Slaaptijd';

  @override
  String get healthHours => 'Uren';

  @override
  String get healthMinutes => 'Minuten';

  @override
  String get healthSleepTooLong => 'Dit is langer dan de nacht.';

  @override
  String get healthStagesTooLong =>
      'Diepe, lichte en REM-slaap zijn samen meer dan de slaaptijd.';

  @override
  String get healthNotSet => 'Niet ingesteld';

  @override
  String get healthDateTime => 'Datum en tijd';

  @override
  String get healthStoolType => 'Bristol-stoelgangstype';

  @override
  String get healthBristol1 => '1. Losse harde keutels';

  @override
  String get healthBristol2 => '2. Worstvormig en klonterig';

  @override
  String get healthBristol3 => '3. Worstvormig met barstjes';

  @override
  String get healthBristol4 => '4. Gladde, zachte worst';

  @override
  String get healthBristol5 => '5. Zachte stukjes met duidelijke randen';

  @override
  String get healthBristol6 => '6. Papperig, met rafelige randen';

  @override
  String get healthBristol7 => '7. Vloeibaar';

  @override
  String get healthStoolColor => 'Kleur';

  @override
  String get healthNotes => 'Notities';

  @override
  String get healthStartFast => 'Vasten starten';

  @override
  String get healthEditFast => 'Vastenperiode bewerken';

  @override
  String get healthFastType => 'Type vasten';

  @override
  String get healthFastStart => 'Begin';

  @override
  String get healthFastEnd => 'Einde';

  @override
  String get healthFastResult => 'Resultaat';

  @override
  String get healthFastEndBeforeStart => 'Het einde moet na het begin liggen.';

  @override
  String get healthCompleteFast => 'Vasten voltooien';

  @override
  String get healthBreakFast => 'Eerder stoppen';

  @override
  String get healthBreakFastTitle => 'Deze vastenperiode eerder stoppen?';

  @override
  String get healthBreakFastMessage =>
      'Die eindigt nu en wordt opgeslagen als verbroken.';

  @override
  String get healthCancelFast => 'Vasten annuleren';

  @override
  String get healthCancelFastTitle => 'Deze vastenperiode annuleren?';

  @override
  String get healthCancelFastMessage =>
      'Die eindigt nu en wordt opgeslagen als geannuleerd.';

  @override
  String get healthKeepFasting => 'Blijven vasten';

  @override
  String get healthSetTarget => 'Doel instellen';

  @override
  String healthTargetTitle(String metric) {
    return 'Doel: $metric';
  }

  @override
  String get healthTargetPerDay => 'Per dag';

  @override
  String get healthTargetHint => 'Laat leeg voor geen doel.';

  @override
  String get healthUsed => 'Gebruikt';

  @override
  String get healthDaySourcesNote =>
      'Endurain gebruikt de eerste bron in jouw volgorde die een waarde heeft.';

  @override
  String get healthChangeOrder => 'Volgorde van bronnen wijzigen';

  @override
  String get healthSources => 'Bronnen';

  @override
  String get healthSourcesSubtitle =>
      'Waar je gegevens vandaan komen en wat eerst wordt gebruikt';

  @override
  String get healthSourcesOrderNote =>
      'Als een dag meerdere waarden heeft, wordt de eerste bron hier gebruikt die er een heeft. Dit geldt ook voor eerdere dagen.';

  @override
  String get healthSaveOrder => 'Volgorde opslaan';

  @override
  String get healthOrderSaved => 'Volgorde opgeslagen.';

  @override
  String get healthYourSources => 'Je bronnen';

  @override
  String healthSourceSince(String date) {
    return 'Sinds $date';
  }

  @override
  String get healthRenameSource => 'Naam van bron wijzigen';

  @override
  String get healthSourceName => 'Naam';

  @override
  String get healthSourceNameHint =>
      'Laat leeg om de naam van de app zelf te gebruiken.';

  @override
  String get sensorsTitle => 'Sensoren';

  @override
  String get sensorsSettingsSubtitle =>
      'Hartslagmeters en andere externe sensoren';

  @override
  String get sensorsHeartRateSection => 'Hartslag';

  @override
  String get sensorsHeartRateHelp =>
      'Koppel een bluetooth-hartslagmeter om je hartslag live te zien.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth staat uit. Schakel het in om een sensor te verbinden.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Geef toegang tot bluetooth om een sensor te verbinden.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Dit apparaat ondersteunt geen Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Naar sensoren zoeken';

  @override
  String get sensorsScanning => 'Zoeken…';

  @override
  String get sensorsStopScan => 'Stoppen';

  @override
  String get sensorsNoDevices => 'Nog geen hartslagsensoren gevonden.';

  @override
  String get sensorsAvailableSection => 'Beschikbare sensoren';

  @override
  String get sensorsSavedSection => 'Opgeslagen sensor';

  @override
  String get sensorsConnect => 'Verbinden';

  @override
  String get sensorsConnecting => 'Verbinden…';

  @override
  String get sensorsConnected => 'Verbonden';

  @override
  String get sensorsDisconnect => 'Verbinding verbreken';

  @override
  String get sensorsForget => 'Vergeten';

  @override
  String get sensorsConnectionFailed =>
      'Verbinden mislukt. Probeer het opnieuw.';

  @override
  String get sensorsPermissionRequired =>
      'Bluetooth-toestemming is vereist om sensoren te vinden.';

  @override
  String get sensorsUnknownDevice => 'Onbekende sensor';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Vermogen';

  @override
  String get sensorsPowerHelp =>
      'Koppel een bluetooth-vermogensmeter om je vermogen live te zien.';

  @override
  String get sensorsNoPowerDevices => 'Nog geen vermogensmeters gevonden.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Cadans';

  @override
  String get sensorsCadenceHelp =>
      'Koppel een bluetooth-cadanssensor om je cadans live te zien.';

  @override
  String get sensorsNoCadenceDevices => 'Nog geen cadanssensoren gevonden.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Externe crashrapportage';

  @override
  String get diagnosticsRemoteEnable => 'Crashrapporten verzenden';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Verstuur crash- en foutrapporten naar een diagnoseserver. Dit staat los van lokale diagnostiek; je kunt beide, één of geen van beide inschakelen.';

  @override
  String get diagnosticsRemoteActive => 'Crashrapporten worden verzonden';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Externe crashrapportage is niet beschikbaar in deze versie.';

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
    return '$hours u $minutes min';
  }

  @override
  String durationHours(String hours) {
    return '$hours u';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String get unitsTitle => 'Eenheden';

  @override
  String get unitsSubtitle =>
      'Eenheden voor afstand, snelheid, hoogte en gewicht';

  @override
  String get unitsSystemDefault => 'Regio van apparaat volgen';

  @override
  String get unitsMetric => 'Metrisch (km, kg)';

  @override
  String get unitsImperial => 'Imperiaal (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'De server probeerde door te verwijzen naar een onveilige verbinding. Het verzoek is geblokkeerd om je inloggegevens te beschermen.';

  @override
  String get errorTooManyRedirects =>
      'De server heeft te vaak doorverwezen. Controleer het serveradres.';

  @override
  String get audioAnnouncementsTitle => 'Audiomeldingen';

  @override
  String get audioAnnouncementsSubtitle =>
      'Gesproken updates over afstand, tijd, tempo of snelheid';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Voortgang van activiteit aankondigen';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Spreekt tijdens een opname je afstand, tijd, tempo of snelheid uit';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Ander geluid dempen tijdens het spreken';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Verlaagt tijdelijk het volume van ander geluid tijdens elke melding';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Aankondigen tijdens deze activiteiten';

  @override
  String get audioAnnouncementsByDistance => 'Afstand';

  @override
  String get audioAnnouncementsByTime => 'Tijd';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Elke $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Elke $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Interval verkleinen';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Interval vergroten';

  @override
  String get audioAnnouncementsPreview => 'Voorbeeld afspelen';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Een voorbeeld van de melding is niet beschikbaar op dit apparaat';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Wijzigingen gelden vanaf je volgende opname.';

  @override
  String get recordingViewStats => 'Statistieken';

  @override
  String get activitySplitCurrent => 'Huidige split';

  @override
  String get activitySplitLast => 'Laatste split';

  @override
  String get activityLap => 'Ronde';

  @override
  String activityLapNumber(int number) {
    return 'Ronde $number';
  }

  @override
  String get activityLapLast => 'Laatste ronde';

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
  String get activityLapsHeading => 'Rondes';

  @override
  String get recordingScreenSettingsTitle => 'Opnamescherm';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Wat een opname toont bij het starten';

  @override
  String get recordingScreenSettingsDescription =>
      'Kies de weergave waarmee een nieuwe opname begint. Je kunt op elk moment wisselen tussen statistieken en kaart; wisselen verandert deze instelling niet.';

  @override
  String get splitSettingsTitle => 'Splits';

  @override
  String get splitSettingsSubtitle => 'Lengte van een split per activiteit';

  @override
  String get splitSettingsDescription =>
      'Splits worden getoond tijdens de opname en meldingen worden uitgesproken aan het einde van elke split.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Favoriete activiteiten';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'De activiteiten die als eerste worden getoond';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Deze vier activiteiten worden als eerste getoond wanneer je een activiteit kiest, in de app en op je horloge. De andere staan onder Meer activiteiten.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favoriet $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Meldingen worden uitgesproken aan het einde van elke split. Stel de lengte in bij Splits.';

  @override
  String get recordingViewMap => 'Kaart';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Afstand $distance. Tijd $duration. Ronde: $lapMetric. Totaal: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Geen tempo';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value per kilometer';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value per mijl';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Ronde $lap. Tijd $duration. Afstand $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Meld je opnieuw aan om je gezondheidsgegevens te importeren.';

  @override
  String get errorHealthDataImportFailed =>
      'Je gezondheidsgegevens konden niet worden geïmporteerd. Probeer het opnieuw.';

  @override
  String get errorHealthDataRefused =>
      'De server heeft deze waarde niet geaccepteerd.';

  @override
  String get errorHealthDataSourceLimit =>
      'Je account heeft al gezondheidsgegevens van het maximale aantal apps dat de server accepteert. Gegevens van een nieuwe app kunnen niet worden geïmporteerd.';

  @override
  String get healthDataTitle => 'Dagelijkse gezondheidsgegevens';

  @override
  String get healthDataSettingsSubtitle =>
      'Stappen, slaap, gewicht en water importeren';

  @override
  String healthDataSetupIntro(String store) {
    return 'Kies wat Endurain uit $store mag lezen en naar je server mag sturen. Er wordt niets verzonden totdat je een import start of automatisch importeren inschakelt.';
  }

  @override
  String get healthDataTotalPerDay => 'Totaal per dag';

  @override
  String get healthDataSleepAndRecovery => 'Slaap en herstel';

  @override
  String get healthDataSleepDescription =>
      'Fasen, hartslag, rusthartslag, HRV, bloedzuurstof, ademhaling en huidtemperatuur van de nacht';

  @override
  String get healthDataWeightDescription => 'Met lichaamsvet, indien gemeten';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Met lichaamsvet en lichaamswater, indien gemeten';

  @override
  String get healthDataHowFarBack => 'Hoe ver terug';

  @override
  String get healthDataRange90Days => 'Laatste 90 dagen';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Verzonden naar $server. Endurain wijzigt hier nooit je gegevens in $store.';
  }

  @override
  String get healthDataContinue => 'Doorgaan';

  @override
  String get healthDataAutoSubtitle =>
      'Bij het openen van de app en, indien toegestaan, op de achtergrond';

  @override
  String get healthDataWhatToImport => 'Wat je importeert';

  @override
  String get healthDataNothingSelected => 'Niets geselecteerd';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dagen met stappen',
      one: 'Dag met stappen',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nachten slaap',
      one: 'Nacht slaap',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gewichtsmetingen',
      one: 'Gewichtsmeting',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dagen met water',
      one: 'Dag met water',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Nog niet geïmporteerd';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted stappen',
      one: '$formatted stap',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration slaap';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume water';
  }

  @override
  String get healthDataImport => 'Importeren';

  @override
  String healthDataImportFrom(String store) {
    return 'Importeren uit $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen importeren',
      one: '$count dag importeren',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importeren: $done van $total dagen';
  }

  @override
  String get healthDataStop => 'Stoppen';

  @override
  String get healthDataStopping => 'Bezig met stoppen…';

  @override
  String get healthDataUpToDate => 'Bijgewerkt';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Laatste import: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'De laatste import is niet voltooid';

  @override
  String get healthDataNoneFound =>
      'Geen gezondheidsgegevens gevonden in deze dagen.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'De toegang van Endurain staat mogelijk uit. iOS laat apps niet weten wanneer dat zo is.';

  @override
  String get healthDataHowToChangeIos =>
      'Open de Gezondheid-app, tik op je profielfoto, dan op Apps en services, en selecteer Endurain. Zet de gegevens aan die je wilt importeren.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Niet toegestaan in Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect deelt oudere dagen alleen als je \'Toegang tot eerdere gegevens\' toestaat.';

  @override
  String get healthDataHistoryLimitIos =>
      'Oudere dagen worden niet getoond omdat Endurain alleen je recente Gezondheid-geschiedenis mag lezen. Om ze te importeren, open je de Gezondheid-app, tik je op je profielfoto, dan op Apps en services, selecteer je Endurain en laat je het je hele geschiedenis lezen.';

  @override
  String healthDataServerLimit(String date) {
    return 'Je server accepteert gezondheidsgegevens vanaf $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dagen sinds $date. Importeren omvat de hele periode.';
  }

  @override
  String get healthDataImportedEmpty => 'Nog niets geïmporteerd.';

  @override
  String get healthDataInstallDescription =>
      'Voor het importeren van gezondheidsgegevens is Health Connect nodig. Installeer het of werk het bij om door te gaan.';

  @override
  String get healthDataSignInTitle => 'Meld je opnieuw aan om te importeren';

  @override
  String get healthDataSignInMessage =>
      'Je server moet weten welke app deze gegevens verzendt. Je hebt je aangemeld voordat Endurain dit doorgaf.';

  @override
  String get healthDataSignInKeepsData =>
      'Je opnames en instellingen blijven op deze telefoon.';

  @override
  String get healthDataSignInButton => 'Opnieuw aanmelden';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from tot $to';
  }

  @override
  String get healthDataSkinTemperatureChange =>
      'Verandering van huidtemperatuur';
}
