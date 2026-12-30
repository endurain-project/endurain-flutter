// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Latvian (`lv`).
class AppLocalizationsLv extends AppLocalizations {
  AppLocalizationsLv([String locale = 'lv']) : super(locale);

  @override
  String get error => 'Kļūda';

  @override
  String get ok => 'Labi';

  @override
  String get cancel => 'Atcelt';

  @override
  String get save => 'Saglabāt';

  @override
  String get back => 'Atpakaļ';

  @override
  String get requiredField => 'Šis lauks ir obligāts';

  @override
  String get invalidUrl => 'Ievadiet derīgu URL';

  @override
  String get errorActivityUploadFailed => 'Neizdevās augšupielādēt aktivitāti';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Neizdevās augšupielādēt aktivitāti: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Faila formāts netiek atbalstīts';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Fails ir bojāts vai to nevarēja nolasīt';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Failā netika atrastas aktivitātes';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Importējot aktivitāti, radās kļūda. Mēģiniet vēlreiz.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Aktivitāšu sniedzējs pašlaik nav pieejams. Mēģiniet vēlāk.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Aktivitāšu augšupielāde vēl nav konfigurēta';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Neizdevās izdzēst pagaidu aktivitātes failu';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Neizdevās sagatavot aktivitātes augšupielādes failu';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Neizdevās atrast šo lokālo aktivitāti';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Neizdevās izdzēst lokālo aktivitāti';

  @override
  String get errorLocalDataDeleteFailed =>
      'Atteikšanās veikta, bet dažus lokālos datus neizdevās dzēst';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Pirms lokālo datu dzēšanas pabeidziet vai atmetiet pašreizējo ierakstu';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Šos datus saglabāja jaunāka Endurain versija. Atjauniniet lietotni, lai tos atvērtu.';

  @override
  String get errorAccountDeletionAlreadyPending => 'Šis konts jau tiek dzēsts';

  @override
  String get errorAccountDeletionFailed =>
      'Kontu neizdevās izdzēst. Mēģiniet vēlreiz';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Jūs esat šī servera vienīgais administrators. Pirms konta dzēšanas iestatiet citu lietotāju par administratoru';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Neizdevās ielādēt jūsu konta informāciju. Mēģiniet vēlreiz';

  @override
  String get errorAccountDeletionStepUpFailed => 'Parole vai kods nav pareizs';

  @override
  String get errorActivityLocalGpxMissing =>
      'Lokālais aktivitātes fails nav pieejams';

  @override
  String get errorActivityLocalLoadFailed =>
      'Neizdevās ielādēt lokālās aktivitātes';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Neizdevās saglabāt šo aktivitāti';

  @override
  String get errorActivityLocalSaveFailed =>
      'Neizdevās saglabāt aktivitāti lokāli';

  @override
  String get errorFetchProvidersFailed =>
      'Neizdevās ielādēt pieteikšanās nodrošinātājus';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Neizdevās ielādēt pieteikšanās nodrošinātājus: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Neizdevās ielādēt servera iestatījumus';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Neizdevās ielādēt servera iestatījumus: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Nevarēja konvertēt treniņu uz aktivitātes failu';

  @override
  String get errorHealthImportFailed => 'Nevarēja importēt treniņu';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Nevarēja importēt treniņu: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Piekļuve veselības datiem tika liegta';

  @override
  String get errorHealthUnavailable =>
      'Veselības dati šajā ierīcē nav pieejami';

  @override
  String get errorHealthReadFailed => 'Nevarēja nolasīt veselības datus';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Neizdevās ielādēt jūsu veselības datus. Mēģiniet vēlreiz.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Neizdevās saglabāt izmaiņas. Mēģiniet vēlreiz.';

  @override
  String get errorHealthEntryChanged =>
      'Pa šo laiku tas ir mainīts citur. Pārbaudiet un saglabājiet vēlreiz.';

  @override
  String get errorHealthEntryExists =>
      'Šai dienai jums jau ir savs ieraksts. Saglabājiet vēlreiz, lai to mainītu.';

  @override
  String get errorHealthEntryInvalid =>
      'Serveris nepieņēma šīs vērtības. Pārbaudiet tās un mēģiniet vēlreiz.';

  @override
  String get errorHealthFastOverlaps =>
      'Šī badošanās pārklājas ar citu, vai arī cita badošanās vēl turpinās.';

  @override
  String get errorHealthSaveFailed =>
      'Neizdevās saglabāt treniņu veselības datos';

