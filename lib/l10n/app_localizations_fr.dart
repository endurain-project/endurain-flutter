// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get error => 'Erreur';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get back => 'Retour';

  @override
  String get requiredField => 'Ce champ est obligatoire';

  @override
  String get invalidUrl => 'Veuillez saisir une URL valide';

  @override
  String get errorActivityUploadFailed => 'Impossible d\'envoyer l\'activité';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Impossible d\'envoyer l\'activité : $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Le format du fichier n\'est pas pris en charge';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Le fichier est corrompu ou n\'a pas pu être lu';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Aucune activité n\'a été trouvée dans le fichier';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Une erreur s\'est produite lors de l\'importation de l\'activité. Réessayez.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Le fournisseur d\'activités est indisponible pour le moment. Réessayez plus tard.';

  @override
  String get errorActivityUploadNotConfigured =>
      'L\'envoi d\'activités n\'est pas encore configuré';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Impossible de supprimer le fichier temporaire de l\'activité';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Impossible de préparer le fichier d\'envoi de l\'activité';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Impossible de trouver cette activité locale';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Impossible de supprimer l\'activité locale';

  @override
  String get errorLocalDataDeleteFailed =>
      'Déconnecté, mais certaines données locales n\'ont pas pu être supprimées';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Terminez ou supprimez l\'enregistrement en cours avant de supprimer les données locales';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Ces données ont été enregistrées par une version plus récente d\'Endurain. Mettez l\'application à jour pour les ouvrir.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Ce compte est déjà en cours de suppression';

  @override
  String get errorAccountDeletionFailed =>
      'Impossible de supprimer le compte. Réessayez';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Vous êtes le seul administrateur de ce serveur. Nommez un autre utilisateur administrateur avant de supprimer votre compte';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Impossible de charger les informations de votre compte. Réessayez';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Le mot de passe ou le code est incorrect';

  @override
  String get errorActivityLocalGpxMissing =>
      'Le fichier d\'activité local n\'est pas disponible';

  @override
  String get errorActivityLocalLoadFailed =>
      'Impossible de charger les activités locales';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Impossible d\'enregistrer cette activité';

  @override
  String get errorActivityLocalSaveFailed =>
      'Impossible d\'enregistrer l\'activité localement';

  @override
  String get errorFetchProvidersFailed =>
      'Impossible de charger les fournisseurs de connexion';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Impossible de charger les fournisseurs de connexion : $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Impossible de charger les paramètres du serveur';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Impossible de charger les paramètres du serveur : $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Impossible de convertir l\'entraînement en fichier d\'activité';

  @override
  String get errorHealthImportFailed =>
      'Impossible d\'importer l\'entraînement';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Impossible d\'importer l\'entraînement : $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'L\'accès aux données de santé a été refusé';

  @override
  String get errorHealthUnavailable =>
      'Les données de santé ne sont pas disponibles sur cet appareil';

  @override
  String get errorHealthReadFailed => 'Impossible de lire les données de santé';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Impossible de charger vos données de santé. Réessayez.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Impossible d\'enregistrer votre modification. Réessayez.';

  @override
  String get errorHealthEntryChanged =>
      'Cet élément a été modifié ailleurs entre-temps. Vérifiez-le et enregistrez à nouveau.';

  @override
  String get errorHealthEntryExists =>
      'Vous avez déjà votre propre saisie pour ce jour. Enregistrez à nouveau pour la modifier.';

  @override
  String get errorHealthEntryInvalid =>
      'Le serveur n\'a pas accepté ces valeurs. Vérifiez-les et réessayez.';

  @override
  String get errorHealthFastOverlaps =>
      'Ce jeûne en chevauche un autre, ou un autre jeûne est encore en cours.';

  @override
  String get errorHealthSaveFailed =>
      'Impossible d\'enregistrer l\'entraînement dans Santé';

  @override
  String get errorLoginError => 'Impossible de se connecter';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Impossible de se connecter : $details';
  }

  @override
  String get errorLoginFailed => 'Échec de la connexion';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Échec de la connexion : $details';
  }

  @override
  String get errorMfaVerificationError => 'Impossible de vérifier le code MFA';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Impossible de vérifier le code MFA : $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Échec de la vérification MFA';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Échec de la vérification MFA : $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Aucun identifiant de session n\'a été reçu du serveur';

  @override
  String get errorMfaSessionMissing =>
      'Votre session de connexion a été perdue. Veuillez vous reconnecter.';

  @override
  String get errorSsoCallbackFailed =>
      'L\'authentification unique n\'a pas pu être finalisée. Veuillez réessayer.';

  @override
  String get errorNotAuthenticated => 'Vous n\'êtes pas connecté';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Le vérificateur de connexion est introuvable. Veuillez recommencer la connexion.';

  @override
  String get errorServerUrlNotConfigured =>
      'L\'URL du serveur n\'est pas configurée';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Ce serveur nécessite une connexion sécurisée (HTTPS)';

  @override
  String get errorSessionExpired =>
      'Votre session a expiré. Veuillez vous reconnecter.';

  @override
  String get errorSsoTokenExchangeError =>
      'Impossible de terminer la connexion SSO';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Impossible de terminer la connexion SSO : $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Échec de l\'échange de jetons';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Échec de l\'échange de jetons : $details';
  }

  @override
  String get errorRequestTimeout =>
      'La requête a expiré. Vérifiez votre connexion et réessayez.';

  @override
  String get errorNetworkUnavailable =>
      'Impossible de joindre le serveur. Vérifiez votre connexion et l\'adresse du serveur';

  @override
  String get errorSecureConnectionFailed =>
      'Impossible d\'établir une connexion sécurisée avec le serveur. Vérifiez que son certificat est valide et approuvé par cet appareil, et que la date et l\'heure de l\'appareil sont correctes.';

  @override
  String get errorServerUpgradeInProgress =>
      'Le serveur est en cours de mise à niveau. Réessayez plus tard.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Ce serveur utilise une ancienne version d\'Endurain. L\'application nécessite Endurain $minimumVersion ou une version ultérieure.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Impossible de supprimer du stockage sécurisé. Le stockage de l\'appareil est peut-être indisponible.';

  @override
  String get errorSecureStorageReadFailed =>
      'Impossible de lire depuis le stockage sécurisé. Le stockage de l\'appareil est peut-être indisponible.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Impossible d\'écrire dans le stockage sécurisé. Le stockage de l\'appareil est peut-être indisponible.';

  @override
  String get errorSettingSaveFailed => 'Impossible d\'enregistrer ce réglage';

  @override
  String get errorUnexpectedResponseFormat =>
      'Le serveur a renvoyé une réponse inattendue';

  @override
  String get errorUnsupportedHttpMethod => 'Méthode HTTP non prise en charge';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Méthode HTTP non prise en charge : $details';
  }

  @override
  String get errorSignUpFailed => 'Impossible de créer le compte';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Impossible de créer le compte : $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Impossible de renvoyer l\'e-mail de vérification. Réessayez plus tard.';

  @override
  String get errorSignUpUsernameTaken => 'Ce nom d\'utilisateur est déjà pris';

  @override
  String get errorSignUpDisabled =>
      'Ce serveur n\'accepte pas de nouveaux comptes';

  @override
  String get errorSignUpStepUnsupported =>
      'Le serveur a répondu à l\'inscription par une étape que cette version de l\'application ne prend pas en charge. Mettez l\'application à jour et réessayez.';

  @override
  String get errorLoginInvalidCredentials =>
      'Nom d\'utilisateur ou mot de passe incorrect. Si vous venez de vous inscrire, votre compte attend peut-être encore la vérification de l\'e-mail ou l\'approbation d\'un administrateur.';

  @override
  String get loginTitle => 'Connexion';

  @override
  String get login => 'Se connecter';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get logoutConfirmTitle => 'Se déconnecter';

  @override
  String get logoutConfirmMessage => 'Voulez-vous vraiment vous déconnecter ?';

  @override
  String get legacyDataTitle => 'Activités d\'avant la mise à jour du serveur';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Cet appareil contient des activités enregistrées pour un compte de ce serveur avant sa mise à jour. Sont-elles à vous, $username ? Si oui, celles qui sont encore en attente seront envoyées sur votre compte.';
  }

  @override
  String get legacyDataMessage =>
      'Cet appareil contient des activités enregistrées pour un compte de ce serveur avant sa mise à jour. Appartiennent-elles au compte avec lequel vous venez de vous connecter ? Si oui, celles qui sont encore en attente y seront envoyées.';

  @override
  String get legacyDataConfirm => 'Elles sont à moi';

  @override
  String get legacyDataDecline => 'Pas à moi';

  @override
  String get errorActivityUploadLimit =>
      'Le serveur a trop de vos envois en cours. L\'application réessaiera plus tard.';

  @override
  String get errorPasswordChangeFailed =>
      'Impossible de changer le mot de passe';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Impossible de changer le mot de passe : $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Ce serveur demande une étape de connexion que cette version de l\'application ne prend pas en charge. Mettez l\'application à jour et réessayez.';

  @override
  String get errorSsoEmailMissing =>
      'Votre fournisseur d\'identité n\'a pas partagé d\'adresse e-mail, nécessaire pour créer votre compte.';

  @override
  String get errorSsoEmailUnverified =>
      'Votre fournisseur d\'identité n\'a pas vérifié votre adresse e-mail. Vérifiez-la chez lui, puis réessayez.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Aucun compte ne correspond à cette connexion, et ce serveur ne crée pas de comptes automatiquement. Contactez votre administrateur.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Un compte utilise déjà cette adresse e-mail, mais ce fournisseur ne peut pas s\'y connecter. Connectez-vous autrement ou contactez votre administrateur.';

  @override
  String get errorSsoApprovalPending =>
      'Votre compte attend l\'approbation d\'un administrateur.';

  @override
  String get errorSsoAccountDisabled =>
      'Ce compte est désactivé. Contactez votre administrateur.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Ce serveur n\'autorise pas l\'authentification unique depuis cette application. Demandez à votre administrateur d\'ajouter com.endurain.endurain:/auth/sso/callback à ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Votre administrateur exige la vérification en deux étapes. Configurez-la dans l\'application web Endurain, puis réessayez.';

  @override
  String get errorActivityFileTooLarge =>
      'Le fichier de l\'activité est trop volumineux pour ce serveur';

  @override
  String get errorActivityUnsupportedFileType =>
      'Ce serveur n\'accepte pas ce type de fichier d\'activité';

  @override
  String get errorTooManyRequests =>
      'Trop de tentatives. Patientez un instant, puis réessayez.';

  @override
  String get passwordChangeTitle => 'Choisissez un nouveau mot de passe';

  @override
  String get passwordChangeMessage =>
      'Un administrateur a défini votre mot de passe. Choisissez-en un nouveau pour terminer la connexion.';

  @override
  String get newPassword => 'Nouveau mot de passe';

  @override
  String get confirmNewPassword => 'Confirmer le nouveau mot de passe';

  @override
  String get passwordsDoNotMatch => 'Les mots de passe ne correspondent pas';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get logoutServerFailedWarning =>
      'Impossible de se déconnecter du serveur, mais déconnexion locale effectuée';

  @override
  String get logoutAndDeleteLocalData =>
      'Se déconnecter et supprimer les données locales';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Les activités, parcours, imports santé et sessions de la montre enregistrés sur cet appareil seront supprimés, y compris les activités pas encore envoyées. Cette action est irréversible.';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountWarning =>
      'Cela supprime définitivement votre compte Endurain et tout ce que le serveur conserve à son sujet : activités, données de santé, équipement et réglages. Les activités et les importations de santé stockées sur cet appareil sont également supprimées.';

  @override
  String get deleteAccountInWebApp =>
      'Votre compte se connecte via un fournisseur d\'identité ; la suppression est donc confirmée par une nouvelle connexion dans l\'application web Endurain. Ouvrez l\'application web et supprimez le compte dans ses réglages de sécurité. Utilisez ensuite ici « Se déconnecter et supprimer les données locales » pour effacer ce que cet appareil conserve.';

  @override
  String get deleteAccountOpenWebApp => 'Ouvrir l\'application web';

  @override
  String get deleteAccountConfirmTitle => 'Supprimer votre compte ?';

  @override
  String get deleteAccountConfirmMessage =>
      'Votre compte et toutes ses données seront définitivement supprimés. Cette action est irréversible.';

  @override
  String get deleteAccountDone => 'Votre compte a été supprimé.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Impossible d\'ouvrir la connexion SSO dans le navigateur système';

  @override
  String ssoSignInWith(String provider) {
    return 'Se connecter avec $provider';
  }

  @override
  String get ssoOrDivider => 'OU';

  @override
  String get next => 'Suivant';

  @override
  String get username => 'Nom d\'utilisateur';

  @override
  String get usernameHint => 'Saisissez votre nom d\'utilisateur';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordHint => 'Saisissez votre mot de passe';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get mfaTitle => 'Authentification à deux facteurs';

  @override
  String get mfaCode => 'Code MFA';

  @override
  String get mfaCodeHint => 'Saisissez le code à 6 chiffres';

  @override
  String get mfaCodeRequired => 'Veuillez saisir le code MFA';

  @override
  String get mfaBackupCode => 'Code de secours';

  @override
  String get mfaBackupCodeHint =>
      'Saisissez l\'un de vos codes de secours à 8 caractères';

  @override
  String get mfaUseBackupCode => 'Utiliser un code de secours';

  @override
  String get mfaUseAuthenticatorCode =>
      'Utiliser un code d\'application d\'authentification';

  @override
  String get verify => 'Vérifier';

  @override
  String get signUpLink => 'Pas de compte ? Inscrivez-vous';

  @override
  String get signUpCreateAccount => 'Créer un compte';

  @override
  String get signUpName => 'Nom';

  @override
  String get signUpEmail => 'E-mail';

  @override
  String get signUpConfirmPassword => 'Confirmer le mot de passe';

  @override
  String get signUpPasswordFromEmail =>
      'Vous choisirez votre mot de passe depuis le lien que nous vous enverrons par e-mail.';

  @override
  String get signUpInvalidUsername =>
      'Utilisez uniquement les lettres a–z sans accents, des chiffres, des points, des tirets et des tirets bas';

  @override
  String get signUpInvalidEmail => 'Saisissez une adresse e-mail valide';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Utilisez au moins $min caractères';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Consultez vos e-mails. Ouvrez le lien envoyé à $email pour vérifier votre adresse et choisir votre mot de passe.';
  }

  @override
  String get signUpAwaitApproval =>
      'Votre compte a été créé. Un administrateur doit l\'approuver avant que vous puissiez vous connecter.';

  @override
  String get signUpReady =>
      'Votre compte a été créé. Vous pouvez vous connecter.';

  @override
  String get signUpBackToLogin => 'Retour à la connexion';

  @override
  String get signUpResendVerification => 'Renvoyer l\'e-mail de vérification';

  @override
  String get signUpResendSent =>
      'Si cette adresse attend sa vérification, un nouvel e-mail est en route.';

  @override
  String get activityDiscard => 'Supprimer';

  @override
  String get activityDiscardConfirmMessage =>
      'Cela supprimera les points enregistrés de cette activité.';

  @override
  String get activityDiscardConfirmTitle => 'Supprimer l\'activité ?';

  @override
  String get activityLocationPermissionDenied =>
      'L\'autorisation de localisation est requise pour enregistrer une activité.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'L\'autorisation de localisation est bloquée. Ouvrez les réglages pour autoriser l\'accès à la localisation.';

  @override
  String get activityLocationPrecisionRequired =>
      'L\'enregistrement nécessite une localisation précise. Ouvrez les réglages pour autoriser la localisation précise.';

  @override
  String get activityLocationServiceDisabled =>
      'Les services de localisation sont désactivés.';

  @override
  String get activityLocationStreamFailed =>
      'Les mises à jour de localisation se sont arrêtées de façon inattendue.';

  @override
  String get activityGpxGenerationFailed =>
      'Impossible de créer le fichier GPX de l\'activité.';

  @override
  String get activityLocalSaveFailed =>
      'Impossible d\'enregistrer cette activité sur cet appareil.';

  @override
  String get activityOpenSettings => 'Ouvrir les réglages';

  @override
  String get activityPause => 'Pause';

  @override
  String get activityRecordingEmpty => 'Aucun point GPS n\'a été enregistré.';

  @override
  String get activityRecordingFailed => 'Échec de l\'enregistrement.';

  @override
  String get activityResume => 'Reprendre';

  @override
  String get activityRetryUpload => 'Réessayer l\'envoi';

  @override
  String get activityDone => 'Terminé';

  @override
  String get activityViewHistory => 'Voir l\'historique';

  @override
  String get activityDeleteLocal => 'Supprimer la copie locale';

  @override
  String get activityExportFile => 'Partager le fichier d\'activité';

  @override
  String get activityExportFileSubject => 'Activité Endurain';

  @override
  String get activityDeleteLocalConfirmTitle =>
      'Supprimer l\'activité locale ?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Cela supprime l\'enregistrement de l\'activité locale et le fichier d\'activité de cet appareil.';

  @override
  String get activityStart => 'Démarrer';

  @override
  String get activityTrackingNotificationTitle =>
      'Enregistrement de l\'activité';

  @override
  String get activityTrackingNotificationText =>
      'Endurain suit votre position pour enregistrer cette activité.';

  @override
  String get activityStatDistance => 'Distance';

  @override
  String get activityStatDuration => 'Temps';

  @override
  String get activityStatElapsedTime => 'Temps écoulé';

  @override
  String get activityStatSpeed => 'Vitesse';

  @override
  String get activityStatPace => 'Allure';

  @override
  String get activityStatMaxSpeed => 'Vitesse max.';

  @override
  String get activityStatElevationGain => 'Dénivelé positif';

  @override
  String get activityStatHeartRate => 'Fréquence cardiaque';

  @override
  String get activityStatAvgHeartRate => 'Fréquence cardiaque moy.';

  @override
  String get activityStatPower => 'Puissance';

  @override
  String get activityStatAvgPower => 'Puissance moy.';

  @override
  String get activityStatCadence => 'Cadence';

  @override
  String get activityStatAvgCadence => 'Cadence moy.';

  @override
  String get activityStop => 'Arrêter';

  @override
  String get activityStopAndSave => 'Arrêter et enregistrer';

  @override
  String get activityStopConfirmMessage =>
      'Choisissez de conserver cet enregistrement ou de le supprimer.';

  @override
  String get activityStopConfirmTitle => 'Terminer l\'activité ?';

  @override
  String get activityStopping => 'Arrêt en cours';

  @override
  String get activityTypeHike => 'Randonnée';

  @override
  String get activityTypeLabel => 'Type d\'activité';

  @override
  String get activityTypeOther => 'Autre';

  @override
  String get activityTypeRide => 'Vélo';

  @override
  String get activityTypeRun => 'Course';

  @override
  String get activityTypeWalk => 'Marche';

  @override
  String get activityTypeTrailRun => 'Course en sentier';

  @override
  String get activityTypeTrackRun => 'Course sur piste';

  @override
  String get activityTypeGravelRide => 'Vélo gravel';

  @override
  String get activityTypeMtbRide => 'VTT';

  @override
  String get activityTypeCommutingRide => 'Vélo de trajet';

  @override
  String get activityTypeEbikeRide => 'Vélo électrique';

  @override
  String get activityTypeEbikeMountainRide => 'VTT électrique';

  @override
  String get activityTypeSnowShoeing => 'Raquettes';

  @override
  String get activityTypeSailing => 'Voile';

  @override
  String get activityTypeRowing => 'Aviron';

  @override
  String get activityTypeKayaking => 'Kayak';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddle';

  @override
  String get activityTypeSurf => 'Surf';

  @override
  String get activityTypeWindsurf => 'Planche à voile';

  @override
  String get activityTypeOpenWaterSwimming => 'Nage en eau libre';

  @override
  String get activityTypeAlpineSki => 'Ski alpin';

  @override
  String get activityTypeNordicSki => 'Ski de fond';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Patinage sur glace';

  @override
  String get activityTypeInlineSkating => 'Roller';

  @override
  String get activityTypeGroupRunning => 'Course';

  @override
  String get activityTypeGroupCycling => 'Vélo';

  @override
  String get activityTypeGroupWalking => 'Marche et randonnée';

  @override
  String get activityTypeGroupWater => 'Sports nautiques';

  @override
  String get activityTypeGroupWinter => 'Sports d\'hiver';

  @override
  String get activityTypeMore => 'Plus d\'activités';

  @override
  String get activityUploadFailed => 'Échec de l\'envoi';

  @override
  String get activityUploadCleanupFailed =>
      'Envoyé, mais le nettoyage a échoué';

  @override
  String get activityUploadReady => 'Prêt à envoyer';

  @override
  String get activityUploadAwaitingSignIn =>
      'Enregistrée sur cet appareil. Elle sera envoyée après votre connexion.';

  @override
  String get activityUploaded => 'Envoyé';

  @override
  String get activityUploading => 'Envoi en cours';

  @override
  String get activityUploadStatusPending => 'En attente';

  @override
  String get activityUploadStatusUploaded => 'Envoyé';

  @override
  String get activityUploadStatusFailed => 'Échec';

  @override
  String get activityHistoryTitle => 'Historique des activités';

  @override
  String get activityHistorySettingsSubtitle =>
      'Activités terminées enregistrées sur cet appareil';

  @override
  String get activityRetainUploadedFiles =>
      'Conserver les fichiers d\'activité envoyés';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Enregistre les fichiers d\'activité terminés dans le stockage privé de l\'application après l\'envoi.';

  @override
  String get activityAutoPauseTitle => 'Pause automatique';

  @override
  String get activityAutoPauseSubtitle =>
      'Met en pause automatiquement quand vous arrêtez de bouger';

  @override
  String get activityAutoPauseToggleLabel => 'Mettre en pause automatiquement';

  @override
  String get activityAutoPauseToggleDescription =>
      'Met l\'enregistrement en pause lorsque vous arrêtez de bouger, et le reprend dès que vous recommencez à bouger.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Choisissez combien de temps sans mouvement attendre avant la pause.';

  @override
  String get activityAutoPauseWearOsNote =>
      'L\'app Wear OS utilise aussi ce réglage. Elle se met en pause dès que vous vous arrêtez, sans le délai. La pause automatique ne fonctionne que pour les activités prises en charge par la montre. Un entraînement déjà en cours sur la montre garde le réglage avec lequel il a commencé.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'L\'app Apple Watch utilise aussi ces réglages. Un entraînement déjà en cours sur la montre garde le réglage avec lequel il a commencé.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds secondes';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Fréquence cardiaque d\'Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Enregistre la fréquence cardiaque d\'appareils comme les AirPods Pro 3. Démarrer un enregistrement met alors fin à l\'entraînement en cours dans une autre app. Non utilisée tant qu\'un capteur de fréquence cardiaque Bluetooth est connecté.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Utiliser la fréquence cardiaque d\'Apple Health ?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'La fréquence cardiaque d\'appareils comme les AirPods Pro 3 est alors enregistrée. iOS ne le permet que pendant un entraînement dans Endurain, ce qui met fin à tout entraînement en cours dans une autre app. Vous pourrez changer ce choix dans Réglages > Capteurs.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Utiliser';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Ne pas utiliser';

  @override
  String get activityAutoPausedIndicator => 'En pause automatique';

  @override
  String get activityPausedIndicator => 'En pause';

  @override
  String get activityLiveActivityStale =>
      'Ouvrez Endurain pour poursuivre l\'enregistrement';

  @override
  String get startCountdownSettingsTitle => 'Compte à rebours de départ';

  @override
  String get startCountdownSettingsSubtitle =>
      'Compte à rebours avant l\'enregistrement';

  @override
  String get startCountdownToggleLabel => 'Compte à rebours avant le départ';

  @override
  String get startCountdownToggleDescription =>
      'Vous laisse le temps de ranger votre téléphone avant le début de l\'enregistrement.';

  @override
  String get startCountdownDurationHelperText =>
      'Choisissez la durée du compte à rebours.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds secondes';
  }

  @override
  String get startCountdownVoiceLabel => 'Annoncer le compte à rebours';

  @override
  String get startCountdownVoiceDescription =>
      'Énonce les dernières secondes et annonce le début de l\'enregistrement.';

  @override
  String get activityStartCountdownTitle => 'L\'enregistrement commence dans';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Secondes restantes : $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Démarrer maintenant';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Enregistrement démarré';

  @override
  String get audioAnnouncementsAutoPaused => 'Enregistrement en pause';

  @override
  String get audioAnnouncementsAutoResumed => 'Enregistrement repris';

  @override
  String get activityHistoryEmpty =>
      'Aucune activité terminée enregistrée sur cet appareil.';

  @override
  String get activityHistoryLoadFailed =>
      'Impossible de charger les activités locales.';

  @override
  String get activityHistoryRefresh => 'Actualiser';

  @override
  String get activityHistoryLocalActivities => 'Activités locales';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Durée : $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distance : $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Envoi : $status';
  }

  @override
  String get activityHistoryLoadMore => 'Charger plus';

  @override
  String get activityHistoryDetailsTitle => 'Détails de l\'activité';

  @override
  String get activityHistoryDetailsMissing =>
      'Cette activité locale n\'est plus disponible.';

  @override
  String get activityHistorySummary => 'Résumé';

  @override
  String get activityHistoryActions => 'Actions';

  @override
  String get activityHistoryType => 'Type';

  @override
  String get activityHistoryStartedAt => 'Début';

  @override
  String get activityHistoryEndedAt => 'Fin';

  @override
  String get activityHistoryDurationLabel => 'Durée';

  @override
  String get activityHistoryDistanceLabel => 'Distance';

  @override
  String get activityHistoryAverageSpeed => 'Vitesse moyenne';

  @override
  String get activityHistoryPointCount => 'Points GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Envoi';

  @override
  String get activityHistoryFileStatus => 'Fichier d\'activité';

  @override
  String get activityRouteMapSemanticsLabel =>
      'Carte de l\'itinéraire de l\'activité';

  @override
  String get activityHistoryFileAvailable => 'Enregistré sur cet appareil';

  @override
  String get activityHistoryFileMissing => 'Non disponible sur cet appareil';

  @override
  String get recordTab => 'Enregistrer';

  @override
  String get myLocation => 'Ma position';

  @override
  String get mapSemanticsLabel =>
      'Carte de votre position et de l\'itinéraire enregistré';

  @override
  String get settingsTab => 'Réglages';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® est une marque déposée de João Vitória Silva';

  @override
  String get settingsScreen => 'Réglages';

  @override
  String get settingsSectionAccount => 'Compte';

  @override
  String get settingsSectionGeneral => 'Général';

  @override
  String get settingsSectionRecording => 'Enregistrement';

  @override
  String get settingsSectionDevices => 'Appareils et intégrations';

  @override
  String get settingsSectionData => 'Données';

  @override
  String get settingsSectionPrivacySupport => 'Confidentialité et assistance';

  @override
  String get deviceAccessTitle => 'Autorisations de l\'appareil';

  @override
  String get deviceAccessSubtitle =>
      'Gérer l\'accès aux données de localisation et de santé';

  @override
  String get deviceAccessLocationSection => 'Localisation';

  @override
  String get deviceAccessHealthSection => 'Données de santé';

  @override
  String get deviceAccessLocationTitle => 'Accès à la localisation';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Accès au Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Autorisé';

  @override
  String get deviceAccessBluetoothOff => 'Le Bluetooth est désactivé';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Bloqué dans les paramètres système';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Non autorisé';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Non disponible sur cet appareil';

  @override
  String get deviceAccessChecking => 'Vérification de l\'accès…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Les services de localisation sont désactivés';

  @override
  String get deviceAccessLocationAlways => 'Autorisé tout le temps';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Autorisé lors de l\'utilisation de l\'application';

  @override
  String get deviceAccessLocationApproximate =>
      'Autorisé, localisation approximative uniquement';

  @override
  String get deviceAccessLocationBlocked =>
      'Bloqué dans les paramètres système';

  @override
  String get deviceAccessLocationNotAllowed => 'Non autorisé';

  @override
  String get deviceAccessHealthUnavailable => 'Non disponible sur cet appareil';

  @override
  String get deviceAccessHealthRequired => 'Health Connect est requis';

  @override
  String get deviceAccessHealthSetUp => 'Accès aux données de santé configuré';

  @override
  String get deviceAccessHealthNeedsAttention => 'Accès à vérifier';

  @override
  String get deviceAccessHealthNotAllowed => 'Non autorisé';

  @override
  String get language => 'Langue';

  @override
  String get languageSystemDefault => 'Réglage du système';

  @override
  String get serverSettings => 'Serveur';

  @override
  String get signInConnectServer => 'Se connecter';

  @override
  String get signInConnectServerSubtitle =>
      'Enregistrez hors ligne maintenant et synchronisez vos activités plus tard';

  @override
  String get serverSettingsTitle => 'Paramètres du serveur';

  @override
  String connectedToServer(String server) {
    return 'Connecté à $server';
  }

  @override
  String get loggedIn => 'Connecté';

  @override
  String get serverNotSecure => 'Non sécurisé (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Votre serveur Endurain doit être mis à jour vers la version $minimumVersion ou ultérieure. D\'ici là, les activités restent sur ce téléphone et seront envoyées après la mise à jour.';
  }

  @override
  String get serverSignInHintBanner =>
      'Les activités sont enregistrées sur ce téléphone. Connectez-vous à votre serveur Endurain pour les envoyer.';

  @override
  String get serverSignInHintDismiss => 'Masquer';

  @override
  String get notConfigured => 'Non configuré';

  @override
  String get notLoggedIn => 'Non connecté';

  @override
  String get serverUrl => 'URL du serveur';

  @override
  String get serverProtocol => 'Protocole';

  @override
  String get serverUrlHint => 'exemple.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Connexion à $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Connexion non sécurisée';

  @override
  String get warnHttpServerUrlMessage =>
      'Cette URL de serveur utilise du HTTP non chiffré. Vos identifiants et données seront transmis sans chiffrement. Continuez seulement si vous comprenez et acceptez le risque.';

  @override
  String get warnHttpServerUrlConfirm => 'Continuer quand même';

  @override
  String get tileServerUrl => 'URL du serveur de tuiles de la carte';

  @override
  String get mapTilesSettingsTitle => 'Tuiles de la carte';

  @override
  String get mapTilesSettingsSubtitle =>
      'Serveur de tuiles utilisé pour dessiner les cartes';

  @override
  String get mapTilesSettingsNote =>
      'S\'applique tant que vous êtes connecté à ce serveur. Une nouvelle connexion le remplace par le réglage de tuiles de votre serveur, s\'il en a un.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Impossible de charger le réglage des tuiles de la carte.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle =>
      'Hôte de serveur de tuiles différent';

  @override
  String get tileServerHostWarningMessage =>
      'L\'hôte du serveur de tuiles est différent de celui de votre serveur Endurain. Les tuiles seront chargées depuis un serveur tiers. Voulez-vous continuer ?';

  @override
  String get savedSuccessfully => 'Paramètres enregistrés avec succès';

  @override
  String get diagnostics => 'Diagnostics';

  @override
  String get diagnosticsSubtitle => 'Contexte local des plantages';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get privacyPolicySubtitle => 'Comment Endurain traite vos données';

  @override
  String get openLinkFailed => 'Impossible d\'ouvrir le lien';

  @override
  String get diagnosticsTitle => 'Diagnostics';

  @override
  String get diagnosticsCollection => 'Collecte';

  @override
  String get diagnosticsEnable => 'Collecter les diagnostics';

  @override
  String get diagnosticsEnableSubtitle =>
      'Stocker les événements et erreurs récents de l\'application sur cet appareil';

  @override
  String get diagnosticsDisabled =>
      'La collecte des diagnostics est désactivée. Activez-la pour commencer à capturer les événements et erreurs de l\'application sur cet appareil.';

  @override
  String get diagnosticsEmpty => 'Aucun diagnostic n\'a encore été capturé.';

  @override
  String get diagnosticsCopy => 'Copier';

  @override
  String get diagnosticsCopied => 'Diagnostics copiés';

  @override
  String get diagnosticsClear => 'Effacer';

  @override
  String get diagnosticsCleared => 'Diagnostics effacés';

  @override
  String get diagnosticsSummary => 'Résumé';

  @override
  String get diagnosticsLastUpdated => 'Dernière mise à jour';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Événements : $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Erreurs : $count';
  }

  @override
  String get diagnosticsEvents => 'Événements';

  @override
  String get diagnosticsNoEvents => 'Aucun événement capturé';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Événement : $event';
  }

  @override
  String get diagnosticsErrors => 'Erreurs';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Erreur : $type';
  }

  @override
  String get diagnosticsActions => 'Actions';

  @override
  String get diagnosticsRawReport => 'Rapport brut';

  @override
  String get healthSyncSettingsTitle => 'Synchronisation santé';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importez des entraînements depuis votre plateforme de santé';

  @override
  String get healthSyncScreenTitle => 'Synchronisation santé';

  @override
  String get healthAccessScreenTitle => 'Accès aux données de santé';

  @override
  String get healthAccessSettingsSubtitle =>
      'Enregistrer les activités et importer des entraînements';

  @override
  String get healthAccessSaveSection => 'Enregistrement';

  @override
  String get healthAccessImportSection => 'Importation';

  @override
  String get healthAccessImportSignedOut =>
      'Connectez-vous à un serveur Endurain pour importer des entraînements.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS n\'indique pas aux applications si elles peuvent lire les données de Santé. S\'il manque des entraînements lors de l\'importation, vérifiez l\'accès en lecture d\'Endurain dans l\'application Santé.';

  @override
  String get healthAccessHowToChange => 'Comment modifier l\'accès';

  @override
  String get healthAccessHowToChangeIos =>
      'Ouvrez l\'application Santé, appuyez sur votre photo de profil, puis sur Applications et services, et sélectionnez Endurain. Activez ce qu\'Endurain peut partager pour enregistrer vos activités et ce qu\'il peut lire pour importer vos entraînements.';

  @override
  String get healthAccessAllow => 'Autoriser l\'accès';

  @override
  String get healthAccessWorkouts => 'Entraînements';

  @override
  String get healthAccessWorkoutRoutes => 'Itinéraires d\'entraînement';

  @override
  String get healthAccessHeartRate => 'Fréquence cardiaque';

  @override
  String get healthAccessDistance => 'Distance';

  @override
  String get healthAccessEnergy => 'Énergie dépensée';

  @override
  String get healthAccessAllowed => 'Autorisé';

  @override
  String get healthAccessNeedsAttention => 'À vérifier';

  @override
  String get healthAccessManagedBySystem => 'Géré dans les paramètres système';

  @override
  String get healthAccessBlockedTitle =>
      'Autoriser l\'accès dans Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect cesse de demander après deux refus d\'accès. Ouvrez Health Connect pour autoriser Endurain à enregistrer et lire les entraînements, les parcours, la distance et la fréquence cardiaque.';

  @override
  String get healthAccessOpenHealthConnect => 'Ouvrir Health Connect';

  @override
  String get healthSyncAuthorize => 'Commencer l\'importation';

  @override
  String get healthSyncInstallProvider => 'Installer Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect est requis pour synchroniser les entraînements. Installez-le pour continuer.';

  @override
  String get healthSyncUnsupported =>
      'La synchronisation des données de santé n\'est pas disponible sur cet appareil.';

  @override
  String get healthSyncSelectAll => 'Tout sélectionner';

  @override
  String get healthSyncClearSelection => 'Effacer';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importer la sélection ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entraînements importés.',
      one: '$count entraînement importé.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Pas d\'itinéraire GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Accès à l\'itinéraire requis';

  @override
  String get healthSyncEmptyState =>
      'Aucune séance d\'entraînement trouvée pour la période sélectionnée.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'S\'il manque un entraînement, vérifiez dans l\'application Santé qu\'Endurain est autorisé à lire les entraînements. iOS n\'avertit pas Endurain lorsque cet accès est désactivé.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Certains entraînements ne peuvent pas être importés tant que l\'accès aux itinéraires d\'exercice n\'a pas été accordé. Ouvrez Health Connect → Autorisations et autorisez les itinéraires d\'exercice pour Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Les entraînements en extérieur sans itinéraire GPS sont envoyés sans carte. Si l\'app Santé affiche un itinéraire pour l\'un d\'eux, ouvrez votre profil dans l\'app Santé, puis Applications et services, sélectionnez Endurain et activez les itinéraires d\'entraînement.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Certains entraînements plus anciens peuvent manquer. Si vous n\'autorisez pas « Accès aux données passées », Health Connect ne partage que les entraînements à partir de 30 jours avant votre première autorisation d\'accès pour Endurain.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Les entraînements plus anciens ne sont pas affichés, car Endurain ne peut lire que votre historique Santé récent. Pour les importer, ouvrez l\'application Santé, appuyez sur votre photo de profil, puis sur Applications et services, sélectionnez Endurain et autorisez-le à lire tout votre historique.';

  @override
  String get healthSyncReviewAccess => 'Vérifier l\'accès';

  @override
  String get healthSyncAutoSyncTitle => 'Importer automatiquement';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Les nouveaux entraînements, à l\'ouverture de l\'application et, si c\'est autorisé, en arrière-plan.';

  @override
  String get healthSyncStopImporting => 'Arrêter l\'importation';

  @override
  String get healthSyncStopImportingTitle =>
      'Arrêter l\'importation des entraînements ?';

  @override
  String get healthSyncStopImportingMessage =>
      'L\'importation automatique est désactivée et ce téléphone oublie quels entraînements il a importés pour ce serveur. Les activités importées restent dans votre historique et Endurain conserve son accès aux données de santé.';

  @override
  String get healthSyncBadgeNonImportable => 'Non importable';

  @override
  String get healthSaveToggleLabel => 'Enregistrer les activités';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Chaque entraînement enregistré sur cet iPhone est ajouté à Apple Health, avec son parcours, sa distance et sa fréquence cardiaque. L\'Apple Watch enregistre elle-même ses entraînements.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Chaque entraînement enregistré sur ce téléphone ou sur votre montre Wear OS est ajouté à Health Connect, avec son parcours, sa distance et sa fréquence cardiaque.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain n\'est pas autorisé à enregistrer des entraînements.';

  @override
  String get healthSyncViewAvailable => 'Disponibles';

  @override
  String get healthSyncViewImported => 'Importés';

  @override
  String get healthSyncDateRange => 'Période des entraînements';

  @override
  String get healthSyncRange30Days => '30 derniers jours';

  @override
  String get healthSyncRange3Months => '3 derniers mois';

  @override
  String get healthSyncRange6Months => '6 derniers mois';

  @override
  String get healthSyncRangeYear => 'Dernière année';

  @override
  String get healthSyncRangeAll => 'Tout l\'historique';

  @override
  String get healthSyncRangeCustom => 'Période personnalisée';

  @override
  String get healthSyncImportedEmpty =>
      'Aucun entraînement importé pour cette connexion.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importé : $dateTime';
  }

  @override
  String get healthSyncRestore => 'Restaurer';

  @override
  String get healthTab => 'Santé';

  @override
  String get healthGroupRecovery => 'Récupération';

  @override
  String get healthGroupBody => 'Corps';

  @override
  String get healthGroupHabits => 'Habitudes quotidiennes';

  @override
  String get healthMetricSleep => 'Sommeil';

  @override
  String get healthMetricRestingHeartRate => 'Fréquence cardiaque au repos';

  @override
  String get healthMetricOvernightHrv => 'HRV nocturne';

  @override
  String get healthMetricSkinTemperature => 'Température cutanée';

  @override
  String get healthMetricWeight => 'Poids';

  @override
  String get healthMetricSteps => 'Pas';

  @override
  String get healthMetricWater => 'Eau';

  @override
  String get healthMetricFasting => 'Jeûne';

  @override
  String get healthMetricBowelMovements => 'Transit intestinal';

  @override
  String get healthFromBaseline => 'Par rapport à votre valeur habituelle';

  @override
  String get healthNoDataToday => 'Aucune donnée aujourd\'hui';

  @override
  String get healthNoDataYet => 'Pas encore de données';

  @override
  String healthTarget(String value) {
    return 'Objectif : $value';
  }

  @override
  String get healthNoTarget => 'Aucun objectif';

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
  String get healthToday => 'Aujourd\'hui';

  @override
  String get healthYesterday => 'Hier';

  @override
  String healthCountToday(String count) {
    return '$count aujourd\'hui';
  }

  @override
  String get healthLastFast => 'Dernier jeûne';

  @override
  String get healthNotFasting => 'Pas de jeûne';

  @override
  String get healthRangeWeek => '7 j';

  @override
  String get healthRangeMonth => '30 j';

  @override
  String get healthRangeQuarter => '90 j';

  @override
  String get healthRangeYear => '1 an';

  @override
  String get healthRangeAll => 'Tout';

  @override
  String healthAveragePerDay(String period) {
    return 'Moyenne par jour, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Moyenne, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Dernière mesure, $day';
  }

  @override
  String get healthBestDay => 'Meilleur jour';

  @override
  String get healthBestWeek => 'Meilleure semaine';

  @override
  String get healthBestMonth => 'Meilleur mois';

  @override
  String get healthLongestNight => 'Nuit la plus longue';

  @override
  String get healthLowest => 'Minimum';

  @override
  String get healthHighest => 'Maximum';

  @override
  String get healthDaysOnTarget => 'Jours à l\'objectif';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count sur $total';
  }

  @override
  String get healthWeightChange => 'Variation';

  @override
  String get healthBodyFat => 'Masse grasse';

  @override
  String get healthDays => 'Jours';

  @override
  String get healthNights => 'Nuits';

  @override
  String get healthEntries => 'Entrées';

  @override
  String get healthFasts => 'Jeûnes';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count autres sources',
      many: '$count autres sources',
      one: '$count autre source',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Saisi dans Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin via $app';
  }

  @override
  String get healthSourceUnnamed => 'Source sans nom';

  @override
  String get healthWeeklyAverages =>
      'Chaque point représente la journée moyenne d\'une semaine.';

  @override
  String get healthMonthlyAverages =>
      'Chaque point représente la journée moyenne d\'un mois.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Votre serveur affiche les données de santé des $count derniers jours.',
      many:
          'Votre serveur affiche les données de santé des $count derniers jours.',
      one: 'Votre serveur affiche les données de santé du dernier $count jour.',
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
    return '$metric, $period. Moyenne $average, minimum $lowest, maximum $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, tendance récente';
  }

  @override
  String get healthNoRecords => 'Aucune donnée sur cette période';

  @override
  String get healthGuestTitle => 'Vos données de santé réunies au même endroit';

  @override
  String get healthGuestMessage =>
      'Connectez-vous à un serveur Endurain pour voir votre sommeil, votre poids, vos pas et plus encore.';

  @override
  String get healthServerTooOldTitle => 'Mettez à jour votre serveur';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Vos données de santé s\'afficheront ici une fois votre serveur mis à jour. Il utilise Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Pas encore de données de santé';

  @override
  String get healthLoadFailedTitle =>
      'Impossible de charger vos données de santé';

  @override
  String get healthRefreshFailed =>
      'Actualisation impossible. Ces valeurs datent d\'avant.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Sommeil, de $start à $end';
  }

  @override
  String get healthAsleep => 'Sommeil';

  @override
  String healthSleepScore(String score) {
    return 'Score : $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Score : $score, calculé par Endurain';
  }

  @override
  String get healthStageAwake => 'Éveillé';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Léger';

  @override
  String get healthStageDeep => 'Profond';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois',
      many: '$count fois',
      one: '$count fois',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Phases de sommeil, de $start à $end';
  }

  @override
  String get healthDuringTheNight => 'Pendant la nuit';

  @override
  String get healthHeartRate => 'Fréquence cardiaque';

  @override
  String get healthBloodOxygen => 'Oxygène sanguin';

  @override
  String get healthBreathing => 'Respiration';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low à $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Minimum : $value';
  }

  @override
  String get healthHrvBalanced => 'Équilibré';

  @override
  String get healthHrvUnbalanced => 'Déséquilibré';

  @override
  String get healthHrvLow => 'Faible';

  @override
  String get healthHrvPoor => 'Mauvais';

  @override
  String get healthFastInProgress => 'Jeûne en cours';

  @override
  String healthFastStarted(String time) {
    return 'Début : $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Objectif prévu : $time';
  }

  @override
  String get healthFastTargetReached => 'Objectif atteint';

  @override
  String get healthFastTotal => 'Jeûnes';

  @override
  String get healthFastStreak => 'Série actuelle';

  @override
  String get healthFastLongestStreak => 'Série la plus longue';

  @override
  String get healthFastAverage => 'Durée moyenne';

  @override
  String get healthFastTime => 'Temps total';

  @override
  String get healthFastCompletion => 'Terminés';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      many: '$count jours',
      one: '$count jour',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Un repas par jour';

  @override
  String get healthFastCustom => 'Personnalisé';

  @override
  String get healthFastStatusInProgress => 'En cours';

  @override
  String get healthFastStatusCompleted => 'Terminé';

  @override
  String get healthFastStatusBroken => 'Rompu';

  @override
  String get healthFastStatusCancelled => 'Annulé';

  @override
  String get healthFastsEmpty => 'Aucun jeûne pour l\'instant';

  @override
  String healthBristolType(String type) {
    return 'Type $type de Bristol';
  }

  @override
  String get healthStoolBrown => 'Marron';

  @override
  String get healthStoolDarkBrown => 'Marron foncé';

  @override
  String get healthStoolLightBrown => 'Marron clair';

  @override
  String get healthStoolYellow => 'Jaune';

  @override
  String get healthStoolGreen => 'Vert';

  @override
  String get healthStoolBlack => 'Noir';

  @override
  String get healthStoolRed => 'Rouge';

  @override
  String get healthStoolWhite => 'Blanc';

  @override
  String healthWaterOwnNow(String value) {
    return '$value jusqu\'ici';
  }

  @override
  String get healthAddComposition => 'Ajouter la composition corporelle';

  @override
  String get healthAddStages => 'Ajouter les phases de sommeil';

  @override
  String get healthEnterTotal => 'Saisir un total';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Ce moment est dans le futur.';

  @override
  String get healthWaterTotal => 'Total de la journée';

  @override
  String get healthFastLength => 'Durée';

  @override
  String get healthOrderUnsavedTitle => 'Abandonner le nouvel ordre ?';

  @override
  String get healthOrderUnsavedMessage =>
      'Vous ne l\'avez pas encore enregistré.';

  @override
  String get healthLogTitle => 'Que voulez-vous saisir ?';

  @override
  String get healthLogEntry => 'Ajouter une saisie';

  @override
  String healthLogMetric(String metric) {
    return 'Saisir : $metric';
  }

  @override
  String get healthEditEntry => 'Modifier la saisie';

  @override
  String get healthDeleteEntry => 'Supprimer la saisie';

  @override
  String get healthDeleteTitle => 'Supprimer cette saisie ?';

  @override
  String get healthDeleteMessage =>
      'La saisie sera supprimée de votre serveur. Cette action est irréversible.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'La valeur sera supprimée de votre serveur, mais pas de la source $source. Cette action est irréversible.';
  }

  @override
  String get healthDelete => 'Supprimer';

  @override
  String get healthDay => 'Jour';

  @override
  String get healthWokeUpOn => 'Jour du réveil';

  @override
  String get healthEmptyMessage =>
      'Ajoutez votre première saisie ou importez ce que votre téléphone contient déjà.';

  @override
  String healthSaveValue(String value) {
    return 'Enregistrer $value';
  }

  @override
  String get healthFieldRequired => 'Saisissez une valeur.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Saisissez une valeur de $lowest à $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Enregistré comme votre propre saisie. Endurain l\'utilise alors à la place de la source $source, sauf si vous placez $source en premier dans l\'ordre de vos sources.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value jusqu\'ici, source : $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Eau corporelle';

  @override
  String get healthMuscleMass => 'Masse musculaire';

  @override
  String get healthBoneMass => 'Masse osseuse';

  @override
  String get healthFellAsleep => 'Endormissement';

  @override
  String get healthWokeUp => 'Réveil';

  @override
  String get healthTimeAsleep => 'Temps de sommeil';

  @override
  String get healthHours => 'Heures';

  @override
  String get healthMinutes => 'Minutes';

  @override
  String get healthSleepTooLong => 'Cette durée est plus longue que la nuit.';

  @override
  String get healthStagesTooLong =>
      'Les sommeils profond, léger et REM dépassent ensemble le temps de sommeil.';

  @override
  String get healthNotSet => 'Non défini';

  @override
  String get healthDateTime => 'Date et heure';

  @override
  String get healthStoolType => 'Type de selle de Bristol';

  @override
  String get healthBristol1 => '1. Petites boules dures séparées';

  @override
  String get healthBristol2 => '2. En saucisse, grumeleuse';

  @override
  String get healthBristol3 => '3. En saucisse, craquelée';

  @override
  String get healthBristol4 => '4. En saucisse, lisse et molle';

  @override
  String get healthBristol5 => '5. Morceaux mous aux bords nets';

  @override
  String get healthBristol6 => '6. Pâteuse, aux bords irréguliers';

  @override
  String get healthBristol7 => '7. Liquide';

  @override
  String get healthStoolColor => 'Couleur';

  @override
  String get healthNotes => 'Notes';

  @override
  String get healthStartFast => 'Démarrer un jeûne';

  @override
  String get healthEditFast => 'Modifier le jeûne';

  @override
  String get healthFastType => 'Type de jeûne';

  @override
  String get healthFastStart => 'Début';

  @override
  String get healthFastEnd => 'Fin';

  @override
  String get healthFastResult => 'Résultat';

  @override
  String get healthFastEndBeforeStart => 'La fin doit être après le début.';

  @override
  String get healthCompleteFast => 'Terminer le jeûne';

  @override
  String get healthBreakFast => 'Arrêter avant la fin';

  @override
  String get healthBreakFastTitle => 'Arrêter ce jeûne avant la fin ?';

  @override
  String get healthBreakFastMessage =>
      'Il se termine maintenant et est enregistré comme rompu.';

  @override
  String get healthCancelFast => 'Annuler le jeûne';

  @override
  String get healthCancelFastTitle => 'Annuler ce jeûne ?';

  @override
  String get healthCancelFastMessage =>
      'Il se termine maintenant et est enregistré comme annulé.';

  @override
  String get healthKeepFasting => 'Continuer le jeûne';

  @override
  String get healthSetTarget => 'Définir un objectif';

  @override
  String healthTargetTitle(String metric) {
    return 'Objectif : $metric';
  }

  @override
  String get healthTargetPerDay => 'Par jour';

  @override
  String get healthTargetHint => 'Laissez vide pour n\'avoir aucun objectif.';

  @override
  String get healthUsed => 'Utilisée';

  @override
  String get healthDaySourcesNote =>
      'Endurain utilise la première source de votre ordre qui a une valeur.';

  @override
  String get healthChangeOrder => 'Modifier l\'ordre des sources';

  @override
  String get healthSources => 'Sources';

  @override
  String get healthSourcesSubtitle =>
      'D\'où viennent vos données et ce qui est utilisé en premier';

  @override
  String get healthSourcesOrderNote =>
      'Lorsqu\'un jour a plusieurs valeurs, la première source de cette liste qui en a une est utilisée. Cela s\'applique aussi aux jours passés.';

  @override
  String get healthSaveOrder => 'Enregistrer l\'ordre';

  @override
  String get healthOrderSaved => 'Ordre enregistré.';

  @override
  String get healthYourSources => 'Vos sources';

  @override
  String healthSourceSince(String date) {
    return 'Depuis le $date';
  }

  @override
  String get healthRenameSource => 'Renommer la source';

  @override
  String get healthSourceName => 'Nom';

  @override
  String get healthSourceNameHint =>
      'Laissez vide pour utiliser le nom de l\'application.';

  @override
  String get sensorsTitle => 'Capteurs';

  @override
  String get sensorsSettingsSubtitle =>
      'Cardiofréquencemètres et autres capteurs externes';

  @override
  String get sensorsHeartRateSection => 'Fréquence cardiaque';

  @override
  String get sensorsHeartRateHelp =>
      'Associez un cardiofréquencemètre Bluetooth pour voir votre fréquence cardiaque en direct.';

  @override
  String get sensorsBluetoothOff =>
      'Le Bluetooth est désactivé. Activez-le pour connecter un capteur.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Autorisez l\'accès au Bluetooth pour connecter un capteur.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Cet appareil ne prend pas en charge le Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Rechercher des capteurs';

  @override
  String get sensorsScanning => 'Recherche…';

  @override
  String get sensorsStopScan => 'Arrêter';

  @override
  String get sensorsNoDevices =>
      'Aucun capteur de fréquence cardiaque trouvé pour l\'instant.';

  @override
  String get sensorsAvailableSection => 'Capteurs disponibles';

  @override
  String get sensorsSavedSection => 'Capteur enregistré';

  @override
  String get sensorsConnect => 'Connecter';

  @override
  String get sensorsConnecting => 'Connexion…';

  @override
  String get sensorsConnected => 'Connecté';

  @override
  String get sensorsDisconnect => 'Déconnecter';

  @override
  String get sensorsForget => 'Oublier';

  @override
  String get sensorsConnectionFailed => 'Échec de la connexion. Réessayez.';

  @override
  String get sensorsPermissionRequired =>
      'L\'autorisation Bluetooth est requise pour trouver des capteurs.';

  @override
  String get sensorsUnknownDevice => 'Capteur inconnu';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Puissance';

  @override
  String get sensorsPowerHelp =>
      'Associez un capteur de puissance Bluetooth pour voir votre puissance en direct.';

  @override
  String get sensorsNoPowerDevices =>
      'Aucun capteur de puissance trouvé pour l\'instant.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Cadence';

  @override
  String get sensorsCadenceHelp =>
      'Associez un capteur de cadence Bluetooth pour voir votre cadence en direct.';

  @override
  String get sensorsNoCadenceDevices =>
      'Aucun capteur de cadence trouvé pour l\'instant.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Rapports de plantage à distance';

  @override
  String get diagnosticsRemoteEnable => 'Envoyer les rapports de plantage';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Envoyer les rapports de plantage et d\'erreur à un serveur de diagnostic. C\'est indépendant des diagnostics locaux ; vous pouvez activer les deux, l\'un ou aucun.';

  @override
  String get diagnosticsRemoteActive => 'Les rapports de plantage sont envoyés';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Les rapports de plantage à distance ne sont pas disponibles dans cette version.';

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
  String get unitsTitle => 'Unités';

  @override
  String get unitsSubtitle =>
      'Unités de distance, de vitesse, d\'altitude et de poids';

  @override
  String get unitsSystemDefault => 'Suivre la région de l\'appareil';

  @override
  String get unitsMetric => 'Métrique (km, kg)';

  @override
  String get unitsImperial => 'Impérial (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Le serveur a tenté une redirection vers une connexion non sécurisée. La requête a été bloquée pour protéger vos identifiants.';

  @override
  String get errorTooManyRedirects =>
      'Le serveur a redirigé trop de fois. Vérifiez l\'adresse du serveur.';

  @override
  String get audioAnnouncementsTitle => 'Annonces vocales';

  @override
  String get audioAnnouncementsSubtitle =>
      'Mises à jour vocales sur la distance, le temps, l\'allure ou la vitesse';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Annoncer la progression de l\'activité';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Annonce à voix haute votre distance, votre temps, votre allure ou votre vitesse pendant un enregistrement';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Baisser les autres sons pendant l\'annonce';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Réduit temporairement le volume des autres sons pendant chaque annonce';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Annoncer pendant ces activités';

  @override
  String get audioAnnouncementsByDistance => 'Distance';

  @override
  String get audioAnnouncementsByTime => 'Temps';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Tous les $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Toutes les $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Réduire l\'intervalle';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Augmenter l\'intervalle';

  @override
  String get audioAnnouncementsPreview => 'Écouter un exemple';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'L\'aperçu des annonces n\'est pas disponible sur cet appareil';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Les modifications s\'appliquent à votre prochain enregistrement.';

  @override
  String get recordingViewStats => 'Statistiques';

  @override
  String get activitySplitCurrent => 'Tronçon en cours';

  @override
  String get activitySplitLast => 'Dernier tronçon';

  @override
  String get activityLap => 'Tour';

  @override
  String activityLapNumber(int number) {
    return 'Tour $number';
  }

  @override
  String get activityLapLast => 'Dernier tour';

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
  String get activityLapsHeading => 'Tours';

  @override
  String get recordingScreenSettingsTitle => 'Écran d\'enregistrement';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Ce qu\'un enregistrement affiche au démarrage';

  @override
  String get recordingScreenSettingsDescription =>
      'Choisissez la vue avec laquelle un nouvel enregistrement démarre. Vous pouvez passer des statistiques à la carte à tout moment ; cela ne modifie pas ce réglage.';

  @override
  String get splitSettingsTitle => 'Tronçons';

  @override
  String get splitSettingsSubtitle =>
      'Longueur d\'un tronçon pour chaque activité';

  @override
  String get splitSettingsDescription =>
      'Les tronçons s\'affichent pendant l\'enregistrement et les annonces sont prononcées à la fin de chacun.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Activités favorites';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Les activités affichées en premier';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Ces quatre activités sont affichées en premier lorsque vous choisissez une activité, dans l\'application et sur votre montre. Les autres se trouvent dans Plus d\'activités.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favori $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Les annonces sont prononcées à la fin de chaque tronçon. Définissez sa longueur dans Tronçons.';

  @override
  String get recordingViewMap => 'Carte';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distance $distance. Temps $duration. Tour : $lapMetric. Global : $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Pas d\'allure';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value par kilomètre';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value par mile';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Tour $lap. Temps $duration. Distance $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Reconnectez-vous pour importer vos données de santé.';

  @override
  String get errorHealthDataImportFailed =>
      'Impossible d\'importer vos données de santé. Réessayez.';

  @override
  String get errorHealthDataRefused =>
      'Le serveur n\'a pas accepté cette valeur.';

  @override
  String get errorHealthDataSourceLimit =>
      'Votre compte contient déjà des données de santé provenant du nombre maximal d\'applications accepté par le serveur. Les données d\'une nouvelle application ne peuvent pas être importées.';

  @override
  String get healthDataTitle => 'Données de santé quotidiennes';

  @override
  String get healthDataSettingsSubtitle =>
      'Importer les pas, le sommeil, le poids et l\'eau';

  @override
  String healthDataSetupIntro(String store) {
    return 'Choisissez ce qu\'Endurain peut lire dans $store et envoyer à votre serveur. Rien n\'est envoyé tant que vous n\'avez pas lancé une importation ou activé l\'importation automatique.';
  }

  @override
  String get healthDataTotalPerDay => 'Total par jour';

  @override
  String get healthDataSleepAndRecovery => 'Sommeil et récupération';

  @override
  String get healthDataSleepDescription =>
      'Phases, fréquence cardiaque, fréquence cardiaque au repos, HRV, oxygène sanguin, respiration et température cutanée de la nuit';

  @override
  String get healthDataWeightDescription =>
      'Avec la masse grasse, si elle est mesurée';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Avec la masse grasse et l\'eau corporelle, si elles sont mesurées';

  @override
  String get healthDataHowFarBack => 'Jusqu\'où remonter';

  @override
  String get healthDataRange90Days => '90 derniers jours';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Données envoyées à $server. Ici, Endurain ne modifie jamais vos données $store.';
  }

  @override
  String get healthDataContinue => 'Continuer';

  @override
  String get healthDataAutoSubtitle =>
      'À l\'ouverture de l\'application et, si c\'est autorisé, en arrière-plan';

  @override
  String get healthDataWhatToImport => 'Données à importer';

  @override
  String get healthDataNothingSelected => 'Aucune sélection';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jours de pas',
      many: 'Jours de pas',
      one: 'Jour de pas',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nuits de sommeil',
      many: 'Nuits de sommeil',
      one: 'Nuit de sommeil',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pesées',
      many: 'Pesées',
      one: 'Pesée',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jours d\'hydratation',
      many: 'Jours d\'hydratation',
      one: 'Jour d\'hydratation',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Pas encore importés';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted pas',
      many: '$formatted pas',
      one: '$formatted pas',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration de sommeil';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume d\'eau';
  }

  @override
  String get healthDataImport => 'Importer';

  @override
  String healthDataImportFrom(String store) {
    return 'Importer depuis $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importer $count jours',
      many: 'Importer $count jours',
      one: 'Importer $count jour',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importation : $done sur $total jours';
  }

  @override
  String get healthDataStop => 'Arrêter';

  @override
  String get healthDataStopping => 'Arrêt en cours…';

  @override
  String get healthDataUpToDate => 'À jour';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Dernière importation : $dateTime';
  }

  @override
  String get healthDataNotFinished => 'La dernière importation n\'a pas abouti';

  @override
  String get healthDataNoneFound =>
      'Aucune donnée de santé trouvée pour ces jours.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'L\'accès d\'Endurain est peut-être désactivé. iOS ne l\'indique pas aux applications.';

  @override
  String get healthDataHowToChangeIos =>
      'Ouvrez l\'application Santé, appuyez sur votre photo de profil, puis sur Applications et services, et sélectionnez Endurain. Activez les données que vous souhaitez importer.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Non autorisé dans Health Connect : $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect ne partage les jours plus anciens que si vous autorisez « Accès aux données passées ».';

  @override
  String get healthDataHistoryLimitIos =>
      'Les jours plus anciens ne sont pas affichés, car Endurain ne peut lire que votre historique Santé récent. Pour les importer, ouvrez l\'application Santé, appuyez sur votre photo de profil, puis sur Applications et services, sélectionnez Endurain et autorisez-le à lire tout votre historique.';

  @override
  String healthDataServerLimit(String date) {
    return 'Votre serveur accepte les données de santé à partir du $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Jours depuis le $date. L\'importation couvre toute la période.';
  }

  @override
  String get healthDataImportedEmpty => 'Rien n\'a encore été importé.';

  @override
  String get healthDataInstallDescription =>
      'Health Connect est requis pour importer les données de santé. Installez-le ou mettez-le à jour pour continuer.';

  @override
  String get healthDataSignInTitle => 'Reconnectez-vous pour importer';

  @override
  String get healthDataSignInMessage =>
      'Votre serveur doit savoir quelle application envoie ces données. Votre connexion date d\'avant qu\'Endurain ne le lui indique.';

  @override
  String get healthDataSignInKeepsData =>
      'Vos enregistrements et vos réglages restent sur ce téléphone.';

  @override
  String get healthDataSignInButton => 'Se reconnecter';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from à $to';
  }

  @override
  String get healthDataSkinTemperatureChange =>
      'Variation de la température cutanée';
}
