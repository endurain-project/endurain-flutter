// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get error => 'Virhe';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Peruuta';

  @override
  String get save => 'Tallenna';

  @override
  String get back => 'Takaisin';

  @override
  String get requiredField => 'Tämä kenttä on pakollinen';

  @override
  String get invalidUrl => 'Anna kelvollinen URL-osoite';

  @override
  String get errorActivityUploadFailed =>
      'Aktiviteetin lähettäminen epäonnistui';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Aktiviteetin lähettäminen epäonnistui: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Tiedostomuotoa ei tueta';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Tiedosto on vioittunut tai sitä ei voitu lukea';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Tiedostosta ei löytynyt aktiviteetteja';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Aktiviteetin tuonnissa tapahtui virhe. Yritä uudelleen.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Aktiviteettien tarjoaja ei ole tällä hetkellä saatavilla. Yritä myöhemmin uudelleen.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Aktiviteettien lähettämistä ei ole vielä määritetty';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Aktiviteetin väliaikaista tiedostoa ei voitu poistaa';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Aktiviteetin lähetystiedostoa ei voitu valmistella';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Tätä paikallista aktiviteettia ei löytynyt';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Paikallista aktiviteettia ei voitu poistaa';

  @override
  String get errorLocalDataDeleteFailed =>
      'Uloskirjautuminen onnistui, mutta osaa paikallisista tiedoista ei voitu poistaa';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Lopeta tai hylkää nykyinen tallennus ennen paikallisten tietojen poistamista';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Nämä tiedot tallensi Endurainin uudempi versio. Päivitä sovellus avataksesi ne.';

  @override
  String get errorAccountDeletionAlreadyPending => 'Tätä tiliä poistetaan jo';

  @override
  String get errorAccountDeletionFailed =>
      'Tiliä ei voitu poistaa. Yritä uudelleen';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Olet tämän palvelimen ainoa ylläpitäjä. Tee toisesta käyttäjästä ylläpitäjä ennen tilisi poistamista';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Tilisi tietoja ei voitu ladata. Yritä uudelleen';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Salasana tai koodi on virheellinen';

  @override
  String get errorActivityLocalGpxMissing =>
      'Paikallinen aktiviteettitiedosto ei ole käytettävissä';

  @override
  String get errorActivityLocalLoadFailed =>
      'Paikallisia aktiviteetteja ei voitu ladata';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Tätä aktiviteettia ei voitu tallentaa';

  @override
  String get errorActivityLocalSaveFailed =>
      'Aktiviteettia ei voitu tallentaa paikallisesti';

  @override
  String get errorFetchProvidersFailed =>
      'Kirjautumispalveluntarjoajia ei voitu ladata';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Kirjautumispalveluntarjoajia ei voitu ladata: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Palvelinasetuksia ei voitu ladata';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Palvelinasetuksia ei voitu ladata: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Harjoitusta ei voitu muuntaa aktiviteettitiedostoksi';

  @override
  String get errorHealthImportFailed => 'Harjoitusta ei voitu tuoda';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Harjoitusta ei voitu tuoda: $details';
  }

  @override
  String get errorHealthPermissionDenied => 'Terveystietoihin pääsy evättiin';

  @override
  String get errorHealthUnavailable =>
      'Terveystiedot eivät ole saatavilla tällä laitteella';

  @override
  String get errorHealthReadFailed => 'Terveystietoja ei voitu lukea';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Terveystietojasi ei voitu ladata. Yritä uudelleen.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Muutosta ei voitu tallentaa. Yritä uudelleen.';

  @override
  String get errorHealthEntryChanged =>
      'Tätä muutettiin sillä välin muualla. Tarkista se ja tallenna uudelleen.';

  @override
  String get errorHealthEntryExists =>
      'Sinulla on jo oma merkintä tälle päivälle. Muuta sitä tallentamalla uudelleen.';

  @override
  String get errorHealthEntryInvalid =>
      'Palvelin ei hyväksynyt näitä arvoja. Tarkista ne ja yritä uudelleen.';

  @override
  String get errorHealthFastOverlaps =>
      'Tämä paasto menee päällekkäin toisen kanssa, tai toinen paasto on vielä käynnissä.';

  @override
  String get errorHealthSaveFailed =>
      'Treeniä ei voitu tallentaa terveystietoihin';

  @override
  String get errorLoginError => 'Kirjautuminen ei onnistunut';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Kirjautuminen ei onnistunut: $details';
  }

  @override
  String get errorLoginFailed => 'Kirjautuminen epäonnistui';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Kirjautuminen epäonnistui: $details';
  }

  @override
  String get errorMfaVerificationError => 'MFA-koodia ei voitu vahvistaa';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'MFA-koodia ei voitu vahvistaa: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA-vahvistus epäonnistui';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA-vahvistus epäonnistui: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Palvelimelta ei saatu istuntotunnusta';

  @override
  String get errorMfaSessionMissing =>
      'Kirjautumisistuntosi katosi. Kirjaudu sisään uudelleen.';

  @override
  String get errorSsoCallbackFailed =>
      'Kertakirjautumista (SSO) ei voitu suorittaa loppuun. Yritä uudelleen.';

  @override
  String get errorNotAuthenticated => 'Et ole kirjautunut sisään';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Kirjautumisen vahvistajaa ei löytynyt. Aloita kirjautuminen uudelleen.';

  @override
  String get errorServerUrlNotConfigured =>
      'Palvelimen URL-osoitetta ei ole määritetty';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Tämä palvelin edellyttää suojattua (HTTPS-)yhteyttä';

  @override
  String get errorSessionExpired =>
      'Istuntosi on vanhentunut. Kirjaudu sisään uudelleen.';

  @override
  String get errorSsoTokenExchangeError =>
      'SSO-kirjautumista ei voitu suorittaa loppuun';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'SSO-kirjautumista ei voitu suorittaa loppuun: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Tunnusten vaihto epäonnistui';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Tunnusten vaihto epäonnistui: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Pyyntö aikakatkaistiin. Tarkista yhteytesi ja yritä uudelleen.';

  @override
  String get errorNetworkUnavailable =>
      'Palvelimeen ei saatu yhteyttä. Tarkista yhteytesi ja palvelimen osoite';

  @override
  String get errorSecureConnectionFailed =>
      'Suojattua yhteyttä palvelimeen ei voitu muodostaa. Tarkista, että sen varmenne on voimassa ja tämän laitteen luottama ja että laitteen päivämäärä ja kellonaika ovat oikein.';

  @override
  String get errorServerUpgradeInProgress =>
      'Palvelinta päivitetään. Yritä myöhemmin uudelleen.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Tämä palvelin käyttää Endurainin vanhempaa versiota. Sovellus vaatii Endurainin version $minimumVersion tai uudemman.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Suojatusta tallennustilasta ei voi poistaa. Laitteen tallennustila ei ehkä ole käytettävissä.';

  @override
  String get errorSecureStorageReadFailed =>
      'Suojatusta tallennustilasta ei voi lukea. Laitteen tallennustila ei ehkä ole käytettävissä.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Suojattuun tallennustilaan ei voi kirjoittaa. Laitteen tallennustila ei ehkä ole käytettävissä.';

  @override
  String get errorSettingSaveFailed => 'Tätä asetusta ei voitu tallentaa';

  @override
  String get errorUnexpectedResponseFormat =>
      'Palvelin palautti odottamattoman vastauksen';

  @override
  String get errorUnsupportedHttpMethod => 'HTTP-menetelmää ei tueta';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'HTTP-menetelmää ei tueta: $details';
  }

  @override
  String get errorSignUpFailed => 'Tiliä ei voitu luoda';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Tiliä ei voitu luoda: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Vahvistusviestiä ei voitu lähettää uudelleen. Yritä myöhemmin uudelleen.';

  @override
  String get errorSignUpUsernameTaken => 'Käyttäjätunnus on jo varattu';

  @override
  String get errorSignUpDisabled => 'Tämä palvelin ei ota vastaan uusia tilejä';

  @override
  String get errorSignUpStepUnsupported =>
      'Palvelin vastasi rekisteröitymiseen vaiheella, jota tämä sovellusversio ei tue. Päivitä sovellus ja yritä uudelleen.';

  @override
  String get errorLoginInvalidCredentials =>
      'Väärä käyttäjätunnus tai salasana. Jos rekisteröidyit äskettäin, tilisi saattaa vielä odottaa sähköpostin vahvistusta tai ylläpitäjän hyväksyntää.';

  @override
  String get loginTitle => 'Kirjaudu sisään';

  @override
  String get login => 'Kirjaudu sisään';

  @override
  String get logout => 'Kirjaudu ulos';

  @override
  String get logoutConfirmTitle => 'Kirjaudu ulos';

  @override
  String get logoutConfirmMessage => 'Haluatko varmasti kirjautua ulos?';

  @override
  String get legacyDataTitle =>
      'Aktiviteetit ajalta ennen palvelimen päivitystä';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Tällä laitteella on aktiviteetteja, jotka on tallennettu tämän palvelimen tilille ennen palvelimen päivitystä. Ovatko ne sinun, $username? Jos ovat, vielä odottavat ladataan tilillesi.';
  }

  @override
  String get legacyDataMessage =>
      'Tällä laitteella on aktiviteetteja, jotka on tallennettu tämän palvelimen tilille ennen palvelimen päivitystä. Kuuluvatko ne tilille, jolla juuri kirjauduit sisään? Jos kuuluvat, vielä odottavat ladataan sille.';

  @override
  String get legacyDataConfirm => 'Ne ovat minun';

  @override
  String get legacyDataDecline => 'Eivät ole minun';

  @override
  String get errorActivityUploadLimit =>
      'Palvelimella on liian monta lähetystäsi käynnissä. Sovellus yrittää myöhemmin uudelleen.';

  @override
  String get errorPasswordChangeFailed => 'Salasanaa ei voitu vaihtaa';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Salasanaa ei voitu vaihtaa: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Palvelin pyysi kirjautumisvaihetta, jota tämä sovellusversio ei tue. Päivitä sovellus ja yritä uudelleen.';

  @override
  String get errorSsoEmailMissing =>
      'Identiteetintarjoajasi ei jakanut sähköpostiosoitetta, jota tarvitaan tilin luomiseen.';

  @override
  String get errorSsoEmailUnverified =>
      'Identiteetintarjoajasi ei ole vahvistanut sähköpostiosoitettasi. Vahvista se siellä ja yritä uudelleen.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Mikään tili ei vastaa tätä kirjautumista, eikä tämä palvelin luo tilejä automaattisesti. Kysy ylläpitäjältä.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Tämä sähköpostiosoite on jo käytössä toisella tilillä, mutta tämä tarjoaja ei voi kirjautua siihen. Kirjaudu muulla tavalla tai kysy ylläpitäjältä.';

  @override
  String get errorSsoApprovalPending =>
      'Tilisi odottaa ylläpitäjän hyväksyntää.';

  @override
  String get errorSsoAccountDisabled =>
      'Tämä tili on poistettu käytöstä. Ota yhteyttä ylläpitäjään.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Tämä palvelin ei salli kertakirjautumista tästä sovelluksesta. Pyydä ylläpitäjää lisäämään com.endurain.endurain:/auth/sso/callback asetukseen ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Ylläpitäjäsi vaatii kaksivaiheisen vahvistuksen. Ota se käyttöön Endurainin verkkosovelluksessa ja yritä uudelleen.';

  @override
  String get errorActivityFileTooLarge =>
      'Aktiviteettitiedosto on liian suuri tälle palvelimelle';

  @override
  String get errorActivityUnsupportedFileType =>
      'Tämä palvelin ei hyväksy tämäntyyppistä aktiviteettitiedostoa';

  @override
  String get errorTooManyRequests =>
      'Liian monta yritystä. Odota hetki ja yritä uudelleen.';

  @override
  String get passwordChangeTitle => 'Valitse uusi salasana';

  @override
  String get passwordChangeMessage =>
      'Ylläpitäjä asetti salasanasi. Valitse uusi viimeistelläksesi kirjautumisen.';

  @override
  String get newPassword => 'Uusi salasana';

  @override
  String get confirmNewPassword => 'Vahvista uusi salasana';

  @override
  String get passwordsDoNotMatch => 'Salasanat eivät täsmää';

  @override
  String get changePassword => 'Vaihda salasana';

  @override
  String get logoutServerFailedWarning =>
      'Palvelimelta ei voitu kirjautua ulos, mutta uloskirjautuminen tehtiin paikallisesti';

  @override
  String get logoutAndDeleteLocalData =>
      'Kirjaudu ulos ja poista paikalliset tiedot';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Tälle laitteelle tallennetut aktiviteetit, reitit, terveystietojen tuonnit ja kellon istunnot poistetaan, myös aktiviteetit, joita ei ole vielä lähetetty. Tätä ei voi kumota.';

  @override
  String get deleteAccount => 'Poista tili';

  @override
  String get deleteAccountWarning =>
      'Tämä poistaa pysyvästi Endurain-tilisi ja kaiken, mitä palvelin siitä säilyttää: aktiviteetit, terveystiedot, varusteet ja asetukset. Myös tälle laitteelle tallennetut aktiviteetit ja terveystietojen tuonnit poistetaan.';

  @override
  String get deleteAccountInWebApp =>
      'Tilisi kirjautuu identiteettipalvelun kautta, joten poisto vahvistetaan uudella kirjautumisella Endurainin verkkosovelluksessa. Avaa verkkosovellus ja poista tili sen suojausasetuksista. Poista sen jälkeen tämän laitteen tallentamat tiedot valitsemalla täällä ”Kirjaudu ulos ja poista paikalliset tiedot”.';

  @override
  String get deleteAccountOpenWebApp => 'Avaa verkkosovellus';

  @override
  String get deleteAccountConfirmTitle => 'Poistetaanko tilisi?';

  @override
  String get deleteAccountConfirmMessage =>
      'Tilisi ja kaikki sen tiedot poistetaan pysyvästi. Tätä ei voi peruuttaa.';

  @override
  String get deleteAccountDone => 'Tilisi poistettiin.';

  @override
  String get ssoBrowserLaunchFailed =>
      'SSO-kirjautumista ei voitu avata järjestelmän selaimessa';

  @override
  String ssoSignInWith(String provider) {
    return 'Kirjaudu sisään palvelulla $provider';
  }

  @override
  String get ssoOrDivider => 'TAI';

  @override
  String get next => 'Seuraava';

  @override
  String get username => 'Käyttäjätunnus';

  @override
  String get usernameHint => 'Anna käyttäjätunnuksesi';

  @override
  String get password => 'Salasana';

  @override
  String get passwordHint => 'Anna salasanasi';

  @override
  String get showPassword => 'Näytä salasana';

  @override
  String get mfaTitle => 'Kaksivaiheinen todennus';

  @override
  String get mfaCode => 'MFA-koodi';

  @override
  String get mfaCodeHint => 'Anna 6-numeroinen koodi';

  @override
  String get mfaCodeRequired => 'Anna MFA-koodi';

  @override
  String get mfaBackupCode => 'Varakoodi';

  @override
  String get mfaBackupCodeHint => 'Anna yksi 8-merkkisistä varakoodeistasi';

  @override
  String get mfaUseBackupCode => 'Käytä varakoodia';

  @override
  String get mfaUseAuthenticatorCode => 'Käytä todennussovelluksen koodia';

  @override
  String get verify => 'Vahvista';

  @override
  String get signUpLink => 'Eikö sinulla ole tiliä? Rekisteröidy';

  @override
  String get signUpCreateAccount => 'Luo tili';

  @override
  String get signUpName => 'Nimi';

  @override
  String get signUpEmail => 'Sähköposti';

  @override
  String get signUpConfirmPassword => 'Vahvista salasana';

  @override
  String get signUpPasswordFromEmail =>
      'Valitset salasanasi linkistä, jonka lähetämme sinulle sähköpostitse.';

  @override
  String get signUpInvalidUsername =>
      'Käytä vain kirjaimia a–z ilman ääkkösiä tai aksentteja, numeroita, pisteitä, yhdysmerkkejä ja alaviivoja';

  @override
  String get signUpInvalidEmail => 'Anna kelvollinen sähköpostiosoite';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Käytä vähintään $min merkkiä';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Tarkista sähköpostisi. Avaa linkki, jonka lähetimme osoitteeseen $email, vahvistaaksesi osoitteen ja valitaksesi salasanan.';
  }

  @override
  String get signUpAwaitApproval =>
      'Tilisi on luotu. Ylläpitäjän on hyväksyttävä se, ennen kuin voit kirjautua sisään.';

  @override
  String get signUpReady => 'Tilisi on luotu. Voit nyt kirjautua sisään.';

  @override
  String get signUpBackToLogin => 'Takaisin kirjautumiseen';

  @override
  String get signUpResendVerification => 'Lähetä vahvistusviesti uudelleen';

  @override
  String get signUpResendSent =>
      'Jos tämä osoite odottaa vahvistusta, uusi viesti on tulossa.';

  @override
  String get activityDiscard => 'Hylkää';

  @override
  String get activityDiscardConfirmMessage =>
      'Tämä poistaa tämän aktiviteetin tallennetut pisteet.';

  @override
  String get activityDiscardConfirmTitle => 'Hylätäänkö aktiviteetti?';

  @override
  String get activityLocationPermissionDenied =>
      'Aktiviteetin tallentaminen edellyttää sijaintilupaa.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Sijaintilupa on estetty. Avaa asetukset salliaksesi sijainnin käytön.';

  @override
  String get activityLocationPrecisionRequired =>
      'Tallentaminen edellyttää tarkkaa sijaintia. Avaa asetukset salliaksesi tarkan sijainnin.';

  @override
  String get activityLocationServiceDisabled =>
      'Sijaintipalvelut on poistettu käytöstä.';

  @override
  String get activityLocationStreamFailed =>
      'Sijaintipäivitykset pysähtyivät odottamatta.';

  @override
  String get activityGpxGenerationFailed =>
      'Aktiviteetin GPX-tiedostoa ei voitu luoda.';

  @override
  String get activityLocalSaveFailed =>
      'Tätä aktiviteettia ei voitu tallentaa tälle laitteelle.';

  @override
  String get activityOpenSettings => 'Avaa asetukset';

  @override
  String get activityPause => 'Keskeytä';

  @override
  String get activityRecordingEmpty => 'Yhtään GPS-pistettä ei tallennettu.';

  @override
  String get activityRecordingFailed => 'Tallennus epäonnistui.';

  @override
  String get activityResume => 'Jatka';

  @override
  String get activityRetryUpload => 'Yritä lähettää uudelleen';

  @override
  String get activityDone => 'Valmis';

  @override
  String get activityViewHistory => 'Näytä historia';

  @override
  String get activityDeleteLocal => 'Poista paikallinen kopio';

  @override
  String get activityExportFile => 'Jaa aktiviteettitiedosto';

  @override
  String get activityExportFileSubject => 'Endurain-aktiviteetti';

  @override
  String get activityDeleteLocalConfirmTitle =>
      'Poistetaanko paikallinen aktiviteetti?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Tämä poistaa paikallisen aktiviteettitietueen ja aktiviteettitiedoston tältä laitteelta.';

  @override
  String get activityStart => 'Aloita';

  @override
  String get activityTrackingNotificationTitle => 'Tallennetaan aktiviteettia';

  @override
  String get activityTrackingNotificationText =>
      'Endurain seuraa sijaintiasi tämän aktiviteetin tallentamiseksi.';

  @override
  String get activityStatDistance => 'Matka';

  @override
  String get activityStatDuration => 'Aika';

  @override
  String get activityStatElapsedTime => 'Kulunut aika';

  @override
  String get activityStatSpeed => 'Nopeus';

  @override
  String get activityStatPace => 'Vauhti';

  @override
  String get activityStatMaxSpeed => 'Huippunopeus';

  @override
  String get activityStatElevationGain => 'Nousu';

  @override
  String get activityStatHeartRate => 'Syke';

  @override
  String get activityStatAvgHeartRate => 'Keskisyke';

  @override
  String get activityStatPower => 'Teho';

  @override
  String get activityStatAvgPower => 'Keskiteho';

  @override
  String get activityStatCadence => 'Kadenssi';

  @override
  String get activityStatAvgCadence => 'Keskikadenssi';

  @override
  String get activityStop => 'Lopeta';

  @override
  String get activityStopAndSave => 'Lopeta ja tallenna';

  @override
  String get activityStopConfirmMessage =>
      'Valitse, säilytetäänkö tämä tallenne vai hylätäänkö se.';

  @override
  String get activityStopConfirmTitle => 'Lopetetaanko aktiviteetti?';

  @override
  String get activityStopping => 'Lopetetaan';

  @override
  String get activityTypeHike => 'Vaellus';

  @override
  String get activityTypeLabel => 'Aktiviteetin tyyppi';

  @override
  String get activityTypeOther => 'Muu';

  @override
  String get activityTypeRide => 'Pyöräily';

  @override
  String get activityTypeRun => 'Juoksu';

  @override
  String get activityTypeWalk => 'Kävely';

  @override
  String get activityTypeTrailRun => 'Polkujuoksu';

  @override
  String get activityTypeTrackRun => 'Ratajuoksu';

  @override
  String get activityTypeGravelRide => 'Gravel-pyöräily';

  @override
  String get activityTypeMtbRide => 'Maastopyöräily';

  @override
  String get activityTypeCommutingRide => 'Työmatkapyöräily';

  @override
  String get activityTypeEbikeRide => 'Sähköpyöräily';

  @override
  String get activityTypeEbikeMountainRide => 'Sähkömaastopyöräily';

  @override
  String get activityTypeSnowShoeing => 'Lumikenkäily';

  @override
  String get activityTypeSailing => 'Purjehdus';

  @override
  String get activityTypeRowing => 'Soutu';

  @override
  String get activityTypeKayaking => 'Melonta';

  @override
  String get activityTypeStandUpPaddling => 'SUP-lautailu';

  @override
  String get activityTypeSurf => 'Surffaus';

  @override
  String get activityTypeWindsurf => 'Purjelautailu';

  @override
  String get activityTypeOpenWaterSwimming => 'Avovesiuinti';

  @override
  String get activityTypeAlpineSki => 'Alamäkihiihto';

  @override
  String get activityTypeNordicSki => 'Hiihto';

  @override
  String get activityTypeSnowboard => 'Lumilautailu';

  @override
  String get activityTypeIceSkate => 'Luistelu';

  @override
  String get activityTypeInlineSkating => 'Rullaluistelu';

  @override
  String get activityTypeGroupRunning => 'Juoksu';

  @override
  String get activityTypeGroupCycling => 'Pyöräily';

  @override
  String get activityTypeGroupWalking => 'Kävely ja vaellus';

  @override
  String get activityTypeGroupWater => 'Vesiurheilu';

  @override
  String get activityTypeGroupWinter => 'Talviurheilu';

  @override
  String get activityTypeMore => 'Lisää aktiviteetteja';

  @override
  String get activityUploadFailed => 'Lähetys epäonnistui';

  @override
  String get activityUploadCleanupFailed =>
      'Lähetetty, mutta siivous epäonnistui';

  @override
  String get activityUploadReady => 'Valmis lähetettäväksi';

  @override
  String get activityUploadAwaitingSignIn =>
      'Tallennettu tälle laitteelle. Se lähetetään, kun kirjaudut sisään.';

  @override
  String get activityUploaded => 'Lähetetty';

  @override
  String get activityUploading => 'Lähetetään';

  @override
  String get activityUploadStatusPending => 'Odottaa';

  @override
  String get activityUploadStatusUploaded => 'Lähetetty';

  @override
  String get activityUploadStatusFailed => 'Epäonnistui';

  @override
  String get activityHistoryTitle => 'Aktiviteettihistoria';

  @override
  String get activityHistorySettingsSubtitle =>
      'Tälle laitteelle tallennetut valmiit aktiviteetit';

  @override
  String get activityRetainUploadedFiles =>
      'Säilytä lähetetyt aktiviteettitiedostot';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Tallentaa valmiit aktiviteettitiedostot sovelluksen yksityiseen tallennustilaan lähetyksen jälkeen.';

  @override
  String get activityAutoPauseTitle => 'Automaattinen tauko';

  @override
  String get activityAutoPauseSubtitle =>
      'Keskeyttää automaattisesti, kun lopetat liikkumisen';

  @override
  String get activityAutoPauseToggleLabel => 'Keskeytä automaattisesti';

  @override
  String get activityAutoPauseToggleDescription =>
      'Tallennus keskeytyy automaattisesti, kun lopetat liikkumisen, ja jatkuu, kun aloitat liikkumisen uudelleen.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Valitse, kuinka kauan ilman liikettä odotetaan ennen keskeytystä.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Myös Wear OS -sovellus käyttää tätä asetusta. Se keskeyttää heti, kun pysähdyt, ilman viivettä. Automaattinen tauko toimii vain aktiviteeteissa, joita kello tukee. Kellossa jo käynnissä oleva treeni säilyttää asetuksen, jolla se alkoi.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Myös Apple Watch -sovellus käyttää näitä asetuksia. Kellossa jo käynnissä oleva treeni säilyttää asetuksen, jolla se alkoi.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds sekuntia';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Syke Apple Healthista';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Tallentaa sykkeen esimerkiksi AirPods Pro 3 -kuulokkeista. Tallennuksen aloittaminen päättää silloin toisessa sovelluksessa käynnissä olevan treenin. Ei käytössä, kun Bluetooth-sykeanturi on yhdistetty.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Käytetäänkö Apple Healthin sykettä?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Näin tallennetaan syke esimerkiksi AirPods Pro 3 -kuulokkeista. iOS sallii sen vain, kun Endurainissa on treeni käynnissä, ja se päättää toisessa sovelluksessa käynnissä olevan treenin. Voit muuttaa tätä myöhemmin kohdassa Asetukset > Anturit.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Käytä sykettä';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Älä käytä';

  @override
  String get activityAutoPausedIndicator => 'Automaattisesti keskeytetty';

  @override
  String get activityPausedIndicator => 'Keskeytetty';

  @override
  String get activityLiveActivityStale =>
      'Avaa Endurain jatkaaksesi tallennusta';

  @override
  String get startCountdownSettingsTitle => 'Aloituslaskenta';

  @override
  String get startCountdownSettingsSubtitle =>
      'Laske alaspäin ennen tallennuksen alkua';

  @override
  String get startCountdownToggleLabel => 'Laske alaspäin ennen aloitusta';

  @override
  String get startCountdownToggleDescription =>
      'Antaa aikaa laittaa puhelin pois ennen kuin tallennus alkaa.';

  @override
  String get startCountdownDurationHelperText =>
      'Valitse, kuinka kauan laskenta kestää.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds sekuntia';
  }

  @override
  String get startCountdownVoiceLabel => 'Lue laskenta ääneen';

  @override
  String get startCountdownVoiceDescription =>
      'Lukee viimeiset sekunnit ääneen ja kertoo, kun tallennus on alkanut.';

  @override
  String get activityStartCountdownTitle => 'Aikaa tallennuksen alkuun';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Sekunteja jäljellä: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Aloita nyt';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Tallennus aloitettu';

  @override
  String get audioAnnouncementsAutoPaused => 'Tallennus keskeytetty';

  @override
  String get audioAnnouncementsAutoResumed => 'Tallennusta jatkettu';

  @override
  String get activityHistoryEmpty =>
      'Tälle laitteelle ei ole tallennettu valmiita aktiviteetteja.';

  @override
  String get activityHistoryLoadFailed =>
      'Paikallisia aktiviteetteja ei voitu ladata.';

  @override
  String get activityHistoryRefresh => 'Päivitä';

  @override
  String get activityHistoryLocalActivities => 'Paikalliset aktiviteetit';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Kesto: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Matka: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Lähetys: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Lataa lisää';

  @override
  String get activityHistoryDetailsTitle => 'Aktiviteetin tiedot';

  @override
  String get activityHistoryDetailsMissing =>
      'Tämä paikallinen aktiviteetti ei ole enää käytettävissä.';

  @override
  String get activityHistorySummary => 'Yhteenveto';

  @override
  String get activityHistoryActions => 'Toiminnot';

  @override
  String get activityHistoryType => 'Tyyppi';

  @override
  String get activityHistoryStartedAt => 'Aloitettu';

  @override
  String get activityHistoryEndedAt => 'Päättynyt';

  @override
  String get activityHistoryDurationLabel => 'Kesto';

  @override
  String get activityHistoryDistanceLabel => 'Matka';

  @override
  String get activityHistoryAverageSpeed => 'Keskinopeus';

  @override
  String get activityHistoryPointCount => 'GPS-pisteet';

  @override
  String get activityHistoryUploadStatusLabel => 'Lähetys';

  @override
  String get activityHistoryFileStatus => 'Aktiviteettitiedosto';

  @override
  String get activityRouteMapSemanticsLabel => 'Kartta aktiviteetin reitistä';

  @override
  String get activityHistoryFileAvailable => 'Tallennettu tälle laitteelle';

  @override
  String get activityHistoryFileMissing => 'Ei käytettävissä tällä laitteella';

  @override
  String get recordTab => 'Tallenna';

  @override
  String get myLocation => 'Oma sijainti';

  @override
  String get mapSemanticsLabel =>
      'Kartta sijainnistasi ja tallennetusta reitistä';

  @override
  String get settingsTab => 'Asetukset';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® on João Vitória Silvan rekisteröity tavaramerkki.';

  @override
  String get settingsScreen => 'Asetukset';

  @override
  String get settingsSectionAccount => 'Tili';

  @override
  String get settingsSectionGeneral => 'Yleiset';

  @override
  String get settingsSectionRecording => 'Tallennus';

  @override
  String get settingsSectionDevices => 'Laitteet ja integraatiot';

  @override
  String get settingsSectionData => 'Tiedot';

  @override
  String get settingsSectionPrivacySupport => 'Tietosuoja ja tuki';

  @override
  String get deviceAccessTitle => 'Laitteen käyttöoikeudet';

  @override
  String get deviceAccessSubtitle =>
      'Hallinnoi sijainti- ja terveystietojen käyttöä';

  @override
  String get deviceAccessLocationSection => 'Sijainti';

  @override
  String get deviceAccessHealthSection => 'Terveystiedot';

  @override
  String get deviceAccessLocationTitle => 'Sijainnin käyttöoikeus';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Bluetooth-käyttöoikeus';

  @override
  String get deviceAccessBluetoothAllowed => 'Sallittu';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth on pois päältä';

  @override
  String get deviceAccessBluetoothBlocked => 'Estetty järjestelmäasetuksissa';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Ei sallittu';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Ei saatavilla tällä laitteella';

  @override
  String get deviceAccessChecking => 'Tarkistetaan käyttöoikeuksia…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Sijaintipalvelut on poistettu käytöstä';

  @override
  String get deviceAccessLocationAlways => 'Sallittu koko ajan';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Sallittu sovellusta käytettäessä';

  @override
  String get deviceAccessLocationApproximate =>
      'Sallittu, vain likimääräinen sijainti';

  @override
  String get deviceAccessLocationBlocked => 'Estetty järjestelmäasetuksissa';

  @override
  String get deviceAccessLocationNotAllowed => 'Ei sallittu';

  @override
  String get deviceAccessHealthUnavailable => 'Ei saatavilla tällä laitteella';

  @override
  String get deviceAccessHealthRequired => 'Health Connect vaaditaan';

  @override
  String get deviceAccessHealthSetUp => 'Terveystietojen käyttö määritetty';

  @override
  String get deviceAccessHealthNeedsAttention => 'Käyttöoikeus vaatii huomiota';

  @override
  String get deviceAccessHealthNotAllowed => 'Ei sallittu';

  @override
  String get language => 'Kieli';

  @override
  String get languageSystemDefault => 'Järjestelmän oletus';

  @override
  String get serverSettings => 'Palvelin';

  @override
  String get signInConnectServer => 'Kirjaudu sisään';

  @override
  String get signInConnectServerSubtitle =>
      'Tallenna offline-tilassa nyt ja synkronoi aktiviteettisi myöhemmin';

  @override
  String get serverSettingsTitle => 'Palvelinasetukset';

  @override
  String connectedToServer(String server) {
    return 'Yhdistetty palvelimeen $server';
  }

  @override
  String get loggedIn => 'Kirjautunut sisään';

  @override
  String get serverNotSecure => 'Ei suojattu (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Endurain-palvelimesi on päivitettävä versioon $minimumVersion tai uudempaan. Siihen asti aktiviteetit pysyvät tässä puhelimessa ja lähetetään päivityksen jälkeen.';
  }

  @override
  String get serverSignInHintBanner =>
      'Aktiviteetit tallennetaan tähän puhelimeen. Kirjaudu Endurain-palvelimellesi lähettääksesi ne.';

  @override
  String get serverSignInHintDismiss => 'Piilota';

  @override
  String get notConfigured => 'Ei määritetty';

  @override
  String get notLoggedIn => 'Ei kirjautunut sisään';

  @override
  String get serverUrl => 'Palvelimen URL-osoite';

  @override
  String get serverProtocol => 'Protokolla';

  @override
  String get serverUrlHint => 'esimerkki.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Kirjaudutaan palvelimelle $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Suojaamaton yhteys';

  @override
  String get warnHttpServerUrlMessage =>
      'Tämä palvelimen URL-osoite käyttää salaamatonta HTTP:tä. Kirjautumistietosi ja tietosi lähetetään salaamattomina. Jatka vain, jos ymmärrät ja hyväksyt riskin.';

  @override
  String get warnHttpServerUrlConfirm => 'Jatka silti';

  @override
  String get tileServerUrl => 'Karttalaattapalvelimen URL-osoite';

  @override
  String get mapTilesSettingsTitle => 'Karttalaatat';

  @override
  String get mapTilesSettingsSubtitle =>
      'Laattapalvelin, jolla kartat piirretään';

  @override
  String get mapTilesSettingsNote =>
      'Koskee tätä palvelinyhteyttä. Kun kirjaudut uudelleen, se korvataan palvelimesi laattasetuksella, jos palvelimella on sellainen.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Karttalaattojen asetusta ei voitu ladata.';

  @override
  String get tryAgain => 'Yritä uudelleen';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Eri laattapalvelimen isäntä';

  @override
  String get tileServerHostWarningMessage =>
      'Laattapalvelimen isäntä on eri kuin Endurain-palvelimesi isäntä. Laatat ladataan kolmannen osapuolen palvelimelta. Haluatko jatkaa?';

  @override
  String get savedSuccessfully => 'Asetukset tallennettu onnistuneesti';

  @override
  String get diagnostics => 'Diagnostiikka';

  @override
  String get diagnosticsSubtitle => 'Paikallinen kaatumiskonteksti';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Tietosuojakäytäntö';

  @override
  String get privacyPolicySubtitle => 'Miten Endurain käsittelee tietojasi';

  @override
  String get openLinkFailed => 'Linkkiä ei voitu avata';

  @override
  String get diagnosticsTitle => 'Diagnostiikka';

  @override
  String get diagnosticsCollection => 'Kerääminen';

  @override
  String get diagnosticsEnable => 'Kerää diagnostiikkaa';

  @override
  String get diagnosticsEnableSubtitle =>
      'Tallenna sovelluksen viimeaikaiset tapahtumat ja virheet tähän laitteeseen';

  @override
  String get diagnosticsDisabled =>
      'Diagnostiikan kerääminen on pois päältä. Ota se käyttöön, jotta sovelluksen tapahtumia ja virheitä aletaan tallentaa tähän laitteeseen.';

  @override
  String get diagnosticsEmpty => 'Diagnostiikkatietoja ei ole vielä kerätty.';

  @override
  String get diagnosticsCopy => 'Kopioi';

  @override
  String get diagnosticsCopied => 'Diagnostiikka kopioitu';

  @override
  String get diagnosticsClear => 'Tyhjennä';

  @override
  String get diagnosticsCleared => 'Diagnostiikka tyhjennetty';

  @override
  String get diagnosticsSummary => 'Yhteenveto';

  @override
  String get diagnosticsLastUpdated => 'Viimeksi päivitetty';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Tapahtumat: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Virheet: $count';
  }

  @override
  String get diagnosticsEvents => 'Tapahtumat';

  @override
  String get diagnosticsNoEvents => 'Ei kerättyjä tapahtumia';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Tapahtuma: $event';
  }

  @override
  String get diagnosticsErrors => 'Virheet';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Virhe: $type';
  }

  @override
  String get diagnosticsActions => 'Toiminnot';

  @override
  String get diagnosticsRawReport => 'Raakaraportti';

  @override
  String get healthSyncSettingsTitle => 'Terveyssynkronointi';

  @override
  String get healthSyncSettingsSubtitle =>
      'Tuo harjoitukset terveysalustaltasi';

  @override
  String get healthSyncScreenTitle => 'Terveyssynkronointi';

  @override
  String get healthAccessScreenTitle => 'Terveystietojen käyttö';

  @override
  String get healthAccessSettingsSubtitle =>
      'Tallenna treenit ja tuo harjoituksia';

  @override
  String get healthAccessSaveSection => 'Tallennus';

  @override
  String get healthAccessImportSection => 'Tuonti';

  @override
  String get healthAccessImportSignedOut =>
      'Kirjaudu Endurain-palvelimelle tuodaksesi harjoituksia.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS ei kerro sovelluksille, saavatko ne lukea Terveys-tietoja. Jos harjoituksia puuttuu tuonnissa, tarkista Endurainin lukuoikeus Terveys-sovelluksessa.';

  @override
  String get healthAccessHowToChange => 'Käyttöoikeuden muuttaminen';

  @override
  String get healthAccessHowToChangeIos =>
      'Avaa Terveys-sovellus, napauta profiilikuvaasi, sitten Sovellukset ja palvelut, ja valitse Endurain. Laita päälle, mitä Endurain saa jakaa tallentaakseen treenisi ja mitä se saa lukea tuodakseen harjoituksesi.';

  @override
  String get healthAccessAllow => 'Salli pääsy';

  @override
  String get healthAccessWorkouts => 'Harjoitukset';

  @override
  String get healthAccessWorkoutRoutes => 'Harjoitusreitit';

  @override
  String get healthAccessHeartRate => 'Syke';

  @override
  String get healthAccessDistance => 'Matka';

  @override
  String get healthAccessEnergy => 'Kulutettu energia';

  @override
  String get healthAccessAllowed => 'Sallittu';

  @override
  String get healthAccessNeedsAttention => 'Vaatii huomiota';

  @override
  String get healthAccessManagedBySystem => 'Hallitaan järjestelmäasetuksissa';

  @override
  String get healthAccessBlockedTitle => 'Salli pääsy Health Connectissa';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect lakkaa kysymästä, kun käyttö on evätty kahdesti. Avaa Health Connect ja salli Endurainin tallentaa ja lukea harjoituksia, reittejä, matkaa ja sykettä.';

  @override
  String get healthAccessOpenHealthConnect => 'Avaa Health Connect';

  @override
  String get healthSyncAuthorize => 'Aloita tuonti';

  @override
  String get healthSyncInstallProvider => 'Asenna Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect tarvitaan harjoitusten synkronoimiseen. Asenna se jatkaaksesi.';

  @override
  String get healthSyncUnsupported =>
      'Terveyssynkronointi ei ole käytettävissä tällä laitteella.';

  @override
  String get healthSyncSelectAll => 'Valitse kaikki';

  @override
  String get healthSyncClearSelection => 'Tyhjennä valinta';

  @override
  String healthSyncImportSelected(int count) {
    return 'Tuo valitut ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tuotiin $count harjoitusta.',
      one: 'Tuotiin $count harjoitus.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Ei GPS-reittiä';

  @override
  String get healthSyncRouteWithheldLabel => 'Reitin käyttöoikeus tarvitaan';

  @override
  String get healthSyncEmptyState =>
      'Valitulta ajanjaksolta ei löytynyt harjoituksia.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Jos harjoitus puuttuu, tarkista Terveys-sovelluksesta, että Endurainilla on lupa lukea harjoituksia. iOS ei kerro Endurainille, kun tämä käyttöoikeus on pois päältä.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Joitakin harjoituksia ei voi tuoda, ennen kuin harjoitusreittien käyttöoikeus on myönnetty. Avaa Health Connect → Käyttöoikeudet ja salli harjoitusreitit Endurainille.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Ulkona tehdyt harjoitukset ilman GPS-reittiä lähetetään ilman karttaa. Jos Terveys-sovellus näyttää reitin jollekin niistä, avaa Terveys-sovelluksessa profiilisi, sitten Sovellukset ja palvelut, valitse Endurain ja ota harjoitusreitit käyttöön.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Joitakin vanhempia harjoituksia saattaa puuttua. Jos et salli kohtaa ”Aiempien tietojen käyttö”, Health Connect jakaa vain harjoitukset, jotka alkavat aikaisintaan 30 päivää ennen kuin annoit Endurainille käyttöoikeuden ensimmäisen kerran.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Vanhempia harjoituksia ei näytetä, koska Endurain saa lukea vain viimeaikaista Terveys-historiaasi. Tuodaksesi ne avaa Terveys-sovellus, napauta profiilikuvaasi, sitten Sovellukset ja palvelut, valitse Endurain ja salli sen lukea koko historiasi.';

  @override
  String get healthSyncReviewAccess => 'Tarkista käyttöoikeudet';

  @override
  String get healthSyncAutoSyncTitle => 'Tuo automaattisesti';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Uudet harjoitukset, kun sovellus avautuu ja, jos se on sallittu, taustalla.';

  @override
  String get healthSyncStopImporting => 'Lopeta tuonti';

  @override
  String get healthSyncStopImportingTitle =>
      'Lopetetaanko harjoitusten tuonti?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automaattinen tuonti poistetaan käytöstä, ja tämä puhelin unohtaa, mitkä harjoitukset se toi tälle palvelimelle. Tuodut aktiviteetit säilyvät historiassasi, ja Endurain säilyttää terveystietojen käyttöoikeutensa.';

  @override
  String get healthSyncBadgeNonImportable => 'Ei tuotavissa';

  @override
  String get healthSaveToggleLabel => 'Tallenna treenit';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Jokainen tällä iPhonella tallentamasi treeni lisätään Apple Healthiin reitin, matkan ja sykkeen kanssa. Apple Watch tallentaa omat treeninsä itse.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Jokainen tällä puhelimella tai Wear OS -kellolla tallentamasi treeni lisätään Health Connectiin reitin, matkan ja sykkeen kanssa.';

  @override
  String get healthSaveAccessMissing =>
      'Endurainilla ei ole lupaa tallentaa treenejä.';

  @override
  String get healthSyncViewAvailable => 'Saatavilla';

  @override
  String get healthSyncViewImported => 'Tuodut';

  @override
  String get healthSyncDateRange => 'Harjoitusten aikaväli';

  @override
  String get healthSyncRange30Days => 'Viimeiset 30 päivää';

  @override
  String get healthSyncRange3Months => 'Viimeiset 3 kuukautta';

  @override
  String get healthSyncRange6Months => 'Viimeiset 6 kuukautta';

  @override
  String get healthSyncRangeYear => 'Viime vuosi';

  @override
  String get healthSyncRangeAll => 'Koko historia';

  @override
  String get healthSyncRangeCustom => 'Mukautettu aikaväli';

  @override
  String get healthSyncImportedEmpty =>
      'Tälle yhteydelle ei ole tuotuja harjoituksia.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Tuotu: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Palauta';

  @override
  String get healthTab => 'Terveys';

  @override
  String get healthGroupRecovery => 'Palautuminen';

  @override
  String get healthGroupBody => 'Keho';

  @override
  String get healthGroupHabits => 'Päivittäiset tavat';

  @override
  String get healthMetricSleep => 'Uni';

  @override
  String get healthMetricRestingHeartRate => 'Leposyke';

  @override
  String get healthMetricOvernightHrv => 'Yön HRV';

  @override
  String get healthMetricSkinTemperature => 'Ihon lämpötila';

  @override
  String get healthMetricWeight => 'Paino';

  @override
  String get healthMetricSteps => 'Askeleet';

  @override
  String get healthMetricWater => 'Vesi';

  @override
  String get healthMetricFasting => 'Paasto';

  @override
  String get healthMetricBowelMovements => 'Suolentoiminta';

  @override
  String get healthFromBaseline => 'Verrattuna tavanomaiseen tasoosi';

  @override
  String get healthNoDataToday => 'Ei tietoja tänään';

  @override
  String get healthNoDataYet => 'Ei vielä tietoja';

  @override
  String healthTarget(String value) {
    return 'Tavoite: $value';
  }

  @override
  String get healthNoTarget => 'Ei tavoitetta';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent tavoitteesta $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Tänään';

  @override
  String get healthYesterday => 'Eilen';

  @override
  String healthCountToday(String count) {
    return '$count tänään';
  }

  @override
  String get healthLastFast => 'Viimeisin paasto';

  @override
  String get healthNotFasting => 'Ei paastoa';

  @override
  String get healthRangeWeek => '7 pv';

  @override
  String get healthRangeMonth => '30 pv';

  @override
  String get healthRangeQuarter => '90 pv';

  @override
  String get healthRangeYear => 'Vuosi';

  @override
  String get healthRangeAll => 'Kaikki';

  @override
  String healthAveragePerDay(String period) {
    return 'Keskiarvo päivässä, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Keskiarvo, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Viimeisin, $day';
  }

  @override
  String get healthBestDay => 'Paras päivä';

  @override
  String get healthBestWeek => 'Paras viikko';

  @override
  String get healthBestMonth => 'Paras kuukausi';

  @override
  String get healthLongestNight => 'Pisin yö';

  @override
  String get healthLowest => 'Alin';

  @override
  String get healthHighest => 'Ylin';

  @override
  String get healthDaysOnTarget => 'Tavoitepäivät';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count/$total';
  }

  @override
  String get healthWeightChange => 'Muutos';

  @override
  String get healthBodyFat => 'Kehon rasva';

  @override
  String get healthDays => 'Päivät';

  @override
  String get healthNights => 'Yöt';

  @override
  String get healthEntries => 'Merkinnät';

  @override
  String get healthFasts => 'Paastot';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count muuta lähdettä',
      one: '$count muu lähde',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Syötetty Endurainissa';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin sovelluksen $app kautta';
  }

  @override
  String get healthSourceUnnamed => 'Nimetön lähde';

  @override
  String get healthWeeklyAverages =>
      'Jokainen piste on yhden viikon keskimääräinen päivä.';

  @override
  String get healthMonthlyAverages =>
      'Jokainen piste on yhden kuukauden keskimääräinen päivä.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Palvelimesi näyttää terveystiedot viimeisten $count päivän ajalta.',
      one: 'Palvelimesi näyttää terveystiedot viimeisen $count päivän ajalta.',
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
    return '$metric, $period. Keskiarvo $average, alin $lowest, ylin $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, viimeaikainen kehitys';
  }

  @override
  String get healthNoRecords => 'Ei merkintöjä tällä aikavälillä';

  @override
  String get healthGuestTitle => 'Terveystietosi yhdessä paikassa';

  @override
  String get healthGuestMessage =>
      'Kirjaudu Endurain-palvelimelle nähdäksesi unesi, painosi, askeleesi ja paljon muuta.';

  @override
  String get healthServerTooOldTitle => 'Päivitä palvelimesi';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Terveystietosi näkyvät tässä, kun palvelimesi on päivitetty. Sen Endurain-versio on $version.';
  }

  @override
  String get healthEmptyTitle => 'Ei vielä terveystietoja';

  @override
  String get healthLoadFailedTitle => 'Terveystietojasi ei voitu ladata';

  @override
  String get healthRefreshFailed =>
      'Päivitys ei onnistunut. Nämä arvot ovat aiemmilta ajoilta.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Unessa, $start–$end';
  }

  @override
  String get healthAsleep => 'Unessa';

  @override
  String healthSleepScore(String score) {
    return 'Pisteet: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Pisteet: $score, Endurainin laskema';
  }

  @override
  String get healthStageAwake => 'Hereillä';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Kevyt';

  @override
  String get healthStageDeep => 'Syvä';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kertaa',
      one: '$count kerta',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Univaiheet, $start–$end';
  }

  @override
  String get healthDuringTheNight => 'Yön aikana';

  @override
  String get healthHeartRate => 'Syke';

  @override
  String get healthBloodOxygen => 'Veren happi';

  @override
  String get healthBreathing => 'Hengitys';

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
    return 'Alin: $value';
  }

  @override
  String get healthHrvBalanced => 'Tasapainossa';

  @override
  String get healthHrvUnbalanced => 'Epätasapainossa';

  @override
  String get healthHrvLow => 'Matala';

  @override
  String get healthHrvPoor => 'Heikko';

  @override
  String get healthFastInProgress => 'Paasto käynnissä';

  @override
  String healthFastStarted(String time) {
    return 'Aloitettu: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Tavoite täyttyy: $time';
  }

  @override
  String get healthFastTargetReached => 'Tavoite saavutettu';

  @override
  String get healthFastTotal => 'Paastot';

  @override
  String get healthFastStreak => 'Nykyinen putki';

  @override
  String get healthFastLongestStreak => 'Pisin putki';

  @override
  String get healthFastAverage => 'Keskimääräinen kesto';

  @override
  String get healthFastTime => 'Kokonaisaika';

  @override
  String get healthFastCompletion => 'Loppuun viedyt';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count päivää',
      one: '$count päivä',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Yksi ateria päivässä';

  @override
  String get healthFastCustom => 'Mukautettu';

  @override
  String get healthFastStatusInProgress => 'Käynnissä';

  @override
  String get healthFastStatusCompleted => 'Valmis';

  @override
  String get healthFastStatusBroken => 'Keskeytetty';

  @override
  String get healthFastStatusCancelled => 'Peruutettu';

  @override
  String get healthFastsEmpty => 'Ei vielä paastoja';

  @override
  String healthBristolType(String type) {
    return 'Bristol-tyyppi $type';
  }

  @override
  String get healthStoolBrown => 'Ruskea';

  @override
  String get healthStoolDarkBrown => 'Tummanruskea';

  @override
  String get healthStoolLightBrown => 'Vaaleanruskea';

  @override
  String get healthStoolYellow => 'Keltainen';

  @override
  String get healthStoolGreen => 'Vihreä';

  @override
  String get healthStoolBlack => 'Musta';

  @override
  String get healthStoolRed => 'Punainen';

  @override
  String get healthStoolWhite => 'Valkoinen';

  @override
  String healthWaterOwnNow(String value) {
    return '$value tähän mennessä';
  }

  @override
  String get healthAddComposition => 'Lisää kehonkoostumus';

  @override
  String get healthAddStages => 'Lisää univaiheet';

  @override
  String get healthEnterTotal => 'Syötä kokonaismäärä';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Tämä ajankohta on tulevaisuudessa.';

  @override
  String get healthWaterTotal => 'Päivän kokonaismäärä';

  @override
  String get healthFastLength => 'Kesto';

  @override
  String get healthOrderUnsavedTitle => 'Hylätäänkö uusi järjestys?';

  @override
  String get healthOrderUnsavedMessage => 'Et ole vielä tallentanut sitä.';

  @override
  String get healthLogTitle => 'Mitä haluat kirjata?';

  @override
  String get healthLogEntry => 'Lisää merkintä';

  @override
  String healthLogMetric(String metric) {
    return 'Kirjaa: $metric';
  }

  @override
  String get healthEditEntry => 'Muokkaa merkintää';

  @override
  String get healthDeleteEntry => 'Poista merkintä';

  @override
  String get healthDeleteTitle => 'Poistetaanko tämä merkintä?';

  @override
  String get healthDeleteMessage =>
      'Se poistetaan palvelimeltasi. Tätä ei voi kumota.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Se poistetaan palvelimeltasi, ei lähteestä $source. Tätä ei voi kumota.';
  }

  @override
  String get healthDelete => 'Poista';

  @override
  String get healthDay => 'Päivä';

  @override
  String get healthWokeUpOn => 'Heräämispäivä';

  @override
  String get healthEmptyMessage =>
      'Lisää ensimmäinen merkintäsi tai tuo se, mitä puhelimessasi jo on.';

  @override
  String healthSaveValue(String value) {
    return 'Tallenna $value';
  }

  @override
  String get healthFieldRequired => 'Syötä arvo.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Syötä arvo väliltä $lowest–$highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Tallennetaan omana merkintänäsi. Endurain käyttää sitä silloin lähteen $source sijaan, ellet aseta lähdettä $source ensimmäiseksi lähteiden järjestyksessä.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value tähän mennessä, lähde: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Kehon vesi';

  @override
  String get healthMuscleMass => 'Lihasmassa';

  @override
  String get healthBoneMass => 'Luumassa';

  @override
  String get healthFellAsleep => 'Nukahtaminen';

  @override
  String get healthWokeUp => 'Herääminen';

  @override
  String get healthTimeAsleep => 'Uniaika';

  @override
  String get healthHours => 'Tunnit';

  @override
  String get healthMinutes => 'Minuutit';

  @override
  String get healthSleepTooLong => 'Tämä on pidempi kuin yö.';

  @override
  String get healthStagesTooLong =>
      'Syvä uni, kevyt uni ja REM-uni ovat yhteensä enemmän kuin uniaika.';

  @override
  String get healthNotSet => 'Ei asetettu';

  @override
  String get healthDateTime => 'Päivämäärä ja aika';

  @override
  String get healthStoolType => 'Bristolin ulostetyyppi';

  @override
  String get healthBristol1 => '1. Erillisiä kovia kokkareita';

  @override
  String get healthBristol2 => '2. Makkaramainen, kokkareinen';

  @override
  String get healthBristol3 => '3. Makkaramainen, halkeileva';

  @override
  String get healthBristol4 => '4. Makkaramainen, sileä ja pehmeä';

  @override
  String get healthBristol5 => '5. Pehmeitä, selvärajaisia paloja';

  @override
  String get healthBristol6 => '6. Soseinen, repaleiset reunat';

  @override
  String get healthBristol7 => '7. Nestemäinen';

  @override
  String get healthStoolColor => 'Väri';

  @override
  String get healthNotes => 'Muistiinpanot';

  @override
  String get healthStartFast => 'Aloita paasto';

  @override
  String get healthEditFast => 'Muokkaa paastoa';

  @override
  String get healthFastType => 'Paaston tyyppi';

  @override
  String get healthFastStart => 'Alku';

  @override
  String get healthFastEnd => 'Loppu';

  @override
  String get healthFastResult => 'Tulos';

  @override
  String get healthFastEndBeforeStart => 'Lopun on oltava alun jälkeen.';

  @override
  String get healthCompleteFast => 'Päätä paasto';

  @override
  String get healthBreakFast => 'Lopeta etuajassa';

  @override
  String get healthBreakFastTitle => 'Lopetetaanko tämä paasto etuajassa?';

  @override
  String get healthBreakFastMessage =>
      'Se päättyy nyt ja tallennetaan keskeytettynä.';

  @override
  String get healthCancelFast => 'Peruuta paasto';

  @override
  String get healthCancelFastTitle => 'Peruutetaanko tämä paasto?';

  @override
  String get healthCancelFastMessage =>
      'Se päättyy nyt ja tallennetaan peruutettuna.';

  @override
  String get healthKeepFasting => 'Jatka paastoa';

  @override
  String get healthSetTarget => 'Aseta tavoite';

  @override
  String healthTargetTitle(String metric) {
    return 'Tavoite: $metric';
  }

  @override
  String get healthTargetPerDay => 'Päivässä';

  @override
  String get healthTargetHint => 'Jätä tyhjäksi, jos et halua tavoitetta.';

  @override
  String get healthUsed => 'Käytössä';

  @override
  String get healthDaySourcesNote =>
      'Endurain käyttää järjestyksesi ensimmäistä lähdettä, jossa on arvo.';

  @override
  String get healthChangeOrder => 'Muuta lähteiden järjestystä';

  @override
  String get healthSources => 'Lähteet';

  @override
  String get healthSourcesSubtitle =>
      'Mistä tietosi tulevat ja mitä käytetään ensin';

  @override
  String get healthSourcesOrderNote =>
      'Kun päivällä on useita arvoja, käytetään tämän luettelon ensimmäistä lähdettä, jossa on arvo. Tämä koskee myös menneitä päiviä.';

  @override
  String get healthSaveOrder => 'Tallenna järjestys';

  @override
  String get healthOrderSaved => 'Järjestys tallennettu.';

  @override
  String get healthYourSources => 'Omat lähteesi';

  @override
  String healthSourceSince(String date) {
    return 'Alkaen: $date';
  }

  @override
  String get healthRenameSource => 'Nimeä lähde uudelleen';

  @override
  String get healthSourceName => 'Nimi';

  @override
  String get healthSourceNameHint =>
      'Jätä tyhjäksi, jos haluat käyttää sovelluksen omaa nimeä.';

  @override
  String get sensorsTitle => 'Anturit';

  @override
  String get sensorsSettingsSubtitle => 'Sykemittarit ja muut ulkoiset anturit';

  @override
  String get sensorsHeartRateSection => 'Syke';

  @override
  String get sensorsHeartRateHelp =>
      'Yhdistä Bluetooth-sykemittari nähdäksesi sykkeesi reaaliajassa.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth on pois päältä. Ota se käyttöön yhdistääksesi anturin.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Salli Bluetooth-käyttöoikeus yhdistääksesi anturin.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Tämä laite ei tue Bluetooth Low Energyä.';

  @override
  String get sensorsScan => 'Etsi antureita';

  @override
  String get sensorsScanning => 'Etsitään…';

  @override
  String get sensorsStopScan => 'Pysäytä';

  @override
  String get sensorsNoDevices => 'Sykeantureita ei löytynyt vielä.';

  @override
  String get sensorsAvailableSection => 'Saatavilla olevat anturit';

  @override
  String get sensorsSavedSection => 'Tallennettu anturi';

  @override
  String get sensorsConnect => 'Yhdistä';

  @override
  String get sensorsConnecting => 'Yhdistetään…';

  @override
  String get sensorsConnected => 'Yhdistetty';

  @override
  String get sensorsDisconnect => 'Katkaise yhteys';

  @override
  String get sensorsForget => 'Unohda';

  @override
  String get sensorsConnectionFailed =>
      'Yhdistäminen epäonnistui. Yritä uudelleen.';

  @override
  String get sensorsPermissionRequired =>
      'Antureiden etsimiseen tarvitaan Bluetooth-lupa.';

  @override
  String get sensorsUnknownDevice => 'Tuntematon anturi';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Teho';

  @override
  String get sensorsPowerHelp =>
      'Yhdistä Bluetooth-tehomittari nähdäksesi tehosi reaaliajassa.';

  @override
  String get sensorsNoPowerDevices => 'Tehomittareita ei löytynyt vielä.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadenssi';

  @override
  String get sensorsCadenceHelp =>
      'Yhdistä Bluetooth-kadenssianturi nähdäksesi kadenssisi reaaliajassa.';

  @override
  String get sensorsNoCadenceDevices => 'Kadenssiantureita ei löytynyt vielä.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Etäkaatumisraportointi';

  @override
  String get diagnosticsRemoteEnable => 'Lähetä kaatumisraportteja';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Lähetä kaatumis- ja virheraportteja diagnostiikkapalvelimelle. Tämä on erillään paikallisesta diagnostiikasta; voit ottaa käyttöön molemmat, toisen tai ei kumpaakaan.';

  @override
  String get diagnosticsRemoteActive => 'Kaatumisraportteja lähetetään';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Etäkaatumisraportointi ei ole käytettävissä tässä versiossa.';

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
  String get unitsTitle => 'Yksiköt';

  @override
  String get unitsSubtitle => 'Matkan, nopeuden, korkeuden ja painon yksiköt';

  @override
  String get unitsSystemDefault => 'Seuraa laitteen aluetta';

  @override
  String get unitsMetric => 'Metrinen (km, kg)';

  @override
  String get unitsImperial => 'Brittiläinen (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Palvelin yritti ohjata suojaamattomaan yhteyteen. Pyyntö estettiin tunnistetietojesi suojaamiseksi.';

  @override
  String get errorTooManyRedirects =>
      'Palvelin ohjasi liian monta kertaa. Tarkista palvelimen osoite.';

  @override
  String get audioAnnouncementsTitle => 'Ääni-ilmoitukset';

  @override
  String get audioAnnouncementsSubtitle =>
      'Ääni-ilmoitukset matkasta, ajasta, vauhdista tai nopeudesta';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Ilmoita harjoituksen edistyminen';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Kertoo ääneen matkasi, aikasi, vauhtisi tai nopeutesi tallennuksen aikana';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Vaimenna muu ääni puhumisen ajaksi';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Vähentää tilapäisesti muun äänen voimakkuutta jokaisen ilmoituksen aikana';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Ilmoita näiden aktiviteettien aikana';

  @override
  String get audioAnnouncementsByDistance => 'Matka';

  @override
  String get audioAnnouncementsByTime => 'Aika';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return '$value $unit välein';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return '$minutes min välein';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Pienennä väliä';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Kasvata väliä';

  @override
  String get audioAnnouncementsPreview => 'Kuuntele esimerkki';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Ilmoituksen esikuuntelu ei ole käytettävissä tässä laitteessa';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Muutokset tulevat voimaan seuraavassa tallennuksessa.';

  @override
  String get recordingViewStats => 'Tilastot';

  @override
  String get activitySplitCurrent => 'Nykyinen jakso';

  @override
  String get activitySplitLast => 'Edellinen jakso';

  @override
  String get activityLap => 'Kierros';

  @override
  String activityLapNumber(int number) {
    return 'Kierros $number';
  }

  @override
  String get activityLapLast => 'Edellinen kierros';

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
  String get activityLapsHeading => 'Kierrokset';

  @override
  String get recordingScreenSettingsTitle => 'Tallennusnäkymä';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Mitä tallennus näyttää alkaessaan';

  @override
  String get recordingScreenSettingsDescription =>
      'Valitse näkymä, jolla uusi tallennus alkaa. Voit vaihtaa tilastojen ja kartan välillä milloin tahansa; vaihtaminen ei muuta tätä asetusta.';

  @override
  String get splitSettingsTitle => 'Jaksot';

  @override
  String get splitSettingsSubtitle => 'Jakson pituus kullekin aktiviteetille';

  @override
  String get splitSettingsDescription =>
      'Jaksot näytetään tallennuksen aikana ja ilmoitukset puhutaan jokaisen jakson lopussa.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Suosikkiaktiviteetit';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Ensimmäisenä näytettävät aktiviteetit';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Nämä neljä aktiviteettia näytetään ensimmäisenä, kun valitset aktiviteetin, sovelluksessa ja kellossasi. Muut löytyvät kohdasta Lisää aktiviteetteja.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Suosikki $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Ilmoitukset puhutaan jokaisen jakson lopussa. Aseta jakson pituus kohdassa Jaksot.';

  @override
  String get recordingViewMap => 'Kartta';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Matka $distance. Aika $duration. Kierros: $lapMetric. Yhteensä: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Ei vauhtia';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value kilometriä kohden';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value mailia kohden';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Kierros $lap. Aika $duration. Matka $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Kirjaudu uudelleen sisään tuodaksesi terveystietosi.';

  @override
  String get errorHealthDataImportFailed =>
      'Terveystietojasi ei voitu tuoda. Yritä uudelleen.';

  @override
  String get errorHealthDataRefused => 'Palvelin ei hyväksynyt tätä arvoa.';

  @override
  String get errorHealthDataSourceLimit =>
      'Tililläsi on jo terveystietoja niin monesta sovelluksesta kuin palvelin sallii. Uuden sovelluksen tietoja ei voi tuoda.';

  @override
  String get healthDataTitle => 'Päivittäiset terveystiedot';

  @override
  String get healthDataSettingsSubtitle => 'Tuo askeleet, uni, paino ja vesi';

  @override
  String healthDataSetupIntro(String store) {
    return 'Valitse, mitä Endurain saa lukea sovelluksesta $store ja lähettää palvelimellesi. Mitään ei lähetetä ennen kuin aloitat tuonnin tai otat automaattisen tuonnin käyttöön.';
  }

  @override
  String get healthDataTotalPerDay => 'Päivän kokonaismäärä';

  @override
  String get healthDataSleepAndRecovery => 'Uni ja palautuminen';

  @override
  String get healthDataSleepDescription =>
      'Univaiheet, syke, leposyke, HRV, veren happi, hengitys ja ihon lämpötila yön ajalta';

  @override
  String get healthDataWeightDescription =>
      'Mukana kehon rasva, jos se on mitattu';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Mukana kehon rasva ja kehon vesi, jos ne on mitattu';

  @override
  String get healthDataHowFarBack => 'Kuinka kaukaa';

  @override
  String get healthDataRange90Days => 'Viimeiset 90 päivää';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Lähetetään palvelimelle $server. Endurain ei tässä koskaan muuta sovelluksen $store tietoja.';
  }

  @override
  String get healthDataContinue => 'Jatka';

  @override
  String get healthDataAutoSubtitle =>
      'Kun sovellus avautuu ja, jos se on sallittu, taustalla';

  @override
  String get healthDataWhatToImport => 'Mitä tuodaan';

  @override
  String get healthDataNothingSelected => 'Mitään ei ole valittu';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Askelpäivää',
      one: 'Askelpäivä',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uniyötä',
      one: 'Uniyö',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Painomittausta',
      one: 'Painomittaus',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vedenjuontipäivää',
      one: 'Vedenjuontipäivä',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Ei vielä tuotu';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted askelta',
      one: '$formatted askel',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration unta';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume vettä';
  }

  @override
  String get healthDataImport => 'Tuo';

  @override
  String healthDataImportFrom(String store) {
    return 'Tuo sovelluksesta $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tuo $count päivää',
      one: 'Tuo $count päivä',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Tuodaan: $done/$total päivää';
  }

  @override
  String get healthDataStop => 'Lopeta';

  @override
  String get healthDataStopping => 'Lopetetaan…';

  @override
  String get healthDataUpToDate => 'Ajan tasalla';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Viimeisin tuonti: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Viimeisin tuonti jäi kesken';

  @override
  String get healthDataNoneFound =>
      'Näiltä päiviltä ei löytynyt terveystietoja.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Endurainin käyttöoikeus voi olla pois päältä. iOS ei kerro sitä sovelluksille.';

  @override
  String get healthDataHowToChangeIos =>
      'Avaa Terveys-sovellus, napauta profiilikuvaasi, sitten Sovellukset ja palvelut, ja valitse Endurain. Laita päälle tiedot, jotka haluat tuoda.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Ei sallittu Health Connectissa: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect jakaa vanhemmat päivät vain, jos sallit kohdan ”Aiempien tietojen käyttö”.';

  @override
  String get healthDataHistoryLimitIos =>
      'Vanhempia päiviä ei näytetä, koska Endurain saa lukea vain viimeaikaista Terveys-historiaasi. Tuodaksesi ne avaa Terveys-sovellus, napauta profiilikuvaasi, sitten Sovellukset ja palvelut, valitse Endurain ja salli sen lukea koko historiasi.';

  @override
  String healthDataServerLimit(String date) {
    return 'Palvelimesi ottaa vastaan terveystietoja päivämäärästä $date alkaen.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Päivät päivämäärästä $date alkaen. Tuonti kattaa koko aikavälin.';
  }

  @override
  String get healthDataImportedEmpty => 'Mitään ei ole vielä tuotu.';

  @override
  String get healthDataInstallDescription =>
      'Health Connect tarvitaan terveystietojen tuomiseen. Asenna tai päivitä se jatkaaksesi.';

  @override
  String get healthDataSignInTitle => 'Kirjaudu uudelleen tuodaksesi tietoja';

  @override
  String get healthDataSignInMessage =>
      'Palvelimesi täytyy tietää, mikä sovellus lähettää nämä tiedot. Kirjauduit sisään ennen kuin Endurain alkoi ilmoittaa sen.';

  @override
  String get healthDataSignInKeepsData =>
      'Tallenteesi ja asetuksesi säilyvät tässä puhelimessa.';

  @override
  String get healthDataSignInButton => 'Kirjaudu sisään uudelleen';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Ihon lämpötilan muutos';
}
