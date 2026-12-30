// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get error => 'Fehler';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get save => 'Speichern';

  @override
  String get back => 'Zurück';

  @override
  String get requiredField => 'Dieses Feld ist erforderlich';

  @override
  String get invalidUrl => 'Bitte gib eine gültige URL ein';

  @override
  String get errorActivityUploadFailed =>
      'Aktivität konnte nicht hochgeladen werden';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Aktivität konnte nicht hochgeladen werden: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Das Dateiformat wird nicht unterstützt';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Die Datei ist beschädigt oder konnte nicht gelesen werden';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'In der Datei wurden keine Aktivitäten gefunden';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Beim Importieren der Aktivität ist ein Fehler aufgetreten. Bitte erneut versuchen.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Der Aktivitätsanbieter ist derzeit nicht verfügbar. Bitte später erneut versuchen.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Der Aktivitäts-Upload ist noch nicht konfiguriert';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Die temporäre Aktivitätsdatei konnte nicht gelöscht werden';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Die Datei für den Aktivitäts-Upload konnte nicht vorbereitet werden';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Diese lokale Aktivität konnte nicht gefunden werden';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Die lokale Aktivität konnte nicht gelöscht werden';

  @override
  String get errorLocalDataDeleteFailed =>
      'Abgemeldet, aber einige lokale Daten konnten nicht gelöscht werden';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Beende oder verwirf die aktuelle Aufzeichnung, bevor du lokale Daten löschst';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Diese Daten wurden von einer neueren Version von Endurain gespeichert. Aktualisiere die App, um sie zu öffnen.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Dieses Konto wird bereits gelöscht';

  @override
  String get errorAccountDeletionFailed =>
      'Das Konto konnte nicht gelöscht werden. Versuche es erneut';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Du bist der einzige Administrator dieses Servers. Mache einen anderen Benutzer zum Administrator, bevor du dein Konto löschst';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Deine Kontodaten konnten nicht geladen werden. Versuche es erneut';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Das Passwort oder der Code ist falsch';

  @override
  String get errorActivityLocalGpxMissing =>
      'Die lokale Aktivitätsdatei ist nicht verfügbar';

  @override
  String get errorActivityLocalLoadFailed =>
      'Lokale Aktivitäten konnten nicht geladen werden';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Diese Aktivität konnte nicht gespeichert werden';

  @override
  String get errorActivityLocalSaveFailed =>
      'Die Aktivität konnte nicht lokal gespeichert werden';

  @override
  String get errorFetchProvidersFailed =>
      'Anmeldeanbieter konnten nicht geladen werden';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Anmeldeanbieter konnten nicht geladen werden: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Servereinstellungen konnten nicht geladen werden';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Servereinstellungen konnten nicht geladen werden: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Das Training konnte nicht in eine Aktivitätsdatei konvertiert werden';

  @override
  String get errorHealthImportFailed =>
      'Das Training konnte nicht importiert werden';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Training konnte nicht importiert werden: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Der Zugriff auf Gesundheitsdaten wurde verweigert';

  @override
  String get errorHealthUnavailable =>
      'Gesundheitsdaten sind auf diesem Gerät nicht verfügbar';

  @override
  String get errorHealthReadFailed =>
      'Gesundheitsdaten konnten nicht gelesen werden';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Deine Gesundheitsdaten konnten nicht geladen werden. Bitte versuche es erneut.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Deine Änderung konnte nicht gespeichert werden. Bitte versuche es erneut.';

  @override
  String get errorHealthEntryChanged =>
      'Das wurde inzwischen an anderer Stelle geändert. Prüfe es und speichere erneut.';

  @override
  String get errorHealthEntryExists =>
      'Für diesen Tag hast du bereits einen eigenen Eintrag. Speichere erneut, um ihn zu ändern.';

  @override
  String get errorHealthEntryInvalid =>
      'Der Server hat diese Werte nicht angenommen. Prüfe sie und versuche es erneut.';

  @override
  String get errorHealthFastOverlaps =>
      'Diese Fastenphase überschneidet sich mit einer anderen, oder eine andere läuft noch.';

  @override
  String get errorHealthSaveFailed =>
      'Das Training konnte nicht in Gesundheit gesichert werden';

  @override
  String get errorLoginError => 'Anmeldung nicht möglich';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Anmeldung nicht möglich: $details';
  }

  @override
  String get errorLoginFailed => 'Anmeldung fehlgeschlagen';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Anmeldung fehlgeschlagen: $details';
  }

  @override
  String get errorMfaVerificationError =>
      'MFA-Code konnte nicht überprüft werden';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'MFA-Code konnte nicht überprüft werden: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA-Überprüfung fehlgeschlagen';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA-Überprüfung fehlgeschlagen: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Vom Server wurde keine Sitzungs-ID empfangen';

  @override
  String get errorMfaSessionMissing =>
      'Deine Anmeldesitzung ist verloren gegangen. Bitte melde dich erneut an.';

  @override
  String get errorSsoCallbackFailed =>
      'Die Anmeldung per Single Sign-on konnte nicht abgeschlossen werden. Bitte versuche es erneut.';

  @override
  String get errorNotAuthenticated => 'Du bist nicht angemeldet';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Der Anmelde-Verifier wurde nicht gefunden. Bitte starte die Anmeldung erneut.';

  @override
  String get errorServerUrlNotConfigured => 'Server-URL ist nicht konfiguriert';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Dieser Server erfordert eine sichere (HTTPS-)Verbindung';

  @override
  String get errorSessionExpired =>
      'Deine Sitzung ist abgelaufen. Bitte melde dich erneut an.';

  @override
  String get errorSsoTokenExchangeError =>
      'SSO-Anmeldung konnte nicht abgeschlossen werden';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'SSO-Anmeldung konnte nicht abgeschlossen werden: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Token-Austausch fehlgeschlagen';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Token-Austausch fehlgeschlagen: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Zeitüberschreitung der Anfrage. Überprüfe deine Verbindung und versuche es erneut.';

  @override
  String get errorNetworkUnavailable =>
      'Server nicht erreichbar. Überprüfe deine Verbindung und die Serveradresse';

  @override
  String get errorSecureConnectionFailed =>
      'Keine sichere Verbindung zum Server möglich. Überprüfe, ob sein Zertifikat gültig ist und von diesem Gerät als vertrauenswürdig eingestuft wird und ob Datum und Uhrzeit des Geräts stimmen.';

  @override
  String get errorServerUpgradeInProgress =>
      'Der Server wird gerade aktualisiert. Versuche es später erneut.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Dieser Server verwendet eine ältere Endurain-Version. Die App benötigt Endurain $minimumVersion oder neuer.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Löschen aus dem sicheren Speicher nicht möglich. Der Gerätespeicher ist möglicherweise nicht verfügbar.';

  @override
  String get errorSecureStorageReadFailed =>
      'Lesen aus dem sicheren Speicher nicht möglich. Der Gerätespeicher ist möglicherweise nicht verfügbar.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Schreiben in den sicheren Speicher nicht möglich. Der Gerätespeicher ist möglicherweise nicht verfügbar.';

  @override
  String get errorSettingSaveFailed =>
      'Diese Einstellung konnte nicht gespeichert werden';

  @override
  String get errorUnexpectedResponseFormat =>
      'Der Server hat eine unerwartete Antwort zurückgegeben';

  @override
  String get errorUnsupportedHttpMethod => 'Nicht unterstützte HTTP-Methode';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Nicht unterstützte HTTP-Methode: $details';
  }

  @override
  String get errorSignUpFailed => 'Das Konto konnte nicht erstellt werden';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Das Konto konnte nicht erstellt werden: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Die Bestätigungs-E-Mail konnte nicht erneut gesendet werden. Versuche es später noch einmal.';

  @override
  String get errorSignUpUsernameTaken =>
      'Dieser Benutzername ist bereits vergeben';

  @override
  String get errorSignUpDisabled => 'Dieser Server nimmt keine neuen Konten an';

  @override
  String get errorSignUpStepUnsupported =>
      'Der Server hat die Registrierung mit einem Schritt beantwortet, den diese App-Version nicht unterstützt. Aktualisiere die App und versuche es erneut.';

  @override
  String get errorLoginInvalidCredentials =>
      'Benutzername oder Passwort ist falsch. Wenn du dich gerade registriert hast, wartet dein Konto vielleicht noch auf die Bestätigung der E-Mail-Adresse oder die Freigabe durch einen Administrator.';

  @override
  String get loginTitle => 'Anmeldung';

  @override
  String get login => 'Anmelden';

  @override
  String get logout => 'Abmelden';

  @override
  String get logoutConfirmTitle => 'Abmelden';

  @override
  String get logoutConfirmMessage => 'Möchtest du dich wirklich abmelden?';

  @override
  String get legacyDataTitle => 'Aktivitäten von vor dem Server-Update';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Auf diesem Gerät sind Aktivitäten für ein Konto auf diesem Server gespeichert, die vor dem Update des Servers aufgezeichnet wurden. Gehören sie dir, $username? Wenn ja, werden die noch wartenden in dein Konto hochgeladen.';
  }

  @override
  String get legacyDataMessage =>
      'Auf diesem Gerät sind Aktivitäten für ein Konto auf diesem Server gespeichert, die vor dem Update des Servers aufgezeichnet wurden. Gehören sie zu dem Konto, mit dem du dich gerade angemeldet hast? Wenn ja, werden die noch wartenden dorthin hochgeladen.';

  @override
  String get legacyDataConfirm => 'Sie gehören mir';

  @override
  String get legacyDataDecline => 'Nicht meine';

  @override
  String get errorActivityUploadLimit =>
      'Auf dem Server laufen zu viele deiner Uploads. Die App versucht es später erneut.';

  @override
  String get errorPasswordChangeFailed =>
      'Das Passwort konnte nicht geändert werden';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Das Passwort konnte nicht geändert werden: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Der Server verlangt einen Anmeldeschritt, den diese App-Version nicht unterstützt. Aktualisiere die App und versuche es erneut.';

  @override
  String get errorSsoEmailMissing =>
      'Dein Identitätsanbieter hat keine E-Mail-Adresse übermittelt, die zum Anlegen deines Kontos nötig ist.';

  @override
  String get errorSsoEmailUnverified =>
      'Dein Identitätsanbieter hat deine E-Mail-Adresse nicht bestätigt. Bestätige sie dort und versuche es erneut.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Zu dieser Anmeldung passt kein Konto, und dieser Server legt Konten nicht automatisch an. Frag deinen Administrator.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Diese E-Mail-Adresse wird bereits von einem Konto verwendet, aber dieser Anbieter kann sich nicht daran anmelden. Melde dich anders an oder frag deinen Administrator.';

  @override
  String get errorSsoApprovalPending =>
      'Dein Konto wartet auf die Freigabe durch einen Administrator.';

  @override
  String get errorSsoAccountDisabled =>
      'Dieses Konto ist deaktiviert. Wende dich an deinen Administrator.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Dieser Server erlaubt keine Single-Sign-on-Anmeldung aus dieser App. Bitte deinen Administrator, com.endurain.endurain:/auth/sso/callback zu ALLOWED_REDIRECT_URIS hinzuzufügen.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Dein Administrator verlangt eine Zwei-Faktor-Bestätigung. Richte sie in der Endurain-Web-App ein und versuche es erneut.';

  @override
  String get errorActivityFileTooLarge =>
      'Die Aktivitätsdatei ist für diesen Server zu groß';

  @override
  String get errorActivityUnsupportedFileType =>
      'Dieser Server akzeptiert diese Art von Aktivitätsdatei nicht';

  @override
  String get errorTooManyRequests =>
      'Zu viele Versuche. Warte einen Moment und versuche es erneut.';

  @override
  String get passwordChangeTitle => 'Neues Passwort wählen';

  @override
  String get passwordChangeMessage =>
      'Ein Administrator hat dein Passwort festgelegt. Wähle ein neues, um die Anmeldung abzuschließen.';

  @override
  String get newPassword => 'Neues Passwort';

  @override
  String get confirmNewPassword => 'Neues Passwort bestätigen';

  @override
  String get passwordsDoNotMatch => 'Die Passwörter stimmen nicht überein';

  @override
  String get changePassword => 'Passwort ändern';

  @override
  String get logoutServerFailedWarning =>
      'Abmeldung vom Server nicht möglich, aber lokal abgemeldet';

  @override
  String get logoutAndDeleteLocalData => 'Abmelden und lokale Daten löschen';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Auf diesem Gerät gespeicherte Aktivitäten, Routen, Gesundheitsimporte und Uhr-Sitzungen werden gelöscht, auch noch nicht hochgeladene Aktivitäten. Dies kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountWarning =>
      'Dadurch werden dein Endurain-Konto und alles, was der Server dafür speichert, dauerhaft gelöscht: Aktivitäten, Gesundheitsdaten, Ausrüstung und Einstellungen. Auch die auf diesem Gerät gespeicherten Aktivitäten und Gesundheitsimporte werden gelöscht.';

  @override
  String get deleteAccountInWebApp =>
      'Dein Konto meldet sich über einen Identitätsanbieter an, daher wird die Löschung mit einer neuen Anmeldung in der Endurain-Web-App bestätigt. Öffne die Web-App und lösche das Konto in den Sicherheitseinstellungen. Verwende danach hier „Abmelden und lokale Daten löschen“, um zu entfernen, was dieses Gerät speichert.';

  @override
  String get deleteAccountOpenWebApp => 'Web-App öffnen';

  @override
  String get deleteAccountConfirmTitle => 'Konto löschen?';

  @override
  String get deleteAccountConfirmMessage =>
      'Dein Konto und alle zugehörigen Daten werden dauerhaft gelöscht. Dies kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountDone => 'Dein Konto wurde gelöscht.';

  @override
  String get ssoBrowserLaunchFailed =>
      'SSO-Anmeldung konnte im Systembrowser nicht geöffnet werden';

  @override
  String ssoSignInWith(String provider) {
    return 'Anmelden mit $provider';
  }

  @override
  String get ssoOrDivider => 'ODER';

  @override
  String get next => 'Weiter';

  @override
  String get username => 'Benutzername';

  @override
  String get usernameHint => 'Gib deinen Benutzernamen ein';

  @override
  String get password => 'Passwort';

  @override
  String get passwordHint => 'Gib dein Passwort ein';

  @override
  String get showPassword => 'Passwort anzeigen';

  @override
  String get mfaTitle => 'Zwei-Faktor-Authentifizierung';

  @override
  String get mfaCode => 'MFA-Code';

  @override
  String get mfaCodeHint => '6-stelligen Code eingeben';

  @override
  String get mfaCodeRequired => 'Bitte gib den MFA-Code ein';

  @override
  String get mfaBackupCode => 'Backup-Code';

  @override
  String get mfaBackupCodeHint =>
      'Gib einen deiner 8-stelligen Backup-Codes ein';

  @override
  String get mfaUseBackupCode => 'Backup-Code verwenden';

  @override
  String get mfaUseAuthenticatorCode =>
      'Code aus der Authenticator-App verwenden';

  @override
  String get verify => 'Überprüfen';

  @override
  String get signUpLink => 'Noch kein Konto? Registrieren';

  @override
  String get signUpCreateAccount => 'Konto erstellen';

  @override
  String get signUpName => 'Name';

  @override
  String get signUpEmail => 'E-Mail';

  @override
  String get signUpConfirmPassword => 'Passwort bestätigen';

  @override
  String get signUpPasswordFromEmail =>
      'Dein Passwort wählst du über den Link, den wir dir per E-Mail schicken.';

  @override
  String get signUpInvalidUsername =>
      'Verwende nur die Buchstaben a–z ohne Akzente oder Umlaute, Ziffern, Punkte, Bindestriche und Unterstriche';

  @override
  String get signUpInvalidEmail => 'Gib eine gültige E-Mail-Adresse ein';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Verwende mindestens $min Zeichen';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Prüfe deine E-Mails. Öffne den Link, den wir an $email geschickt haben, um deine Adresse zu bestätigen und dein Passwort zu wählen.';
  }

  @override
  String get signUpAwaitApproval =>
      'Dein Konto wurde erstellt. Ein Administrator muss es freigeben, bevor du dich anmelden kannst.';

  @override
  String get signUpReady =>
      'Dein Konto wurde erstellt. Du kannst dich jetzt anmelden.';

  @override
  String get signUpBackToLogin => 'Zurück zur Anmeldung';

  @override
  String get signUpResendVerification => 'Bestätigungs-E-Mail erneut senden';

  @override
  String get signUpResendSent =>
      'Falls diese Adresse auf ihre Bestätigung wartet, ist eine neue E-Mail unterwegs.';

  @override
  String get activityDiscard => 'Verwerfen';

  @override
  String get activityDiscardConfirmMessage =>
      'Dadurch werden die aufgezeichneten Punkte dieser Aktivität gelöscht.';

  @override
  String get activityDiscardConfirmTitle => 'Aktivität verwerfen?';

  @override
  String get activityLocationPermissionDenied =>
      'Für die Aufzeichnung einer Aktivität ist die Standortberechtigung erforderlich.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Die Standortberechtigung ist blockiert. Öffne die Einstellungen, um den Standortzugriff zu erlauben.';

  @override
  String get activityLocationPrecisionRequired =>
      'Für die Aufzeichnung ist der genaue Standort erforderlich. Öffne die Einstellungen, um den genauen Standort zu erlauben.';

  @override
  String get activityLocationServiceDisabled =>
      'Die Standortdienste sind deaktiviert.';

  @override
  String get activityLocationStreamFailed =>
      'Die Standortaktualisierungen wurden unerwartet beendet.';

  @override
  String get activityGpxGenerationFailed =>
      'Die GPX-Datei der Aktivität konnte nicht erstellt werden.';

  @override
  String get activityLocalSaveFailed =>
      'Diese Aktivität konnte auf diesem Gerät nicht gespeichert werden.';

  @override
  String get activityOpenSettings => 'Einstellungen öffnen';

  @override
  String get activityPause => 'Pause';

  @override
  String get activityRecordingEmpty =>
      'Es wurden keine GPS-Punkte aufgezeichnet.';

  @override
  String get activityRecordingFailed => 'Aufzeichnung fehlgeschlagen.';

  @override
  String get activityResume => 'Fortsetzen';

  @override
  String get activityRetryUpload => 'Upload wiederholen';

  @override
  String get activityDone => 'Fertig';

  @override
  String get activityViewHistory => 'Verlauf anzeigen';

  @override
  String get activityDeleteLocal => 'Lokale Kopie löschen';

  @override
  String get activityExportFile => 'Aktivitätsdatei teilen';

  @override
  String get activityExportFileSubject => 'Endurain-Aktivität';

  @override
  String get activityDeleteLocalConfirmTitle => 'Lokale Aktivität löschen?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Dadurch werden der lokale Aktivitätseintrag und die Aktivitätsdatei von diesem Gerät entfernt.';

  @override
  String get activityStart => 'Start';

  @override
  String get activityTrackingNotificationTitle =>
      'Aktivität wird aufgezeichnet';

  @override
  String get activityTrackingNotificationText =>
      'Endurain zeichnet deinen Standort auf, um diese Aktivität aufzuzeichnen.';

  @override
  String get activityStatDistance => 'Distanz';

  @override
  String get activityStatDuration => 'Zeit';

  @override
  String get activityStatElapsedTime => 'Verstrichene Zeit';

  @override
  String get activityStatSpeed => 'Geschwindigkeit';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Max. Geschwindigkeit';

  @override
  String get activityStatElevationGain => 'Höhenmeter';

  @override
  String get activityStatHeartRate => 'Herzfrequenz';

  @override
  String get activityStatAvgHeartRate => 'Ø Herzfrequenz';

  @override
  String get activityStatPower => 'Leistung';

  @override
  String get activityStatAvgPower => 'Ø Leistung';

  @override
  String get activityStatCadence => 'Trittfrequenz';

  @override
  String get activityStatAvgCadence => 'Ø Trittfrequenz';

  @override
  String get activityStop => 'Stopp';

  @override
  String get activityStopAndSave => 'Stoppen und speichern';

  @override
  String get activityStopConfirmMessage =>
      'Wähle, ob du diese Aufzeichnung behalten oder verwerfen möchtest.';

  @override
  String get activityStopConfirmTitle => 'Aktivität beenden?';

  @override
  String get activityStopping => 'Wird gestoppt';

  @override
  String get activityTypeHike => 'Wanderung';

  @override
  String get activityTypeLabel => 'Aktivitätstyp';

  @override
  String get activityTypeOther => 'Sonstiges';

  @override
  String get activityTypeRide => 'Radfahren';

  @override
  String get activityTypeRun => 'Laufen';

  @override
  String get activityTypeWalk => 'Gehen';

  @override
  String get activityTypeTrailRun => 'Trailrunning';

  @override
  String get activityTypeTrackRun => 'Bahnlauf';

  @override
  String get activityTypeGravelRide => 'Gravelbike';

  @override
  String get activityTypeMtbRide => 'Mountainbike';

  @override
  String get activityTypeCommutingRide => 'Radpendeln';

  @override
  String get activityTypeEbikeRide => 'E-Bike';

  @override
  String get activityTypeEbikeMountainRide => 'E-Mountainbike';

  @override
  String get activityTypeSnowShoeing => 'Schneeschuhwandern';

  @override
  String get activityTypeSailing => 'Segeln';

  @override
  String get activityTypeRowing => 'Rudern';

  @override
  String get activityTypeKayaking => 'Kajakfahren';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up-Paddling';

  @override
  String get activityTypeSurf => 'Surfen';

  @override
  String get activityTypeWindsurf => 'Windsurfen';

  @override
  String get activityTypeOpenWaterSwimming => 'Freiwasserschwimmen';

  @override
  String get activityTypeAlpineSki => 'Skifahren';

  @override
  String get activityTypeNordicSki => 'Skilanglauf';

  @override
  String get activityTypeSnowboard => 'Snowboarden';

  @override
  String get activityTypeIceSkate => 'Eislaufen';

  @override
  String get activityTypeInlineSkating => 'Inlineskaten';

  @override
  String get activityTypeGroupRunning => 'Laufen';

  @override
  String get activityTypeGroupCycling => 'Radfahren';

  @override
  String get activityTypeGroupWalking => 'Gehen & Wandern';

  @override
  String get activityTypeGroupWater => 'Wassersport';

  @override
  String get activityTypeGroupWinter => 'Wintersport';

  @override
  String get activityTypeMore => 'Weitere Aktivitäten';

  @override
  String get activityUploadFailed => 'Upload fehlgeschlagen';

  @override
  String get activityUploadCleanupFailed =>
      'Hochgeladen, aber Bereinigung fehlgeschlagen';

  @override
  String get activityUploadReady => 'Bereit zum Hochladen';

  @override
  String get activityUploadAwaitingSignIn =>
      'Auf diesem Gerät gespeichert. Wird nach der Anmeldung hochgeladen.';

  @override
  String get activityUploaded => 'Hochgeladen';

  @override
  String get activityUploading => 'Wird hochgeladen';

  @override
  String get activityUploadStatusPending => 'Ausstehend';

  @override
  String get activityUploadStatusUploaded => 'Hochgeladen';

  @override
  String get activityUploadStatusFailed => 'Fehlgeschlagen';

  @override
  String get activityHistoryTitle => 'Aktivitätsverlauf';

  @override
  String get activityHistorySettingsSubtitle =>
      'Abgeschlossene Aktivitäten auf diesem Gerät gespeichert';

  @override
  String get activityRetainUploadedFiles =>
      'Hochgeladene Aktivitätsdateien behalten';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Speichert abgeschlossene Aktivitätsdateien nach dem Upload im privaten App-Speicher.';

  @override
  String get activityAutoPauseTitle => 'Automatische Pause';

  @override
  String get activityAutoPauseSubtitle =>
      'Pausiert automatisch, wenn du dich nicht mehr bewegst';

  @override
  String get activityAutoPauseToggleLabel => 'Automatisch pausieren';

  @override
  String get activityAutoPauseToggleDescription =>
      'Pausiert die Aufzeichnung, wenn du dich nicht mehr bewegst, und setzt sie fort, sobald du dich wieder bewegst.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Wähle, wie lange ohne Bewegung gewartet werden soll, bevor pausiert wird.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Die Wear OS-App nutzt diese Einstellung ebenfalls. Sie pausiert, sobald du stehen bleibst, ohne die Wartezeit. Die automatische Pause funktioniert nur bei Aktivitäten, die die Uhr unterstützt. Ein Training, das auf der Uhr schon läuft, behält die Einstellung, mit der es begonnen hat.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Die Apple Watch-App nutzt diese Einstellungen ebenfalls. Ein Training, das auf der Uhr schon läuft, behält die Einstellung, mit der es begonnen hat.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds Sekunden';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Herzfrequenz aus Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Zeichnet die Herzfrequenz von Geräten wie den AirPods Pro 3 auf. Der Start einer Aufzeichnung beendet dann ein laufendes Training in einer anderen App. Wird nicht genutzt, solange ein Bluetooth-Herzfrequenzsensor verbunden ist.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Herzfrequenz aus Apple Health nutzen?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Damit wird die Herzfrequenz von Geräten wie den AirPods Pro 3 aufgezeichnet. iOS erlaubt das nur, während in Endurain ein Training läuft. Das beendet ein laufendes Training in einer anderen App. Du kannst das später unter Einstellungen > Sensoren ändern.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Herzfrequenz nutzen';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Nicht nutzen';

  @override
  String get activityAutoPausedIndicator => 'Automatisch pausiert';

  @override
  String get activityPausedIndicator => 'Pausiert';

  @override
  String get activityLiveActivityStale =>
      'Öffne Endurain, um die Aufzeichnung fortzusetzen';

  @override
  String get startCountdownSettingsTitle => 'Start-Countdown';

  @override
  String get startCountdownSettingsSubtitle =>
      'Vor dem Aufzeichnen herunterzählen';

  @override
  String get startCountdownToggleLabel => 'Vor dem Start herunterzählen';

  @override
  String get startCountdownToggleDescription =>
      'Gibt dir Zeit, dein Handy wegzustecken, bevor die Aufzeichnung beginnt.';

  @override
  String get startCountdownDurationHelperText =>
      'Wähle, wie lange der Countdown dauert.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds Sekunden';
  }

  @override
  String get startCountdownVoiceLabel => 'Countdown ansagen';

  @override
  String get startCountdownVoiceDescription =>
      'Sagt die letzten Sekunden an und meldet, wenn die Aufzeichnung begonnen hat.';

  @override
  String get activityStartCountdownTitle => 'Aufzeichnung beginnt in';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Verbleibende Sekunden: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Jetzt starten';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Aufzeichnung gestartet';

  @override
  String get audioAnnouncementsAutoPaused => 'Aufzeichnung pausiert';

  @override
  String get audioAnnouncementsAutoResumed => 'Aufzeichnung fortgesetzt';

  @override
  String get activityHistoryEmpty =>
      'Keine abgeschlossenen Aktivitäten auf diesem Gerät gespeichert.';

  @override
  String get activityHistoryLoadFailed =>
      'Lokale Aktivitäten konnten nicht geladen werden.';

  @override
  String get activityHistoryRefresh => 'Aktualisieren';

  @override
  String get activityHistoryLocalActivities => 'Lokale Aktivitäten';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Dauer: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distanz: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Upload: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Mehr laden';

  @override
  String get activityHistoryDetailsTitle => 'Aktivitätsdetails';

  @override
  String get activityHistoryDetailsMissing =>
      'Diese lokale Aktivität ist nicht mehr verfügbar.';

  @override
  String get activityHistorySummary => 'Zusammenfassung';

  @override
  String get activityHistoryActions => 'Aktionen';

  @override
  String get activityHistoryType => 'Typ';

  @override
  String get activityHistoryStartedAt => 'Gestartet';

  @override
  String get activityHistoryEndedAt => 'Beendet';

  @override
  String get activityHistoryDurationLabel => 'Dauer';

  @override
  String get activityHistoryDistanceLabel => 'Distanz';

  @override
  String get activityHistoryAverageSpeed => 'Durchschnittsgeschwindigkeit';

  @override
  String get activityHistoryPointCount => 'GPS-Punkte';

  @override
  String get activityHistoryUploadStatusLabel => 'Upload';

  @override
  String get activityHistoryFileStatus => 'Aktivitätsdatei';

  @override
  String get activityRouteMapSemanticsLabel => 'Karte der Route der Aktivität';

  @override
  String get activityHistoryFileAvailable => 'Auf diesem Gerät gespeichert';

  @override
  String get activityHistoryFileMissing => 'Auf diesem Gerät nicht verfügbar';

  @override
  String get recordTab => 'Aufzeichnen';

  @override
  String get myLocation => 'Mein Standort';

  @override
  String get mapSemanticsLabel =>
      'Karte mit deinem Standort und der aufgezeichneten Route';

  @override
  String get settingsTab => 'Einstellungen';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® ist eine eingetragene Marke von João Vitória Silva';

  @override
  String get settingsScreen => 'Einstellungen';

  @override
  String get settingsSectionAccount => 'Konto';

  @override
  String get settingsSectionGeneral => 'Allgemein';

  @override
  String get settingsSectionRecording => 'Aufzeichnung';

  @override
  String get settingsSectionDevices => 'Geräte & Integrationen';

  @override
  String get settingsSectionData => 'Daten';

  @override
  String get settingsSectionPrivacySupport => 'Datenschutz & Support';

  @override
  String get deviceAccessTitle => 'Gerätezugriff';

  @override
  String get deviceAccessSubtitle =>
      'Zugriff auf Standort und Gesundheitsdaten verwalten';

  @override
  String get deviceAccessLocationSection => 'Standort';

  @override
  String get deviceAccessHealthSection => 'Gesundheitsdaten';

  @override
  String get deviceAccessLocationTitle => 'Standortzugriff';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Bluetooth-Zugriff';

  @override
  String get deviceAccessBluetoothAllowed => 'Erlaubt';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth ist ausgeschaltet';

  @override
  String get deviceAccessBluetoothBlocked =>
      'In den Systemeinstellungen blockiert';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Nicht erlaubt';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Auf diesem Gerät nicht verfügbar';

  @override
  String get deviceAccessChecking => 'Zugriff wird überprüft…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Ortungsdienste sind deaktiviert';

  @override
  String get deviceAccessLocationAlways => 'Immer erlaubt';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Während der Nutzung der App erlaubt';

  @override
  String get deviceAccessLocationApproximate =>
      'Erlaubt, nur ungefährer Standort';

  @override
  String get deviceAccessLocationBlocked =>
      'In den Systemeinstellungen blockiert';

  @override
  String get deviceAccessLocationNotAllowed => 'Nicht erlaubt';

  @override
  String get deviceAccessHealthUnavailable =>
      'Auf diesem Gerät nicht verfügbar';

  @override
  String get deviceAccessHealthRequired => 'Health Connect ist erforderlich';

  @override
  String get deviceAccessHealthSetUp =>
      'Zugriff auf Gesundheitsdaten eingerichtet';

  @override
  String get deviceAccessHealthNeedsAttention =>
      'Zugriff muss überprüft werden';

  @override
  String get deviceAccessHealthNotAllowed => 'Nicht erlaubt';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystemDefault => 'Systemstandard';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Anmelden';

  @override
  String get signInConnectServerSubtitle =>
      'Jetzt offline aufzeichnen und deine Aktivitäten später synchronisieren';

  @override
  String get serverSettingsTitle => 'Servereinstellungen';

  @override
  String connectedToServer(String server) {
    return 'Verbunden mit $server';
  }

  @override
  String get loggedIn => 'Angemeldet';

  @override
  String get serverNotSecure => 'Nicht sicher (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Dein Endurain-Server muss auf $minimumVersion oder neuer aktualisiert werden. Bis dahin bleiben Aktivitäten auf diesem Telefon und werden nach dem Update hochgeladen.';
  }

  @override
  String get serverSignInHintBanner =>
      'Aktivitäten werden auf diesem Telefon gespeichert. Melde dich bei deinem Endurain-Server an, um sie hochzuladen.';

  @override
  String get serverSignInHintDismiss => 'Ausblenden';

  @override
  String get notConfigured => 'Nicht konfiguriert';

  @override
  String get notLoggedIn => 'Nicht angemeldet';

  @override
  String get serverUrl => 'Server-URL';

  @override
  String get serverProtocol => 'Protokoll';

  @override
  String get serverUrlHint => 'beispiel.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Anmeldung bei $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Unsichere Verbindung';

  @override
  String get warnHttpServerUrlMessage =>
      'Diese Server-URL verwendet unverschlüsseltes HTTP. Deine Anmeldedaten und Daten werden unverschlüsselt übertragen. Fahre nur fort, wenn du das Risiko verstehst und akzeptierst.';

  @override
  String get warnHttpServerUrlConfirm => 'Trotzdem fortfahren';

  @override
  String get tileServerUrl => 'URL des Karten-Kachelservers';

  @override
  String get mapTilesSettingsTitle => 'Kartenkacheln';

  @override
  String get mapTilesSettingsSubtitle => 'Kachelserver zum Zeichnen der Karten';

  @override
  String get mapTilesSettingsNote =>
      'Gilt, solange du mit diesem Server verbunden bist. Bei erneuter Anmeldung wird sie durch die Kacheleinstellung deines Servers ersetzt, sofern er eine hat.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Die Einstellung für Kartenkacheln konnte nicht geladen werden.';

  @override
  String get tryAgain => 'Erneut versuchen';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Anderer Kachelserver-Host';

  @override
  String get tileServerHostWarningMessage =>
      'Der Host des Kachelservers unterscheidet sich von deinem Endurain-Server-Host. Die Kacheln werden von einem Drittanbieter-Server geladen. Möchtest du fortfahren?';

  @override
  String get savedSuccessfully => 'Einstellungen erfolgreich gespeichert';

  @override
  String get diagnostics => 'Diagnose';

  @override
  String get diagnosticsSubtitle => 'Lokaler Absturzkontext';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get privacyPolicySubtitle => 'So geht Endurain mit deinen Daten um';

  @override
  String get openLinkFailed => 'Der Link konnte nicht geöffnet werden';

  @override
  String get diagnosticsTitle => 'Diagnose';

  @override
  String get diagnosticsCollection => 'Erfassung';

  @override
  String get diagnosticsEnable => 'Diagnose erfassen';

  @override
  String get diagnosticsEnableSubtitle =>
      'Aktuelle App-Ereignisse und Fehler auf diesem Gerät speichern';

  @override
  String get diagnosticsDisabled =>
      'Die Diagnoseerfassung ist deaktiviert. Aktiviere sie, um App-Ereignisse und Fehler auf diesem Gerät zu erfassen.';

  @override
  String get diagnosticsEmpty => 'Es wurden noch keine Diagnosedaten erfasst.';

  @override
  String get diagnosticsCopy => 'Kopieren';

  @override
  String get diagnosticsCopied => 'Diagnose kopiert';

  @override
  String get diagnosticsClear => 'Löschen';

  @override
  String get diagnosticsCleared => 'Diagnose gelöscht';

  @override
  String get diagnosticsSummary => 'Zusammenfassung';

  @override
  String get diagnosticsLastUpdated => 'Zuletzt aktualisiert';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Ereignisse: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Fehler: $count';
  }

  @override
  String get diagnosticsEvents => 'Ereignisse';

  @override
  String get diagnosticsNoEvents => 'Keine Ereignisse erfasst';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Ereignis: $event';
  }

  @override
  String get diagnosticsErrors => 'Fehler';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Fehler: $type';
  }

  @override
  String get diagnosticsActions => 'Aktionen';

  @override
  String get diagnosticsRawReport => 'Rohbericht';

  @override
  String get healthSyncSettingsTitle => 'Gesundheitssynchronisierung';

  @override
  String get healthSyncSettingsSubtitle =>
      'Trainings aus deiner Gesundheitsplattform importieren';

  @override
  String get healthSyncScreenTitle => 'Gesundheitssynchronisierung';

  @override
  String get healthAccessScreenTitle => 'Zugriff auf Gesundheitsdaten';

  @override
  String get healthAccessSettingsSubtitle =>
      'Aufzeichnungen sichern und Trainings importieren';

  @override
  String get healthAccessSaveSection => 'Sichern';

  @override
  String get healthAccessImportSection => 'Importieren';

  @override
  String get healthAccessImportSignedOut =>
      'Melde dich bei einem Endurain-Server an, um Trainings zu importieren.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS teilt Apps nicht mit, ob sie Health-Daten lesen dürfen. Wenn beim Import Trainings fehlen, prüfe den Lesezugriff von Endurain in der Health-App.';

  @override
  String get healthAccessHowToChange => 'So änderst du den Zugriff';

  @override
  String get healthAccessHowToChangeIos =>
      'Öffne die Health-App, tippe auf dein Profilbild, dann auf „Apps und Dienste“ und wähle Endurain aus. Aktiviere, was Endurain teilen darf, um deine Aufzeichnungen zu sichern, und was es lesen darf, um deine Trainings zu importieren.';

  @override
  String get healthAccessAllow => 'Zugriff erlauben';

  @override
  String get healthAccessWorkouts => 'Trainingseinheiten';

  @override
  String get healthAccessWorkoutRoutes => 'Trainingsrouten';

  @override
  String get healthAccessHeartRate => 'Herzfrequenz';

  @override
  String get healthAccessDistance => 'Distanz';

  @override
  String get healthAccessEnergy => 'Verbrannte Energie';

  @override
  String get healthAccessAllowed => 'Erlaubt';

  @override
  String get healthAccessNeedsAttention => 'Überprüfung erforderlich';

  @override
  String get healthAccessManagedBySystem =>
      'Wird in den Systemeinstellungen verwaltet';

  @override
  String get healthAccessBlockedTitle => 'Zugriff in Health Connect erlauben';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect fragt nicht mehr nach, wenn der Zugriff zweimal abgelehnt wurde. Öffne Health Connect, um Endurain das Sichern und Lesen von Trainings, Routen, Distanz und Herzfrequenz zu erlauben.';

  @override
  String get healthAccessOpenHealthConnect => 'Health Connect öffnen';

  @override
  String get healthSyncAuthorize => 'Import starten';

  @override
  String get healthSyncInstallProvider => 'Health Connect installieren';

  @override
  String get healthSyncInstallProviderDescription =>
      'Zum Synchronisieren von Trainings ist Health Connect erforderlich. Installiere es, um fortzufahren.';

  @override
  String get healthSyncUnsupported =>
      'Die Gesundheitssynchronisierung ist auf diesem Gerät nicht verfügbar.';

  @override
  String get healthSyncSelectAll => 'Alles auswählen';

  @override
  String get healthSyncClearSelection => 'Auswahl aufheben';

  @override
  String healthSyncImportSelected(int count) {
    return 'Auswahl importieren ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Trainings importiert.',
      one: '$count Training importiert.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Keine GPS-Route';

  @override
  String get healthSyncRouteWithheldLabel => 'Routenzugriff erforderlich';

  @override
  String get healthSyncEmptyState =>
      'Im ausgewählten Zeitraum wurden keine Trainingseinheiten gefunden.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Wenn ein Training fehlt, prüfe in der Health-App, ob Endurain Trainings lesen darf. iOS teilt Endurain nicht mit, wenn dieser Zugriff deaktiviert ist.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Einige Trainings können erst importiert werden, wenn der Zugriff auf Trainingsrouten erteilt wurde. Öffne Health Connect → Berechtigungen und erlaube Trainingsrouten für Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Outdoor-Trainings ohne GPS-Route werden ohne Karte hochgeladen. Wenn die Health-App für eines eine Route anzeigt, öffne in der Health-App dein Profil, dann „Apps und Dienste“, wähle Endurain aus und aktiviere „Trainingsrouten“.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Möglicherweise fehlen einige ältere Trainings. Ohne „Zugriff auf frühere Daten“ gibt Health Connect nur Trainings ab 30 Tage vor dem Zeitpunkt frei, an dem du Endurain zum ersten Mal Zugriff gegeben hast.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Ältere Trainings werden nicht angezeigt, weil Endurain nur deinen jüngsten Health-Verlauf lesen darf. Um sie zu importieren, öffne die Health-App, tippe auf dein Profilbild, dann auf „Apps und Dienste“, wähle Endurain aus und erlaube ihm, deinen gesamten Verlauf zu lesen.';

  @override
  String get healthSyncReviewAccess => 'Zugriff prüfen';

  @override
  String get healthSyncAutoSyncTitle => 'Automatisch importieren';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Neue Trainings beim Öffnen der App und, falls erlaubt, im Hintergrund.';

  @override
  String get healthSyncStopImporting => 'Import beenden';

  @override
  String get healthSyncStopImportingTitle => 'Import von Trainings beenden?';

  @override
  String get healthSyncStopImportingMessage =>
      'Der automatische Import wird ausgeschaltet und dieses Telefon vergisst, welche Trainings es für diesen Server importiert hat. Importierte Aktivitäten bleiben in deinem Verlauf, und Endurain behält seinen Zugriff auf Gesundheitsdaten.';

  @override
  String get healthSyncBadgeNonImportable => 'Nicht importierbar';

  @override
  String get healthSaveToggleLabel => 'Aufzeichnungen sichern';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Jedes Training, das du auf diesem iPhone aufzeichnest, wird mit Route, Distanz und Herzfrequenz zu Apple Health hinzugefügt. Die Apple Watch sichert ihre Trainings selbst.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Jedes Training, das du auf diesem Telefon oder deiner Wear OS-Uhr aufzeichnest, wird mit Route, Distanz und Herzfrequenz zu Health Connect hinzugefügt.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain darf keine Trainings sichern.';

  @override
  String get healthSyncViewAvailable => 'Verfügbar';

  @override
  String get healthSyncViewImported => 'Importiert';

  @override
  String get healthSyncDateRange => 'Trainingszeitraum';

  @override
  String get healthSyncRange30Days => 'Letzte 30 Tage';

  @override
  String get healthSyncRange3Months => 'Letzte 3 Monate';

  @override
  String get healthSyncRange6Months => 'Letzte 6 Monate';

  @override
  String get healthSyncRangeYear => 'Letzte 12 Monate';

  @override
  String get healthSyncRangeAll => 'Gesamter Verlauf';

  @override
  String get healthSyncRangeCustom => 'Benutzerdefiniert';

  @override
  String get healthSyncImportedEmpty =>
      'Keine importierten Trainings für diese Verbindung.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importiert: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Wiederherstellen';

  @override
  String get healthTab => 'Gesundheit';

  @override
  String get healthGroupRecovery => 'Erholung';

  @override
  String get healthGroupBody => 'Körper';

  @override
  String get healthGroupHabits => 'Tägliche Gewohnheiten';

  @override
  String get healthMetricSleep => 'Schlaf';

  @override
  String get healthMetricRestingHeartRate => 'Ruheherzfrequenz';

  @override
  String get healthMetricOvernightHrv => 'Nächtliche HRV';

  @override
  String get healthMetricSkinTemperature => 'Hauttemperatur';

  @override
  String get healthMetricWeight => 'Gewicht';

  @override
  String get healthMetricSteps => 'Schritte';

  @override
  String get healthMetricWater => 'Wasser';

  @override
  String get healthMetricFasting => 'Fasten';

  @override
  String get healthMetricBowelMovements => 'Stuhlgang';

  @override
  String get healthFromBaseline => 'Abweichung von deinem Normalwert';

  @override
  String get healthNoDataToday => 'Heute keine Daten';

  @override
  String get healthNoDataYet => 'Noch keine Daten';

  @override
  String healthTarget(String value) {
    return 'Ziel: $value';
  }

  @override
  String get healthNoTarget => 'Kein Ziel';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent von $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Heute';

  @override
  String get healthYesterday => 'Gestern';

  @override
  String healthCountToday(String count) {
    return 'Heute: $count';
  }

  @override
  String get healthLastFast => 'Letztes Fasten';

  @override
  String get healthNotFasting => 'Kein Fasten';

  @override
  String get healthRangeWeek => '7 Tage';

  @override
  String get healthRangeMonth => '30 Tage';

  @override
  String get healthRangeQuarter => '90 Tage';

  @override
  String get healthRangeYear => 'Jahr';

  @override
  String get healthRangeAll => 'Alle';

  @override
  String healthAveragePerDay(String period) {
    return 'Tagesdurchschnitt, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Durchschnitt, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Letzter Wert, $day';
  }

  @override
  String get healthBestDay => 'Bester Tag';

  @override
  String get healthBestWeek => 'Beste Woche';

  @override
  String get healthBestMonth => 'Bester Monat';

  @override
  String get healthLongestNight => 'Längste Nacht';

  @override
  String get healthLowest => 'Tiefstwert';

  @override
  String get healthHighest => 'Höchstwert';

  @override
  String get healthDaysOnTarget => 'Tage im Ziel';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count von $total';
  }

  @override
  String get healthWeightChange => 'Veränderung';

  @override
  String get healthBodyFat => 'Körperfett';

  @override
  String get healthDays => 'Tage';

  @override
  String get healthNights => 'Nächte';

  @override
  String get healthEntries => 'Einträge';

  @override
  String get healthFasts => 'Fastenphasen';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weitere Quellen',
      one: '$count weitere Quelle',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'In Endurain eingetragen';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin über $app';
  }

  @override
  String get healthSourceUnnamed => 'Unbenannte Quelle';

  @override
  String get healthWeeklyAverages =>
      'Jeder Punkt ist der durchschnittliche Tag einer Woche.';

  @override
  String get healthMonthlyAverages =>
      'Jeder Punkt ist der durchschnittliche Tag eines Monats.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dein Server zeigt die Gesundheitsdaten der letzten $count Tage.',
      one: 'Dein Server zeigt die Gesundheitsdaten des letzten $count Tages.',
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
    return '$metric, $period. Durchschnitt $average, Tiefstwert $lowest, Höchstwert $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, aktueller Trend';
  }

  @override
  String get healthNoRecords => 'Keine Einträge in diesem Zeitraum';

  @override
  String get healthGuestTitle => 'Deine Gesundheitsdaten an einem Ort';

  @override
  String get healthGuestMessage =>
      'Melde dich bei einem Endurain-Server an, um Schlaf, Gewicht, Schritte und mehr zu sehen.';

  @override
  String get healthServerTooOldTitle => 'Aktualisiere deinen Server';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Deine Gesundheitsdaten erscheinen hier, sobald dein Server aktualisiert ist. Er läuft mit Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Noch keine Gesundheitsdaten';

  @override
  String get healthLoadFailedTitle =>
      'Deine Gesundheitsdaten konnten nicht geladen werden';

  @override
  String get healthRefreshFailed =>
      'Aktualisieren fehlgeschlagen. Diese Werte sind von früher.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Geschlafen, $start–$end';
  }

  @override
  String get healthAsleep => 'Geschlafen';

  @override
  String healthSleepScore(String score) {
    return 'Schlafwert: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Schlafwert: $score, berechnet von Endurain';
  }

  @override
  String get healthStageAwake => 'Wach';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Leicht';

  @override
  String get healthStageDeep => 'Tief';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-mal',
      one: '$count-mal',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Schlafphasen, von $start bis $end';
  }

  @override
  String get healthDuringTheNight => 'Während der Nacht';

  @override
  String get healthHeartRate => 'Herzfrequenz';

  @override
  String get healthBloodOxygen => 'Blutsauerstoff';

  @override
  String get healthBreathing => 'Atemfrequenz';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low bis $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Tiefstwert: $value';
  }

  @override
  String get healthHrvBalanced => 'Ausgeglichen';

  @override
  String get healthHrvUnbalanced => 'Unausgeglichen';

  @override
  String get healthHrvLow => 'Niedrig';

  @override
  String get healthHrvPoor => 'Schlecht';

  @override
  String get healthFastInProgress => 'Fasten läuft';

  @override
  String healthFastStarted(String time) {
    return 'Beginn: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Du erreichst dein Ziel: $time';
  }

  @override
  String get healthFastTargetReached => 'Ziel erreicht';

  @override
  String get healthFastTotal => 'Fastenphasen';

  @override
  String get healthFastStreak => 'Aktuelle Serie';

  @override
  String get healthFastLongestStreak => 'Längste Serie';

  @override
  String get healthFastAverage => 'Ø Dauer';

  @override
  String get healthFastTime => 'Gesamtzeit';

  @override
  String get healthFastCompletion => 'Abgeschlossen';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '$count Tag',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Eine Mahlzeit pro Tag';

  @override
  String get healthFastCustom => 'Benutzerdefiniert';

  @override
  String get healthFastStatusInProgress => 'Läuft';

  @override
  String get healthFastStatusCompleted => 'Abgeschlossen';

  @override
  String get healthFastStatusBroken => 'Unterbrochen';

  @override
  String get healthFastStatusCancelled => 'Abgebrochen';

  @override
  String get healthFastsEmpty => 'Noch keine Fastenphasen';

  @override
  String healthBristolType(String type) {
    return 'Bristol-Typ $type';
  }

  @override
  String get healthStoolBrown => 'Braun';

  @override
  String get healthStoolDarkBrown => 'Dunkelbraun';

  @override
  String get healthStoolLightBrown => 'Hellbraun';

  @override
  String get healthStoolYellow => 'Gelb';

  @override
  String get healthStoolGreen => 'Grün';

  @override
  String get healthStoolBlack => 'Schwarz';

  @override
  String get healthStoolRed => 'Rot';

  @override
  String get healthStoolWhite => 'Weiß';

  @override
  String healthWaterOwnNow(String value) {
    return 'Bisher $value';
  }

  @override
  String get healthAddComposition => 'Körperzusammensetzung hinzufügen';

  @override
  String get healthAddStages => 'Schlafphasen hinzufügen';

  @override
  String get healthEnterTotal => 'Gesamtmenge eingeben';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Das liegt in der Zukunft.';

  @override
  String get healthWaterTotal => 'Tagesgesamtmenge';

  @override
  String get healthFastLength => 'Dauer';

  @override
  String get healthOrderUnsavedTitle => 'Neue Reihenfolge verwerfen?';

  @override
  String get healthOrderUnsavedMessage => 'Du hast sie noch nicht gespeichert.';

  @override
  String get healthLogTitle => 'Was möchtest du eintragen?';

  @override
  String get healthLogEntry => 'Eintrag hinzufügen';

  @override
  String healthLogMetric(String metric) {
    return 'Eintragen: $metric';
  }

  @override
  String get healthEditEntry => 'Eintrag bearbeiten';

  @override
  String get healthDeleteEntry => 'Eintrag löschen';

  @override
  String get healthDeleteTitle => 'Diesen Eintrag löschen?';

  @override
  String get healthDeleteMessage =>
      'Er wird von deinem Server gelöscht. Das kann nicht rückgängig gemacht werden.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Gelöscht wird nur auf deinem Server, nicht in $source. Das kann nicht rückgängig gemacht werden.';
  }

  @override
  String get healthDelete => 'Löschen';

  @override
  String get healthDay => 'Tag';

  @override
  String get healthWokeUpOn => 'Aufgewacht am';

  @override
  String get healthEmptyMessage =>
      'Füge deinen ersten Eintrag hinzu oder importiere, was schon auf deinem Telefon ist.';

  @override
  String healthSaveValue(String value) {
    return '$value speichern';
  }

  @override
  String get healthFieldRequired => 'Gib einen Wert ein.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Gib einen Wert von $lowest bis $highest ein.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Wird als dein eigener Eintrag gespeichert. Endurain verwendet ihn dann anstelle von $source, außer du setzt $source in der Reihenfolge deiner Quellen an die erste Stelle.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Bisher $value, Quelle: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Körperwasser';

  @override
  String get healthMuscleMass => 'Muskelmasse';

  @override
  String get healthBoneMass => 'Knochenmasse';

  @override
  String get healthFellAsleep => 'Eingeschlafen';

  @override
  String get healthWokeUp => 'Aufgewacht';

  @override
  String get healthTimeAsleep => 'Schlafdauer';

  @override
  String get healthHours => 'Stunden';

  @override
  String get healthMinutes => 'Minuten';

  @override
  String get healthSleepTooLong => 'Das ist länger als die Nacht.';

  @override
  String get healthStagesTooLong =>
      'Tiefschlaf, Leichtschlaf und REM-Schlaf ergeben zusammen mehr als die Schlafdauer.';

  @override
  String get healthNotSet => 'Nicht festgelegt';

  @override
  String get healthDateTime => 'Datum und Uhrzeit';

  @override
  String get healthStoolType => 'Bristol-Stuhltyp';

  @override
  String get healthBristol1 => '1. Einzelne feste Klümpchen';

  @override
  String get healthBristol2 => '2. Wurstförmig, klumpig';

  @override
  String get healthBristol3 => '3. Wurstförmig mit Rissen';

  @override
  String get healthBristol4 => '4. Wurstförmig, glatt und weich';

  @override
  String get healthBristol5 => '5. Weiche Klümpchen mit glattem Rand';

  @override
  String get healthBristol6 => '6. Breiig, mit unregelmäßigem Rand';

  @override
  String get healthBristol7 => '7. Flüssig';

  @override
  String get healthStoolColor => 'Farbe';

  @override
  String get healthNotes => 'Notizen';

  @override
  String get healthStartFast => 'Fasten starten';

  @override
  String get healthEditFast => 'Fasten bearbeiten';

  @override
  String get healthFastType => 'Art des Fastens';

  @override
  String get healthFastStart => 'Beginn';

  @override
  String get healthFastEnd => 'Ende';

  @override
  String get healthFastResult => 'Ergebnis';

  @override
  String get healthFastEndBeforeStart =>
      'Das Ende muss nach dem Beginn liegen.';

  @override
  String get healthCompleteFast => 'Fasten abschließen';

  @override
  String get healthBreakFast => 'Früher beenden';

  @override
  String get healthBreakFastTitle => 'Dieses Fasten früher beenden?';

  @override
  String get healthBreakFastMessage =>
      'Es endet jetzt und wird als unterbrochen gespeichert.';

  @override
  String get healthCancelFast => 'Fasten abbrechen';

  @override
  String get healthCancelFastTitle => 'Dieses Fasten abbrechen?';

  @override
  String get healthCancelFastMessage =>
      'Es endet jetzt und wird als abgebrochen gespeichert.';

  @override
  String get healthKeepFasting => 'Weiterfasten';

  @override
  String get healthSetTarget => 'Ziel festlegen';

  @override
  String healthTargetTitle(String metric) {
    return 'Ziel: $metric';
  }

  @override
  String get healthTargetPerDay => 'Pro Tag';

  @override
  String get healthTargetHint => 'Leer lassen, um kein Ziel zu setzen.';

  @override
  String get healthUsed => 'Verwendet';

  @override
  String get healthDaySourcesNote =>
      'Endurain verwendet die erste Quelle in deiner Reihenfolge, die einen Wert hat.';

  @override
  String get healthChangeOrder => 'Reihenfolge der Quellen ändern';

  @override
  String get healthSources => 'Quellen';

  @override
  String get healthSourcesSubtitle =>
      'Woher deine Daten kommen und was zuerst verwendet wird';

  @override
  String get healthSourcesOrderNote =>
      'Hat ein Tag mehrere Werte, wird die erste Quelle in dieser Liste verwendet, die einen hat. Das gilt auch für vergangene Tage.';

  @override
  String get healthSaveOrder => 'Reihenfolge speichern';

  @override
  String get healthOrderSaved => 'Reihenfolge gespeichert.';

  @override
  String get healthYourSources => 'Deine Quellen';

  @override
  String healthSourceSince(String date) {
    return 'Seit $date';
  }

  @override
  String get healthRenameSource => 'Quelle umbenennen';

  @override
  String get healthSourceName => 'Name';

  @override
  String get healthSourceNameHint =>
      'Leer lassen, um den Namen der App selbst zu verwenden.';

  @override
  String get sensorsTitle => 'Sensoren';

  @override
  String get sensorsSettingsSubtitle =>
      'Herzfrequenzmesser und andere externe Sensoren';

  @override
  String get sensorsHeartRateSection => 'Herzfrequenz';

  @override
  String get sensorsHeartRateHelp =>
      'Ein Bluetooth-Herzfrequenzmessgerät koppeln, um die Herzfrequenz live anzuzeigen.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth ist aus. Zum Verbinden eines Sensors einschalten.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Bluetooth-Zugriff erlauben, um einen Sensor zu verbinden.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Dieses Gerät unterstützt Bluetooth Low Energy nicht.';

  @override
  String get sensorsScan => 'Nach Sensoren suchen';

  @override
  String get sensorsScanning => 'Suche läuft…';

  @override
  String get sensorsStopScan => 'Stopp';

  @override
  String get sensorsNoDevices => 'Noch keine Herzfrequenzsensoren gefunden.';

  @override
  String get sensorsAvailableSection => 'Verfügbare Sensoren';

  @override
  String get sensorsSavedSection => 'Gespeicherter Sensor';

  @override
  String get sensorsConnect => 'Verbinden';

  @override
  String get sensorsConnecting => 'Wird verbunden…';

  @override
  String get sensorsConnected => 'Verbunden';

  @override
  String get sensorsDisconnect => 'Trennen';

  @override
  String get sensorsForget => 'Entfernen';

  @override
  String get sensorsConnectionFailed =>
      'Verbindung fehlgeschlagen. Erneut versuchen.';

  @override
  String get sensorsPermissionRequired =>
      'Zum Suchen von Sensoren wird die Bluetooth-Berechtigung benötigt.';

  @override
  String get sensorsUnknownDevice => 'Unbekannter Sensor';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Leistung';

  @override
  String get sensorsPowerHelp =>
      'Ein Bluetooth-Leistungsmessgerät koppeln, um die Leistung live anzuzeigen.';

  @override
  String get sensorsNoPowerDevices => 'Noch keine Leistungsmesser gefunden.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Trittfrequenz';

  @override
  String get sensorsCadenceHelp =>
      'Einen Bluetooth-Trittfrequenzsensor koppeln, um die Trittfrequenz live anzuzeigen.';

  @override
  String get sensorsNoCadenceDevices =>
      'Noch keine Trittfrequenzsensoren gefunden.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Remote-Absturzberichte';

  @override
  String get diagnosticsRemoteEnable => 'Absturzberichte senden';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Absturz- und Fehlerberichte an einen Diagnoseserver senden. Dies ist von der lokalen Diagnose getrennt – beides, eines oder keines kann aktiviert werden.';

  @override
  String get diagnosticsRemoteActive => 'Absturzberichte werden gesendet';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Remote-Absturzberichte sind in dieser Version nicht verfügbar.';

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
    return '$hours Std. $minutes Min.';
  }

  @override
  String durationHours(String hours) {
    return '$hours Std.';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes Min.';
  }

  @override
  String get unitsTitle => 'Einheiten';

  @override
  String get unitsSubtitle =>
      'Einheiten für Distanz, Geschwindigkeit, Höhe und Gewicht';

  @override
  String get unitsSystemDefault => 'Geräteregion folgen';

  @override
  String get unitsMetric => 'Metrisch (km, kg)';

  @override
  String get unitsImperial => 'Imperial (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Der Server wollte auf eine unsichere Verbindung umleiten. Die Anfrage wurde blockiert, um deine Zugangsdaten zu schützen.';

  @override
  String get errorTooManyRedirects =>
      'Der Server hat zu oft umgeleitet. Prüfe die Serveradresse.';

  @override
  String get audioAnnouncementsTitle => 'Sprachansagen';

  @override
  String get audioAnnouncementsSubtitle =>
      'Sprachansagen zu Distanz, Zeit, Tempo oder Geschwindigkeit';

  @override
  String get audioAnnouncementsMasterSwitch => 'Trainingsfortschritt ansagen';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Sagt während einer Aufzeichnung Distanz, Zeit, Tempo oder Geschwindigkeit an';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Andere Audiowiedergabe während der Ansage leiser stellen';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Senkt vorübergehend die Lautstärke anderer Audiowiedergabe während jeder Ansage';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Bei diesen Aktivitäten ansagen';

  @override
  String get audioAnnouncementsByDistance => 'Distanz';

  @override
  String get audioAnnouncementsByTime => 'Zeit';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Alle $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Alle $minutes Min.';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Intervall verringern';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Intervall erhöhen';

  @override
  String get audioAnnouncementsPreview => 'Beispiel anhören';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Die Beispielansage ist auf diesem Gerät nicht verfügbar';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Änderungen gelten ab deiner nächsten Aufzeichnung.';

  @override
  String get recordingViewStats => 'Statistik';

  @override
  String get activitySplitCurrent => 'Aktueller Abschnitt';

  @override
  String get activitySplitLast => 'Letzter Abschnitt';

  @override
  String get activityLap => 'Runde';

  @override
  String activityLapNumber(int number) {
    return 'Runde $number';
  }

  @override
  String get activityLapLast => 'Letzte Runde';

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
  String get activityLapsHeading => 'Runden';

  @override
  String get recordingScreenSettingsTitle => 'Aufzeichnungsansicht';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Was eine Aufzeichnung beim Start zeigt';

  @override
  String get recordingScreenSettingsDescription =>
      'Wähle die Ansicht, mit der eine neue Aufzeichnung startet. Du kannst jederzeit zwischen Statistik und Karte wechseln; das ändert diese Einstellung nicht.';

  @override
  String get splitSettingsTitle => 'Abschnitte';

  @override
  String get splitSettingsSubtitle => 'Länge eines Abschnitts je Aktivität';

  @override
  String get splitSettingsDescription =>
      'Abschnitte werden während der Aufzeichnung angezeigt, und Ansagen erfolgen am Ende jedes Abschnitts.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Lieblingsaktivitäten';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Die zuerst angezeigten Aktivitäten';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Diese vier Aktivitäten werden zuerst angezeigt, wenn du eine Aktivität auswählst, in der App und auf deiner Uhr. Die anderen findest du unter Weitere Aktivitäten.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favorit $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Ansagen erfolgen am Ende jedes Abschnitts. Lege die Länge unter Abschnitte fest.';

  @override
  String get recordingViewMap => 'Karte';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distanz $distance. Zeit $duration. Runde: $lapMetric. Gesamt: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Kein Tempo';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value pro Kilometer';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value pro Meile';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Runde $lap. Zeit $duration. Distanz $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Melde dich erneut an, um deine Gesundheitsdaten zu importieren.';

  @override
  String get errorHealthDataImportFailed =>
      'Deine Gesundheitsdaten konnten nicht importiert werden. Bitte versuche es erneut.';

  @override
  String get errorHealthDataRefused =>
      'Der Server hat diesen Wert nicht angenommen.';

  @override
  String get errorHealthDataSourceLimit =>
      'Dein Konto hat bereits Gesundheitsdaten aus so vielen Apps, wie der Server höchstens annimmt. Daten aus einer neuen App können nicht importiert werden.';

  @override
  String get healthDataTitle => 'Tägliche Gesundheitsdaten';

  @override
  String get healthDataSettingsSubtitle =>
      'Schritte, Schlaf, Gewicht und Wasser importieren';

  @override
  String healthDataSetupIntro(String store) {
    return 'Wähle aus, was Endurain aus $store lesen und an deinen Server senden darf. Nichts wird gesendet, bis du einen Import startest oder den automatischen Import einschaltest.';
  }

  @override
  String get healthDataTotalPerDay => 'Summe pro Tag';

  @override
  String get healthDataSleepAndRecovery => 'Schlaf und Erholung';

  @override
  String get healthDataSleepDescription =>
      'Schlafphasen, Herzfrequenz, Ruheherzfrequenz, HRV, Blutsauerstoff, Atmung und Hauttemperatur der Nacht';

  @override
  String get healthDataWeightDescription => 'Mit Körperfett, falls gemessen';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Mit Körperfett und Körperwasser, falls gemessen';

  @override
  String get healthDataHowFarBack => 'Wie weit zurück';

  @override
  String get healthDataRange90Days => 'Letzte 90 Tage';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Wird an $server gesendet. Endurain ändert hier nie deine Daten in $store.';
  }

  @override
  String get healthDataContinue => 'Weiter';

  @override
  String get healthDataAutoSubtitle =>
      'Beim Öffnen der App und, falls erlaubt, im Hintergrund';

  @override
  String get healthDataWhatToImport => 'Was importiert wird';

  @override
  String get healthDataNothingSelected => 'Nichts ausgewählt';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage mit Schritten',
      one: 'Tag mit Schritten',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nächte mit Schlaf',
      one: 'Nacht mit Schlaf',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gewichtsmessungen',
      one: 'Gewichtsmessung',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tage mit Wasser',
      one: 'Tag mit Wasser',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Noch nicht importiert';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted Schritte',
      one: '$formatted Schritt',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration Schlaf';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume Wasser';
  }

  @override
  String get healthDataImport => 'Importieren';

  @override
  String healthDataImportFrom(String store) {
    return 'Aus $store importieren';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage importieren',
      one: '$count Tag importieren',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Import läuft: $done von $total Tagen';
  }

  @override
  String get healthDataStop => 'Stoppen';

  @override
  String get healthDataStopping => 'Wird gestoppt…';

  @override
  String get healthDataUpToDate => 'Aktuell';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Letzter Import: $dateTime';
  }

  @override
  String get healthDataNotFinished =>
      'Der letzte Import wurde nicht abgeschlossen';

  @override
  String get healthDataNoneFound =>
      'Für diese Tage wurden keine Gesundheitsdaten gefunden.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Der Zugriff von Endurain ist möglicherweise deaktiviert. iOS teilt Apps das nicht mit.';

  @override
  String get healthDataHowToChangeIos =>
      'Öffne die Health-App, tippe auf dein Profilbild, dann auf „Apps und Dienste“ und wähle Endurain aus. Aktiviere die Daten, die du importieren möchtest.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'In Health Connect nicht erlaubt: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect gibt ältere Tage nur frei, wenn du „Zugriff auf frühere Daten“ erlaubst.';

  @override
  String get healthDataHistoryLimitIos =>
      'Ältere Tage werden nicht angezeigt, weil Endurain nur deinen jüngsten Health-Verlauf lesen darf. Um sie zu importieren, öffne die Health-App, tippe auf dein Profilbild, dann auf „Apps und Dienste“, wähle Endurain aus und erlaube ihm, deinen gesamten Verlauf zu lesen.';

  @override
  String healthDataServerLimit(String date) {
    return 'Dein Server nimmt Gesundheitsdaten ab $date an.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Tage seit $date. Der Import umfasst den gesamten Zeitraum.';
  }

  @override
  String get healthDataImportedEmpty => 'Noch nichts importiert.';

  @override
  String get healthDataInstallDescription =>
      'Zum Importieren von Gesundheitsdaten ist Health Connect erforderlich. Installiere oder aktualisiere es, um fortzufahren.';

  @override
  String get healthDataSignInTitle => 'Zum Importieren erneut anmelden';

  @override
  String get healthDataSignInMessage =>
      'Dein Server muss wissen, welche App diese Daten sendet. Du hast dich angemeldet, bevor Endurain ihm das mitgeteilt hat.';

  @override
  String get healthDataSignInKeepsData =>
      'Deine Aufzeichnungen und Einstellungen bleiben auf diesem Telefon.';

  @override
  String get healthDataSignInButton => 'Erneut anmelden';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from bis $to';
  }

  @override
  String get healthDataSkinTemperatureChange =>
      'Veränderung der Hauttemperatur';
}