  @override
  String get errorLoginError => 'Neizdevās pieteikties';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Neizdevās pieteikties: $details';
  }

  @override
  String get errorLoginFailed => 'Pieteikšanās neizdevās';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Pieteikšanās neizdevās: $details';
  }

  @override
  String get errorMfaVerificationError => 'Neizdevās pārbaudīt MFA kodu';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Neizdevās pārbaudīt MFA kodu: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA pārbaude neizdevās';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA pārbaude neizdevās: $details';
  }

  @override
  String get errorNoSessionIdReceived => 'No servera netika saņemts sesijas ID';

  @override
  String get errorMfaSessionMissing =>
      'Jūsu pieteikšanās sesija tika zaudēta. Lūdzu, piesakieties vēlreiz.';

  @override
  String get errorSsoCallbackFailed =>
      'Vienotās pierakstīšanās (SSO) process netika pabeigts. Lūdzu, mēģiniet vēlreiz.';

  @override
  String get errorNotAuthenticated => 'Jūs neesat pieteicies';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Pieteikšanās verificētājs netika atrasts. Sāciet pieteikšanos no jauna.';

  @override
  String get errorServerUrlNotConfigured => 'Servera URL nav konfigurēts';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Šim serverim nepieciešams drošs (HTTPS) savienojums';

  @override
  String get errorSessionExpired =>
      'Jūsu sesija ir beigusies. Piesakieties vēlreiz.';

  @override
  String get errorSsoTokenExchangeError => 'Neizdevās pabeigt SSO pieteikšanos';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Neizdevās pabeigt SSO pieteikšanos: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Pilnvaru apmaiņa neizdevās';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Pilnvaru apmaiņa neizdevās: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Pieprasījuma noildze. Pārbaudiet savienojumu un mēģiniet vēlreiz.';

  @override
  String get errorNetworkUnavailable =>
      'Neizdevās sasniegt serveri. Pārbaudiet savienojumu un servera adresi';

  @override
  String get errorSecureConnectionFailed =>
      'Neizdevās izveidot drošu savienojumu ar serveri. Pārbaudiet, vai tā sertifikāts ir derīgs un šajā ierīcē uzticams un vai ierīces datums un laiks ir pareizi.';

  @override
  String get errorServerUpgradeInProgress =>
      'Serveris tiek jaunināts. Mēģiniet vēlreiz vēlāk.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Šajā serverī darbojas vecāka Endurain versija. Lietotnei nepieciešama Endurain $minimumVersion vai jaunāka versija.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Nevar izdzēst no drošās krātuves. Ierīces krātuve, iespējams, nav pieejama.';

  @override
  String get errorSecureStorageReadFailed =>
      'Nevar nolasīt no drošās krātuves. Ierīces krātuve, iespējams, nav pieejama.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Nevar ierakstīt drošajā krātuvē. Ierīces krātuve, iespējams, nav pieejama.';

  @override
  String get errorSettingSaveFailed => 'Neizdevās saglabāt šo iestatījumu';

  @override
  String get errorUnexpectedResponseFormat =>
      'Serveris atgrieza negaidītu atbildi';

  @override
  String get errorUnsupportedHttpMethod => 'Neatbalstīta HTTP metode';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Neatbalstīta HTTP metode: $details';
  }

  @override
  String get errorSignUpFailed => 'Neizdevās izveidot kontu';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Neizdevās izveidot kontu: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Neizdevās atkārtoti nosūtīt apstiprinājuma e-pastu. Mēģiniet vēlāk vēlreiz.';

  @override
  String get errorSignUpUsernameTaken => 'Šis lietotājvārds jau ir aizņemts';

  @override
  String get errorSignUpDisabled => 'Šis serveris nepieņem jaunus kontus';

  @override
  String get errorSignUpStepUnsupported =>
      'Serveris atbildēja uz reģistrāciju ar soli, ko šī lietotnes versija neatbalsta. Atjauniniet lietotni un mēģiniet vēlreiz.';

  @override
  String get errorLoginInvalidCredentials =>
      'Nepareizs lietotājvārds vai parole. Ja nesen reģistrējāties, jūsu konts, iespējams, vēl gaida e-pasta apstiprināšanu vai administratora apstiprinājumu.';

  @override
  String get loginTitle => 'Pieteikšanās';

  @override
  String get login => 'Pieteikties';

  @override
  String get logout => 'Atteikties';

  @override
  String get logoutConfirmTitle => 'Atteikties';

  @override
  String get logoutConfirmMessage => 'Vai tiešām vēlaties atteikties?';

  @override
  String get legacyDataTitle =>
      'Aktivitātes no laika pirms servera atjaunināšanas';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Šajā ierīcē ir aktivitātes, kas saglabātas šī servera kontam pirms servera atjaunināšanas. Vai tās ir jūsu, $username? Ja jā, vēl gaidošās tiks augšupielādētas jūsu kontā.';
  }

  @override
  String get legacyDataMessage =>
      'Šajā ierīcē ir aktivitātes, kas saglabātas šī servera kontam pirms servera atjaunināšanas. Vai tās pieder kontam, kurā tikko pierakstījāties? Ja jā, vēl gaidošās tiks augšupielādētas tajā.';

  @override
  String get legacyDataConfirm => 'Tās ir manas';

  @override
  String get legacyDataDecline => 'Nav manas';

  @override
  String get errorActivityUploadLimit =>
      'Serverī notiek pārāk daudz jūsu augšupielāžu. Lietotne mēģinās vēlreiz vēlāk.';

  @override
  String get errorPasswordChangeFailed => 'Paroli neizdevās nomainīt';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Paroli neizdevās nomainīt: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Serveris pieprasīja pierakstīšanās soli, ko šī lietotnes versija neatbalsta. Atjauniniet lietotni un mēģiniet vēlreiz.';

  @override
  String get errorSsoEmailMissing =>
      'Jūsu identitātes nodrošinātājs nekopīgoja e-pasta adresi, kas nepieciešama konta izveidei.';

  @override
  String get errorSsoEmailUnverified =>
      'Jūsu identitātes nodrošinātājs nav apstiprinājis jūsu e-pasta adresi. Apstipriniet to tur un mēģiniet vēlreiz.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Neviens konts neatbilst šai pierakstīšanās reizei, un šis serveris kontus automātiski neveido. Jautājiet administratoram.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Šo e-pasta adresi jau izmanto kāds konts, bet šis nodrošinātājs nevar tajā pierakstīties. Pierakstieties citā veidā vai jautājiet administratoram.';

  @override
  String get errorSsoApprovalPending =>
      'Jūsu konts gaida administratora apstiprinājumu.';

  @override
  String get errorSsoAccountDisabled =>
      'Šis konts ir atspējots. Sazinieties ar administratoru.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Šis serveris neatļauj vienoto pierakstīšanos no šīs lietotnes. Lūdziet administratoram pievienot com.endurain.endurain:/auth/sso/callback sarakstam ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Jūsu administrators pieprasa divpakāpju verifikāciju. Iestatiet to Endurain tīmekļa lietotnē un mēģiniet vēlreiz.';

  @override
  String get errorActivityFileTooLarge =>
      'Aktivitātes fails ir pārāk liels šim serverim';

  @override
  String get errorActivityUnsupportedFileType =>
      'Šis serveris nepieņem šāda veida aktivitātes failu';

  @override
  String get errorTooManyRequests =>
      'Pārāk daudz mēģinājumu. Uzgaidiet brīdi un mēģiniet vēlreiz.';

  @override
  String get passwordChangeTitle => 'Izvēlieties jaunu paroli';

  @override
  String get passwordChangeMessage =>
      'Administrators iestatīja jūsu paroli. Lai pabeigtu pierakstīšanos, izvēlieties jaunu.';

  @override
  String get newPassword => 'Jaunā parole';

  @override
  String get confirmNewPassword => 'Apstipriniet jauno paroli';

  @override
  String get passwordsDoNotMatch => 'Paroles nesakrīt';

  @override
  String get changePassword => 'Mainīt paroli';

  @override
  String get logoutServerFailedWarning =>
      'Neizdevās atteikties no servera, bet atteikšanās veikta lokāli';

  @override
  String get logoutAndDeleteLocalData => 'Atteikties un dzēst lokālos datus';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Šajā ierīcē saglabātās aktivitātes, maršruti, veselības datu importi un pulksteņa sesijas tiks dzēstas, ieskaitot vēl neaugšupielādētās aktivitātes. Šo darbību nevar atsaukt.';

  @override
  String get deleteAccount => 'Dzēst kontu';

  @override
  String get deleteAccountWarning =>
      'Tas neatgriezeniski izdzēš jūsu Endurain kontu un visu, ko serveris par to glabā: aktivitātes, veselības datus, aprīkojumu un iestatījumus. Tiek izdzēstas arī šajā ierīcē saglabātās aktivitātes un veselības importi.';

  @override
  String get deleteAccountInWebApp =>
      'Jūsu konts piesakās, izmantojot identitātes pakalpojumu sniedzēju, tāpēc dzēšana tiek apstiprināta ar jaunu pieteikšanos Endurain tīmekļa lietotnē. Atveriet tīmekļa lietotni un izdzēsiet kontu tās drošības iestatījumos. Pēc tam šeit izmantojiet „Atteikties un dzēst lokālos datus“, lai noņemtu to, ko glabā šī ierīce.';

  @override
  String get deleteAccountOpenWebApp => 'Atvērt tīmekļa lietotni';

  @override
  String get deleteAccountConfirmTitle => 'Vai dzēst jūsu kontu?';

  @override
  String get deleteAccountConfirmMessage =>
      'Jūsu konts un visi tā dati tiks neatgriezeniski izdzēsti. Šo darbību nevar atsaukt.';

  @override
  String get deleteAccountDone => 'Jūsu konts tika izdzēsts.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Neizdevās atvērt SSO pieteikšanos sistēmas pārlūkā';

  @override
  String ssoSignInWith(String provider) {
    return 'Pieteikties ar $provider';
  }

  @override
  String get ssoOrDivider => 'VAI';

  @override
  String get next => 'Tālāk';

  @override
  String get username => 'Lietotājvārds';

  @override
  String get usernameHint => 'Ievadiet savu lietotājvārdu';

  @override
  String get password => 'Parole';

  @override
  String get passwordHint => 'Ievadiet savu paroli';

  @override
  String get showPassword => 'Rādīt paroli';

  @override
  String get mfaTitle => 'Divfaktoru autentifikācija';

  @override
  String get mfaCode => 'MFA kods';

  @override
  String get mfaCodeHint => 'Ievadiet 6 ciparu kodu';

  @override
  String get mfaCodeRequired => 'Ievadiet MFA kodu';

  @override
  String get mfaBackupCode => 'Rezerves kods';

  @override
  String get mfaBackupCodeHint =>
      'Ievadiet vienu no saviem 8 rakstzīmju rezerves kodiem';

  @override
  String get mfaUseBackupCode => 'Izmantot rezerves kodu';

  @override
  String get mfaUseAuthenticatorCode =>
      'Izmantot autentifikācijas lietotnes kodu';

  @override
  String get verify => 'Pārbaudīt';

  @override
  String get signUpLink => 'Nav konta? Reģistrējieties';

  @override
  String get signUpCreateAccount => 'Izveidot kontu';

  @override
  String get signUpName => 'Vārds';

  @override
  String get signUpEmail => 'E-pasts';

  @override
  String get signUpConfirmPassword => 'Apstipriniet paroli';

  @override
  String get signUpPasswordFromEmail =>
      'Paroli izvēlēsieties, izmantojot saiti, ko nosūtīsim jums e-pastā.';

  @override
  String get signUpInvalidUsername =>
      'Izmantojiet tikai burtus a–z bez diakritiskajām zīmēm, ciparus, punktus, defises un pasvītras';

  @override
  String get signUpInvalidEmail => 'Ievadiet derīgu e-pasta adresi';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Izmantojiet vismaz $min rakstzīmes';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Pārbaudiet e-pastu. Atveriet saiti, ko nosūtījām uz $email, lai apstiprinātu adresi un izvēlētos paroli.';
  }

  @override
  String get signUpAwaitApproval =>
      'Konts ir izveidots. Administratoram tas jāapstiprina, pirms varat pieteikties.';

  @override
  String get signUpReady => 'Konts ir izveidots. Tagad varat pieteikties.';

  @override
  String get signUpBackToLogin => 'Atpakaļ uz pieteikšanos';

  @override
  String get signUpResendVerification =>
      'Atkārtoti sūtīt apstiprinājuma e-pastu';

  @override
  String get signUpResendSent =>
      'Ja šī adrese gaida apstiprinājumu, jauns e-pasts jau ir ceļā.';

  @override
  String get activityDiscard => 'Atmest';

  @override
  String get activityDiscardConfirmMessage =>
      'Tādējādi tiks izdzēsti šīs aktivitātes ierakstītie punkti.';

  @override
  String get activityDiscardConfirmTitle => 'Atmest aktivitāti?';

  @override
  String get activityLocationPermissionDenied =>
      'Lai ierakstītu aktivitāti, nepieciešama atrašanās vietas atļauja.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Atrašanās vietas atļauja ir bloķēta. Atveriet iestatījumus, lai atļautu piekļuvi atrašanās vietai.';

  @override
  String get activityLocationPrecisionRequired =>
      'Ierakstīšanai nepieciešama precīza atrašanās vieta. Atveriet iestatījumus, lai atļautu precīzu atrašanās vietu.';

  @override
  String get activityLocationServiceDisabled =>
      'Atrašanās vietas pakalpojumi ir atspējoti.';

  @override
  String get activityLocationStreamFailed =>
      'Atrašanās vietas atjauninājumi negaidīti apstājās.';

  @override
  String get activityGpxGenerationFailed =>
      'Neizdevās izveidot aktivitātes GPX failu.';

  @override
  String get activityLocalSaveFailed =>
      'Neizdevās saglabāt šo aktivitāti šajā ierīcē.';

  @override
  String get activityOpenSettings => 'Atvērt iestatījumus';

  @override
  String get activityPause => 'Pauze';

  @override
  String get activityRecordingEmpty => 'Netika ierakstīts neviens GPS punkts.';

  @override
  String get activityRecordingFailed => 'Ierakstīšana neizdevās.';

  @override
  String get activityResume => 'Turpināt';

  @override
  String get activityRetryUpload => 'Mēģināt augšupielādēt vēlreiz';

  @override
  String get activityDone => 'Gatavs';

  @override
  String get activityViewHistory => 'Skatīt vēsturi';

  @override
  String get activityDeleteLocal => 'Dzēst lokālo kopiju';

  @override
  String get activityExportFile => 'Kopīgot aktivitātes failu';

  @override
  String get activityExportFileSubject => 'Endurain aktivitāte';

  @override
  String get activityDeleteLocalConfirmTitle => 'Dzēst lokālo aktivitāti?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Tādējādi no šīs ierīces tiek noņemts lokālās aktivitātes ieraksts un aktivitātes fails.';

  @override
  String get activityStart => 'Sākt';

  @override
  String get activityTrackingNotificationTitle =>
      'Notiek aktivitātes ierakstīšana';

  @override
  String get activityTrackingNotificationText =>
      'Endurain izseko jūsu atrašanās vietu, lai ierakstītu šo aktivitāti.';

  @override
  String get activityStatDistance => 'Attālums';

  @override
  String get activityStatDuration => 'Laiks';

  @override
  String get activityStatElapsedTime => 'Pagājušais laiks';

  @override
  String get activityStatSpeed => 'Ātrums';

  @override
  String get activityStatPace => 'Temps';

  @override
  String get activityStatMaxSpeed => 'Maks. ātrums';

  @override
  String get activityStatElevationGain => 'Kāpums';

  @override
  String get activityStatHeartRate => 'Pulss';

  @override
  String get activityStatAvgHeartRate => 'Vid. pulss';

  @override
  String get activityStatPower => 'Jauda';

  @override
  String get activityStatAvgPower => 'Vid. jauda';

  @override
  String get activityStatCadence => 'Kadence';

  @override
  String get activityStatAvgCadence => 'Vid. kadence';

  @override
  String get activityStop => 'Apturēt';

  @override
  String get activityStopAndSave => 'Apturēt un saglabāt';

  @override
  String get activityStopConfirmMessage =>
      'Izvēlieties, vai saglabāt šo ierakstu vai to atmest.';

  @override
  String get activityStopConfirmTitle => 'Beigt aktivitāti?';

  @override
  String get activityStopping => 'Notiek apturēšana';

  @override
  String get activityTypeHike => 'Pārgājiens';

  @override
  String get activityTypeLabel => 'Aktivitātes veids';

  @override
  String get activityTypeOther => 'Cits';

  @override
  String get activityTypeRide => 'Riteņbraukšana';

  @override
  String get activityTypeRun => 'Skriešana';

  @override
  String get activityTypeWalk => 'Pastaiga';

  @override
  String get activityTypeTrailRun => 'Skriešana pa takām';

  @override
  String get activityTypeTrackRun => 'Skriešana stadionā';

  @override
  String get activityTypeGravelRide => 'Gravel riteņbraukšana';

  @override
  String get activityTypeMtbRide => 'Kalnu riteņbraukšana';

  @override
  String get activityTypeCommutingRide => 'Braukšana uz darbu';

  @override
  String get activityTypeEbikeRide => 'Elektrovelosipēds';

  @override
  String get activityTypeEbikeMountainRide => 'Elektriskais kalnu velosipēds';

  @override
  String get activityTypeSnowShoeing => 'Pārgājiens ar sniega kurpēm';

  @override
  String get activityTypeSailing => 'Burāšana';

  @override
  String get activityTypeRowing => 'Airēšana';

  @override
  String get activityTypeKayaking => 'Kajakošana';

  @override
  String get activityTypeStandUpPaddling => 'SUP dēļa airēšana';

  @override
  String get activityTypeSurf => 'Sērfošana';

  @override
  String get activityTypeWindsurf => 'Vindsērfings';

  @override
  String get activityTypeOpenWaterSwimming => 'Peldēšana atklātā ūdenī';

  @override
  String get activityTypeAlpineSki => 'Kalnu slēpošana';

  @override
  String get activityTypeNordicSki => 'Distanču slēpošana';

  @override
  String get activityTypeSnowboard => 'Snovbords';

  @override
  String get activityTypeIceSkate => 'Slidošana';

  @override
  String get activityTypeInlineSkating => 'Skrituļslidošana';

  @override
  String get activityTypeGroupRunning => 'Skriešana';

  @override
  String get activityTypeGroupCycling => 'Riteņbraukšana';

  @override
  String get activityTypeGroupWalking => 'Pastaigas un pārgājieni';

  @override
  String get activityTypeGroupWater => 'Ūdens sports';

  @override
  String get activityTypeGroupWinter => 'Ziemas sports';

  @override
  String get activityTypeMore => 'Vairāk aktivitāšu';

  @override
  String get activityUploadFailed => 'Augšupielāde neizdevās';

  @override
  String get activityUploadCleanupFailed =>
      'Augšupielādēts, bet tīrīšana neizdevās';

  @override
  String get activityUploadReady => 'Gatavs augšupielādei';

  @override
  String get activityUploadAwaitingSignIn =>
      'Saglabāts šajā ierīcē. Tas tiks augšupielādēts pēc pierakstīšanās.';

  @override
  String get activityUploaded => 'Augšupielādēts';

  @override
  String get activityUploading => 'Notiek augšupielāde';

  @override
  String get activityUploadStatusPending => 'Gaida';

  @override
  String get activityUploadStatusUploaded => 'Augšupielādēts';

  @override
  String get activityUploadStatusFailed => 'Neizdevās';

  @override
  String get activityHistoryTitle => 'Aktivitāšu vēsture';

  @override
  String get activityHistorySettingsSubtitle =>
      'Šajā ierīcē saglabātās pabeigtās aktivitātes';

  @override
  String get activityRetainUploadedFiles =>
      'Saglabāt augšupielādētos aktivitāšu failus';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Pēc augšupielādes saglabā pabeigtos aktivitāšu failus lietotnes privātajā krātuvē.';

  @override
  String get activityAutoPauseTitle => 'Automātiska pauze';

  @override
  String get activityAutoPauseSubtitle =>
      'Automātiski pauzē, kad pārstājat kustēties';

  @override
  String get activityAutoPauseToggleLabel => 'Automātiski pauzēt';

  @override
  String get activityAutoPauseToggleDescription =>
      'Ierakstīšana automātiski tiek pauzēta, kad pārstājat kustēties, un atsākta, tiklīdz atkal sākat kustēties.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Izvēlieties, cik ilgi bez kustības gaidīt pirms pauzes.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Arī Wear OS lietotne izmanto šo iestatījumu. Tā pauzē, tiklīdz apstājaties, bez aizkaves. Automātiskā pauze darbojas tikai aktivitātēm, ko pulkstenis atbalsta. Treniņš, kas pulkstenī jau notiek, saglabā iestatījumu, ar kuru tas sākās.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Arī Apple Watch lietotne izmanto šos iestatījumus. Treniņš, kas pulkstenī jau notiek, saglabā iestatījumu, ar kuru tas sākās.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds sekundes';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Pulss no Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Ieraksta pulsu no tādām ierīcēm kā AirPods Pro 3. Sākot ierakstu, tiek pabeigts citā lietotnē notiekošais treniņš. Netiek izmantots, kamēr ir pievienots Bluetooth pulsa sensors.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Vai izmantot pulsu no Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Tā tiek ierakstīts pulss no tādām ierīcēm kā AirPods Pro 3. iOS to atļauj tikai tad, kad Endurain notiek treniņš, un tas pabeidz citā lietotnē notiekošo treniņu. Vēlāk to varat mainīt šeit: Iestatījumi > Sensori.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Izmantot pulsu';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Neizmantot';

  @override
  String get activityAutoPausedIndicator => 'Automātiski pauzēts';

  @override
  String get activityPausedIndicator => 'Pauzēts';

  @override
  String get activityLiveActivityStale =>
      'Atveriet Endurain, lai turpinātu ierakstīšanu';

  @override
  String get startCountdownSettingsTitle => 'Sākuma atpakaļskaitīšana';

  @override
  String get startCountdownSettingsSubtitle =>
      'Atpakaļskaitīšana pirms ierakstīšanas sākuma';

  @override
  String get startCountdownToggleLabel => 'Skaitīt atpakaļ pirms sākuma';

  @override
  String get startCountdownToggleDescription =>
      'Dod laiku nolikt tālruni malā, pirms sākas ierakstīšana.';

  @override
  String get startCountdownDurationHelperText =>
      'Izvēlieties, cik ilgi ilgst atpakaļskaitīšana.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds sekundes';
  }

  @override
  String get startCountdownVoiceLabel => 'Nolasīt atpakaļskaitīšanu';

  @override
  String get startCountdownVoiceDescription =>
      'Nolasa pēdējās sekundes un paziņo, kad ierakstīšana ir sākusies.';

  @override
  String get activityStartCountdownTitle => 'Līdz ierakstīšanas sākumam';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Atlikušās sekundes: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Sākt tagad';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Ierakstīšana sākta';

  @override
  String get audioAnnouncementsAutoPaused => 'Ierakstīšana pauzēta';

  @override
  String get audioAnnouncementsAutoResumed => 'Ierakstīšana atsākta';

  @override
  String get activityHistoryEmpty =>
      'Šajā ierīcē nav saglabātu pabeigtu aktivitāšu.';

  @override
  String get activityHistoryLoadFailed =>
      'Neizdevās ielādēt lokālās aktivitātes.';

  @override
  String get activityHistoryRefresh => 'Atsvaidzināt';

  @override
  String get activityHistoryLocalActivities => 'Lokālās aktivitātes';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Ilgums: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Attālums: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Augšupielāde: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Ielādēt vairāk';

  @override
  String get activityHistoryDetailsTitle => 'Aktivitātes informācija';

  @override
  String get activityHistoryDetailsMissing =>
      'Šī lokālā aktivitāte vairs nav pieejama.';

  @override
  String get activityHistorySummary => 'Kopsavilkums';

  @override
  String get activityHistoryActions => 'Darbības';

  @override
  String get activityHistoryType => 'Veids';

  @override
  String get activityHistoryStartedAt => 'Sākts';

  @override
  String get activityHistoryEndedAt => 'Beidzies';

  @override
  String get activityHistoryDurationLabel => 'Ilgums';

  @override
  String get activityHistoryDistanceLabel => 'Attālums';

  @override
  String get activityHistoryAverageSpeed => 'Vidējais ātrums';

  @override
  String get activityHistoryPointCount => 'GPS punkti';

  @override
  String get activityHistoryUploadStatusLabel => 'Augšupielāde';

  @override
  String get activityHistoryFileStatus => 'Aktivitātes fails';

  @override
  String get activityRouteMapSemanticsLabel => 'Aktivitātes maršruta karte';

  @override
  String get activityHistoryFileAvailable => 'Saglabāts šajā ierīcē';

  @override
  String get activityHistoryFileMissing => 'Nav pieejams šajā ierīcē';

  @override
  String get recordTab => 'Ierakstīt';

  @override
  String get myLocation => 'Mana atrašanās vieta';

  @override
  String get mapSemanticsLabel =>
      'Jūsu atrašanās vietas un ierakstītā maršruta karte';

  @override
  String get settingsTab => 'Iestatījumi';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® ir João Vitória Silva reģistrēta preču zīme.';

  @override
  String get settingsScreen => 'Iestatījumi';

  @override
  String get settingsSectionAccount => 'Konts';

  @override
  String get settingsSectionGeneral => 'Vispārīgi';

  @override
  String get settingsSectionRecording => 'Ierakstīšana';

  @override
  String get settingsSectionDevices => 'Ierīces un integrācijas';

  @override
  String get settingsSectionData => 'Dati';

  @override
  String get settingsSectionPrivacySupport => 'Privātums un atbalsts';

  @override
  String get deviceAccessTitle => 'Ierīces piekļuve';

  @override
  String get deviceAccessSubtitle =>
      'Pārvaldiet piekļuvi atrašanās vietas un veselības datiem';

  @override
  String get deviceAccessLocationSection => 'Atrašanās vieta';

  @override
  String get deviceAccessHealthSection => 'Veselības dati';

  @override
  String get deviceAccessLocationTitle => 'Piekļuve atrašanās vietai';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Piekļuve Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Atļauts';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth ir izslēgts';

  @override
  String get deviceAccessBluetoothBlocked => 'Bloķēts sistēmas iestatījumos';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Nav atļauts';

  @override
  String get deviceAccessBluetoothUnavailable => 'Nav pieejams šajā ierīcē';

  @override
  String get deviceAccessChecking => 'Notiek piekļuves pārbaude…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Atrašanās vietas pakalpojumi ir izslēgti';

  @override
  String get deviceAccessLocationAlways => 'Atļauts vienmēr';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Atļauts lietotnes lietošanas laikā';

  @override
  String get deviceAccessLocationApproximate =>
      'Atļauts, tikai aptuvena atrašanās vieta';

  @override
  String get deviceAccessLocationBlocked => 'Bloķēts sistēmas iestatījumos';

  @override
  String get deviceAccessLocationNotAllowed => 'Nav atļauts';

  @override
  String get deviceAccessHealthUnavailable => 'Nav pieejams šajā ierīcē';

  @override
  String get deviceAccessHealthRequired => 'Nepieciešams Health Connect';

  @override
  String get deviceAccessHealthSetUp => 'Piekļuve veselības datiem iestatīta';

  @override
  String get deviceAccessHealthNeedsAttention => 'Piekļuvei jāpievērš uzmanība';

  @override
  String get deviceAccessHealthNotAllowed => 'Nav atļauts';

  @override
  String get language => 'Valoda';

  @override
  String get languageSystemDefault => 'Sistēmas noklusējums';

  @override
  String get serverSettings => 'Serveris';

  @override
  String get signInConnectServer => 'Pieteikties';

  @override
  String get signInConnectServerSubtitle =>
      'Ierakstiet bezsaistē tagad un sinhronizējiet aktivitātes vēlāk';

  @override
  String get serverSettingsTitle => 'Servera iestatījumi';

  @override
  String connectedToServer(String server) {
    return 'Izveidots savienojums ar $server';
  }

  @override
  String get loggedIn => 'Pieteicies';

  @override
  String get serverNotSecure => 'Nav drošs (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Jūsu Endurain serveris ir jāatjaunina uz versiju $minimumVersion vai jaunāku. Līdz tam aktivitātes paliek šajā tālrunī un tiks augšupielādētas pēc atjaunināšanas.';
  }

  @override
  String get serverSignInHintBanner =>
      'Aktivitātes tiek saglabātas šajā tālrunī. Piesakieties savā Endurain serverī, lai tās augšupielādētu.';

  @override
  String get serverSignInHintDismiss => 'Paslēpt';

  @override
  String get notConfigured => 'Nav konfigurēts';

  @override
  String get notLoggedIn => 'Neesat pieteicies';

  @override
  String get serverUrl => 'Servera URL';

  @override
  String get serverProtocol => 'Protokols';

  @override
  String get serverUrlHint => 'piemers.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Pierakstīšanās: $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Nedrošs savienojums';

  @override
  String get warnHttpServerUrlMessage =>
      'Šis servera URL izmanto vienkāršu HTTP. Jūsu pieteikšanās akreditācijas dati un dati tiks pārsūtīti bez šifrēšanas. Turpiniet tikai tad, ja saprotat un pieņemat risku.';

  @override
  String get warnHttpServerUrlConfirm => 'Tomēr turpināt';

  @override
  String get tileServerUrl => 'Kartes elementu servera URL';

  @override
  String get mapTilesSettingsTitle => 'Kartes elementi';

  @override
  String get mapTilesSettingsSubtitle => 'Elementu serveris karšu zīmēšanai';

  @override
  String get mapTilesSettingsNote =>
      'Attiecas, kamēr esat savienots ar šo serveri. Atkārtoti piesakoties, to aizstāj jūsu servera elementu iestatījums, ja tāds ir.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Neizdevās ielādēt kartes elementu iestatījumu.';

  @override
  String get tryAgain => 'Mēģināt vēlreiz';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Cits elementu servera resursdators';

  @override
  String get tileServerHostWarningMessage =>
      'Elementu servera resursdators atšķiras no jūsu Endurain servera resursdatora. Elementi tiks ielādēti no trešās puses servera. Vai vēlaties turpināt?';

  @override
  String get savedSuccessfully => 'Iestatījumi veiksmīgi saglabāti';

  @override
  String get diagnostics => 'Diagnostika';

  @override
  String get diagnosticsSubtitle => 'Lokālais avāriju konteksts';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Privātuma politika';

  @override
  String get privacyPolicySubtitle => 'Kā Endurain apstrādā jūsu datus';

  @override
  String get openLinkFailed => 'Neizdevās atvērt saiti';

  @override
  String get diagnosticsTitle => 'Diagnostika';

  @override
  String get diagnosticsCollection => 'Vākšana';

  @override
  String get diagnosticsEnable => 'Vākt diagnostiku';

  @override
  String get diagnosticsEnableSubtitle =>
      'Saglabāt jaunākos lietotnes notikumus un kļūdas šajā ierīcē';

  @override
  String get diagnosticsDisabled =>
      'Diagnostikas vākšana ir izslēgta. Ieslēdziet to, lai sāktu reģistrēt lietotnes notikumus un kļūdas šajā ierīcē.';

  @override
  String get diagnosticsEmpty => 'Vēl nav tverti diagnostikas dati.';

  @override
  String get diagnosticsCopy => 'Kopēt';

  @override
  String get diagnosticsCopied => 'Diagnostika nokopēta';

  @override
  String get diagnosticsClear => 'Notīrīt';

  @override
  String get diagnosticsCleared => 'Diagnostika notīrīta';

  @override
  String get diagnosticsSummary => 'Kopsavilkums';

  @override
  String get diagnosticsLastUpdated => 'Pēdējoreiz atjaunināts';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Notikumi: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Kļūdas: $count';
  }

  @override
  String get diagnosticsEvents => 'Notikumi';

  @override
  String get diagnosticsNoEvents => 'Nav tvertu notikumu';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Notikums: $event';
  }

  @override
  String get diagnosticsErrors => 'Kļūdas';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Kļūda: $type';
  }

  @override
  String get diagnosticsActions => 'Darbības';

  @override
  String get diagnosticsRawReport => 'Neapstrādāts pārskats';

  @override
  String get healthSyncSettingsTitle => 'Veselības sinhronizācija';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importējiet treniņus no savas veselības platformas';

  @override
  String get healthSyncScreenTitle => 'Veselības sinhronizācija';

  @override
  String get healthAccessScreenTitle => 'Piekļuve veselības datiem';

  @override
  String get healthAccessSettingsSubtitle =>
      'Saglabāt ierakstus un importēt treniņus';

  @override
  String get healthAccessSaveSection => 'Saglabāšana';

  @override
  String get healthAccessImportSection => 'Importēšana';

  @override
  String get healthAccessImportSignedOut =>
      'Lai importētu treniņus, pierakstieties Endurain serverī.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS nepasaka lietotnēm, vai tās drīkst lasīt Veselības datus. Ja importējot trūkst treniņu, pārbaudiet Endurain lasīšanas piekļuvi lietotnē Veselība.';

  @override
  String get healthAccessHowToChange => 'Kā mainīt piekļuvi';

  @override
  String get healthAccessHowToChangeIos =>
      'Atveriet lietotni Veselība, pieskarieties savam profila attēlam, pēc tam vienumam Lietotnes un pakalpojumi, un atlasiet Endurain. Ieslēdziet, ko Endurain drīkst kopīgot, lai saglabātu jūsu ierakstus, un ko drīkst lasīt, lai importētu jūsu treniņus.';

  @override
  String get healthAccessAllow => 'Atļaut piekļuvi';

  @override
  String get healthAccessWorkouts => 'Treniņi';

  @override
  String get healthAccessWorkoutRoutes => 'Treniņu maršruti';

  @override
  String get healthAccessHeartRate => 'Pulss';

  @override
  String get healthAccessDistance => 'Attālums';

  @override
  String get healthAccessEnergy => 'Sadedzinātā enerģija';

  @override
  String get healthAccessAllowed => 'Atļauts';

  @override
  String get healthAccessNeedsAttention => 'Nepieciešama uzmanība';

  @override
  String get healthAccessManagedBySystem =>
      'Tiek pārvaldīts sistēmas iestatījumos';

  @override
  String get healthAccessBlockedTitle =>
      'Atļaujiet piekļuvi lietotnē Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect pārtrauc jautāt, ja piekļuve divreiz ir noraidīta. Atveriet Health Connect, lai ļautu Endurain saglabāt un lasīt treniņus, maršrutus, attālumu un sirdsdarbību.';

  @override
  String get healthAccessOpenHealthConnect => 'Atvērt Health Connect';

  @override
  String get healthSyncAuthorize => 'Sākt importēšanu';

  @override
  String get healthSyncInstallProvider => 'Instalēt Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Lai sinhronizētu treniņus, ir nepieciešams Health Connect. Instalējiet to, lai turpinātu.';

  @override
  String get healthSyncUnsupported =>
      'Veselības sinhronizācija šajā ierīcē nav pieejama.';

  @override
  String get healthSyncSelectAll => 'Atlasīt visu';

  @override
  String get healthSyncClearSelection => 'Notīrīt';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importēt atlasītos ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importēti $count treniņi.',
      one: 'Importēts $count treniņš.',
      zero: 'Importēti $count treniņi.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Nav GPS maršruta';

  @override
  String get healthSyncRouteWithheldLabel => 'Nepieciešama piekļuve maršrutam';

  @override
  String get healthSyncEmptyState =>
      'Atlasītajā periodā nav atrasts neviens treniņš.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Ja trūkst kāda treniņa, lietotnē Veselība pārbaudiet, vai Endurain ir atļauts lasīt treniņus. iOS nepaziņo Endurain, ja šī piekļuve ir izslēgta.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Dažus treniņus nevar importēt, kamēr nav piešķirta piekļuve treniņu maršrutiem. Atveriet Health Connect → Atļaujas un atļaujiet Endurain piekļūt treniņu maršrutiem.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Treniņi ārpus telpām bez GPS maršruta tiek augšupielādēti bez kartes. Ja lietotne Veselība kādam no tiem rāda maršrutu, lietotnē Veselība atveriet savu profilu, pēc tam Lietotnes un pakalpojumi, atlasiet Endurain un ieslēdziet Treniņu maršrutus.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Dažu vecāku treniņu var trūkt. Ja neatļausiet “Piekļuve iepriekšējiem datiem”, Health Connect kopīgos tikai treniņus, sākot no 30 dienām pirms brīža, kad pirmo reizi piešķīrāt Endurain piekļuvi.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Vecāki treniņi netiek rādīti, jo Endurain drīkst lasīt tikai jūsu neseno Veselības vēsturi. Lai tos importētu, atveriet lietotni Veselība, pieskarieties savam profila attēlam, pēc tam vienumam Lietotnes un pakalpojumi, atlasiet Endurain un ļaujiet tai lasīt visu jūsu vēsturi.';

  @override
  String get healthSyncReviewAccess => 'Pārskatīt piekļuvi';

  @override
  String get healthSyncAutoSyncTitle => 'Importēt automātiski';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Jaunus treniņus, atverot lietotni, un, ja atļauts, fonā.';

  @override
  String get healthSyncStopImporting => 'Pārtraukt importēšanu';

  @override
  String get healthSyncStopImportingTitle =>
      'Vai pārtraukt treniņu importēšanu?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automātiskā importēšana tiek izslēgta, un šis tālrunis aizmirst, kurus treniņus tas importēja šim serverim. Importētās aktivitātes paliek jūsu vēsturē, un Endurain saglabā piekļuvi veselības datiem.';

  @override
  String get healthSyncBadgeNonImportable => 'Neimportējams';

  @override
  String get healthSaveToggleLabel => 'Saglabāt ierakstus';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Katrs šajā iPhone ierakstītais treniņš tiek pievienots Apple Health ar maršrutu, attālumu un sirdsdarbību. Apple Watch savus treniņus saglabā pats.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Katrs šajā tālrunī vai Wear OS pulkstenī ierakstītais treniņš tiek pievienots Health Connect ar maršrutu, attālumu un sirdsdarbību.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain nav atļauts saglabāt treniņus.';

  @override
  String get healthSyncViewAvailable => 'Pieejami';

  @override
  String get healthSyncViewImported => 'Importēti';

  @override
  String get healthSyncDateRange => 'Treniņu periods';

  @override
  String get healthSyncRange30Days => 'Pēdējās 30 dienas';

  @override
  String get healthSyncRange3Months => 'Pēdējie 3 mēneši';

  @override
  String get healthSyncRange6Months => 'Pēdējie 6 mēneši';

  @override
  String get healthSyncRangeYear => 'Pēdējais gads';

  @override
  String get healthSyncRangeAll => 'Visa vēsture';

  @override
  String get healthSyncRangeCustom => 'Pielāgots periods';

  @override
  String get healthSyncImportedEmpty =>
      'Šim savienojumam nav importētu treniņu.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importēts: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Atjaunot';

  @override
  String get healthTab => 'Veselība';

  @override
  String get healthGroupRecovery => 'Atjaunošanās';

  @override
  String get healthGroupBody => 'Ķermenis';

  @override
  String get healthGroupHabits => 'Ikdienas paradumi';

  @override
  String get healthMetricSleep => 'Miegs';

  @override
  String get healthMetricRestingHeartRate => 'Miera sirdsdarbība';

  @override
  String get healthMetricOvernightHrv => 'Nakts HRV';

  @override
  String get healthMetricSkinTemperature => 'Ādas temperatūra';

  @override
  String get healthMetricWeight => 'Svars';

  @override
  String get healthMetricSteps => 'Soļi';

  @override
  String get healthMetricWater => 'Ūdens';

  @override
  String get healthMetricFasting => 'Badošanās';

  @override
  String get healthMetricBowelMovements => 'Vēdera izeja';

  @override
  String get healthFromBaseline => 'No jūsu ierastā līmeņa';

  @override
  String get healthNoDataToday => 'Šodien nav datu';

  @override
  String get healthNoDataYet => 'Datu vēl nav';

  @override
  String healthTarget(String value) {
    return 'Mērķis: $value';
  }

  @override
  String get healthNoTarget => 'Nav mērķa';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent no $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Šodien';

  @override
  String get healthYesterday => 'Vakar';

  @override
  String healthCountToday(String count) {
    return 'Šodien: $count';
  }

  @override
  String get healthLastFast => 'Pēdējā badošanās';

  @override
  String get healthNotFasting => 'Badošanās nenotiek';

  @override
  String get healthRangeWeek => '7 d.';

  @override
  String get healthRangeMonth => '30 d.';

  @override
  String get healthRangeQuarter => '90 d.';

  @override
  String get healthRangeYear => 'Gads';

  @override
  String get healthRangeAll => 'Viss';

  @override
  String healthAveragePerDay(String period) {
    return 'Vidēji dienā, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Vidēji, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Jaunākais, $day';
  }

  @override
  String get healthBestDay => 'Labākā diena';

  @override
  String get healthBestWeek => 'Labākā nedēļa';

  @override
  String get healthBestMonth => 'Labākais mēnesis';

  @override
  String get healthLongestNight => 'Garākā nakts';

  @override
  String get healthLowest => 'Zemākā';

  @override
  String get healthHighest => 'Augstākā';

  @override
  String get healthDaysOnTarget => 'Dienas ar sasniegtu mērķi';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count no $total';
  }

  @override
  String get healthWeightChange => 'Izmaiņas';

  @override
  String get healthBodyFat => 'Ķermeņa tauki';

  @override
  String get healthDays => 'Dienas';

  @override
  String get healthNights => 'Naktis';

  @override
  String get healthEntries => 'Ieraksti';

  @override
  String get healthFasts => 'Badošanās reizes';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count citi avoti',
      one: '$count cits avots',
      zero: '$count citu avotu',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Ievadīts Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin, izmantojot $app';
  }

  @override
  String get healthSourceUnnamed => 'Avots bez nosaukuma';

  @override
  String get healthWeeklyAverages => 'Katrs punkts ir nedēļas vidējā diena.';

  @override
  String get healthMonthlyAverages => 'Katrs punkts ir mēneša vidējā diena.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jūsu serveris rāda veselības datus par pēdējām $count dienām.',
      one: 'Jūsu serveris rāda veselības datus par pēdējo $count dienu.',
      zero: 'Jūsu serveris rāda veselības datus par pēdējām $count dienām.',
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
    return '$metric, $period. Vidēji $average, zemākā vērtība $lowest, augstākā $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, nesenā tendence';
  }

  @override
  String get healthNoRecords => 'Šajā periodā nav ierakstu';

  @override
  String get healthGuestTitle => 'Jūsu veselības dati vienuviet';

  @override
  String get healthGuestMessage =>
      'Piesakieties Endurain serverī, lai redzētu savu miegu, svaru, soļus un daudz ko citu.';

  @override
  String get healthServerTooOldTitle => 'Atjauniniet serveri';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Jūsu veselības dati būs redzami šeit, kad serveris būs atjaunināts. Tajā darbojas Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Veselības datu vēl nav';

  @override
  String get healthLoadFailedTitle => 'Neizdevās ielādēt jūsu veselības datus';

  @override
  String get healthRefreshFailed =>
      'Neizdevās atsvaidzināt. Šīs vērtības ir no iepriekšējās reizes.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Miegā no $start līdz $end';
  }

  @override
  String get healthAsleep => 'Miegā';

  @override
  String healthSleepScore(String score) {
    return 'Vērtējums: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Vērtējums: $score, aprēķināja Endurain';
  }

  @override
  String get healthStageAwake => 'Nomodā';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Vieglais';

  @override
  String get healthStageDeep => 'Dziļais';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reizes',
      one: '$count reize',
      zero: '$count reižu',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Miega stadijas no $start līdz $end';
  }

  @override
  String get healthDuringTheNight => 'Nakts laikā';

  @override
  String get healthHeartRate => 'Pulss';

  @override
  String get healthBloodOxygen => 'Asins skābeklis';

  @override
  String get healthBreathing => 'Elpošana';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return 'No $low līdz $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Zemākā vērtība: $value';
  }

  @override
  String get healthHrvBalanced => 'Līdzsvarots';

  @override
  String get healthHrvUnbalanced => 'Nelīdzsvarots';

  @override
  String get healthHrvLow => 'Zems';

  @override
  String get healthHrvPoor => 'Vājš';

  @override
  String get healthFastInProgress => 'Notiek badošanās';

  @override
  String healthFastStarted(String time) {
    return 'Sākta: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Mērķi sasniegsiet: $time';
  }

  @override
  String get healthFastTargetReached => 'Mērķis sasniegts';

  @override
  String get healthFastTotal => 'Badošanās reizes';

  @override
  String get healthFastStreak => 'Pašreizējā sērija';

  @override
  String get healthFastLongestStreak => 'Garākā sērija';

  @override
  String get healthFastAverage => 'Vidējais ilgums';

  @override
  String get healthFastTime => 'Kopējais laiks';

  @override
  String get healthFastCompletion => 'Pabeigtas';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dienas',
      one: '$count diena',
      zero: '$count dienu',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Viena ēdienreize dienā';

  @override
  String get healthFastCustom => 'Pielāgots';

  @override
  String get healthFastStatusInProgress => 'Notiek';

  @override
  String get healthFastStatusCompleted => 'Pabeigta';

  @override
  String get healthFastStatusBroken => 'Pārtraukta';

  @override
  String get healthFastStatusCancelled => 'Atcelta';

  @override
  String get healthFastsEmpty => 'Vēl nav badošanās';

  @override
  String healthBristolType(String type) {
    return 'Bristoles $type. tips';
  }

  @override
  String get healthStoolBrown => 'Brūns';

  @override
  String get healthStoolDarkBrown => 'Tumši brūns';

  @override
  String get healthStoolLightBrown => 'Gaiši brūns';

  @override
  String get healthStoolYellow => 'Dzeltens';

  @override
  String get healthStoolGreen => 'Zaļš';

  @override
  String get healthStoolBlack => 'Melns';

  @override
  String get healthStoolRed => 'Sarkans';

  @override
  String get healthStoolWhite => 'Balts';

  @override
  String healthWaterOwnNow(String value) {
    return 'Pagaidām $value';
  }

  @override
  String get healthAddComposition => 'Pievienot ķermeņa uzbūvi';

  @override
  String get healthAddStages => 'Pievienot miega stadijas';

  @override
  String get healthEnterTotal => 'Ievadīt kopējo daudzumu';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Šis laiks vēl nav pienācis.';

  @override
  String get healthWaterTotal => 'Kopā dienā';

  @override
  String get healthFastLength => 'Ilgums';

  @override
  String get healthOrderUnsavedTitle => 'Vai atmest jauno secību?';

  @override
  String get healthOrderUnsavedMessage => 'Tā vēl nav saglabāta.';

  @override
  String get healthLogTitle => 'Ko vēlaties reģistrēt?';

  @override
  String get healthLogEntry => 'Pievienot ierakstu';

  @override
  String healthLogMetric(String metric) {
    return 'Reģistrēt: $metric';
  }

  @override
  String get healthEditEntry => 'Rediģēt ierakstu';

  @override
  String get healthDeleteEntry => 'Dzēst ierakstu';

  @override
  String get healthDeleteTitle => 'Vai dzēst šo ierakstu?';

  @override
  String get healthDeleteMessage =>
      'Ieraksts tiks dzēsts no jūsu servera. Šo darbību nevar atsaukt.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Ieraksts tiks dzēsts no jūsu servera, bet ne no avota „$source“. Šo darbību nevar atsaukt.';
  }

  @override
  String get healthDelete => 'Dzēst';

  @override
  String get healthDay => 'Diena';

  @override
  String get healthWokeUpOn => 'Pamošanās diena';

  @override
  String get healthEmptyMessage =>
      'Pievienojiet pirmo ierakstu vai importējiet to, kas jau ir jūsu tālrunī.';

  @override
  String healthSaveValue(String value) {
    return 'Saglabāt: $value';
  }

  @override
  String get healthFieldRequired => 'Ievadiet vērtību.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Ievadiet vērtību no $lowest līdz $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Tiks saglabāts kā jūsu ieraksts. Tad Endurain to izmantos avota „$source“ vietā, ja vien avotu secībā nepārvietosiet avotu „$source“ uz pirmo vietu.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Pagaidām $value, avots: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Ķermeņa ūdens';

  @override
  String get healthMuscleMass => 'Muskuļu masa';

  @override
  String get healthBoneMass => 'Kaulu masa';

  @override
  String get healthFellAsleep => 'Aizmigšana';

  @override
  String get healthWokeUp => 'Pamošanās';

  @override
  String get healthTimeAsleep => 'Miega ilgums';

  @override
  String get healthHours => 'Stundas';

  @override
  String get healthMinutes => 'Minūtes';

  @override
  String get healthSleepTooLong => 'Tas ir ilgāk nekā nakts.';

  @override
  String get healthStagesTooLong =>
      'Dziļais, vieglais un REM miegs kopā pārsniedz miega ilgumu.';

  @override
  String get healthNotSet => 'Nav iestatīts';

  @override
  String get healthDateTime => 'Datums un laiks';

  @override
  String get healthStoolType => 'Bristoles izkārnījumu tips';

  @override
  String get healthBristol1 => '1. Atsevišķi cieti gabaliņi';

  @override
  String get healthBristol2 => '2. Desveida, ar kunkuļiem';

  @override
  String get healthBristol3 => '3. Desveida, ar plaisām';

  @override
  String get healthBristol4 => '4. Desveida, gludi un mīksti';

  @override
  String get healthBristol5 => '5. Mīksti gabaliņi ar skaidrām malām';

  @override
  String get healthBristol6 => '6. Putraini, ar nelīdzenām malām';

  @override
  String get healthBristol7 => '7. Šķidri';

  @override
  String get healthStoolColor => 'Krāsa';

  @override
  String get healthNotes => 'Piezīmes';

  @override
  String get healthStartFast => 'Sākt badošanos';

  @override
  String get healthEditFast => 'Rediģēt badošanos';

  @override
  String get healthFastType => 'Badošanās veids';

  @override
  String get healthFastStart => 'Sākums';

  @override
  String get healthFastEnd => 'Beigas';

  @override
  String get healthFastResult => 'Rezultāts';

  @override
  String get healthFastEndBeforeStart => 'Beigām jābūt pēc sākuma.';

  @override
  String get healthCompleteFast => 'Pabeigt badošanos';

  @override
  String get healthBreakFast => 'Beigt agrāk';

  @override
  String get healthBreakFastTitle => 'Vai beigt šo badošanos agrāk?';

  @override
  String get healthBreakFastMessage =>
      'Tā beigsies tagad un tiks saglabāta kā pārtraukta.';

  @override
  String get healthCancelFast => 'Atcelt badošanos';

  @override
  String get healthCancelFastTitle => 'Vai atcelt šo badošanos?';

  @override
  String get healthCancelFastMessage =>
      'Tā beigsies tagad un tiks saglabāta kā atcelta.';

  @override
  String get healthKeepFasting => 'Turpināt badoties';

  @override
  String get healthSetTarget => 'Iestatīt mērķi';

  @override
  String healthTargetTitle(String metric) {
    return 'Mērķis: $metric';
  }

  @override
  String get healthTargetPerDay => 'Dienā';

  @override
  String get healthTargetHint => 'Atstājiet tukšu, ja mērķi nevēlaties.';

  @override
  String get healthUsed => 'Izmantota';

  @override
  String get healthDaySourcesNote =>
      'Endurain izmanto pirmo avotu jūsu secībā, kuram ir vērtība.';

  @override
  String get healthChangeOrder => 'Mainīt avotu secību';

  @override
  String get healthSources => 'Avoti';

  @override
  String get healthSourcesSubtitle =>
      'No kurienes nāk jūsu dati un kas tiek izmantots vispirms';

  @override
  String get healthSourcesOrderNote =>
      'Ja dienai ir vairākas vērtības, tiek izmantots pirmais avots šajā sarakstā, kuram ir vērtība. Tas attiecas arī uz iepriekšējām dienām.';

  @override
  String get healthSaveOrder => 'Saglabāt secību';

  @override
  String get healthOrderSaved => 'Secība saglabāta.';

  @override
  String get healthYourSources => 'Jūsu avoti';

  @override
  String healthSourceSince(String date) {
    return 'Kopš: $date';
  }

  @override
  String get healthRenameSource => 'Pārdēvēt avotu';

  @override
  String get healthSourceName => 'Nosaukums';

  @override
  String get healthSourceNameHint =>
      'Atstājiet tukšu, lai izmantotu pašas lietotnes nosaukumu.';

  @override
  String get sensorsTitle => 'Sensori';

  @override
  String get sensorsSettingsSubtitle => 'Pulsa mērītāji un citi ārējie sensori';

  @override
  String get sensorsHeartRateSection => 'Pulss';

  @override
  String get sensorsHeartRateHelp =>
      'Savienojiet pārī Bluetooth pulsa mērītāju, lai reāllaikā redzētu savu pulsu.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth ir izslēgts. Ieslēdziet to, lai savienotu sensoru.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Atļaujiet piekļuvi Bluetooth, lai savienotu sensoru.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Šī ierīce neatbalsta Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Meklēt sensorus';

  @override
  String get sensorsScanning => 'Meklē…';

  @override
  String get sensorsStopScan => 'Apturēt';

  @override
  String get sensorsNoDevices => 'Pulsa sensori vēl nav atrasti.';

  @override
  String get sensorsAvailableSection => 'Pieejamie sensori';

  @override
  String get sensorsSavedSection => 'Saglabātais sensors';

  @override
  String get sensorsConnect => 'Savienot';

  @override
  String get sensorsConnecting => 'Savieno…';

  @override
  String get sensorsConnected => 'Savienots';

  @override
  String get sensorsDisconnect => 'Atvienot';

  @override
  String get sensorsForget => 'Aizmirst';

  @override
  String get sensorsConnectionFailed => 'Neizdevās savienot. Mēģiniet vēlreiz.';

  @override
  String get sensorsPermissionRequired =>
      'Lai atrastu sensorus, nepieciešama Bluetooth atļauja.';

  @override
  String get sensorsUnknownDevice => 'Nezināms sensors';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Jauda';

  @override
  String get sensorsPowerHelp =>
      'Savienojiet pārī Bluetooth jaudas mērītāju, lai reāllaikā redzētu savu jaudu.';

  @override
  String get sensorsNoPowerDevices => 'Jaudas mērītāji vēl nav atrasti.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadence';

  @override
  String get sensorsCadenceHelp =>
      'Savienojiet pārī Bluetooth kadences sensoru, lai reāllaikā redzētu savu kadenci.';

  @override
  String get sensorsNoCadenceDevices => 'Kadences sensori vēl nav atrasti.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Attālināta avāriju ziņošana';

  @override
  String get diagnosticsRemoteEnable => 'Sūtīt avāriju ziņojumus';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Sūtiet avāriju un kļūdu ziņojumus uz diagnostikas serveri. Tas ir neatkarīgs no vietējās diagnostikas; varat iespējot abus, vienu vai nevienu.';

  @override
  String get diagnosticsRemoteActive => 'Avāriju ziņojumi tiek sūtīti';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Attālināta avāriju ziņošana šajā versijā nav pieejama.';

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
  String get unitsTitle => 'Mērvienības';

  @override
  String get unitsSubtitle => 'Attāluma, ātruma, augstuma un svara mērvienības';

  @override
  String get unitsSystemDefault => 'Sekot ierīces reģionam';

  @override
  String get unitsMetric => 'Metriskā (km, kg)';

  @override
  String get unitsImperial => 'Imperiālā (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Serveris mēģināja novirzīt uz nedrošu savienojumu. Pieprasījums tika bloķēts, lai aizsargātu jūsu akreditācijas datus.';

  @override
  String get errorTooManyRedirects =>
      'Serveris novirzīja pārāk daudz reižu. Pārbaudiet servera adresi.';

  @override
  String get audioAnnouncementsTitle => 'Balss paziņojumi';

  @override
  String get audioAnnouncementsSubtitle =>
      'Balss atjauninājumi par attālumu, laiku, tempu vai ātrumu';

  @override
  String get audioAnnouncementsMasterSwitch => 'Paziņot aktivitātes progresu';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Ieraksta laikā balsī paziņo attālumu, laiku, tempu vai ātrumu';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Klusināt citu skaņu runāšanas laikā';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Īslaicīgi samazina citas skaņas skaļumu katra paziņojuma laikā';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Paziņot šo aktivitāšu laikā';

  @override
  String get audioAnnouncementsByDistance => 'Attālums';

  @override
  String get audioAnnouncementsByTime => 'Laiks';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Ik pēc $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Ik pēc $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Samazināt intervālu';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Palielināt intervālu';

  @override
  String get audioAnnouncementsPreview => 'Klausīties paraugu';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Paziņojuma paraugs šajā ierīcē nav pieejams';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Izmaiņas tiks piemērotas nākamajā ierakstā.';

  @override
  String get recordingViewStats => 'Statistika';

  @override
  String get activitySplitCurrent => 'Pašreizējais posms';

  @override
  String get activitySplitLast => 'Pēdējais posms';

  @override
  String get activityLap => 'Aplis';

  @override
  String activityLapNumber(int number) {
    return 'Aplis $number';
  }

  @override
  String get activityLapLast => 'Pēdējais aplis';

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
  String get activityLapsHeading => 'Apļi';

  @override
  String get recordingScreenSettingsTitle => 'Ieraksta ekrāns';

  @override
  String get recordingScreenSettingsSubtitle => 'Ko ieraksts rāda sākot';

  @override
  String get recordingScreenSettingsDescription =>
      'Izvēlieties skatu, ar kādu sākas jauns ieraksts. Jebkurā brīdī varat pārslēgties starp statistiku un karti; pārslēgšanās šo iestatījumu nemaina.';

  @override
  String get splitSettingsTitle => 'Posmi';

  @override
  String get splitSettingsSubtitle => 'Posma garums katrai aktivitātei';

  @override
  String get splitSettingsDescription =>
      'Posmi tiek rādīti ieraksta laikā, un paziņojumi tiek izrunāti katra posma beigās.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Iecienītās aktivitātes';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Aktivitātes, kas parādītas vispirms';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Šīs četras aktivitātes tiek parādītas vispirms, kad izvēlaties aktivitāti, lietotnē un pulkstenī. Pārējās ir sadaļā Vairāk aktivitāšu.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Iecienītā $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Paziņojumi tiek izrunāti katra posma beigās. Posma garumu iestatiet sadaļā Posmi.';

  @override
  String get recordingViewMap => 'Karte';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Attālums $distance. Laiks $duration. Aplis: $lapMetric. Kopā: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Nav tempa';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value uz kilometru';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value uz jūdzi';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Aplis $lap. Laiks $duration. Attālums $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Piesakieties vēlreiz, lai importētu savus veselības datus.';

  @override
  String get errorHealthDataImportFailed =>
      'Nevarēja importēt jūsu veselības datus. Mēģiniet vēlreiz.';

  @override
  String get errorHealthDataRefused => 'Serveris nepieņēma šo vērtību.';

  @override
  String get errorHealthDataSourceLimit =>
      'Jūsu kontā jau ir veselības dati no tik daudzām lietotnēm, cik serveris pieņem. Datus no jaunas lietotnes nevar importēt.';

  @override
  String get healthDataTitle => 'Ikdienas veselības dati';

  @override
  String get healthDataSettingsSubtitle =>
      'Importējiet soļus, miegu, svaru un ūdeni';

  @override
  String healthDataSetupIntro(String store) {
    return 'Izvēlieties, ko Endurain drīkst lasīt no $store un sūtīt uz jūsu serveri. Nekas netiek nosūtīts, kamēr nesākat importēšanu vai neieslēdzat automātisko importēšanu.';
  }

  @override
  String get healthDataTotalPerDay => 'Kopā dienā';

  @override
  String get healthDataSleepAndRecovery => 'Miegs un atjaunošanās';

  @override
  String get healthDataSleepDescription =>
      'Miega stadijas, pulss, miera pulss, HRV, asins skābeklis, elpošana un ādas temperatūra naktī';

  @override
  String get healthDataWeightDescription =>
      'Kopā ar ķermeņa taukiem, ja tie izmērīti';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Kopā ar ķermeņa taukiem un ķermeņa ūdeni, ja tie izmērīti';

  @override
  String get healthDataHowFarBack => 'Cik tālu pagātnē';

  @override
  String get healthDataRange90Days => 'Pēdējās 90 dienas';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Tiek sūtīts uz $server. Endurain šeit nekad nemaina jūsu $store datus.';
  }

  @override
  String get healthDataContinue => 'Turpināt';

  @override
  String get healthDataAutoSubtitle => 'Atverot lietotni un, ja atļauts, fonā';

  @override
  String get healthDataWhatToImport => 'Ko importēt';

  @override
  String get healthDataNothingSelected => 'Nekas nav atlasīts';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dienas ar soļiem',
      one: 'Diena ar soļiem',
      zero: 'Dienu ar soļiem',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Miega naktis',
      one: 'Miega nakts',
      zero: 'Miega nakšu',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Svara mērījumi',
      one: 'Svara mērījums',
      zero: 'Svara mērījumu',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dienas ar ūdeni',
      one: 'Diena ar ūdeni',
      zero: 'Dienu ar ūdeni',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Vēl nav importēts';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted soļi',
      one: '$formatted solis',
      zero: '$formatted soļu',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return 'Miegs: $duration';
  }

  @override
  String healthDataWaterValue(String volume) {
    return 'Ūdens: $volume';
  }

  @override
  String get healthDataImport => 'Importēt';

  @override
  String healthDataImportFrom(String store) {
    return 'Importēt no $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importēt $count dienas',
      one: 'Importēt $count dienu',
      zero: 'Importēt $count dienu',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importē dienas: $done no $total';
  }

  @override
  String get healthDataStop => 'Apturēt';

  @override
  String get healthDataStopping => 'Notiek apturēšana…';

  @override
  String get healthDataUpToDate => 'Viss ir aktuāls';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Pēdējā importēšana: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Pēdējā importēšana netika pabeigta';

  @override
  String get healthDataNoneFound =>
      'Šajās dienās veselības dati netika atrasti.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Iespējams, Endurain piekļuve ir izslēgta. iOS lietotnēm to nepaziņo.';

  @override
  String get healthDataHowToChangeIos =>
      'Atveriet lietotni Veselība, pieskarieties savam profila attēlam, pēc tam vienumam Lietotnes un pakalpojumi, un atlasiet Endurain. Ieslēdziet datus, kurus vēlaties importēt.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Nav atļauts lietotnē Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect kopīgo vecākas dienas tikai tad, ja atļaujat “Piekļuve iepriekšējiem datiem”.';

  @override
  String get healthDataHistoryLimitIos =>
      'Vecākas dienas netiek rādītas, jo Endurain drīkst lasīt tikai jūsu neseno Veselības vēsturi. Lai tās importētu, atveriet lietotni Veselība, pieskarieties savam profila attēlam, pēc tam vienumam Lietotnes un pakalpojumi, atlasiet Endurain un ļaujiet tai lasīt visu jūsu vēsturi.';

  @override
  String healthDataServerLimit(String date) {
    return 'Jūsu serveris pieņem veselības datus, sākot no $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dienas kopš $date. Importēšana aptver visu periodu.';
  }

  @override
  String get healthDataImportedEmpty => 'Vēl nekas nav importēts.';

  @override
  String get healthDataInstallDescription =>
      'Lai importētu veselības datus, ir nepieciešams Health Connect. Instalējiet vai atjauniniet to, lai turpinātu.';

  @override
  String get healthDataSignInTitle => 'Piesakieties vēlreiz, lai importētu';

  @override
  String get healthDataSignInMessage =>
      'Jūsu serverim jāzina, kura lietotne sūta šos datus. Jūs pierakstījāties, pirms Endurain sāka to norādīt.';

  @override
  String get healthDataSignInKeepsData =>
      'Jūsu ieraksti un iestatījumi paliek šajā tālrunī.';

  @override
  String get healthDataSignInButton => 'Pieteikties vēlreiz';

  @override
  String healthDataFromTo(String from, String to) {
    return 'No $from līdz $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Ādas temperatūras izmaiņas';
}
