// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get error => 'Erro';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get back => 'Voltar';

  @override
  String get requiredField => 'Este campo é obrigatório';

  @override
  String get invalidUrl => 'Por favor, insira um URL válido';

  @override
  String get errorActivityUploadFailed => 'Não foi possível enviar a atividade';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Não foi possível enviar a atividade: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'O formato do ficheiro não é suportado';

  @override
  String get errorActivityIngestionInvalidFile =>
      'O ficheiro está corrompido ou não foi possível lê-lo';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Não foram encontradas atividades no ficheiro';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Ocorreu um erro ao importar a atividade. Tente novamente.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'O fornecedor de atividades não está disponível neste momento. Tente novamente mais tarde.';

  @override
  String get errorActivityUploadNotConfigured =>
      'O envio de atividades ainda não está configurado';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Não foi possível apagar o ficheiro temporário da atividade';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Não foi possível preparar o ficheiro de envio da atividade';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Não foi possível encontrar esta atividade local';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Não foi possível apagar a atividade local';

  @override
  String get errorLocalDataDeleteFailed =>
      'Saiu, mas não foi possível apagar alguns dados locais';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Termine ou descarte a gravação atual antes de apagar os dados locais';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Estes dados foram guardados por uma versão mais recente do Endurain. Atualize a aplicação para os abrir.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Esta conta já está a ser eliminada';

  @override
  String get errorAccountDeletionFailed =>
      'Não foi possível eliminar a conta. Tente novamente';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'É o único administrador deste servidor. Torne outro utilizador administrador antes de eliminar a sua conta';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Não foi possível carregar os dados da sua conta. Tente novamente';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'A palavra-passe ou o código está incorreto';

  @override
  String get errorActivityLocalGpxMissing =>
      'O ficheiro de atividade local não está disponível';

  @override
  String get errorActivityLocalLoadFailed =>
      'Não foi possível carregar atividades locais';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Não foi possível guardar esta atividade';

  @override
  String get errorActivityLocalSaveFailed =>
      'Não foi possível guardar a atividade localmente';

  @override
  String get errorFetchProvidersFailed =>
      'Não foi possível carregar os fornecedores de início de sessão';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Não foi possível carregar os fornecedores de início de sessão: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Não foi possível carregar as definições do servidor';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Não foi possível carregar as definições do servidor: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Não foi possível converter o treino num ficheiro de atividade';

  @override
  String get errorHealthImportFailed => 'Não foi possível importar o treino';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Não foi possível importar o treino: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'O acesso aos dados de saúde foi negado';

  @override
  String get errorHealthUnavailable =>
      'Os dados de saúde não estão disponíveis neste dispositivo';

  @override
  String get errorHealthReadFailed => 'Não foi possível ler os dados de saúde';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Não foi possível carregar os seus dados de saúde. Tente novamente.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Não foi possível guardar a alteração. Tente novamente.';

  @override
  String get errorHealthEntryChanged =>
      'Isto foi alterado noutro local entretanto. Verifique e guarde novamente.';

  @override
  String get errorHealthEntryExists =>
      'Já tem um registo seu para este dia. Guarde novamente para o alterar.';

  @override
  String get errorHealthEntryInvalid =>
      'O servidor não aceitou estes valores. Verifique-os e tente novamente.';

  @override
  String get errorHealthFastOverlaps =>
      'Este jejum sobrepõe-se a outro, ou há outro jejum ainda a decorrer.';

  @override
  String get errorHealthSaveFailed =>
      'Não foi possível guardar o treino na saúde';

  @override
  String get errorLoginError => 'Não foi possível iniciar sessão';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Não foi possível iniciar sessão: $details';
  }

  @override
  String get errorLoginFailed => 'Falha ao iniciar sessão';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Falha ao iniciar sessão: $details';
  }

  @override
  String get errorMfaVerificationError =>
      'Não foi possível verificar o código MFA';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Não foi possível verificar o código MFA: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Falha na verificação MFA';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Falha na verificação MFA: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'O servidor não devolveu um ID de sessão';

  @override
  String get errorMfaSessionMissing =>
      'A sua sessão de início de sessão perdeu-se. Inicie sessão novamente.';

  @override
  String get errorSsoCallbackFailed =>
      'Não foi possível concluir o início de sessão único. Tente novamente.';

  @override
  String get errorNotAuthenticated => 'Não tem sessão iniciada';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'O verificador de login não foi encontrado. Inicie sessão novamente.';

  @override
  String get errorServerUrlNotConfigured =>
      'O URL do servidor não está configurado';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Este servidor requer uma ligação segura (HTTPS)';

  @override
  String get errorSessionExpired =>
      'A sua sessão expirou. Inicie sessão novamente.';

  @override
  String get errorSsoTokenExchangeError =>
      'Não foi possível concluir o login SSO';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Não foi possível concluir o login SSO: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Falha na troca de token';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Falha na troca de token: $details';
  }

  @override
  String get errorRequestTimeout =>
      'O pedido expirou. Verifique a sua ligação e tente novamente.';

  @override
  String get errorNetworkUnavailable =>
      'Não foi possível contactar o servidor. Verifique a sua ligação e o endereço do servidor';

  @override
  String get errorSecureConnectionFailed =>
      'Não foi possível estabelecer uma ligação segura ao servidor. Verifique se o certificado é válido e considerado fidedigno por este dispositivo, e se a data e a hora do dispositivo estão corretas.';

  @override
  String get errorServerUpgradeInProgress =>
      'O servidor está a ser atualizado. Tente novamente mais tarde.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Este servidor usa uma versão antiga do Endurain. A aplicação precisa do Endurain $minimumVersion ou mais recente.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Não foi possível eliminar do armazenamento seguro. O armazenamento do seu dispositivo pode estar indisponível.';

  @override
  String get errorSecureStorageReadFailed =>
      'Não foi possível ler o armazenamento seguro. O armazenamento do seu dispositivo pode estar indisponível.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Não foi possível escrever no armazenamento seguro. O armazenamento do seu dispositivo pode estar indisponível.';

  @override
  String get errorSettingSaveFailed =>
      'Não foi possível guardar esta definição';

  @override
  String get errorUnexpectedResponseFormat =>
      'O servidor devolveu uma resposta inesperada';

  @override
  String get errorUnsupportedHttpMethod => 'Método HTTP não suportado';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Método HTTP não suportado: $details';
  }

  @override
  String get errorSignUpFailed => 'Não foi possível criar a conta';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Não foi possível criar a conta: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Não foi possível reenviar o email de verificação. Tente novamente mais tarde.';

  @override
  String get errorSignUpUsernameTaken =>
      'Esse nome de utilizador já está a ser usado';

  @override
  String get errorSignUpDisabled => 'Este servidor não aceita novas contas';

  @override
  String get errorSignUpStepUnsupported =>
      'Este servidor respondeu ao registo com um passo que esta versão da aplicação não suporta. Atualize a aplicação e tente novamente.';

  @override
  String get errorLoginInvalidCredentials =>
      'Nome de utilizador ou palavra-passe incorretos. Se se registou recentemente, a sua conta pode ainda estar a aguardar a verificação do email ou a aprovação de um administrador.';

  @override
  String get loginTitle => 'Iniciar sessão';

  @override
  String get login => 'Entrar';

  @override
  String get logout => 'Sair';

  @override
  String get logoutConfirmTitle => 'Sair';

  @override
  String get logoutConfirmMessage => 'Tem a certeza de que deseja sair?';

  @override
  String get legacyDataTitle =>
      'Atividades de antes da atualização do servidor';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Este dispositivo tem atividades guardadas para uma conta deste servidor de antes de este ser atualizado. São suas, $username? Se forem, as que ainda estão pendentes serão carregadas para a sua conta.';
  }

  @override
  String get legacyDataMessage =>
      'Este dispositivo tem atividades guardadas para uma conta deste servidor de antes de este ser atualizado. Pertencem à conta com que acabou de iniciar sessão? Se sim, as que ainda estão pendentes serão carregadas para essa conta.';

  @override
  String get legacyDataConfirm => 'São minhas';

  @override
  String get legacyDataDecline => 'Não são minhas';

  @override
  String get errorActivityUploadLimit =>
      'O servidor tem demasiados carregamentos seus em curso. A aplicação volta a tentar mais tarde.';

  @override
  String get errorPasswordChangeFailed =>
      'Não foi possível alterar a palavra-passe';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Não foi possível alterar a palavra-passe: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Este servidor pediu um passo de início de sessão que esta versão da aplicação não suporta. Atualize a aplicação e tente novamente.';

  @override
  String get errorSsoEmailMissing =>
      'O seu fornecedor de identidade não partilhou um endereço de email, necessário para criar a sua conta.';

  @override
  String get errorSsoEmailUnverified =>
      'O seu fornecedor de identidade não verificou o seu endereço de email. Verifique-o lá e tente novamente.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Nenhuma conta corresponde a este início de sessão e este servidor não cria contas automaticamente. Pergunte ao seu administrador.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Uma conta já usa este endereço de email, mas este fornecedor não consegue iniciar sessão nela. Inicie sessão de outra forma ou pergunte ao seu administrador.';

  @override
  String get errorSsoApprovalPending =>
      'A sua conta aguarda a aprovação de um administrador.';

  @override
  String get errorSsoAccountDisabled =>
      'Esta conta está desativada. Contacte o seu administrador.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Este servidor não permite o início de sessão único a partir desta aplicação. Peça ao seu administrador para adicionar com.endurain.endurain:/auth/sso/callback a ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'O seu administrador exige a verificação em dois passos. Configure-a na aplicação web do Endurain e tente novamente.';

  @override
  String get errorActivityFileTooLarge =>
      'O ficheiro da atividade é demasiado grande para este servidor';

  @override
  String get errorActivityUnsupportedFileType =>
      'Este servidor não aceita este tipo de ficheiro de atividade';

  @override
  String get errorTooManyRequests =>
      'Demasiadas tentativas. Aguarde um momento e tente novamente.';

  @override
  String get passwordChangeTitle => 'Escolha uma nova palavra-passe';

  @override
  String get passwordChangeMessage =>
      'Um administrador definiu a sua palavra-passe. Escolha uma nova para concluir o início de sessão.';

  @override
  String get newPassword => 'Nova palavra-passe';

  @override
  String get confirmNewPassword => 'Confirmar nova palavra-passe';

  @override
  String get passwordsDoNotMatch => 'As palavras-passe não coincidem';

  @override
  String get changePassword => 'Alterar palavra-passe';

  @override
  String get logoutServerFailedWarning =>
      'Não foi possível sair do servidor, mas saiu localmente';

  @override
  String get logoutAndDeleteLocalData => 'Sair e apagar dados locais';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'As atividades, percursos, importações de saúde e sessões do relógio guardadas neste dispositivo serão apagadas, incluindo atividades ainda não enviadas. Esta ação não pode ser anulada.';

  @override
  String get deleteAccount => 'Eliminar conta';

  @override
  String get deleteAccountWarning =>
      'Isto elimina permanentemente a sua conta Endurain e tudo o que o servidor guarda sobre ela: atividades, dados de saúde, equipamento e definições. As atividades e as importações de saúde guardadas neste dispositivo também são apagadas.';

  @override
  String get deleteAccountInWebApp =>
      'A sua conta inicia sessão através de um fornecedor de identidade, por isso a eliminação é confirmada com um novo início de sessão na aplicação web do Endurain. Abra a aplicação web e elimine a conta nas respetivas definições de segurança. Depois, use aqui “Sair e apagar dados locais” para remover o que este dispositivo guarda.';

  @override
  String get deleteAccountOpenWebApp => 'Abrir a aplicação web';

  @override
  String get deleteAccountConfirmTitle => 'Eliminar a sua conta?';

  @override
  String get deleteAccountConfirmMessage =>
      'A sua conta e todos os respetivos dados serão eliminados permanentemente. Esta ação não pode ser anulada.';

  @override
  String get deleteAccountDone => 'A sua conta foi eliminada.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Não foi possível abrir o login SSO no navegador do sistema';

  @override
  String ssoSignInWith(String provider) {
    return 'Entrar com $provider';
  }

  @override
  String get ssoOrDivider => 'OU';

  @override
  String get next => 'Seguinte';

  @override
  String get username => 'Nome de utilizador';

  @override
  String get usernameHint => 'Insira o seu nome de utilizador';

  @override
  String get password => 'Palavra-passe';

  @override
  String get passwordHint => 'Insira a sua palavra-passe';

  @override
  String get showPassword => 'Mostrar palavra-passe';

  @override
  String get mfaTitle => 'Autenticação de Dois Fatores';

  @override
  String get mfaCode => 'Código MFA';

  @override
  String get mfaCodeHint => 'Insira o código de 6 dígitos';

  @override
  String get mfaCodeRequired => 'Por favor, insira o código MFA';

  @override
  String get mfaBackupCode => 'Código de cópia de segurança';

  @override
  String get mfaBackupCodeHint =>
      'Insira um dos seus códigos de cópia de segurança de 8 caracteres';

  @override
  String get mfaUseBackupCode => 'Usar um código de cópia de segurança';

  @override
  String get mfaUseAuthenticatorCode =>
      'Usar um código da aplicação de autenticação';

  @override
  String get verify => 'Verificar';

  @override
  String get signUpLink => 'Não tem conta? Registe-se';

  @override
  String get signUpCreateAccount => 'Criar conta';

  @override
  String get signUpName => 'Nome';

  @override
  String get signUpEmail => 'Email';

  @override
  String get signUpConfirmPassword => 'Confirmar palavra-passe';

  @override
  String get signUpPasswordFromEmail =>
      'Vai escolher a palavra-passe através da ligação que lhe enviamos por email.';

  @override
  String get signUpInvalidUsername =>
      'Use apenas as letras a–z sem acentos, números, pontos, hífenes e sublinhados';

  @override
  String get signUpInvalidEmail => 'Introduza um endereço de email válido';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Use pelo menos $min caracteres';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Verifique o seu email. Abra a ligação que enviámos para $email para verificar o endereço e escolher a palavra-passe.';
  }

  @override
  String get signUpAwaitApproval =>
      'A sua conta foi criada. Um administrador tem de a aprovar antes de poder iniciar sessão.';

  @override
  String get signUpReady => 'A sua conta foi criada. Já pode iniciar sessão.';

  @override
  String get signUpBackToLogin => 'Voltar ao início de sessão';

  @override
  String get signUpResendVerification => 'Reenviar email de verificação';

  @override
  String get signUpResendSent =>
      'Se este endereço estiver a aguardar verificação, um novo email está a caminho.';

  @override
  String get activityDiscard => 'Descartar';

  @override
  String get activityDiscardConfirmMessage =>
      'Isto irá apagar os pontos gravados para esta atividade.';

  @override
  String get activityDiscardConfirmTitle => 'Descartar atividade?';

  @override
  String get activityLocationPermissionDenied =>
      'É necessária permissão de localização para gravar uma atividade.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'A permissão de localização está bloqueada. Abra as definições para permitir o acesso à localização.';

  @override
  String get activityLocationPrecisionRequired =>
      'A gravação precisa da localização exata. Abra as definições para permitir a localização exata.';

  @override
  String get activityLocationServiceDisabled =>
      'Os serviços de localização estão desativados.';

  @override
  String get activityLocationStreamFailed =>
      'As atualizações de localização pararam inesperadamente.';

  @override
  String get activityGpxGenerationFailed =>
      'Não foi possível criar o ficheiro GPX da atividade.';

  @override
  String get activityLocalSaveFailed =>
      'Não foi possível guardar esta atividade neste dispositivo.';

  @override
  String get activityOpenSettings => 'Abrir definições';

  @override
  String get activityPause => 'Pausar';

  @override
  String get activityRecordingEmpty => 'Não foram gravados pontos GPS.';

  @override
  String get activityRecordingFailed => 'A gravação falhou.';

  @override
  String get activityResume => 'Retomar';

  @override
  String get activityRetryUpload => 'Tentar envio novamente';

  @override
  String get activityDone => 'Concluído';

  @override
  String get activityViewHistory => 'Ver histórico';

  @override
  String get activityDeleteLocal => 'Apagar cópia local';

  @override
  String get activityExportFile => 'Partilhar ficheiro de atividade';

  @override
  String get activityExportFileSubject => 'Atividade Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => 'Apagar atividade local?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Isto remove o registo local da atividade e o ficheiro de atividade deste dispositivo.';

  @override
  String get activityStart => 'Iniciar';

  @override
  String get activityTrackingNotificationTitle => 'A gravar atividade';

  @override
  String get activityTrackingNotificationText =>
      'O Endurain está a registar a sua localização para gravar esta atividade.';

  @override
  String get activityStatDistance => 'Distância';

  @override
  String get activityStatDuration => 'Tempo';

  @override
  String get activityStatElapsedTime => 'Tempo decorrido';

  @override
  String get activityStatSpeed => 'Velocidade';

  @override
  String get activityStatPace => 'Ritmo';

  @override
  String get activityStatMaxSpeed => 'Velocidade máxima';

  @override
  String get activityStatElevationGain => 'Ganho de elevação';

  @override
  String get activityStatHeartRate => 'Frequência cardíaca';

  @override
  String get activityStatAvgHeartRate => 'FC média';

  @override
  String get activityStatPower => 'Potência';

  @override
  String get activityStatAvgPower => 'Potência média';

  @override
  String get activityStatCadence => 'Cadência';

  @override
  String get activityStatAvgCadence => 'Cadência média';

  @override
  String get activityStop => 'Parar';

  @override
  String get activityStopAndSave => 'Parar e guardar';

  @override
  String get activityStopConfirmMessage =>
      'Escolha se pretende guardar esta gravação ou descartá-la.';

  @override
  String get activityStopConfirmTitle => 'Terminar atividade?';

  @override
  String get activityStopping => 'A parar';

  @override
  String get activityTypeHike => 'Caminhada';

  @override
  String get activityTypeLabel => 'Tipo de atividade';

  @override
  String get activityTypeOther => 'Outra';

  @override
  String get activityTypeRide => 'Ciclismo';

  @override
  String get activityTypeRun => 'Corrida';

  @override
  String get activityTypeWalk => 'Passeio';

  @override
  String get activityTypeTrailRun => 'Corrida de trail';

  @override
  String get activityTypeTrackRun => 'Corrida em pista';

  @override
  String get activityTypeGravelRide => 'Ciclismo gravel';

  @override
  String get activityTypeMtbRide => 'Ciclismo de montanha';

  @override
  String get activityTypeCommutingRide => 'Ciclismo urbano';

  @override
  String get activityTypeEbikeRide => 'Bicicleta elétrica';

  @override
  String get activityTypeEbikeMountainRide => 'Bicicleta de montanha elétrica';

  @override
  String get activityTypeSnowShoeing => 'Raquetes de neve';

  @override
  String get activityTypeSailing => 'Vela';

  @override
  String get activityTypeRowing => 'Remo';

  @override
  String get activityTypeKayaking => 'Caiaque';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddle';

  @override
  String get activityTypeSurf => 'Surf';

  @override
  String get activityTypeWindsurf => 'Windsurf';

  @override
  String get activityTypeOpenWaterSwimming => 'Natação em águas abertas';

  @override
  String get activityTypeAlpineSki => 'Esqui alpino';

  @override
  String get activityTypeNordicSki => 'Esqui nórdico';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Patinagem no gelo';

  @override
  String get activityTypeInlineSkating => 'Patinagem em linha';

  @override
  String get activityTypeGroupRunning => 'Corrida';

  @override
  String get activityTypeGroupCycling => 'Ciclismo';

  @override
  String get activityTypeGroupWalking => 'Passeio e caminhada';

  @override
  String get activityTypeGroupWater => 'Desportos aquáticos';

  @override
  String get activityTypeGroupWinter => 'Desportos de inverno';

  @override
  String get activityTypeMore => 'Mais atividades';

  @override
  String get activityUploadFailed => 'Falha no envio';

  @override
  String get activityUploadCleanupFailed => 'Enviado, mas a limpeza falhou';

  @override
  String get activityUploadReady => 'Pronto para enviar';

  @override
  String get activityUploadAwaitingSignIn =>
      'Guardada neste dispositivo. Será enviada depois de iniciar sessão.';

  @override
  String get activityUploaded => 'Enviado';

  @override
  String get activityUploading => 'A enviar';

  @override
  String get activityUploadStatusPending => 'Pendente';

  @override
  String get activityUploadStatusUploaded => 'Enviado';

  @override
  String get activityUploadStatusFailed => 'Falhou';

  @override
  String get activityHistoryTitle => 'Histórico de atividades';

  @override
  String get activityHistorySettingsSubtitle =>
      'Atividades concluídas guardadas neste dispositivo';

  @override
  String get activityRetainUploadedFiles =>
      'Manter ficheiros de atividade enviados';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Guarda ficheiros de atividade concluídos no armazenamento privado da app depois do envio.';

  @override
  String get activityAutoPauseTitle => 'Pausa automática';

  @override
  String get activityAutoPauseSubtitle =>
      'Coloca em pausa automaticamente quando para de se mover';

  @override
  String get activityAutoPauseToggleLabel => 'Pausar automaticamente';

  @override
  String get activityAutoPauseToggleDescription =>
      'Coloca a gravação em pausa quando para de se mover e retoma assim que voltar a mover-se.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Escolha quanto tempo sem movimento esperar antes de pausar.';

  @override
  String get activityAutoPauseWearOsNote =>
      'A app para Wear OS também usa esta definição. Coloca em pausa assim que para, sem o atraso. A pausa automática só funciona nas atividades que o relógio suporta. Um treino já em curso no relógio mantém a definição com que começou.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'A app para Apple Watch também usa estas definições. Um treino já em curso no relógio mantém a definição com que começou.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds segundos';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Frequência cardíaca do Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Grava a frequência cardíaca de dispositivos como os AirPods Pro 3. Iniciar uma gravação termina então o treino em curso noutra app. Não é usada enquanto estiver ligado um sensor de frequência cardíaca Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Usar a frequência cardíaca do Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Assim é gravada a frequência cardíaca de dispositivos como os AirPods Pro 3. O iOS só o permite enquanto o Endurain executa um treino, o que termina qualquer treino em curso noutra app. Pode alterar esta escolha mais tarde em Definições > Sensores.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Usar';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Não usar';

  @override
  String get activityAutoPausedIndicator => 'Em pausa automática';

  @override
  String get activityPausedIndicator => 'Em pausa';

  @override
  String get activityLiveActivityStale =>
      'Abra o Endurain para continuar a gravação';

  @override
  String get startCountdownSettingsTitle => 'Contagem decrescente';

  @override
  String get startCountdownSettingsSubtitle =>
      'Contagem decrescente antes de começar a gravar';

  @override
  String get startCountdownToggleLabel => 'Contagem antes de começar';

  @override
  String get startCountdownToggleDescription =>
      'Dá-lhe tempo para guardar o telemóvel antes de a gravação começar.';

  @override
  String get startCountdownDurationHelperText =>
      'Escolha quanto tempo dura a contagem decrescente.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds segundos';
  }

  @override
  String get startCountdownVoiceLabel => 'Dizer a contagem em voz alta';

  @override
  String get startCountdownVoiceDescription =>
      'Lê em voz alta os últimos segundos e avisa quando a gravação começou.';

  @override
  String get activityStartCountdownTitle => 'A gravação começa em';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Segundos restantes: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Começar já';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Gravação iniciada';

  @override
  String get audioAnnouncementsAutoPaused => 'Gravação em pausa';

  @override
  String get audioAnnouncementsAutoResumed => 'Gravação retomada';

  @override
  String get activityHistoryEmpty =>
      'Não há atividades concluídas guardadas neste dispositivo.';

  @override
  String get activityHistoryLoadFailed =>
      'Não foi possível carregar atividades locais.';

  @override
  String get activityHistoryRefresh => 'Atualizar';

  @override
  String get activityHistoryLocalActivities => 'Atividades locais';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Duração: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distância: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Envio: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Carregar mais';

  @override
  String get activityHistoryDetailsTitle => 'Detalhes da atividade';

  @override
  String get activityHistoryDetailsMissing =>
      'Esta atividade local já não está disponível.';

  @override
  String get activityHistorySummary => 'Resumo';

  @override
  String get activityHistoryActions => 'Ações';

  @override
  String get activityHistoryType => 'Tipo';

  @override
  String get activityHistoryStartedAt => 'Início';

  @override
  String get activityHistoryEndedAt => 'Fim';

  @override
  String get activityHistoryDurationLabel => 'Duração';

  @override
  String get activityHistoryDistanceLabel => 'Distância';

  @override
  String get activityHistoryAverageSpeed => 'Velocidade média';

  @override
  String get activityHistoryPointCount => 'Pontos GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Envio';

  @override
  String get activityHistoryFileStatus => 'Ficheiro de atividade';

  @override
  String get activityRouteMapSemanticsLabel => 'Mapa do percurso da atividade';

  @override
  String get activityHistoryFileAvailable => 'Guardado neste dispositivo';

  @override
  String get activityHistoryFileMissing => 'Não disponível neste dispositivo';

  @override
  String get recordTab => 'Gravar';

  @override
  String get myLocation => 'A minha localização';

  @override
  String get mapSemanticsLabel =>
      'Mapa da sua localização e do percurso gravado';

  @override
  String get settingsTab => 'Definições';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® é uma marca registada de João Vitória Silva';

  @override
  String get settingsScreen => 'Definições';

  @override
  String get settingsSectionAccount => 'Conta';

  @override
  String get settingsSectionGeneral => 'Geral';

  @override
  String get settingsSectionRecording => 'Gravação';

  @override
  String get settingsSectionDevices => 'Dispositivos e integrações';

  @override
  String get settingsSectionData => 'Dados';

  @override
  String get settingsSectionPrivacySupport => 'Privacidade e suporte';

  @override
  String get deviceAccessTitle => 'Acesso ao dispositivo';

  @override
  String get deviceAccessSubtitle =>
      'Gerir o acesso à localização e aos dados de saúde';

  @override
  String get deviceAccessLocationSection => 'Localização';

  @override
  String get deviceAccessHealthSection => 'Dados de saúde';

  @override
  String get deviceAccessLocationTitle => 'Acesso à localização';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Acesso ao Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Permitido';

  @override
  String get deviceAccessBluetoothOff => 'O Bluetooth está desativado';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Bloqueado nas definições do sistema';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Não permitido';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Não disponível neste dispositivo';

  @override
  String get deviceAccessChecking => 'A verificar o acesso…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Os serviços de localização estão desativados';

  @override
  String get deviceAccessLocationAlways => 'Permitido o tempo todo';

  @override
  String get deviceAccessLocationWhileUsing => 'Permitido ao usar a aplicação';

  @override
  String get deviceAccessLocationApproximate =>
      'Permitido, apenas localização aproximada';

  @override
  String get deviceAccessLocationBlocked =>
      'Bloqueado nas definições do sistema';

  @override
  String get deviceAccessLocationNotAllowed => 'Não permitido';

  @override
  String get deviceAccessHealthUnavailable =>
      'Não disponível neste dispositivo';

  @override
  String get deviceAccessHealthRequired => 'O Health Connect é necessário';

  @override
  String get deviceAccessHealthSetUp => 'Acesso aos dados de saúde configurado';

  @override
  String get deviceAccessHealthNeedsAttention => 'O acesso precisa de atenção';

  @override
  String get deviceAccessHealthNotAllowed => 'Não permitido';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystemDefault => 'Predefinição do sistema';

  @override
  String get serverSettings => 'Servidor';

  @override
  String get signInConnectServer => 'Iniciar sessão';

  @override
  String get signInConnectServerSubtitle =>
      'Registe offline agora e sincronize as suas atividades mais tarde';

  @override
  String get serverSettingsTitle => 'Definições do servidor';

  @override
  String connectedToServer(String server) {
    return 'Ligado a $server';
  }

  @override
  String get loggedIn => 'Autenticado';

  @override
  String get serverNotSecure => 'Não seguro (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'O seu servidor Endurain tem de ser atualizado para a versão $minimumVersion ou mais recente. Até lá, as atividades ficam neste telemóvel e são enviadas após a atualização.';
  }

  @override
  String get serverSignInHintBanner =>
      'As atividades ficam guardadas neste telemóvel. Inicie sessão no seu servidor Endurain para as enviar.';

  @override
  String get serverSignInHintDismiss => 'Ocultar';

  @override
  String get notConfigured => 'Não configurado';

  @override
  String get notLoggedIn => 'Sem sessão iniciada';

  @override
  String get serverUrl => 'URL do servidor';

  @override
  String get serverProtocol => 'Protocolo';

  @override
  String get serverUrlHint => 'exemplo.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'A iniciar sessão em $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Ligação não segura';

  @override
  String get warnHttpServerUrlMessage =>
      'O URL do servidor utiliza HTTP simples. As suas credenciais e dados serão transmitidos sem encriptação. Continue apenas se compreender e aceitar o risco.';

  @override
  String get warnHttpServerUrlConfirm => 'Continuar mesmo assim';

  @override
  String get tileServerUrl => 'URL do servidor de mapas';

  @override
  String get mapTilesSettingsTitle => 'Mosaicos do mapa';

  @override
  String get mapTilesSettingsSubtitle =>
      'Servidor usado para desenhar os mapas';

  @override
  String get mapTilesSettingsNote =>
      'Aplica-se enquanto estiver ligado a este servidor. Ao iniciar sessão novamente, é substituída pela definição de mapas do seu servidor, se existir.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Não foi possível carregar a definição de mosaicos do mapa.';

  @override
  String get tryAgain => 'Tentar novamente';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle =>
      'Host do servidor de mosaicos diferente';

  @override
  String get tileServerHostWarningMessage =>
      'O host do servidor de mosaicos é diferente do host do servidor Endurain. Os mosaicos serão carregados de um servidor externo. Deseja continuar?';

  @override
  String get savedSuccessfully => 'Definições guardadas com sucesso';

  @override
  String get diagnostics => 'Diagnóstico';

  @override
  String get diagnosticsSubtitle => 'Contexto local de falhas';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get privacyPolicySubtitle => 'Como o Endurain trata os seus dados';

  @override
  String get openLinkFailed => 'Não foi possível abrir a ligação';

  @override
  String get diagnosticsTitle => 'Diagnóstico';

  @override
  String get diagnosticsCollection => 'Recolha';

  @override
  String get diagnosticsEnable => 'Recolher diagnósticos';

  @override
  String get diagnosticsEnableSubtitle =>
      'Guardar os eventos e erros recentes da aplicação neste dispositivo';

  @override
  String get diagnosticsDisabled =>
      'A recolha de diagnósticos está desativada. Ative-a para começar a registar eventos e erros da aplicação neste dispositivo.';

  @override
  String get diagnosticsEmpty => 'Ainda não foi capturado nenhum diagnóstico.';

  @override
  String get diagnosticsCopy => 'Copiar';

  @override
  String get diagnosticsCopied => 'Diagnóstico copiado';

  @override
  String get diagnosticsClear => 'Limpar';

  @override
  String get diagnosticsCleared => 'Diagnóstico limpo';

  @override
  String get diagnosticsSummary => 'Resumo';

  @override
  String get diagnosticsLastUpdated => 'Última atualização';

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
  String get diagnosticsNoEvents => 'Nenhum evento capturado';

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
  String get diagnosticsActions => 'Ações';

  @override
  String get diagnosticsRawReport => 'Relatório bruto';

  @override
  String get healthSyncSettingsTitle => 'Sincronização de saúde';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importar treinos da plataforma de saúde';

  @override
  String get healthSyncScreenTitle => 'Sincronização de saúde';

  @override
  String get healthAccessScreenTitle => 'Acesso aos dados de saúde';

  @override
  String get healthAccessSettingsSubtitle =>
      'Guardar gravações e importar treinos';

  @override
  String get healthAccessSaveSection => 'Guardar';

  @override
  String get healthAccessImportSection => 'Importar';

  @override
  String get healthAccessImportSignedOut =>
      'Inicie sessão num servidor Endurain para importar treinos.';

  @override
  String get healthAccessReadNoticeIos =>
      'O iOS não indica às apps se podem ler os dados da Saúde. Se faltarem treinos ao importar, verifique o acesso de leitura do Endurain na app Saúde.';

  @override
  String get healthAccessHowToChange => 'Como alterar o acesso';

  @override
  String get healthAccessHowToChangeIos =>
      'Abra a app Saúde, toque na sua fotografia de perfil, depois em Apps e Serviços, e selecione Endurain. Ative o que o Endurain pode partilhar para guardar as suas gravações e o que pode ler para importar os seus treinos.';

  @override
  String get healthAccessAllow => 'Permitir acesso';

  @override
  String get healthAccessWorkouts => 'Treinos';

  @override
  String get healthAccessWorkoutRoutes => 'Rotas de treino';

  @override
  String get healthAccessHeartRate => 'Frequência cardíaca';

  @override
  String get healthAccessDistance => 'Distância';

  @override
  String get healthAccessEnergy => 'Energia gasta';

  @override
  String get healthAccessAllowed => 'Permitido';

  @override
  String get healthAccessNeedsAttention => 'Requer atenção';

  @override
  String get healthAccessManagedBySystem => 'Gerido nas definições do sistema';

  @override
  String get healthAccessBlockedTitle => 'Permitir o acesso no Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'O Health Connect deixa de perguntar depois de o acesso ser recusado duas vezes. Abra o Health Connect para permitir que o Endurain guarde e leia treinos, percursos, distância e frequência cardíaca.';

  @override
  String get healthAccessOpenHealthConnect => 'Abrir o Health Connect';

  @override
  String get healthSyncAuthorize => 'Começar a importar';

  @override
  String get healthSyncInstallProvider => 'Instalar Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'O Health Connect é necessário para sincronizar treinos. Instale-o para continuar.';

  @override
  String get healthSyncUnsupported =>
      'A sincronização de saúde não está disponível neste dispositivo.';

  @override
  String get healthSyncSelectAll => 'Selecionar tudo';

  @override
  String get healthSyncClearSelection => 'Limpar';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importar selecionados ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treinos importados.',
      one: '$count treino importado.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Sem rota GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Acesso à rota necessário';

  @override
  String get healthSyncEmptyState =>
      'Nenhum treino encontrado no período selecionado.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Se faltar um treino, verifique na app Saúde se o Endurain tem autorização para ler os treinos. O iOS não avisa o Endurain quando este acesso está desativado.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Alguns treinos não podem ser importados até ser concedido o acesso às rotas de exercício. Abra o Health Connect → Permissões e autorize as rotas de exercício para o Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Os treinos ao ar livre sem rota GPS são enviados sem mapa. Se a aplicação Saúde mostrar uma rota para algum, abra o seu perfil na aplicação Saúde, depois Apps e Serviços, selecione Endurain e ative Rotas de treino.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Podem faltar alguns treinos mais antigos. Se não permitir \"Acesso a dados anteriores\", o Health Connect só partilha treinos a partir de 30 dias antes de ter dado acesso ao Endurain pela primeira vez.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Os treinos mais antigos não são apresentados porque o Endurain só pode ler o seu histórico recente da app Saúde. Para os importar, abra a app Saúde, toque na sua fotografia de perfil, depois em Apps e Serviços, selecione Endurain e permita que leia todo o seu histórico.';

  @override
  String get healthSyncReviewAccess => 'Rever acessos';

  @override
  String get healthSyncAutoSyncTitle => 'Importar automaticamente';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Novos treinos, ao abrir a aplicação e, se permitido, em segundo plano.';

  @override
  String get healthSyncStopImporting => 'Parar de importar';

  @override
  String get healthSyncStopImportingTitle => 'Parar de importar treinos?';

  @override
  String get healthSyncStopImportingMessage =>
      'A importação automática é desativada e este telemóvel esquece que treinos importou para este servidor. As atividades importadas ficam no seu histórico e o Endurain mantém o acesso aos dados de saúde.';

  @override
  String get healthSyncBadgeNonImportable => 'Não importável';

  @override
  String get healthSaveToggleLabel => 'Guardar gravações';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Cada treino que gravar neste iPhone é adicionado ao Apple Health, com o percurso, a distância e a frequência cardíaca. O Apple Watch guarda os seus próprios treinos.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Cada treino que gravar neste telemóvel ou no relógio Wear OS é adicionado ao Health Connect, com o percurso, a distância e a frequência cardíaca.';

  @override
  String get healthSaveAccessMissing =>
      'O Endurain não tem permissão para guardar treinos.';

  @override
  String get healthSyncViewAvailable => 'Disponíveis';

  @override
  String get healthSyncViewImported => 'Importados';

  @override
  String get healthSyncDateRange => 'Período dos treinos';

  @override
  String get healthSyncRange30Days => 'Últimos 30 dias';

  @override
  String get healthSyncRange3Months => 'Últimos 3 meses';

  @override
  String get healthSyncRange6Months => 'Últimos 6 meses';

  @override
  String get healthSyncRangeYear => 'Último ano';

  @override
  String get healthSyncRangeAll => 'Todo o histórico';

  @override
  String get healthSyncRangeCustom => 'Período personalizado';

  @override
  String get healthSyncImportedEmpty =>
      'Nenhum treino importado para esta ligação.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importado: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Restaurar';

  @override
  String get healthTab => 'Saúde';

  @override
  String get healthGroupRecovery => 'Recuperação';

  @override
  String get healthGroupBody => 'Corpo';

  @override
  String get healthGroupHabits => 'Hábitos diários';

  @override
  String get healthMetricSleep => 'Sono';

  @override
  String get healthMetricRestingHeartRate => 'Frequência cardíaca em repouso';

  @override
  String get healthMetricOvernightHrv => 'VFC noturna';

  @override
  String get healthMetricSkinTemperature => 'Temperatura da pele';

  @override
  String get healthMetricWeight => 'Peso';

  @override
  String get healthMetricSteps => 'Passos';

  @override
  String get healthMetricWater => 'Água';

  @override
  String get healthMetricFasting => 'Jejum';

  @override
  String get healthMetricBowelMovements => 'Evacuações';

  @override
  String get healthFromBaseline => 'Face ao seu valor habitual';

  @override
  String get healthNoDataToday => 'Sem dados hoje';

  @override
  String get healthNoDataYet => 'Ainda sem dados';

  @override
  String healthTarget(String value) {
    return 'Objetivo: $value';
  }

  @override
  String get healthNoTarget => 'Sem objetivo';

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
  String get healthToday => 'Hoje';

  @override
  String get healthYesterday => 'Ontem';

  @override
  String healthCountToday(String count) {
    return '$count hoje';
  }

  @override
  String get healthLastFast => 'Último jejum';

  @override
  String get healthNotFasting => 'Sem jejum';

  @override
  String get healthRangeWeek => '7 dias';

  @override
  String get healthRangeMonth => '30 dias';

  @override
  String get healthRangeQuarter => '90 dias';

  @override
  String get healthRangeYear => 'Ano';

  @override
  String get healthRangeAll => 'Tudo';

  @override
  String healthAveragePerDay(String period) {
    return 'Média por dia, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Média, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Mais recente, $day';
  }

  @override
  String get healthBestDay => 'Melhor dia';

  @override
  String get healthBestWeek => 'Melhor semana';

  @override
  String get healthBestMonth => 'Melhor mês';

  @override
  String get healthLongestNight => 'Noite mais longa';

  @override
  String get healthLowest => 'Mínimo';

  @override
  String get healthHighest => 'Máximo';

  @override
  String get healthDaysOnTarget => 'Dias dentro do objetivo';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count de $total';
  }

  @override
  String get healthWeightChange => 'Variação';

  @override
  String get healthBodyFat => 'Gordura corporal';

  @override
  String get healthDays => 'Dias';

  @override
  String get healthNights => 'Noites';

  @override
  String get healthEntries => 'Registos';

  @override
  String get healthFasts => 'Jejuns';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mais $count fontes',
      many: 'mais $count fontes',
      one: 'mais $count fonte',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Introduzido no Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin através de $app';
  }

  @override
  String get healthSourceUnnamed => 'Fonte sem nome';

  @override
  String get healthWeeklyAverages => 'Cada ponto é o dia médio de uma semana.';

  @override
  String get healthMonthlyAverages => 'Cada ponto é o dia médio de um mês.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'O seu servidor mostra os últimos $count dias de dados de saúde.',
      many: 'O seu servidor mostra os últimos $count dias de dados de saúde.',
      one: 'O seu servidor mostra o último $count dia de dados de saúde.',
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
    return '$metric, $period. Média $average, mínimo $lowest, máximo $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, tendência recente';
  }

  @override
  String get healthNoRecords => 'Sem registos neste período';

  @override
  String get healthGuestTitle => 'Os seus dados de saúde, num só lugar';

  @override
  String get healthGuestMessage =>
      'Inicie sessão num servidor Endurain para ver o seu sono, peso, passos e muito mais.';

  @override
  String get healthServerTooOldTitle => 'Atualize o seu servidor';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Os seus dados de saúde aparecem aqui quando o servidor for atualizado. Está a usar o Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Ainda sem dados de saúde';

  @override
  String get healthLoadFailedTitle =>
      'Não foi possível carregar os seus dados de saúde';

  @override
  String get healthRefreshFailed =>
      'Não foi possível atualizar. Estes valores são anteriores.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'A dormir, das $start às $end';
  }

  @override
  String get healthAsleep => 'A dormir';

  @override
  String healthSleepScore(String score) {
    return 'Pontuação: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Pontuação: $score, calculada pelo Endurain';
  }

  @override
  String get healthStageAwake => 'Acordado';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Leve';

  @override
  String get healthStageDeep => 'Profundo';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vezes',
      many: '$count vezes',
      one: '$count vez',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Fases do sono, das $start às $end';
  }

  @override
  String get healthDuringTheNight => 'Durante a noite';

  @override
  String get healthHeartRate => 'Frequência cardíaca';

  @override
  String get healthBloodOxygen => 'Oxigénio no sangue';

  @override
  String get healthBreathing => 'Respiração';

  @override
  String get healthHrvRmssd => 'VFC (rMSSD)';

  @override
  String get healthHrvSdnn => 'VFC (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low a $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Mínimo: $value';
  }

  @override
  String get healthHrvBalanced => 'Equilibrada';

  @override
  String get healthHrvUnbalanced => 'Desequilibrada';

  @override
  String get healthHrvLow => 'Baixa';

  @override
  String get healthHrvPoor => 'Fraca';

  @override
  String get healthFastInProgress => 'Jejum em curso';

  @override
  String healthFastStarted(String time) {
    return 'Início: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Atinge o objetivo: $time';
  }

  @override
  String get healthFastTargetReached => 'Objetivo atingido';

  @override
  String get healthFastTotal => 'Jejuns';

  @override
  String get healthFastStreak => 'Sequência atual';

  @override
  String get healthFastLongestStreak => 'Maior sequência';

  @override
  String get healthFastAverage => 'Duração média';

  @override
  String get healthFastTime => 'Tempo total';

  @override
  String get healthFastCompletion => 'Concluídos';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      many: '$count dias',
      one: '$count dia',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Uma refeição por dia';

  @override
  String get healthFastCustom => 'Personalizado';

  @override
  String get healthFastStatusInProgress => 'Em curso';

  @override
  String get healthFastStatusCompleted => 'Concluído';

  @override
  String get healthFastStatusBroken => 'Quebrado';

  @override
  String get healthFastStatusCancelled => 'Cancelado';

  @override
  String get healthFastsEmpty => 'Ainda sem jejuns';

  @override
  String healthBristolType(String type) {
    return 'Tipo $type de Bristol';
  }

  @override
  String get healthStoolBrown => 'Castanho';

  @override
  String get healthStoolDarkBrown => 'Castanho-escuro';

  @override
  String get healthStoolLightBrown => 'Castanho-claro';

  @override
  String get healthStoolYellow => 'Amarelo';

  @override
  String get healthStoolGreen => 'Verde';

  @override
  String get healthStoolBlack => 'Preto';

  @override
  String get healthStoolRed => 'Vermelho';

  @override
  String get healthStoolWhite => 'Branco';

  @override
  String healthWaterOwnNow(String value) {
    return '$value até agora';
  }

  @override
  String get healthAddComposition => 'Adicionar composição corporal';

  @override
  String get healthAddStages => 'Adicionar fases do sono';

  @override
  String get healthEnterTotal => 'Introduzir um total';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Isto é no futuro.';

  @override
  String get healthWaterTotal => 'Total do dia';

  @override
  String get healthFastLength => 'Duração';

  @override
  String get healthOrderUnsavedTitle => 'Descartar a nova ordem?';

  @override
  String get healthOrderUnsavedMessage => 'Ainda não a guardou.';

  @override
  String get healthLogTitle => 'O que quer registar?';

  @override
  String get healthLogEntry => 'Adicionar registo';

  @override
  String healthLogMetric(String metric) {
    return 'Registar: $metric';
  }

  @override
  String get healthEditEntry => 'Editar registo';

  @override
  String get healthDeleteEntry => 'Eliminar registo';

  @override
  String get healthDeleteTitle => 'Eliminar este registo?';

  @override
  String get healthDeleteMessage =>
      'Será eliminado do seu servidor. Esta ação não pode ser anulada.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Será eliminado do seu servidor, mas não de $source. Esta ação não pode ser anulada.';
  }

  @override
  String get healthDelete => 'Eliminar';

  @override
  String get healthDay => 'Dia';

  @override
  String get healthWokeUpOn => 'Acordou em';

  @override
  String get healthEmptyMessage =>
      'Adicione o seu primeiro registo ou importe o que o seu telemóvel já tem.';

  @override
  String healthSaveValue(String value) {
    return 'Guardar $value';
  }

  @override
  String get healthFieldRequired => 'Introduza um valor.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Introduza um valor de $lowest a $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Será guardado como registo seu. O Endurain passa a usá-lo em vez de $source, a não ser que coloque $source em primeiro na ordem das suas fontes.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value até agora, de $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Água corporal';

  @override
  String get healthMuscleMass => 'Massa muscular';

  @override
  String get healthBoneMass => 'Massa óssea';

  @override
  String get healthFellAsleep => 'Adormeceu';

  @override
  String get healthWokeUp => 'Acordou';

  @override
  String get healthTimeAsleep => 'Tempo a dormir';

  @override
  String get healthHours => 'Horas';

  @override
  String get healthMinutes => 'Minutos';

  @override
  String get healthSleepTooLong => 'É mais longo do que a noite.';

  @override
  String get healthStagesTooLong =>
      'O sono profundo, leve e REM somam mais do que o tempo a dormir.';

  @override
  String get healthNotSet => 'Não definido';

  @override
  String get healthDateTime => 'Data e hora';

  @override
  String get healthStoolType => 'Tipo de fezes de Bristol';

  @override
  String get healthBristol1 => '1. Pedaços duros e separados';

  @override
  String get healthBristol2 => '2. Forma de salsicha com grumos';

  @override
  String get healthBristol3 => '3. Forma de salsicha com fissuras';

  @override
  String get healthBristol4 => '4. Forma de salsicha, lisa e mole';

  @override
  String get healthBristol5 => '5. Pedaços moles com contornos nítidos';

  @override
  String get healthBristol6 => '6. Pastosas, com contornos irregulares';

  @override
  String get healthBristol7 => '7. Líquidas';

  @override
  String get healthStoolColor => 'Cor';

  @override
  String get healthNotes => 'Notas';

  @override
  String get healthStartFast => 'Iniciar jejum';

  @override
  String get healthEditFast => 'Editar jejum';

  @override
  String get healthFastType => 'Tipo de jejum';

  @override
  String get healthFastStart => 'Início';

  @override
  String get healthFastEnd => 'Fim';

  @override
  String get healthFastResult => 'Resultado';

  @override
  String get healthFastEndBeforeStart => 'O fim tem de ser depois do início.';

  @override
  String get healthCompleteFast => 'Concluir jejum';

  @override
  String get healthBreakFast => 'Terminar mais cedo';

  @override
  String get healthBreakFastTitle => 'Terminar este jejum mais cedo?';

  @override
  String get healthBreakFastMessage =>
      'Termina agora e é guardado como interrompido.';

  @override
  String get healthCancelFast => 'Cancelar jejum';

  @override
  String get healthCancelFastTitle => 'Cancelar este jejum?';

  @override
  String get healthCancelFastMessage =>
      'Termina agora e é guardado como cancelado.';

  @override
  String get healthKeepFasting => 'Continuar o jejum';

  @override
  String get healthSetTarget => 'Definir objetivo';

  @override
  String healthTargetTitle(String metric) {
    return 'Objetivo: $metric';
  }

  @override
  String get healthTargetPerDay => 'Por dia';

  @override
  String get healthTargetHint => 'Deixe vazio para não ter objetivo.';

  @override
  String get healthUsed => 'Usado';

  @override
  String get healthDaySourcesNote =>
      'O Endurain usa a primeira fonte da sua ordem que tenha um valor.';

  @override
  String get healthChangeOrder => 'Alterar a ordem das fontes';

  @override
  String get healthSources => 'Fontes';

  @override
  String get healthSourcesSubtitle =>
      'De onde vêm os seus dados e o que é usado primeiro';

  @override
  String get healthSourcesOrderNote =>
      'Quando um dia tem vários valores, é usada a primeira fonte desta lista que tenha um. Isto também se aplica a dias passados.';

  @override
  String get healthSaveOrder => 'Guardar ordem';

  @override
  String get healthOrderSaved => 'Ordem guardada.';

  @override
  String get healthYourSources => 'As suas fontes';

  @override
  String healthSourceSince(String date) {
    return 'Desde $date';
  }

  @override
  String get healthRenameSource => 'Mudar o nome da fonte';

  @override
  String get healthSourceName => 'Nome';

  @override
  String get healthSourceNameHint =>
      'Deixe vazio para usar o nome da própria aplicação.';

  @override
  String get sensorsTitle => 'Sensores';

  @override
  String get sensorsSettingsSubtitle =>
      'Monitores de frequência cardíaca e outros sensores externos';

  @override
  String get sensorsHeartRateSection => 'Frequência cardíaca';

  @override
  String get sensorsHeartRateHelp =>
      'Emparelhe um monitor de frequência cardíaca Bluetooth para ver a sua frequência cardíaca em tempo real.';

  @override
  String get sensorsBluetoothOff =>
      'O Bluetooth está desligado. Ligue-o para conectar um sensor.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Permita o acesso ao Bluetooth para conectar um sensor.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Este dispositivo não suporta Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Procurar sensores';

  @override
  String get sensorsScanning => 'A procurar…';

  @override
  String get sensorsStopScan => 'Parar';

  @override
  String get sensorsNoDevices =>
      'Ainda não foram encontrados sensores de frequência cardíaca.';

  @override
  String get sensorsAvailableSection => 'Sensores disponíveis';

  @override
  String get sensorsSavedSection => 'Sensor guardado';

  @override
  String get sensorsConnect => 'Conectar';

  @override
  String get sensorsConnecting => 'A conectar…';

  @override
  String get sensorsConnected => 'Conectado';

  @override
  String get sensorsDisconnect => 'Desconectar';

  @override
  String get sensorsForget => 'Esquecer';

  @override
  String get sensorsConnectionFailed =>
      'Não foi possível conectar. Tente novamente.';

  @override
  String get sensorsPermissionRequired =>
      'É necessária permissão de Bluetooth para encontrar sensores.';

  @override
  String get sensorsUnknownDevice => 'Sensor desconhecido';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Potência';

  @override
  String get sensorsPowerHelp =>
      'Emparelhe um medidor de potência Bluetooth para ver a sua potência em tempo real.';

  @override
  String get sensorsNoPowerDevices =>
      'Ainda não foram encontrados medidores de potência.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Cadência';

  @override
  String get sensorsCadenceHelp =>
      'Emparelhe um sensor de cadência Bluetooth para ver a sua cadência em tempo real.';

  @override
  String get sensorsNoCadenceDevices =>
      'Ainda não foram encontrados sensores de cadência.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Relatórios de falhas remotos';

  @override
  String get diagnosticsRemoteEnable => 'Enviar relatórios de falhas';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Enviar relatórios de falhas e de erros para um servidor de diagnóstico. É independente do diagnóstico local; pode ativar ambos, um ou nenhum.';

  @override
  String get diagnosticsRemoteActive =>
      'Os relatórios de falhas estão a ser enviados';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'O relatório remoto de falhas não está disponível nesta versão.';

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
      'Unidades de distância, velocidade, altitude e peso';

  @override
  String get unitsSystemDefault => 'Seguir região do dispositivo';

  @override
  String get unitsMetric => 'Métrico (km, kg)';

  @override
  String get unitsImperial => 'Imperial (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'O servidor tentou redirecionar para uma ligação insegura. O pedido foi bloqueado para proteger as suas credenciais.';

  @override
  String get errorTooManyRedirects =>
      'O servidor redirecionou demasiadas vezes. Verifique o endereço do servidor.';

  @override
  String get audioAnnouncementsTitle => 'Anúncios de voz';

  @override
  String get audioAnnouncementsSubtitle =>
      'Atualizações de voz sobre distância, tempo, ritmo ou velocidade';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Anunciar o progresso da atividade';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Diz em voz alta a sua distância, tempo, ritmo ou velocidade durante uma gravação';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Reduzir outro áudio durante a fala';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Reduz temporariamente o volume de outro áudio durante cada anúncio';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Anunciar durante estas atividades';

  @override
  String get audioAnnouncementsByDistance => 'Distância';

  @override
  String get audioAnnouncementsByTime => 'Tempo';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'A cada $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'A cada $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Diminuir intervalo';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Aumentar intervalo';

  @override
  String get audioAnnouncementsPreview => 'Ouvir exemplo';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'A pré-visualização do anúncio não está disponível neste dispositivo';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'As alterações aplicam-se à sua próxima gravação.';

  @override
  String get recordingViewStats => 'Estatísticas';

  @override
  String get activitySplitCurrent => 'Parcial atual';

  @override
  String get activitySplitLast => 'Última parcial';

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
  String get recordingScreenSettingsTitle => 'Ecrã de gravação';

  @override
  String get recordingScreenSettingsSubtitle =>
      'O que uma gravação mostra ao iniciar';

  @override
  String get recordingScreenSettingsDescription =>
      'Escolha a vista com que uma nova gravação começa. Pode alternar entre as estatísticas e o mapa a qualquer momento; alternar não altera esta definição.';

  @override
  String get splitSettingsTitle => 'Parciais';

  @override
  String get splitSettingsSubtitle => 'Duração da parcial para cada atividade';

  @override
  String get splitSettingsDescription =>
      'As parciais são mostradas durante a gravação e os anúncios são falados no fim de cada uma.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Atividades favoritas';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'As atividades mostradas primeiro';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Estas quatro atividades são mostradas primeiro quando escolhe uma atividade, na aplicação e no relógio. As restantes estão em Mais atividades.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favorita $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Os anúncios são falados no fim de cada parcial. Defina a duração em Parciais.';

  @override
  String get recordingViewMap => 'Mapa';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distância $distance. Tempo $duration. Volta: $lapMetric. Total: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Sem ritmo';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value por quilómetro';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value por milha';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Volta $lap. Tempo $duration. Distância $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Inicie sessão novamente para importar os seus dados de saúde.';

  @override
  String get errorHealthDataImportFailed =>
      'Não foi possível importar os seus dados de saúde. Tente novamente.';

  @override
  String get errorHealthDataRefused => 'O servidor não aceitou este valor.';

  @override
  String get errorHealthDataSourceLimit =>
      'A sua conta já tem dados de saúde do número máximo de aplicações que o servidor aceita. Não é possível importar dados de uma nova aplicação.';

  @override
  String get healthDataTitle => 'Dados de saúde diários';

  @override
  String get healthDataSettingsSubtitle => 'Importar passos, sono, peso e água';

  @override
  String healthDataSetupIntro(String store) {
    return 'Escolha o que o Endurain pode ler do $store e enviar para o seu servidor. Nada é enviado até iniciar uma importação ou ativar a importação automática.';
  }

  @override
  String get healthDataTotalPerDay => 'Total por dia';

  @override
  String get healthDataSleepAndRecovery => 'Sono e recuperação';

  @override
  String get healthDataSleepDescription =>
      'Fases, frequência cardíaca, frequência cardíaca em repouso, VFC, oxigénio no sangue, respiração e temperatura da pele durante a noite';

  @override
  String get healthDataWeightDescription =>
      'Com a gordura corporal, quando medida';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Com a gordura e a água corporais, quando medidas';

  @override
  String get healthDataHowFarBack => 'Até quando recuar';

  @override
  String get healthDataRange90Days => 'Últimos 90 dias';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Enviados para $server. O Endurain nunca altera aqui os seus dados do $store.';
  }

  @override
  String get healthDataContinue => 'Continuar';

  @override
  String get healthDataAutoSubtitle =>
      'Quando a aplicação abre e, se permitido, em segundo plano';

  @override
  String get healthDataWhatToImport => 'O que importar';

  @override
  String get healthDataNothingSelected => 'Nada selecionado';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dias de passos',
      one: 'Dia de passos',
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
      other: 'Registos de peso',
      one: 'Registo de peso',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dias de água',
      one: 'Dia de água',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Ainda não importados';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted passos',
      one: '$formatted passo',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration de sono';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume de água';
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
      other: 'Importar $count dias',
      one: 'Importar $count dia',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'A importar: $done de $total dias';
  }

  @override
  String get healthDataStop => 'Parar';

  @override
  String get healthDataStopping => 'A parar…';

  @override
  String get healthDataUpToDate => 'Atualizado';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Última importação: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'A última importação não terminou';

  @override
  String get healthDataNoneFound =>
      'Não foram encontrados dados de saúde nestes dias.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'O acesso do Endurain pode estar desativado. O iOS não o indica às aplicações.';

  @override
  String get healthDataHowToChangeIos =>
      'Abra a app Saúde, toque na sua imagem de perfil, depois em Apps e Serviços, e selecione Endurain. Ative os dados que quer importar.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Sem permissão no Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'O Health Connect só partilha dias mais antigos se permitir \"Aceder a dados anteriores\".';

  @override
  String get healthDataHistoryLimitIos =>
      'Os dias mais antigos não são mostrados porque o Endurain só pode ler o seu histórico recente do Saúde. Para os importar, abra a app Saúde, toque na sua imagem de perfil, depois em Apps e Serviços, selecione Endurain e permita a leitura de todo o histórico.';

  @override
  String healthDataServerLimit(String date) {
    return 'O seu servidor aceita dados de saúde a partir de $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dias desde $date. A importação abrange todo o período.';
  }

  @override
  String get healthDataImportedEmpty => 'Ainda não foi importado nada.';

  @override
  String get healthDataInstallDescription =>
      'A importação de dados de saúde precisa do Health Connect. Instale-o ou atualize-o para continuar.';

  @override
  String get healthDataSignInTitle => 'Inicie sessão novamente para importar';

  @override
  String get healthDataSignInMessage =>
      'O seu servidor precisa de saber que aplicação envia estes dados. Iniciou sessão antes de o Endurain o indicar.';

  @override
  String get healthDataSignInKeepsData =>
      'As suas gravações e definições ficam neste telemóvel.';

  @override
  String get healthDataSignInButton => 'Iniciar sessão novamente';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from a $to';
  }

  @override
  String get healthDataSkinTemperatureChange =>
      'Variação da temperatura da pele';
}
