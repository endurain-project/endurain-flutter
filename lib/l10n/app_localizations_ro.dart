// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get error => 'Eroare';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Anulează';

  @override
  String get save => 'Salvează';

  @override
  String get back => 'Înapoi';

  @override
  String get requiredField => 'Acest câmp este obligatoriu';

  @override
  String get invalidUrl => 'Introduceți un URL valid';

  @override
  String get errorActivityUploadFailed => 'Nu s-a putut încărca activitatea';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Nu s-a putut încărca activitatea: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Formatul fișierului nu este acceptat';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Fișierul este corupt sau nu a putut fi citit';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Nu s-au găsit activități în fișier';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'A apărut o eroare la importarea activității. Încercați din nou.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Furnizorul de activități nu este disponibil momentan. Încercați din nou mai târziu.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Încărcarea activităților nu este încă configurată';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Nu s-a putut șterge fișierul temporar al activității';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Nu s-a putut pregăti fișierul pentru încărcarea activității';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Această activitate locală nu a putut fi găsită';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Activitatea locală nu a putut fi ștearsă';

  @override
  String get errorLocalDataDeleteFailed =>
      'V-ați deconectat, dar unele date locale nu au putut fi șterse';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Finalizați sau renunțați la înregistrarea curentă înainte de a șterge datele locale';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Aceste date au fost salvate de o versiune mai nouă a Endurain. Actualizați aplicația pentru a le deschide.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Acest cont este deja în curs de ștergere';

  @override
  String get errorAccountDeletionFailed =>
      'Contul nu a putut fi șters. Încercați din nou';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Sunteți singurul administrator al acestui server. Numiți alt utilizator administrator înainte de a vă șterge contul';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Detaliile contului dvs. nu au putut fi încărcate. Încercați din nou';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Parola sau codul este incorect';

  @override
  String get errorActivityLocalGpxMissing =>
      'Fișierul de activitate local nu este disponibil';

  @override
  String get errorActivityLocalLoadFailed =>
      'Activitățile locale nu au putut fi încărcate';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Această activitate nu a putut fi salvată';

  @override
  String get errorActivityLocalSaveFailed =>
      'Activitatea nu a putut fi salvată local';

  @override
  String get errorFetchProvidersFailed =>
      'Furnizorii de autentificare nu au putut fi încărcați';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Furnizorii de autentificare nu au putut fi încărcați: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Setările serverului nu au putut fi încărcate';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Setările serverului nu au putut fi încărcate: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Nu s-a putut converti antrenamentul într-un fișier de activitate';

  @override
  String get errorHealthImportFailed => 'Nu s-a putut importa antrenamentul';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Nu s-a putut importa antrenamentul: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Accesul la datele de sănătate a fost refuzat';

  @override
  String get errorHealthUnavailable =>
      'Datele de sănătate nu sunt disponibile pe acest dispozitiv';

  @override
  String get errorHealthReadFailed => 'Nu s-au putut citi datele de sănătate';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Datele dvs. de sănătate nu au putut fi încărcate. Încercați din nou.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Modificarea nu a putut fi salvată. Încercați din nou.';

  @override
  String get errorHealthEntryChanged =>
      'Între timp, s-a modificat în altă parte. Verificați și salvați din nou.';

  @override
  String get errorHealthEntryExists =>
      'Aveți deja o înregistrare proprie pentru această zi. Salvați din nou pentru a o modifica.';

  @override
  String get errorHealthEntryInvalid =>
      'Serverul nu a acceptat aceste valori. Verificați-le și încercați din nou.';

  @override
  String get errorHealthFastOverlaps =>
      'Acest post se suprapune cu altul sau un alt post este încă în desfășurare.';

  @override
  String get errorHealthSaveFailed =>
      'Antrenamentul nu a putut fi salvat în sănătate';

  @override
  String get errorLoginError => 'Autentificarea nu a reușit';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Autentificarea nu a reușit: $details';
  }

  @override
  String get errorLoginFailed => 'Autentificare eșuată';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Autentificare eșuată: $details';
  }

  @override
  String get errorMfaVerificationError => 'Codul MFA nu a putut fi verificat';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Codul MFA nu a putut fi verificat: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Verificarea MFA a eșuat';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Verificarea MFA a eșuat: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Nu s-a primit niciun ID de sesiune de la server';

  @override
  String get errorMfaSessionMissing =>
      'Sesiunea dvs. de autentificare s-a pierdut. Autentificați-vă din nou.';

  @override
  String get errorSsoCallbackFailed =>
      'Autentificarea unică (SSO) nu a putut fi finalizată. Încercați din nou.';

  @override
  String get errorNotAuthenticated => 'Nu sunteți autentificat';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Verificatorul de autentificare nu a fost găsit. Reîncepeți autentificarea.';

  @override
  String get errorServerUrlNotConfigured =>
      'URL-ul serverului nu este configurat';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Acest server necesită o conexiune securizată (HTTPS)';

  @override
  String get errorSessionExpired =>
      'Sesiunea dvs. a expirat. Autentificați-vă din nou.';

  @override
  String get errorSsoTokenExchangeError =>
      'Autentificarea SSO nu a putut fi finalizată';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Autentificarea SSO nu a putut fi finalizată: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Schimbul de token-uri a eșuat';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Schimbul de token-uri a eșuat: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Cererea a expirat. Verificați conexiunea și încercați din nou.';

  @override
  String get errorNetworkUnavailable =>
      'Serverul nu a putut fi contactat. Verificați conexiunea și adresa serverului';

  @override
  String get errorSecureConnectionFailed =>
      'Nu s-a putut stabili o conexiune securizată cu serverul. Verificați dacă certificatul său este valid și de încredere pe acest dispozitiv și dacă data și ora dispozitivului sunt corecte.';

  @override
  String get errorServerUpgradeInProgress =>
      'Serverul este în curs de actualizare. Încercați din nou mai târziu.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Acest server rulează o versiune mai veche de Endurain. Aplicația necesită Endurain $minimumVersion sau mai nou.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Nu se poate șterge din stocarea securizată. Este posibil ca stocarea dispozitivului să nu fie disponibilă.';

  @override
  String get errorSecureStorageReadFailed =>
      'Nu se poate citi din stocarea securizată. Este posibil ca stocarea dispozitivului să nu fie disponibilă.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Nu se poate scrie în stocarea securizată. Este posibil ca stocarea dispozitivului să nu fie disponibilă.';

  @override
  String get errorSettingSaveFailed => 'Această setare nu a putut fi salvată';

  @override
  String get errorUnexpectedResponseFormat =>
      'Serverul a returnat un răspuns neașteptat';

  @override
  String get errorUnsupportedHttpMethod => 'Metodă HTTP neacceptată';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Metodă HTTP neacceptată: $details';
  }

  @override
  String get errorSignUpFailed => 'Contul nu a putut fi creat';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Contul nu a putut fi creat: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'E-mailul de verificare nu a putut fi retrimis. Încercați din nou mai târziu.';

  @override
  String get errorSignUpUsernameTaken =>
      'Acest nume de utilizator este deja folosit';

  @override
  String get errorSignUpDisabled => 'Acest server nu acceptă conturi noi';

  @override
  String get errorSignUpStepUnsupported =>
      'Serverul a răspuns la înregistrare cu un pas pe care această versiune a aplicației nu îl acceptă. Actualizați aplicația și încercați din nou.';

  @override
  String get errorLoginInvalidCredentials =>
      'Nume de utilizator sau parolă incorecte. Dacă v-ați înregistrat recent, contul poate încă aștepta verificarea e-mailului sau aprobarea unui administrator.';

  @override
  String get loginTitle => 'Autentificare';

  @override
  String get login => 'Autentificare';

  @override
  String get logout => 'Deconectare';

  @override
  String get logoutConfirmTitle => 'Deconectare';

  @override
  String get logoutConfirmMessage => 'Sigur doriți să vă deconectați?';

  @override
  String get legacyDataTitle =>
      'Activități de dinainte de actualizarea serverului';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Pe acest dispozitiv există activități salvate pentru un cont de pe acest server de dinainte de actualizarea lui. Sunt ale dumneavoastră, $username? Dacă da, cele care încă așteaptă vor fi încărcate în contul dumneavoastră.';
  }

  @override
  String get legacyDataMessage =>
      'Pe acest dispozitiv există activități salvate pentru un cont de pe acest server de dinainte de actualizarea lui. Aparțin contului cu care tocmai v-ați conectat? Dacă da, cele care încă așteaptă vor fi încărcate în el.';

  @override
  String get legacyDataConfirm => 'Sunt ale mele';

  @override
  String get legacyDataDecline => 'Nu sunt ale mele';

  @override
  String get errorActivityUploadLimit =>
      'Serverul are prea multe încărcări ale dumneavoastră în curs. Aplicația va încerca din nou mai târziu.';

  @override
  String get errorPasswordChangeFailed => 'Parola nu a putut fi schimbată';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Parola nu a putut fi schimbată: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Serverul a cerut un pas de conectare pe care această versiune a aplicației nu îl acceptă. Actualizați aplicația și încercați din nou.';

  @override
  String get errorSsoEmailMissing =>
      'Furnizorul de identitate nu a partajat o adresă de e-mail, necesară pentru crearea contului.';

  @override
  String get errorSsoEmailUnverified =>
      'Furnizorul de identitate nu a verificat adresa dumneavoastră de e-mail. Verificați-o acolo și încercați din nou.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Niciun cont nu corespunde acestei conectări, iar acest server nu creează conturi automat. Întrebați administratorul.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Un cont folosește deja această adresă de e-mail, dar acest furnizor nu se poate conecta la el. Conectați-vă în alt mod sau întrebați administratorul.';

  @override
  String get errorSsoApprovalPending =>
      'Contul dumneavoastră așteaptă aprobarea unui administrator.';

  @override
  String get errorSsoAccountDisabled =>
      'Acest cont este dezactivat. Contactați administratorul.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Acest server nu permite autentificarea unică din această aplicație. Cereți administratorului să adauge com.endurain.endurain:/auth/sso/callback la ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Administratorul dumneavoastră cere verificarea în doi pași. Configurați-o în aplicația web Endurain și încercați din nou.';

  @override
  String get errorActivityFileTooLarge =>
      'Fișierul activității este prea mare pentru acest server';

  @override
  String get errorActivityUnsupportedFileType =>
      'Acest server nu acceptă acest tip de fișier de activitate';

  @override
  String get errorTooManyRequests =>
      'Prea multe încercări. Așteptați puțin și încercați din nou.';

  @override
  String get passwordChangeTitle => 'Alegeți o parolă nouă';

  @override
  String get passwordChangeMessage =>
      'Un administrator v-a setat parola. Alegeți una nouă pentru a finaliza conectarea.';

  @override
  String get newPassword => 'Parolă nouă';

  @override
  String get confirmNewPassword => 'Confirmați parola nouă';

  @override
  String get passwordsDoNotMatch => 'Parolele nu se potrivesc';

  @override
  String get changePassword => 'Schimbați parola';

  @override
  String get logoutServerFailedWarning =>
      'Deconectarea de la server nu a reușit, dar v-ați deconectat local';

  @override
  String get logoutAndDeleteLocalData =>
      'Deconectare și ștergerea datelor locale';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Activitățile, traseele, importurile de sănătate și sesiunile de pe ceas stocate pe acest dispozitiv vor fi șterse, inclusiv activitățile care nu au fost încă încărcate. Această acțiune nu poate fi anulată.';

  @override
  String get deleteAccount => 'Șterge contul';

  @override
  String get deleteAccountWarning =>
      'Aceasta șterge definitiv contul dvs. Endurain și tot ce păstrează serverul pentru el: activități, date de sănătate, echipament și setări. Sunt șterse și activitățile și importurile de sănătate stocate pe acest dispozitiv.';

  @override
  String get deleteAccountInWebApp =>
      'Contul dvs. se autentifică printr-un furnizor de identitate, așadar ștergerea se confirmă cu o nouă autentificare în aplicația web Endurain. Deschideți aplicația web și ștergeți contul din setările ei de securitate. Apoi folosiți aici „Deconectare și ștergerea datelor locale” pentru a elimina ce păstrează acest dispozitiv.';

  @override
  String get deleteAccountOpenWebApp => 'Deschide aplicația web';

  @override
  String get deleteAccountConfirmTitle => 'Ștergeți contul?';

  @override
  String get deleteAccountConfirmMessage =>
      'Contul dvs. și toate datele sale vor fi șterse definitiv. Acțiunea nu poate fi anulată.';

  @override
  String get deleteAccountDone => 'Contul dvs. a fost șters.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Autentificarea SSO nu a putut fi deschisă în browserul de sistem';

  @override
  String ssoSignInWith(String provider) {
    return 'Autentificare cu $provider';
  }

  @override
  String get ssoOrDivider => 'SAU';

  @override
  String get next => 'Înainte';

  @override
  String get username => 'Nume de utilizator';

  @override
  String get usernameHint => 'Introduceți numele de utilizator';

  @override
  String get password => 'Parolă';

  @override
  String get passwordHint => 'Introduceți parola';

  @override
  String get showPassword => 'Afișează parola';

  @override
  String get mfaTitle => 'Autentificare cu doi factori';

  @override
  String get mfaCode => 'Cod MFA';

  @override
  String get mfaCodeHint => 'Introduceți codul din 6 cifre';

  @override
  String get mfaCodeRequired => 'Introduceți codul MFA';

  @override
  String get mfaBackupCode => 'Cod de rezervă';

  @override
  String get mfaBackupCodeHint =>
      'Introduceți unul dintre codurile de rezervă de 8 caractere';

  @override
  String get mfaUseBackupCode => 'Folosește un cod de rezervă';

  @override
  String get mfaUseAuthenticatorCode =>
      'Folosește un cod din aplicația de autentificare';

  @override
  String get verify => 'Verifică';

  @override
  String get signUpLink => 'Nu aveți cont? Înregistrați-vă';

  @override
  String get signUpCreateAccount => 'Creați un cont';

  @override
  String get signUpName => 'Nume';

  @override
  String get signUpEmail => 'E-mail';

  @override
  String get signUpConfirmPassword => 'Confirmați parola';

  @override
  String get signUpPasswordFromEmail =>
      'Veți alege parola din linkul pe care vi-l trimitem prin e-mail.';

  @override
  String get signUpInvalidUsername =>
      'Folosiți doar literele a–z fără diacritice, cifre, puncte, cratime și caractere de subliniere';

  @override
  String get signUpInvalidEmail => 'Introduceți o adresă de e-mail validă';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Folosiți cel puțin $min caractere';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Verificați e-mailul. Deschideți linkul trimis la $email pentru a confirma adresa și a alege parola.';
  }

  @override
  String get signUpAwaitApproval =>
      'Contul a fost creat. Un administrator trebuie să-l aprobe înainte să vă puteți autentifica.';

  @override
  String get signUpReady => 'Contul a fost creat. Acum vă puteți autentifica.';

  @override
  String get signUpBackToLogin => 'Înapoi la autentificare';

  @override
  String get signUpResendVerification => 'Retrimiteți e-mailul de verificare';

  @override
  String get signUpResendSent =>
      'Dacă această adresă așteaptă verificarea, un e-mail nou este pe drum.';

  @override
  String get activityDiscard => 'Renunță';

  @override
  String get activityDiscardConfirmMessage =>
      'Aceasta va șterge punctele înregistrate ale acestei activități.';

  @override
  String get activityDiscardConfirmTitle => 'Renunțați la activitate?';

  @override
  String get activityLocationPermissionDenied =>
      'Permisiunea de localizare este necesară pentru a înregistra o activitate.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Permisiunea de localizare este blocată. Deschideți setările pentru a permite accesul la locație.';

  @override
  String get activityLocationPrecisionRequired =>
      'Înregistrarea necesită locația exactă. Deschideți setările pentru a permite locația exactă.';

  @override
  String get activityLocationServiceDisabled =>
      'Serviciile de localizare sunt dezactivate.';

  @override
  String get activityLocationStreamFailed =>
      'Actualizările de locație s-au oprit neașteptat.';

  @override
  String get activityGpxGenerationFailed =>
      'Nu s-a putut crea fișierul GPX al activității.';

  @override
  String get activityLocalSaveFailed =>
      'Această activitate nu a putut fi salvată pe acest dispozitiv.';

  @override
  String get activityOpenSettings => 'Deschide setările';

  @override
  String get activityPause => 'Pauză';

  @override
  String get activityRecordingEmpty =>
      'Nu a fost înregistrat niciun punct GPS.';

  @override
  String get activityRecordingFailed => 'Înregistrarea a eșuat.';

  @override
  String get activityResume => 'Reia';

  @override
  String get activityRetryUpload => 'Reîncearcă încărcarea';

  @override
  String get activityDone => 'Gata';

  @override
  String get activityViewHistory => 'Vezi istoricul';

  @override
  String get activityDeleteLocal => 'Șterge copia locală';

  @override
  String get activityExportFile => 'Partajează fișierul de activitate';

  @override
  String get activityExportFileSubject => 'Activitate Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => 'Ștergeți activitatea locală?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Aceasta elimină înregistrarea activității locale și fișierul de activitate de pe acest dispozitiv.';

  @override
  String get activityStart => 'Începe';

  @override
  String get activityTrackingNotificationTitle =>
      'Se înregistrează activitatea';

  @override
  String get activityTrackingNotificationText =>
      'Endurain vă urmărește locația pentru a înregistra această activitate.';

  @override
  String get activityStatDistance => 'Distanță';

  @override
  String get activityStatDuration => 'Timp';

  @override
  String get activityStatElapsedTime => 'Timp scurs';

  @override
  String get activityStatSpeed => 'Viteză';

  @override
  String get activityStatPace => 'Ritm';

  @override
  String get activityStatMaxSpeed => 'Viteză maximă';

  @override
  String get activityStatElevationGain => 'Urcare';

  @override
  String get activityStatHeartRate => 'Ritm cardiac';

  @override
  String get activityStatAvgHeartRate => 'Ritm cardiac mediu';

  @override
  String get activityStatPower => 'Putere';

  @override
  String get activityStatAvgPower => 'Putere medie';

  @override
  String get activityStatCadence => 'Cadență';

  @override
  String get activityStatAvgCadence => 'Cadență medie';

  @override
  String get activityStop => 'Oprește';

  @override
  String get activityStopAndSave => 'Oprește și salvează';

  @override
  String get activityStopConfirmMessage =>
      'Alegeți dacă doriți să păstrați această înregistrare sau să renunțați la ea.';

  @override
  String get activityStopConfirmTitle => 'Încheiați activitatea?';

  @override
  String get activityStopping => 'Se oprește';

  @override
  String get activityTypeHike => 'Drumeție';

  @override
  String get activityTypeLabel => 'Tip de activitate';

  @override
  String get activityTypeOther => 'Altele';

  @override
  String get activityTypeRide => 'Ciclism';

  @override
  String get activityTypeRun => 'Alergare';

  @override
  String get activityTypeWalk => 'Mers pe jos';

  @override
  String get activityTypeTrailRun => 'Alergare pe trasee';

  @override
  String get activityTypeTrackRun => 'Alergare pe pistă';

  @override
  String get activityTypeGravelRide => 'Ciclism gravel';

  @override
  String get activityTypeMtbRide => 'Ciclism montan';

  @override
  String get activityTypeCommutingRide => 'Ciclism de navetă';

  @override
  String get activityTypeEbikeRide => 'Bicicletă electrică';

  @override
  String get activityTypeEbikeMountainRide => 'Bicicletă montană electrică';

  @override
  String get activityTypeSnowShoeing => 'Drumeție cu rachete de zăpadă';

  @override
  String get activityTypeSailing => 'Navigație';

  @override
  String get activityTypeRowing => 'Canotaj';

  @override
  String get activityTypeKayaking => 'Caiac';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddle';

  @override
  String get activityTypeSurf => 'Surf';

  @override
  String get activityTypeWindsurf => 'Windsurf';

  @override
  String get activityTypeOpenWaterSwimming => 'Înot în ape deschise';

  @override
  String get activityTypeAlpineSki => 'Schi alpin';

  @override
  String get activityTypeNordicSki => 'Schi fond';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Patinaj pe gheață';

  @override
  String get activityTypeInlineSkating => 'Patinaj cu rolele';

  @override
  String get activityTypeGroupRunning => 'Alergare';

  @override
  String get activityTypeGroupCycling => 'Ciclism';

  @override
  String get activityTypeGroupWalking => 'Mers și drumeții';

  @override
  String get activityTypeGroupWater => 'Sporturi nautice';

  @override
  String get activityTypeGroupWinter => 'Sporturi de iarnă';

  @override
  String get activityTypeMore => 'Mai multe activități';

  @override
  String get activityUploadFailed => 'Încărcarea a eșuat';

  @override
  String get activityUploadCleanupFailed => 'Încărcat, dar curățarea a eșuat';

  @override
  String get activityUploadReady => 'Gata de încărcare';

  @override
  String get activityUploadAwaitingSignIn =>
      'Salvată pe acest dispozitiv. Va fi încărcată după ce vă conectați.';

  @override
  String get activityUploaded => 'Încărcat';

  @override
  String get activityUploading => 'Se încarcă';

  @override
  String get activityUploadStatusPending => 'În așteptare';

  @override
  String get activityUploadStatusUploaded => 'Încărcat';

  @override
  String get activityUploadStatusFailed => 'Eșuat';

  @override
  String get activityHistoryTitle => 'Istoricul activităților';

  @override
  String get activityHistorySettingsSubtitle =>
      'Activități finalizate salvate pe acest dispozitiv';

  @override
  String get activityRetainUploadedFiles =>
      'Păstrează fișierele de activitate încărcate';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Salvează fișierele de activitate finalizate în stocarea privată a aplicației după încărcare.';

  @override
  String get activityAutoPauseTitle => 'Pauză automată';

  @override
  String get activityAutoPauseSubtitle =>
      'Pune automat pauză când vă opriți din mișcare';

  @override
  String get activityAutoPauseToggleLabel => 'Pauză automată';

  @override
  String get activityAutoPauseToggleDescription =>
      'Înregistrarea este pusă automat pe pauză când vă opriți din mișcare și este reluată imediat ce vă mișcați din nou.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Alegeți cât timp fără mișcare se așteaptă înainte de pauză.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Aplicația Wear OS folosește și ea această setare. Pune pauză imediat ce vă opriți, fără întârziere. Pauza automată funcționează doar pentru activitățile acceptate de ceas. Un antrenament deja în curs pe ceas păstrează setarea cu care a început.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Aplicația Apple Watch folosește și ea aceste setări. Un antrenament deja în curs pe ceas păstrează setarea cu care a început.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds de secunde',
      few: '$seconds secunde',
      one: '$seconds secundă',
    );
    return '$_temp0';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Ritm cardiac din Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Înregistrează ritmul cardiac de la dispozitive precum AirPods Pro 3. Pornirea unei înregistrări încheie atunci antrenamentul în curs din altă aplicație. Nu se folosește cât timp este conectat un senzor de ritm cardiac Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Folosiți ritmul cardiac din Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Astfel se înregistrează ritmul cardiac de la dispozitive precum AirPods Pro 3. iOS permite acest lucru doar cât timp Endurain rulează un antrenament, ceea ce încheie orice antrenament în curs din altă aplicație. Puteți schimba acest lucru mai târziu în Setări > Senzori.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Folosește';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Nu folosi';

  @override
  String get activityAutoPausedIndicator => 'În pauză automată';

  @override
  String get activityPausedIndicator => 'În pauză';

  @override
  String get activityLiveActivityStale =>
      'Deschideți Endurain pentru a continua înregistrarea';

  @override
  String get startCountdownSettingsTitle => 'Numărătoare inversă la start';

  @override
  String get startCountdownSettingsSubtitle =>
      'Numărătoare inversă înainte de înregistrare';

  @override
  String get startCountdownToggleLabel =>
      'Numărătoare inversă înainte de start';

  @override
  String get startCountdownToggleDescription =>
      'Vă lasă timp să puneți telefonul deoparte înainte să înceapă înregistrarea.';

  @override
  String get startCountdownDurationHelperText =>
      'Alegeți cât durează numărătoarea inversă.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds de secunde',
      few: '$seconds secunde',
      one: '$seconds secundă',
    );
    return '$_temp0';
  }

  @override
  String get startCountdownVoiceLabel => 'Rostește numărătoarea inversă';

  @override
  String get startCountdownVoiceDescription =>
      'Rostește ultimele secunde și anunță când a început înregistrarea.';

  @override
  String get activityStartCountdownTitle => 'Înregistrarea începe în';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Secunde rămase: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Pornește acum';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Înregistrare pornită';

  @override
  String get audioAnnouncementsAutoPaused => 'Înregistrare în pauză';

  @override
  String get audioAnnouncementsAutoResumed => 'Înregistrare reluată';

  @override
  String get activityHistoryEmpty =>
      'Nicio activitate finalizată salvată pe acest dispozitiv.';

  @override
  String get activityHistoryLoadFailed =>
      'Activitățile locale nu au putut fi încărcate.';

  @override
  String get activityHistoryRefresh => 'Reîmprospătează';

  @override
  String get activityHistoryLocalActivities => 'Activități locale';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Durată: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distanță: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Încărcare: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Încarcă mai multe';

  @override
  String get activityHistoryDetailsTitle => 'Detalii activitate';

  @override
  String get activityHistoryDetailsMissing =>
      'Această activitate locală nu mai este disponibilă.';

  @override
  String get activityHistorySummary => 'Rezumat';

  @override
  String get activityHistoryActions => 'Acțiuni';

  @override
  String get activityHistoryType => 'Tip';

  @override
  String get activityHistoryStartedAt => 'Început';

  @override
  String get activityHistoryEndedAt => 'Încheiat';

  @override
  String get activityHistoryDurationLabel => 'Durată';

  @override
  String get activityHistoryDistanceLabel => 'Distanță';

  @override
  String get activityHistoryAverageSpeed => 'Viteză medie';

  @override
  String get activityHistoryPointCount => 'Puncte GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Încărcare';

  @override
  String get activityHistoryFileStatus => 'Fișier de activitate';

  @override
  String get activityRouteMapSemanticsLabel => 'Harta traseului activității';

  @override
  String get activityHistoryFileAvailable => 'Salvat pe acest dispozitiv';

  @override
  String get activityHistoryFileMissing => 'Indisponibil pe acest dispozitiv';

  @override
  String get recordTab => 'Înregistrează';

  @override
  String get myLocation => 'Locația mea';

  @override
  String get mapSemanticsLabel =>
      'Harta locației dvs. și a traseului înregistrat';

  @override
  String get settingsTab => 'Setări';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® este o marcă înregistrată a lui João Vitória Silva';

  @override
  String get settingsScreen => 'Setări';

  @override
  String get settingsSectionAccount => 'Cont';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionRecording => 'Înregistrare';

  @override
  String get settingsSectionDevices => 'Dispozitive și integrări';

  @override
  String get settingsSectionData => 'Date';

  @override
  String get settingsSectionPrivacySupport => 'Confidențialitate și asistență';

  @override
  String get deviceAccessTitle => 'Acces la dispozitiv';

  @override
  String get deviceAccessSubtitle =>
      'Gestionați locația și accesul la datele de sănătate';

  @override
  String get deviceAccessLocationSection => 'Locație';

  @override
  String get deviceAccessHealthSection => 'Date de sănătate';

  @override
  String get deviceAccessLocationTitle => 'Acces la locație';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Acces la Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Permis';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth este dezactivat';

  @override
  String get deviceAccessBluetoothBlocked => 'Blocat în setările sistemului';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Nu este permis';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Nu este disponibil pe acest dispozitiv';

  @override
  String get deviceAccessChecking => 'Se verifică accesul...';

  @override
  String get deviceAccessLocationServicesOff =>
      'Serviciile de localizare sunt dezactivate';

  @override
  String get deviceAccessLocationAlways => 'Permis tot timpul';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Permis în timpul utilizării aplicației';

  @override
  String get deviceAccessLocationApproximate =>
      'Permis, doar locația aproximativă';

  @override
  String get deviceAccessLocationBlocked => 'Blocat în setările sistemului';

  @override
  String get deviceAccessLocationNotAllowed => 'Nu este permis';

  @override
  String get deviceAccessHealthUnavailable =>
      'Nu este disponibil pe acest dispozitiv';

  @override
  String get deviceAccessHealthRequired => 'Health Connect este necesar';

  @override
  String get deviceAccessHealthSetUp =>
      'Acces la datele de sănătate configurat';

  @override
  String get deviceAccessHealthNeedsAttention => 'Accesul necesită atenție';

  @override
  String get deviceAccessHealthNotAllowed => 'Nu este permis';

  @override
  String get language => 'Limbă';

  @override
  String get languageSystemDefault => 'Implicit de sistem';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Autentificare';

  @override
  String get signInConnectServerSubtitle =>
      'Înregistrați offline acum și sincronizați activitățile mai târziu';

  @override
  String get serverSettingsTitle => 'Setările serverului';

  @override
  String connectedToServer(String server) {
    return 'Conectat la $server';
  }

  @override
  String get loggedIn => 'Autentificat';

  @override
  String get serverNotSecure => 'Nesecurizat (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Serverul dvs. Endurain trebuie actualizat la versiunea $minimumVersion sau mai nouă. Până atunci, activitățile rămân pe acest telefon și vor fi încărcate după actualizare.';
  }

  @override
  String get serverSignInHintBanner =>
      'Activitățile sunt salvate pe acest telefon. Autentificați-vă pe serverul dvs. Endurain pentru a le încărca.';

  @override
  String get serverSignInHintDismiss => 'Ascunde';

  @override
  String get notConfigured => 'Neconfigurat';

  @override
  String get notLoggedIn => 'Neautentificat';

  @override
  String get serverUrl => 'URL server';

  @override
  String get serverProtocol => 'Protocol de server';

  @override
  String get serverUrlHint => 'exemplu.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Conectare la $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Conexiune nesecurizată';

  @override
  String get warnHttpServerUrlMessage =>
      'Acest URL de server folosește HTTP necriptat. Datele dvs. de autentificare și datele vor fi transmise fără criptare. Continuați doar dacă înțelegeți și acceptați riscul.';

  @override
  String get warnHttpServerUrlConfirm => 'Continuă oricum';

  @override
  String get tileServerUrl => 'URL server de dale pentru hartă';

  @override
  String get mapTilesSettingsTitle => 'Dale pentru hartă';

  @override
  String get mapTilesSettingsSubtitle =>
      'Serverul de dale folosit pentru desenarea hărților';

  @override
  String get mapTilesSettingsNote =>
      'Se aplică cât timp sunteți conectat la acest server. La o nouă autentificare este înlocuită de setarea de dale a serverului, dacă există.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Setarea dalelor pentru hartă nu a putut fi încărcată.';

  @override
  String get tryAgain => 'Încearcă din nou';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle =>
      'Gazdă diferită a serverului de dale';

  @override
  String get tileServerHostWarningMessage =>
      'Gazda serverului de dale este diferită de gazda serverului dvs. Endurain. Dalele vor fi încărcate de la un server terț. Doriți să continuați?';

  @override
  String get savedSuccessfully => 'Setările au fost salvate cu succes';

  @override
  String get diagnostics => 'Diagnosticare';

  @override
  String get diagnosticsSubtitle => 'Context local de blocare';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Politica de confidențialitate';

  @override
  String get privacyPolicySubtitle => 'Cum gestionează Endurain datele dvs.';

  @override
  String get openLinkFailed => 'Linkul nu a putut fi deschis';

  @override
  String get diagnosticsTitle => 'Diagnosticare';

  @override
  String get diagnosticsCollection => 'Colectare';

  @override
  String get diagnosticsEnable => 'Colectează diagnostice';

  @override
  String get diagnosticsEnableSubtitle =>
      'Stochează evenimentele și erorile recente ale aplicației pe acest dispozitiv';

  @override
  String get diagnosticsDisabled =>
      'Colectarea diagnosticelor este dezactivată. Activați-o pentru a începe să înregistrați evenimentele și erorile aplicației pe acest dispozitiv.';

  @override
  String get diagnosticsEmpty =>
      'Nu au fost capturate încă date de diagnosticare.';

  @override
  String get diagnosticsCopy => 'Copiază';

  @override
  String get diagnosticsCopied => 'Diagnosticare copiată';

  @override
  String get diagnosticsClear => 'Șterge';

  @override
  String get diagnosticsCleared => 'Diagnosticare ștearsă';

  @override
  String get diagnosticsSummary => 'Rezumat';

  @override
  String get diagnosticsLastUpdated => 'Ultima actualizare';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Evenimente: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Erori: $count';
  }

  @override
  String get diagnosticsEvents => 'Evenimente';

  @override
  String get diagnosticsNoEvents => 'Niciun eveniment capturat';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Eveniment: $event';
  }

  @override
  String get diagnosticsErrors => 'Erori';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Eroare: $type';
  }

  @override
  String get diagnosticsActions => 'Acțiuni';

  @override
  String get diagnosticsRawReport => 'Raport brut';

  @override
  String get healthSyncSettingsTitle => 'Sincronizare date de sănătate';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importați antrenamente de pe platforma dvs. de sănătate';

  @override
  String get healthSyncScreenTitle => 'Sincronizare date de sănătate';

  @override
  String get healthAccessScreenTitle => 'Acces la datele de sănătate';

  @override
  String get healthAccessSettingsSubtitle =>
      'Salvează înregistrările și importă antrenamente';

  @override
  String get healthAccessSaveSection => 'Salvare';

  @override
  String get healthAccessImportSection => 'Import';

  @override
  String get healthAccessImportSignedOut =>
      'Conectați-vă la un server Endurain pentru a importa antrenamente.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS nu le spune aplicațiilor dacă pot citi datele din Sănătate. Dacă lipsesc antrenamente la import, verificați accesul de citire al Endurain în aplicația Sănătate.';

  @override
  String get healthAccessHowToChange => 'Cum modificați accesul';

  @override
  String get healthAccessHowToChangeIos =>
      'Deschideți aplicația Sănătate, atingeți fotografia de profil, apoi Aplicații și servicii și selectați Endurain. Activați ce poate partaja Endurain pentru a vă salva înregistrările și ce poate citi pentru a vă importa antrenamentele.';

  @override
  String get healthAccessAllow => 'Permite accesul';

  @override
  String get healthAccessWorkouts => 'Antrenamente';

  @override
  String get healthAccessWorkoutRoutes => 'Trasee de antrenament';

  @override
  String get healthAccessHeartRate => 'Ritm cardiac';

  @override
  String get healthAccessDistance => 'Distanță';

  @override
  String get healthAccessEnergy => 'Energie consumată';

  @override
  String get healthAccessAllowed => 'Permis';

  @override
  String get healthAccessNeedsAttention => 'Necesită atenție';

  @override
  String get healthAccessManagedBySystem => 'Gestionat în setările sistemului';

  @override
  String get healthAccessBlockedTitle => 'Permite accesul în Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect nu mai întreabă după ce accesul a fost refuzat de două ori. Deschideți Health Connect pentru a permite Endurain să salveze și să citească antrenamente, trasee, distanță și ritm cardiac.';

  @override
  String get healthAccessOpenHealthConnect => 'Deschide Health Connect';

  @override
  String get healthSyncAuthorize => 'Începe importul';

  @override
  String get healthSyncInstallProvider => 'Instalați Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect este necesar pentru a sincroniza antrenamentele. Instalați-l pentru a continua.';

  @override
  String get healthSyncUnsupported =>
      'Sincronizarea datelor de sănătate nu este disponibilă pe acest dispozitiv.';

  @override
  String get healthSyncSelectAll => 'Selectați toate';

  @override
  String get healthSyncClearSelection => 'Deselectați';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importați selecția ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Au fost importate $count de antrenamente.',
      few: 'Au fost importate $count antrenamente.',
      one: 'A fost importat $count antrenament.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Fără traseu GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Este necesar accesul la traseu';

  @override
  String get healthSyncEmptyState =>
      'Nu s-au găsit antrenamente în perioada selectată.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Dacă lipsește un antrenament, verificați în aplicația Sănătate că Endurain are permisiunea de a citi antrenamentele. iOS nu anunță Endurain când acest acces este dezactivat.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Unele antrenamente nu pot fi importate până când nu este acordat accesul la traseele exercițiilor. Deschideți Health Connect → Permisiuni și permiteți traseele exercițiilor pentru Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Antrenamentele în aer liber fără traseu GPS sunt încărcate fără hartă. Dacă aplicația Sănătate afișează un traseu pentru unul dintre ele, în aplicația Sănătate deschideți profilul, apoi Aplicații și servicii, selectați Endurain și activați Trasee de antrenament.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Este posibil ca unele antrenamente mai vechi să lipsească. Dacă nu permiteți „Acces la datele anterioare”, Health Connect partajează numai antrenamentele începând cu 30 de zile înainte de prima dată când ați acordat acces aplicației Endurain.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Antrenamentele mai vechi nu sunt afișate deoarece Endurain poate citi doar istoricul recent din Sănătate. Pentru a le importa, deschideți aplicația Sănătate, atingeți fotografia de profil, apoi Aplicații și servicii, selectați Endurain și permiteți-i să citească tot istoricul.';

  @override
  String get healthSyncReviewAccess => 'Verificați accesul';

  @override
  String get healthSyncAutoSyncTitle => 'Importă automat';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Antrenamentele noi, la deschiderea aplicației și, dacă este permis, în fundal.';

  @override
  String get healthSyncStopImporting => 'Oprește importul';

  @override
  String get healthSyncStopImportingTitle => 'Opriți importul antrenamentelor?';

  @override
  String get healthSyncStopImportingMessage =>
      'Importul automat se dezactivează, iar acest telefon uită ce antrenamente a importat pentru acest server. Activitățile importate rămân în istoric, iar Endurain își păstrează accesul la datele de sănătate.';

  @override
  String get healthSyncBadgeNonImportable => 'Neimportabil';

  @override
  String get healthSaveToggleLabel => 'Salvează înregistrările';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Fiecare antrenament înregistrat pe acest iPhone este adăugat în Apple Health, cu traseul, distanța și pulsul. Apple Watch își salvează singur antrenamentele.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Fiecare antrenament înregistrat pe acest telefon sau pe ceasul Wear OS este adăugat în Health Connect, cu traseul, distanța și pulsul.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain nu are permisiunea de a salva antrenamente.';

  @override
  String get healthSyncViewAvailable => 'Disponibile';

  @override
  String get healthSyncViewImported => 'Importate';

  @override
  String get healthSyncDateRange => 'Perioada antrenamentelor';

  @override
  String get healthSyncRange30Days => 'Ultimele 30 de zile';

  @override
  String get healthSyncRange3Months => 'Ultimele 3 luni';

  @override
  String get healthSyncRange6Months => 'Ultimele 6 luni';

  @override
  String get healthSyncRangeYear => 'Ultimul an';

  @override
  String get healthSyncRangeAll => 'Tot istoricul';

  @override
  String get healthSyncRangeCustom => 'Perioadă personalizată';

  @override
  String get healthSyncImportedEmpty =>
      'Nu există antrenamente importate pentru această conexiune.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importat: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Restaurează';

  @override
  String get healthTab => 'Sănătate';

  @override
  String get healthGroupRecovery => 'Recuperare';

  @override
  String get healthGroupBody => 'Corp';

  @override
  String get healthGroupHabits => 'Obiceiuri zilnice';

  @override
  String get healthMetricSleep => 'Somn';

  @override
  String get healthMetricRestingHeartRate => 'Puls în repaus';

  @override
  String get healthMetricOvernightHrv => 'HRV nocturn';

  @override
  String get healthMetricSkinTemperature => 'Temperatura pielii';

  @override
  String get healthMetricWeight => 'Greutate';

  @override
  String get healthMetricSteps => 'Pași';

  @override
  String get healthMetricWater => 'Apă';

  @override
  String get healthMetricFasting => 'Post';

  @override
  String get healthMetricBowelMovements => 'Tranzit intestinal';

  @override
  String get healthFromBaseline => 'Față de valoarea dvs. obișnuită';

  @override
  String get healthNoDataToday => 'Nu există date azi';

  @override
  String get healthNoDataYet => 'Încă nu există date';

  @override
  String healthTarget(String value) {
    return 'Obiectiv: $value';
  }

  @override
  String get healthNoTarget => 'Fără obiectiv';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent din $target';
  }

  @override
  String get healthBmi => 'IMC';

  @override
  String healthBmiValue(String value) {
    return 'IMC $value';
  }

  @override
  String get healthToday => 'Astăzi';

  @override
  String get healthYesterday => 'Ieri';

  @override
  String healthCountToday(String count) {
    return 'Astăzi: $count';
  }

  @override
  String get healthLastFast => 'Ultimul post';

  @override
  String get healthNotFasting => 'Fără post';

  @override
  String get healthRangeWeek => '7 z';

  @override
  String get healthRangeMonth => '30 z';

  @override
  String get healthRangeQuarter => '90 z';

  @override
  String get healthRangeYear => 'An';

  @override
  String get healthRangeAll => 'Tot';

  @override
  String healthAveragePerDay(String period) {
    return 'Medie pe zi, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Medie, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Cea mai recentă, $day';
  }

  @override
  String get healthBestDay => 'Cea mai bună zi';

  @override
  String get healthBestWeek => 'Cea mai bună săptămână';

  @override
  String get healthBestMonth => 'Cea mai bună lună';

  @override
  String get healthLongestNight => 'Cea mai lungă noapte';

  @override
  String get healthLowest => 'Minim';

  @override
  String get healthHighest => 'Maxim';

  @override
  String get healthDaysOnTarget => 'Zile cu obiectivul atins';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count din $total';
  }

  @override
  String get healthWeightChange => 'Variație';

  @override
  String get healthBodyFat => 'Grăsime corporală';

  @override
  String get healthDays => 'Zile';

  @override
  String get healthNights => 'Nopți';

  @override
  String get healthEntries => 'Înregistrări';

  @override
  String get healthFasts => 'Posturi';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de alte surse',
      few: '$count alte surse',
      one: '$count altă sursă',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Introdus în Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin prin $app';
  }

  @override
  String get healthSourceUnnamed => 'Sursă fără nume';

  @override
  String get healthWeeklyAverages =>
      'Fiecare punct este ziua medie dintr-o săptămână.';

  @override
  String get healthMonthlyAverages =>
      'Fiecare punct este ziua medie dintr-o lună.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Serverul dvs. afișează datele de sănătate din ultimele $count de zile.',
      few:
          'Serverul dvs. afișează datele de sănătate din ultimele $count zile.',
      one: 'Serverul dvs. afișează datele de sănătate din ultima $count zi.',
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
    return '$metric, $period. Medie $average, minim $lowest, maxim $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, tendința recentă';
  }

  @override
  String get healthNoRecords => 'Nu există înregistrări în această perioadă';

  @override
  String get healthGuestTitle => 'Datele dvs. de sănătate, într-un singur loc';

  @override
  String get healthGuestMessage =>
      'Autentificați-vă pe un server Endurain pentru a vedea somnul, greutatea, pașii și altele.';

  @override
  String get healthServerTooOldTitle => 'Actualizați serverul';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Datele dvs. de sănătate vor apărea aici după actualizarea serverului. Acesta rulează Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Încă nu există date de sănătate';

  @override
  String get healthLoadFailedTitle =>
      'Datele dvs. de sănătate nu au putut fi încărcate';

  @override
  String get healthRefreshFailed =>
      'Reîmprospătarea nu a reușit. Aceste valori sunt mai vechi.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Somn de la $start la $end';
  }

  @override
  String get healthAsleep => 'Somn';

  @override
  String healthSleepScore(String score) {
    return 'Scor: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Scor: $score, calculat de Endurain';
  }

  @override
  String get healthStageAwake => 'Treaz';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Ușor';

  @override
  String get healthStageDeep => 'Profund';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de ori',
      few: '$count ori',
      one: '$count dată',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Faze ale somnului, de la $start la $end';
  }

  @override
  String get healthDuringTheNight => 'În timpul nopții';

  @override
  String get healthHeartRate => 'Ritm cardiac';

  @override
  String get healthBloodOxygen => 'Oxigen în sânge';

  @override
  String get healthBreathing => 'Respirație';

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
    return 'Minim: $value';
  }

  @override
  String get healthHrvBalanced => 'Echilibrat';

  @override
  String get healthHrvUnbalanced => 'Dezechilibrat';

  @override
  String get healthHrvLow => 'Scăzut';

  @override
  String get healthHrvPoor => 'Slab';

  @override
  String get healthFastInProgress => 'Post în desfășurare';

  @override
  String healthFastStarted(String time) {
    return 'Început: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Veți atinge obiectivul: $time';
  }

  @override
  String get healthFastTargetReached => 'Obiectiv atins';

  @override
  String get healthFastTotal => 'Posturi';

  @override
  String get healthFastStreak => 'Serie curentă';

  @override
  String get healthFastLongestStreak => 'Cea mai lungă serie';

  @override
  String get healthFastAverage => 'Durată medie';

  @override
  String get healthFastTime => 'Timp total';

  @override
  String get healthFastCompletion => 'Finalizate';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count de zile',
      few: '$count zile',
      one: '$count zi',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'O singură masă pe zi';

  @override
  String get healthFastCustom => 'Personalizat';

  @override
  String get healthFastStatusInProgress => 'În desfășurare';

  @override
  String get healthFastStatusCompleted => 'Finalizat';

  @override
  String get healthFastStatusBroken => 'Întrerupt';

  @override
  String get healthFastStatusCancelled => 'Anulat';

  @override
  String get healthFastsEmpty => 'Încă niciun post';

  @override
  String healthBristolType(String type) {
    return 'Tip Bristol $type';
  }

  @override
  String get healthStoolBrown => 'Maro';

  @override
  String get healthStoolDarkBrown => 'Maro închis';

  @override
  String get healthStoolLightBrown => 'Maro deschis';

  @override
  String get healthStoolYellow => 'Galben';

  @override
  String get healthStoolGreen => 'Verde';

  @override
  String get healthStoolBlack => 'Negru';

  @override
  String get healthStoolRed => 'Roșu';

  @override
  String get healthStoolWhite => 'Alb';

  @override
  String healthWaterOwnNow(String value) {
    return '$value până acum';
  }

  @override
  String get healthAddComposition => 'Adaugă compoziția corporală';

  @override
  String get healthAddStages => 'Adaugă fazele somnului';

  @override
  String get healthEnterTotal => 'Introdu totalul';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Acest moment este în viitor.';

  @override
  String get healthWaterTotal => 'Total pe zi';

  @override
  String get healthFastLength => 'Durată';

  @override
  String get healthOrderUnsavedTitle => 'Renunțați la noua ordine?';

  @override
  String get healthOrderUnsavedMessage => 'Încă nu ați salvat-o.';

  @override
  String get healthLogTitle => 'Ce doriți să înregistrați?';

  @override
  String get healthLogEntry => 'Adaugă o înregistrare';

  @override
  String healthLogMetric(String metric) {
    return 'Înregistrează: $metric';
  }

  @override
  String get healthEditEntry => 'Editează înregistrarea';

  @override
  String get healthDeleteEntry => 'Șterge înregistrarea';

  @override
  String get healthDeleteTitle => 'Ștergeți această înregistrare?';

  @override
  String get healthDeleteMessage =>
      'Va fi ștearsă de pe serverul dvs. Această acțiune nu poate fi anulată.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Va fi ștearsă de pe serverul dvs., dar nu și din $source. Această acțiune nu poate fi anulată.';
  }

  @override
  String get healthDelete => 'Șterge';

  @override
  String get healthDay => 'Ziua';

  @override
  String get healthWokeUpOn => 'Ziua trezirii';

  @override
  String get healthEmptyMessage =>
      'Adăugați prima înregistrare sau importați ce are deja telefonul dvs.';

  @override
  String healthSaveValue(String value) {
    return 'Salvează $value';
  }

  @override
  String get healthFieldRequired => 'Introduceți o valoare.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Introduceți o valoare între $lowest și $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Se salvează ca înregistrare proprie. Endurain o va folosi apoi în locul sursei $source, dacă nu puneți sursa $source pe primul loc în ordinea surselor.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value până acum, sursa: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Apă corporală';

  @override
  String get healthMuscleMass => 'Masă musculară';

  @override
  String get healthBoneMass => 'Masă osoasă';

  @override
  String get healthFellAsleep => 'Adormire';

  @override
  String get healthWokeUp => 'Trezire';

  @override
  String get healthTimeAsleep => 'Timp de somn';

  @override
  String get healthHours => 'Ore';

  @override
  String get healthMinutes => 'Minute';

  @override
  String get healthSleepTooLong => 'Este mai lung decât noaptea.';

  @override
  String get healthStagesTooLong =>
      'Somnul profund, ușor și REM depășesc împreună timpul de somn.';

  @override
  String get healthNotSet => 'Nesetat';

  @override
  String get healthDateTime => 'Dată și oră';

  @override
  String get healthStoolType => 'Tip de scaun Bristol';

  @override
  String get healthBristol1 => '1. Bucăți tari separate';

  @override
  String get healthBristol2 => '2. Formă de cârnat, cu cocoloașe';

  @override
  String get healthBristol3 => '3. Formă de cârnat, cu fisuri';

  @override
  String get healthBristol4 => '4. Formă de cârnat, neted și moale';

  @override
  String get healthBristol5 => '5. Bucăți moi cu margini bine definite';

  @override
  String get healthBristol6 => '6. Păstos, cu margini zdrențuite';

  @override
  String get healthBristol7 => '7. Lichid';

  @override
  String get healthStoolColor => 'Culoare';

  @override
  String get healthNotes => 'Note';

  @override
  String get healthStartFast => 'Începe un post';

  @override
  String get healthEditFast => 'Editează postul';

  @override
  String get healthFastType => 'Tipul de post';

  @override
  String get healthFastStart => 'Început';

  @override
  String get healthFastEnd => 'Sfârșit';

  @override
  String get healthFastResult => 'Rezultat';

  @override
  String get healthFastEndBeforeStart =>
      'Sfârșitul trebuie să fie după început.';

  @override
  String get healthCompleteFast => 'Finalizează postul';

  @override
  String get healthBreakFast => 'Încheie mai devreme';

  @override
  String get healthBreakFastTitle => 'Încheiați acest post mai devreme?';

  @override
  String get healthBreakFastMessage =>
      'Se încheie acum și este salvat ca întrerupt.';

  @override
  String get healthCancelFast => 'Anulează postul';

  @override
  String get healthCancelFastTitle => 'Anulați acest post?';

  @override
  String get healthCancelFastMessage =>
      'Se încheie acum și este salvat ca anulat.';

  @override
  String get healthKeepFasting => 'Continuă postul';

  @override
  String get healthSetTarget => 'Setează obiectivul';

  @override
  String healthTargetTitle(String metric) {
    return 'Obiectiv: $metric';
  }

  @override
  String get healthTargetPerDay => 'Pe zi';

  @override
  String get healthTargetHint => 'Lăsați gol pentru a nu avea un obiectiv.';

  @override
  String get healthUsed => 'Folosită';

  @override
  String get healthDaySourcesNote =>
      'Endurain folosește prima sursă din ordinea dvs. care are o valoare.';

  @override
  String get healthChangeOrder => 'Schimbă ordinea surselor';

  @override
  String get healthSources => 'Surse';

  @override
  String get healthSourcesSubtitle =>
      'De unde provin datele dvs. și ce se folosește mai întâi';

  @override
  String get healthSourcesOrderNote =>
      'Când o zi are mai multe valori, se folosește prima sursă de aici care are una. Acest lucru se aplică și zilelor trecute.';

  @override
  String get healthSaveOrder => 'Salvează ordinea';

  @override
  String get healthOrderSaved => 'Ordinea a fost salvată.';

  @override
  String get healthYourSources => 'Sursele dvs.';

  @override
  String healthSourceSince(String date) {
    return 'Din $date';
  }

  @override
  String get healthRenameSource => 'Redenumește sursa';

  @override
  String get healthSourceName => 'Nume';

  @override
  String get healthSourceNameHint =>
      'Lăsați gol pentru a folosi numele aplicației.';

  @override
  String get sensorsTitle => 'Senzori';

  @override
  String get sensorsSettingsSubtitle =>
      'Monitoare de ritm cardiac și alți senzori externi';

  @override
  String get sensorsHeartRateSection => 'Ritm cardiac';

  @override
  String get sensorsHeartRateHelp =>
      'Asociați un monitor de ritm cardiac Bluetooth pentru a vă vedea ritmul cardiac în timp real.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth este dezactivat. Activați-l pentru a conecta un senzor.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Permiteți accesul la Bluetooth pentru a conecta un senzor.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Acest dispozitiv nu acceptă Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Caută senzori';

  @override
  String get sensorsScanning => 'Se caută…';

  @override
  String get sensorsStopScan => 'Oprește';

  @override
  String get sensorsNoDevices => 'Nu s-au găsit încă senzori de ritm cardiac.';

  @override
  String get sensorsAvailableSection => 'Senzori disponibili';

  @override
  String get sensorsSavedSection => 'Senzor salvat';

  @override
  String get sensorsConnect => 'Conectează';

  @override
  String get sensorsConnecting => 'Se conectează…';

  @override
  String get sensorsConnected => 'Conectat';

  @override
  String get sensorsDisconnect => 'Deconectează';

  @override
  String get sensorsForget => 'Uită';

  @override
  String get sensorsConnectionFailed =>
      'Conectarea a eșuat. Încercați din nou.';

  @override
  String get sensorsPermissionRequired =>
      'Este necesară permisiunea Bluetooth pentru a găsi senzori.';

  @override
  String get sensorsUnknownDevice => 'Senzor necunoscut';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Putere';

  @override
  String get sensorsPowerHelp =>
      'Asociați un senzor de putere Bluetooth pentru a vă vedea puterea în timp real.';

  @override
  String get sensorsNoPowerDevices => 'Nu s-au găsit încă senzori de putere.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Cadență';

  @override
  String get sensorsCadenceHelp =>
      'Asociați un senzor de cadență Bluetooth pentru a vă vedea cadența în timp real.';

  @override
  String get sensorsNoCadenceDevices =>
      'Nu s-au găsit încă senzori de cadență.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Raportare de la distanță a blocărilor';

  @override
  String get diagnosticsRemoteEnable => 'Trimite rapoarte de blocare';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Trimite rapoarte de blocare și de eroare către un server de diagnosticare. Este independent de diagnosticarea locală; puteți activa ambele, una sau niciuna.';

  @override
  String get diagnosticsRemoteActive => 'Rapoartele de blocare sunt trimise';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Raportarea de la distanță a blocărilor nu este disponibilă în această versiune.';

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
  String get unitsTitle => 'Unități';

  @override
  String get unitsSubtitle =>
      'Unități de distanță, viteză, altitudine și greutate';

  @override
  String get unitsSystemDefault => 'Urmează regiunea dispozitivului';

  @override
  String get unitsMetric => 'Metric (km, kg)';

  @override
  String get unitsImperial => 'Imperial (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Serverul a încercat să redirecționeze către o conexiune nesigură. Solicitarea a fost blocată pentru a vă proteja datele de autentificare.';

  @override
  String get errorTooManyRedirects =>
      'Serverul a redirecționat de prea multe ori. Verificați adresa serverului.';

  @override
  String get audioAnnouncementsTitle => 'Anunțuri vocale';

  @override
  String get audioAnnouncementsSubtitle =>
      'Actualizări vocale despre distanță, timp, ritm sau viteză';

  @override
  String get audioAnnouncementsMasterSwitch => 'Anunță progresul activității';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Rostește distanța, timpul, ritmul sau viteza în timpul unei înregistrări';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Reduce alte sunete în timpul vorbirii';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Reduce temporar volumul altor sunete în timpul fiecărui anunț';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Anunță în timpul acestor activități';

  @override
  String get audioAnnouncementsByDistance => 'Distanță';

  @override
  String get audioAnnouncementsByTime => 'Timp';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'La fiecare $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'La fiecare $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Micșorează intervalul';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Mărește intervalul';

  @override
  String get audioAnnouncementsPreview => 'Ascultă un exemplu';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Previzualizarea anunțului nu este disponibilă pe acest dispozitiv';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Modificările se aplică la următoarea înregistrare.';

  @override
  String get recordingViewStats => 'Statistici';

  @override
  String get activitySplitCurrent => 'Segmentul curent';

  @override
  String get activitySplitLast => 'Ultimul segment';

  @override
  String get activityLap => 'Tură';

  @override
  String activityLapNumber(int number) {
    return 'Tura $number';
  }

  @override
  String get activityLapLast => 'Ultima tură';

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
  String get activityLapsHeading => 'Ture';

  @override
  String get recordingScreenSettingsTitle => 'Ecranul de înregistrare';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Ce afișează o înregistrare la pornire';

  @override
  String get recordingScreenSettingsDescription =>
      'Alegeți vizualizarea cu care începe o înregistrare nouă. Puteți comuta oricând între statistici și hartă; comutarea nu modifică această setare.';

  @override
  String get splitSettingsTitle => 'Segmente';

  @override
  String get splitSettingsSubtitle =>
      'Lungimea unui segment pentru fiecare activitate';

  @override
  String get splitSettingsDescription =>
      'Segmentele sunt afișate în timpul înregistrării, iar anunțurile sunt rostite la finalul fiecărui segment.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Activități preferate';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Activitățile afișate primele';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Aceste patru activități sunt afișate primele când alegeți o activitate, în aplicație și pe ceas. Celelalte sunt la Mai multe activități.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Preferata $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Anunțurile sunt rostite la finalul fiecărui segment. Setați lungimea în Segmente.';

  @override
  String get recordingViewMap => 'Hartă';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distanță $distance. Timp $duration. Tură: $lapMetric. Total: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Fără ritm';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value pe kilometru';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value pe milă';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Tura $lap. Timp $duration. Distanță $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Autentificați-vă din nou pentru a importa datele de sănătate.';

  @override
  String get errorHealthDataImportFailed =>
      'Datele de sănătate nu au putut fi importate. Încercați din nou.';

  @override
  String get errorHealthDataRefused =>
      'Serverul nu a acceptat această valoare.';

  @override
  String get errorHealthDataSourceLimit =>
      'Contul dvs. are deja date de sănătate din numărul maxim de aplicații acceptat de server. Datele dintr-o aplicație nouă nu pot fi importate.';

  @override
  String get healthDataTitle => 'Date de sănătate zilnice';

  @override
  String get healthDataSettingsSubtitle =>
      'Importați pașii, somnul, greutatea și apa';

  @override
  String healthDataSetupIntro(String store) {
    return 'Alegeți ce poate citi Endurain din $store și trimite la serverul dvs. Nimic nu se trimite până când nu porniți un import sau nu activați importul automat.';
  }

  @override
  String get healthDataTotalPerDay => 'Total pe zi';

  @override
  String get healthDataSleepAndRecovery => 'Somn și recuperare';

  @override
  String get healthDataSleepDescription =>
      'Faze, ritm cardiac, puls în repaus, HRV, oxigen în sânge, respirație și temperatura pielii din timpul nopții';

  @override
  String get healthDataWeightDescription =>
      'Cu grăsimea corporală, când este măsurată';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Cu grăsimea corporală și apa corporală, când sunt măsurate';

  @override
  String get healthDataHowFarBack => 'Cât de departe în urmă';

  @override
  String get healthDataRange90Days => 'Ultimele 90 de zile';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Se trimit la $server. Endurain nu modifică niciodată aici datele dvs. din $store.';
  }

  @override
  String get healthDataContinue => 'Continuă';

  @override
  String get healthDataAutoSubtitle =>
      'La deschiderea aplicației și, dacă este permis, în fundal';

  @override
  String get healthDataWhatToImport => 'Ce se importă';

  @override
  String get healthDataNothingSelected => 'Nimic selectat';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De zile cu pași',
      few: 'Zile cu pași',
      one: 'Zi cu pași',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De nopți de somn',
      few: 'Nopți de somn',
      one: 'Noapte de somn',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De înregistrări ale greutății',
      few: 'Înregistrări ale greutății',
      one: 'Înregistrare a greutății',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De zile cu apă',
      few: 'Zile cu apă',
      one: 'Zi cu apă',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Încă neimportate';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted de pași',
      few: '$formatted pași',
      one: '$formatted pas',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return 'Somn: $duration';
  }

  @override
  String healthDataWaterValue(String volume) {
    return 'Apă: $volume';
  }

  @override
  String get healthDataImport => 'Importă';

  @override
  String healthDataImportFrom(String store) {
    return 'Importă din $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importă $count de zile',
      few: 'Importă $count zile',
      one: 'Importă $count zi',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Se importă zilele: $done din $total';
  }

  @override
  String get healthDataStop => 'Oprește';

  @override
  String get healthDataStopping => 'Se oprește…';

  @override
  String get healthDataUpToDate => 'La zi';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Ultimul import: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Ultimul import nu s-a finalizat';

  @override
  String get healthDataNoneFound =>
      'Nu s-au găsit date de sănătate în aceste zile.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Este posibil ca accesul Endurain să fie dezactivat. iOS nu anunță aplicațiile când se întâmplă asta.';

  @override
  String get healthDataHowToChangeIos =>
      'Deschideți aplicația Sănătate, atingeți fotografia de profil, apoi Aplicații și servicii și selectați Endurain. Activați datele pe care doriți să le importați.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Nepermis în Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect partajează zilele mai vechi numai dacă permiteți „Acces la datele anterioare”.';

  @override
  String get healthDataHistoryLimitIos =>
      'Zilele mai vechi nu sunt afișate deoarece Endurain poate citi doar istoricul recent din Sănătate. Pentru a le importa, deschideți aplicația Sănătate, atingeți fotografia de profil, apoi Aplicații și servicii, selectați Endurain și permiteți-i să citească tot istoricul.';

  @override
  String healthDataServerLimit(String date) {
    return 'Serverul dvs. acceptă date de sănătate începând cu $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Zile începând cu $date. Importul acoperă întreaga perioadă.';
  }

  @override
  String get healthDataImportedEmpty => 'Încă nu s-a importat nimic.';

  @override
  String get healthDataInstallDescription =>
      'Health Connect este necesar pentru a importa date de sănătate. Instalați-l sau actualizați-l pentru a continua.';

  @override
  String get healthDataSignInTitle =>
      'Autentificați-vă din nou pentru a importa';

  @override
  String get healthDataSignInMessage =>
      'Serverul dvs. trebuie să știe ce aplicație trimite aceste date. V-ați autentificat înainte ca Endurain să îi comunice acest lucru.';

  @override
  String get healthDataSignInKeepsData =>
      'Înregistrările și setările dvs. rămân pe acest telefon.';

  @override
  String get healthDataSignInButton => 'Autentificare din nou';

  @override
  String healthDataFromTo(String from, String to) {
    return 'De la $from la $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Variația temperaturii pielii';
}
