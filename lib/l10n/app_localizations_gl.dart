// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Galician (`gl`).
class AppLocalizationsGl extends AppLocalizations {
  AppLocalizationsGl([String locale = 'gl']) : super(locale);

  @override
  String get error => 'Erro';

  @override
  String get ok => 'Aceptar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Gardar';

  @override
  String get back => 'Atrás';

  @override
  String get requiredField => 'Este campo é obrigatorio';

  @override
  String get invalidUrl => 'Introduce un URL válido';

  @override
  String get errorActivityUploadFailed => 'Non se puido subir a actividade';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Non se puido subir a actividade: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'O formato do ficheiro non é compatible';

  @override
  String get errorActivityIngestionInvalidFile =>
      'O ficheiro está danado ou non se puido ler';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Non se atoparon actividades no ficheiro';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Algo saíu mal ao importar a actividade. Téntao de novo.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'O provedor de actividades non está dispoñible neste momento. Téntao de novo máis tarde.';

  @override
  String get errorActivityUploadNotConfigured =>
      'A subida de actividades aínda non está configurada';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Non se puido eliminar o ficheiro temporal da actividade';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Non se puido preparar o ficheiro para subir a actividade';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Non se puido atopar esta actividade local';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Non se puido eliminar a actividade local';

  @override
  String get errorLocalDataDeleteFailed =>
      'Pechouse a sesión, pero non se puideron eliminar algúns datos locais';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Remata ou descarta a gravación actual antes de eliminar os datos locais';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Estes datos gardounos unha versión máis recente de Endurain. Actualiza a app para abrilos.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Esta conta xa se está eliminando';

  @override
  String get errorAccountDeletionFailed =>
      'Non se puido eliminar a conta. Tenta de novo';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Es o único administrador deste servidor. Nomea administrador a outro usuario antes de eliminar a túa conta';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Non se puideron cargar os datos da túa conta. Tenta de novo';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'O contrasinal ou o código son incorrectos';

  @override
  String get errorActivityLocalGpxMissing =>
      'O ficheiro de actividade local non está dispoñible';

  @override
  String get errorActivityLocalLoadFailed =>
      'Non se puideron cargar as actividades locais';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Non se puido gardar esta actividade';

  @override
  String get errorActivityLocalSaveFailed =>
      'Non se puido gardar a actividade localmente';

  @override
  String get errorFetchProvidersFailed =>
      'Non se puideron cargar os provedores de inicio de sesión';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Non se puideron cargar os provedores de inicio de sesión: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Non se puido cargar a configuración do servidor';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Non se puido cargar a configuración do servidor: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Non se puido converter o adestramento nun ficheiro de actividade';

  @override
  String get errorHealthImportFailed => 'Non se puido importar o adestramento';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Non se puido importar o adestramento: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Denegouse o acceso aos datos de saúde';

  @override
  String get errorHealthUnavailable =>
      'Os datos de saúde non están dispoñibles neste dispositivo';

  @override
  String get errorHealthReadFailed => 'Non se puideron ler os datos de saúde';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Non se puideron cargar os teus datos de saúde. Téntao de novo.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Non se puido gardar o cambio. Téntao de novo.';

  @override
  String get errorHealthEntryChanged =>
      'Isto cambiouse noutro lugar entrementres. Revísao e garda de novo.';

  @override
  String get errorHealthEntryExists =>
      'Xa tes un rexistro teu para este día. Garda de novo para cambialo.';

  @override
  String get errorHealthEntryInvalid =>
      'O servidor non aceptou estes valores. Revísaos e téntao de novo.';

  @override
  String get errorHealthFastOverlaps =>
      'Este xaxún solápase con outro, ou hai outro xaxún aínda en progreso.';

  @override
  String get errorHealthSaveFailed =>
      'Non se puido gardar o adestramento en saúde';

