// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get error => 'Error';

  @override
  String get ok => 'Aceptar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get back => 'Atrás';

  @override
  String get requiredField => 'Este campo es obligatorio';

  @override
  String get invalidUrl => 'Introduce una URL válida';

  @override
  String get errorActivityUploadFailed => 'No se pudo subir la actividad';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'No se pudo subir la actividad: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'El formato del archivo no es compatible';

  @override
  String get errorActivityIngestionInvalidFile =>
      'El archivo está dañado o no se pudo leer';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'No se encontraron actividades en el archivo';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Algo salió mal al importar la actividad. Inténtalo de nuevo.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'El proveedor de actividades no está disponible en este momento. Inténtalo de nuevo más tarde.';

  @override
  String get errorActivityUploadNotConfigured =>
      'La subida de actividades aún no está configurada';

  @override
  String get errorActivityGpxCleanupFailed =>
      'No se pudo eliminar el archivo temporal de la actividad';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'No se pudo preparar el archivo para subir la actividad';

  @override
  String get errorActivityLocalActivityNotFound =>
      'No se pudo encontrar esta actividad local';

  @override
  String get errorActivityLocalDeleteFailed =>
      'No se pudo eliminar la actividad local';

  @override
  String get errorLocalDataDeleteFailed =>
      'Se cerró la sesión, pero no se pudieron eliminar algunos datos locales';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Termina o descarta la grabación actual antes de eliminar los datos locales';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Estos datos los guardó una versión más reciente de Endurain. Actualiza la aplicación para abrirlos.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Esta cuenta ya se está eliminando';

  @override
  String get errorAccountDeletionFailed =>
      'No se pudo eliminar la cuenta. Inténtalo de nuevo';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Eres el único administrador de este servidor. Nombra administrador a otro usuario antes de eliminar tu cuenta';

  @override
  String get errorAccountDeletionLoadFailed =>
      'No se pudieron cargar los datos de tu cuenta. Inténtalo de nuevo';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'La contraseña o el código son incorrectos';

  @override
  String get errorActivityLocalGpxMissing =>
      'El archivo de actividad local no está disponible';

  @override
  String get errorActivityLocalLoadFailed =>
      'No se pudieron cargar las actividades locales';

  @override
  String get errorActivityLocalRecordInvalid =>
      'No se pudo guardar esta actividad';

  @override
  String get errorActivityLocalSaveFailed =>
      'No se pudo guardar la actividad localmente';

  @override
  String get errorFetchProvidersFailed =>
      'No se pudieron cargar los proveedores de inicio de sesión';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'No se pudieron cargar los proveedores de inicio de sesión: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'No se pudo cargar la configuración del servidor';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'No se pudo cargar la configuración del servidor: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'No se pudo convertir el entrenamiento en un archivo de actividad';

  @override
  String get errorHealthImportFailed => 'No se pudo importar el entrenamiento';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'No se pudo importar el entrenamiento: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Se denegó el acceso a los datos de salud';

  @override
  String get errorHealthUnavailable =>
      'Los datos de salud no están disponibles en este dispositivo';

  @override
  String get errorHealthReadFailed => 'No se pudieron leer los datos de salud';

  @override
  String get errorHealthRecordsLoadFailed =>
      'No se pudieron cargar tus datos de salud. Inténtalo de nuevo.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'No se pudo guardar el cambio. Inténtalo de nuevo.';

  @override
  String get errorHealthEntryChanged =>
      'Mientras tanto, esto se ha modificado en otro lugar. Revísalo y vuelve a guardar.';

  @override
  String get errorHealthEntryExists =>
      'Ya tienes una entrada propia para este día. Vuelve a guardar para modificarla.';

  @override
  String get errorHealthEntryInvalid =>
      'El servidor no ha aceptado estos valores. Revísalos e inténtalo de nuevo.';

  @override
  String get errorHealthFastOverlaps =>
      'Este ayuno se solapa con otro, o hay otro ayuno todavía en curso.';

  @override
  String get errorHealthSaveFailed =>
      'No se pudo guardar el entrenamiento en salud';

  @override
  String get errorLoginError => 'No se pudo iniciar sesión';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'No se pudo iniciar sesión: $details';
  }

  @override
  String get errorLoginFailed => 'Error al iniciar sesión';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Error al iniciar sesión: $details';
  }

  @override
  String get errorMfaVerificationError => 'No se pudo verificar el código MFA';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'No se pudo verificar el código MFA: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Error en la verificación MFA';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Error en la verificación MFA: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'El servidor no devolvió ningún ID de sesión';

  @override
  String get errorMfaSessionMissing =>
      'Se ha perdido tu sesión de inicio de sesión. Inicia sesión de nuevo.';

  @override
  String get errorSsoCallbackFailed =>
      'No se pudo completar el inicio de sesión único. Inténtalo de nuevo.';

  @override
  String get errorNotAuthenticated => 'No has iniciado sesión';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'No se encontró el verificador de inicio de sesión. Vuelve a iniciar sesión.';

  @override
  String get errorServerUrlNotConfigured =>
      'La URL del servidor no está configurada';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Este servidor requiere una conexión segura (HTTPS)';

  @override
  String get errorSessionExpired =>
      'Tu sesión ha caducado. Inicia sesión de nuevo.';

  @override
  String get errorSsoTokenExchangeError =>
      'No se pudo completar el inicio de sesión SSO';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'No se pudo completar el inicio de sesión SSO: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Error en el intercambio de tokens';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Error en el intercambio de tokens: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Se agotó el tiempo de espera de la solicitud. Comprueba tu conexión e inténtalo de nuevo.';

  @override
  String get errorNetworkUnavailable =>
      'No se pudo conectar con el servidor. Comprueba tu conexión y la dirección del servidor';

  @override
  String get errorSecureConnectionFailed =>
      'No se pudo establecer una conexión segura con el servidor. Comprueba que su certificado sea válido y de confianza en este dispositivo, y que la fecha y la hora del dispositivo sean correctas.';

  @override
  String get errorServerUpgradeInProgress =>
      'El servidor se está actualizando. Inténtalo de nuevo más tarde.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Este servidor usa una versión antigua de Endurain. La aplicación necesita Endurain $minimumVersion o posterior.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'No se puede eliminar del almacenamiento seguro. Es posible que el almacenamiento del dispositivo no esté disponible.';

  @override
  String get errorSecureStorageReadFailed =>
      'No se puede leer del almacenamiento seguro. Es posible que el almacenamiento del dispositivo no esté disponible.';

  @override
  String get errorSecureStorageWriteFailed =>
      'No se puede escribir en el almacenamiento seguro. Es posible que el almacenamiento del dispositivo no esté disponible.';

  @override
  String get errorSettingSaveFailed => 'No se pudo guardar esta configuración';

  @override
  String get errorUnexpectedResponseFormat =>
      'El servidor devolvió una respuesta inesperada';

  @override
  String get errorUnsupportedHttpMethod => 'Método HTTP no admitido';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Método HTTP no admitido: $details';
  }

  @override
  String get errorSignUpFailed => 'No se pudo crear la cuenta';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'No se pudo crear la cuenta: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'No se pudo reenviar el correo de verificación. Inténtalo de nuevo más tarde.';

  @override
  String get errorSignUpUsernameTaken => 'Ese nombre de usuario ya está en uso';

  @override
  String get errorSignUpDisabled => 'Este servidor no acepta cuentas nuevas';

  @override
  String get errorSignUpStepUnsupported =>
      'El servidor respondió al registro con un paso que esta versión de la aplicación no admite. Actualiza la aplicación e inténtalo de nuevo.';

  @override
  String get errorLoginInvalidCredentials =>
      'Nombre de usuario o contraseña incorrectos. Si te registraste hace poco, puede que tu cuenta aún esté pendiente de verificar el correo o de la aprobación de un administrador.';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get logoutConfirmTitle => 'Cerrar sesión';

  @override
  String get logoutConfirmMessage => '¿Seguro que quieres cerrar sesión?';

  @override
  String get legacyDataTitle =>
      'Actividades de antes de la actualización del servidor';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Este dispositivo tiene actividades guardadas para una cuenta de este servidor de antes de que se actualizara. ¿Son tuyas, $username? Si lo son, las que siguen pendientes se subirán a tu cuenta.';
  }

  @override
  String get legacyDataMessage =>
      'Este dispositivo tiene actividades guardadas para una cuenta de este servidor de antes de que se actualizara. ¿Pertenecen a la cuenta con la que acabas de iniciar sesión? Si es así, las que siguen pendientes se subirán a ella.';

  @override
  String get legacyDataConfirm => 'Son mías';

  @override
  String get legacyDataDecline => 'No son mías';

  @override
  String get errorActivityUploadLimit =>
      'El servidor tiene demasiadas subidas tuyas en curso. La aplicación lo intentará de nuevo más tarde.';

  @override
  String get errorPasswordChangeFailed => 'No se pudo cambiar la contraseña';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'No se pudo cambiar la contraseña: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Este servidor pidió un paso de inicio de sesión que esta versión de la aplicación no admite. Actualiza la aplicación e inténtalo de nuevo.';

  @override
  String get errorSsoEmailMissing =>
      'Tu proveedor de identidad no compartió una dirección de correo, que es necesaria para crear tu cuenta.';

  @override
  String get errorSsoEmailUnverified =>
      'Tu proveedor de identidad no ha verificado tu dirección de correo. Verifícala allí e inténtalo de nuevo.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Ninguna cuenta coincide con este inicio de sesión y este servidor no crea cuentas automáticamente. Pregunta a tu administrador.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Una cuenta ya usa esta dirección de correo, pero este proveedor no puede iniciar sesión en ella. Inicia sesión de otra forma o pregunta a tu administrador.';

  @override
  String get errorSsoApprovalPending =>
      'Tu cuenta está esperando la aprobación de un administrador.';

  @override
  String get errorSsoAccountDisabled =>
      'Esta cuenta está desactivada. Ponte en contacto con tu administrador.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Este servidor no permite el inicio de sesión único desde esta aplicación. Pide a tu administrador que añada com.endurain.endurain:/auth/sso/callback a ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Tu administrador exige la verificación en dos pasos. Configúrala en la aplicación web de Endurain e inténtalo de nuevo.';

  @override
  String get errorActivityFileTooLarge =>
      'El archivo de la actividad es demasiado grande para este servidor';

  @override
  String get errorActivityUnsupportedFileType =>
      'Este servidor no acepta este tipo de archivo de actividad';

  @override
  String get errorTooManyRequests =>
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.';

  @override
  String get passwordChangeTitle => 'Elige una contraseña nueva';

  @override
  String get passwordChangeMessage =>
      'Un administrador estableció tu contraseña. Elige una nueva para terminar de iniciar sesión.';

  @override
  String get newPassword => 'Contraseña nueva';

  @override
  String get confirmNewPassword => 'Confirma la contraseña nueva';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  @override
  String get changePassword => 'Cambiar contraseña';

  @override
  String get logoutServerFailedWarning =>
      'No se pudo cerrar sesión en el servidor, pero se cerró localmente';

  @override
  String get logoutAndDeleteLocalData =>
      'Cerrar sesión y eliminar los datos locales';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Se eliminarán las actividades, las rutas, las importaciones de salud y las sesiones del reloj guardadas en este dispositivo, incluidas las actividades que aún no se han subido. Esta acción no se puede deshacer.';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountWarning =>
      'Esto elimina de forma permanente tu cuenta de Endurain y todo lo que el servidor conserva de ella: actividades, datos de salud, equipo y ajustes. También se eliminan las actividades y las importaciones de salud almacenadas en este dispositivo.';

  @override
  String get deleteAccountInWebApp =>
      'Tu cuenta inicia sesión mediante un proveedor de identidad, por lo que la eliminación se confirma con un nuevo inicio de sesión en la aplicación web de Endurain. Abre la aplicación web y elimina la cuenta en sus ajustes de seguridad. Después, usa aquí «Cerrar sesión y eliminar los datos locales» para borrar lo que conserva este dispositivo.';

  @override
  String get deleteAccountOpenWebApp => 'Abrir la aplicación web';

  @override
  String get deleteAccountConfirmTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountConfirmMessage =>
      'Tu cuenta y todos sus datos se eliminarán de forma permanente. Esta acción no se puede deshacer.';

  @override
  String get deleteAccountDone => 'Tu cuenta se ha eliminado.';

  @override
  String get ssoBrowserLaunchFailed =>
      'No se pudo abrir el inicio de sesión SSO en el navegador del sistema';

  @override
  String ssoSignInWith(String provider) {
    return 'Iniciar sesión con $provider';
  }

  @override
  String get ssoOrDivider => 'O';

  @override
  String get next => 'Siguiente';

  @override
  String get username => 'Nombre de usuario';

  @override
  String get usernameHint => 'Introduce tu nombre de usuario';

  @override
  String get password => 'Contraseña';

  @override
  String get passwordHint => 'Introduce tu contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get mfaTitle => 'Autenticación de dos factores';

  @override
  String get mfaCode => 'Código MFA';

  @override
  String get mfaCodeHint => 'Introduce el código de 6 dígitos';

  @override
  String get mfaCodeRequired => 'Introduce el código MFA';

  @override
  String get mfaBackupCode => 'Código de respaldo';

  @override
  String get mfaBackupCodeHint =>
      'Introduce uno de tus códigos de respaldo de 8 caracteres';

  @override
  String get mfaUseBackupCode => 'Usar un código de respaldo';

  @override
  String get mfaUseAuthenticatorCode =>
      'Usar un código de la app de autenticación';

  @override
  String get verify => 'Verificar';

  @override
  String get signUpLink => '¿No tienes cuenta? Regístrate';

  @override
  String get signUpCreateAccount => 'Crear cuenta';

  @override
  String get signUpName => 'Nombre';

  @override
  String get signUpEmail => 'Correo electrónico';

  @override
  String get signUpConfirmPassword => 'Confirmar contraseña';

  @override
  String get signUpPasswordFromEmail =>
      'Elegirás tu contraseña desde el enlace que te enviaremos por correo.';

  @override
  String get signUpInvalidUsername =>
      'Usa solo las letras a–z sin tildes ni eñes, números, puntos, guiones y guiones bajos';

  @override
  String get signUpInvalidEmail => 'Introduce una dirección de correo válida';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Usa al menos $min caracteres';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Revisa tu correo. Abre el enlace que enviamos a $email para verificar tu dirección y elegir tu contraseña.';
  }

  @override
  String get signUpAwaitApproval =>
      'Tu cuenta se ha creado. Un administrador debe aprobarla antes de que puedas iniciar sesión.';

  @override
  String get signUpReady => 'Tu cuenta se ha creado. Ya puedes iniciar sesión.';

  @override
  String get signUpBackToLogin => 'Volver al inicio de sesión';

  @override
  String get signUpResendVerification => 'Reenviar correo de verificación';

  @override
  String get signUpResendSent =>
      'Si esta dirección está pendiente de verificación, un correo nuevo va de camino.';

  @override
  String get activityDiscard => 'Descartar';

  @override
  String get activityDiscardConfirmMessage =>
      'Esto eliminará los puntos registrados de esta actividad.';

  @override
  String get activityDiscardConfirmTitle => '¿Descartar la actividad?';

  @override
  String get activityLocationPermissionDenied =>
      'Se necesita permiso de ubicación para registrar una actividad.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'El permiso de ubicación está bloqueado. Abre la configuración para permitir el acceso a la ubicación.';

  @override
  String get activityLocationPrecisionRequired =>
      'Para registrar se necesita la ubicación precisa. Abre la configuración para permitir la ubicación precisa.';

  @override
  String get activityLocationServiceDisabled =>
      'Los servicios de ubicación están desactivados.';

  @override
  String get activityLocationStreamFailed =>
      'Las actualizaciones de ubicación se detuvieron inesperadamente.';

  @override
  String get activityGpxGenerationFailed =>
      'No se pudo crear el archivo GPX de la actividad.';

  @override
  String get activityLocalSaveFailed =>
      'No se pudo guardar esta actividad en este dispositivo.';

  @override
  String get activityOpenSettings => 'Abrir configuración';

  @override
  String get activityPause => 'Pausar';

  @override
  String get activityRecordingEmpty => 'No se registró ningún punto GPS.';

  @override
  String get activityRecordingFailed => 'Error en la grabación.';

  @override
  String get activityResume => 'Reanudar';

  @override
  String get activityRetryUpload => 'Reintentar subida';

  @override
  String get activityDone => 'Listo';

  @override
  String get activityViewHistory => 'Ver historial';

  @override
  String get activityDeleteLocal => 'Eliminar copia local';

  @override
  String get activityExportFile => 'Compartir archivo de actividad';

  @override
  String get activityExportFileSubject => 'Actividad de Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => '¿Eliminar la actividad local?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Esto elimina el registro de la actividad local y el archivo de actividad de este dispositivo.';

  @override
  String get activityStart => 'Iniciar';

  @override
  String get activityTrackingNotificationTitle => 'Grabando actividad';

  @override
  String get activityTrackingNotificationText =>
      'Endurain está siguiendo tu ubicación para registrar esta actividad.';

  @override
  String get activityStatDistance => 'Distancia';

  @override
  String get activityStatDuration => 'Tiempo';

  @override
  String get activityStatElapsedTime => 'Tiempo transcurrido';

  @override
  String get activityStatSpeed => 'Velocidad';

  @override
  String get activityStatPace => 'Ritmo';

  @override
  String get activityStatMaxSpeed => 'Velocidad máxima';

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
  String get activityStop => 'Detener';

  @override
  String get activityStopAndSave => 'Detener y guardar';

  @override
  String get activityStopConfirmMessage =>
      'Elige si quieres conservar esta grabación o descartarla.';

  @override
  String get activityStopConfirmTitle => '¿Finalizar la actividad?';

  @override
  String get activityStopping => 'Deteniendo';

  @override
  String get activityTypeHike => 'Senderismo';

  @override
  String get activityTypeLabel => 'Tipo de actividad';

  @override
  String get activityTypeOther => 'Otro';

  @override
  String get activityTypeRide => 'Ciclismo';

  @override
  String get activityTypeRun => 'Carrera';

  @override
  String get activityTypeWalk => 'Caminata';

  @override
  String get activityTypeTrailRun => 'Trail running';

  @override
  String get activityTypeTrackRun => 'Carrera en pista';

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
  String get activityTypeSnowShoeing => 'Raquetas de nieve';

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
  String get activityTypeOpenWaterSwimming => 'Natación en aguas abiertas';

  @override
  String get activityTypeAlpineSki => 'Esquí alpino';

  @override
  String get activityTypeNordicSki => 'Esquí nórdico';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Patinaje sobre hielo';

  @override
  String get activityTypeInlineSkating => 'Patinaje en línea';

  @override
  String get activityTypeGroupRunning => 'Carrera';

  @override
  String get activityTypeGroupCycling => 'Ciclismo';

  @override
  String get activityTypeGroupWalking => 'Caminata y senderismo';

  @override
  String get activityTypeGroupWater => 'Deportes acuáticos';

  @override
  String get activityTypeGroupWinter => 'Deportes de invierno';

  @override
  String get activityTypeMore => 'Más actividades';

  @override
  String get activityUploadFailed => 'Error en la subida';

  @override
  String get activityUploadCleanupFailed =>
      'Subida completada, pero falló la limpieza';

  @override
  String get activityUploadReady => 'Lista para subir';

  @override
  String get activityUploadAwaitingSignIn =>
      'Guardada en este dispositivo. Se subirá cuando inicies sesión.';

  @override
  String get activityUploaded => 'Subida';

  @override
  String get activityUploading => 'Subiendo';

  @override
  String get activityUploadStatusPending => 'Pendiente';

  @override
  String get activityUploadStatusUploaded => 'Subida';

  @override
  String get activityUploadStatusFailed => 'Fallida';

  @override
  String get activityHistoryTitle => 'Historial de actividades';

  @override
  String get activityHistorySettingsSubtitle =>
      'Actividades completadas guardadas en este dispositivo';

  @override
  String get activityRetainUploadedFiles =>
      'Conservar los archivos de actividad subidos';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Guarda los archivos de actividad completados en el almacenamiento privado de la app después de subirlos.';

  @override
  String get activityAutoPauseTitle => 'Pausa automática';

  @override
  String get activityAutoPauseSubtitle =>
      'Pausa automáticamente cuando dejas de moverte';

  @override
  String get activityAutoPauseToggleLabel => 'Pausar automáticamente';

  @override
  String get activityAutoPauseToggleDescription =>
      'Pausa la grabación cuando dejas de moverte y la reanuda en cuanto vuelves a moverte.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Elige cuánto tiempo sin movimiento se debe esperar antes de pausar.';

  @override
  String get activityAutoPauseWearOsNote =>
      'La app de Wear OS también usa este ajuste. Se pausa en cuanto te detienes, sin la espera. La pausa automática solo funciona con las actividades que admite el reloj. Un entrenamiento que ya está en marcha en el reloj mantiene el ajuste con el que empezó.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'La app del Apple Watch también usa estos ajustes. Un entrenamiento que ya está en marcha en el reloj mantiene el ajuste con el que empezó.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds segundos';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Frecuencia cardíaca de Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Graba la frecuencia cardíaca de dispositivos como los AirPods Pro 3. Al iniciar una grabación, termina el entrenamiento en marcha en otra app. No se usa mientras haya conectado un sensor de frecuencia cardíaca Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      '¿Usar la frecuencia cardíaca de Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Así se graba la frecuencia cardíaca de dispositivos como los AirPods Pro 3. iOS solo lo permite mientras Endurain ejecuta un entrenamiento, y eso termina cualquier entrenamiento en marcha en otra app. Puedes cambiarlo más adelante en Configuración > Sensores.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Usar';

  @override
  String get activityHealthHeartRateQuestionDecline => 'No usar';

  @override
  String get activityAutoPausedIndicator => 'En pausa automática';

  @override
  String get activityPausedIndicator => 'En pausa';

  @override
  String get activityLiveActivityStale => 'Abre Endurain para seguir grabando';

  @override
  String get startCountdownSettingsTitle => 'Cuenta atrás de inicio';

  @override
  String get startCountdownSettingsSubtitle =>
      'Cuenta atrás antes de empezar a grabar';

  @override
  String get startCountdownToggleLabel => 'Cuenta atrás antes de empezar';

  @override
  String get startCountdownToggleDescription =>
      'Te da tiempo para guardar el teléfono antes de que empiece la grabación.';

  @override
  String get startCountdownDurationHelperText =>
      'Elige cuánto dura la cuenta atrás.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds segundos';
  }

  @override
  String get startCountdownVoiceLabel => 'Decir la cuenta atrás en voz alta';

  @override
  String get startCountdownVoiceDescription =>
      'Lee en voz alta los últimos segundos y avisa cuando la grabación ha empezado.';

  @override
  String get activityStartCountdownTitle => 'La grabación empieza en';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Segundos restantes: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Empezar ahora';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Grabación iniciada';

  @override
  String get audioAnnouncementsAutoPaused => 'Grabación en pausa';

  @override
  String get audioAnnouncementsAutoResumed => 'Grabación reanudada';

  @override
  String get activityHistoryEmpty =>
      'No hay actividades completadas guardadas en este dispositivo.';

  @override
  String get activityHistoryLoadFailed =>
      'No se pudieron cargar las actividades locales.';

  @override
  String get activityHistoryRefresh => 'Actualizar';

  @override
  String get activityHistoryLocalActivities => 'Actividades locales';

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
  String get activityHistoryLoadMore => 'Cargar más';

  @override
  String get activityHistoryDetailsTitle => 'Detalles de la actividad';

  @override
  String get activityHistoryDetailsMissing =>
      'Esta actividad local ya no está disponible.';

  @override
  String get activityHistorySummary => 'Resumen';

  @override
  String get activityHistoryActions => 'Acciones';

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
  String get activityHistoryAverageSpeed => 'Velocidad media';

  @override
  String get activityHistoryPointCount => 'Puntos GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Subida';

  @override
  String get activityHistoryFileStatus => 'Archivo de actividad';

  @override
  String get activityRouteMapSemanticsLabel =>
      'Mapa de la ruta de la actividad';

  @override
  String get activityHistoryFileAvailable => 'Guardado en este dispositivo';

  @override
  String get activityHistoryFileMissing => 'No disponible en este dispositivo';

  @override
  String get recordTab => 'Grabar';

  @override
  String get myLocation => 'Mi ubicación';

  @override
  String get mapSemanticsLabel => 'Mapa de tu ubicación y de la ruta grabada';

  @override
  String get settingsTab => 'Configuración';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® es una marca registrada de João Vitória Silva';

  @override
  String get settingsScreen => 'Configuración';

  @override
  String get settingsSectionAccount => 'Cuenta';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionRecording => 'Grabación';

  @override
  String get settingsSectionDevices => 'Dispositivos e integraciones';

  @override
  String get settingsSectionData => 'Datos';

  @override
  String get settingsSectionPrivacySupport => 'Privacidad y soporte';

  @override
  String get deviceAccessTitle => 'Acceso al dispositivo';

  @override
  String get deviceAccessSubtitle =>
      'Gestionar la ubicación y el acceso a los datos de salud';

  @override
  String get deviceAccessLocationSection => 'Ubicación';

  @override
  String get deviceAccessHealthSection => 'Datos de salud';

  @override
  String get deviceAccessLocationTitle => 'Acceso a la ubicación';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Acceso a Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Permitido';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth está desactivado';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Bloqueado en la configuración del sistema';

  @override
  String get deviceAccessBluetoothNotAllowed => 'No permitido';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'No disponible en este dispositivo';

  @override
  String get deviceAccessChecking => 'Comprobando acceso…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Los servicios de ubicación están desactivados';

  @override
  String get deviceAccessLocationAlways => 'Permitido todo el tiempo';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Permitido mientras se usa la aplicación';

  @override
  String get deviceAccessLocationApproximate =>
      'Permitido, solo ubicación aproximada';

  @override
  String get deviceAccessLocationBlocked =>
      'Bloqueado en la configuración del sistema';

  @override
  String get deviceAccessLocationNotAllowed => 'No permitido';

  @override
  String get deviceAccessHealthUnavailable =>
      'No disponible en este dispositivo';

  @override
  String get deviceAccessHealthRequired => 'Se requiere Health Connect';

  @override
  String get deviceAccessHealthSetUp => 'Acceso a datos de salud configurado';

  @override
  String get deviceAccessHealthNeedsAttention => 'El acceso necesita atención';

  @override
  String get deviceAccessHealthNotAllowed => 'No permitido';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystemDefault => 'Predeterminado del sistema';

  @override
  String get serverSettings => 'Servidor';

  @override
  String get signInConnectServer => 'Iniciar sesión';

  @override
  String get signInConnectServerSubtitle =>
      'Graba sin conexión ahora y sincroniza tus actividades más tarde';

  @override
  String get serverSettingsTitle => 'Configuración del servidor';

  @override
  String connectedToServer(String server) {
    return 'Conectado a $server';
  }

  @override
  String get loggedIn => 'Sesión iniciada';

  @override
  String get serverNotSecure => 'No seguro (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Tu servidor de Endurain debe actualizarse a la versión $minimumVersion o posterior. Hasta entonces, las actividades se quedan en este teléfono y se subirán después de la actualización.';
  }

  @override
  String get serverSignInHintBanner =>
      'Las actividades se guardan en este teléfono. Inicia sesión en tu servidor de Endurain para subirlas.';

  @override
  String get serverSignInHintDismiss => 'Ocultar';

  @override
  String get notConfigured => 'No configurado';

  @override
  String get notLoggedIn => 'Sin iniciar sesión';

  @override
  String get serverUrl => 'URL del servidor';

  @override
  String get serverProtocol => 'Protocolo';

  @override
  String get serverUrlHint => 'ejemplo.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Iniciando sesión en $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Conexión insegura';

  @override
  String get warnHttpServerUrlMessage =>
      'Esta URL del servidor usa HTTP sin cifrar. Tus credenciales y datos se transmitirán sin cifrado. Continúa solo si entiendes y aceptas el riesgo.';

  @override
  String get warnHttpServerUrlConfirm => 'Continuar de todos modos';

  @override
  String get tileServerUrl => 'URL del servidor de teselas del mapa';

  @override
  String get mapTilesSettingsTitle => 'Teselas del mapa';

  @override
  String get mapTilesSettingsSubtitle =>
      'Servidor de teselas para dibujar los mapas';

  @override
  String get mapTilesSettingsNote =>
      'Se aplica mientras estés conectado a este servidor. Al volver a iniciar sesión, se sustituye por la configuración de teselas de tu servidor, si tiene una.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'No se pudo cargar la configuración de teselas del mapa.';

  @override
  String get tryAgain => 'Reintentar';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Servidor de teselas diferente';

  @override
  String get tileServerHostWarningMessage =>
      'El host del servidor de teselas es diferente del host de tu servidor Endurain. Las teselas se cargarán desde un servidor de terceros. ¿Quieres continuar?';

  @override
  String get savedSuccessfully => 'Configuración guardada correctamente';

  @override
  String get diagnostics => 'Diagnósticos';

  @override
  String get diagnosticsSubtitle => 'Contexto local de fallos';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get privacyPolicySubtitle => 'Cómo trata Endurain tus datos';

  @override
  String get openLinkFailed => 'No se pudo abrir el enlace';

  @override
  String get diagnosticsTitle => 'Diagnósticos';

  @override
  String get diagnosticsCollection => 'Recopilación';

  @override
  String get diagnosticsEnable => 'Recopilar diagnósticos';

  @override
  String get diagnosticsEnableSubtitle =>
      'Guarda los eventos y errores recientes de la aplicación en este dispositivo';

  @override
  String get diagnosticsDisabled =>
      'La recopilación de diagnósticos está desactivada. Actívala para empezar a capturar eventos y errores de la aplicación en este dispositivo.';

  @override
  String get diagnosticsEmpty => 'Aún no se ha capturado ningún diagnóstico.';

  @override
  String get diagnosticsCopy => 'Copiar';

  @override
  String get diagnosticsCopied => 'Diagnósticos copiados';

  @override
  String get diagnosticsClear => 'Borrar';

  @override
  String get diagnosticsCleared => 'Diagnósticos borrados';

  @override
  String get diagnosticsSummary => 'Resumen';

  @override
  String get diagnosticsLastUpdated => 'Última actualización';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Eventos: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Errores: $count';
  }

  @override
  String get diagnosticsEvents => 'Eventos';

  @override
  String get diagnosticsNoEvents => 'No se capturaron eventos';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Evento: $event';
  }

  @override
  String get diagnosticsErrors => 'Errores';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Error: $type';
  }

  @override
  String get diagnosticsActions => 'Acciones';

  @override
  String get diagnosticsRawReport => 'Informe sin procesar';

  @override
  String get healthSyncSettingsTitle => 'Sincronización de salud';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importa entrenamientos desde tu plataforma de salud';

  @override
  String get healthSyncScreenTitle => 'Sincronización de salud';

  @override
  String get healthAccessScreenTitle => 'Acceso a datos de salud';

  @override
  String get healthAccessSettingsSubtitle =>
      'Guarda grabaciones e importa entrenamientos';

  @override
  String get healthAccessSaveSection => 'Guardar';

  @override
  String get healthAccessImportSection => 'Importar';

  @override
  String get healthAccessImportSignedOut =>
      'Inicia sesión en un servidor de Endurain para importar entrenamientos.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS no indica a las aplicaciones si pueden leer los datos de Salud. Si faltan entrenamientos al importar, comprueba el acceso de lectura de Endurain en la aplicación Salud.';

  @override
  String get healthAccessHowToChange => 'Cómo cambiar el acceso';

  @override
  String get healthAccessHowToChangeIos =>
      'Abre la aplicación Salud, toca tu foto de perfil, luego Aplicaciones y servicios, y selecciona Endurain. Activa lo que Endurain puede compartir para guardar tus grabaciones y lo que puede leer para importar tus entrenamientos.';

  @override
  String get healthAccessAllow => 'Permitir acceso';

  @override
  String get healthAccessWorkouts => 'Entrenamientos';

  @override
  String get healthAccessWorkoutRoutes => 'Rutas de entrenamiento';

  @override
  String get healthAccessHeartRate => 'Frecuencia cardíaca';

  @override
  String get healthAccessDistance => 'Distancia';

  @override
  String get healthAccessEnergy => 'Energía quemada';

  @override
  String get healthAccessAllowed => 'Permitido';

  @override
  String get healthAccessNeedsAttention => 'Requiere atención';

  @override
  String get healthAccessManagedBySystem =>
      'Gestionado en la configuración del sistema';

  @override
  String get healthAccessBlockedTitle => 'Permitir el acceso en Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect deja de preguntar después de que se deniegue el acceso dos veces. Abre Health Connect para permitir que Endurain guarde y lea entrenamientos, rutas, distancia y frecuencia cardíaca.';

  @override
  String get healthAccessOpenHealthConnect => 'Abrir Health Connect';

  @override
  String get healthSyncAuthorize => 'Empezar a importar';

  @override
  String get healthSyncInstallProvider => 'Instalar Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Se requiere Health Connect para sincronizar los entrenamientos. Instálalo para continuar.';

  @override
  String get healthSyncUnsupported =>
      'La sincronización de salud no está disponible en este dispositivo.';

  @override
  String get healthSyncSelectAll => 'Seleccionar todo';

  @override
  String get healthSyncClearSelection => 'Borrar';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importar seleccionados ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se importaron $count entrenamientos.',
      one: 'Se importó $count entrenamiento.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Sin ruta GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Se necesita acceso a la ruta';

  @override
  String get healthSyncEmptyState =>
      'No se encontraron entrenamientos en el periodo seleccionado.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Si falta un entrenamiento, comprueba en la aplicación Salud que Endurain tenga permiso para leer los entrenamientos. iOS no avisa a Endurain cuando este acceso está desactivado.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Algunos entrenamientos no se pueden importar hasta que se conceda acceso a las rutas de ejercicio. Abre Health Connect → Permisos y permite las rutas de ejercicio para Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Los entrenamientos al aire libre sin ruta GPS se suben sin mapa. Si la aplicación Salud muestra una ruta para alguno, abre tu perfil en la aplicación Salud, luego Aplicaciones y servicios, selecciona Endurain y activa Rutas de entrenamiento.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Es posible que falten algunos entrenamientos más antiguos. Si no permites «Acceso a datos anteriores», Health Connect solo comparte los entrenamientos a partir de 30 días antes de que dieras acceso a Endurain por primera vez.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Los entrenamientos más antiguos no se muestran porque Endurain solo puede leer tu historial reciente de Salud. Para importarlos, abre la aplicación Salud, toca tu foto de perfil, luego Aplicaciones y servicios, selecciona Endurain y permítele leer todo tu historial.';

  @override
  String get healthSyncReviewAccess => 'Revisar acceso';

  @override
  String get healthSyncAutoSyncTitle => 'Importar automáticamente';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Entrenamientos nuevos, al abrir la aplicación y, si se permite, en segundo plano.';

  @override
  String get healthSyncStopImporting => 'Dejar de importar';

  @override
  String get healthSyncStopImportingTitle =>
      '¿Dejar de importar entrenamientos?';

  @override
  String get healthSyncStopImportingMessage =>
      'La importación automática se desactiva y este teléfono olvida qué entrenamientos importó para este servidor. Las actividades importadas se quedan en tu historial y Endurain mantiene su acceso a los datos de salud.';

  @override
  String get healthSyncBadgeNonImportable => 'No importable';

  @override
  String get healthSaveToggleLabel => 'Guardar grabaciones';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Cada entrenamiento que grabes en este iPhone se añade a Apple Health, con su ruta, distancia y frecuencia cardiaca. El Apple Watch guarda sus propios entrenamientos.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Cada entrenamiento que grabes en este teléfono o en tu reloj Wear OS se añade a Health Connect, con su ruta, distancia y frecuencia cardiaca.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain no tiene permiso para guardar entrenamientos.';

  @override
  String get healthSyncViewAvailable => 'Disponibles';

  @override
  String get healthSyncViewImported => 'Importados';

  @override
  String get healthSyncDateRange => 'Periodo de entrenamientos';

  @override
  String get healthSyncRange30Days => 'Últimos 30 días';

  @override
  String get healthSyncRange3Months => 'Últimos 3 meses';

  @override
  String get healthSyncRange6Months => 'Últimos 6 meses';

  @override
  String get healthSyncRangeYear => 'Último año';

  @override
  String get healthSyncRangeAll => 'Todo el historial';

  @override
  String get healthSyncRangeCustom => 'Periodo personalizado';

  @override
  String get healthSyncImportedEmpty =>
      'No hay entrenamientos importados para esta conexión.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importado: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Restaurar';

  @override
  String get healthTab => 'Salud';

  @override
  String get healthGroupRecovery => 'Recuperación';

  @override
  String get healthGroupBody => 'Cuerpo';

  @override
  String get healthGroupHabits => 'Hábitos diarios';

  @override
  String get healthMetricSleep => 'Sueño';

  @override
  String get healthMetricRestingHeartRate => 'Frecuencia cardíaca en reposo';

  @override
  String get healthMetricOvernightHrv => 'HRV nocturna';

  @override
  String get healthMetricSkinTemperature => 'Temperatura de la piel';

  @override
  String get healthMetricWeight => 'Peso';

  @override
  String get healthMetricSteps => 'Pasos';

  @override
  String get healthMetricWater => 'Agua';

  @override
  String get healthMetricFasting => 'Ayuno';

  @override
  String get healthMetricBowelMovements => 'Deposiciones';

  @override
  String get healthFromBaseline => 'Respecto a tu valor habitual';

  @override
  String get healthNoDataToday => 'Sin datos hoy';

  @override
  String get healthNoDataYet => 'Aún no hay datos';

  @override
  String healthTarget(String value) {
    return 'Objetivo: $value';
  }

  @override
  String get healthNoTarget => 'Sin objetivo';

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
  String get healthToday => 'Hoy';

  @override
  String get healthYesterday => 'Ayer';

  @override
  String healthCountToday(String count) {
    return 'Hoy: $count';
  }

  @override
  String get healthLastFast => 'Último ayuno';

  @override
  String get healthNotFasting => 'Sin ayuno';

  @override
  String get healthRangeWeek => '7 días';

  @override
  String get healthRangeMonth => '30 días';

  @override
  String get healthRangeQuarter => '90 días';

  @override
  String get healthRangeYear => 'Año';

  @override
  String get healthRangeAll => 'Todo';

  @override
  String healthAveragePerDay(String period) {
    return 'Media diaria, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Media, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Último valor, $day';
  }

  @override
  String get healthBestDay => 'Mejor día';

  @override
  String get healthBestWeek => 'Mejor semana';

  @override
  String get healthBestMonth => 'Mejor mes';

  @override
  String get healthLongestNight => 'Noche más larga';

  @override
  String get healthLowest => 'Mínimo';

  @override
  String get healthHighest => 'Máximo';

  @override
  String get healthDaysOnTarget => 'Días con objetivo cumplido';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count de $total';
  }

  @override
  String get healthWeightChange => 'Variación';

  @override
  String get healthBodyFat => 'Grasa corporal';

  @override
  String get healthDays => 'Días';

  @override
  String get healthNights => 'Noches';

  @override
  String get healthEntries => 'Entradas';

  @override
  String get healthFasts => 'Ayunos';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fuentes más',
      many: '$count fuentes más',
      one: '$count fuente más',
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
  String get healthSourceUnnamed => 'Fuente sin nombre';

  @override
  String get healthWeeklyAverages =>
      'Cada punto es el día medio de una semana.';

  @override
  String get healthMonthlyAverages => 'Cada punto es el día medio de un mes.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Tu servidor muestra los datos de salud de los últimos $count días.',
      many:
          'Tu servidor muestra los datos de salud de los últimos $count días.',
      one: 'Tu servidor muestra los datos de salud del último $count día.',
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
    return '$metric, tendencia reciente';
  }

  @override
  String get healthNoRecords => 'No hay registros en este periodo';

  @override
  String get healthGuestTitle => 'Tus datos de salud, en un solo lugar';

  @override
  String get healthGuestMessage =>
      'Inicia sesión en un servidor de Endurain para ver tu sueño, peso, pasos y mucho más.';

  @override
  String get healthServerTooOldTitle => 'Actualiza tu servidor';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Tus datos de salud aparecerán aquí cuando se actualice tu servidor. Ahora usa Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Aún no hay datos de salud';

  @override
  String get healthLoadFailedTitle =>
      'No se pudieron cargar tus datos de salud';

  @override
  String get healthRefreshFailed =>
      'No se pudo actualizar. Estos valores son anteriores.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Tiempo dormido, $start–$end';
  }

  @override
  String get healthAsleep => 'Tiempo dormido';

  @override
  String healthSleepScore(String score) {
    return 'Puntuación: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Puntuación: $score, calculada por Endurain';
  }

  @override
  String get healthStageAwake => 'Despierto';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Ligero';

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
    return 'Fases del sueño, desde $start hasta $end';
  }

  @override
  String get healthDuringTheNight => 'Durante la noche';

  @override
  String get healthHeartRate => 'Frecuencia cardíaca';

  @override
  String get healthBloodOxygen => 'Oxígeno en sangre';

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
  String get healthHrvLow => 'Bajo';

  @override
  String get healthHrvPoor => 'Deficiente';

  @override
  String get healthFastInProgress => 'Ayuno en curso';

  @override
  String healthFastStarted(String time) {
    return 'Inicio: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Alcanzas tu objetivo: $time';
  }

  @override
  String get healthFastTargetReached => 'Objetivo alcanzado';

  @override
  String get healthFastTotal => 'Ayunos';

  @override
  String get healthFastStreak => 'Racha actual';

  @override
  String get healthFastLongestStreak => 'Racha más larga';

  @override
  String get healthFastAverage => 'Duración media';

  @override
  String get healthFastTime => 'Tiempo total';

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
  String get healthFastOneMealADay => 'Una comida al día';

  @override
  String get healthFastCustom => 'Personalizado';

  @override
  String get healthFastStatusInProgress => 'En curso';

  @override
  String get healthFastStatusCompleted => 'Completado';

  @override
  String get healthFastStatusBroken => 'Roto';

  @override
  String get healthFastStatusCancelled => 'Cancelado';

  @override
  String get healthFastsEmpty => 'Todavía no hay ayunos';

  @override
  String healthBristolType(String type) {
    return 'Tipo $type de Bristol';
  }

  @override
  String get healthStoolBrown => 'Marrón';

  @override
  String get healthStoolDarkBrown => 'Marrón oscuro';

  @override
  String get healthStoolLightBrown => 'Marrón claro';

  @override
  String get healthStoolYellow => 'Amarillo';

  @override
  String get healthStoolGreen => 'Verde';

  @override
  String get healthStoolBlack => 'Negro';

  @override
  String get healthStoolRed => 'Rojo';

  @override
  String get healthStoolWhite => 'Blanco';

  @override
  String healthWaterOwnNow(String value) {
    return '$value hasta ahora';
  }

  @override
  String get healthAddComposition => 'Añadir composición corporal';

  @override
  String get healthAddStages => 'Añadir fases del sueño';

  @override
  String get healthEnterTotal => 'Introducir un total';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Esto está en el futuro.';

  @override
  String get healthWaterTotal => 'Total del día';

  @override
  String get healthFastLength => 'Duración';

  @override
  String get healthOrderUnsavedTitle => '¿Descartar el nuevo orden?';

  @override
  String get healthOrderUnsavedMessage => 'Todavía no lo has guardado.';

  @override
  String get healthLogTitle => '¿Qué quieres registrar?';

  @override
  String get healthLogEntry => 'Añadir entrada';

  @override
  String healthLogMetric(String metric) {
    return 'Registrar: $metric';
  }

  @override
  String get healthEditEntry => 'Editar entrada';

  @override
  String get healthDeleteEntry => 'Eliminar entrada';

  @override
  String get healthDeleteTitle => '¿Eliminar esta entrada?';

  @override
  String get healthDeleteMessage =>
      'Se eliminará de tu servidor. Esta acción no se puede deshacer.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Se elimina de tu servidor, no de $source. Esta acción no se puede deshacer.';
  }

  @override
  String get healthDelete => 'Eliminar';

  @override
  String get healthDay => 'Día';

  @override
  String get healthWokeUpOn => 'Día en que despertaste';

  @override
  String get healthEmptyMessage =>
      'Añade tu primera entrada o importa lo que ya tiene tu teléfono.';

  @override
  String healthSaveValue(String value) {
    return 'Guardar $value';
  }

  @override
  String get healthFieldRequired => 'Introduce un valor.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Introduce un valor de $lowest a $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Se guarda como una entrada propia. Endurain la usará en lugar de $source, salvo que pongas $source en primer lugar en el orden de tus fuentes.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value hasta ahora, de $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Agua corporal';

  @override
  String get healthMuscleMass => 'Masa muscular';

  @override
  String get healthBoneMass => 'Masa ósea';

  @override
  String get healthFellAsleep => 'Te dormiste';

  @override
  String get healthWokeUp => 'Te despertaste';

  @override
  String get healthTimeAsleep => 'Tiempo dormido';

  @override
  String get healthHours => 'Horas';

  @override
  String get healthMinutes => 'Minutos';

  @override
  String get healthSleepTooLong => 'Es más largo que la noche.';

  @override
  String get healthStagesTooLong =>
      'El sueño profundo, ligero y REM suman más que el tiempo dormido.';

  @override
  String get healthNotSet => 'Sin definir';

  @override
  String get healthDateTime => 'Fecha y hora';

  @override
  String get healthStoolType => 'Tipo de heces (escala de Bristol)';

  @override
  String get healthBristol1 => '1. Trozos duros separados';

  @override
  String get healthBristol2 => '2. Forma de salchicha con bultos';

  @override
  String get healthBristol3 => '3. Forma de salchicha con grietas';

  @override
  String get healthBristol4 => '4. Forma de salchicha, lisa y blanda';

  @override
  String get healthBristol5 => '5. Trozos blandos con bordes definidos';

  @override
  String get healthBristol6 => '6. Pastosas, con bordes irregulares';

  @override
  String get healthBristol7 => '7. Líquidas';

  @override
  String get healthStoolColor => 'Color';

  @override
  String get healthNotes => 'Notas';

  @override
  String get healthStartFast => 'Iniciar un ayuno';

  @override
  String get healthEditFast => 'Editar ayuno';

  @override
  String get healthFastType => 'Tipo de ayuno';

  @override
  String get healthFastStart => 'Inicio';

  @override
  String get healthFastEnd => 'Fin';

  @override
  String get healthFastResult => 'Resultado';

  @override
  String get healthFastEndBeforeStart => 'El fin debe ser posterior al inicio.';

  @override
  String get healthCompleteFast => 'Completar ayuno';

  @override
  String get healthBreakFast => 'Terminar antes';

  @override
  String get healthBreakFastTitle => '¿Terminar este ayuno antes de tiempo?';

  @override
  String get healthBreakFastMessage => 'Termina ahora y se guarda como roto.';

  @override
  String get healthCancelFast => 'Cancelar ayuno';

  @override
  String get healthCancelFastTitle => '¿Cancelar este ayuno?';

  @override
  String get healthCancelFastMessage =>
      'Termina ahora y se guarda como cancelado.';

  @override
  String get healthKeepFasting => 'Seguir ayunando';

  @override
  String get healthSetTarget => 'Establecer objetivo';

  @override
  String healthTargetTitle(String metric) {
    return 'Objetivo: $metric';
  }

  @override
  String get healthTargetPerDay => 'Por día';

  @override
  String get healthTargetHint => 'Déjalo vacío para no tener objetivo.';

  @override
  String get healthUsed => 'En uso';

  @override
  String get healthDaySourcesNote =>
      'Endurain usa la primera fuente de tu orden que tenga un valor.';

  @override
  String get healthChangeOrder => 'Cambiar el orden de las fuentes';

  @override
  String get healthSources => 'Fuentes';

  @override
  String get healthSourcesSubtitle =>
      'De dónde vienen tus datos y qué se usa primero';

  @override
  String get healthSourcesOrderNote =>
      'Cuando un día tiene varios valores, se usa la primera fuente de esta lista que tenga uno. Esto también se aplica a días pasados.';

  @override
  String get healthSaveOrder => 'Guardar orden';

  @override
  String get healthOrderSaved => 'Orden guardado.';

  @override
  String get healthYourSources => 'Tus fuentes';

  @override
  String healthSourceSince(String date) {
    return 'Desde $date';
  }

  @override
  String get healthRenameSource => 'Cambiar el nombre de la fuente';

  @override
  String get healthSourceName => 'Nombre';

  @override
  String get healthSourceNameHint =>
      'Déjalo vacío para usar el nombre de la propia aplicación.';

  @override
  String get sensorsTitle => 'Sensores';

  @override
  String get sensorsSettingsSubtitle =>
      'Monitores de frecuencia cardíaca y otros sensores externos';

  @override
  String get sensorsHeartRateSection => 'Frecuencia cardíaca';

  @override
  String get sensorsHeartRateHelp =>
      'Vincula un monitor de frecuencia cardíaca Bluetooth para ver tu frecuencia cardíaca en directo.';

  @override
  String get sensorsBluetoothOff =>
      'El Bluetooth está desactivado. Actívalo para conectar un sensor.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Permite el acceso al Bluetooth para conectar un sensor.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Este dispositivo no admite Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Buscar sensores';

  @override
  String get sensorsScanning => 'Buscando…';

  @override
  String get sensorsStopScan => 'Detener';

  @override
  String get sensorsNoDevices =>
      'Aún no se han encontrado sensores de frecuencia cardíaca.';

  @override
  String get sensorsAvailableSection => 'Sensores disponibles';

  @override
  String get sensorsSavedSection => 'Sensor guardado';

  @override
  String get sensorsConnect => 'Conectar';

  @override
  String get sensorsConnecting => 'Conectando…';

  @override
  String get sensorsConnected => 'Conectado';

  @override
  String get sensorsDisconnect => 'Desconectar';

  @override
  String get sensorsForget => 'Olvidar';

  @override
  String get sensorsConnectionFailed =>
      'No se pudo conectar. Inténtalo de nuevo.';

  @override
  String get sensorsPermissionRequired =>
      'Se necesita permiso de Bluetooth para buscar sensores.';

  @override
  String get sensorsUnknownDevice => 'Sensor desconocido';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Potencia';

  @override
  String get sensorsPowerHelp =>
      'Vincula un medidor de potencia Bluetooth para ver tu potencia en directo.';

  @override
  String get sensorsNoPowerDevices =>
      'Aún no se han encontrado medidores de potencia.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Cadencia';

  @override
  String get sensorsCadenceHelp =>
      'Vincula un sensor de cadencia Bluetooth para ver tu cadencia en directo.';

  @override
  String get sensorsNoCadenceDevices =>
      'Aún no se han encontrado sensores de cadencia.';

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
      'Envía informes de fallos y errores a un servidor de diagnóstico. Esto es independiente de los diagnósticos locales: puedes activar ambos, uno o ninguno.';

  @override
  String get diagnosticsRemoteActive => 'Se están enviando informes de fallos';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Los informes de fallos remotos no están disponibles en esta versión.';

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
      'Unidades de distancia, velocidad, altitud y peso';

  @override
  String get unitsSystemDefault => 'Seguir la región del dispositivo';

  @override
  String get unitsMetric => 'Métrico (km, kg)';

  @override
  String get unitsImperial => 'Imperial (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'El servidor intentó redirigir a una conexión insegura. La solicitud se bloqueó para proteger tus credenciales.';

  @override
  String get errorTooManyRedirects =>
      'El servidor redirigió demasiadas veces. Comprueba la dirección del servidor.';

  @override
  String get audioAnnouncementsTitle => 'Anuncios de voz';

  @override
  String get audioAnnouncementsSubtitle =>
      'Actualizaciones de voz sobre distancia, tiempo, ritmo o velocidad';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Anunciar el progreso de la actividad';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Dice en voz alta tu distancia, tiempo, ritmo o velocidad durante una grabación';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Bajar el volumen de otro audio mientras habla';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Reduce temporalmente el volumen de otro audio durante cada anuncio';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Avisar durante estas actividades';

  @override
  String get audioAnnouncementsByDistance => 'Distancia';

  @override
  String get audioAnnouncementsByTime => 'Tiempo';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Cada $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Cada $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Disminuir intervalo';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Aumentar intervalo';

  @override
  String get audioAnnouncementsPreview => 'Escuchar ejemplo';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'La muestra de anuncio no está disponible en este dispositivo';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Los cambios se aplican a tu próxima grabación.';

  @override
  String get recordingViewStats => 'Estadísticas';

  @override
  String get activitySplitCurrent => 'Parcial actual';

  @override
  String get activitySplitLast => 'Último parcial';

  @override
  String get activityLap => 'Vuelta';

  @override
  String activityLapNumber(int number) {
    return 'Vuelta $number';
  }

  @override
  String get activityLapLast => 'Última vuelta';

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
  String get activityLapsHeading => 'Vueltas';

  @override
  String get recordingScreenSettingsTitle => 'Pantalla de grabación';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Lo que muestra una grabación al empezar';

  @override
  String get recordingScreenSettingsDescription =>
      'Elige la vista con la que empieza una grabación nueva. Puedes cambiar entre las estadísticas y el mapa en cualquier momento; cambiar no modifica este ajuste.';

  @override
  String get splitSettingsTitle => 'Parciales';

  @override
  String get splitSettingsSubtitle =>
      'Duración del parcial para cada actividad';

  @override
  String get splitSettingsDescription =>
      'Los parciales se muestran mientras grabas y los avisos se dicen al final de cada uno.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Actividades favoritas';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Las actividades que se muestran primero';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Estas cuatro actividades se muestran primero al elegir una actividad, en la aplicación y en tu reloj. Las demás están en Más actividades.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favorita $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Los avisos se dicen al final de cada parcial. Define su duración en Parciales.';

  @override
  String get recordingViewMap => 'Mapa';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distancia $distance. Tiempo $duration. Vuelta: $lapMetric. Total: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Sin ritmo';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value por kilómetro';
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
    return 'Vuelta $lap. Tiempo $duration. Distancia $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Vuelve a iniciar sesión para importar tus datos de salud.';

  @override
  String get errorHealthDataImportFailed =>
      'No se pudieron importar tus datos de salud. Inténtalo de nuevo.';

  @override
  String get errorHealthDataRefused => 'El servidor no ha aceptado este valor.';

  @override
  String get errorHealthDataSourceLimit =>
      'Tu cuenta ya tiene datos de salud del número máximo de aplicaciones que admite el servidor. No se pueden importar datos de una aplicación nueva.';

  @override
  String get healthDataTitle => 'Datos de salud diarios';

  @override
  String get healthDataSettingsSubtitle => 'Importa pasos, sueño, peso y agua';

  @override
  String healthDataSetupIntro(String store) {
    return 'Elige qué puede leer Endurain de $store y enviar a tu servidor. No se envía nada hasta que inicies una importación o actives la importación automática.';
  }

  @override
  String get healthDataTotalPerDay => 'Total por día';

  @override
  String get healthDataSleepAndRecovery => 'Sueño y recuperación';

  @override
  String get healthDataSleepDescription =>
      'Fases, frecuencia cardíaca, frecuencia cardíaca en reposo, HRV, oxígeno en sangre, respiración y temperatura de la piel durante la noche';

  @override
  String get healthDataWeightDescription =>
      'Con la grasa corporal, cuando se ha medido';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Con la grasa y el agua corporales, cuando se han medido';

  @override
  String get healthDataHowFarBack => 'Cuánto tiempo atrás';

  @override
  String get healthDataRange90Days => 'Últimos 90 días';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Se envían a $server. Aquí Endurain nunca modifica tus datos de $store.';
  }

  @override
  String get healthDataContinue => 'Continuar';

  @override
  String get healthDataAutoSubtitle =>
      'Al abrir la aplicación y, si se permite, en segundo plano';

  @override
  String get healthDataWhatToImport => 'Qué importar';

  @override
  String get healthDataNothingSelected => 'Nada seleccionado';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Días con pasos',
      many: 'Días con pasos',
      one: 'Día con pasos',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noches de sueño',
      many: 'Noches de sueño',
      one: 'Noche de sueño',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Registros de peso',
      many: 'Registros de peso',
      one: 'Registro de peso',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Días con agua',
      many: 'Días con agua',
      one: 'Día con agua',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Aún sin importar';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted pasos',
      many: '$formatted pasos',
      one: '$formatted paso',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration de sueño';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume de agua';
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
      many: 'Importar $count días',
      one: 'Importar $count día',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importando: $done de $total días';
  }

  @override
  String get healthDataStop => 'Detener';

  @override
  String get healthDataStopping => 'Deteniendo…';

  @override
  String get healthDataUpToDate => 'Al día';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Última importación: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'La última importación no terminó';

  @override
  String get healthDataNoneFound =>
      'No se encontraron datos de salud en estos días.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Puede que el acceso de Endurain esté desactivado. iOS no avisa a las aplicaciones cuando lo está.';

  @override
  String get healthDataHowToChangeIos =>
      'Abre la aplicación Salud, toca tu foto de perfil, luego Aplicaciones y servicios, y selecciona Endurain. Activa los datos que quieras importar.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Sin permiso en Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect solo comparte días más antiguos si permites «Acceso a datos anteriores».';

  @override
  String get healthDataHistoryLimitIos =>
      'Los días más antiguos no se muestran porque Endurain solo puede leer tu historial reciente de Salud. Para importarlos, abre la aplicación Salud, toca tu foto de perfil, luego Aplicaciones y servicios, selecciona Endurain y permítele leer todo tu historial.';

  @override
  String healthDataServerLimit(String date) {
    return 'Tu servidor admite datos de salud a partir del $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Días desde el $date. La importación abarca todo el periodo.';
  }

  @override
  String get healthDataImportedEmpty => 'Aún no se ha importado nada.';

  @override
  String get healthDataInstallDescription =>
      'Para importar datos de salud se necesita Health Connect. Instálalo o actualízalo para continuar.';

  @override
  String get healthDataSignInTitle => 'Vuelve a iniciar sesión para importar';

  @override
  String get healthDataSignInMessage =>
      'Tu servidor necesita saber qué aplicación envía estos datos. Iniciaste sesión antes de que Endurain se lo indicara.';

  @override
  String get healthDataSignInKeepsData =>
      'Tus grabaciones y tu configuración se quedan en este teléfono.';

  @override
  String get healthDataSignInButton => 'Volver a iniciar sesión';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from a $to';
  }

  @override
  String get healthDataSkinTemperatureChange =>
      'Variación de la temperatura de la piel';
}
