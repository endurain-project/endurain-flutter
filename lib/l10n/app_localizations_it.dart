// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get error => 'Errore';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Annulla';

  @override
  String get save => 'Salva';

  @override
  String get back => 'Indietro';

  @override
  String get requiredField => 'Questo campo è obbligatorio';

  @override
  String get invalidUrl => 'Inserisci un URL valido';

  @override
  String get errorActivityUploadFailed => 'Impossibile caricare l\'attività';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Impossibile caricare l\'attività: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Il formato del file non è supportato';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Il file è danneggiato o non è stato possibile leggerlo';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Nessuna attività trovata nel file';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Si è verificato un errore durante l\'importazione dell\'attività. Riprova.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Il fornitore di attività non è al momento disponibile. Riprova più tardi.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Il caricamento delle attività non è ancora configurato';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Impossibile eliminare il file temporaneo dell\'attività';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Impossibile preparare il file di caricamento dell\'attività';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Impossibile trovare questa attività locale';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Impossibile eliminare l\'attività locale';

  @override
  String get errorLocalDataDeleteFailed =>
      'Disconnessione effettuata, ma non è stato possibile eliminare alcuni dati locali';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Termina o scarta la registrazione in corso prima di eliminare i dati locali';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Questi dati sono stati salvati da una versione più recente di Endurain. Aggiorna l\'app per aprirli.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Questo account è già in fase di eliminazione';

  @override
  String get errorAccountDeletionFailed =>
      'Impossibile eliminare l\'account. Riprova';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Sei l\'unico amministratore di questo server. Nomina amministratore un altro utente prima di eliminare il tuo account';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Impossibile caricare i dettagli del tuo account. Riprova';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'La password o il codice non è corretto';

  @override
  String get errorActivityLocalGpxMissing =>
      'Il file dell\'attività locale non è disponibile';

  @override
  String get errorActivityLocalLoadFailed =>
      'Impossibile caricare le attività locali';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Impossibile salvare questa attività';

  @override
  String get errorActivityLocalSaveFailed =>
      'Impossibile salvare l\'attività localmente';

  @override
  String get errorFetchProvidersFailed =>
      'Impossibile caricare i provider di accesso';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Impossibile caricare i provider di accesso: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Impossibile caricare le impostazioni del server';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Impossibile caricare le impostazioni del server: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Impossibile convertire l\'allenamento in un file di attività';

  @override
  String get errorHealthImportFailed => 'Impossibile importare l\'allenamento';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Impossibile importare l\'allenamento: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'L\'accesso ai dati sanitari è stato negato';

  @override
  String get errorHealthUnavailable =>
      'I dati sulla salute non sono disponibili su questo dispositivo';

  @override
  String get errorHealthReadFailed => 'Impossibile leggere i dati sanitari';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Impossibile caricare i tuoi dati sulla salute. Riprova.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Impossibile salvare la modifica. Riprova.';

  @override
  String get errorHealthEntryChanged =>
      'Nel frattempo è stato modificato altrove. Controlla e salva di nuovo.';

  @override
  String get errorHealthEntryExists =>
      'Hai già una tua voce per questo giorno. Salva di nuovo per modificarla.';

  @override
  String get errorHealthEntryInvalid =>
      'Il server non ha accettato questi valori. Controllali e riprova.';

  @override
  String get errorHealthFastOverlaps =>
      'Questo digiuno si sovrappone a un altro, oppure un altro digiuno è ancora in corso.';

  @override
  String get errorHealthSaveFailed =>
      'Impossibile salvare l\'allenamento in Salute';

  @override
  String get errorLoginError => 'Impossibile accedere';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Impossibile accedere: $details';
  }

  @override
  String get errorLoginFailed => 'Accesso non riuscito';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Accesso non riuscito: $details';
  }

  @override
  String get errorMfaVerificationError =>
      'Impossibile verificare il codice MFA';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Impossibile verificare il codice MFA: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Verifica MFA non riuscita';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Verifica MFA non riuscita: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Nessun ID di sessione ricevuto dal server';

  @override
  String get errorMfaSessionMissing =>
      'La tua sessione di accesso è andata persa. Effettua di nuovo l\'accesso.';

  @override
  String get errorSsoCallbackFailed =>
      'Non è stato possibile completare l\'accesso singolo. Riprova.';

  @override
  String get errorNotAuthenticated => 'Non hai effettuato l\'accesso';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Verificatore di accesso non trovato. Riavvia l\'accesso.';

  @override
  String get errorServerUrlNotConfigured =>
      'L\'URL del server non è configurato';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Questo server richiede una connessione sicura (HTTPS)';

  @override
  String get errorSessionExpired =>
      'La tua sessione è scaduta. Effettua di nuovo l\'accesso.';

  @override
  String get errorSsoTokenExchangeError =>
      'Impossibile completare l\'accesso SSO';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Impossibile completare l\'accesso SSO: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Scambio di token non riuscito';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Scambio di token non riuscito: $details';
  }

  @override
  String get errorRequestTimeout =>
      'La richiesta è scaduta. Controlla la connessione e riprova.';

  @override
  String get errorNetworkUnavailable =>
      'Impossibile raggiungere il server. Controlla la connessione e l\'indirizzo del server';

  @override
  String get errorSecureConnectionFailed =>
      'Impossibile stabilire una connessione sicura con il server. Controlla che il suo certificato sia valido e attendibile per questo dispositivo e che la data e l\'ora del dispositivo siano corrette.';

  @override
  String get errorServerUpgradeInProgress =>
      'Il server è in fase di aggiornamento. Riprova più tardi.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Questo server usa una versione precedente di Endurain. L\'app richiede Endurain $minimumVersion o successiva.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Impossibile eliminare dall\'archivio sicuro. L\'archivio del dispositivo potrebbe non essere disponibile.';

  @override
  String get errorSecureStorageReadFailed =>
      'Impossibile leggere dall\'archivio sicuro. L\'archivio del dispositivo potrebbe non essere disponibile.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Impossibile scrivere nell\'archivio sicuro. L\'archivio del dispositivo potrebbe non essere disponibile.';

  @override
  String get errorSettingSaveFailed =>
      'Impossibile salvare questa impostazione';

  @override
  String get errorUnexpectedResponseFormat =>
      'Il server ha restituito una risposta imprevista';

  @override
  String get errorUnsupportedHttpMethod => 'Metodo HTTP non supportato';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Metodo HTTP non supportato: $details';
  }

  @override
  String get errorSignUpFailed => 'Impossibile creare l\'account';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Impossibile creare l\'account: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Impossibile inviare di nuovo l\'email di verifica. Riprova più tardi.';

  @override
  String get errorSignUpUsernameTaken => 'Questo nome utente è già in uso';

  @override
  String get errorSignUpDisabled => 'Questo server non accetta nuovi account';

  @override
  String get errorSignUpStepUnsupported =>
      'Il server ha risposto alla registrazione con un passaggio che questa versione dell\'app non supporta. Aggiorna l\'app e riprova.';

  @override
  String get errorLoginInvalidCredentials =>
      'Nome utente o password errati. Se ti sei registrato da poco, il tuo account potrebbe essere ancora in attesa della verifica dell\'email o dell\'approvazione di un amministratore.';

  @override
  String get loginTitle => 'Accesso';

  @override
  String get login => 'Accedi';

  @override
  String get logout => 'Esci';

  @override
  String get logoutConfirmTitle => 'Esci';

  @override
  String get logoutConfirmMessage => 'Vuoi davvero uscire?';

  @override
  String get legacyDataTitle =>
      'Attività di prima dell\'aggiornamento del server';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Su questo dispositivo ci sono attività salvate per un account di questo server da prima del suo aggiornamento. Sono tue, $username? Se sì, quelle ancora in attesa verranno caricate sul tuo account.';
  }

  @override
  String get legacyDataMessage =>
      'Su questo dispositivo ci sono attività salvate per un account di questo server da prima del suo aggiornamento. Appartengono all\'account con cui hai appena effettuato l\'accesso? Se sì, quelle ancora in attesa verranno caricate lì.';

  @override
  String get legacyDataConfirm => 'Sono mie';

  @override
  String get legacyDataDecline => 'Non sono mie';

  @override
  String get errorActivityUploadLimit =>
      'Il server ha troppi tuoi caricamenti in corso. L\'app riproverà più tardi.';

  @override
  String get errorPasswordChangeFailed => 'Impossibile cambiare la password';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Impossibile cambiare la password: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Questo server ha richiesto un passaggio di accesso che questa versione dell\'app non supporta. Aggiorna l\'app e riprova.';

  @override
  String get errorSsoEmailMissing =>
      'Il tuo provider di identità non ha condiviso un indirizzo email, necessario per creare il tuo account.';

  @override
  String get errorSsoEmailUnverified =>
      'Il tuo provider di identità non ha verificato il tuo indirizzo email. Verificalo lì e riprova.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Nessun account corrisponde a questo accesso e questo server non crea account automaticamente. Chiedi al tuo amministratore.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Un account usa già questo indirizzo email, ma questo provider non può accedervi. Accedi in un altro modo o chiedi al tuo amministratore.';

  @override
  String get errorSsoApprovalPending =>
      'Il tuo account è in attesa dell\'approvazione di un amministratore.';

  @override
  String get errorSsoAccountDisabled =>
      'Questo account è disattivato. Contatta il tuo amministratore.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Questo server non consente l\'accesso singolo da questa app. Chiedi al tuo amministratore di aggiungere com.endurain.endurain:/auth/sso/callback a ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Il tuo amministratore richiede la verifica in due passaggi. Configurala nell\'app web di Endurain e riprova.';

  @override
  String get errorActivityFileTooLarge =>
      'Il file dell\'attività è troppo grande per questo server';

  @override
  String get errorActivityUnsupportedFileType =>
      'Questo server non accetta questo tipo di file di attività';

  @override
  String get errorTooManyRequests =>
      'Troppi tentativi. Attendi un momento e riprova.';

  @override
  String get passwordChangeTitle => 'Scegli una nuova password';

  @override
  String get passwordChangeMessage =>
      'Un amministratore ha impostato la tua password. Scegline una nuova per completare l\'accesso.';

  @override
  String get newPassword => 'Nuova password';

  @override
  String get confirmNewPassword => 'Conferma la nuova password';

  @override
  String get passwordsDoNotMatch => 'Le password non corrispondono';

  @override
  String get changePassword => 'Cambia password';

  @override
  String get logoutServerFailedWarning =>
      'Impossibile uscire dal server, ma disconnessione locale effettuata';

  @override
  String get logoutAndDeleteLocalData => 'Esci ed elimina i dati locali';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Le attività, i percorsi, le importazioni dei dati sanitari e le sessioni dell\'orologio salvati su questo dispositivo verranno eliminati, comprese le attività non ancora caricate. L\'operazione non può essere annullata.';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountWarning =>
      'Questa azione elimina definitivamente il tuo account Endurain e tutto ciò che il server conserva: attività, dati sanitari, attrezzatura e impostazioni. Vengono eliminate anche le attività e le importazioni sanitarie salvate su questo dispositivo.';

  @override
  String get deleteAccountInWebApp =>
      'Il tuo account accede tramite un provider di identità, quindi l\'eliminazione si conferma con un nuovo accesso nell\'app web di Endurain. Apri l\'app web ed elimina l\'account nelle sue impostazioni di sicurezza. Poi usa qui «Esci ed elimina i dati locali» per rimuovere ciò che questo dispositivo conserva.';

  @override
  String get deleteAccountOpenWebApp => 'Apri l\'app web';

  @override
  String get deleteAccountConfirmTitle => 'Eliminare il tuo account?';

  @override
  String get deleteAccountConfirmMessage =>
      'Il tuo account e tutti i suoi dati verranno eliminati definitivamente. Questa azione non può essere annullata.';

  @override
  String get deleteAccountDone => 'Il tuo account è stato eliminato.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Impossibile aprire l\'accesso SSO nel browser di sistema';

  @override
  String ssoSignInWith(String provider) {
    return 'Accedi con $provider';
  }

  @override
  String get ssoOrDivider => 'OPPURE';

  @override
  String get next => 'Avanti';

  @override
  String get username => 'Nome utente';

  @override
  String get usernameHint => 'Inserisci il tuo nome utente';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Inserisci la tua password';

  @override
  String get showPassword => 'Mostra password';

  @override
  String get mfaTitle => 'Autenticazione a due fattori';

  @override
  String get mfaCode => 'Codice MFA';

  @override
  String get mfaCodeHint => 'Inserisci il codice a 6 cifre';

  @override
  String get mfaCodeRequired => 'Inserisci il codice MFA';

  @override
  String get mfaBackupCode => 'Codice di backup';

  @override
  String get mfaBackupCodeHint =>
      'Inserisci uno dei tuoi codici di backup di 8 caratteri';

  @override
  String get mfaUseBackupCode => 'Usa un codice di backup';

  @override
  String get mfaUseAuthenticatorCode =>
      'Usa un codice dell\'app di autenticazione';

  @override
  String get verify => 'Verifica';

  @override
  String get signUpLink => 'Non hai un account? Registrati';

  @override
  String get signUpCreateAccount => 'Crea account';

  @override
  String get signUpName => 'Nome';

  @override
  String get signUpEmail => 'Email';

  @override
  String get signUpConfirmPassword => 'Conferma password';

  @override
  String get signUpPasswordFromEmail =>
      'Sceglierai la password dal link che ti invieremo via email.';

  @override
  String get signUpInvalidUsername =>
      'Usa solo le lettere a–z senza accenti, numeri, punti, trattini e trattini bassi';

  @override
  String get signUpInvalidEmail => 'Inserisci un indirizzo email valido';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Usa almeno $min caratteri';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Controlla la tua email. Apri il link che abbiamo inviato a $email per verificare l\'indirizzo e scegliere la password.';
  }

  @override
  String get signUpAwaitApproval =>
      'Il tuo account è stato creato. Un amministratore deve approvarlo prima che tu possa accedere.';

  @override
  String get signUpReady => 'Il tuo account è stato creato. Ora puoi accedere.';

  @override
  String get signUpBackToLogin => 'Torna all\'accesso';

  @override
  String get signUpResendVerification => 'Invia di nuovo l\'email di verifica';

  @override
  String get signUpResendSent =>
      'Se questo indirizzo è in attesa di verifica, una nuova email è in arrivo.';

  @override
  String get activityDiscard => 'Elimina';

  @override
  String get activityDiscardConfirmMessage =>
      'Questo eliminerà i punti registrati di questa attività.';

  @override
  String get activityDiscardConfirmTitle => 'Eliminare l\'attività?';

  @override
  String get activityLocationPermissionDenied =>
      'L\'autorizzazione alla posizione è necessaria per registrare un\'attività.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'L\'autorizzazione alla posizione è bloccata. Apri le impostazioni per consentire l\'accesso alla posizione.';

  @override
  String get activityLocationPrecisionRequired =>
      'La registrazione richiede la posizione esatta. Apri le impostazioni per consentire la posizione esatta.';

  @override
  String get activityLocationServiceDisabled =>
      'I servizi di localizzazione sono disattivati.';

  @override
  String get activityLocationStreamFailed =>
      'Gli aggiornamenti della posizione si sono interrotti in modo imprevisto.';

  @override
  String get activityGpxGenerationFailed =>
      'Impossibile creare il file GPX dell\'attività.';

  @override
  String get activityLocalSaveFailed =>
      'Impossibile salvare questa attività su questo dispositivo.';

  @override
  String get activityOpenSettings => 'Apri impostazioni';

  @override
  String get activityPause => 'Pausa';

  @override
  String get activityRecordingEmpty => 'Nessun punto GPS registrato.';

  @override
  String get activityRecordingFailed => 'Registrazione non riuscita.';

  @override
  String get activityResume => 'Riprendi';

  @override
  String get activityRetryUpload => 'Riprova caricamento';

  @override
  String get activityDone => 'Fatto';

  @override
  String get activityViewHistory => 'Visualizza cronologia';

  @override
  String get activityDeleteLocal => 'Elimina copia locale';

  @override
  String get activityExportFile => 'Condividi file dell\'attività';

  @override
  String get activityExportFileSubject => 'Attività Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => 'Eliminare l\'attività locale?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Questo rimuove il record dell\'attività locale e il file dell\'attività da questo dispositivo.';

  @override
  String get activityStart => 'Avvia';

  @override
  String get activityTrackingNotificationTitle =>
      'Registrazione dell\'attività';

  @override
  String get activityTrackingNotificationText =>
      'Endurain sta tracciando la tua posizione per registrare questa attività.';

  @override
  String get activityStatDistance => 'Distanza';

  @override
  String get activityStatDuration => 'Tempo';

  @override
  String get activityStatElapsedTime => 'Tempo trascorso';

  @override
  String get activityStatSpeed => 'Velocità';

  @override
  String get activityStatPace => 'Ritmo';

  @override
  String get activityStatMaxSpeed => 'Velocità massima';

  @override
  String get activityStatElevationGain => 'Dislivello positivo';

  @override
  String get activityStatHeartRate => 'Frequenza cardiaca';

  @override
  String get activityStatAvgHeartRate => 'Freq. cardiaca media';

  @override
  String get activityStatPower => 'Potenza';

  @override
  String get activityStatAvgPower => 'Potenza media';

  @override
  String get activityStatCadence => 'Cadenza';

  @override
  String get activityStatAvgCadence => 'Cadenza media';

  @override
  String get activityStop => 'Ferma';

  @override
  String get activityStopAndSave => 'Ferma e salva';

  @override
  String get activityStopConfirmMessage =>
      'Scegli se conservare questa registrazione o eliminarla.';

  @override
  String get activityStopConfirmTitle => 'Terminare l\'attività?';

  @override
  String get activityStopping => 'Arresto in corso';

  @override
  String get activityTypeHike => 'Escursione';

  @override
  String get activityTypeLabel => 'Tipo di attività';

  @override
  String get activityTypeOther => 'Altro';

  @override
  String get activityTypeRide => 'Bici';

  @override
  String get activityTypeRun => 'Corsa';

  @override
  String get activityTypeWalk => 'Camminata';

  @override
  String get activityTypeTrailRun => 'Trail running';

  @override
  String get activityTypeTrackRun => 'Corsa su pista';

  @override
  String get activityTypeGravelRide => 'Gravel';

  @override
  String get activityTypeMtbRide => 'Mountain bike';

  @override
  String get activityTypeCommutingRide => 'Bici per spostamenti';

  @override
  String get activityTypeEbikeRide => 'E-bike';

  @override
  String get activityTypeEbikeMountainRide => 'E-mountain bike';

  @override
  String get activityTypeSnowShoeing => 'Ciaspolate';

  @override
  String get activityTypeSailing => 'Vela';

  @override
  String get activityTypeRowing => 'Canottaggio';

  @override
  String get activityTypeKayaking => 'Kayak';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddle';

  @override
  String get activityTypeSurf => 'Surf';

  @override
  String get activityTypeWindsurf => 'Windsurf';

  @override
  String get activityTypeOpenWaterSwimming => 'Nuoto in acque libere';

  @override
  String get activityTypeAlpineSki => 'Sci alpino';

  @override
  String get activityTypeNordicSki => 'Sci di fondo';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Pattinaggio su ghiaccio';

  @override
  String get activityTypeInlineSkating => 'Pattinaggio in linea';

  @override
  String get activityTypeGroupRunning => 'Corsa';

  @override
  String get activityTypeGroupCycling => 'Ciclismo';

  @override
  String get activityTypeGroupWalking => 'Camminata ed escursioni';

  @override
  String get activityTypeGroupWater => 'Sport acquatici';

  @override
  String get activityTypeGroupWinter => 'Sport invernali';

  @override
  String get activityTypeMore => 'Altre attività';

  @override
  String get activityUploadFailed => 'Caricamento non riuscito';

  @override
  String get activityUploadCleanupFailed => 'Caricato, ma pulizia non riuscita';

  @override
  String get activityUploadReady => 'Pronto per il caricamento';

  @override
  String get activityUploadAwaitingSignIn =>
      'Salvata su questo dispositivo. Verrà caricata dopo l\'accesso.';

  @override
  String get activityUploaded => 'Caricato';

  @override
  String get activityUploading => 'Caricamento in corso';

  @override
  String get activityUploadStatusPending => 'In attesa';

  @override
  String get activityUploadStatusUploaded => 'Caricato';

  @override
  String get activityUploadStatusFailed => 'Non riuscito';

  @override
  String get activityHistoryTitle => 'Cronologia attività';

  @override
  String get activityHistorySettingsSubtitle =>
      'Attività completate salvate su questo dispositivo';

  @override
  String get activityRetainUploadedFiles =>
      'Conserva i file delle attività caricati';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Salva i file delle attività completati nell\'archivio privato dell\'app dopo il caricamento.';

  @override
  String get activityAutoPauseTitle => 'Pausa automatica';

  @override
  String get activityAutoPauseSubtitle =>
      'Mette in pausa automaticamente quando smetti di muoverti';

  @override
  String get activityAutoPauseToggleLabel => 'Pausa automatica';

  @override
  String get activityAutoPauseToggleDescription =>
      'Mette in pausa la registrazione quando smetti di muoverti e la riprende non appena ricominci a muoverti.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Scegli per quanto tempo senza movimento attendere prima di mettere in pausa.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Anche l\'app per Wear OS usa questa impostazione. Si mette in pausa appena ti fermi, senza il ritardo. La pausa automatica funziona solo per le attività supportate dall\'orologio. Un allenamento già in corso sull\'orologio mantiene l\'impostazione con cui è iniziato.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Anche l\'app per Apple Watch usa queste impostazioni. Un allenamento già in corso sull\'orologio mantiene l\'impostazione con cui è iniziato.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds secondi';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Frequenza cardiaca da Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Registra la frequenza cardiaca da dispositivi come AirPods Pro 3. L\'avvio di una registrazione termina quindi l\'allenamento in corso in un\'altra app. Non usata mentre è collegato un sensore di frequenza cardiaca Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Usare la frequenza cardiaca da Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Così viene registrata la frequenza cardiaca da dispositivi come AirPods Pro 3. iOS lo consente solo mentre in Endurain è in corso un allenamento, il che termina qualsiasi allenamento in corso in un\'altra app. Puoi cambiare questa scelta in Impostazioni > Sensori.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Usa';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Non usare';

  @override
  String get activityAutoPausedIndicator => 'In pausa automatica';

  @override
  String get activityPausedIndicator => 'In pausa';

  @override
  String get activityLiveActivityStale =>
      'Apri Endurain per continuare la registrazione';

  @override
  String get startCountdownSettingsTitle => 'Conto alla rovescia di partenza';

  @override
  String get startCountdownSettingsSubtitle =>
      'Conto alla rovescia prima di registrare';

  @override
  String get startCountdownToggleLabel =>
      'Conto alla rovescia prima di iniziare';

  @override
  String get startCountdownToggleDescription =>
      'Ti dà il tempo di mettere via il telefono prima che inizi la registrazione.';

  @override
  String get startCountdownDurationHelperText =>
      'Scegli quanto dura il conto alla rovescia.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds secondi';
  }

  @override
  String get startCountdownVoiceLabel => 'Pronuncia il conto alla rovescia';

  @override
  String get startCountdownVoiceDescription =>
      'Legge ad alta voce gli ultimi secondi e annuncia quando la registrazione è iniziata.';

  @override
  String get activityStartCountdownTitle => 'La registrazione inizia tra';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Secondi rimanenti: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Inizia ora';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Registrazione avviata';

  @override
  String get audioAnnouncementsAutoPaused => 'Registrazione in pausa';

  @override
  String get audioAnnouncementsAutoResumed => 'Registrazione ripresa';

  @override
  String get activityHistoryEmpty =>
      'Nessuna attività completata salvata su questo dispositivo.';

  @override
  String get activityHistoryLoadFailed =>
      'Impossibile caricare le attività locali.';

  @override
  String get activityHistoryRefresh => 'Aggiorna';

  @override
  String get activityHistoryLocalActivities => 'Attività locali';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Durata: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distanza: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Caricamento: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Carica altro';

  @override
  String get activityHistoryDetailsTitle => 'Dettagli attività';

  @override
  String get activityHistoryDetailsMissing =>
      'Questa attività locale non è più disponibile.';

  @override
  String get activityHistorySummary => 'Riepilogo';

  @override
  String get activityHistoryActions => 'Azioni';

  @override
  String get activityHistoryType => 'Tipo';

  @override
  String get activityHistoryStartedAt => 'Inizio';

  @override
  String get activityHistoryEndedAt => 'Fine';

  @override
  String get activityHistoryDurationLabel => 'Durata';

  @override
  String get activityHistoryDistanceLabel => 'Distanza';

  @override
  String get activityHistoryAverageSpeed => 'Velocità media';

  @override
  String get activityHistoryPointCount => 'Punti GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Caricamento';

  @override
  String get activityHistoryFileStatus => 'File dell\'attività';

  @override
  String get activityRouteMapSemanticsLabel =>
      'Mappa del percorso dell\'attività';

  @override
  String get activityHistoryFileAvailable => 'Salvato su questo dispositivo';

  @override
  String get activityHistoryFileMissing =>
      'Non disponibile su questo dispositivo';

  @override
  String get recordTab => 'Registra';

  @override
  String get myLocation => 'La mia posizione';

  @override
  String get mapSemanticsLabel =>
      'Mappa della tua posizione e del percorso registrato';

  @override
  String get settingsTab => 'Impostazioni';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® è un marchio registrato di João Vitória Silva';

  @override
  String get settingsScreen => 'Impostazioni';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsSectionGeneral => 'Generali';

  @override
  String get settingsSectionRecording => 'Registrazione';

  @override
  String get settingsSectionDevices => 'Dispositivi e integrazioni';

  @override
  String get settingsSectionData => 'Dati';

  @override
  String get settingsSectionPrivacySupport => 'Privacy e supporto';

  @override
  String get deviceAccessTitle => 'Accesso al dispositivo';

  @override
  String get deviceAccessSubtitle =>
      'Gestisci la posizione e l\'accesso ai dati sanitari';

  @override
  String get deviceAccessLocationSection => 'Posizione';

  @override
  String get deviceAccessHealthSection => 'Dati sanitari';

  @override
  String get deviceAccessLocationTitle => 'Accesso alla posizione';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Accesso al Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Consentito';

  @override
  String get deviceAccessBluetoothOff => 'Il Bluetooth è disattivato';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Bloccato nelle impostazioni di sistema';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Non consentito';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Non disponibile su questo dispositivo';

  @override
  String get deviceAccessChecking => 'Verifica dell\'accesso…';

  @override
  String get deviceAccessLocationServicesOff =>
      'I servizi di localizzazione sono disattivati';

  @override
  String get deviceAccessLocationAlways => 'Sempre consentito';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Consentito durante l\'utilizzo dell\'app';

  @override
  String get deviceAccessLocationApproximate =>
      'Consentito, solo posizione approssimativa';

  @override
  String get deviceAccessLocationBlocked =>
      'Bloccato nelle impostazioni di sistema';

  @override
  String get deviceAccessLocationNotAllowed => 'Non consentito';

  @override
  String get deviceAccessHealthUnavailable =>
      'Non disponibile su questo dispositivo';

  @override
  String get deviceAccessHealthRequired => 'È richiesto Health Connect';

  @override
  String get deviceAccessHealthSetUp => 'Accesso ai dati sanitari configurato';

  @override
  String get deviceAccessHealthNeedsAttention =>
      'L\'accesso richiede attenzione';

  @override
  String get deviceAccessHealthNotAllowed => 'Non consentito';

  @override
  String get language => 'Lingua';

  @override
  String get languageSystemDefault => 'Predefinita del sistema';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Accedi';

  @override
  String get signInConnectServerSubtitle =>
      'Registra offline ora e sincronizza le tue attività più tardi';

  @override
  String get serverSettingsTitle => 'Impostazioni del server';

  @override
  String connectedToServer(String server) {
    return 'Connesso a $server';
  }

  @override
  String get loggedIn => 'Connesso';

  @override
  String get serverNotSecure => 'Non sicuro (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Il tuo server Endurain deve essere aggiornato alla versione $minimumVersion o successiva. Fino ad allora, le attività restano su questo telefono e verranno caricate dopo l\'aggiornamento.';
  }

  @override
  String get serverSignInHintBanner =>
      'Le attività vengono salvate su questo telefono. Accedi al tuo server Endurain per caricarle.';

  @override
  String get serverSignInHintDismiss => 'Nascondi';

  @override
  String get notConfigured => 'Non configurato';

  @override
  String get notLoggedIn => 'Non connesso';

  @override
  String get serverUrl => 'URL del server';

  @override
  String get serverProtocol => 'Protocollo';

  @override
  String get serverUrlHint => 'esempio.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Accesso a $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Connessione non sicura';

  @override
  String get warnHttpServerUrlMessage =>
      'Questo URL del server usa HTTP non cifrato. Le tue credenziali e i tuoi dati saranno trasmessi senza crittografia. Continua solo se comprendi e accetti il rischio.';

  @override
  String get warnHttpServerUrlConfirm => 'Continua comunque';

  @override
  String get tileServerUrl => 'URL del server dei tasselli della mappa';

  @override
  String get mapTilesSettingsTitle => 'Tasselli della mappa';

  @override
  String get mapTilesSettingsSubtitle =>
      'Server dei tasselli usato per disegnare le mappe';

  @override
  String get mapTilesSettingsNote =>
      'Vale finché sei connesso a questo server. Accedendo di nuovo viene sostituita dall\'impostazione dei tasselli del tuo server, se presente.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Impossibile caricare l\'impostazione dei tasselli della mappa.';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle =>
      'Host del server dei tasselli diverso';

  @override
  String get tileServerHostWarningMessage =>
      'L\'host del server dei tasselli è diverso dall\'host del tuo server Endurain. I tasselli saranno caricati da un server di terze parti. Vuoi continuare?';

  @override
  String get savedSuccessfully => 'Impostazioni salvate correttamente';

  @override
  String get diagnostics => 'Diagnostica';

  @override
  String get diagnosticsSubtitle => 'Contesto locale degli arresti anomali';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get privacyPolicySubtitle => 'Come Endurain gestisce i tuoi dati';

  @override
  String get openLinkFailed => 'Impossibile aprire il collegamento';

  @override
  String get diagnosticsTitle => 'Diagnostica';

  @override
  String get diagnosticsCollection => 'Raccolta';

  @override
  String get diagnosticsEnable => 'Raccogli diagnostica';

  @override
  String get diagnosticsEnableSubtitle =>
      'Memorizza gli eventi e gli errori recenti dell\'app su questo dispositivo';

  @override
  String get diagnosticsDisabled =>
      'La raccolta della diagnostica è disattivata. Attivala per iniziare a registrare eventi ed errori dell\'app su questo dispositivo.';

  @override
  String get diagnosticsEmpty => 'Nessun dato diagnostico ancora acquisito.';

  @override
  String get diagnosticsCopy => 'Copia';

  @override
  String get diagnosticsCopied => 'Diagnostica copiata';

  @override
  String get diagnosticsClear => 'Cancella';

  @override
  String get diagnosticsCleared => 'Diagnostica cancellata';

  @override
  String get diagnosticsSummary => 'Riepilogo';

  @override
  String get diagnosticsLastUpdated => 'Ultimo aggiornamento';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Eventi: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Errori: $count';
  }

  @override
  String get diagnosticsEvents => 'Eventi';

  @override
  String get diagnosticsNoEvents => 'Nessun evento acquisito';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Evento: $event';
  }

  @override
  String get diagnosticsErrors => 'Errori';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Errore: $type';
  }

  @override
  String get diagnosticsActions => 'Azioni';

  @override
  String get diagnosticsRawReport => 'Report non elaborato';

  @override
  String get healthSyncSettingsTitle => 'Sincronizzazione dati sanitari';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importa allenamenti dalla tua piattaforma per la salute';

  @override
  String get healthSyncScreenTitle => 'Sincronizzazione dati sanitari';

  @override
  String get healthAccessScreenTitle => 'Accesso ai dati sanitari';

  @override
  String get healthAccessSettingsSubtitle =>
      'Salva le registrazioni e importa gli allenamenti';

  @override
  String get healthAccessSaveSection => 'Salvataggio';

  @override
  String get healthAccessImportSection => 'Importazione';

  @override
  String get healthAccessImportSignedOut =>
      'Accedi a un server Endurain per importare gli allenamenti.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS non dice alle app se possono leggere i dati di Salute. Se durante l\'importazione mancano allenamenti, controlla l\'accesso in lettura di Endurain nell\'app Salute.';

  @override
  String get healthAccessHowToChange => 'Come modificare l\'accesso';

  @override
  String get healthAccessHowToChangeIos =>
      'Apri l\'app Salute, tocca la tua immagine del profilo, poi App e servizi, e seleziona Endurain. Attiva ciò che Endurain può condividere per salvare le tue registrazioni e ciò che può leggere per importare i tuoi allenamenti.';

  @override
  String get healthAccessAllow => 'Consenti accesso';

  @override
  String get healthAccessWorkouts => 'Allenamenti';

  @override
  String get healthAccessWorkoutRoutes => 'Percorsi di allenamento';

  @override
  String get healthAccessHeartRate => 'Frequenza cardiaca';

  @override
  String get healthAccessDistance => 'Distanza';

  @override
  String get healthAccessEnergy => 'Energia bruciata';

  @override
  String get healthAccessAllowed => 'Consentito';

  @override
  String get healthAccessNeedsAttention => 'Richiede attenzione';

  @override
  String get healthAccessManagedBySystem =>
      'Gestito nelle impostazioni di sistema';

  @override
  String get healthAccessBlockedTitle =>
      'Consenti l\'accesso in Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect smette di chiedere dopo che l\'accesso è stato negato due volte. Apri Health Connect per consentire a Endurain di salvare e leggere allenamenti, percorsi, distanza e frequenza cardiaca.';

  @override
  String get healthAccessOpenHealthConnect => 'Apri Health Connect';

  @override
  String get healthSyncAuthorize => 'Avvia l\'importazione';

  @override
  String get healthSyncInstallProvider => 'Installa Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Per sincronizzare gli allenamenti è necessario Health Connect. Installalo per continuare.';

  @override
  String get healthSyncUnsupported =>
      'La sincronizzazione dei dati sanitari non è disponibile su questo dispositivo.';

  @override
  String get healthSyncSelectAll => 'Seleziona tutto';

  @override
  String get healthSyncClearSelection => 'Deseleziona';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importa selezionati ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count allenamenti importati.',
      one: '$count allenamento importato.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Nessun percorso GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Serve l\'accesso al percorso';

  @override
  String get healthSyncEmptyState =>
      'Nessun allenamento trovato nell\'intervallo selezionato.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Se manca un allenamento, controlla nell\'app Salute che Endurain sia autorizzato a leggere gli allenamenti. iOS non avvisa Endurain quando questo accesso è disattivato.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Alcuni allenamenti non possono essere importati finché non viene concesso l\'accesso al percorso di allenamento. Apri Health Connect → Autorizzazioni e consenti percorsi di allenamento per Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Gli allenamenti all\'aperto senza percorso GPS vengono caricati senza mappa. Se l\'app Salute mostra un percorso per uno di essi, nell\'app Salute apri il tuo profilo, quindi App e servizi, seleziona Endurain e attiva Percorsi di allenamento.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Alcuni allenamenti meno recenti potrebbero mancare. Se non consenti «Accesso ai dati passati», Health Connect condivide solo gli allenamenti a partire da 30 giorni prima della prima volta in cui hai dato accesso a Endurain.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Gli allenamenti meno recenti non vengono mostrati perché Endurain può leggere solo la tua cronologia recente di Salute. Per importarli, apri l\'app Salute, tocca la tua immagine del profilo, poi App e servizi, seleziona Endurain e consentigli di leggere tutta la cronologia.';

  @override
  String get healthSyncReviewAccess => 'Controlla l\'accesso';

  @override
  String get healthSyncAutoSyncTitle => 'Importa automaticamente';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Nuovi allenamenti, all\'apertura dell\'app e, se consentito, in background.';

  @override
  String get healthSyncStopImporting => 'Interrompi importazione';

  @override
  String get healthSyncStopImportingTitle =>
      'Interrompere l\'importazione degli allenamenti?';

  @override
  String get healthSyncStopImportingMessage =>
      'L\'importazione automatica si disattiva e questo telefono dimentica quali allenamenti ha importato per questo server. Le attività importate restano nella tua cronologia ed Endurain mantiene l\'accesso ai dati sanitari.';

  @override
  String get healthSyncBadgeNonImportable => 'Non importabile';

  @override
  String get healthSaveToggleLabel => 'Salva registrazioni';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Ogni allenamento registrato su questo iPhone viene aggiunto ad Apple Health, con percorso, distanza e frequenza cardiaca. Apple Watch salva da solo i propri allenamenti.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Ogni allenamento registrato su questo telefono o sull\'orologio Wear OS viene aggiunto a Health Connect, con percorso, distanza e frequenza cardiaca.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain non è autorizzata a salvare allenamenti.';

  @override
  String get healthSyncViewAvailable => 'Disponibili';

  @override
  String get healthSyncViewImported => 'Importati';

  @override
  String get healthSyncDateRange => 'Periodo allenamenti';

  @override
  String get healthSyncRange30Days => 'Ultimi 30 giorni';

  @override
  String get healthSyncRange3Months => 'Ultimi 3 mesi';

  @override
  String get healthSyncRange6Months => 'Ultimi 6 mesi';

  @override
  String get healthSyncRangeYear => 'Ultimo anno';

  @override
  String get healthSyncRangeAll => 'Tutta la cronologia';

  @override
  String get healthSyncRangeCustom => 'Periodo personalizzato';

  @override
  String get healthSyncImportedEmpty =>
      'Nessun allenamento importato per questa connessione.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importato: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Ripristina';

  @override
  String get healthTab => 'Salute';

  @override
  String get healthGroupRecovery => 'Recupero';

  @override
  String get healthGroupBody => 'Corpo';

  @override
  String get healthGroupHabits => 'Abitudini quotidiane';

  @override
  String get healthMetricSleep => 'Sonno';

  @override
  String get healthMetricRestingHeartRate => 'Frequenza cardiaca a riposo';

  @override
  String get healthMetricOvernightHrv => 'HRV notturna';

  @override
  String get healthMetricSkinTemperature => 'Temperatura cutanea';

  @override
  String get healthMetricWeight => 'Peso';

  @override
  String get healthMetricSteps => 'Passi';

  @override
  String get healthMetricWater => 'Acqua';

  @override
  String get healthMetricFasting => 'Digiuno';

  @override
  String get healthMetricBowelMovements => 'Movimenti intestinali';

  @override
  String get healthFromBaseline => 'Rispetto al tuo valore abituale';

  @override
  String get healthNoDataToday => 'Nessun dato oggi';

  @override
  String get healthNoDataYet => 'Ancora nessun dato';

  @override
  String healthTarget(String value) {
    return 'Obiettivo: $value';
  }

  @override
  String get healthNoTarget => 'Nessun obiettivo';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent di $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Oggi';

  @override
  String get healthYesterday => 'Ieri';

  @override
  String healthCountToday(String count) {
    return '$count oggi';
  }

  @override
  String get healthLastFast => 'Ultimo digiuno';

  @override
  String get healthNotFasting => 'Nessun digiuno';

  @override
  String get healthRangeWeek => '7 gg';

  @override
  String get healthRangeMonth => '30 gg';

  @override
  String get healthRangeQuarter => '90 gg';

  @override
  String get healthRangeYear => 'Anno';

  @override
  String get healthRangeAll => 'Tutto';

  @override
  String healthAveragePerDay(String period) {
    return 'Media giornaliera, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Media, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Più recente, $day';
  }

  @override
  String get healthBestDay => 'Giorno migliore';

  @override
  String get healthBestWeek => 'Settimana migliore';

  @override
  String get healthBestMonth => 'Mese migliore';

  @override
  String get healthLongestNight => 'Notte più lunga';

  @override
  String get healthLowest => 'Minimo';

  @override
  String get healthHighest => 'Massimo';

  @override
  String get healthDaysOnTarget => 'Giorni in obiettivo';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count su $total';
  }

  @override
  String get healthWeightChange => 'Variazione';

  @override
  String get healthBodyFat => 'Grasso corporeo';

  @override
  String get healthDays => 'Giorni';

  @override
  String get healthNights => 'Notti';

  @override
  String get healthEntries => 'Voci';

  @override
  String get healthFasts => 'Digiuni';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altre fonti',
      many: '$count altre fonti',
      one: '$count altra fonte',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Inserito in Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin tramite $app';
  }

  @override
  String get healthSourceUnnamed => 'Fonte senza nome';

  @override
  String get healthWeeklyAverages =>
      'Ogni punto è il giorno medio di una settimana.';

  @override
  String get healthMonthlyAverages =>
      'Ogni punto è il giorno medio di un mese.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Il tuo server mostra gli ultimi $count giorni di dati sulla salute.',
      many:
          'Il tuo server mostra gli ultimi $count giorni di dati sulla salute.',
      one: 'Il tuo server mostra l\'ultimo $count giorno di dati sulla salute.',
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
    return '$metric, $period. Media $average, minimo $lowest, massimo $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, andamento recente';
  }

  @override
  String get healthNoRecords => 'Nessun dato in questo periodo';

  @override
  String get healthGuestTitle => 'I tuoi dati sulla salute in un unico posto';

  @override
  String get healthGuestMessage =>
      'Accedi a un server Endurain per vedere sonno, peso, passi e altro ancora.';

  @override
  String get healthServerTooOldTitle => 'Aggiorna il tuo server';

  @override
  String healthServerTooOldMessage(String version) {
    return 'I tuoi dati sulla salute compariranno qui dopo l\'aggiornamento del server. Ora usa Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Ancora nessun dato sulla salute';

  @override
  String get healthLoadFailedTitle =>
      'Impossibile caricare i tuoi dati sulla salute';

  @override
  String get healthRefreshFailed =>
      'Impossibile aggiornare. Questi valori sono precedenti.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Sonno, $start – $end';
  }

  @override
  String get healthAsleep => 'Sonno';

  @override
  String healthSleepScore(String score) {
    return 'Punteggio: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Punteggio: $score, calcolato da Endurain';
  }

  @override
  String get healthStageAwake => 'Sveglio';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Leggero';

  @override
  String get healthStageDeep => 'Profondo';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volte',
      many: '$count volte',
      one: '$count volta',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Fasi del sonno, $start – $end';
  }

  @override
  String get healthDuringTheNight => 'Durante la notte';

  @override
  String get healthHeartRate => 'Frequenza cardiaca';

  @override
  String get healthBloodOxygen => 'Ossigeno nel sangue';

  @override
  String get healthBreathing => 'Respirazione';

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
    return 'Minimo: $value';
  }

  @override
  String get healthHrvBalanced => 'Equilibrato';

  @override
  String get healthHrvUnbalanced => 'Non equilibrato';

  @override
  String get healthHrvLow => 'Basso';

  @override
  String get healthHrvPoor => 'Scarso';

  @override
  String get healthFastInProgress => 'Digiuno in corso';

  @override
  String healthFastStarted(String time) {
    return 'Inizio: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Raggiungi l\'obiettivo: $time';
  }

  @override
  String get healthFastTargetReached => 'Obiettivo raggiunto';

  @override
  String get healthFastTotal => 'Digiuni';

  @override
  String get healthFastStreak => 'Serie attuale';

  @override
  String get healthFastLongestStreak => 'Serie più lunga';

  @override
  String get healthFastAverage => 'Durata media';

  @override
  String get healthFastTime => 'Tempo totale';

  @override
  String get healthFastCompletion => 'Completati';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      many: '$count giorni',
      one: '$count giorno',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Un pasto al giorno';

  @override
  String get healthFastCustom => 'Personalizzato';

  @override
  String get healthFastStatusInProgress => 'In corso';

  @override
  String get healthFastStatusCompleted => 'Completato';

  @override
  String get healthFastStatusBroken => 'Interrotto';

  @override
  String get healthFastStatusCancelled => 'Annullato';

  @override
  String get healthFastsEmpty => 'Ancora nessun digiuno';

  @override
  String healthBristolType(String type) {
    return 'Tipo Bristol $type';
  }

  @override
  String get healthStoolBrown => 'Marrone';

  @override
  String get healthStoolDarkBrown => 'Marrone scuro';

  @override
  String get healthStoolLightBrown => 'Marrone chiaro';

  @override
  String get healthStoolYellow => 'Giallo';

  @override
  String get healthStoolGreen => 'Verde';

  @override
  String get healthStoolBlack => 'Nero';

  @override
  String get healthStoolRed => 'Rosso';

  @override
  String get healthStoolWhite => 'Bianco';

  @override
  String healthWaterOwnNow(String value) {
    return '$value finora';
  }

  @override
  String get healthAddComposition => 'Aggiungi composizione corporea';

  @override
  String get healthAddStages => 'Aggiungi fasi del sonno';

  @override
  String get healthEnterTotal => 'Inserisci un totale';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Questo momento è nel futuro.';

  @override
  String get healthWaterTotal => 'Totale del giorno';

  @override
  String get healthFastLength => 'Durata';

  @override
  String get healthOrderUnsavedTitle => 'Scartare il nuovo ordine?';

  @override
  String get healthOrderUnsavedMessage => 'Non l\'hai ancora salvato.';

  @override
  String get healthLogTitle => 'Cosa vuoi registrare?';

  @override
  String get healthLogEntry => 'Aggiungi voce';

  @override
  String healthLogMetric(String metric) {
    return 'Registra: $metric';
  }

  @override
  String get healthEditEntry => 'Modifica voce';

  @override
  String get healthDeleteEntry => 'Elimina voce';

  @override
  String get healthDeleteTitle => 'Eliminare questa voce?';

  @override
  String get healthDeleteMessage =>
      'Verrà eliminata dal tuo server. L\'operazione non può essere annullata.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Il valore verrà eliminato dal tuo server, ma non dalla fonte $source. L\'operazione non può essere annullata.';
  }

  @override
  String get healthDelete => 'Elimina';

  @override
  String get healthDay => 'Giorno';

  @override
  String get healthWokeUpOn => 'Giorno del risveglio';

  @override
  String get healthEmptyMessage =>
      'Aggiungi la tua prima voce o importa ciò che il tuo telefono ha già.';

  @override
  String healthSaveValue(String value) {
    return 'Salva $value';
  }

  @override
  String get healthFieldRequired => 'Inserisci un valore.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Inserisci un valore da $lowest a $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Viene salvata come tua voce. Endurain la usa quindi al posto della fonte $source, a meno che tu non metta $source al primo posto nell\'ordine delle fonti.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value finora, fonte: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Acqua corporea';

  @override
  String get healthMuscleMass => 'Massa muscolare';

  @override
  String get healthBoneMass => 'Massa ossea';

  @override
  String get healthFellAsleep => 'Addormentamento';

  @override
  String get healthWokeUp => 'Risveglio';

  @override
  String get healthTimeAsleep => 'Tempo di sonno';

  @override
  String get healthHours => 'Ore';

  @override
  String get healthMinutes => 'Minuti';

  @override
  String get healthSleepTooLong => 'È più lungo della notte.';

  @override
  String get healthStagesTooLong =>
      'Sonno profondo, leggero e REM insieme superano il tempo di sonno.';

  @override
  String get healthNotSet => 'Non impostato';

  @override
  String get healthDateTime => 'Data e ora';

  @override
  String get healthStoolType => 'Tipo di feci (scala di Bristol)';

  @override
  String get healthBristol1 => '1. Grumi duri separati';

  @override
  String get healthBristol2 => '2. A salsiccia, grumosa';

  @override
  String get healthBristol3 => '3. A salsiccia con crepe';

  @override
  String get healthBristol4 => '4. A salsiccia, liscia e morbida';

  @override
  String get healthBristol5 => '5. Pezzi morbidi dai bordi netti';

  @override
  String get healthBristol6 => '6. Poltigliose, dai bordi frastagliati';

  @override
  String get healthBristol7 => '7. Liquide';

  @override
  String get healthStoolColor => 'Colore';

  @override
  String get healthNotes => 'Note';

  @override
  String get healthStartFast => 'Inizia un digiuno';

  @override
  String get healthEditFast => 'Modifica digiuno';

  @override
  String get healthFastType => 'Tipo di digiuno';

  @override
  String get healthFastStart => 'Inizio';

  @override
  String get healthFastEnd => 'Fine';

  @override
  String get healthFastResult => 'Esito';

  @override
  String get healthFastEndBeforeStart =>
      'La fine deve essere successiva all\'inizio.';

  @override
  String get healthCompleteFast => 'Completa digiuno';

  @override
  String get healthBreakFast => 'Termina in anticipo';

  @override
  String get healthBreakFastTitle => 'Terminare questo digiuno in anticipo?';

  @override
  String get healthBreakFastMessage =>
      'Termina ora e viene salvato come interrotto.';

  @override
  String get healthCancelFast => 'Annulla digiuno';

  @override
  String get healthCancelFastTitle => 'Annullare questo digiuno?';

  @override
  String get healthCancelFastMessage =>
      'Termina ora e viene salvato come annullato.';

  @override
  String get healthKeepFasting => 'Continua il digiuno';

  @override
  String get healthSetTarget => 'Imposta obiettivo';

  @override
  String healthTargetTitle(String metric) {
    return 'Obiettivo: $metric';
  }

  @override
  String get healthTargetPerDay => 'Al giorno';

  @override
  String get healthTargetHint => 'Lascia vuoto per non avere un obiettivo.';

  @override
  String get healthUsed => 'In uso';

  @override
  String get healthDaySourcesNote =>
      'Endurain usa la prima fonte nel tuo ordine che ha un valore.';

  @override
  String get healthChangeOrder => 'Cambia l\'ordine delle fonti';

  @override
  String get healthSources => 'Fonti';

  @override
  String get healthSourcesSubtitle =>
      'Da dove vengono i tuoi dati e cosa viene usato per primo';

  @override
  String get healthSourcesOrderNote =>
      'Quando un giorno ha più valori, viene usata la prima fonte di questo elenco che ne ha uno. Vale anche per i giorni passati.';

  @override
  String get healthSaveOrder => 'Salva ordine';

  @override
  String get healthOrderSaved => 'Ordine salvato.';

  @override
  String get healthYourSources => 'Le tue fonti';

  @override
  String healthSourceSince(String date) {
    return 'Dal: $date';
  }

  @override
  String get healthRenameSource => 'Rinomina fonte';

  @override
  String get healthSourceName => 'Nome';

  @override
  String get healthSourceNameHint =>
      'Lascia vuoto per usare il nome dell\'app.';

  @override
  String get sensorsTitle => 'Sensori';

  @override
  String get sensorsSettingsSubtitle =>
      'Cardiofrequenzimetri e altri sensori esterni';

  @override
  String get sensorsHeartRateSection => 'Frequenza cardiaca';

  @override
  String get sensorsHeartRateHelp =>
      'Abbina un cardiofrequenzimetro Bluetooth per vedere la frequenza cardiaca in tempo reale.';

  @override
  String get sensorsBluetoothOff =>
      'Il Bluetooth è disattivato. Attivalo per connettere un sensore.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Consenti l\'accesso al Bluetooth per connettere un sensore.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Questo dispositivo non supporta il Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Cerca sensori';

  @override
  String get sensorsScanning => 'Ricerca…';

  @override
  String get sensorsStopScan => 'Ferma';

  @override
  String get sensorsNoDevices =>
      'Nessun sensore di frequenza cardiaca trovato.';

  @override
  String get sensorsAvailableSection => 'Sensori disponibili';

  @override
  String get sensorsSavedSection => 'Sensore salvato';

  @override
  String get sensorsConnect => 'Connetti';

  @override
  String get sensorsConnecting => 'Connessione…';

  @override
  String get sensorsConnected => 'Connesso';

  @override
  String get sensorsDisconnect => 'Disconnetti';

  @override
  String get sensorsForget => 'Dimentica';

  @override
  String get sensorsConnectionFailed => 'Connessione non riuscita. Riprova.';

  @override
  String get sensorsPermissionRequired =>
      'È necessaria l\'autorizzazione Bluetooth per trovare i sensori.';

  @override
  String get sensorsUnknownDevice => 'Sensore sconosciuto';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Potenza';

  @override
  String get sensorsPowerHelp =>
      'Abbina un misuratore di potenza Bluetooth per vedere la potenza in tempo reale.';

  @override
  String get sensorsNoPowerDevices => 'Nessun misuratore di potenza trovato.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Cadenza';

  @override
  String get sensorsCadenceHelp =>
      'Abbina un sensore di cadenza Bluetooth per vedere la cadenza in tempo reale.';

  @override
  String get sensorsNoCadenceDevices => 'Nessun sensore di cadenza trovato.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Segnalazione arresti anomali da remoto';

  @override
  String get diagnosticsRemoteEnable => 'Invia segnalazioni di arresto anomalo';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Invia segnalazioni di arresti anomali ed errori a un server di diagnostica. È indipendente dalla diagnostica locale; puoi attivare entrambe, una o nessuna.';

  @override
  String get diagnosticsRemoteActive =>
      'Le segnalazioni di arresto anomalo vengono inviate';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'La segnalazione di arresti anomali da remoto non è disponibile in questa versione.';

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
  String get unitsTitle => 'Unità';

  @override
  String get unitsSubtitle => 'Unità di distanza, velocità, altitudine e peso';

  @override
  String get unitsSystemDefault => 'Segui la regione del dispositivo';

  @override
  String get unitsMetric => 'Metrico (km, kg)';

  @override
  String get unitsImperial => 'Imperiale (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Il server ha tentato di reindirizzare a una connessione non sicura. La richiesta è stata bloccata per proteggere le tue credenziali.';

  @override
  String get errorTooManyRedirects =>
      'Il server ha reindirizzato troppe volte. Controlla l\'indirizzo del server.';

  @override
  String get audioAnnouncementsTitle => 'Annunci vocali';

  @override
  String get audioAnnouncementsSubtitle =>
      'Aggiornamenti vocali su distanza, tempo, ritmo o velocità';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Annuncia i progressi dell\'attività';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Annuncia a voce la distanza, il tempo, il ritmo o la velocità durante una registrazione';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Abbassa altri audio durante l\'annuncio';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Riduce temporaneamente il volume di altri audio durante ogni annuncio';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Annuncia durante queste attività';

  @override
  String get audioAnnouncementsByDistance => 'Distanza';

  @override
  String get audioAnnouncementsByTime => 'Tempo';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Ogni $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Ogni $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Riduci intervallo';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Aumenta intervallo';

  @override
  String get audioAnnouncementsPreview => 'Ascolta un esempio';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'L\'anteprima dell\'annuncio non è disponibile su questo dispositivo';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Le modifiche si applicano alla prossima registrazione.';

  @override
  String get recordingViewStats => 'Statistiche';

  @override
  String get activitySplitCurrent => 'Parziale attuale';

  @override
  String get activitySplitLast => 'Ultimo parziale';

  @override
  String get activityLap => 'Giro';

  @override
  String activityLapNumber(int number) {
    return 'Giro $number';
  }

  @override
  String get activityLapLast => 'Ultimo giro';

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
  String get activityLapsHeading => 'Giri';

  @override
  String get recordingScreenSettingsTitle => 'Schermata di registrazione';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Cosa mostra una registrazione all\'avvio';

  @override
  String get recordingScreenSettingsDescription =>
      'Scegli la vista con cui inizia una nuova registrazione. Puoi passare dalle statistiche alla mappa in qualsiasi momento; il cambio non modifica questa impostazione.';

  @override
  String get splitSettingsTitle => 'Parziali';

  @override
  String get splitSettingsSubtitle =>
      'Lunghezza del parziale per ogni attività';

  @override
  String get splitSettingsDescription =>
      'I parziali vengono mostrati durante la registrazione e gli annunci vengono pronunciati alla fine di ciascuno.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Attività preferite';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Le attività mostrate per prime';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Queste quattro attività sono mostrate per prime quando scegli un\'attività, nell\'app e sull\'orologio. Le altre si trovano in Altre attività.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Preferita $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Gli annunci vengono pronunciati alla fine di ogni parziale. Imposta la lunghezza in Parziali.';

  @override
  String get recordingViewMap => 'Mappa';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distanza $distance. Tempo $duration. Giro: $lapMetric. Complessivo: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Nessun ritmo';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value al chilometro';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value al miglio';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Giro $lap. Tempo $duration. Distanza $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Accedi di nuovo per importare i tuoi dati sulla salute.';

  @override
  String get errorHealthDataImportFailed =>
      'Impossibile importare i tuoi dati sulla salute. Riprova.';

  @override
  String get errorHealthDataRefused =>
      'Il server non ha accettato questo valore.';

  @override
  String get errorHealthDataSourceLimit =>
      'Il tuo account contiene già dati sulla salute provenienti dal numero massimo di app accettato dal server. Non è possibile importare i dati di una nuova app.';

  @override
  String get healthDataTitle => 'Dati giornalieri sulla salute';

  @override
  String get healthDataSettingsSubtitle => 'Importa passi, sonno, peso e acqua';

  @override
  String healthDataSetupIntro(String store) {
    return 'Scegli cosa può leggere Endurain da $store e inviare al tuo server. Non viene inviato nulla finché non avvii un\'importazione o attivi l\'importazione automatica.';
  }

  @override
  String get healthDataTotalPerDay => 'Totale giornaliero';

  @override
  String get healthDataSleepAndRecovery => 'Sonno e recupero';

  @override
  String get healthDataSleepDescription =>
      'Fasi, frequenza cardiaca, frequenza cardiaca a riposo, HRV, ossigeno nel sangue, respirazione e temperatura cutanea della notte';

  @override
  String get healthDataWeightDescription =>
      'Con il grasso corporeo, se misurato';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Con il grasso corporeo e l\'acqua corporea, se misurati';

  @override
  String get healthDataHowFarBack => 'Quanto indietro';

  @override
  String get healthDataRange90Days => 'Ultimi 90 giorni';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Inviati a $server. Qui Endurain non modifica mai i tuoi dati di $store.';
  }

  @override
  String get healthDataContinue => 'Continua';

  @override
  String get healthDataAutoSubtitle =>
      'All\'apertura dell\'app e, se consentito, in background';

  @override
  String get healthDataWhatToImport => 'Cosa importare';

  @override
  String get healthDataNothingSelected => 'Nessuna selezione';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Giorni di passi',
      many: 'Giorni di passi',
      one: 'Giorno di passi',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Notti di sonno',
      many: 'Notti di sonno',
      one: 'Notte di sonno',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Misurazioni del peso',
      many: 'Misurazioni del peso',
      one: 'Misurazione del peso',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Giorni di idratazione',
      many: 'Giorni di idratazione',
      one: 'Giorno di idratazione',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Non ancora importati';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted passi',
      many: '$formatted passi',
      one: '$formatted passo',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration di sonno';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume di acqua';
  }

  @override
  String get healthDataImport => 'Importa';

  @override
  String healthDataImportFrom(String store) {
    return 'Importa da $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importa $count giorni',
      many: 'Importa $count giorni',
      one: 'Importa $count giorno',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importazione: $done di $total giorni';
  }

  @override
  String get healthDataStop => 'Interrompi';

  @override
  String get healthDataStopping => 'Interruzione…';

  @override
  String get healthDataUpToDate => 'Aggiornato';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Ultima importazione: $dateTime';
  }

  @override
  String get healthDataNotFinished =>
      'L\'ultima importazione non è stata completata';

  @override
  String get healthDataNoneFound =>
      'Nessun dato sulla salute trovato in questi giorni.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'L\'accesso di Endurain potrebbe essere disattivato. iOS non lo comunica alle app.';

  @override
  String get healthDataHowToChangeIos =>
      'Apri l\'app Salute, tocca la tua immagine del profilo, poi App e servizi, e seleziona Endurain. Attiva i dati che vuoi importare.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Non consentito in Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect condivide i giorni meno recenti solo se consenti «Accesso ai dati passati».';

  @override
  String get healthDataHistoryLimitIos =>
      'I giorni meno recenti non vengono mostrati perché Endurain può leggere solo la tua cronologia recente di Salute. Per importarli, apri l\'app Salute, tocca la tua immagine del profilo, poi App e servizi, seleziona Endurain e consentigli di leggere tutta la cronologia.';

  @override
  String healthDataServerLimit(String date) {
    return 'Il tuo server accetta dati sulla salute a partire da questa data: $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Giorni mostrati a partire da questa data: $date. L\'importazione copre l\'intero periodo.';
  }

  @override
  String get healthDataImportedEmpty => 'Non è stato ancora importato nulla.';

  @override
  String get healthDataInstallDescription =>
      'Per importare i dati sulla salute è necessario Health Connect. Installalo o aggiornalo per continuare.';

  @override
  String get healthDataSignInTitle => 'Accedi di nuovo per importare';

  @override
  String get healthDataSignInMessage =>
      'Il tuo server deve sapere quale app invia questi dati. Hai effettuato l\'accesso prima che Endurain glielo comunicasse.';

  @override
  String get healthDataSignInKeepsData =>
      'Le tue registrazioni e impostazioni restano su questo telefono.';

  @override
  String get healthDataSignInButton => 'Accedi di nuovo';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from – $to';
  }

  @override
  String get healthDataSkinTemperatureChange =>
      'Variazione della temperatura cutanea';
}