  @override
  String get errorLoginError => 'Non se puido iniciar sesión';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Non se puido iniciar sesión: $details';
  }

  @override
  String get errorLoginFailed => 'Produciuse un erro ao iniciar sesión';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Produciuse un erro ao iniciar sesión: $details';
  }

  @override
  String get errorMfaVerificationError => 'Non se puido verificar o código MFA';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Non se puido verificar o código MFA: $details';
  }

  @override
  String get errorMfaVerificationFailed =>
      'Produciuse un erro na verificación MFA';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Produciuse un erro na verificación MFA: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'O servidor non devolveu ningún identificador de sesión';

  @override
  String get errorMfaSessionMissing =>
      'Perdeuse a túa sesión de inicio de sesión. Inicia sesión de novo.';

  @override
  String get errorSsoCallbackFailed =>
      'Non se puido completar o inicio de sesión único. Téntao de novo.';

  @override
  String get errorNotAuthenticated => 'Non iniciaches sesión';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Non se atopou o verificador de inicio de sesión. Volve iniciar sesión.';

  @override
  String get errorServerUrlNotConfigured =>
      'O URL do servidor non está configurado';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Este servidor require unha conexión segura (HTTPS)';

  @override
  String get errorSessionExpired =>
      'A túa sesión caducou. Inicia sesión de novo.';

  @override
  String get errorSsoTokenExchangeError =>
      'Non se puido completar o inicio de sesión SSO';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Non se puido completar o inicio de sesión SSO: $details';
  }

  @override
  String get errorTokenExchangeFailed =>
      'Produciuse un erro no intercambio de tokens';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Produciuse un erro no intercambio de tokens: $details';
  }

  @override
  String get errorRequestTimeout =>
      'A solicitude esgotou o tempo de espera. Comproba a túa conexión e téntao de novo.';

  @override
  String get errorNetworkUnavailable =>
      'Non se puido conectar co servidor. Comproba a túa conexión e o enderezo do servidor';

  @override
  String get errorSecureConnectionFailed =>
      'Non se puido establecer unha conexión segura co servidor. Comproba que o seu certificado sexa válido e de confianza neste dispositivo, e que a data e a hora do dispositivo sexan correctas.';

  @override
  String get errorServerUpgradeInProgress =>
      'O servidor estase a actualizar. Téntao de novo máis tarde.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Este servidor executa unha versión antiga de Endurain. A aplicación necesita Endurain $minimumVersion ou posterior.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Non se pode eliminar do almacenamento seguro. É posible que o almacenamento do dispositivo non estea dispoñible.';

  @override
  String get errorSecureStorageReadFailed =>
      'Non se pode ler do almacenamento seguro. É posible que o almacenamento do dispositivo non estea dispoñible.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Non se pode escribir no almacenamento seguro. É posible que o almacenamento do dispositivo non estea dispoñible.';

  @override
  String get errorSettingSaveFailed => 'Non se puido gardar esta configuración';

  @override
  String get errorUnexpectedResponseFormat =>
      'O servidor devolveu unha resposta inesperada';

  @override
  String get errorUnsupportedHttpMethod => 'Método HTTP non admitido';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Método HTTP non admitido: $details';
  }

  @override
  String get errorSignUpFailed => 'Non se puido crear a conta';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Non se puido crear a conta: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Non se puido reenviar o correo de verificación. Téntao de novo máis tarde.';

  @override
  String get errorSignUpUsernameTaken => 'Ese nome de usuario xa está en uso';

  @override
  String get errorSignUpDisabled => 'Este servidor non acepta contas novas';

  @override
  String get errorSignUpStepUnsupported =>
      'O servidor respondeu ao rexistro cun paso que esta versión da aplicación non admite. Actualiza a aplicación e téntao de novo.';

  @override
  String get errorLoginInvalidCredentials =>
      'Nome de usuario ou contrasinal incorrectos. Se te rexistraches hai pouco, pode que a túa conta aínda estea pendente de verificar o correo ou da aprobación dun administrador.';

  @override
  String get loginTitle => 'Inicio de sesión';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get logout => 'Pechar sesión';

  @override
  String get logoutConfirmTitle => 'Pechar sesión';

  @override
  String get logoutConfirmMessage => 'Seguro que queres pechar a sesión?';

  @override
  String get legacyDataTitle =>
      'Actividades de antes da actualización do servidor';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Este dispositivo ten actividades gardadas para unha conta deste servidor de antes de que se actualizase. Son túas, $username? Se o son, as que seguen pendentes subiranse á túa conta.';
  }

  @override
  String get legacyDataMessage =>
      'Este dispositivo ten actividades gardadas para unha conta deste servidor de antes de que se actualizase. Pertencen á conta coa que acabas de iniciar sesión? Se é así, as que seguen pendentes subiranse a ela.';

  @override
  String get legacyDataConfirm => 'Son miñas';

  @override
  String get legacyDataDecline => 'Non son miñas';

  @override
  String get errorActivityUploadLimit =>
      'O servidor ten demasiadas subidas túas en curso. A aplicación volverá tentalo máis tarde.';

  @override
  String get errorPasswordChangeFailed => 'Non se puido cambiar o contrasinal';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Non se puido cambiar o contrasinal: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Este servidor pediu un paso de inicio de sesión que esta versión da aplicación non admite. Actualiza a aplicación e téntao de novo.';

  @override
  String get errorSsoEmailMissing =>
      'O teu provedor de identidade non compartiu un enderezo de correo, que é necesario para crear a túa conta.';

  @override
  String get errorSsoEmailUnverified =>
      'O teu provedor de identidade non verificou o teu enderezo de correo. Verifícao alí e téntao de novo.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Ningunha conta coincide con este inicio de sesión e este servidor non crea contas automaticamente. Pregunta ao teu administrador.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Unha conta xa usa este enderezo de correo, pero este provedor non pode iniciar sesión nela. Inicia sesión doutra forma ou pregunta ao teu administrador.';

  @override
  String get errorSsoApprovalPending =>
      'A túa conta está á espera da aprobación dun administrador.';

  @override
  String get errorSsoAccountDisabled =>
      'Esta conta está desactivada. Ponte en contacto co teu administrador.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Este servidor non permite o inicio de sesión único desde esta aplicación. Pídelle ao teu administrador que engada com.endurain.endurain:/auth/sso/callback a ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'O teu administrador esixe a verificación en dous pasos. Configúraa na aplicación web de Endurain e téntao de novo.';

  @override
  String get errorActivityFileTooLarge =>
      'O ficheiro da actividade é demasiado grande para este servidor';

  @override
  String get errorActivityUnsupportedFileType =>
      'Este servidor non acepta este tipo de ficheiro de actividade';

  @override
  String get errorTooManyRequests =>
      'Demasiados intentos. Espera un momento e téntao de novo.';

  @override
  String get passwordChangeTitle => 'Escolle un contrasinal novo';

  @override
  String get passwordChangeMessage =>
      'Un administrador estableceu o teu contrasinal. Escolle un novo para rematar de iniciar sesión.';

  @override
  String get newPassword => 'Contrasinal novo';

  @override
  String get confirmNewPassword => 'Confirma o contrasinal novo';

  @override
  String get passwordsDoNotMatch => 'Os contrasinais non coinciden';

  @override
  String get changePassword => 'Cambiar o contrasinal';

  @override
  String get logoutServerFailedWarning =>
      'Non se puido pechar a sesión no servidor, pero pechouse localmente';

  @override
  String get logoutAndDeleteLocalData =>
      'Pechar sesión e eliminar os datos locais';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Eliminaranse as actividades, as rutas, as importacións de saúde e as sesións do reloxo gardadas neste dispositivo, incluídas as actividades que aínda non se subiron. Esta acción non se pode desfacer.';

  @override
  String get deleteAccount => 'Eliminar a conta';

  @override
  String get deleteAccountWarning =>
      'Isto elimina de forma permanente a túa conta de Endurain e todo o que o servidor garda dela: actividades, datos de saúde, equipamento e axustes. Tamén se eliminan as actividades e as importacións de saúde almacenadas neste dispositivo.';

  @override
  String get deleteAccountInWebApp =>
      'A túa conta inicia sesión mediante un provedor de identidade, polo que a eliminación confírmase cun novo inicio de sesión na aplicación web de Endurain. Abre a aplicación web e elimina a conta nos seus axustes de seguranza. Despois, usa aquí «Pechar sesión e eliminar os datos locais» para borrar o que garda este dispositivo.';

  @override
  String get deleteAccountOpenWebApp => 'Abrir a aplicación web';

  @override
  String get deleteAccountConfirmTitle => 'Eliminar a túa conta?';

  @override
  String get deleteAccountConfirmMessage =>
      'A túa conta e todos os seus datos eliminaranse de forma permanente. Non se pode desfacer.';

  @override
  String get deleteAccountDone => 'A túa conta eliminouse.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Non se puido abrir o inicio de sesión SSO no navegador do sistema';

  @override
  String ssoSignInWith(String provider) {
    return 'Iniciar sesión con $provider';
  }

  @override
  String get ssoOrDivider => 'OU';

  @override
  String get next => 'Seguinte';

  @override
  String get username => 'Nome de usuario';

  @override
  String get usernameHint => 'Introduce o teu nome de usuario';

  @override
  String get password => 'Contrasinal';

  @override
  String get passwordHint => 'Introduce o teu contrasinal';

  @override
  String get showPassword => 'Mostrar o contrasinal';

  @override
  String get mfaTitle => 'Autenticación de dous factores';

  @override
  String get mfaCode => 'Código MFA';

  @override
  String get mfaCodeHint => 'Introduce o código de 6 díxitos';

  @override
  String get mfaCodeRequired => 'Introduce o código MFA';

  @override
  String get mfaBackupCode => 'Código de reserva';

  @override
  String get mfaBackupCodeHint =>
      'Introduce un dos teus códigos de reserva de 8 caracteres';

  @override
  String get mfaUseBackupCode => 'Usar un código de reserva';

  @override
  String get mfaUseAuthenticatorCode =>
      'Usar un código da app de autenticación';

  @override
  String get verify => 'Verificar';

  @override
  String get signUpLink => 'Non tes conta? Rexístrate';

  @override
  String get signUpCreateAccount => 'Crear conta';

  @override
  String get signUpName => 'Nome';

  @override
  String get signUpEmail => 'Correo electrónico';

  @override
  String get signUpConfirmPassword => 'Confirmar contrasinal';

  @override
  String get signUpPasswordFromEmail =>
      'Escollerás o contrasinal desde a ligazón que che enviaremos por correo.';

  @override
  String get signUpInvalidUsername =>
      'Usa só as letras a–z sen acentos nin eñes, números, puntos, guións e guións baixos';

  @override
  String get signUpInvalidEmail => 'Introduce un enderezo de correo válido';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Usa polo menos $min caracteres';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Revisa o teu correo. Abre a ligazón que enviamos a $email para verificar o enderezo e escoller o contrasinal.';
  }

  @override
  String get signUpAwaitApproval =>
      'Creouse a túa conta. Un administrador debe aprobala antes de que poidas iniciar sesión.';

  @override
  String get signUpReady => 'Creouse a túa conta. Xa podes iniciar sesión.';

  @override
  String get signUpBackToLogin => 'Volver ao inicio de sesión';

  @override
  String get signUpResendVerification => 'Reenviar o correo de verificación';

  @override
  String get signUpResendSent =>
      'Se este enderezo está pendente de verificación, un correo novo vai de camiño.';

  @override
  String get activityDiscard => 'Descartar';

  @override
  String get activityDiscardConfirmMessage =>
      'Isto eliminará os puntos rexistrados desta actividade.';

  @override
  String get activityDiscardConfirmTitle => 'Descartar a actividade?';

  @override
  String get activityLocationPermissionDenied =>
      'Necesítase o permiso de localización para rexistrar unha actividade.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'O permiso de localización está bloqueado. Abre a configuración para permitir o acceso á localización.';

  @override
  String get activityLocationPrecisionRequired =>
      'Para rexistrar necesítase a localización precisa. Abre a configuración para permitir a localización precisa.';

  @override
  String get activityLocationServiceDisabled =>
      'Os servizos de localización están desactivados.';

  @override
  String get activityLocationStreamFailed =>
      'As actualizacións de localización detivéronse inesperadamente.';

  @override
  String get activityGpxGenerationFailed =>
      'Non se puido crear o ficheiro GPX da actividade.';

  @override
  String get activityLocalSaveFailed =>
      'Non se puido gardar esta actividade neste dispositivo.';

  @override
  String get activityOpenSettings => 'Abrir a configuración';

  @override
  String get activityPause => 'Pausar';

  @override
  String get activityRecordingEmpty => 'Non se rexistrou ningún punto GPS.';

  @override
  String get activityRecordingFailed => 'Produciuse un erro na gravación.';

  @override
  String get activityResume => 'Retomar';

  @override
  String get activityRetryUpload => 'Tentar subir de novo';

  @override
  String get activityDone => 'Feito';

  @override
  String get activityViewHistory => 'Ver o historial';

  @override
  String get activityDeleteLocal => 'Eliminar a copia local';

  @override
  String get activityExportFile => 'Compartir o ficheiro de actividade';

  @override
  String get activityExportFileSubject => 'Actividade de Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => 'Eliminar a actividade local?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Isto elimina o rexistro da actividade local e o ficheiro de actividade deste dispositivo.';

  @override
  String get activityStart => 'Iniciar';

  @override
  String get activityTrackingNotificationTitle => 'Gravando a actividade';

  @override
  String get activityTrackingNotificationText =>
      'Endurain está a seguir a túa localización para rexistrar esta actividade.';

  @override
  String get activityStatDistance => 'Distancia';

  @override
  String get activityStatDuration => 'Tempo';

  @override
  String get activityStatElapsedTime => 'Tempo transcorrido';

  @override
  String get activityStatSpeed => 'Velocidade';

  @override
  String get activityStatPace => 'Ritmo';

  @override
  String get activityStatMaxSpeed => 'Velocidade máxima';

  @override
  String get activityStatElevationGain => 'Desnivel positivo';

  @override
  String get activityStatHeartRate => 'Frecuencia cardíaca';

  @override
  String get activityStatAvgHeartRate => 'Frecuencia cardíaca media';

  @override
  String get activityStatPower => 'Potencia';

  @override
  String get activityStatAvgPower => 'Potencia media';

  @override
  String get activityStatCadence => 'Cadencia';

  @override
  String get activityStatAvgCadence => 'Cadencia media';

  @override
  String get activityStop => 'Deter';

  @override
  String get activityStopAndSave => 'Deter e gardar';

  @override
  String get activityStopConfirmMessage =>
      'Escolle se queres conservar esta gravación ou descartala.';

  @override
  String get activityStopConfirmTitle => 'Rematar a actividade?';

  @override
  String get activityStopping => 'Detendo';

  @override
  String get activityTypeHike => 'Sendeirismo';

  @override
  String get activityTypeLabel => 'Tipo de actividade';

  @override
  String get activityTypeOther => 'Outro';

  @override
  String get activityTypeRide => 'Ciclismo';

  @override
  String get activityTypeRun => 'Carreira';

  @override
  String get activityTypeWalk => 'Camiñada';

  @override
  String get activityTypeTrailRun => 'Carreira de trail';

  @override
  String get activityTypeTrackRun => 'Carreira en pista';

  @override
  String get activityTypeGravelRide => 'Ciclismo gravel';

  @override
  String get activityTypeMtbRide => 'Ciclismo de montaña';

  @override
  String get activityTypeCommutingRide => 'Ciclismo urbano';

  @override
  String get activityTypeEbikeRide => 'Bicicleta eléctrica';

  @override
  String get activityTypeEbikeMountainRide => 'Bicicleta de montaña eléctrica';

  @override
  String get activityTypeSnowShoeing => 'Raquetas de neve';

  @override
  String get activityTypeSailing => 'Vela';

  @override
  String get activityTypeRowing => 'Remo';

  @override
  String get activityTypeKayaking => 'Kayak';

  @override
  String get activityTypeStandUpPaddling => 'Paddle surf';

  @override
  String get activityTypeSurf => 'Surf';

  @override
  String get activityTypeWindsurf => 'Windsurf';

  @override
  String get activityTypeOpenWaterSwimming => 'Natación en augas abertas';

  @override
  String get activityTypeAlpineSki => 'Esquí alpino';

  @override
  String get activityTypeNordicSki => 'Esquí nórdico';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Patinaxe sobre xeo';

  @override
  String get activityTypeInlineSkating => 'Patinaxe en liña';

  @override
  String get activityTypeGroupRunning => 'Carreira';

  @override
  String get activityTypeGroupCycling => 'Ciclismo';

  @override
  String get activityTypeGroupWalking => 'Camiñada e sendeirismo';

  @override
  String get activityTypeGroupWater => 'Deportes acuáticos';

  @override
  String get activityTypeGroupWinter => 'Deportes de inverno';

  @override
  String get activityTypeMore => 'Máis actividades';

  @override
  String get activityUploadFailed => 'Produciuse un erro na subida';

  @override
  String get activityUploadCleanupFailed => 'Subida, pero fallou a limpeza';

  @override
  String get activityUploadReady => 'Lista para subir';

  @override
  String get activityUploadAwaitingSignIn =>
      'Gardada neste dispositivo. Subirase cando inicies sesión.';

  @override
  String get activityUploaded => 'Subida';

  @override
  String get activityUploading => 'Subindo';

  @override
  String get activityUploadStatusPending => 'Pendente';

  @override
  String get activityUploadStatusUploaded => 'Subida';

  @override
  String get activityUploadStatusFailed => 'Fallida';

  @override
  String get activityHistoryTitle => 'Historial de actividades';

  @override
  String get activityHistorySettingsSubtitle =>
      'Actividades completadas gardadas neste dispositivo';

  @override
  String get activityRetainUploadedFiles =>
      'Conservar os ficheiros de actividade subidos';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Garda os ficheiros de actividade completados no almacenamento privado da aplicación despois de subilos.';

  @override
  String get activityAutoPauseTitle => 'Pausa automática';

  @override
  String get activityAutoPauseSubtitle =>
      'Pon en pausa automaticamente cando deixas de moverte';

  @override
  String get activityAutoPauseToggleLabel => 'Pausar automaticamente';

  @override
  String get activityAutoPauseToggleDescription =>
      'Pon en pausa a gravación cando deixas de moverte e retómaa en canto voltas a moverte.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Escolle canto tempo sen movemento esperar antes de pausar.';

  @override
  String get activityAutoPauseWearOsNote =>
      'A app de Wear OS tamén usa este axuste. Ponse en pausa en canto te detés, sen a espera. A pausa automática só funciona coas actividades que admite o reloxo. Un adestramento que xa está en marcha no reloxo mantén o axuste co que comezou.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'A app do Apple Watch tamén usa estes axustes. Un adestramento que xa está en marcha no reloxo mantén o axuste co que comezou.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds segundos';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Frecuencia cardíaca de Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Grava a frecuencia cardíaca de dispositivos como os AirPods Pro 3. Ao iniciar unha gravación, remata o adestramento en marcha noutra app. Non se usa mentres haxa conectado un sensor de frecuencia cardíaca Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Usar a frecuencia cardíaca de Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Así grávase a frecuencia cardíaca de dispositivos como os AirPods Pro 3. iOS só o permite mentres Endurain executa un adestramento, e iso remata calquera adestramento en marcha noutra app. Podes cambialo máis adiante en Configuración > Sensores.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Usar';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Non usar';

  @override
  String get activityAutoPausedIndicator => 'En pausa automática';

  @override
  String get activityPausedIndicator => 'En pausa';

  @override
  String get activityLiveActivityStale => 'Abre Endurain para seguir gravando';

  @override
  String get startCountdownSettingsTitle => 'Conta atrás de inicio';

  @override
  String get startCountdownSettingsSubtitle =>
      'Conta atrás antes de comezar a gravar';

  @override
  String get startCountdownToggleLabel => 'Conta atrás antes de comezar';

  @override
  String get startCountdownToggleDescription =>
      'Dáche tempo para gardar o teléfono antes de que comece a gravación.';

  @override
  String get startCountdownDurationHelperText =>
      'Escolle canto dura a conta atrás.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds segundos';
  }

  @override
  String get startCountdownVoiceLabel => 'Ler a conta atrás en voz alta';

  @override
  String get startCountdownVoiceDescription =>
      'Le en voz alta os últimos segundos e avisa cando comezou a gravación.';

  @override
  String get activityStartCountdownTitle => 'A gravación comeza en';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Segundos restantes: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Comezar agora';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Gravación iniciada';

  @override
  String get audioAnnouncementsAutoPaused => 'Gravación en pausa';

  @override
  String get audioAnnouncementsAutoResumed => 'Gravación retomada';

  @override
  String get activityHistoryEmpty =>
      'Non hai actividades completadas gardadas neste dispositivo.';

  @override
  String get activityHistoryLoadFailed =>
      'Non se puideron cargar as actividades locais.';

  @override
  String get activityHistoryRefresh => 'Actualizar';

  @override
  String get activityHistoryLocalActivities => 'Actividades locais';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Duración: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distancia: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Subida: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Cargar máis';

  @override
  String get activityHistoryDetailsTitle => 'Detalles da actividade';

  @override
  String get activityHistoryDetailsMissing =>
      'Esta actividade local xa non está dispoñible.';

  @override
  String get activityHistorySummary => 'Resumo';

  @override
  String get activityHistoryActions => 'Accións';

  @override
  String get activityHistoryType => 'Tipo';

  @override
  String get activityHistoryStartedAt => 'Inicio';

  @override
  String get activityHistoryEndedAt => 'Fin';

  @override
  String get activityHistoryDurationLabel => 'Duración';

  @override
  String get activityHistoryDistanceLabel => 'Distancia';

  @override
  String get activityHistoryAverageSpeed => 'Velocidade media';

  @override
  String get activityHistoryPointCount => 'Puntos GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Subida';

  @override
  String get activityHistoryFileStatus => 'Ficheiro de actividade';

  @override
  String get activityRouteMapSemanticsLabel => 'Mapa da ruta da actividade';

  @override
  String get activityHistoryFileAvailable => 'Gardado neste dispositivo';

  @override
  String get activityHistoryFileMissing => 'Non dispoñible neste dispositivo';

  @override
  String get recordTab => 'Gravar';

  @override
  String get myLocation => 'A miña localización';

  @override
  String get mapSemanticsLabel => 'Mapa da túa localización e da ruta gravada';

  @override
  String get settingsTab => 'Configuración';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® é unha marca rexistrada de João Vitória Silva';

  @override
  String get settingsScreen => 'Configuración';

  @override
  String get settingsSectionAccount => 'Conta';

  @override
  String get settingsSectionGeneral => 'Xeral';

  @override
  String get settingsSectionRecording => 'Gravación';

  @override
  String get settingsSectionDevices => 'Dispositivos e integracións';

  @override
  String get settingsSectionData => 'Datos';

  @override
  String get settingsSectionPrivacySupport => 'Privacidade e asistencia';

  @override
  String get deviceAccessTitle => 'Acceso ao dispositivo';

  @override
  String get deviceAccessSubtitle =>
      'Xestiona localización e acceso aos datos de saúde';

  @override
  String get deviceAccessLocationSection => 'Localización';

  @override
  String get deviceAccessHealthSection => 'Datos de saúde';

  @override
  String get deviceAccessLocationTitle => 'Acceso á localización';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Acceso ao Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Permitido';

  @override
  String get deviceAccessBluetoothOff => 'O Bluetooth está desactivado';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Bloqueado na configuración do sistema';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Non permitido';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Non dispoñible neste dispositivo';

  @override
  String get deviceAccessChecking => 'Comprobando o acceso...';

  @override
  String get deviceAccessLocationServicesOff =>
      'Os servizos de localización están desactivados';

  @override
  String get deviceAccessLocationAlways => 'Permitido todo o tempo';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Permitido mentres se usa a aplicación';

  @override
  String get deviceAccessLocationApproximate =>
      'Permitido, só localización aproximada';

  @override
  String get deviceAccessLocationBlocked =>
      'Bloqueado na configuración do sistema';

  @override
  String get deviceAccessLocationNotAllowed => 'Non permitido';

  @override
  String get deviceAccessHealthUnavailable =>
      'Non dispoñible neste dispositivo';

  @override
  String get deviceAccessHealthRequired => 'Requírese Health Connect';

  @override
  String get deviceAccessHealthSetUp => 'Acceso aos datos de saúde configurado';

  @override
  String get deviceAccessHealthNeedsAttention => 'O acceso precisa atención';

  @override
  String get deviceAccessHealthNotAllowed => 'Non permitido';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystemDefault => 'Predeterminado do sistema';

  @override
  String get serverSettings => 'Servidor';

  @override
  String get signInConnectServer => 'Iniciar sesión';

  @override
  String get signInConnectServerSubtitle =>
      'Grava sen conexión agora e sincroniza as túas actividades máis tarde';

  @override
  String get serverSettingsTitle => 'Configuración do servidor';

  @override
  String connectedToServer(String server) {
    return 'Conectado a $server';
  }

  @override
  String get loggedIn => 'Sesión iniciada';

  @override
  String get serverNotSecure => 'Non seguro (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'O teu servidor de Endurain debe actualizarse á versión $minimumVersion ou posterior. Ata entón, as actividades quedan neste teléfono e subiranse despois da actualización.';
  }

  @override
  String get serverSignInHintBanner =>
      'As actividades gárdanse neste teléfono. Inicia sesión no teu servidor de Endurain para subilas.';

  @override
  String get serverSignInHintDismiss => 'Ocultar';

  @override
  String get notConfigured => 'Non configurado';

  @override
  String get notLoggedIn => 'Sen iniciar sesión';

  @override
  String get serverUrl => 'URL do servidor';

  @override
  String get serverProtocol => 'Protocolo';

  @override
  String get serverUrlHint => 'exemplo.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Iniciando sesión en $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Conexión insegura';

  @override
  String get warnHttpServerUrlMessage =>
      'Este URL do servidor usa HTTP sen cifrar. As túas credenciais e datos transmitiranse sen cifrado. Continúa só se entendes e aceptas o risco.';

  @override
  String get warnHttpServerUrlConfirm => 'Continuar de todos os xeitos';

  @override
  String get tileServerUrl => 'URL do servidor de teselas do mapa';

  @override
  String get mapTilesSettingsTitle => 'Teselas do mapa';

  @override
  String get mapTilesSettingsSubtitle =>
      'Servidor de teselas para debuxar os mapas';

  @override
  String get mapTilesSettingsNote =>
      'Aplícase mentres estás conectado a este servidor. Ao iniciar sesión de novo, substitúese pola configuración de teselas do teu servidor, se ten unha.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Non se puido cargar a configuración de teselas do mapa.';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Servidor de teselas diferente';

  @override
  String get tileServerHostWarningMessage =>
      'O host do servidor de teselas é diferente do host do teu servidor Endurain. As teselas cargaranse desde un servidor de terceiros. Queres continuar?';

  @override
  String get savedSuccessfully => 'Configuración gardada correctamente';

  @override
  String get diagnostics => 'Diagnósticos';

  @override
  String get diagnosticsSubtitle => 'Contexto local de fallos';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get privacyPolicySubtitle => 'Como xestiona Endurain os teus datos';

  @override
  String get openLinkFailed => 'Non foi posible abrir a ligazón';

  @override
  String get diagnosticsTitle => 'Diagnósticos';

  @override
  String get diagnosticsCollection => 'Recompilación';

  @override
  String get diagnosticsEnable => 'Recompilar diagnósticos';

  @override
  String get diagnosticsEnableSubtitle =>
      'Garda os eventos e erros recentes da aplicación neste dispositivo';

  @override
  String get diagnosticsDisabled =>
      'A recompilación de diagnósticos está desactivada. Activa esta opción para comezar a capturar eventos e erros da aplicación neste dispositivo.';

  @override
  String get diagnosticsEmpty => 'Aínda non se capturou ningún diagnóstico.';

  @override
  String get diagnosticsCopy => 'Copiar';

  @override
  String get diagnosticsCopied => 'Diagnósticos copiados';

  @override
  String get diagnosticsClear => 'Borrar';

  @override
  String get diagnosticsCleared => 'Diagnósticos borrados';

  @override
  String get diagnosticsSummary => 'Resumo';

  @override
  String get diagnosticsLastUpdated => 'Última actualización';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Eventos: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Erros: $count';
  }

  @override
  String get diagnosticsEvents => 'Eventos';

  @override
  String get diagnosticsNoEvents => 'Non se capturou ningún evento';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Evento: $event';
  }

  @override
  String get diagnosticsErrors => 'Erros';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Erro: $type';
  }

  @override
  String get diagnosticsActions => 'Accións';

  @override
  String get diagnosticsRawReport => 'Informe en bruto';

  @override
  String get healthSyncSettingsTitle => 'Sincronización de saúde';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importa adestramentos da túa plataforma de saúde';

  @override
  String get healthSyncScreenTitle => 'Sincronización de saúde';

  @override
  String get healthAccessScreenTitle => 'Acceso aos datos de saúde';

  @override
  String get healthAccessSettingsSubtitle =>
      'Garda gravacións e importa adestramentos';

  @override
  String get healthAccessSaveSection => 'Gardar';

  @override
  String get healthAccessImportSection => 'Importar';

  @override
  String get healthAccessImportSignedOut =>
      'Inicia sesión nun servidor de Endurain para importar adestramentos.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS non indica ás aplicacións se poden ler os datos de Saúde. Se faltan adestramentos ao importar, comproba o acceso de lectura de Endurain na aplicación Saúde.';

  @override
  String get healthAccessHowToChange => 'Como cambiar o acceso';

  @override
  String get healthAccessHowToChangeIos =>
      'Abre a aplicación Saúde, toca a túa imaxe de perfil, despois Aplicacións e servizos, e selecciona Endurain. Activa o que Endurain pode compartir para gardar as túas gravacións e o que pode ler para importar os teus adestramentos.';

  @override
  String get healthAccessAllow => 'Permitir acceso';

  @override
  String get healthAccessWorkouts => 'Adestramentos';

  @override
  String get healthAccessWorkoutRoutes => 'Rutas de adestramento';

  @override
  String get healthAccessHeartRate => 'Frecuencia cardíaca';

  @override
  String get healthAccessDistance => 'Distancia';

  @override
  String get healthAccessEnergy => 'Enerxía queimada';

  @override
  String get healthAccessAllowed => 'Permitido';

  @override
  String get healthAccessNeedsAttention => 'Necesita atención';

  @override
  String get healthAccessManagedBySystem =>
      'Xestionado na configuración do sistema';

  @override
  String get healthAccessBlockedTitle => 'Permite o acceso en Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect deixa de preguntar despois de que se denegue o acceso dúas veces. Abre Health Connect para permitir que Endurain garde e lea adestramentos, rutas, distancia e frecuencia cardíaca.';

  @override
  String get healthAccessOpenHealthConnect => 'Abrir Health Connect';

  @override
  String get healthSyncAuthorize => 'Comezar a importar';

  @override
  String get healthSyncInstallProvider => 'Instalar Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Requírese Health Connect para sincronizar os adestramentos. Instálao para continuar.';

  @override
  String get healthSyncUnsupported =>
      'A sincronización de saúde non está dispoñible neste dispositivo.';

  @override
  String get healthSyncSelectAll => 'Seleccionar todo';

  @override
  String get healthSyncClearSelection => 'Limpar';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importar seleccionados ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importáronse $count adestramentos.',
      one: 'Importouse $count adestramento.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Sen ruta GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Necesítase acceso á ruta';

  @override
  String get healthSyncEmptyState =>
      'Non se atopou ningún adestramento no período seleccionado.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Se falta un adestramento, comproba na aplicación Saúde que Endurain ten permiso para ler os adestramentos. iOS non avisa a Endurain cando este acceso está desactivado.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Algúns adestramentos non se poden importar ata que se conceda o acceso ás rutas de exercicio. Abre Health Connect → Permisos e permite as rutas de exercicio para Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Os adestramentos ao aire libre sen ruta GPS súbense sen mapa. Se a aplicación Saúde mostra unha ruta para algún, abre o teu perfil na aplicación Saúde, despois Aplicacións e servizos, selecciona Endurain e activa Rutas de adestramento.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'É posible que falten algúns adestramentos máis antigos. Se non permites «Acceso a datos anteriores», Health Connect só comparte os adestramentos a partir de 30 días antes de que lle deses acceso a Endurain por primeira vez.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Os adestramentos máis antigos non se amosan porque Endurain só pode ler o teu historial recente de Saúde. Para importalos, abre a aplicación Saúde, toca a túa imaxe de perfil, despois Aplicacións e servizos, selecciona Endurain e permítelle ler todo o teu historial.';

  @override
  String get healthSyncReviewAccess => 'Revisar o acceso';

  @override
  String get healthSyncAutoSyncTitle => 'Importar automaticamente';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Adestramentos novos, ao abrir a aplicación e, se se permite, en segundo plano.';

  @override
  String get healthSyncStopImporting => 'Deixar de importar';

  @override
  String get healthSyncStopImportingTitle =>
      'Deixar de importar adestramentos?';

  @override
  String get healthSyncStopImportingMessage =>
      'A importación automática desactívase e este teléfono esquece que adestramentos importou para este servidor. As actividades importadas quedan no teu historial e Endurain mantén o seu acceso aos datos de saúde.';

  @override
  String get healthSyncBadgeNonImportable => 'Non importable';

  @override
  String get healthSaveToggleLabel => 'Gardar gravacións';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Cada adestramento que gravas neste iPhone engádese a Apple Health, coa súa ruta, distancia e frecuencia cardíaca. O Apple Watch garda os seus propios adestramentos.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Cada adestramento que gravas neste teléfono ou no reloxo Wear OS engádese a Health Connect, coa súa ruta, distancia e frecuencia cardíaca.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain non ten permiso para gardar adestramentos.';

  @override
  String get healthSyncViewAvailable => 'Dispoñibles';

  @override
  String get healthSyncViewImported => 'Importados';

  @override
  String get healthSyncDateRange => 'Período dos adestramentos';

  @override
  String get healthSyncRange30Days => 'Últimos 30 días';

  @override
  String get healthSyncRange3Months => 'Últimos 3 meses';

  @override
  String get healthSyncRange6Months => 'Últimos 6 meses';

  @override
  String get healthSyncRangeYear => 'Último ano';

  @override
  String get healthSyncRangeAll => 'Todo o historial';

  @override
  String get healthSyncRangeCustom => 'Período personalizado';

  @override
  String get healthSyncImportedEmpty =>
      'Non hai adestramentos importados para esta conexión.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importado: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Restaurar';

  @override
  String get healthTab => 'Saúde';

  @override
  String get healthGroupRecovery => 'Recuperación';

  @override
  String get healthGroupBody => 'Corpo';

  @override
  String get healthGroupHabits => 'Hábitos diarios';

  @override
  String get healthMetricSleep => 'Sono';

  @override
  String get healthMetricRestingHeartRate => 'Frecuencia cardíaca en repouso';

  @override
  String get healthMetricOvernightHrv => 'HRV nocturna';

  @override
  String get healthMetricSkinTemperature => 'Temperatura da pel';

  @override
  String get healthMetricWeight => 'Peso';

  @override
  String get healthMetricSteps => 'Pasos';

  @override
  String get healthMetricWater => 'Auga';

  @override
  String get healthMetricFasting => 'Xaxún';

  @override
  String get healthMetricBowelMovements => 'Deposicións';

  @override
  String get healthFromBaseline => 'Respecto do teu valor habitual';

  @override
  String get healthNoDataToday => 'Sen datos hoxe';

  @override
  String get healthNoDataYet => 'Aínda sen datos';

  @override
  String healthTarget(String value) {
    return 'Obxectivo: $value';
  }

  @override
  String get healthNoTarget => 'Sen obxectivo';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent de $target';
  }

  @override
  String get healthBmi => 'IMC';

  @override
  String healthBmiValue(String value) {
    return 'IMC $value';
  }

  @override
  String get healthToday => 'Hoxe';

  @override
  String get healthYesterday => 'Onte';

  @override
  String healthCountToday(String count) {
    return '$count hoxe';
  }

  @override
  String get healthLastFast => 'Último xaxún';

  @override
  String get healthNotFasting => 'Sen xaxún';

  @override
  String get healthRangeWeek => '7 días';

  @override
  String get healthRangeMonth => '30 días';

  @override
  String get healthRangeQuarter => '90 días';

  @override
  String get healthRangeYear => 'Ano';

  @override
  String get healthRangeAll => 'Todo';

  @override
  String healthAveragePerDay(String period) {
    return 'Media por día, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Media, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Máis recente, $day';
  }

  @override
  String get healthBestDay => 'Mellor día';

  @override
  String get healthBestWeek => 'Mellor semana';

  @override
  String get healthBestMonth => 'Mellor mes';

  @override
  String get healthLongestNight => 'Noite máis longa';

  @override
  String get healthLowest => 'Mínimo';

  @override
  String get healthHighest => 'Máximo';

  @override
  String get healthDaysOnTarget => 'Días no obxectivo';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count de $total';
  }

  @override
  String get healthWeightChange => 'Variación';

  @override
  String get healthBodyFat => 'Graxa corporal';

  @override
  String get healthDays => 'Días';

  @override
  String get healthNights => 'Noites';

  @override
  String get healthEntries => 'Rexistros';

  @override
  String get healthFasts => 'Xaxúns';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fontes máis',
      many: '$count fontes máis',
      one: '$count fonte máis',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Introducido en Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin a través de $app';
  }

  @override
  String get healthSourceUnnamed => 'Fonte sen nome';

  @override
  String get healthWeeklyAverages => 'Cada punto é o día medio dunha semana.';

  @override
  String get healthMonthlyAverages => 'Cada punto é o día medio dun mes.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'O teu servidor mostra os últimos $count días de datos de saúde.',
      many: 'O teu servidor mostra os últimos $count días de datos de saúde.',
      one: 'O teu servidor mostra o último $count día de datos de saúde.',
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
    return '$metric, $period. Media $average, mínimo $lowest, máximo $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, tendencia recente';
  }

  @override
  String get healthNoRecords => 'Sen rexistros neste período';

  @override
  String get healthGuestTitle => 'Os teus datos de saúde, nun só lugar';

  @override
  String get healthGuestMessage =>
      'Inicia sesión nun servidor Endurain para ver o teu sono, peso, pasos e moito máis.';

  @override
  String get healthServerTooOldTitle => 'Actualiza o teu servidor';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Os teus datos de saúde aparecerán aquí cando se actualice o servidor. Agora executa Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Aínda sen datos de saúde';

  @override
  String get healthLoadFailedTitle =>
      'Non se puideron cargar os teus datos de saúde';

  @override
  String get healthRefreshFailed =>
      'Non se puido actualizar. Estes valores son anteriores.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Durmindo, $start – $end';
  }

  @override
  String get healthAsleep => 'Durmindo';

  @override
  String healthSleepScore(String score) {
    return 'Puntuación: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Puntuación: $score, calculada por Endurain';
  }

  @override
  String get healthStageAwake => 'Esperto';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Lixeiro';

  @override
  String get healthStageDeep => 'Profundo';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count veces',
      many: '$count veces',
      one: '$count vez',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Fases do sono, $start – $end';
  }

  @override
  String get healthDuringTheNight => 'Durante a noite';

  @override
  String get healthHeartRate => 'Frecuencia cardíaca';

  @override
  String get healthBloodOxygen => 'Osíxeno no sangue';

  @override
  String get healthBreathing => 'Respiración';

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
    return 'Mínimo: $value';
  }

  @override
  String get healthHrvBalanced => 'Equilibrado';

  @override
  String get healthHrvUnbalanced => 'Desequilibrado';

  @override
  String get healthHrvLow => 'Baixo';

  @override
  String get healthHrvPoor => 'Deficiente';

  @override
  String get healthFastInProgress => 'Xaxún en progreso';

  @override
  String healthFastStarted(String time) {
    return 'Inicio: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Acadas o obxectivo: $time';
  }

  @override
  String get healthFastTargetReached => 'Obxectivo acadado';

  @override
  String get healthFastTotal => 'Xaxúns';

  @override
  String get healthFastStreak => 'Racha actual';

  @override
  String get healthFastLongestStreak => 'Racha máis longa';

  @override
  String get healthFastAverage => 'Duración media';

  @override
  String get healthFastTime => 'Tempo total';

  @override
  String get healthFastCompletion => 'Completados';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      many: '$count días',
      one: '$count día',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Unha comida ao día';

  @override
  String get healthFastCustom => 'Personalizado';

  @override
  String get healthFastStatusInProgress => 'En progreso';

  @override
  String get healthFastStatusCompleted => 'Completado';

  @override
  String get healthFastStatusBroken => 'Roto';

  @override
  String get healthFastStatusCancelled => 'Cancelado';

  @override
  String get healthFastsEmpty => 'Aínda non hai xaxúns';

  @override
  String healthBristolType(String type) {
    return 'Tipo $type de Bristol';
  }

  @override
  String get healthStoolBrown => 'Marrón';

  @override
  String get healthStoolDarkBrown => 'Marrón escuro';

  @override
  String get healthStoolLightBrown => 'Marrón claro';

  @override
  String get healthStoolYellow => 'Amarelo';

  @override
  String get healthStoolGreen => 'Verde';

  @override
  String get healthStoolBlack => 'Negro';

  @override
  String get healthStoolRed => 'Vermello';

  @override
  String get healthStoolWhite => 'Branco';

  @override
  String healthWaterOwnNow(String value) {
    return '$value ata agora';
  }

  @override
  String get healthAddComposition => 'Engadir composición corporal';

  @override
  String get healthAddStages => 'Engadir fases do sono';

  @override
  String get healthEnterTotal => 'Introducir un total';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Isto está no futuro.';

  @override
  String get healthWaterTotal => 'Total do día';

  @override
  String get healthFastLength => 'Duración';

  @override
  String get healthOrderUnsavedTitle => 'Descartar a nova orde?';

  @override
  String get healthOrderUnsavedMessage => 'Aínda non a gardaches.';

  @override
  String get healthLogTitle => 'Que queres rexistrar?';

  @override
  String get healthLogEntry => 'Engadir rexistro';

  @override
  String healthLogMetric(String metric) {
    return 'Rexistrar: $metric';
  }

  @override
  String get healthEditEntry => 'Editar rexistro';

  @override
  String get healthDeleteEntry => 'Eliminar rexistro';

  @override
  String get healthDeleteTitle => 'Eliminar este rexistro?';

  @override
  String get healthDeleteMessage =>
      'Eliminarase do teu servidor. Esta acción non se pode desfacer.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Eliminarase do teu servidor, pero non da fonte $source. Esta acción non se pode desfacer.';
  }

  @override
  String get healthDelete => 'Eliminar';

  @override
  String get healthDay => 'Día';

  @override
  String get healthWokeUpOn => 'Día do espertar';

  @override
  String get healthEmptyMessage =>
      'Engade o teu primeiro rexistro ou importa o que o teu teléfono xa ten.';

  @override
  String healthSaveValue(String value) {
    return 'Gardar $value';
  }

  @override
  String get healthFieldRequired => 'Introduce un valor.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Introduce un valor de $lowest a $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Gárdase como un rexistro teu. Endurain úsao entón en lugar da fonte $source, a non ser que poñas $source en primeiro lugar na orde das túas fontes.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value ata agora, fonte: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Auga corporal';

  @override
  String get healthMuscleMass => 'Masa muscular';

  @override
  String get healthBoneMass => 'Masa ósea';

  @override
  String get healthFellAsleep => 'Adormecemento';

  @override
  String get healthWokeUp => 'Espertar';

  @override
  String get healthTimeAsleep => 'Tempo durmindo';

  @override
  String get healthHours => 'Horas';

  @override
  String get healthMinutes => 'Minutos';

  @override
  String get healthSleepTooLong => 'Isto é máis longo que a noite.';

  @override
  String get healthStagesTooLong =>
      'O sono profundo, lixeiro e REM suman máis que o tempo durmindo.';

  @override
  String get healthNotSet => 'Sen definir';

  @override
  String get healthDateTime => 'Data e hora';

  @override
  String get healthStoolType => 'Tipo de feces de Bristol';

  @override
  String get healthBristol1 => '1. Anacos duros separados';

  @override
  String get healthBristol2 => '2. Forma de salchicha con grumos';

  @override
  String get healthBristol3 => '3. Forma de salchicha con fendas';

  @override
  String get healthBristol4 => '4. Forma de salchicha, lisa e branda';

  @override
  String get healthBristol5 => '5. Anacos brandos con bordos definidos';

  @override
  String get healthBristol6 => '6. Pastosas, con bordos irregulares';

  @override
  String get healthBristol7 => '7. Líquidas';

  @override
  String get healthStoolColor => 'Cor';

  @override
  String get healthNotes => 'Notas';

  @override
  String get healthStartFast => 'Iniciar un xaxún';

  @override
  String get healthEditFast => 'Editar xaxún';

  @override
  String get healthFastType => 'Tipo de xaxún';

  @override
  String get healthFastStart => 'Inicio';

  @override
  String get healthFastEnd => 'Fin';

  @override
  String get healthFastResult => 'Resultado';

  @override
  String get healthFastEndBeforeStart =>
      'A fin ten que ser posterior ao inicio.';

  @override
  String get healthCompleteFast => 'Completar xaxún';

  @override
  String get healthBreakFast => 'Rematar antes';

  @override
  String get healthBreakFastTitle => 'Rematar este xaxún antes de tempo?';

  @override
  String get healthBreakFastMessage => 'Remata agora e gárdase como roto.';

  @override
  String get healthCancelFast => 'Cancelar xaxún';

  @override
  String get healthCancelFastTitle => 'Cancelar este xaxún?';

  @override
  String get healthCancelFastMessage =>
      'Remata agora e gárdase como cancelado.';

  @override
  String get healthKeepFasting => 'Seguir en xaxún';

  @override
  String get healthSetTarget => 'Establecer obxectivo';

  @override
  String healthTargetTitle(String metric) {
    return 'Obxectivo: $metric';
  }

  @override
  String get healthTargetPerDay => 'Por día';

  @override
  String get healthTargetHint => 'Deixa baleiro para non ter obxectivo.';

  @override
  String get healthUsed => 'Usado';

  @override
  String get healthDaySourcesNote =>
      'Endurain usa a primeira fonte da túa orde que teña un valor.';

  @override
  String get healthChangeOrder => 'Cambiar a orde das fontes';

  @override
  String get healthSources => 'Fontes';

  @override
  String get healthSourcesSubtitle =>
      'De onde veñen os teus datos e que se usa primeiro';

  @override
  String get healthSourcesOrderNote =>
      'Cando un día ten varios valores, úsase a primeira fonte desta lista que teña un. Isto tamén se aplica aos días pasados.';

  @override
  String get healthSaveOrder => 'Gardar orde';

  @override
  String get healthOrderSaved => 'Orde gardada.';

  @override
  String get healthYourSources => 'As túas fontes';

  @override
  String healthSourceSince(String date) {
    return 'Desde $date';
  }

  @override
  String get healthRenameSource => 'Cambiar o nome da fonte';

  @override
  String get healthSourceName => 'Nome';

  @override
  String get healthSourceNameHint =>
      'Déixao baleiro para usar o nome da propia aplicación.';

  @override
  String get sensorsTitle => 'Sensores';

  @override
  String get sensorsSettingsSubtitle =>
      'Monitores de frecuencia cardíaca e outros sensores externos';

  @override
  String get sensorsHeartRateSection => 'Frecuencia cardíaca';

  @override
  String get sensorsHeartRateHelp =>
      'Vincula un monitor de frecuencia cardíaca Bluetooth para ver a túa frecuencia cardíaca en directo.';

  @override
  String get sensorsBluetoothOff =>
      'O Bluetooth está desactivado. Actívao para conectar un sensor.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Permite o acceso ao Bluetooth para conectar un sensor.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Este dispositivo non admite Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Buscar sensores';

  @override
  String get sensorsScanning => 'Buscando…';

  @override
  String get sensorsStopScan => 'Deter';

  @override
  String get sensorsNoDevices =>
      'Aínda non se atoparon sensores de frecuencia cardíaca.';

  @override
  String get sensorsAvailableSection => 'Sensores dispoñibles';

  @override
  String get sensorsSavedSection => 'Sensor gardado';

  @override
  String get sensorsConnect => 'Conectar';

  @override
  String get sensorsConnecting => 'Conectando…';

  @override
  String get sensorsConnected => 'Conectado';

  @override
  String get sensorsDisconnect => 'Desconectar';

  @override
  String get sensorsForget => 'Esquecer';

  @override
  String get sensorsConnectionFailed =>
      'Non se puido conectar. Téntao de novo.';

  @override
  String get sensorsPermissionRequired =>
      'Necesítase permiso de Bluetooth para atopar sensores.';

  @override
  String get sensorsUnknownDevice => 'Sensor descoñecido';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Potencia';

  @override
  String get sensorsPowerHelp =>
      'Vincula un medidor de potencia Bluetooth para ver a túa potencia en directo.';

  @override
  String get sensorsNoPowerDevices =>
      'Aínda non se atoparon medidores de potencia.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Cadencia';

  @override
  String get sensorsCadenceHelp =>
      'Vincula un sensor de cadencia Bluetooth para ver a túa cadencia en directo.';

  @override
  String get sensorsNoCadenceDevices =>
      'Aínda non se atoparon sensores de cadencia.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Informes de fallos remotos';

  @override
  String get diagnosticsRemoteEnable => 'Enviar informes de fallos';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Envía informes de fallos e erros a un servidor de diagnóstico. Isto é independente dos diagnósticos locais: podes activar ambos, un ou ningún.';

  @override
  String get diagnosticsRemoteActive => 'Estanse enviando informes de fallos';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Os informes de fallos remotos non están dispoñibles nesta versión.';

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
  String get unitsTitle => 'Unidades';

  @override
  String get unitsSubtitle =>
      'Unidades de distancia, velocidade, altitude e peso';

  @override
  String get unitsSystemDefault => 'Seguir a rexión do dispositivo';

  @override
  String get unitsMetric => 'Métrico (km, kg)';

  @override
  String get unitsImperial => 'Imperial (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'O servidor intentou redirixir a unha conexión non segura. A solicitude bloqueouse para protexer as túas credenciais.';

  @override
  String get errorTooManyRedirects =>
      'O servidor redirixiu demasiadas veces. Comproba o enderezo do servidor.';

  @override
  String get audioAnnouncementsTitle => 'Anuncios de voz';

  @override
  String get audioAnnouncementsSubtitle =>
      'Actualizacións de voz sobre distancia, tempo, ritmo ou velocidade';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Anunciar o progreso da actividade';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Di en voz alta a túa distancia, tempo, ritmo ou velocidade durante unha gravación';

  @override
  String get audioAnnouncementsDuckSwitch => 'Baixar outro audio mentres fala';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Reduce temporalmente o volume doutro audio durante cada anuncio';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Avisar durante estas actividades';

  @override
  String get audioAnnouncementsByDistance => 'Distancia';

  @override
  String get audioAnnouncementsByTime => 'Tempo';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Cada $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Cada $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Diminuír intervalo';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Aumentar intervalo';

  @override
  String get audioAnnouncementsPreview => 'Escoitar exemplo';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'A mostra do anuncio non está dispoñible neste dispositivo';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Os cambios aplícanse á túa vindeira gravación.';

  @override
  String get recordingViewStats => 'Estatísticas';

  @override
  String get activitySplitCurrent => 'Parcial actual';

  @override
  String get activitySplitLast => 'Último parcial';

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
  String get activityLapsHeading => 'Voltas';

  @override
  String get recordingScreenSettingsTitle => 'Pantalla de gravación';

  @override
  String get recordingScreenSettingsSubtitle =>
      'O que amosa unha gravación ao comezar';

  @override
  String get recordingScreenSettingsDescription =>
      'Escolle a vista coa que comeza unha gravación nova. Podes cambiar entre as estatísticas e o mapa en calquera momento; cambiar non modifica este axuste.';

  @override
  String get splitSettingsTitle => 'Parciais';

  @override
  String get splitSettingsSubtitle =>
      'Duración do parcial para cada actividade';

  @override
  String get splitSettingsDescription =>
      'Os parciais amósanse mentres gravas e os avisos dinse ao final de cada un.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Actividades favoritas';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'As actividades que se amosan primeiro';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Estas catro actividades amósanse primeiro ao escoller unha actividade, na aplicación e no teu reloxo. As demais están en Máis actividades.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favorita $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Os avisos dinse ao final de cada parcial. Define a súa duración en Parciais.';

  @override
  String get recordingViewMap => 'Mapa';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distancia $distance. Tempo $duration. Volta: $lapMetric. Total: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Sen ritmo';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value por quilómetro';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value por milla';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Volta $lap. Tempo $duration. Distancia $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Inicia sesión de novo para importar os teus datos de saúde.';

  @override
  String get errorHealthDataImportFailed =>
      'Non se puideron importar os teus datos de saúde. Téntao de novo.';

  @override
  String get errorHealthDataRefused => 'O servidor non aceptou este valor.';

  @override
  String get errorHealthDataSourceLimit =>
      'A túa conta xa ten datos de saúde de tantas aplicacións como admite o servidor. Non se poden importar datos dunha aplicación nova.';

  @override
  String get healthDataTitle => 'Datos de saúde diarios';

  @override
  String get healthDataSettingsSubtitle => 'Importar pasos, sono, peso e auga';

  @override
  String healthDataSetupIntro(String store) {
    return 'Escolle o que Endurain pode ler de $store e enviar ao teu servidor. Non se envía nada ata que inicies unha importación ou actives a importación automática.';
  }

  @override
  String get healthDataTotalPerDay => 'Total por día';

  @override
  String get healthDataSleepAndRecovery => 'Sono e recuperación';

  @override
  String get healthDataSleepDescription =>
      'Fases, frecuencia cardíaca, frecuencia cardíaca en repouso, HRV, osíxeno no sangue, respiración e temperatura da pel durante a noite';

  @override
  String get healthDataWeightDescription => 'Coa graxa corporal, cando se mide';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Coa graxa e a auga corporais, cando se miden';

  @override
  String get healthDataHowFarBack => 'Ata onde retroceder';

  @override
  String get healthDataRange90Days => 'Últimos 90 días';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Enviados a $server. Endurain nunca modifica aquí os teus datos de $store.';
  }

  @override
  String get healthDataContinue => 'Continuar';

  @override
  String get healthDataAutoSubtitle =>
      'Ao abrir a aplicación e, se se permite, en segundo plano';

  @override
  String get healthDataWhatToImport => 'Que importar';

  @override
  String get healthDataNothingSelected => 'Nada seleccionado';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Días de pasos',
      one: 'Día de pasos',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noites de sono',
      one: 'Noite de sono',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rexistros de peso',
      one: 'Rexistro de peso',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Días de auga',
      one: 'Día de auga',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Aínda sen importar';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted pasos',
      one: '$formatted paso',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration de sono';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume de auga';
  }

  @override
  String get healthDataImport => 'Importar';

  @override
  String healthDataImportFrom(String store) {
    return 'Importar de $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importar $count días',
      one: 'Importar $count día',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importando: $done de $total días';
  }

  @override
  String get healthDataStop => 'Deter';

  @override
  String get healthDataStopping => 'Detendo…';

  @override
  String get healthDataUpToDate => 'Actualizado';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Última importación: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'A última importación non rematou';

  @override
  String get healthDataNoneFound =>
      'Non se atoparon datos de saúde nestes días.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Pode que o acceso de Endurain estea desactivado. iOS non llo indica ás aplicacións.';

  @override
  String get healthDataHowToChangeIos =>
      'Abre a aplicación Saúde, toca a túa imaxe de perfil, despois Aplicacións e servizos, e selecciona Endurain. Activa os datos que queiras importar.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Sen permiso en Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect só comparte os días máis antigos se permites «Acceso a datos anteriores».';

  @override
  String get healthDataHistoryLimitIos =>
      'Os días máis antigos non se amosan porque Endurain só pode ler o teu historial recente de Saúde. Para importalos, abre a aplicación Saúde, toca a túa imaxe de perfil, despois Aplicacións e servizos, selecciona Endurain e permítelle ler todo o teu historial.';

  @override
  String healthDataServerLimit(String date) {
    return 'O teu servidor acepta datos de saúde a partir do $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Días desde o $date. A importación abrangue todo o período.';
  }

  @override
  String get healthDataImportedEmpty => 'Aínda non se importou nada.';

  @override
  String get healthDataInstallDescription =>
      'Requírese Health Connect para importar datos de saúde. Instálao ou actualízao para continuar.';

  @override
  String get healthDataSignInTitle => 'Inicia sesión de novo para importar';

  @override
  String get healthDataSignInMessage =>
      'O teu servidor precisa saber que aplicación envía estes datos. Iniciaches sesión antes de que Endurain llo indicase.';

  @override
  String get healthDataSignInKeepsData =>
      'As túas gravacións e axustes quedan neste teléfono.';

  @override
  String get healthDataSignInButton => 'Iniciar sesión de novo';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from a $to';
  }

  @override
  String get healthDataSkinTemperatureChange =>
      'Variación da temperatura da pel';
}
