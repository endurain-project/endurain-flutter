// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get error => 'Error';

  @override
  String get ok => 'D\'acord';

  @override
  String get cancel => 'Cancel·la';

  @override
  String get save => 'Desa';

  @override
  String get back => 'Enrere';

  @override
  String get requiredField => 'Aquest camp és obligatori';

  @override
  String get invalidUrl => 'Introduïu un URL vàlid';

  @override
  String get errorActivityUploadFailed => 'No s\'ha pogut penjar l\'activitat';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'No s\'ha pogut penjar l\'activitat: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'El format del fitxer no és compatible';

  @override
  String get errorActivityIngestionInvalidFile =>
      'El fitxer està malmès o no s\'ha pogut llegir';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'No s\'ha trobat cap activitat al fitxer';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Alguna cosa ha anat malament en importar l\'activitat. Torneu-ho a provar.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'El proveïdor d\'activitats no està disponible ara mateix. Torneu-ho a provar més tard.';

  @override
  String get errorActivityUploadNotConfigured =>
      'La pujada d\'activitats encara no està configurada';

  @override
  String get errorActivityGpxCleanupFailed =>
      'No s\'ha pogut suprimir el fitxer temporal de l\'activitat';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'No s\'ha pogut preparar el fitxer per penjar l\'activitat';

  @override
  String get errorActivityLocalActivityNotFound =>
      'No s\'ha pogut trobar aquesta activitat local';

  @override
  String get errorActivityLocalDeleteFailed =>
      'No s\'ha pogut suprimir l\'activitat local';

  @override
  String get errorLocalDataDeleteFailed =>
      'S\'ha tancat la sessió, però no s\'han pogut suprimir algunes dades locals';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Acabeu o descarteu l\'enregistrament actual abans de suprimir les dades locals';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Aquestes dades les ha desat una versió més nova d\'Endurain. Actualitzeu l\'aplicació per obrir-les.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Aquest compte ja s\'està suprimint';

  @override
  String get errorAccountDeletionFailed =>
      'No s\'ha pogut suprimir el compte. Torneu-ho a provar';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Sou l\'únic administrador d\'aquest servidor. Feu que un altre usuari sigui administrador abans de suprimir el vostre compte';

  @override
  String get errorAccountDeletionLoadFailed =>
      'No s\'han pogut carregar les dades del compte. Torneu-ho a provar';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'La contrasenya o el codi no són correctes';

  @override
  String get errorActivityLocalGpxMissing =>
      'El fitxer d\'activitat local no està disponible';

  @override
  String get errorActivityLocalLoadFailed =>
      'No s\'han pogut carregar les activitats locals';

  @override
  String get errorActivityLocalRecordInvalid =>
      'No s\'ha pogut desar aquesta activitat';

  @override
  String get errorActivityLocalSaveFailed =>
      'No s\'ha pogut desar l\'activitat localment';

  @override
  String get errorFetchProvidersFailed =>
      'No s\'han pogut carregar els proveïdors d\'inici de sessió';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'No s\'han pogut carregar els proveïdors d\'inici de sessió: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'No s\'ha pogut carregar la configuració del servidor';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'No s\'ha pogut carregar la configuració del servidor: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'No s\'ha pogut convertir l\'entrenament en un fitxer d\'activitat';

  @override
  String get errorHealthImportFailed =>
      'No s\'ha pogut importar l\'entrenament';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'No s\'ha pogut importar l\'entrenament: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'S\'ha denegat l\'accés a les dades de salut';

  @override
  String get errorHealthUnavailable =>
      'Les dades de salut no estan disponibles en aquest dispositiu';

  @override
  String get errorHealthReadFailed =>
      'No s\'han pogut llegir les dades de salut';

  @override
  String get errorHealthRecordsLoadFailed =>
      'No s\'han pogut carregar les vostres dades de salut. Torneu-ho a provar.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'No s\'ha pogut desar el canvi. Torneu-ho a provar.';

  @override
  String get errorHealthEntryChanged =>
      'Mentrestant, això s\'ha modificat en un altre lloc. Reviseu-ho i torneu a desar.';

  @override
  String get errorHealthEntryExists =>
      'Ja teniu una entrada vostra per a aquest dia. Torneu a desar per modificar-la.';

  @override
  String get errorHealthEntryInvalid =>
      'El servidor no ha acceptat aquests valors. Reviseu-los i torneu-ho a provar.';

  @override
  String get errorHealthFastOverlaps =>
      'Aquest dejuni se solapa amb un altre, o encara n\'hi ha un altre en curs.';

  @override
  String get errorHealthSaveFailed =>
      'No s\'ha pogut desar l\'entrenament a salut';

  @override
  String get errorLoginError => 'No s\'ha pogut iniciar la sessió';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'No s\'ha pogut iniciar la sessió: $details';
  }

  @override
  String get errorLoginFailed => 'Ha fallat l\'inici de sessió';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Ha fallat l\'inici de sessió: $details';
  }

  @override
  String get errorMfaVerificationError =>
      'No s\'ha pogut verificar el codi MFA';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'No s\'ha pogut verificar el codi MFA: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Ha fallat la verificació MFA';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Ha fallat la verificació MFA: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'El servidor no ha retornat cap identificador de sessió';

  @override
  String get errorMfaSessionMissing =>
      'S\'ha perdut la sessió d\'inici de sessió. Torneu a iniciar la sessió.';

  @override
  String get errorSsoCallbackFailed =>
      'No s\'ha pogut completar l\'inici de sessió únic. Torneu-ho a provar.';

  @override
  String get errorNotAuthenticated => 'No heu iniciat la sessió';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'No s\'ha trobat el verificador d\'inici de sessió. Torneu a començar l\'inici de sessió.';

  @override
  String get errorServerUrlNotConfigured =>
      'L\'URL del servidor no està configurat';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Aquest servidor requereix una connexió segura (HTTPS)';

  @override
  String get errorSessionExpired =>
      'La sessió ha caducat. Torneu a iniciar la sessió.';

  @override
  String get errorSsoTokenExchangeError =>
      'No s\'ha pogut completar l\'inici de sessió SSO';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'No s\'ha pogut completar l\'inici de sessió SSO: $details';
  }

  @override
  String get errorTokenExchangeFailed =>
      'Ha fallat l\'intercanvi de testimonis';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Ha fallat l\'intercanvi de testimonis: $details';
  }

  @override
  String get errorRequestTimeout =>
      'La sol·licitud ha esgotat el temps d\'espera. Comproveu la connexió i torneu-ho a provar.';

  @override
  String get errorNetworkUnavailable =>
      'No s\'ha pogut connectar amb el servidor. Comproveu la connexió i l\'adreça del servidor';

  @override
  String get errorSecureConnectionFailed =>
      'No s\'ha pogut establir una connexió segura amb el servidor. Comproveu que el seu certificat sigui vàlid i de confiança en aquest dispositiu, i que la data i l\'hora del dispositiu siguin correctes.';

  @override
  String get errorServerUpgradeInProgress =>
      'El servidor s\'està actualitzant. Torneu-ho a provar més tard.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Aquest servidor executa una versió antiga d\'Endurain. L\'aplicació necessita Endurain $minimumVersion o posterior.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'No es pot suprimir de l\'emmagatzematge segur. És possible que l\'emmagatzematge del dispositiu no estigui disponible.';

  @override
  String get errorSecureStorageReadFailed =>
      'No es pot llegir de l\'emmagatzematge segur. És possible que l\'emmagatzematge del dispositiu no estigui disponible.';

  @override
  String get errorSecureStorageWriteFailed =>
      'No es pot escriure a l\'emmagatzematge segur. És possible que l\'emmagatzematge del dispositiu no estigui disponible.';

  @override
  String get errorSettingSaveFailed =>
      'No s\'ha pogut desar aquesta configuració';

  @override
  String get errorUnexpectedResponseFormat =>
      'El servidor ha retornat una resposta inesperada';

  @override
  String get errorUnsupportedHttpMethod => 'Mètode HTTP no admès';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Mètode HTTP no admès: $details';
  }

  @override
  String get errorSignUpFailed => 'No s\'ha pogut crear el compte';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'No s\'ha pogut crear el compte: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'No s\'ha pogut tornar a enviar el correu de verificació. Torneu-ho a provar més tard.';

  @override
  String get errorSignUpUsernameTaken => 'Aquest nom d\'usuari ja està agafat';

  @override
  String get errorSignUpDisabled => 'Aquest servidor no accepta comptes nous';

  @override
  String get errorSignUpStepUnsupported =>
      'El servidor ha respost al registre amb un pas que aquesta versió de l\'aplicació no admet. Actualitzeu l\'aplicació i torneu-ho a provar.';

  @override
  String get errorLoginInvalidCredentials =>
      'El nom d\'usuari o la contrasenya són incorrectes. Si us heu registrat fa poc, pot ser que el compte encara estigui pendent de la verificació del correu o de l\'aprovació d\'un administrador.';

  @override
  String get loginTitle => 'Inici de sessió';

  @override
  String get login => 'Inicia la sessió';

  @override
  String get logout => 'Tanca la sessió';

  @override
  String get logoutConfirmTitle => 'Tanca la sessió';

  @override
  String get logoutConfirmMessage => 'Segur que voleu tancar la sessió?';

  @override
  String get legacyDataTitle =>
      'Activitats d\'abans de l\'actualització del servidor';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Aquest dispositiu té activitats desades per a un compte d\'aquest servidor d\'abans que s\'actualitzés. Són vostres, $username? Si ho són, les que encara estan pendents es pujaran al vostre compte.';
  }

  @override
  String get legacyDataMessage =>
      'Aquest dispositiu té activitats desades per a un compte d\'aquest servidor d\'abans que s\'actualitzés. Pertanyen al compte amb què acabeu d\'iniciar la sessió? Si és així, les que encara estan pendents s\'hi pujaran.';

  @override
  String get legacyDataConfirm => 'Són meves';

  @override
  String get legacyDataDecline => 'No són meves';

  @override
  String get errorActivityUploadLimit =>
      'El servidor té massa pujades vostres en curs. L\'aplicació ho tornarà a provar més tard.';

  @override
  String get errorPasswordChangeFailed =>
      'No s\'ha pogut canviar la contrasenya';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'No s\'ha pogut canviar la contrasenya: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Aquest servidor ha demanat un pas d\'inici de sessió que aquesta versió de l\'aplicació no admet. Actualitzeu l\'aplicació i torneu-ho a provar.';

  @override
  String get errorSsoEmailMissing =>
      'El vostre proveïdor d\'identitat no ha compartit cap adreça electrònica, i cal per crear el vostre compte.';

  @override
  String get errorSsoEmailUnverified =>
      'El vostre proveïdor d\'identitat no ha verificat la vostra adreça electrònica. Verifiqueu-la allà i torneu-ho a provar.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Cap compte no coincideix amb aquest inici de sessió, i aquest servidor no crea comptes automàticament. Pregunteu a l\'administrador.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Un compte ja fa servir aquesta adreça electrònica, però aquest proveïdor no hi pot iniciar la sessió. Inicieu la sessió d\'una altra manera o pregunteu a l\'administrador.';

  @override
  String get errorSsoApprovalPending =>
      'El vostre compte espera l\'aprovació d\'un administrador.';

  @override
  String get errorSsoAccountDisabled =>
      'Aquest compte està desactivat. Poseu-vos en contacte amb l\'administrador.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Aquest servidor no permet l\'inici de sessió únic des d\'aquesta aplicació. Demaneu a l\'administrador que afegeixi com.endurain.endurain:/auth/sso/callback a ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'El vostre administrador exigeix la verificació en dos passos. Configureu-la a l\'aplicació web d\'Endurain i torneu-ho a provar.';

  @override
  String get errorActivityFileTooLarge =>
      'El fitxer de l\'activitat és massa gran per a aquest servidor';

  @override
  String get errorActivityUnsupportedFileType =>
      'Aquest servidor no accepta aquest tipus de fitxer d\'activitat';

  @override
  String get errorTooManyRequests =>
      'Massa intents. Espereu un moment i torneu-ho a provar.';

  @override
  String get passwordChangeTitle => 'Trieu una contrasenya nova';

  @override
  String get passwordChangeMessage =>
      'Un administrador ha definit la vostra contrasenya. Trieu-ne una de nova per acabar d\'iniciar la sessió.';

  @override
  String get newPassword => 'Contrasenya nova';

  @override
  String get confirmNewPassword => 'Confirmeu la contrasenya nova';

  @override
  String get passwordsDoNotMatch => 'Les contrasenyes no coincideixen';

  @override
  String get changePassword => 'Canvia la contrasenya';

  @override
  String get logoutServerFailedWarning =>
      'No s\'ha pogut tancar la sessió al servidor, però s\'ha tancat localment';

  @override
  String get logoutAndDeleteLocalData =>
      'Tanca la sessió i suprimeix les dades locals';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Se suprimiran les activitats, les rutes, les importacions de salut i les sessions del rellotge desades en aquest dispositiu, incloses les activitats que encara no s\'han pujat. Aquesta acció no es pot desfer.';

  @override
  String get deleteAccount => 'Suprimeix el compte';

  @override
  String get deleteAccountWarning =>
      'Això suprimeix de manera permanent el vostre compte d\'Endurain i tot el que el servidor en conserva: activitats, dades de salut, equipament i configuració. Les activitats i les importacions de salut emmagatzemades en aquest dispositiu també se suprimeixen.';

  @override
  String get deleteAccountInWebApp =>
      'El vostre compte inicia la sessió mitjançant un proveïdor d\'identitat, de manera que la supressió es confirma amb un nou inici de sessió a l\'aplicació web d\'Endurain. Obriu l\'aplicació web i suprimiu el compte a la configuració de seguretat. Després, useu aquí «Tanca la sessió i suprimeix les dades locals» per eliminar el que conserva aquest dispositiu.';

  @override
  String get deleteAccountOpenWebApp => 'Obre l\'aplicació web';

  @override
  String get deleteAccountConfirmTitle => 'Voleu suprimir el compte?';

  @override
  String get deleteAccountConfirmMessage =>
      'El vostre compte i totes les seves dades se suprimiran de manera permanent. Aquesta acció no es pot desfer.';

  @override
  String get deleteAccountDone => 'S\'ha suprimit el compte.';

  @override
  String get ssoBrowserLaunchFailed =>
      'No s\'ha pogut obrir l\'inici de sessió SSO al navegador del sistema';

  @override
  String ssoSignInWith(String provider) {
    return 'Inicia la sessió amb $provider';
  }

  @override
  String get ssoOrDivider => 'O';

  @override
  String get next => 'Següent';

  @override
  String get username => 'Nom d\'usuari';

  @override
  String get usernameHint => 'Introduïu el vostre nom d\'usuari';

  @override
  String get password => 'Contrasenya';

  @override
  String get passwordHint => 'Introduïu la vostra contrasenya';

  @override
  String get showPassword => 'Mostra la contrasenya';

  @override
  String get mfaTitle => 'Autenticació de dos factors';

  @override
  String get mfaCode => 'Codi MFA';

  @override
  String get mfaCodeHint => 'Introduïu el codi de 6 dígits';

  @override
  String get mfaCodeRequired => 'Introduïu el codi MFA';

  @override
  String get mfaBackupCode => 'Codi de reserva';

  @override
  String get mfaBackupCodeHint =>
      'Introduïu un dels vostres codis de reserva de 8 caràcters';

  @override
  String get mfaUseBackupCode => 'Utilitza un codi de reserva';

  @override
  String get mfaUseAuthenticatorCode =>
      'Utilitza un codi de l\'aplicació d\'autenticació';

  @override
  String get verify => 'Verifica';

  @override
  String get signUpLink => 'No teniu compte? Registreu-vos';

  @override
  String get signUpCreateAccount => 'Crea un compte';

  @override
  String get signUpName => 'Nom';

  @override
  String get signUpEmail => 'Correu electrònic';

  @override
  String get signUpConfirmPassword => 'Confirmeu la contrasenya';

  @override
  String get signUpPasswordFromEmail =>
      'Triareu la contrasenya des de l\'enllaç que us enviarem per correu electrònic.';

  @override
  String get signUpInvalidUsername =>
      'Feu servir només les lletres a–z sense accents, números, punts, guionets i guions baixos';

  @override
  String get signUpInvalidEmail => 'Introduïu una adreça electrònica vàlida';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Feu servir almenys $min caràcters';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Consulteu el correu. Obriu l\'enllaç que hem enviat a $email per verificar l\'adreça i triar la contrasenya.';
  }

  @override
  String get signUpAwaitApproval =>
      'S\'ha creat el compte. Un administrador l\'ha d\'aprovar abans que pugueu iniciar la sessió.';

  @override
  String get signUpReady =>
      'S\'ha creat el compte. Ja podeu iniciar la sessió.';

  @override
  String get signUpBackToLogin => 'Torna a l\'inici de sessió';

  @override
  String get signUpResendVerification =>
      'Torna a enviar el correu de verificació';

  @override
  String get signUpResendSent =>
      'Si aquesta adreça està pendent de verificació, us arribarà un correu nou.';

  @override
  String get activityDiscard => 'Descarta';

  @override
  String get activityDiscardConfirmMessage =>
      'Això suprimirà els punts enregistrats d\'aquesta activitat.';

  @override
  String get activityDiscardConfirmTitle => 'Voleu descartar l\'activitat?';

  @override
  String get activityLocationPermissionDenied =>
      'Cal permís d\'ubicació per enregistrar una activitat.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'El permís d\'ubicació està bloquejat. Obriu la configuració per permetre l\'accés a la ubicació.';

  @override
  String get activityLocationPrecisionRequired =>
      'Per enregistrar cal la ubicació precisa. Obriu la configuració per permetre la ubicació precisa.';

  @override
  String get activityLocationServiceDisabled =>
      'Els serveis d\'ubicació estan desactivats.';

  @override
  String get activityLocationStreamFailed =>
      'Les actualitzacions d\'ubicació s\'han aturat inesperadament.';

  @override
  String get activityGpxGenerationFailed =>
      'No s\'ha pogut crear el fitxer GPX de l\'activitat.';

  @override
  String get activityLocalSaveFailed =>
      'No s\'ha pogut desar aquesta activitat en aquest dispositiu.';

  @override
  String get activityOpenSettings => 'Obre la configuració';

  @override
  String get activityPause => 'Pausa';

  @override
  String get activityRecordingEmpty => 'No s\'ha enregistrat cap punt GPS.';

  @override
  String get activityRecordingFailed => 'L\'enregistrament ha fallat.';

  @override
  String get activityResume => 'Reprèn';

  @override
  String get activityRetryUpload => 'Torna a provar la pujada';

  @override
  String get activityDone => 'Fet';

  @override
  String get activityViewHistory => 'Mostra l\'historial';

  @override
  String get activityDeleteLocal => 'Suprimeix la còpia local';

  @override
  String get activityExportFile => 'Comparteix el fitxer d\'activitat';

  @override
  String get activityExportFileSubject => 'Activitat d\'Endurain';

  @override
  String get activityDeleteLocalConfirmTitle =>
      'Voleu suprimir l\'activitat local?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Això elimina el registre de l\'activitat local i el fitxer d\'activitat d\'aquest dispositiu.';

  @override
  String get activityStart => 'Inicia';

  @override
  String get activityTrackingNotificationTitle => 'Enregistrant activitat';

  @override
  String get activityTrackingNotificationText =>
      'Endurain està fent el seguiment de la vostra ubicació per enregistrar aquesta activitat.';

  @override
  String get activityStatDistance => 'Distància';

  @override
  String get activityStatDuration => 'Temps';

  @override
  String get activityStatElapsedTime => 'Temps transcorregut';

  @override
  String get activityStatSpeed => 'Velocitat';

  @override
  String get activityStatPace => 'Ritme';

  @override
  String get activityStatMaxSpeed => 'Velocitat màxima';

  @override
  String get activityStatElevationGain => 'Desnivell positiu';

  @override
  String get activityStatHeartRate => 'Freqüència cardíaca';

  @override
  String get activityStatAvgHeartRate => 'Freqüència cardíaca mitjana';

  @override
  String get activityStatPower => 'Potència';

  @override
  String get activityStatAvgPower => 'Potència mitjana';

  @override
  String get activityStatCadence => 'Cadència';

  @override
  String get activityStatAvgCadence => 'Cadència mitjana';

  @override
  String get activityStop => 'Atura';

  @override
  String get activityStopAndSave => 'Atura i desa';

  @override
  String get activityStopConfirmMessage =>
      'Trieu si voleu conservar aquest enregistrament o descartar-lo.';

  @override
  String get activityStopConfirmTitle => 'Voleu finalitzar l\'activitat?';

  @override
  String get activityStopping => 'Aturant';

  @override
  String get activityTypeHike => 'Excursió';

  @override
  String get activityTypeLabel => 'Tipus d\'activitat';

  @override
  String get activityTypeOther => 'Altres';

  @override
  String get activityTypeRide => 'Ciclisme';

  @override
  String get activityTypeRun => 'Cursa';

  @override
  String get activityTypeWalk => 'Caminada';

  @override
  String get activityTypeTrailRun => 'Cursa de muntanya';

  @override
  String get activityTypeTrackRun => 'Cursa en pista';

  @override
  String get activityTypeGravelRide => 'Ciclisme de gravel';

  @override
  String get activityTypeMtbRide => 'Ciclisme de muntanya';

  @override
  String get activityTypeCommutingRide => 'Ciclisme urbà';

  @override
  String get activityTypeEbikeRide => 'Bicicleta elèctrica';

  @override
  String get activityTypeEbikeMountainRide => 'Bicicleta de muntanya elèctrica';

  @override
  String get activityTypeSnowShoeing => 'Raquetes de neu';

  @override
  String get activityTypeSailing => 'Vela';

  @override
  String get activityTypeRowing => 'Rem';

  @override
  String get activityTypeKayaking => 'Caiac';

  @override
  String get activityTypeStandUpPaddling => 'Paddle surf';

  @override
  String get activityTypeSurf => 'Surf';

  @override
  String get activityTypeWindsurf => 'Windsurf';

  @override
  String get activityTypeOpenWaterSwimming => 'Natació en aigües obertes';

  @override
  String get activityTypeAlpineSki => 'Esquí alpí';

  @override
  String get activityTypeNordicSki => 'Esquí nòrdic';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Patinatge sobre gel';

  @override
  String get activityTypeInlineSkating => 'Patinatge en línia';

  @override
  String get activityTypeGroupRunning => 'Córrer';

  @override
  String get activityTypeGroupCycling => 'Ciclisme';

  @override
  String get activityTypeGroupWalking => 'Caminada i excursions';

  @override
  String get activityTypeGroupWater => 'Esports aquàtics';

  @override
  String get activityTypeGroupWinter => 'Esports d\'hivern';

  @override
  String get activityTypeMore => 'Més activitats';

  @override
  String get activityUploadFailed => 'Ha fallat la pujada';

  @override
  String get activityUploadCleanupFailed => 'Penjada, però ha fallat la neteja';

  @override
  String get activityUploadReady => 'A punt per penjar';

  @override
  String get activityUploadAwaitingSignIn =>
      'Desada en aquest dispositiu. Es pujarà quan inicieu la sessió.';

  @override
  String get activityUploaded => 'Penjada';

  @override
  String get activityUploading => 'Penjant';

  @override
  String get activityUploadStatusPending => 'Pendent';

  @override
  String get activityUploadStatusUploaded => 'Penjada';

  @override
  String get activityUploadStatusFailed => 'Ha fallat';

  @override
  String get activityHistoryTitle => 'Historial d\'activitats';

  @override
  String get activityHistorySettingsSubtitle =>
      'Activitats completades desades en aquest dispositiu';

  @override
  String get activityRetainUploadedFiles =>
      'Conserva els fitxers d\'activitat penjats';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Desa els fitxers d\'activitat completats a l\'emmagatzematge privat de l\'aplicació després de penjar-los.';

  @override
  String get activityAutoPauseTitle => 'Pausa automàtica';

  @override
  String get activityAutoPauseSubtitle =>
      'Fa una pausa automàticament quan deixeu de moure-us';

  @override
  String get activityAutoPauseToggleLabel => 'Pausa automàticament';

  @override
  String get activityAutoPauseToggleDescription =>
      'Posa en pausa l\'enregistrament quan deixeu de moure-us i el reprèn quan us torneu a moure.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Trieu quant de temps sense moviment cal esperar abans de fer una pausa.';

  @override
  String get activityAutoPauseWearOsNote =>
      'L\'app de Wear OS també fa servir aquest ajust. Es posa en pausa tan bon punt us atureu, sense l\'espera. La pausa automàtica només funciona amb les activitats que el rellotge admet. Un entrenament ja iniciat al rellotge manté l\'ajust amb què va començar.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'L\'app de l\'Apple Watch també fa servir aquests ajustos. Un entrenament ja iniciat al rellotge manté l\'ajust amb què va començar.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds segons';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Freqüència cardíaca d\'Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Enregistra la freqüència cardíaca de dispositius com els AirPods Pro 3. En iniciar un enregistrament s\'acaba l\'entrenament en curs en una altra app. No s\'utilitza mentre hi ha connectat un sensor de freqüència cardíaca Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Voleu fer servir la freqüència cardíaca d\'Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Això enregistra la freqüència cardíaca de dispositius com els AirPods Pro 3. iOS només ho permet mentre Endurain executa un entrenament, cosa que acaba qualsevol entrenament en curs en una altra app. Ho podeu canviar més endavant a Configuració > Sensors.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Fes-la servir';

  @override
  String get activityHealthHeartRateQuestionDecline => 'No la facis servir';

  @override
  String get activityAutoPausedIndicator => 'En pausa automàtica';

  @override
  String get activityPausedIndicator => 'En pausa';

  @override
  String get activityLiveActivityStale =>
      'Obriu Endurain per continuar l\'enregistrament';

  @override
  String get startCountdownSettingsTitle => 'Compte enrere d\'inici';

  @override
  String get startCountdownSettingsSubtitle =>
      'Compte enrere abans de començar a enregistrar';

  @override
  String get startCountdownToggleLabel => 'Compte enrere abans de començar';

  @override
  String get startCountdownToggleDescription =>
      'Us dona temps per desar el telèfon abans que comenci l\'enregistrament.';

  @override
  String get startCountdownDurationHelperText =>
      'Trieu quant dura el compte enrere.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds segons';
  }

  @override
  String get startCountdownVoiceLabel => 'Llegeix el compte enrere en veu alta';

  @override
  String get startCountdownVoiceDescription =>
      'Llegeix en veu alta els últims segons i avisa quan l\'enregistrament ha començat.';

  @override
  String get activityStartCountdownTitle =>
      'L\'enregistrament comença d\'aquí a';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Segons restants: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Comença ara';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Enregistrament iniciat';

  @override
  String get audioAnnouncementsAutoPaused => 'Enregistrament en pausa';

  @override
  String get audioAnnouncementsAutoResumed => 'Enregistrament reprès';

  @override
  String get activityHistoryEmpty =>
      'No hi ha activitats completades desades en aquest dispositiu.';

  @override
  String get activityHistoryLoadFailed =>
      'No s\'han pogut carregar les activitats locals.';

  @override
  String get activityHistoryRefresh => 'Actualitza';

  @override
  String get activityHistoryLocalActivities => 'Activitats locals';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Durada: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distància: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Pujada: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Carrega\'n més';

  @override
  String get activityHistoryDetailsTitle => 'Detalls de l\'activitat';

  @override
  String get activityHistoryDetailsMissing =>
      'Aquesta activitat local ja no està disponible.';

  @override
  String get activityHistorySummary => 'Resum';

  @override
  String get activityHistoryActions => 'Accions';

  @override
  String get activityHistoryType => 'Tipus';

  @override
  String get activityHistoryStartedAt => 'Inici';

  @override
  String get activityHistoryEndedAt => 'Fi';

  @override
  String get activityHistoryDurationLabel => 'Durada';

  @override
  String get activityHistoryDistanceLabel => 'Distància';

  @override
  String get activityHistoryAverageSpeed => 'Velocitat mitjana';

  @override
  String get activityHistoryPointCount => 'Punts GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Pujada';

  @override
  String get activityHistoryFileStatus => 'Fitxer d\'activitat';

  @override
  String get activityRouteMapSemanticsLabel =>
      'Mapa de la ruta de l\'activitat';

  @override
  String get activityHistoryFileAvailable => 'Desat en aquest dispositiu';

  @override
  String get activityHistoryFileMissing => 'No disponible en aquest dispositiu';

  @override
  String get recordTab => 'Gravar';

  @override
  String get myLocation => 'La meva ubicació';

  @override
  String get mapSemanticsLabel =>
      'Mapa de la vostra ubicació i de la ruta enregistrada';

  @override
  String get settingsTab => 'Configuració';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® és una marca registrada de João Vitória Silva';

  @override
  String get settingsScreen => 'Configuració';

  @override
  String get settingsSectionAccount => 'Compte';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionRecording => 'Enregistrament';

  @override
  String get settingsSectionDevices => 'Dispositius i integracions';

  @override
  String get settingsSectionData => 'Dades';

  @override
  String get settingsSectionPrivacySupport => 'Privadesa i assistència';

  @override
  String get deviceAccessTitle => 'Accés al dispositiu';

  @override
  String get deviceAccessSubtitle =>
      'Gestioneu la ubicació i l\'accés a les dades de salut';

  @override
  String get deviceAccessLocationSection => 'Ubicació';

  @override
  String get deviceAccessHealthSection => 'Dades de salut';

  @override
  String get deviceAccessLocationTitle => 'Accés a la ubicació';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Accés al Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Permès';

  @override
  String get deviceAccessBluetoothOff => 'El Bluetooth està desactivat';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Bloquejat a la configuració del sistema';

  @override
  String get deviceAccessBluetoothNotAllowed => 'No es permet';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'No disponible en aquest dispositiu';

  @override
  String get deviceAccessChecking => 'S\'està comprovant l\'accés...';

  @override
  String get deviceAccessLocationServicesOff =>
      'Els serveis d\'ubicació estan desactivats';

  @override
  String get deviceAccessLocationAlways => 'Permès tot el temps';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Permès mentre s\'utilitza l\'aplicació';

  @override
  String get deviceAccessLocationApproximate =>
      'Permès, només ubicació aproximada';

  @override
  String get deviceAccessLocationBlocked =>
      'Bloquejat a la configuració del sistema';

  @override
  String get deviceAccessLocationNotAllowed => 'No es permet';

  @override
  String get deviceAccessHealthUnavailable =>
      'No disponible en aquest dispositiu';

  @override
  String get deviceAccessHealthRequired => 'Es requereix Health Connect';

  @override
  String get deviceAccessHealthSetUp => 'Accés a les dades de salut configurat';

  @override
  String get deviceAccessHealthNeedsAttention => 'L\'accés requereix atenció';

  @override
  String get deviceAccessHealthNotAllowed => 'No es permet';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystemDefault => 'Predeterminat del sistema';

  @override
  String get serverSettings => 'Servidor';

  @override
  String get signInConnectServer => 'Inicia la sessió';

  @override
  String get signInConnectServerSubtitle =>
      'Enregistreu sense connexió ara i sincronitzeu les activitats més tard';

  @override
  String get serverSettingsTitle => 'Configuració del servidor';

  @override
  String connectedToServer(String server) {
    return 'Connectat a $server';
  }

  @override
  String get loggedIn => 'Sessió iniciada';

  @override
  String get serverNotSecure => 'No segur (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Cal actualitzar el vostre servidor d\'Endurain a la versió $minimumVersion o posterior. Fins aleshores, les activitats es queden en aquest telèfon i es pujaran després de l\'actualització.';
  }

  @override
  String get serverSignInHintBanner =>
      'Les activitats es desen en aquest telèfon. Inicieu la sessió al vostre servidor d\'Endurain per pujar-les.';

  @override
  String get serverSignInHintDismiss => 'Amaga';

  @override
  String get notConfigured => 'No configurat';

  @override
  String get notLoggedIn => 'Sessió no iniciada';

  @override
  String get serverUrl => 'URL del servidor';

  @override
  String get serverProtocol => 'Protocol del servidor';

  @override
  String get serverUrlHint => 'exemple.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'S\'està iniciant la sessió a $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Connexió insegura';

  @override
  String get warnHttpServerUrlMessage =>
      'Aquest URL del servidor utilitza HTTP sense xifrar. Les vostres credencials i dades es transmetran sense xifratge. Continueu només si enteneu i accepteu el risc.';

  @override
  String get warnHttpServerUrlConfirm => 'Continua igualment';

  @override
  String get tileServerUrl => 'URL del servidor de tessel·les del mapa';

  @override
  String get mapTilesSettingsTitle => 'Tessel·les del mapa';

  @override
  String get mapTilesSettingsSubtitle =>
      'Servidor de tessel·les per dibuixar els mapes';

  @override
  String get mapTilesSettingsNote =>
      'S\'aplica mentre esteu connectat a aquest servidor. Si torneu a iniciar la sessió, se substitueix per la configuració de tessel·les del vostre servidor, si en té.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'No s\'ha pogut carregar la configuració de tessel·les del mapa.';

  @override
  String get tryAgain => 'Torna-ho a provar';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Servidor de tessel·les diferent';

  @override
  String get tileServerHostWarningMessage =>
      'L\'amfitrió del servidor de tessel·les és diferent del del vostre servidor Endurain. Les tessel·les es carregaran des d\'un servidor de tercers. Voleu continuar?';

  @override
  String get savedSuccessfully => 'La configuració s\'ha desat correctament';

  @override
  String get diagnostics => 'Diagnòstics';

  @override
  String get diagnosticsSubtitle => 'Context local de fallades';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Política de privadesa';

  @override
  String get privacyPolicySubtitle => 'Com gestiona Endurain les vostres dades';

  @override
  String get openLinkFailed => 'No s\'ha pogut obrir l\'enllaç';

  @override
  String get diagnosticsTitle => 'Diagnòstics';

  @override
  String get diagnosticsCollection => 'Recopilació';

  @override
  String get diagnosticsEnable => 'Recopila diagnòstics';

  @override
  String get diagnosticsEnableSubtitle =>
      'Desa els esdeveniments i errors recents de l\'aplicació en aquest dispositiu';

  @override
  String get diagnosticsDisabled =>
      'La recopilació de diagnòstics està desactivada. Activeu-la per començar a capturar esdeveniments i errors de l\'aplicació en aquest dispositiu.';

  @override
  String get diagnosticsEmpty => 'Encara no s\'ha capturat cap diagnòstic.';

  @override
  String get diagnosticsCopy => 'Copia';

  @override
  String get diagnosticsCopied => 'Diagnòstics copiats';

  @override
  String get diagnosticsClear => 'Esborra';

  @override
  String get diagnosticsCleared => 'Diagnòstics esborrats';

  @override
  String get diagnosticsSummary => 'Resum';

  @override
  String get diagnosticsLastUpdated => 'Darrera actualització';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Esdeveniments: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Errors: $count';
  }

  @override
  String get diagnosticsEvents => 'Esdeveniments';

  @override
  String get diagnosticsNoEvents => 'No s\'ha capturat cap esdeveniment';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Esdeveniment: $event';
  }

  @override
  String get diagnosticsErrors => 'Errors';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Error: $type';
  }

  @override
  String get diagnosticsActions => 'Accions';

  @override
  String get diagnosticsRawReport => 'Informe en brut';

  @override
  String get healthSyncSettingsTitle => 'Sincronització de salut';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importa entrenaments des de la vostra plataforma de salut';

  @override
  String get healthSyncScreenTitle => 'Sincronització de salut';

  @override
  String get healthAccessScreenTitle => 'Accés a les dades de salut';

  @override
  String get healthAccessSettingsSubtitle =>
      'Desa els enregistraments i importa entrenaments';

  @override
  String get healthAccessSaveSection => 'Desar';

  @override
  String get healthAccessImportSection => 'Importar';

  @override
  String get healthAccessImportSignedOut =>
      'Inicieu la sessió en un servidor d\'Endurain per importar entrenaments.';

  @override
  String get healthAccessReadNoticeIos =>
      'L\'iOS no indica a les aplicacions si poden llegir les dades de Salut. Si falten entrenaments en importar, comproveu l\'accés de lectura de l\'Endurain a l\'aplicació Salut.';

  @override
  String get healthAccessHowToChange => 'Com canviar l\'accés';

  @override
  String get healthAccessHowToChangeIos =>
      'Obriu l\'aplicació Salut, toqueu la vostra foto de perfil, després Aplicacions i serveis, i seleccioneu Endurain. Activeu el que l\'Endurain pot compartir per desar els enregistraments i el que pot llegir per importar els entrenaments.';

  @override
  String get healthAccessAllow => 'Permet l\'accés';

  @override
  String get healthAccessWorkouts => 'Entrenaments';

  @override
  String get healthAccessWorkoutRoutes => 'Rutes d\'entrenament';

  @override
  String get healthAccessHeartRate => 'Freqüència cardíaca';

  @override
  String get healthAccessDistance => 'Distància';

  @override
  String get healthAccessEnergy => 'Energia cremada';

  @override
  String get healthAccessAllowed => 'Permès';

  @override
  String get healthAccessNeedsAttention => 'Necessita atenció';

  @override
  String get healthAccessManagedBySystem =>
      'Gestionat a la configuració del sistema';

  @override
  String get healthAccessBlockedTitle => 'Permet l\'accés a Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect deixa de preguntar després que l\'accés s\'hagi denegat dues vegades. Obriu Health Connect per permetre que l\'Endurain desi i llegeixi entrenaments, rutes, distància i freqüència cardíaca.';

  @override
  String get healthAccessOpenHealthConnect => 'Obre Health Connect';

  @override
  String get healthSyncAuthorize => 'Comença a importar';

  @override
  String get healthSyncInstallProvider => 'Instal·la Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Es requereix Health Connect per sincronitzar els entrenaments. Instal·leu-lo per continuar.';

  @override
  String get healthSyncUnsupported =>
      'La sincronització de salut no està disponible en aquest dispositiu.';

  @override
  String get healthSyncSelectAll => 'Selecciona-ho tot';

  @override
  String get healthSyncClearSelection => 'Esborra';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importa els seleccionats ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'S\'han importat $count entrenaments.',
      one: 'S\'ha importat $count entrenament.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'No hi ha ruta GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Cal accés a la ruta';

  @override
  String get healthSyncEmptyState =>
      'No s\'ha trobat cap entrenament en el període seleccionat.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Si falta un entrenament, comproveu a l\'aplicació Salut que Endurain tingui permís per llegir els entrenaments. iOS no avisa Endurain quan aquest accés està desactivat.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Alguns entrenaments no es poden importar fins que es concedeixi l\'accés a les rutes d\'exercici. Obriu Health Connect → Permisos i permeteu les rutes d\'exercici per a Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Els entrenaments a l\'aire lliure sense ruta GPS es pugen sense mapa. Si l\'aplicació Salut mostra una ruta per a algun, obriu el vostre perfil a l\'aplicació Salut, després Aplicacions i serveis, seleccioneu Endurain i activeu les rutes d\'entrenament.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'És possible que faltin alguns entrenaments més antics. Si no permeteu «Accés a dades anteriors», Health Connect només comparteix els entrenaments a partir de 30 dies abans de donar accés a l\'Endurain per primera vegada.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Els entrenaments més antics no es mostren perquè l\'Endurain només pot llegir el vostre historial recent de Salut. Per importar-los, obriu l\'aplicació Salut, toqueu la vostra foto de perfil, després Aplicacions i serveis, seleccioneu Endurain i permeteu-li llegir tot l\'historial.';

  @override
  String get healthSyncReviewAccess => 'Revisa l\'accés';

  @override
  String get healthSyncAutoSyncTitle => 'Importa automàticament';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Entrenaments nous, en obrir l\'aplicació i, si es permet, en segon pla.';

  @override
  String get healthSyncStopImporting => 'Deixa d\'importar';

  @override
  String get healthSyncStopImportingTitle =>
      'Voleu deixar d\'importar entrenaments?';

  @override
  String get healthSyncStopImportingMessage =>
      'La importació automàtica es desactiva i aquest telèfon oblida quins entrenaments ha importat per a aquest servidor. Les activitats importades es mantenen a l\'historial i l\'Endurain conserva l\'accés a les dades de salut.';

  @override
  String get healthSyncBadgeNonImportable => 'No importable';

  @override
  String get healthSaveToggleLabel => 'Desa els enregistraments';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Cada entrenament que enregistreu en aquest iPhone s\'afegeix a Apple Health, amb la ruta, la distància i la freqüència cardíaca. L\'Apple Watch desa els seus propis entrenaments.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Cada entrenament que enregistreu en aquest telèfon o al rellotge Wear OS s\'afegeix a Health Connect, amb la ruta, la distància i la freqüència cardíaca.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain no té permís per desar entrenaments.';

  @override
  String get healthSyncViewAvailable => 'Disponibles';

  @override
  String get healthSyncViewImported => 'Importats';

  @override
  String get healthSyncDateRange => 'Interval dels entrenaments';

  @override
  String get healthSyncRange30Days => 'Últims 30 dies';

  @override
  String get healthSyncRange3Months => 'Últims 3 mesos';

  @override
  String get healthSyncRange6Months => 'Últims 6 mesos';

  @override
  String get healthSyncRangeYear => 'Últim any';

  @override
  String get healthSyncRangeAll => 'Tot l\'historial';

  @override
  String get healthSyncRangeCustom => 'Interval personalitzat';

  @override
  String get healthSyncImportedEmpty =>
      'No hi ha entrenaments importats per a aquesta connexió.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importat: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Restaura';

  @override
  String get healthTab => 'Salut';

  @override
  String get healthGroupRecovery => 'Recuperació';

  @override
  String get healthGroupBody => 'Cos';

  @override
  String get healthGroupHabits => 'Hàbits diaris';

  @override
  String get healthMetricSleep => 'Son';

  @override
  String get healthMetricRestingHeartRate => 'FC en repòs';

  @override
  String get healthMetricOvernightHrv => 'HRV nocturna';

  @override
  String get healthMetricSkinTemperature => 'Temperatura de la pell';

  @override
  String get healthMetricWeight => 'Pes';

  @override
  String get healthMetricSteps => 'Passos';

  @override
  String get healthMetricWater => 'Aigua';

  @override
  String get healthMetricFasting => 'Dejuni';

  @override
  String get healthMetricBowelMovements => 'Moviments intestinals';

  @override
  String get healthFromBaseline => 'Respecte al vostre valor habitual';

  @override
  String get healthNoDataToday => 'Sense dades avui';

  @override
  String get healthNoDataYet => 'Encara no hi ha dades';

  @override
  String healthTarget(String value) {
    return 'Objectiu: $value';
  }

  @override
  String get healthNoTarget => 'Sense objectiu';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent de $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Avui';

  @override
  String get healthYesterday => 'Ahir';

  @override
  String healthCountToday(String count) {
    return 'Avui: $count';
  }

  @override
  String get healthLastFast => 'Últim dejuni';

  @override
  String get healthNotFasting => 'Sense dejuni';

  @override
  String get healthRangeWeek => '7 dies';

  @override
  String get healthRangeMonth => '30 dies';

  @override
  String get healthRangeQuarter => '90 dies';

  @override
  String get healthRangeYear => 'Any';

  @override
  String get healthRangeAll => 'Tot';

  @override
  String healthAveragePerDay(String period) {
    return 'Mitjana diària, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Mitjana, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Últim valor, $day';
  }

  @override
  String get healthBestDay => 'Millor dia';

  @override
  String get healthBestWeek => 'Millor setmana';

  @override
  String get healthBestMonth => 'Millor mes';

  @override
  String get healthLongestNight => 'Nit més llarga';

  @override
  String get healthLowest => 'Mínim';

  @override
  String get healthHighest => 'Màxim';

  @override
  String get healthDaysOnTarget => 'Dies amb l\'objectiu assolit';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count de $total';
  }

  @override
  String get healthWeightChange => 'Variació';

  @override
  String get healthBodyFat => 'Greix corporal';

  @override
  String get healthDays => 'Dies';

  @override
  String get healthNights => 'Nits';

  @override
  String get healthEntries => 'Entrades';

  @override
  String get healthFasts => 'Dejunis';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fonts més',
      many: '$count fonts més',
      one: '$count font més',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Introduït a Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin a través de $app';
  }

  @override
  String get healthSourceUnnamed => 'Font sense nom';

  @override
  String get healthWeeklyAverages =>
      'Cada punt és el dia mitjà d\'una setmana.';

  @override
  String get healthMonthlyAverages => 'Cada punt és el dia mitjà d\'un mes.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'El vostre servidor mostra les dades de salut dels últims $count dies.',
      many:
          'El vostre servidor mostra les dades de salut dels últims $count dies.',
      one:
          'El vostre servidor mostra les dades de salut de l\'últim $count dia.',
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
    return '$metric, $period. Mitjana $average, mínim $lowest, màxim $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, tendència recent';
  }

  @override
  String get healthNoRecords => 'No hi ha registres en aquest període';

  @override
  String get healthGuestTitle => 'Les vostres dades de salut, en un sol lloc';

  @override
  String get healthGuestMessage =>
      'Inicieu la sessió en un servidor d\'Endurain per veure el son, el pes, els passos i molt més.';

  @override
  String get healthServerTooOldTitle => 'Actualitzeu el vostre servidor';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Les vostres dades de salut es mostraran aquí quan el servidor s\'hagi actualitzat. Ara executa Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Encara no hi ha dades de salut';

  @override
  String get healthLoadFailedTitle =>
      'No s\'han pogut carregar les vostres dades de salut';

  @override
  String get healthRefreshFailed =>
      'No s\'ha pogut actualitzar. Aquests valors són anteriors.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Temps adormit, $start–$end';
  }

  @override
  String get healthAsleep => 'Temps adormit';

  @override
  String healthSleepScore(String score) {
    return 'Puntuació: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Puntuació: $score, calculada per Endurain';
  }

  @override
  String get healthStageAwake => 'Despertat';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Lleuger';

  @override
  String get healthStageDeep => 'Profund';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vegades',
      many: '$count vegades',
      one: '$count vegada',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Fases del son, inici: $start, final: $end';
  }

  @override
  String get healthDuringTheNight => 'Durant la nit';

  @override
  String get healthHeartRate => 'Freqüència cardíaca';

  @override
  String get healthBloodOxygen => 'Oxigen en sang';

  @override
  String get healthBreathing => 'Respiració';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low a $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Mínim: $value';
  }

  @override
  String get healthHrvBalanced => 'Equilibrat';

  @override
  String get healthHrvUnbalanced => 'Desequilibrat';

  @override
  String get healthHrvLow => 'Baix';

  @override
  String get healthHrvPoor => 'Deficient';

  @override
  String get healthFastInProgress => 'Dejuni en curs';

  @override
  String healthFastStarted(String time) {
    return 'Inici: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Assolireu l\'objectiu: $time';
  }

  @override
  String get healthFastTargetReached => 'Objectiu assolit';

  @override
  String get healthFastTotal => 'Dejunis';

  @override
  String get healthFastStreak => 'Ratxa actual';

  @override
  String get healthFastLongestStreak => 'Ratxa més llarga';

  @override
  String get healthFastAverage => 'Durada mitjana';

  @override
  String get healthFastTime => 'Temps total';

  @override
  String get healthFastCompletion => 'Completats';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dies',
      many: '$count dies',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Un àpat al dia';

  @override
  String get healthFastCustom => 'Personalitzat';

  @override
  String get healthFastStatusInProgress => 'En curs';

  @override
  String get healthFastStatusCompleted => 'Completat';

  @override
  String get healthFastStatusBroken => 'Trencat';

  @override
  String get healthFastStatusCancelled => 'Cancel·lat';

  @override
  String get healthFastsEmpty => 'Encara no hi ha dejunis';

  @override
  String healthBristolType(String type) {
    return 'Tipus $type de Bristol';
  }

  @override
  String get healthStoolBrown => 'Marró';

  @override
  String get healthStoolDarkBrown => 'Marró fosc';

  @override
  String get healthStoolLightBrown => 'Marró clar';

  @override
  String get healthStoolYellow => 'Groc';

  @override
  String get healthStoolGreen => 'Verd';

  @override
  String get healthStoolBlack => 'Negre';

  @override
  String get healthStoolRed => 'Vermell';

  @override
  String get healthStoolWhite => 'Blanc';

  @override
  String healthWaterOwnNow(String value) {
    return '$value fins ara';
  }

  @override
  String get healthAddComposition => 'Afegeix la composició corporal';

  @override
  String get healthAddStages => 'Afegeix fases del son';

  @override
  String get healthEnterTotal => 'Introdueix un total';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Això és en el futur.';

  @override
  String get healthWaterTotal => 'Total del dia';

  @override
  String get healthFastLength => 'Durada';

  @override
  String get healthOrderUnsavedTitle => 'Voleu descartar el nou ordre?';

  @override
  String get healthOrderUnsavedMessage => 'Encara no l\'heu desat.';

  @override
  String get healthLogTitle => 'Què voleu registrar?';

  @override
  String get healthLogEntry => 'Afegeix una entrada';

  @override
  String healthLogMetric(String metric) {
    return 'Registra: $metric';
  }

  @override
  String get healthEditEntry => 'Edita l\'entrada';

  @override
  String get healthDeleteEntry => 'Suprimeix l\'entrada';

  @override
  String get healthDeleteTitle => 'Voleu suprimir aquesta entrada?';

  @override
  String get healthDeleteMessage =>
      'Se suprimirà del vostre servidor. Aquesta acció no es pot desfer.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Se suprimeix del vostre servidor, però no de la font $source. Aquesta acció no es pot desfer.';
  }

  @override
  String get healthDelete => 'Suprimeix';

  @override
  String get healthDay => 'Dia';

  @override
  String get healthWokeUpOn => 'Dia en què us vau despertar';

  @override
  String get healthEmptyMessage =>
      'Afegiu la primera entrada o importeu el que ja teniu al telèfon.';

  @override
  String healthSaveValue(String value) {
    return 'Desa $value';
  }

  @override
  String get healthFieldRequired => 'Introduïu un valor.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Introduïu un valor entre $lowest i $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Es desa com una entrada vostra. L\'Endurain la farà servir en lloc de la font $source, tret que poseu la font $source al primer lloc en l\'ordre de les vostres fonts.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value fins ara, font: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Aigua corporal';

  @override
  String get healthMuscleMass => 'Massa muscular';

  @override
  String get healthBoneMass => 'Massa òssia';

  @override
  String get healthFellAsleep => 'Hora d\'adormir-se';

  @override
  String get healthWokeUp => 'Hora de despertar-se';

  @override
  String get healthTimeAsleep => 'Temps adormit';

  @override
  String get healthHours => 'Hores';

  @override
  String get healthMinutes => 'Minuts';

  @override
  String get healthSleepTooLong => 'És més llarg que la nit.';

  @override
  String get healthStagesTooLong =>
      'El son profund, lleuger i REM sumen més que el temps adormit.';

  @override
  String get healthNotSet => 'No definit';

  @override
  String get healthDateTime => 'Data i hora';

  @override
  String get healthStoolType => 'Tipus de femta (escala de Bristol)';

  @override
  String get healthBristol1 => '1. Trossos durs separats';

  @override
  String get healthBristol2 => '2. Forma de salsitxa amb grumolls';

  @override
  String get healthBristol3 => '3. Forma de salsitxa amb esquerdes';

  @override
  String get healthBristol4 => '4. Forma de salsitxa, llisa i tova';

  @override
  String get healthBristol5 => '5. Trossos tous amb vores definides';

  @override
  String get healthBristol6 => '6. Pastosa, amb vores irregulars';

  @override
  String get healthBristol7 => '7. Líquida';

  @override
  String get healthStoolColor => 'Color';

  @override
  String get healthNotes => 'Notes';

  @override
  String get healthStartFast => 'Inicia un dejuni';

  @override
  String get healthEditFast => 'Edita el dejuni';

  @override
  String get healthFastType => 'Tipus de dejuni';

  @override
  String get healthFastStart => 'Inici';

  @override
  String get healthFastEnd => 'Final';

  @override
  String get healthFastResult => 'Resultat';

  @override
  String get healthFastEndBeforeStart =>
      'El final ha de ser posterior a l\'inici.';

  @override
  String get healthCompleteFast => 'Completa el dejuni';

  @override
  String get healthBreakFast => 'Acaba abans d\'hora';

  @override
  String get healthBreakFastTitle =>
      'Voleu acabar aquest dejuni abans d\'hora?';

  @override
  String get healthBreakFastMessage => 'S\'acaba ara i es desa com a trencat.';

  @override
  String get healthCancelFast => 'Cancel·la el dejuni';

  @override
  String get healthCancelFastTitle => 'Voleu cancel·lar aquest dejuni?';

  @override
  String get healthCancelFastMessage =>
      'S\'acaba ara i es desa com a cancel·lat.';

  @override
  String get healthKeepFasting => 'Continua el dejuni';

  @override
  String get healthSetTarget => 'Defineix un objectiu';

  @override
  String healthTargetTitle(String metric) {
    return 'Objectiu: $metric';
  }

  @override
  String get healthTargetPerDay => 'Per dia';

  @override
  String get healthTargetHint => 'Deixeu-ho buit per no tenir cap objectiu.';

  @override
  String get healthUsed => 'En ús';

  @override
  String get healthDaySourcesNote =>
      'L\'Endurain fa servir la primera font del vostre ordre que tingui un valor.';

  @override
  String get healthChangeOrder => 'Canvia l\'ordre de les fonts';

  @override
  String get healthSources => 'Fonts';

  @override
  String get healthSourcesSubtitle =>
      'D\'on provenen les vostres dades i què es fa servir primer';

  @override
  String get healthSourcesOrderNote =>
      'Quan un dia té diversos valors, es fa servir la primera font d\'aquesta llista que en tingui un. Això també s\'aplica als dies passats.';

  @override
  String get healthSaveOrder => 'Desa l\'ordre';

  @override
  String get healthOrderSaved => 'Ordre desat.';

  @override
  String get healthYourSources => 'Les vostres fonts';

  @override
  String healthSourceSince(String date) {
    return 'Des de: $date';
  }

  @override
  String get healthRenameSource => 'Canvia el nom de la font';

  @override
  String get healthSourceName => 'Nom';

  @override
  String get healthSourceNameHint =>
      'Deixeu-ho buit per fer servir el nom de la mateixa aplicació.';

  @override
  String get sensorsTitle => 'Sensors';

  @override
  String get sensorsSettingsSubtitle =>
      'Monitors de freqüència cardíaca i altres sensors externs';

  @override
  String get sensorsHeartRateSection => 'Freqüència cardíaca';

  @override
  String get sensorsHeartRateHelp =>
      'Vinculeu un monitor de freqüència cardíaca Bluetooth per veure la vostra freqüència cardíaca en directe.';

  @override
  String get sensorsBluetoothOff =>
      'El Bluetooth està desactivat. Activeu-lo per connectar un sensor.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Permeteu l\'accés al Bluetooth per connectar un sensor.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Aquest dispositiu no admet Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Cerca sensors';

  @override
  String get sensorsScanning => 'S\'està cercant…';

  @override
  String get sensorsStopScan => 'Atura';

  @override
  String get sensorsNoDevices =>
      'Encara no s\'ha trobat cap sensor de freqüència cardíaca.';

  @override
  String get sensorsAvailableSection => 'Sensors disponibles';

  @override
  String get sensorsSavedSection => 'Sensor desat';

  @override
  String get sensorsConnect => 'Connecta';

  @override
  String get sensorsConnecting => 'S\'està connectant…';

  @override
  String get sensorsConnected => 'Connectat';

  @override
  String get sensorsDisconnect => 'Desconnecta';

  @override
  String get sensorsForget => 'Oblida';

  @override
  String get sensorsConnectionFailed =>
      'No s\'ha pogut connectar. Torneu-ho a provar.';

  @override
  String get sensorsPermissionRequired =>
      'Cal el permís de Bluetooth per trobar sensors.';

  @override
  String get sensorsUnknownDevice => 'Sensor desconegut';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Potència';

  @override
  String get sensorsPowerHelp =>
      'Vinculeu un mesurador de potència Bluetooth per veure la vostra potència en directe.';

  @override
  String get sensorsNoPowerDevices =>
      'Encara no s\'ha trobat cap mesurador de potència.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Cadència';

  @override
  String get sensorsCadenceHelp =>
      'Vinculeu un sensor de cadència Bluetooth per veure la vostra cadència en directe.';

  @override
  String get sensorsNoCadenceDevices =>
      'Encara no s\'ha trobat cap sensor de cadència.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Informes de fallada remots';

  @override
  String get diagnosticsRemoteEnable => 'Envia informes de fallada';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Envia informes de fallada i d\'error a un servidor de diagnòstic. Això és independent dels diagnòstics locals: podeu activar-ne tots dos, un o cap.';

  @override
  String get diagnosticsRemoteActive => 'S\'estan enviant informes de fallada';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Els informes de fallada remots no estan disponibles en aquesta versió.';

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
  String get unitsTitle => 'Unitats';

  @override
  String get unitsSubtitle => 'Unitats de distància, velocitat, altitud i pes';

  @override
  String get unitsSystemDefault => 'Segueix la regió del dispositiu';

  @override
  String get unitsMetric => 'Mètric (km, kg)';

  @override
  String get unitsImperial => 'Imperial (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'El servidor ha intentat redirigir a una connexió no segura. La sol·licitud s\'ha bloquejat per protegir les vostres credencials.';

  @override
  String get errorTooManyRedirects =>
      'El servidor ha redirigit massa vegades. Comproveu l\'adreça del servidor.';

  @override
  String get audioAnnouncementsTitle => 'Anuncis de veu';

  @override
  String get audioAnnouncementsSubtitle =>
      'Actualitzacions de veu sobre distància, temps, ritme o velocitat';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Anuncia el progrés de l\'activitat';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Diu en veu alta la distància, el temps, el ritme o la velocitat durant un enregistrament';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Redueix altres àudios mentre parla';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Redueix temporalment el volum d\'altres àudios durant cada anunci';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Anuncia durant aquestes activitats';

  @override
  String get audioAnnouncementsByDistance => 'Distància';

  @override
  String get audioAnnouncementsByTime => 'Temps';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Cada $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Cada $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Redueix l\'interval';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Augmenta l\'interval';

  @override
  String get audioAnnouncementsPreview => 'Escoltar exemple';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'L\'escolta prèvia dels anuncis no està disponible en aquest dispositiu';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Els canvis s\'apliquen al vostre proper enregistrament.';

  @override
  String get recordingViewStats => 'Estadístiques';

  @override
  String get activitySplitCurrent => 'Parcial actual';

  @override
  String get activitySplitLast => 'Últim parcial';

  @override
  String get activityLap => 'Volta';

  @override
  String activityLapNumber(int number) {
    return 'Volta $number';
  }

  @override
  String get activityLapLast => 'Última volta';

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
  String get activityLapsHeading => 'Voltes';

  @override
  String get recordingScreenSettingsTitle => 'Pantalla de gravació';

  @override
  String get recordingScreenSettingsSubtitle =>
      'El que mostra una gravació en començar';

  @override
  String get recordingScreenSettingsDescription =>
      'Trieu la vista amb què comença un enregistrament nou. Podeu canviar entre les estadístiques i el mapa en qualsevol moment; canviar no modifica aquest ajust.';

  @override
  String get splitSettingsTitle => 'Parcials';

  @override
  String get splitSettingsSubtitle => 'Durada del parcial per a cada activitat';

  @override
  String get splitSettingsDescription =>
      'Els parcials es mostren mentre enregistreu i els anuncis es diuen al final de cadascun.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Activitats preferides';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Les activitats que es mostren primer';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Aquestes quatre activitats es mostren primer quan trieu una activitat, a l\'aplicació i al rellotge. Les altres són a Més activitats.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Preferida $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Els anuncis es diuen al final de cada parcial. Definiu-ne la durada a Parcials.';

  @override
  String get recordingViewMap => 'Mapa';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distància $distance. Temps $duration. Volta: $lapMetric. Global: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Sense ritme';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value per quilòmetre';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value per milla';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Volta $lap. Temps $duration. Distància $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Torneu a iniciar la sessió per importar les vostres dades de salut.';

  @override
  String get errorHealthDataImportFailed =>
      'No s\'han pogut importar les vostres dades de salut. Torneu-ho a provar.';

  @override
  String get errorHealthDataRefused =>
      'El servidor no ha acceptat aquest valor.';

  @override
  String get errorHealthDataSourceLimit =>
      'El vostre compte ja té dades de salut del nombre màxim d\'aplicacions que admet el servidor. No es poden importar dades d\'una aplicació nova.';

  @override
  String get healthDataTitle => 'Dades de salut diàries';

  @override
  String get healthDataSettingsSubtitle => 'Importa passos, son, pes i aigua';

  @override
  String healthDataSetupIntro(String store) {
    return 'Trieu què pot llegir l\'Endurain de $store i enviar al vostre servidor. No s\'envia res fins que inicieu una importació o activeu la importació automàtica.';
  }

  @override
  String get healthDataTotalPerDay => 'Total per dia';

  @override
  String get healthDataSleepAndRecovery => 'Son i recuperació';

  @override
  String get healthDataSleepDescription =>
      'Fases, freqüència cardíaca, FC en repòs, HRV, oxigen en sang, respiració i temperatura de la pell durant la nit';

  @override
  String get healthDataWeightDescription =>
      'Amb el greix corporal, quan se n\'ha mesurat';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Amb el greix i l\'aigua corporals, quan se n\'han mesurat';

  @override
  String get healthDataHowFarBack => 'Fins on enrere';

  @override
  String get healthDataRange90Days => 'Últims 90 dies';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Les dades s\'envien a $server. Aquí l\'Endurain no modifica mai les vostres dades de $store.';
  }

  @override
  String get healthDataContinue => 'Continua';

  @override
  String get healthDataAutoSubtitle =>
      'En obrir l\'aplicació i, si es permet, en segon pla';

  @override
  String get healthDataWhatToImport => 'Què cal importar';

  @override
  String get healthDataNothingSelected => 'No hi ha res seleccionat';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dies amb passos',
      many: 'Dies amb passos',
      one: 'Dia amb passos',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nits de son',
      many: 'Nits de son',
      one: 'Nit de son',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Registres de pes',
      many: 'Registres de pes',
      one: 'Registre de pes',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dies amb aigua',
      many: 'Dies amb aigua',
      one: 'Dia amb aigua',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Encara no importats';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted passos',
      many: '$formatted passos',
      one: '$formatted pas',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration de son';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume d\'aigua';
  }

  @override
  String get healthDataImport => 'Importa';

  @override
  String healthDataImportFrom(String store) {
    return 'Importa de $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count dies',
      many: 'Importa $count dies',
      one: 'Importa $count dia',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Important: $done de $total dies';
  }

  @override
  String get healthDataStop => 'Atura';

  @override
  String get healthDataStopping => 'S\'està aturant…';

  @override
  String get healthDataUpToDate => 'Al dia';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Darrera importació: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'La darrera importació no s\'ha acabat';

  @override
  String get healthDataNoneFound =>
      'No s\'han trobat dades de salut en aquests dies.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'És possible que l\'accés de l\'Endurain estigui desactivat. L\'iOS no ho indica a les aplicacions.';

  @override
  String get healthDataHowToChangeIos =>
      'Obriu l\'aplicació Salut, toqueu la vostra foto de perfil, després Aplicacions i serveis, i seleccioneu Endurain. Activeu les dades que vulgueu importar.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Sense permís a Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect només comparteix dies més antics si permeteu «Accés a dades anteriors».';

  @override
  String get healthDataHistoryLimitIos =>
      'Els dies més antics no es mostren perquè l\'Endurain només pot llegir el vostre historial recent de Salut. Per importar-los, obriu l\'aplicació Salut, toqueu la vostra foto de perfil, després Aplicacions i serveis, seleccioneu Endurain i permeteu-li llegir tot l\'historial.';

  @override
  String healthDataServerLimit(String date) {
    return 'El vostre servidor admet dades de salut a partir del $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dies des del $date. La importació abasta tot el període.';
  }

  @override
  String get healthDataImportedEmpty => 'Encara no s\'ha importat res.';

  @override
  String get healthDataInstallDescription =>
      'Per importar dades de salut cal Health Connect. Instal·leu-lo o actualitzeu-lo per continuar.';

  @override
  String get healthDataSignInTitle => 'Torneu a iniciar la sessió per importar';

  @override
  String get healthDataSignInMessage =>
      'El vostre servidor necessita saber quina aplicació envia aquestes dades. Vau iniciar la sessió abans que l\'Endurain li ho indiqués.';

  @override
  String get healthDataSignInKeepsData =>
      'Els vostres enregistraments i la configuració es mantenen en aquest telèfon.';

  @override
  String get healthDataSignInButton => 'Torna a iniciar la sessió';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from a $to';
  }

  @override
  String get healthDataSkinTemperatureChange =>
      'Variació de la temperatura de la pell';
}
