// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get error => 'Hiba';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Mégse';

  @override
  String get save => 'Mentés';

  @override
  String get back => 'Vissza';

  @override
  String get requiredField => 'Ez a mező kötelező';

  @override
  String get invalidUrl => 'Adjon meg egy érvényes URL-t';

  @override
  String get errorActivityUploadFailed =>
      'Nem sikerült feltölteni a tevékenységet';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Nem sikerült feltölteni a tevékenységet: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'A fájlformátum nem támogatott';

  @override
  String get errorActivityIngestionInvalidFile =>
      'A fájl sérült, vagy nem olvasható';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'A fájlban nem található tevékenység';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Hiba történt a tevékenység importálása közben. Próbálja újra.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'A tevékenységszolgáltató jelenleg nem érhető el. Próbálja újra később.';

  @override
  String get errorActivityUploadNotConfigured =>
      'A tevékenységek feltöltése még nincs beállítva';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Nem sikerült törölni az ideiglenes tevékenységfájlt';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Nem sikerült előkészíteni a tevékenység feltöltési fájlját';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Nem található ez a helyi tevékenység';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Nem sikerült törölni a helyi tevékenységet';

  @override
  String get errorLocalDataDeleteFailed =>
      'Kijelentkezett, de néhány helyi adatot nem sikerült törölni';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'A helyi adatok törlése előtt fejezze be vagy vesse el az aktuális rögzítést';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Ezeket az adatokat az Endurain egy újabb verziója mentette. Frissítse az alkalmazást a megnyitásukhoz.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Ez a fiók már törlés alatt áll';

  @override
  String get errorAccountDeletionFailed =>
      'A fiókot nem sikerült törölni. Próbálja újra';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Ön a szerver egyetlen adminisztrátora. A fiók törlése előtt tegyen egy másik felhasználót adminisztrátorrá';

  @override
  String get errorAccountDeletionLoadFailed =>
      'A fiókadatait nem sikerült betölteni. Próbálja újra';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'A jelszó vagy a kód helytelen';

  @override
  String get errorActivityLocalGpxMissing =>
      'A helyi tevékenységfájl nem érhető el';

  @override
  String get errorActivityLocalLoadFailed =>
      'Nem sikerült betölteni a helyi tevékenységeket';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Nem sikerült menteni ezt a tevékenységet';

  @override
  String get errorActivityLocalSaveFailed =>
      'Nem sikerült helyben menteni a tevékenységet';

  @override
  String get errorFetchProvidersFailed =>
      'Nem sikerült betölteni a bejelentkezési szolgáltatókat';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Nem sikerült betölteni a bejelentkezési szolgáltatókat: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Nem sikerült betölteni a kiszolgálóbeállításokat';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Nem sikerült betölteni a kiszolgálóbeállításokat: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Nem sikerült az edzést tevékenységfájllá konvertálni';

  @override
  String get errorHealthImportFailed => 'Nem sikerült importálni az edzést';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Nem sikerült importálni az edzést: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Az egészségügyi adatokhoz való hozzáférés megtagadva';

  @override
  String get errorHealthUnavailable =>
      'Az egészségügyi adatok nem érhetők el ezen az eszközön';

  @override
  String get errorHealthReadFailed =>
      'Nem sikerült beolvasni az egészségügyi adatokat';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Az egészségadatait nem sikerült betölteni. Próbálja újra.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'A módosítást nem sikerült menteni. Próbálja újra.';

  @override
  String get errorHealthEntryChanged =>
      'Ezt időközben máshol módosították. Ellenőrizze, és mentse újra.';

  @override
  String get errorHealthEntryExists =>
      'Erre a napra már van saját bejegyzése. A módosításához mentse újra.';

  @override
  String get errorHealthEntryInvalid =>
      'A kiszolgáló nem fogadta el ezeket az értékeket. Ellenőrizze őket, és próbálja újra.';

  @override
  String get errorHealthFastOverlaps =>
      'Ez a böjt átfedésben van egy másikkal, vagy egy másik böjt még folyamatban van.';

  @override
  String get errorHealthSaveFailed =>
      'Az edzést nem sikerült menteni az egészségadatokba';

  @override
  String get errorLoginError => 'Nem sikerült bejelentkezni';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Nem sikerült bejelentkezni: $details';
  }

  @override
  String get errorLoginFailed => 'A bejelentkezés sikertelen';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'A bejelentkezés sikertelen: $details';
  }

  @override
  String get errorMfaVerificationError =>
      'Nem sikerült ellenőrizni az MFA-kódot';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Nem sikerült ellenőrizni az MFA-kódot: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Az MFA-ellenőrzés sikertelen';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Az MFA-ellenőrzés sikertelen: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Nem érkezett munkamenet-azonosító a kiszolgálótól';

  @override
  String get errorMfaSessionMissing =>
      'A bejelentkezési munkamenet elveszett. Jelentkezzen be újra.';

  @override
  String get errorSsoCallbackFailed =>
      'Az egyszeri bejelentkezést (SSO) nem sikerült befejezni. Kérjük, próbálja újra.';

  @override
  String get errorNotAuthenticated => 'Nincs bejelentkezve';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'A bejelentkezési ellenőrző nem található. Kezdje újra a bejelentkezést.';

  @override
  String get errorServerUrlNotConfigured =>
      'A kiszolgáló URL-címe nincs beállítva';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Ez a kiszolgáló biztonságos (HTTPS-) kapcsolatot igényel';

  @override
  String get errorSessionExpired =>
      'A munkamenete lejárt. Jelentkezzen be újra.';

  @override
  String get errorSsoTokenExchangeError =>
      'Nem sikerült befejezni az SSO-bejelentkezést';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Nem sikerült befejezni az SSO-bejelentkezést: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'A tokencsere sikertelen';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'A tokencsere sikertelen: $details';
  }

  @override
  String get errorRequestTimeout =>
      'A kérés időtúllépést eredményezett. Ellenőrizze a kapcsolatot, és próbálja újra.';

  @override
  String get errorNetworkUnavailable =>
      'A kiszolgáló nem érhető el. Ellenőrizze a kapcsolatot és a kiszolgáló címét';

  @override
  String get errorSecureConnectionFailed =>
      'Nem sikerült biztonságos kapcsolatot létesíteni a kiszolgálóval. Ellenőrizze, hogy a tanúsítványa érvényes-e és megbízható-e ezen az eszközön, valamint hogy az eszköz dátuma és ideje helyes-e.';

  @override
  String get errorServerUpgradeInProgress =>
      'A kiszolgáló frissítése folyamatban van. Próbálja újra később.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Ez a kiszolgáló az Endurain egy régebbi verzióját futtatja. Az alkalmazáshoz Endurain $minimumVersion vagy újabb verzió szükséges.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Nem lehet törölni a biztonságos tárolóból. Előfordulhat, hogy az eszköz tárhelye nem érhető el.';

  @override
  String get errorSecureStorageReadFailed =>
      'Nem lehet olvasni a biztonságos tárolóból. Előfordulhat, hogy az eszköz tárhelye nem érhető el.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Nem lehet írni a biztonságos tárolóba. Előfordulhat, hogy az eszköz tárhelye nem érhető el.';

  @override
  String get errorSettingSaveFailed => 'Nem sikerült menteni ezt a beállítást';

  @override
  String get errorUnexpectedResponseFormat =>
      'A kiszolgáló váratlan választ adott';

  @override
  String get errorUnsupportedHttpMethod => 'Nem támogatott HTTP-metódus';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Nem támogatott HTTP-metódus: $details';
  }

  @override
  String get errorSignUpFailed => 'Nem sikerült létrehozni a fiókot';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Nem sikerült létrehozni a fiókot: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Nem sikerült újra elküldeni a megerősítő e-mailt. Próbálja újra később.';

  @override
  String get errorSignUpUsernameTaken => 'Ez a felhasználónév már foglalt';

  @override
  String get errorSignUpDisabled => 'Ez a kiszolgáló nem fogad új fiókokat';

  @override
  String get errorSignUpStepUnsupported =>
      'A kiszolgáló olyan lépéssel válaszolt a regisztrációra, amelyet az alkalmazás ezen verziója nem támogat. Frissítse az alkalmazást, és próbálja újra.';

  @override
  String get errorLoginInvalidCredentials =>
      'Hibás felhasználónév vagy jelszó. Ha nemrég regisztrált, a fiókja talán még az e-mail-cím megerősítésére vagy egy rendszergazda jóváhagyására vár.';

  @override
  String get loginTitle => 'Bejelentkezés';

  @override
  String get login => 'Bejelentkezés';

  @override
  String get logout => 'Kijelentkezés';

  @override
  String get logoutConfirmTitle => 'Kijelentkezés';

  @override
  String get logoutConfirmMessage => 'Biztosan ki szeretne jelentkezni?';

  @override
  String get legacyDataTitle => 'A szerverfrissítés előtti tevékenységek';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Ezen az eszközön olyan tevékenységek vannak, amelyeket a szerver frissítése előtt mentettek egy ezen a szerveren lévő fiókhoz. Ezek az Önéi, $username? Ha igen, a még várakozók feltöltődnek az Ön fiókjába.';
  }

  @override
  String get legacyDataMessage =>
      'Ezen az eszközön olyan tevékenységek vannak, amelyeket a szerver frissítése előtt mentettek egy ezen a szerveren lévő fiókhoz. Ahhoz a fiókhoz tartoznak, amellyel most jelentkezett be? Ha igen, a még várakozók oda töltődnek fel.';

  @override
  String get legacyDataConfirm => 'Az enyéim';

  @override
  String get legacyDataDecline => 'Nem az enyéim';

  @override
  String get errorActivityUploadLimit =>
      'A szerveren túl sok feltöltése van folyamatban. Az alkalmazás később újra megpróbálja.';

  @override
  String get errorPasswordChangeFailed =>
      'A jelszót nem sikerült megváltoztatni';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'A jelszót nem sikerült megváltoztatni: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'A szerver olyan bejelentkezési lépést kért, amelyet az alkalmazás ezen verziója nem támogat. Frissítse az alkalmazást, és próbálja újra.';

  @override
  String get errorSsoEmailMissing =>
      'Az identitásszolgáltató nem osztott meg e-mail-címet, amely a fiók létrehozásához szükséges.';

  @override
  String get errorSsoEmailUnverified =>
      'Az identitásszolgáltató nem erősítette meg az e-mail-címét. Erősítse meg ott, majd próbálja újra.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Egyetlen fiók sem felel meg ennek a bejelentkezésnek, és a szerver nem hoz létre automatikusan fiókokat. Forduljon a rendszergazdához.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Ezt az e-mail-címet már egy fiók használja, de ez a szolgáltató nem tud bejelentkezni abba. Jelentkezzen be másként, vagy forduljon a rendszergazdához.';

  @override
  String get errorSsoApprovalPending =>
      'A fiókja rendszergazdai jóváhagyásra vár.';

  @override
  String get errorSsoAccountDisabled =>
      'Ez a fiók le van tiltva. Forduljon a rendszergazdához.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Ez a szerver nem engedélyezi az egyszeri bejelentkezést ebből az alkalmazásból. Kérje meg a rendszergazdát, hogy adja hozzá a(z) com.endurain.endurain:/auth/sso/callback címet a(z) ALLOWED_REDIRECT_URIS listához.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'A rendszergazda kétlépéses ellenőrzést ír elő. Állítsa be az Endurain webalkalmazásában, majd próbálja újra.';

  @override
  String get errorActivityFileTooLarge =>
      'A tevékenységfájl túl nagy ehhez a szerverhez';

  @override
  String get errorActivityUnsupportedFileType =>
      'Ez a szerver nem fogadja el az ilyen típusú tevékenységfájlt';

  @override
  String get errorTooManyRequests =>
      'Túl sok próbálkozás. Várjon egy kicsit, majd próbálja újra.';

  @override
  String get passwordChangeTitle => 'Válasszon új jelszót';

  @override
  String get passwordChangeMessage =>
      'Egy rendszergazda beállította a jelszavát. A bejelentkezés befejezéséhez válasszon újat.';

  @override
  String get newPassword => 'Új jelszó';

  @override
  String get confirmNewPassword => 'Új jelszó megerősítése';

  @override
  String get passwordsDoNotMatch => 'A jelszavak nem egyeznek';

  @override
  String get changePassword => 'Jelszó módosítása';

  @override
  String get logoutServerFailedWarning =>
      'Nem sikerült kijelentkezni a kiszolgálóból, de a helyi kijelentkezés megtörtént';

  @override
  String get logoutAndDeleteLocalData =>
      'Kijelentkezés és a helyi adatok törlése';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Az eszközön tárolt tevékenységek, útvonalak, egészségügyi importok és óramenetek törlődnek, a még fel nem töltött tevékenységekkel együtt. Ez nem vonható vissza.';

  @override
  String get deleteAccount => 'Fiók törlése';

  @override
  String get deleteAccountWarning =>
      'Ez véglegesen törli az Endurain-fiókját és mindent, amit a szerver tárol róla: tevékenységeket, egészségügyi adatokat, felszerelést és beállításokat. Az ezen az eszközön tárolt tevékenységek és egészségügyi importok szintén törlődnek.';

  @override
  String get deleteAccountInWebApp =>
      'A fiókja identitásszolgáltatón keresztül jelentkezik be, ezért a törlést az Endurain webalkalmazásban egy új bejelentkezéssel kell megerősíteni. Nyissa meg a webalkalmazást, és törölje a fiókot a biztonsági beállításaiban. Ezután itt a „Kijelentkezés és a helyi adatok törlése” menüponttal távolítsa el az eszközön tárolt adatokat.';

  @override
  String get deleteAccountOpenWebApp => 'Webalkalmazás megnyitása';

  @override
  String get deleteAccountConfirmTitle => 'Törli a fiókját?';

  @override
  String get deleteAccountConfirmMessage =>
      'A fiókja és annak minden adata véglegesen törlődik. Ez nem vonható vissza.';

  @override
  String get deleteAccountDone => 'A fiókja törölve lett.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Nem sikerült megnyitni az SSO-bejelentkezést a rendszer böngészőjében';

  @override
  String ssoSignInWith(String provider) {
    return 'Bejelentkezés ezzel: $provider';
  }

  @override
  String get ssoOrDivider => 'VAGY';

  @override
  String get next => 'Tovább';

  @override
  String get username => 'Felhasználónév';

  @override
  String get usernameHint => 'Adja meg a felhasználónevét';

  @override
  String get password => 'Jelszó';

  @override
  String get passwordHint => 'Adja meg a jelszavát';

  @override
  String get showPassword => 'Jelszó megjelenítése';

  @override
  String get mfaTitle => 'Kétfaktoros hitelesítés';

  @override
  String get mfaCode => 'MFA-kód';

  @override
  String get mfaCodeHint => 'Adja meg a 6 jegyű kódot';

  @override
  String get mfaCodeRequired => 'Adja meg az MFA-kódot';

  @override
  String get mfaBackupCode => 'Tartalék kód';

  @override
  String get mfaBackupCodeHint =>
      'Adja meg az egyik 8 karakteres tartalék kódját';

  @override
  String get mfaUseBackupCode => 'Tartalék kód használata';

  @override
  String get mfaUseAuthenticatorCode =>
      'Hitelesítő alkalmazás kódjának használata';

  @override
  String get verify => 'Ellenőrzés';

  @override
  String get signUpLink => 'Nincs még fiókja? Regisztráljon';

  @override
  String get signUpCreateAccount => 'Fiók létrehozása';

  @override
  String get signUpName => 'Név';

  @override
  String get signUpEmail => 'E-mail';

  @override
  String get signUpConfirmPassword => 'Jelszó megerősítése';

  @override
  String get signUpPasswordFromEmail =>
      'A jelszót az e-mailben küldött hivatkozással választja ki.';

  @override
  String get signUpInvalidUsername =>
      'Csak ékezet nélküli a–z betűket, számokat, pontokat, kötőjeleket és aláhúzásjeleket használjon';

  @override
  String get signUpInvalidEmail => 'Adjon meg egy érvényes e-mail-címet';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Legalább $min karaktert használjon';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Nézze meg az e-mailjeit. Nyissa meg a(z) $email címre küldött hivatkozást a cím megerősítéséhez és a jelszó kiválasztásához.';
  }

  @override
  String get signUpAwaitApproval =>
      'A fiókja létrejött. Egy rendszergazdának jóvá kell hagynia, mielőtt bejelentkezhet.';

  @override
  String get signUpReady => 'A fiókja létrejött. Most már bejelentkezhet.';

  @override
  String get signUpBackToLogin => 'Vissza a bejelentkezéshez';

  @override
  String get signUpResendVerification => 'Megerősítő e-mail újraküldése';

  @override
  String get signUpResendSent =>
      'Ha ez a cím megerősítésre vár, egy új e-mail már úton van.';

  @override
  String get activityDiscard => 'Elvetés';

  @override
  String get activityDiscardConfirmMessage =>
      'Ez törli a tevékenység rögzített pontjait.';

  @override
  String get activityDiscardConfirmTitle => 'Elveti a tevékenységet?';

  @override
  String get activityLocationPermissionDenied =>
      'A tevékenység rögzítéséhez helymeghatározási engedély szükséges.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'A helymeghatározási engedély le van tiltva. Nyissa meg a beállításokat a helyhozzáférés engedélyezéséhez.';

  @override
  String get activityLocationPrecisionRequired =>
      'A rögzítéshez pontos helymeghatározás szükséges. Nyissa meg a beállításokat a pontos helymeghatározás engedélyezéséhez.';

  @override
  String get activityLocationServiceDisabled =>
      'A helymeghatározási szolgáltatások le vannak tiltva.';

  @override
  String get activityLocationStreamFailed =>
      'A helyfrissítések váratlanul leálltak.';

  @override
  String get activityGpxGenerationFailed =>
      'Nem sikerült létrehozni a tevékenység GPX-fájlját.';

  @override
  String get activityLocalSaveFailed =>
      'Nem sikerült elmenteni ezt a tevékenységet erre az eszközre.';

  @override
  String get activityOpenSettings => 'Beállítások megnyitása';

  @override
  String get activityPause => 'Szünet';

  @override
  String get activityRecordingEmpty => 'Nem rögzültek GPS-pontok.';

  @override
  String get activityRecordingFailed => 'A rögzítés sikertelen.';

  @override
  String get activityResume => 'Folytatás';

  @override
  String get activityRetryUpload => 'Feltöltés újrapróbálása';

  @override
  String get activityDone => 'Kész';

  @override
  String get activityViewHistory => 'Előzmények megtekintése';

  @override
  String get activityDeleteLocal => 'Helyi másolat törlése';

  @override
  String get activityExportFile => 'Tevékenységfájl megosztása';

  @override
  String get activityExportFileSubject => 'Endurain tevékenység';

  @override
  String get activityDeleteLocalConfirmTitle => 'Törli a helyi tevékenységet?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Ez eltávolítja a helyi tevékenységrekordot és a tevékenységfájlt erről az eszközről.';

  @override
  String get activityStart => 'Indítás';

  @override
  String get activityTrackingNotificationTitle => 'Tevékenység rögzítése';

  @override
  String get activityTrackingNotificationText =>
      'Az Endurain követi a helyzetét a tevékenység rögzítéséhez.';

  @override
  String get activityStatDistance => 'Távolság';

  @override
  String get activityStatDuration => 'Idő';

  @override
  String get activityStatElapsedTime => 'Eltelt idő';

  @override
  String get activityStatSpeed => 'Sebesség';

  @override
  String get activityStatPace => 'Tempó';

  @override
  String get activityStatMaxSpeed => 'Max. sebesség';

  @override
  String get activityStatElevationGain => 'Szintemelkedés';

  @override
  String get activityStatHeartRate => 'Pulzus';

  @override
  String get activityStatAvgHeartRate => 'Átl. pulzus';

  @override
  String get activityStatPower => 'Teljesítmény';

  @override
  String get activityStatAvgPower => 'Átl. teljesítmény';

  @override
  String get activityStatCadence => 'Pedálütem';

  @override
  String get activityStatAvgCadence => 'Átl. pedálütem';

  @override
  String get activityStop => 'Leállítás';

  @override
  String get activityStopAndSave => 'Leállítás és mentés';

  @override
  String get activityStopConfirmMessage =>
      'Válassza ki, hogy megtartja vagy elveti ezt a felvételt.';

  @override
  String get activityStopConfirmTitle => 'Befejezi a tevékenységet?';

  @override
  String get activityStopping => 'Leállítás';

  @override
  String get activityTypeHike => 'Túra';

  @override
  String get activityTypeLabel => 'Tevékenység típusa';

  @override
  String get activityTypeOther => 'Egyéb';

  @override
  String get activityTypeRide => 'Kerékpározás';

  @override
  String get activityTypeRun => 'Futás';

  @override
  String get activityTypeWalk => 'Séta';

  @override
  String get activityTypeTrailRun => 'Terepfutás';

  @override
  String get activityTypeTrackRun => 'Futás atlétikai pályán';

  @override
  String get activityTypeGravelRide => 'Gravel kerékpározás';

  @override
  String get activityTypeMtbRide => 'Hegyi kerékpározás';

  @override
  String get activityTypeCommutingRide => 'Ingázás kerékpárral';

  @override
  String get activityTypeEbikeRide => 'Elektromos kerékpározás';

  @override
  String get activityTypeEbikeMountainRide => 'Elektromos hegyi kerékpározás';

  @override
  String get activityTypeSnowShoeing => 'Hótalpas túra';

  @override
  String get activityTypeSailing => 'Vitorlázás';

  @override
  String get activityTypeRowing => 'Evezés';

  @override
  String get activityTypeKayaking => 'Kajakozás';

  @override
  String get activityTypeStandUpPaddling => 'Állóevezés';

  @override
  String get activityTypeSurf => 'Szörfözés';

  @override
  String get activityTypeWindsurf => 'Vitorlázó szörfözés';

  @override
  String get activityTypeOpenWaterSwimming => 'Nyíltvízi úszás';

  @override
  String get activityTypeAlpineSki => 'Alpesi síelés';

  @override
  String get activityTypeNordicSki => 'Sífutás';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Korcsolyázás';

  @override
  String get activityTypeInlineSkating => 'Görkorcsolyázás';

  @override
  String get activityTypeGroupRunning => 'Futás';

  @override
  String get activityTypeGroupCycling => 'Kerékpározás';

  @override
  String get activityTypeGroupWalking => 'Séta és túrázás';

  @override
  String get activityTypeGroupWater => 'Vízi sportok';

  @override
  String get activityTypeGroupWinter => 'Téli sportok';

  @override
  String get activityTypeMore => 'További tevékenységek';

  @override
  String get activityUploadFailed => 'A feltöltés sikertelen';

  @override
  String get activityUploadCleanupFailed =>
      'Feltöltve, de a takarítás sikertelen';

  @override
  String get activityUploadReady => 'Feltöltésre kész';

  @override
  String get activityUploadAwaitingSignIn =>
      'Mentve ezen az eszközön. Bejelentkezés után feltöltődik.';

  @override
  String get activityUploaded => 'Feltöltve';

  @override
  String get activityUploading => 'Feltöltés';

  @override
  String get activityUploadStatusPending => 'Függőben';

  @override
  String get activityUploadStatusUploaded => 'Feltöltve';

  @override
  String get activityUploadStatusFailed => 'Sikertelen';

  @override
  String get activityHistoryTitle => 'Tevékenységelőzmények';

  @override
  String get activityHistorySettingsSubtitle =>
      'Az eszközön mentett befejezett tevékenységek';

  @override
  String get activityRetainUploadedFiles =>
      'Feltöltött tevékenységfájlok megtartása';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'A befejezett tevékenységfájlokat a feltöltés után az alkalmazás privát tárhelyén tárolja.';

  @override
  String get activityAutoPauseTitle => 'Automatikus szüneteltetés';

  @override
  String get activityAutoPauseSubtitle =>
      'Automatikus szüneteltetés, ha megáll';

  @override
  String get activityAutoPauseToggleLabel => 'Automatikus szüneteltetés';

  @override
  String get activityAutoPauseToggleDescription =>
      'A rögzítés automatikusan szünetel, ha megáll, és folytatódik, amint újra mozogni kezd.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Válassza ki, mennyi ideig várjon mozgás nélkül szüneteltetés előtt.';

  @override
  String get activityAutoPauseWearOsNote =>
      'A Wear OS-alkalmazás is ezt a beállítást használja. Azonnal szünetel, amint megáll, késleltetés nélkül. Az automatikus szüneteltetés csak az óra által támogatott tevékenységeknél működik. Az órán már futó edzés megtartja azt a beállítást, amellyel elindult.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Az Apple Watch-alkalmazás is ezeket a beállításokat használja. Az órán már futó edzés megtartja azt a beállítást, amellyel elindult.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds másodperc';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Pulzus az Apple Healthből';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Olyan eszközök pulzusadatait rögzíti, mint az AirPods Pro 3. A rögzítés indítása ilyenkor befejezi a más alkalmazásban futó edzést. Nem használja, amíg Bluetooth-pulzusérzékelő csatlakozik.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Használja az Apple Health pulzusadatait?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Így olyan eszközök pulzusadatai rögzíthetők, mint az AirPods Pro 3. Az iOS ezt csak akkor engedi, amikor az Endurainben edzés fut, ez pedig befejezi a más alkalmazásban futó edzést. Később itt módosítható: Beállítások > Érzékelők.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Pulzus használata';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Ne használja';

  @override
  String get activityAutoPausedIndicator => 'Automatikusan szüneteltetve';

  @override
  String get activityPausedIndicator => 'Szüneteltetve';

  @override
  String get activityLiveActivityStale =>
      'Nyissa meg az Endurain alkalmazást a rögzítés folytatásához';

  @override
  String get startCountdownSettingsTitle => 'Visszaszámlálás indítás előtt';

  @override
  String get startCountdownSettingsSubtitle =>
      'Visszaszámlálás a rögzítés kezdete előtt';

  @override
  String get startCountdownToggleLabel => 'Visszaszámlálás bekapcsolása';

  @override
  String get startCountdownToggleDescription =>
      'Időt ad, hogy eltegye a telefont, mielőtt a rögzítés elindul.';

  @override
  String get startCountdownDurationHelperText =>
      'Válassza ki, mennyi ideig tartson a visszaszámlálás.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds másodperc';
  }

  @override
  String get startCountdownVoiceLabel => 'Visszaszámlálás felolvasása';

  @override
  String get startCountdownVoiceDescription =>
      'Felolvassa az utolsó másodperceket, és jelzi, amikor a rögzítés elindult.';

  @override
  String get activityStartCountdownTitle => 'A rögzítés indulásáig';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Hátralévő másodpercek: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Indítás most';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds mp';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Rögzítés elindítva';

  @override
  String get audioAnnouncementsAutoPaused => 'Rögzítés szüneteltetve';

  @override
  String get audioAnnouncementsAutoResumed => 'Rögzítés folytatva';

  @override
  String get activityHistoryEmpty =>
      'Nincsenek az eszközön mentett befejezett tevékenységek.';

  @override
  String get activityHistoryLoadFailed =>
      'Nem sikerült betölteni a helyi tevékenységeket.';

  @override
  String get activityHistoryRefresh => 'Frissítés';

  @override
  String get activityHistoryLocalActivities => 'Helyi tevékenységek';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Időtartam: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Távolság: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Feltöltés: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Több betöltése';

  @override
  String get activityHistoryDetailsTitle => 'Tevékenység részletei';

  @override
  String get activityHistoryDetailsMissing =>
      'Ez a helyi tevékenység már nem érhető el.';

  @override
  String get activityHistorySummary => 'Összegzés';

  @override
  String get activityHistoryActions => 'Műveletek';

  @override
  String get activityHistoryType => 'Típus';

  @override
  String get activityHistoryStartedAt => 'Kezdés';

  @override
  String get activityHistoryEndedAt => 'Befejezés';

  @override
  String get activityHistoryDurationLabel => 'Időtartam';

  @override
  String get activityHistoryDistanceLabel => 'Távolság';

  @override
  String get activityHistoryAverageSpeed => 'Átlagsebesség';

  @override
  String get activityHistoryPointCount => 'GPS-pontok';

  @override
  String get activityHistoryUploadStatusLabel => 'Feltöltés';

  @override
  String get activityHistoryFileStatus => 'Tevékenységfájl';

  @override
  String get activityRouteMapSemanticsLabel =>
      'A tevékenység útvonalának térképe';

  @override
  String get activityHistoryFileAvailable => 'Az eszközön mentve';

  @override
  String get activityHistoryFileMissing => 'Az eszközön nem érhető el';

  @override
  String get recordTab => 'Rögzítés';

  @override
  String get myLocation => 'Saját hely';

  @override
  String get mapSemanticsLabel =>
      'Térkép a helyzetedről és a rögzített útvonalról';

  @override
  String get settingsTab => 'Beállítások';

  @override
  String get endurainTrademarkNotice =>
      'Az Endurain® João Vitória Silva bejegyzett védjegye.';

  @override
  String get settingsScreen => 'Beállítások';

  @override
  String get settingsSectionAccount => 'Fiók';

  @override
  String get settingsSectionGeneral => 'Általános';

  @override
  String get settingsSectionRecording => 'Rögzítés';

  @override
  String get settingsSectionDevices => 'Eszközök és integrációk';

  @override
  String get settingsSectionData => 'Adatok';

  @override
  String get settingsSectionPrivacySupport => 'Adatvédelem és támogatás';

  @override
  String get deviceAccessTitle => 'Eszközhozzáférés';

  @override
  String get deviceAccessSubtitle =>
      'A hely- és egészségügyi adatokhoz való hozzáférés kezelése';

  @override
  String get deviceAccessLocationSection => 'Helymeghatározás';

  @override
  String get deviceAccessHealthSection => 'Egészségügyi adatok';

  @override
  String get deviceAccessLocationTitle => 'Helyhozzáférés';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Bluetooth-hozzáférés';

  @override
  String get deviceAccessBluetoothAllowed => 'Engedélyezve';

  @override
  String get deviceAccessBluetoothOff => 'A Bluetooth ki van kapcsolva';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Letiltva a rendszerbeállításokban';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Nem engedélyezett';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Nem érhető el ezen az eszközön';

  @override
  String get deviceAccessChecking => 'Hozzáférés ellenőrzése…';

  @override
  String get deviceAccessLocationServicesOff =>
      'A helymeghatározási szolgáltatások ki vannak kapcsolva';

  @override
  String get deviceAccessLocationAlways => 'Mindig engedélyezett';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Az alkalmazás használata során engedélyezett';

  @override
  String get deviceAccessLocationApproximate =>
      'Engedélyezett, csak hozzávetőleges hely';

  @override
  String get deviceAccessLocationBlocked => 'Letiltva a rendszerbeállításokban';

  @override
  String get deviceAccessLocationNotAllowed => 'Nem engedélyezett';

  @override
  String get deviceAccessHealthUnavailable => 'Nem érhető el ezen az eszközön';

  @override
  String get deviceAccessHealthRequired => 'A Health Connect szükséges';

  @override
  String get deviceAccessHealthSetUp => 'Egészségügyi adathozzáférés beállítva';

  @override
  String get deviceAccessHealthNeedsAttention =>
      'A hozzáférés figyelmet igényel';

  @override
  String get deviceAccessHealthNotAllowed => 'Nem engedélyezett';

  @override
  String get language => 'Nyelv';

  @override
  String get languageSystemDefault => 'Rendszer alapértelmezése';

  @override
  String get serverSettings => 'Kiszolgáló';

  @override
  String get signInConnectServer => 'Bejelentkezés';

  @override
  String get signInConnectServerSubtitle =>
      'Rögzítsen offline most, és szinkronizálja a tevékenységeit később';

  @override
  String get serverSettingsTitle => 'Kiszolgálóbeállítások';

  @override
  String connectedToServer(String server) {
    return 'Csatlakozva a következőhöz: $server';
  }

  @override
  String get loggedIn => 'Bejelentkezve';

  @override
  String get serverNotSecure => 'Nem biztonságos (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Az Endurain-kiszolgálót frissíteni kell a(z) $minimumVersion vagy újabb verzióra. Addig a tevékenységek ezen a telefonon maradnak, és a frissítés után töltődnek fel.';
  }

  @override
  String get serverSignInHintBanner =>
      'A tevékenységek ezen a telefonon tárolódnak. Jelentkezzen be az Endurain-kiszolgálójára a feltöltésükhöz.';

  @override
  String get serverSignInHintDismiss => 'Elrejtés';

  @override
  String get notConfigured => 'Nincs beállítva';

  @override
  String get notLoggedIn => 'Nincs bejelentkezve';

  @override
  String get serverUrl => 'Kiszolgáló URL-címe';

  @override
  String get serverProtocol => 'Protokoll';

  @override
  String get serverUrlHint => 'pelda.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Bejelentkezés ide: $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Nem biztonságos kapcsolat';

  @override
  String get warnHttpServerUrlMessage =>
      'Ennek a kiszolgálónak az URL-címe egyszerű HTTP-t használ. A bejelentkezési adatait és adatait titkosítás nélkül továbbítja. Csak akkor folytassa, ha megérti és elfogadja a kockázatot.';

  @override
  String get warnHttpServerUrlConfirm => 'Folytatás mindenképp';

  @override
  String get tileServerUrl => 'Térképcsempe-kiszolgáló URL-címe';

  @override
  String get mapTilesSettingsTitle => 'Térképcsempék';

  @override
  String get mapTilesSettingsSubtitle =>
      'A térképek rajzolásához használt csempekiszolgáló';

  @override
  String get mapTilesSettingsNote =>
      'Amíg ehhez a kiszolgálóhoz csatlakozik, ez érvényes. Újbóli bejelentkezéskor a kiszolgáló csempebeállítása lép a helyére, ha van ilyen.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'A térképcsempe-beállítást nem sikerült betölteni.';

  @override
  String get tryAgain => 'Próbálja újra';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Eltérő csempekiszolgáló-gazdagép';

  @override
  String get tileServerHostWarningMessage =>
      'A csempekiszolgáló gazdagépe eltér az Endurain-kiszolgáló gazdagépétől. A csempék egy harmadik féltől származó kiszolgálóról töltődnek be. Szeretné folytatni?';

  @override
  String get savedSuccessfully => 'A beállítások sikeresen elmentve';

  @override
  String get diagnostics => 'Diagnosztika';

  @override
  String get diagnosticsSubtitle => 'Helyi összeomlási kontextus';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Adatvédelmi szabályzat';

  @override
  String get privacyPolicySubtitle => 'Hogyan kezeli az Endurain az adatait';

  @override
  String get openLinkFailed => 'A hivatkozás nem nyitható meg';

  @override
  String get diagnosticsTitle => 'Diagnosztika';

  @override
  String get diagnosticsCollection => 'Gyűjtés';

  @override
  String get diagnosticsEnable => 'Diagnosztika gyűjtése';

  @override
  String get diagnosticsEnableSubtitle =>
      'A közelmúltbeli alkalmazásesemények és hibák tárolása ezen az eszközön';

  @override
  String get diagnosticsDisabled =>
      'A diagnosztika gyűjtése ki van kapcsolva. Kapcsolja be az alkalmazás eseményeinek és hibáinak rögzítéséhez ezen az eszközön.';

  @override
  String get diagnosticsEmpty => 'Még nem rögzült diagnosztikai adat.';

  @override
  String get diagnosticsCopy => 'Másolás';

  @override
  String get diagnosticsCopied => 'Diagnosztika másolva';

  @override
  String get diagnosticsClear => 'Törlés';

  @override
  String get diagnosticsCleared => 'Diagnosztika törölve';

  @override
  String get diagnosticsSummary => 'Összegzés';

  @override
  String get diagnosticsLastUpdated => 'Utoljára frissítve';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Események: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Hibák: $count';
  }

  @override
  String get diagnosticsEvents => 'Események';

  @override
  String get diagnosticsNoEvents => 'Nincs rögzített esemény';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Esemény: $event';
  }

  @override
  String get diagnosticsErrors => 'Hibák';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Hiba: $type';
  }

  @override
  String get diagnosticsActions => 'Műveletek';

  @override
  String get diagnosticsRawReport => 'Nyers jelentés';

  @override
  String get healthSyncSettingsTitle => 'Egészségügyi szinkron';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importáljon edzéseket egészségügyi platformjáról';

  @override
  String get healthSyncScreenTitle => 'Egészségügyi szinkron';

  @override
  String get healthAccessScreenTitle => 'Egészségügyi adathozzáférés';

  @override
  String get healthAccessSettingsSubtitle =>
      'Felvételek mentése és edzések importálása';

  @override
  String get healthAccessSaveSection => 'Mentés';

  @override
  String get healthAccessImportSection => 'Importálás';

  @override
  String get healthAccessImportSignedOut =>
      'Edzések importálásához jelentkezzen be egy Endurain-kiszolgálóra.';

  @override
  String get healthAccessReadNoticeIos =>
      'Az iOS nem árulja el az alkalmazásoknak, hogy olvashatják-e az Egészség adatait. Ha importáláskor edzések hiányoznak, ellenőrizze az Endurain olvasási hozzáférését az Egészség alkalmazásban.';

  @override
  String get healthAccessHowToChange => 'A hozzáférés módosítása';

  @override
  String get healthAccessHowToChangeIos =>
      'Nyissa meg az Egészség alkalmazást, koppintson a profilképére, majd az Alkalmazások és szolgáltatások elemre, és válassza az Enduraint. Kapcsolja be, mit oszthat meg az Endurain a felvételei mentéséhez, és mit olvashat az edzései importálásához.';

  @override
  String get healthAccessAllow => 'Hozzáférés engedélyezése';

  @override
  String get healthAccessWorkouts => 'Edzések';

  @override
  String get healthAccessWorkoutRoutes => 'Edzésútvonalak';

  @override
  String get healthAccessHeartRate => 'Pulzusszám';

  @override
  String get healthAccessDistance => 'Távolság';

  @override
  String get healthAccessEnergy => 'Elégetett energia';

  @override
  String get healthAccessAllowed => 'Engedélyezett';

  @override
  String get healthAccessNeedsAttention => 'Figyelmet igényel';

  @override
  String get healthAccessManagedBySystem =>
      'A rendszer beállításaiban kezelhető';

  @override
  String get healthAccessBlockedTitle =>
      'Engedélyezze a hozzáférést a Health Connectben';

  @override
  String get healthAccessBlockedMessage =>
      'A Health Connect nem kérdez többet, ha a hozzáférést kétszer elutasították. Nyissa meg a Health Connectet, és engedélyezze az Endurainnak az edzések, útvonalak, távolság és pulzus mentését és olvasását.';

  @override
  String get healthAccessOpenHealthConnect => 'Health Connect megnyitása';

  @override
  String get healthSyncAuthorize => 'Importálás indítása';

  @override
  String get healthSyncInstallProvider => 'Health Connect telepítése';

  @override
  String get healthSyncInstallProviderDescription =>
      'Az edzések szinkronizálásához a Health Connect szükséges. A folytatáshoz telepítse.';

  @override
  String get healthSyncUnsupported =>
      'Az egészségügyi szinkronizálás nem érhető el ezen az eszközön.';

  @override
  String get healthSyncSelectAll => 'Összes kijelölése';

  @override
  String get healthSyncClearSelection => 'Kijelölés törlése';

  @override
  String healthSyncImportSelected(int count) {
    return 'Kijelöltek importálása ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return '$count edzés importálva.';
  }

  @override
  String get healthSyncNoRouteLabel => 'Nincs GPS-útvonal';

  @override
  String get healthSyncRouteWithheldLabel => 'Útvonal-hozzáférés szükséges';

  @override
  String get healthSyncEmptyState =>
      'Nem található edzés a kiválasztott időszakban.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Ha hiányzik egy edzés, ellenőrizze az Egészség alkalmazásban, hogy az Endurain olvashatja-e az edzéseket. Az iOS nem jelzi az Endurainnek, ha ez a hozzáférés ki van kapcsolva.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Néhány edzés nem importálható, amíg nincs engedélyezve a hozzáférés az edzésútvonalakhoz. Nyissa meg a Health Connect → Engedélyek menüt, és engedélyezze az edzésútvonalakat az Endurain számára.';

  @override
  String get healthSyncNoRouteHintIos =>
      'A GPS-útvonal nélküli szabadtéri edzések térkép nélkül kerülnek feltöltésre. Ha az Egészség alkalmazás mutat útvonalat valamelyikhez, az Egészség alkalmazásban nyissa meg a profilját, majd az Alkalmazások és szolgáltatások elemet, válassza az Enduraint, és kapcsolja be az Edzésútvonalakat.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Előfordulhat, hogy néhány régebbi edzés hiányzik. Ha nem engedélyezi a „Hozzáférés a korábbi adatokhoz” lehetőséget, a Health Connect csak azokat az edzéseket osztja meg, amelyek legfeljebb 30 nappal az Endurain első hozzáférése előttiek.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'A régebbi edzések nem jelennek meg, mert az Endurain csak a legutóbbi Egészség-előzményeit olvashatja. Az importálásukhoz nyissa meg az Egészség alkalmazást, koppintson a profilképére, majd az Alkalmazások és szolgáltatások elemre, válassza az Enduraint, és engedélyezze számára a teljes előzmények olvasását.';

  @override
  String get healthSyncReviewAccess => 'Hozzáférés áttekintése';

  @override
  String get healthSyncAutoSyncTitle => 'Automatikus importálás';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Új edzések az alkalmazás megnyitásakor és, ha engedélyezett, a háttérben.';

  @override
  String get healthSyncStopImporting => 'Importálás leállítása';

  @override
  String get healthSyncStopImportingTitle =>
      'Leállítja az edzések importálását?';

  @override
  String get healthSyncStopImportingMessage =>
      'Az automatikus importálás kikapcsol, és ez a telefon elfelejti, mely edzéseket importálta ehhez a kiszolgálóhoz. Az importált tevékenységek az előzményekben maradnak, és az Endurain megtartja egészségügyi adathozzáférését.';

  @override
  String get healthSyncBadgeNonImportable => 'Nem importálható';

  @override
  String get healthSaveToggleLabel => 'Felvételek mentése';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Az ezen az iPhone-on rögzített minden edzés bekerül az Apple Healthbe az útvonallal, távolsággal és pulzussal együtt. Az Apple Watch maga menti az edzéseit.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Az ezen a telefonon vagy a Wear OS-órán rögzített minden edzés bekerül a Health Connectbe az útvonallal, távolsággal és pulzussal együtt.';

  @override
  String get healthSaveAccessMissing => 'Az Endurain nem menthet edzéseket.';

  @override
  String get healthSyncViewAvailable => 'Elérhető';

  @override
  String get healthSyncViewImported => 'Importált';

  @override
  String get healthSyncDateRange => 'Edzések időszaka';

  @override
  String get healthSyncRange30Days => 'Utolsó 30 nap';

  @override
  String get healthSyncRange3Months => 'Utolsó 3 hónap';

  @override
  String get healthSyncRange6Months => 'Utolsó 6 hónap';

  @override
  String get healthSyncRangeYear => 'Utolsó év';

  @override
  String get healthSyncRangeAll => 'Teljes előzmény';

  @override
  String get healthSyncRangeCustom => 'Egyéni időszak';

  @override
  String get healthSyncImportedEmpty =>
      'Nincs importált edzés ehhez a kapcsolathoz.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importálva: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Visszaállítás';

  @override
  String get healthTab => 'Egészség';

  @override
  String get healthGroupRecovery => 'Regeneráció';

  @override
  String get healthGroupBody => 'Test';

  @override
  String get healthGroupHabits => 'Napi szokások';

  @override
  String get healthMetricSleep => 'Alvás';

  @override
  String get healthMetricRestingHeartRate => 'Nyugalmi pulzus';

  @override
  String get healthMetricOvernightHrv => 'Éjszakai HRV';

  @override
  String get healthMetricSkinTemperature => 'Bőrhőmérséklet';

  @override
  String get healthMetricWeight => 'Testsúly';

  @override
  String get healthMetricSteps => 'Lépések';

  @override
  String get healthMetricWater => 'Víz';

  @override
  String get healthMetricFasting => 'Böjt';

  @override
  String get healthMetricBowelMovements => 'Székletürítés';

  @override
  String get healthFromBaseline => 'A szokásos értékéhez képest';

  @override
  String get healthNoDataToday => 'Ma nincs adat';

  @override
  String get healthNoDataYet => 'Még nincs adat';

  @override
  String healthTarget(String value) {
    return 'Cél: $value';
  }

  @override
  String get healthNoTarget => 'Nincs cél';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent (cél: $target)';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Ma';

  @override
  String get healthYesterday => 'Tegnap';

  @override
  String healthCountToday(String count) {
    return 'Ma: $count';
  }

  @override
  String get healthLastFast => 'Legutóbbi böjt';

  @override
  String get healthNotFasting => 'Nincs böjt';

  @override
  String get healthRangeWeek => '7 nap';

  @override
  String get healthRangeMonth => '30 nap';

  @override
  String get healthRangeQuarter => '90 nap';

  @override
  String get healthRangeYear => 'Év';

  @override
  String get healthRangeAll => 'Mind';

  @override
  String healthAveragePerDay(String period) {
    return 'Napi átlag, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Átlag, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Legutóbbi, $day';
  }

  @override
  String get healthBestDay => 'Legjobb nap';

  @override
  String get healthBestWeek => 'Legjobb hét';

  @override
  String get healthBestMonth => 'Legjobb hónap';

  @override
  String get healthLongestNight => 'Leghosszabb éjszaka';

  @override
  String get healthLowest => 'Legalacsonyabb';

  @override
  String get healthHighest => 'Legmagasabb';

  @override
  String get healthDaysOnTarget => 'Célt elérő napok';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count / $total';
  }

  @override
  String get healthWeightChange => 'Változás';

  @override
  String get healthBodyFat => 'Testzsír';

  @override
  String get healthDays => 'Napok';

  @override
  String get healthNights => 'Éjszakák';

  @override
  String get healthEntries => 'Bejegyzések';

  @override
  String get healthFasts => 'Böjtök';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count további forrás',
      one: '$count további forrás',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Az Endurainben megadva';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin, $app alkalmazáson keresztül';
  }

  @override
  String get healthSourceUnnamed => 'Névtelen forrás';

  @override
  String get healthWeeklyAverages => 'Minden pont egy hét átlagos napja.';

  @override
  String get healthMonthlyAverages => 'Minden pont egy hónap átlagos napja.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'A kiszolgálója az utolsó $count nap egészségadatait jeleníti meg.',
      one: 'A kiszolgálója az utolsó $count nap egészségadatait jeleníti meg.',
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
    return '$metric, $period. Átlag: $average, legalacsonyabb: $lowest, legmagasabb: $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, legutóbbi tendencia';
  }

  @override
  String get healthNoRecords => 'Nincs bejegyzés ebben az időszakban';

  @override
  String get healthGuestTitle => 'Az egészségadatai egy helyen';

  @override
  String get healthGuestMessage =>
      'Jelentkezzen be egy Endurain-kiszolgálóra, hogy lássa az alvását, a testsúlyát, a lépéseit és még sok mást.';

  @override
  String get healthServerTooOldTitle => 'Frissítse a kiszolgálóját';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Az egészségadatai itt jelennek meg, amint a kiszolgálója frissült. Jelenleg Endurain $version fut rajta.';
  }

  @override
  String get healthEmptyTitle => 'Még nincsenek egészségadatok';

  @override
  String get healthLoadFailedTitle =>
      'Az egészségadatait nem sikerült betölteni';

  @override
  String get healthRefreshFailed =>
      'A frissítés nem sikerült. Ezek korábbi értékek.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Alvás: $start–$end';
  }

  @override
  String get healthAsleep => 'Alvás';

  @override
  String healthSleepScore(String score) {
    return 'Pontszám: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Pontszám: $score, az Endurain számítása';
  }

  @override
  String get healthStageAwake => 'Ébren';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Könnyű';

  @override
  String get healthStageDeep => 'Mély';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alkalom',
      one: '$count alkalom',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Alvási fázisok, $start–$end';
  }

  @override
  String get healthDuringTheNight => 'Az éjszaka folyamán';

  @override
  String get healthHeartRate => 'Pulzusszám';

  @override
  String get healthBloodOxygen => 'Véroxigén';

  @override
  String get healthBreathing => 'Légzés';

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
    return 'Legalacsonyabb: $value';
  }

  @override
  String get healthHrvBalanced => 'Kiegyensúlyozott';

  @override
  String get healthHrvUnbalanced => 'Kiegyensúlyozatlan';

  @override
  String get healthHrvLow => 'Alacsony';

  @override
  String get healthHrvPoor => 'Gyenge';

  @override
  String get healthFastInProgress => 'Folyamatban lévő böjt';

  @override
  String healthFastStarted(String time) {
    return 'Kezdete: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'A célt eléri: $time';
  }

  @override
  String get healthFastTargetReached => 'Cél elérve';

  @override
  String get healthFastTotal => 'Böjtök';

  @override
  String get healthFastStreak => 'Jelenlegi sorozat';

  @override
  String get healthFastLongestStreak => 'Leghosszabb sorozat';

  @override
  String get healthFastAverage => 'Átlagos időtartam';

  @override
  String get healthFastTime => 'Teljes idő';

  @override
  String get healthFastCompletion => 'Befejezett';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nap',
      one: '$count nap',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Napi egy étkezés';

  @override
  String get healthFastCustom => 'Egyéni';

  @override
  String get healthFastStatusInProgress => 'Folyamatban';

  @override
  String get healthFastStatusCompleted => 'Befejezve';

  @override
  String get healthFastStatusBroken => 'Megszakítva';

  @override
  String get healthFastStatusCancelled => 'Törölve';

  @override
  String get healthFastsEmpty => 'Még nincsenek böjtök';

  @override
  String healthBristolType(String type) {
    return 'Bristol-típus: $type';
  }

  @override
  String get healthStoolBrown => 'Barna';

  @override
  String get healthStoolDarkBrown => 'Sötétbarna';

  @override
  String get healthStoolLightBrown => 'Világosbarna';

  @override
  String get healthStoolYellow => 'Sárga';

  @override
  String get healthStoolGreen => 'Zöld';

  @override
  String get healthStoolBlack => 'Fekete';

  @override
  String get healthStoolRed => 'Piros';

  @override
  String get healthStoolWhite => 'Fehér';

  @override
  String healthWaterOwnNow(String value) {
    return 'Eddig $value';
  }

  @override
  String get healthAddComposition => 'Testösszetétel hozzáadása';

  @override
  String get healthAddStages => 'Alvási fázisok hozzáadása';

  @override
  String get healthEnterTotal => 'Összmennyiség megadása';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Ez az időpont a jövőben van.';

  @override
  String get healthWaterTotal => 'Napi összmennyiség';

  @override
  String get healthFastLength => 'Időtartam';

  @override
  String get healthOrderUnsavedTitle => 'Elveti az új sorrendet?';

  @override
  String get healthOrderUnsavedMessage => 'Még nem mentette.';

  @override
  String get healthLogTitle => 'Mit szeretne rögzíteni?';

  @override
  String get healthLogEntry => 'Bejegyzés hozzáadása';

  @override
  String healthLogMetric(String metric) {
    return 'Rögzítés: $metric';
  }

  @override
  String get healthEditEntry => 'Bejegyzés szerkesztése';

  @override
  String get healthDeleteEntry => 'Bejegyzés törlése';

  @override
  String get healthDeleteTitle => 'Törli ezt a bejegyzést?';

  @override
  String get healthDeleteMessage =>
      'Törlődik a kiszolgálójáról. Ez nem vonható vissza.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Törlődik a kiszolgálójáról, de a következő forrásból nem: $source. Ez nem vonható vissza.';
  }

  @override
  String get healthDelete => 'Törlés';

  @override
  String get healthDay => 'Nap';

  @override
  String get healthWokeUpOn => 'Ébredés napja';

  @override
  String get healthEmptyMessage =>
      'Adja hozzá az első bejegyzését, vagy importálja, ami már megvan a telefonján.';

  @override
  String healthSaveValue(String value) {
    return '$value mentése';
  }

  @override
  String get healthFieldRequired => 'Adjon meg egy értéket.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Adjon meg egy értéket ebben a tartományban: $lowest–$highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Saját bejegyzésként kerül mentésre. Az Endurain ezután ezt használja a következő forrás helyett: $source. Kivéve, ha a források sorrendjében ez áll az első helyen: $source.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Eddig $value, forrás: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Testvíz';

  @override
  String get healthMuscleMass => 'Izomtömeg';

  @override
  String get healthBoneMass => 'Csonttömeg';

  @override
  String get healthFellAsleep => 'Elalvás';

  @override
  String get healthWokeUp => 'Ébredés';

  @override
  String get healthTimeAsleep => 'Alvásidő';

  @override
  String get healthHours => 'Óra';

  @override
  String get healthMinutes => 'Perc';

  @override
  String get healthSleepTooLong => 'Ez hosszabb, mint az éjszaka.';

  @override
  String get healthStagesTooLong =>
      'A mély, a könnyű és a REM-alvás együtt több, mint az alvásidő.';

  @override
  String get healthNotSet => 'Nincs megadva';

  @override
  String get healthDateTime => 'Dátum és idő';

  @override
  String get healthStoolType => 'Bristol-féle széklettípus';

  @override
  String get healthBristol1 => '1. Különálló kemény rögök';

  @override
  String get healthBristol2 => '2. Rögös, kolbász alakú';

  @override
  String get healthBristol3 => '3. Repedezett, kolbász alakú';

  @override
  String get healthBristol4 => '4. Sima, puha, kolbász alakú';

  @override
  String get healthBristol5 => '5. Puha darabok éles szélekkel';

  @override
  String get healthBristol6 => '6. Pépes, rongyos szélű';

  @override
  String get healthBristol7 => '7. Folyékony';

  @override
  String get healthStoolColor => 'Szín';

  @override
  String get healthNotes => 'Jegyzetek';

  @override
  String get healthStartFast => 'Böjt indítása';

  @override
  String get healthEditFast => 'Böjt szerkesztése';

  @override
  String get healthFastType => 'Böjt típusa';

  @override
  String get healthFastStart => 'Kezdet';

  @override
  String get healthFastEnd => 'Vég';

  @override
  String get healthFastResult => 'Eredmény';

  @override
  String get healthFastEndBeforeStart => 'A végnek a kezdet után kell lennie.';

  @override
  String get healthCompleteFast => 'Böjt befejezése';

  @override
  String get healthBreakFast => 'Korai befejezés';

  @override
  String get healthBreakFastTitle => 'Idő előtt befejezi ezt a böjtöt?';

  @override
  String get healthBreakFastMessage =>
      'Most véget ér, és megszakítottként kerül mentésre.';

  @override
  String get healthCancelFast => 'Böjt elvetése';

  @override
  String get healthCancelFastTitle => 'Elveti ezt a böjtöt?';

  @override
  String get healthCancelFastMessage =>
      'Most véget ér, és töröltként kerül mentésre.';

  @override
  String get healthKeepFasting => 'Böjtölés folytatása';

  @override
  String get healthSetTarget => 'Cél beállítása';

  @override
  String healthTargetTitle(String metric) {
    return 'Cél: $metric';
  }

  @override
  String get healthTargetPerDay => 'Naponta';

  @override
  String get healthTargetHint => 'Hagyja üresen, ha nem szeretne célt.';

  @override
  String get healthUsed => 'Használt';

  @override
  String get healthDaySourcesNote =>
      'Az Endurain a sorrendjében az első olyan forrást használja, amelynek van értéke.';

  @override
  String get healthChangeOrder => 'Források sorrendjének módosítása';

  @override
  String get healthSources => 'Források';

  @override
  String get healthSourcesSubtitle =>
      'Honnan származnak az adatai, és melyik az elsődleges';

  @override
  String get healthSourcesOrderNote =>
      'Ha egy naphoz több érték tartozik, a lista első olyan forrása számít, amelynek van értéke. Ez a korábbi napokra is érvényes.';

  @override
  String get healthSaveOrder => 'Sorrend mentése';

  @override
  String get healthOrderSaved => 'Sorrend mentve.';

  @override
  String get healthYourSources => 'Az Ön forrásai';

  @override
  String healthSourceSince(String date) {
    return 'Első megjelenés: $date';
  }

  @override
  String get healthRenameSource => 'Forrás átnevezése';

  @override
  String get healthSourceName => 'Név';

  @override
  String get healthSourceNameHint =>
      'Hagyja üresen az alkalmazás saját nevének használatához.';

  @override
  String get sensorsTitle => 'Érzékelők';

  @override
  String get sensorsSettingsSubtitle => 'Pulzusmérők és más külső érzékelők';

  @override
  String get sensorsHeartRateSection => 'Pulzus';

  @override
  String get sensorsHeartRateHelp =>
      'Párosítson egy Bluetooth-pulzusmérőt, hogy élőben lássa a pulzusát.';

  @override
  String get sensorsBluetoothOff =>
      'A Bluetooth ki van kapcsolva. Kapcsolja be egy érzékelő csatlakoztatásához.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Engedélyezze a Bluetooth-hozzáférést egy érzékelő csatlakoztatásához.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Ez az eszköz nem támogatja a Bluetooth Low Energy-t.';

  @override
  String get sensorsScan => 'Érzékelők keresése';

  @override
  String get sensorsScanning => 'Keresés…';

  @override
  String get sensorsStopScan => 'Leállítás';

  @override
  String get sensorsNoDevices => 'Még nem található pulzusérzékelő.';

  @override
  String get sensorsAvailableSection => 'Elérhető érzékelők';

  @override
  String get sensorsSavedSection => 'Mentett érzékelő';

  @override
  String get sensorsConnect => 'Csatlakozás';

  @override
  String get sensorsConnecting => 'Csatlakozás…';

  @override
  String get sensorsConnected => 'Csatlakoztatva';

  @override
  String get sensorsDisconnect => 'Leválasztás';

  @override
  String get sensorsForget => 'Elfelejtés';

  @override
  String get sensorsConnectionFailed =>
      'A csatlakozás sikertelen. Próbálja újra.';

  @override
  String get sensorsPermissionRequired =>
      'Az érzékelők kereséséhez Bluetooth-engedély szükséges.';

  @override
  String get sensorsUnknownDevice => 'Ismeretlen érzékelő';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Teljesítmény';

  @override
  String get sensorsPowerHelp =>
      'Párosítson egy Bluetooth-teljesítménymérőt, hogy élőben lássa a teljesítményét.';

  @override
  String get sensorsNoPowerDevices => 'Még nem található teljesítménymérő.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Pedálütem';

  @override
  String get sensorsCadenceHelp =>
      'Párosítson egy Bluetooth-pedálütem-érzékelőt, hogy élőben lássa a pedálütemét.';

  @override
  String get sensorsNoCadenceDevices => 'Még nem található pedálütem-érzékelő.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Távoli összeomlásjelentés';

  @override
  String get diagnosticsRemoteEnable => 'Összeomlásjelentések küldése';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Összeomlás- és hibajelentések küldése egy diagnosztikai kiszolgálóra. Ez független a helyi diagnosztikától; bekapcsolhatja mindkettőt, az egyiket vagy egyiket sem.';

  @override
  String get diagnosticsRemoteActive =>
      'Összeomlásjelentések küldése folyamatban';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'A távoli összeomlásjelentés nem érhető el ebben a verzióban.';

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
    return '$hours ó $minutes p';
  }

  @override
  String durationHours(String hours) {
    return '$hours ó';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes p';
  }

  @override
  String get unitsTitle => 'Mértékegységek';

  @override
  String get unitsSubtitle =>
      'Távolság, sebesség, szintemelkedés és testsúly egységei';

  @override
  String get unitsSystemDefault => 'Az eszköz régiója szerint';

  @override
  String get unitsMetric => 'Metrikus (km, kg)';

  @override
  String get unitsImperial => 'Angolszász (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'A kiszolgáló nem biztonságos kapcsolatra próbált átirányítani. A kérést letiltottuk a hitelesítő adatai védelme érdekében.';

  @override
  String get errorTooManyRedirects =>
      'A kiszolgáló túl sokszor irányított át. Ellenőrizze a kiszolgáló címét.';

  @override
  String get audioAnnouncementsTitle => 'Hangos bejelentések';

  @override
  String get audioAnnouncementsSubtitle =>
      'Hangos frissítések a távolságról, időről, tempóról vagy sebességről';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Tevékenység haladásának bejelentése';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Felolvassa a távolságot, időt, tempót vagy sebességet felvétel közben';

  @override
  String get audioAnnouncementsDuckSwitch => 'Más hang halkítása beszéd közben';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Ideiglenesen halkítja a többi hangot minden bejelentés alatt';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Bemondás ezeknél a tevékenységeknél';

  @override
  String get audioAnnouncementsByDistance => 'Távolság';

  @override
  String get audioAnnouncementsByTime => 'Idő';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Minden $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return '$minutes percenként';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Időköz csökkentése';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Időköz növelése';

  @override
  String get audioAnnouncementsPreview => 'Minta lejátszása';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'A bemondás mintája nem érhető el ezen az eszközön';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'A módosítások a következő rögzítéstől lépnek életbe.';

  @override
  String get recordingViewStats => 'Statisztika';

  @override
  String get activitySplitCurrent => 'Aktuális szakasz';

  @override
  String get activitySplitLast => 'Utolsó szakasz';

  @override
  String get activityLap => 'Kör';

  @override
  String activityLapNumber(int number) {
    return '$number. kör';
  }

  @override
  String get activityLapLast => 'Utolsó kör';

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
  String get activityLapsHeading => 'Körök';

  @override
  String get recordingScreenSettingsTitle => 'Rögzítési képernyő';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Mit mutat a rögzítés indításkor';

  @override
  String get recordingScreenSettingsDescription =>
      'Válassza ki a nézetet, amellyel egy új rögzítés indul. Bármikor válthat a statisztika és a térkép között; a váltás nem módosítja ezt a beállítást.';

  @override
  String get splitSettingsTitle => 'Szakaszok';

  @override
  String get splitSettingsSubtitle => 'A szakasz hossza tevékenységenként';

  @override
  String get splitSettingsDescription =>
      'A szakaszok rögzítés közben jelennek meg, a bemondások pedig minden szakasz végén hangzanak el.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Kedvenc tevékenységek';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Az elsőként megjelenő tevékenységek';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Ez a négy tevékenység jelenik meg elsőként, amikor tevékenységet választ, az alkalmazásban és az óráján. A többi a További tevékenységek alatt található.';

  @override
  String favoriteActivitiesSlot(int position) {
    return '$position. kedvenc';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'A bemondások minden szakasz végén hangzanak el. A szakasz hosszát a Szakaszok oldalon állíthatja be.';

  @override
  String get recordingViewMap => 'Térkép';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Távolság $distance. Idő $duration. Kör: $lapMetric. Összesen: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Nincs tempó';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value kilométerenként';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value mérföldenként';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return '$lap. kör. Idő $duration. Távolság $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Az egészségadatai importálásához jelentkezzen be újra.';

  @override
  String get errorHealthDataImportFailed =>
      'Az egészségadatait nem sikerült importálni. Próbálja újra.';

  @override
  String get errorHealthDataRefused =>
      'A kiszolgáló nem fogadta el ezt az értéket.';

  @override
  String get errorHealthDataSourceLimit =>
      'A fiókjában már annyi alkalmazásból vannak egészségadatok, amennyit a kiszolgáló legfeljebb elfogad. Új alkalmazás adatai nem importálhatók.';

  @override
  String get healthDataTitle => 'Napi egészségadatok';

  @override
  String get healthDataSettingsSubtitle =>
      'Lépések, alvás, testsúly és víz importálása';

  @override
  String healthDataSetupIntro(String store) {
    return 'Válassza ki, mit olvashat az Endurain innen: $store, és mit küldhet el a kiszolgálójára. Semmi sem kerül elküldésre, amíg el nem indít egy importálást, vagy be nem kapcsolja az automatikus importálást.';
  }

  @override
  String get healthDataTotalPerDay => 'Napi összesen';

  @override
  String get healthDataSleepAndRecovery => 'Alvás és regeneráció';

  @override
  String get healthDataSleepDescription =>
      'Fázisok, pulzusszám, nyugalmi pulzus, HRV, véroxigén, légzés és bőrhőmérséklet az éjszaka során';

  @override
  String get healthDataWeightDescription => 'Testzsírral együtt, ha van mérés';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Testzsírral és testvízzel együtt, ha van mérés';

  @override
  String get healthDataHowFarBack => 'Meddig visszamenőleg';

  @override
  String get healthDataRange90Days => 'Utolsó 90 nap';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Az adatok ide kerülnek: $server. Az Endurain itt soha nem módosítja a(z) $store adatait.';
  }

  @override
  String get healthDataContinue => 'Tovább';

  @override
  String get healthDataAutoSubtitle =>
      'Az alkalmazás megnyitásakor és, ha engedélyezett, a háttérben';

  @override
  String get healthDataWhatToImport => 'Importálandó adatok';

  @override
  String get healthDataNothingSelected => 'Nincs semmi kijelölve';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nap lépésadattal',
      one: 'Nap lépésadattal',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Éjszaka alvásadattal',
      one: 'Éjszaka alvásadattal',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Testsúlymérés',
      one: 'Testsúlymérés',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nap vízadattal',
      one: 'Nap vízadattal',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Még nincs importálva';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted lépés',
      one: '$formatted lépés',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration alvás';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume víz';
  }

  @override
  String get healthDataImport => 'Importálás';

  @override
  String healthDataImportFrom(String store) {
    return 'Importálás innen: $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nap importálása',
      one: '$count nap importálása',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importálás: $done/$total nap';
  }

  @override
  String get healthDataStop => 'Leállítás';

  @override
  String get healthDataStopping => 'Leállítás folyamatban…';

  @override
  String get healthDataUpToDate => 'Naprakész';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Legutóbbi importálás: $dateTime';
  }

  @override
  String get healthDataNotFinished =>
      'A legutóbbi importálás nem fejeződött be';

  @override
  String get healthDataNoneFound =>
      'Ezekre a napokra nem található egészségadat.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Lehet, hogy az Endurain hozzáférése ki van kapcsolva. Az iOS ezt nem árulja el az alkalmazásoknak.';

  @override
  String get healthDataHowToChangeIos =>
      'Nyissa meg az Egészség alkalmazást, koppintson a profilképére, majd az Alkalmazások és szolgáltatások elemre, és válassza az Enduraint. Kapcsolja be az importálni kívánt adatokat.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Nincs engedélyezve a Health Connectben: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'A Health Connect csak akkor osztja meg a régebbi napokat, ha engedélyezi a „Hozzáférés a korábbi adatokhoz” lehetőséget.';

  @override
  String get healthDataHistoryLimitIos =>
      'A régebbi napok nem jelennek meg, mert az Endurain csak a legutóbbi Egészség-előzményeit olvashatja. Az importálásukhoz nyissa meg az Egészség alkalmazást, koppintson a profilképére, majd az Alkalmazások és szolgáltatások elemre, válassza az Enduraint, és engedélyezze számára a teljes előzmények olvasását.';

  @override
  String healthDataServerLimit(String date) {
    return 'A kiszolgálója $date napjától fogad egészségadatokat.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Napok $date óta. Az importálás a teljes időszakra kiterjed.';
  }

  @override
  String get healthDataImportedEmpty => 'Még semmi sincs importálva.';

  @override
  String get healthDataInstallDescription =>
      'Az egészségadatok importálásához a Health Connect szükséges. A folytatáshoz telepítse vagy frissítse.';

  @override
  String get healthDataSignInTitle => 'Az importáláshoz jelentkezzen be újra';

  @override
  String get healthDataSignInMessage =>
      'A kiszolgálójának tudnia kell, melyik alkalmazás küldi ezeket az adatokat. Ön még azelőtt jelentkezett be, hogy az Endurain ezt közölte volna vele.';

  @override
  String get healthDataSignInKeepsData =>
      'A felvételei és a beállításai ezen a telefonon maradnak.';

  @override
  String get healthDataSignInButton => 'Bejelentkezés újra';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Bőrhőmérséklet-változás';
}
