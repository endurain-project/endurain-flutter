// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get error => 'Chyba';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Zrušiť';

  @override
  String get save => 'Uložiť';

  @override
  String get back => 'Späť';

  @override
  String get requiredField => 'Toto pole je povinné';

  @override
  String get invalidUrl => 'Zadajte platnú adresu URL';

  @override
  String get errorActivityUploadFailed => 'Aktivitu sa nepodarilo nahrať';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Aktivitu sa nepodarilo nahrať: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Formát súboru nie je podporovaný';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Súbor je poškodený alebo sa nedá prečítať';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'V súbore sa nenašli žiadne aktivity';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Pri importe aktivity sa vyskytla chyba. Skúste to znova.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Poskytovateľ aktivít momentálne nie je dostupný. Skúste to neskôr.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Nahrávanie aktivít ešte nie je nastavené';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Dočasný súbor aktivity sa nepodarilo odstrániť';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Súbor na nahranie aktivity sa nepodarilo pripraviť';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Túto miestnu aktivitu sa nepodarilo nájsť';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Miestnu aktivitu sa nepodarilo odstrániť';

  @override
  String get errorLocalDataDeleteFailed =>
      'Odhlásenie prebehlo, ale niektoré miestne údaje sa nepodarilo odstrániť';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Pred odstránením miestnych údajov dokončite alebo zahoďte aktuálny záznam';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Tieto údaje uložila novšia verzia aplikácie Endurain. Aktualizujte aplikáciu, aby ste ich mohli otvoriť.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Tento účet sa už odstraňuje';

  @override
  String get errorAccountDeletionFailed =>
      'Účet sa nepodarilo odstrániť. Skúste to znova';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Ste jediným správcom tohto servera. Pred odstránením účtu nastavte za správcu iného používateľa';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Údaje o vašom účte sa nepodarilo načítať. Skúste to znova';

  @override
  String get errorAccountDeletionStepUpFailed => 'Heslo alebo kód je nesprávne';

  @override
  String get errorActivityLocalGpxMissing =>
      'Miestny súbor aktivity nie je k dispozícii';

  @override
  String get errorActivityLocalLoadFailed =>
      'Miestne aktivity sa nepodarilo načítať';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Túto aktivitu sa nepodarilo uložiť';

  @override
  String get errorActivityLocalSaveFailed =>
      'Aktivitu sa nepodarilo uložiť miestne';

  @override
  String get errorFetchProvidersFailed =>
      'Poskytovateľov prihlásenia sa nepodarilo načítať';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Poskytovateľov prihlásenia sa nepodarilo načítať: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Nastavenia servera sa nepodarilo načítať';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Nastavenia servera sa nepodarilo načítať: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Tréning sa nepodarilo previesť na súbor aktivity';

  @override
  String get errorHealthImportFailed => 'Tréning sa nepodarilo importovať';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Tréning sa nepodarilo importovať: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Prístup k zdravotným údajom bol odmietnutý';

  @override
  String get errorHealthUnavailable =>
      'Zdravotné údaje nie sú na tomto zariadení k dispozícii';

  @override
  String get errorHealthReadFailed => 'Nepodarilo sa prečítať zdravotné údaje';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Vaše zdravotné údaje sa nepodarilo načítať. Skúste to znova.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Zmenu sa nepodarilo uložiť. Skúste to znova.';

  @override
  String get errorHealthEntryChanged =>
      'Medzitým sa to zmenilo na inom mieste. Skontrolujte to a uložte znova.';

  @override
  String get errorHealthEntryExists =>
      'Na tento deň už máte vlastný záznam. Ak ho chcete zmeniť, uložte znova.';

  @override
  String get errorHealthEntryInvalid =>
      'Server tieto hodnoty neprijal. Skontrolujte ich a skúste to znova.';

  @override
  String get errorHealthFastOverlaps =>
      'Tento pôst sa prekrýva s iným, alebo iný pôst ešte prebieha.';

  @override
  String get errorHealthSaveFailed =>
      'Tréning sa nepodarilo uložiť do zdravotných údajov';

  @override
  String get errorLoginError => 'Nepodarilo sa prihlásiť';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Nepodarilo sa prihlásiť: $details';
  }

  @override
  String get errorLoginFailed => 'Prihlásenie zlyhalo';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Prihlásenie zlyhalo: $details';
  }

  @override
  String get errorMfaVerificationError => 'Kód MFA sa nepodarilo overiť';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Kód MFA sa nepodarilo overiť: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Overenie MFA zlyhalo';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Overenie MFA zlyhalo: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Zo servera nebolo prijaté žiadne ID relácie';

  @override
  String get errorMfaSessionMissing =>
      'Vaša prihlasovacia relácia sa stratila. Prihláste sa znova.';

  @override
  String get errorSsoCallbackFailed =>
      'Jednotné prihlásenie (SSO) sa nepodarilo dokončiť. Skúste to znova.';

  @override
  String get errorNotAuthenticated => 'Nie ste prihlásení';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Overovateľ prihlásenia sa nenašiel. Začnite prihlásenie znova.';

  @override
  String get errorServerUrlNotConfigured =>
      'Adresa URL servera nie je nastavená';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Tento server vyžaduje zabezpečené pripojenie (HTTPS)';

  @override
  String get errorSessionExpired =>
      'Platnosť vašej relácie vypršala. Prihláste sa znova.';

  @override
  String get errorSsoTokenExchangeError =>
      'Prihlásenie cez SSO sa nepodarilo dokončiť';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Prihlásenie cez SSO sa nepodarilo dokončiť: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Výmena tokenov zlyhala';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Výmena tokenov zlyhala: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Vypršal časový limit požiadavky. Skontrolujte pripojenie a skúste to znova.';

  @override
  String get errorNetworkUnavailable =>
      'Server nie je dostupný. Skontrolujte pripojenie a adresu servera';

  @override
  String get errorSecureConnectionFailed =>
      'Nepodarilo sa nadviazať zabezpečené pripojenie k serveru. Skontrolujte, či je jeho certifikát platný a dôveryhodný pre toto zariadenie a či má zariadenie správny dátum a čas.';

  @override
  String get errorServerUpgradeInProgress =>
      'Server sa práve aktualizuje. Skúste to znova neskôr.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Tento server používa staršiu verziu Endurainu. Aplikácia vyžaduje Endurain $minimumVersion alebo novší.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Zo zabezpečeného úložiska nie je možné odstrániť. Úložisko zariadenia nemusí byť dostupné.';

  @override
  String get errorSecureStorageReadFailed =>
      'Zo zabezpečeného úložiska nie je možné čítať. Úložisko zariadenia nemusí byť dostupné.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Do zabezpečeného úložiska nie je možné zapisovať. Úložisko zariadenia nemusí byť dostupné.';

  @override
  String get errorSettingSaveFailed => 'Toto nastavenie sa nepodarilo uložiť';

  @override
  String get errorUnexpectedResponseFormat =>
      'Server vrátil neočakávanú odpoveď';

  @override
  String get errorUnsupportedHttpMethod => 'Nepodporovaná metóda HTTP';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Nepodporovaná metóda HTTP: $details';
  }

  @override
  String get errorSignUpFailed => 'Účet sa nepodarilo vytvoriť';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Účet sa nepodarilo vytvoriť: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Overovací e-mail sa nepodarilo znova odoslať. Skúste to neskôr.';

  @override
  String get errorSignUpUsernameTaken =>
      'Toto používateľské meno je už obsadené';

  @override
  String get errorSignUpDisabled => 'Tento server neprijíma nové účty';

  @override
  String get errorSignUpStepUnsupported =>
      'Server odpovedal na registráciu krokom, ktorý táto verzia aplikácie nepodporuje. Aktualizujte aplikáciu a skúste to znova.';

  @override
  String get errorLoginInvalidCredentials =>
      'Nesprávne používateľské meno alebo heslo. Ak ste sa nedávno zaregistrovali, váš účet možno ešte čaká na overenie e-mailu alebo na schválenie správcom.';

  @override
  String get loginTitle => 'Prihlásenie';

  @override
  String get login => 'Prihlásiť sa';

  @override
  String get logout => 'Odhlásiť sa';

  @override
  String get logoutConfirmTitle => 'Odhlásiť sa';

  @override
  String get logoutConfirmMessage => 'Naozaj sa chcete odhlásiť?';

  @override
  String get legacyDataTitle => 'Aktivity spred aktualizácie servera';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'V tomto zariadení sú aktivity uložené pre účet na tomto serveri spred jeho aktualizácie. Sú vaše, $username? Ak áno, tie, ktoré ešte čakajú, sa nahrajú do vášho účtu.';
  }

  @override
  String get legacyDataMessage =>
      'V tomto zariadení sú aktivity uložené pre účet na tomto serveri spred jeho aktualizácie. Patria k účtu, do ktorého ste sa práve prihlásili? Ak áno, tie, ktoré ešte čakajú, sa doň nahrajú.';

  @override
  String get legacyDataConfirm => 'Sú moje';

  @override
  String get legacyDataDecline => 'Nie sú moje';

  @override
  String get errorActivityUploadLimit =>
      'Na serveri prebieha príliš veľa vašich nahrávaní. Aplikácia to skúsi znova neskôr.';

  @override
  String get errorPasswordChangeFailed => 'Heslo sa nepodarilo zmeniť';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Heslo sa nepodarilo zmeniť: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Server požiadal o krok prihlásenia, ktorý táto verzia aplikácie nepodporuje. Aktualizujte aplikáciu a skúste to znova.';

  @override
  String get errorSsoEmailMissing =>
      'Váš poskytovateľ identity nezdieľal e-mailovú adresu, ktorá je potrebná na vytvorenie účtu.';

  @override
  String get errorSsoEmailUnverified =>
      'Váš poskytovateľ identity neoveril vašu e-mailovú adresu. Overte ju tam a skúste to znova.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Tomuto prihláseniu nezodpovedá žiadny účet a tento server nevytvára účty automaticky. Obráťte sa na správcu.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Túto e-mailovú adresu už používa účet, ale tento poskytovateľ sa doň nemôže prihlásiť. Prihláste sa inak alebo sa obráťte na správcu.';

  @override
  String get errorSsoApprovalPending => 'Váš účet čaká na schválenie správcom.';

  @override
  String get errorSsoAccountDisabled =>
      'Tento účet je zakázaný. Obráťte sa na správcu.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Tento server nepovoľuje jednotné prihlásenie z tejto aplikácie. Požiadajte správcu, aby pridal com.endurain.endurain:/auth/sso/callback do ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Váš správca vyžaduje dvojstupňové overenie. Nastavte ho vo webovej aplikácii Endurain a skúste to znova.';

  @override
  String get errorActivityFileTooLarge =>
      'Súbor aktivity je pre tento server príliš veľký';

  @override
  String get errorActivityUnsupportedFileType =>
      'Tento server tento druh súboru aktivity neprijíma';

  @override
  String get errorTooManyRequests =>
      'Príliš veľa pokusov. Chvíľu počkajte a skúste to znova.';

  @override
  String get passwordChangeTitle => 'Zvoľte nové heslo';

  @override
  String get passwordChangeMessage =>
      'Správca vám nastavil heslo. Na dokončenie prihlásenia zvoľte nové.';

  @override
  String get newPassword => 'Nové heslo';

  @override
  String get confirmNewPassword => 'Potvrďte nové heslo';

  @override
  String get passwordsDoNotMatch => 'Heslá sa nezhodujú';

  @override
  String get changePassword => 'Zmeniť heslo';

  @override
  String get logoutServerFailedWarning =>
      'Odhlásenie zo servera zlyhalo, ale odhlásenie prebehlo miestne';

  @override
  String get logoutAndDeleteLocalData =>
      'Odhlásiť sa a odstrániť miestne údaje';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Aktivity, trasy, importy zdravotných údajov a relácie z hodiniek uložené v tomto zariadení budú odstránené vrátane aktivít, ktoré ešte neboli nahrané. Túto akciu nie je možné vrátiť späť.';

  @override
  String get deleteAccount => 'Odstrániť účet';

  @override
  String get deleteAccountWarning =>
      'Týmto sa natrvalo odstráni váš účet Endurain a všetko, čo o ňom server uchováva: aktivity, zdravotné údaje, vybavenie a nastavenia. Odstránia sa aj aktivity a zdravotné importy uložené v tomto zariadení.';

  @override
  String get deleteAccountInWebApp =>
      'Váš účet sa prihlasuje cez poskytovateľa identity, takže odstránenie sa potvrdzuje novým prihlásením vo webovej aplikácii Endurain. Otvorte webovú aplikáciu a účet odstráňte v jej nastaveniach zabezpečenia. Potom tu pomocou „Odhlásiť sa a odstrániť miestne údaje“ odstráňte údaje uložené v tomto zariadení.';

  @override
  String get deleteAccountOpenWebApp => 'Otvoriť webovú aplikáciu';

  @override
  String get deleteAccountConfirmTitle => 'Odstrániť váš účet?';

  @override
  String get deleteAccountConfirmMessage =>
      'Váš účet a všetky jeho údaje budú natrvalo odstránené. Túto akciu nie je možné vrátiť späť.';

  @override
  String get deleteAccountDone => 'Váš účet bol odstránený.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Prihlásenie cez SSO sa nepodarilo otvoriť v systémovom prehliadači';

  @override
  String ssoSignInWith(String provider) {
    return 'Prihlásiť sa cez $provider';
  }

  @override
  String get ssoOrDivider => 'ALEBO';

  @override
  String get next => 'Ďalej';

  @override
  String get username => 'Používateľské meno';

  @override
  String get usernameHint => 'Zadajte svoje používateľské meno';

  @override
  String get password => 'Heslo';

  @override
  String get passwordHint => 'Zadajte svoje heslo';

  @override
  String get showPassword => 'Zobraziť heslo';

  @override
  String get mfaTitle => 'Dvojfaktorové overenie';

  @override
  String get mfaCode => 'Kód MFA';

  @override
  String get mfaCodeHint => 'Zadajte 6-miestny kód';

  @override
  String get mfaCodeRequired => 'Zadajte kód MFA';

  @override
  String get mfaBackupCode => 'Záložný kód';

  @override
  String get mfaBackupCodeHint =>
      'Zadajte jeden zo svojich 8-znakových záložných kódov';

  @override
  String get mfaUseBackupCode => 'Použiť záložný kód';

  @override
  String get mfaUseAuthenticatorCode => 'Použiť kód z overovacej aplikácie';

  @override
  String get verify => 'Overiť';

  @override
  String get signUpLink => 'Nemáte účet? Zaregistrujte sa';

  @override
  String get signUpCreateAccount => 'Vytvoriť účet';

  @override
  String get signUpName => 'Meno';

  @override
  String get signUpEmail => 'E-mail';

  @override
  String get signUpConfirmPassword => 'Potvrďte heslo';

  @override
  String get signUpPasswordFromEmail =>
      'Heslo si zvolíte pomocou odkazu, ktorý vám pošleme e-mailom.';

  @override
  String get signUpInvalidUsername =>
      'Používajte len písmená a–z bez diakritiky, číslice, bodky, spojovníky a podčiarkovníky';

  @override
  String get signUpInvalidEmail => 'Zadajte platnú e-mailovú adresu';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Použite aspoň $min znakov';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Skontrolujte e-mail. Otvorte odkaz, ktorý sme poslali na $email, overte adresu a zvoľte heslo.';
  }

  @override
  String get signUpAwaitApproval =>
      'Účet bol vytvorený. Skôr ako sa budete môcť prihlásiť, musí ho schváliť správca.';

  @override
  String get signUpReady => 'Účet bol vytvorený. Teraz sa môžete prihlásiť.';

  @override
  String get signUpBackToLogin => 'Späť na prihlásenie';

  @override
  String get signUpResendVerification => 'Znova odoslať overovací e-mail';

  @override
  String get signUpResendSent =>
      'Ak táto adresa čaká na overenie, nový e-mail je na ceste.';

  @override
  String get activityDiscard => 'Zahodiť';

  @override
  String get activityDiscardConfirmMessage =>
      'Týmto sa odstránia zaznamenané body tejto aktivity.';

  @override
  String get activityDiscardConfirmTitle => 'Zahodiť aktivitu?';

  @override
  String get activityLocationPermissionDenied =>
      'Na zaznamenanie aktivity sa vyžaduje povolenie polohy.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Povolenie polohy je zablokované. Otvorte nastavenia a povoľte prístup k polohe.';

  @override
  String get activityLocationPrecisionRequired =>
      'Záznam vyžaduje presnú polohu. Otvorte nastavenia a povoľte presnú polohu.';

  @override
  String get activityLocationServiceDisabled =>
      'Služby určovania polohy sú vypnuté.';

  @override
  String get activityLocationStreamFailed =>
      'Aktualizácie polohy sa neočakávane zastavili.';

  @override
  String get activityGpxGenerationFailed =>
      'Súbor GPX aktivity sa nepodarilo vytvoriť.';

  @override
  String get activityLocalSaveFailed =>
      'Túto aktivitu sa nepodarilo uložiť do tohto zariadenia.';

  @override
  String get activityOpenSettings => 'Otvoriť nastavenia';

  @override
  String get activityPause => 'Pozastaviť';

  @override
  String get activityRecordingEmpty => 'Nezaznamenali sa žiadne body GPS.';

  @override
  String get activityRecordingFailed => 'Záznam zlyhal.';

  @override
  String get activityResume => 'Pokračovať';

  @override
  String get activityRetryUpload => 'Skúsiť nahrať znova';

  @override
  String get activityDone => 'Hotovo';

  @override
  String get activityViewHistory => 'Zobraziť históriu';

  @override
  String get activityDeleteLocal => 'Odstrániť miestnu kópiu';

  @override
  String get activityExportFile => 'Zdieľať súbor aktivity';

  @override
  String get activityExportFileSubject => 'Aktivita Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => 'Odstrániť miestnu aktivitu?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Týmto sa z tohto zariadenia odstráni záznam miestnej aktivity a súbor aktivity.';

  @override
  String get activityStart => 'Spustiť';

  @override
  String get activityTrackingNotificationTitle => 'Zaznamenávanie aktivity';

  @override
  String get activityTrackingNotificationText =>
      'Endurain sleduje vašu polohu, aby zaznamenal túto aktivitu.';

  @override
  String get activityStatDistance => 'Vzdialenosť';

  @override
  String get activityStatDuration => 'Čas';

  @override
  String get activityStatElapsedTime => 'Uplynutý čas';

  @override
  String get activityStatSpeed => 'Rýchlosť';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Najvyššia rýchlosť';

  @override
  String get activityStatElevationGain => 'Prevýšenie';

  @override
  String get activityStatHeartRate => 'Tep';

  @override
  String get activityStatAvgHeartRate => 'Priem. tep';

  @override
  String get activityStatPower => 'Výkon';

  @override
  String get activityStatAvgPower => 'Priem. výkon';

  @override
  String get activityStatCadence => 'Kadencia';

  @override
  String get activityStatAvgCadence => 'Priem. kadencia';

  @override
  String get activityStop => 'Zastaviť';

  @override
  String get activityStopAndSave => 'Zastaviť a uložiť';

  @override
  String get activityStopConfirmMessage =>
      'Vyberte, či chcete tento záznam ponechať, alebo zahodiť.';

  @override
  String get activityStopConfirmTitle => 'Ukončiť aktivitu?';

  @override
  String get activityStopping => 'Zastavovanie';

  @override
  String get activityTypeHike => 'Turistika';

  @override
  String get activityTypeLabel => 'Typ aktivity';

  @override
  String get activityTypeOther => 'Iné';

  @override
  String get activityTypeRide => 'Cyklistika';

  @override
  String get activityTypeRun => 'Beh';

  @override
  String get activityTypeWalk => 'Chôdza';

  @override
  String get activityTypeTrailRun => 'Trailový beh';

  @override
  String get activityTypeTrackRun => 'Beh na dráhe';

  @override
  String get activityTypeGravelRide => 'Gravel';

  @override
  String get activityTypeMtbRide => 'Horský bicykel';

  @override
  String get activityTypeCommutingRide => 'Dochádzanie na bicykli';

  @override
  String get activityTypeEbikeRide => 'Elektrobicykel';

  @override
  String get activityTypeEbikeMountainRide => 'Elektrický horský bicykel';

  @override
  String get activityTypeSnowShoeing => 'Snežnice';

  @override
  String get activityTypeSailing => 'Plachtenie';

  @override
  String get activityTypeRowing => 'Veslovanie';

  @override
  String get activityTypeKayaking => 'Kajak';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddleboarding';

  @override
  String get activityTypeSurf => 'Surfing';

  @override
  String get activityTypeWindsurf => 'Windsurfing';

  @override
  String get activityTypeOpenWaterSwimming => 'Plávanie vo voľnej vode';

  @override
  String get activityTypeAlpineSki => 'Zjazdové lyžovanie';

  @override
  String get activityTypeNordicSki => 'Bežecké lyžovanie';

  @override
  String get activityTypeSnowboard => 'Snowboarding';

  @override
  String get activityTypeIceSkate => 'Korčuľovanie';

  @override
  String get activityTypeInlineSkating => 'Inline korčuľovanie';

  @override
  String get activityTypeGroupRunning => 'Beh';

  @override
  String get activityTypeGroupCycling => 'Cyklistika';

  @override
  String get activityTypeGroupWalking => 'Chôdza a turistika';

  @override
  String get activityTypeGroupWater => 'Vodné športy';

  @override
  String get activityTypeGroupWinter => 'Zimné športy';

  @override
  String get activityTypeMore => 'Ďalšie aktivity';

  @override
  String get activityUploadFailed => 'Nahrávanie zlyhalo';

  @override
  String get activityUploadCleanupFailed => 'Nahraté, ale čistenie zlyhalo';

  @override
  String get activityUploadReady => 'Pripravené na nahranie';

  @override
  String get activityUploadAwaitingSignIn =>
      'Uložené v tomto zariadení. Nahrá sa po prihlásení.';

  @override
  String get activityUploaded => 'Nahraté';

  @override
  String get activityUploading => 'Nahrávanie';

  @override
  String get activityUploadStatusPending => 'Čaká';

  @override
  String get activityUploadStatusUploaded => 'Nahraté';

  @override
  String get activityUploadStatusFailed => 'Zlyhalo';

  @override
  String get activityHistoryTitle => 'História aktivít';

  @override
  String get activityHistorySettingsSubtitle =>
      'Dokončené aktivity uložené v tomto zariadení';

  @override
  String get activityRetainUploadedFiles => 'Ponechať nahraté súbory aktivít';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Po nahraní ukladá dokončené súbory aktivít do súkromného úložiska aplikácie.';

  @override
  String get activityAutoPauseTitle => 'Automatická pauza';

  @override
  String get activityAutoPauseSubtitle =>
      'Automaticky pozastaví, keď sa prestanete pohybovať';

  @override
  String get activityAutoPauseToggleLabel => 'Automaticky pozastaviť';

  @override
  String get activityAutoPauseToggleDescription =>
      'Záznam sa automaticky pozastaví, keď sa prestanete pohybovať, a obnoví sa, keď sa znova začnete pohybovať.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Vyberte, ako dlho čakať bez pohybu pred pozastavením.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Aplikácia pre Wear OS toto nastavenie používa tiež. Pozastaví sa hneď, ako zastavíte, bez oneskorenia. Automatická pauza funguje len pri aktivitách, ktoré hodinky podporujú. Tréning, ktorý už na hodinkách prebieha, si ponechá nastavenie, s ktorým sa začal.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Aplikácia pre Apple Watch tieto nastavenia používa tiež. Tréning, ktorý už na hodinkách prebieha, si ponechá nastavenie, s ktorým sa začal.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekúnd',
      many: '$seconds sekundy',
      few: '$seconds sekundy',
      one: '$seconds sekunda',
    );
    return '$_temp0';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Tep z Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Zaznamenáva tep zo zariadení, ako sú AirPods Pro 3. Spustenie záznamu potom ukončí tréning prebiehajúci v inej aplikácii. Nepoužíva sa, kým je pripojený snímač tepu Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Používať tep z Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Zaznamená sa tak tep zo zariadení, ako sú AirPods Pro 3. iOS to dovoľuje len vtedy, keď v Enduraine prebieha tréning, čím sa ukončí tréning prebiehajúci v inej aplikácii. Neskôr to môžete zmeniť v Nastavenia > Senzory.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Používať tep';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Nepoužívať';

  @override
  String get activityAutoPausedIndicator => 'Automaticky pozastavené';

  @override
  String get activityPausedIndicator => 'Pozastavené';

  @override
  String get activityLiveActivityStale =>
      'Otvorte Endurain a pokračujte v zázname';

  @override
  String get startCountdownSettingsTitle => 'Odpočítavanie pred štartom';

  @override
  String get startCountdownSettingsSubtitle =>
      'Odpočítavať pred začatím záznamu';

  @override
  String get startCountdownToggleLabel => 'Odpočítavať pred štartom';

  @override
  String get startCountdownToggleDescription =>
      'Dá vám čas odložiť telefón, kým sa začne záznam.';

  @override
  String get startCountdownDurationHelperText =>
      'Vyberte, ako dlho odpočítavanie trvá.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekúnd',
      many: '$seconds sekundy',
      few: '$seconds sekundy',
      one: '$seconds sekunda',
    );
    return '$_temp0';
  }

  @override
  String get startCountdownVoiceLabel => 'Odpočítavať nahlas';

  @override
  String get startCountdownVoiceDescription =>
      'Prečíta nahlas posledné sekundy a oznámi, kedy sa záznam začal.';

  @override
  String get activityStartCountdownTitle => 'Záznam sa začne o';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Zostáva sekúnd: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Spustiť hneď';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Záznam spustený';

  @override
  String get audioAnnouncementsAutoPaused => 'Záznam pozastavený';

  @override
  String get audioAnnouncementsAutoResumed => 'Záznam obnovený';

  @override
  String get activityHistoryEmpty =>
      'V tomto zariadení nie sú uložené žiadne dokončené aktivity.';

  @override
  String get activityHistoryLoadFailed =>
      'Miestne aktivity sa nepodarilo načítať.';

  @override
  String get activityHistoryRefresh => 'Obnoviť';

  @override
  String get activityHistoryLocalActivities => 'Miestne aktivity';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Trvanie: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Vzdialenosť: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Nahranie: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Načítať viac';

  @override
  String get activityHistoryDetailsTitle => 'Podrobnosti aktivity';

  @override
  String get activityHistoryDetailsMissing =>
      'Táto miestna aktivita už nie je k dispozícii.';

  @override
  String get activityHistorySummary => 'Súhrn';

  @override
  String get activityHistoryActions => 'Akcie';

  @override
  String get activityHistoryType => 'Typ';

  @override
  String get activityHistoryStartedAt => 'Začaté';

  @override
  String get activityHistoryEndedAt => 'Ukončené';

  @override
  String get activityHistoryDurationLabel => 'Trvanie';

  @override
  String get activityHistoryDistanceLabel => 'Vzdialenosť';

  @override
  String get activityHistoryAverageSpeed => 'Priemerná rýchlosť';

  @override
  String get activityHistoryPointCount => 'Body GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Nahranie';

  @override
  String get activityHistoryFileStatus => 'Súbor aktivity';

  @override
  String get activityRouteMapSemanticsLabel => 'Mapa trasy aktivity';

  @override
  String get activityHistoryFileAvailable => 'Uložené v tomto zariadení';

  @override
  String get activityHistoryFileMissing =>
      'Nie je k dispozícii v tomto zariadení';

  @override
  String get recordTab => 'Záznam';

  @override
  String get myLocation => 'Moja poloha';

  @override
  String get mapSemanticsLabel => 'Mapa vašej polohy a zaznamenanej trasy';

  @override
  String get settingsTab => 'Nastavenia';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® je registrovaná ochranná známka João Vitória Silva';

  @override
  String get settingsScreen => 'Nastavenia';

  @override
  String get settingsSectionAccount => 'Účet';

  @override
  String get settingsSectionGeneral => 'Všeobecné';

  @override
  String get settingsSectionRecording => 'Záznam';

  @override
  String get settingsSectionDevices => 'Zariadenia a integrácie';

  @override
  String get settingsSectionData => 'Údaje';

  @override
  String get settingsSectionPrivacySupport => 'Súkromie a podpora';

  @override
  String get deviceAccessTitle => 'Prístup k zariadeniu';

  @override
  String get deviceAccessSubtitle =>
      'Spravujte prístup k údajom o polohe a zdraví';

  @override
  String get deviceAccessLocationSection => 'Poloha';

  @override
  String get deviceAccessHealthSection => 'Zdravotné údaje';

  @override
  String get deviceAccessLocationTitle => 'Prístup k polohe';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Prístup k Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Povolené';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth je vypnutý';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Blokované v systémových nastaveniach';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Nie je povolené';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Nie je k dispozícii na tomto zariadení';

  @override
  String get deviceAccessChecking => 'Kontroluje sa prístup…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Služby určovania polohy sú vypnuté';

  @override
  String get deviceAccessLocationAlways => 'Povolené vždy';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Povolené pri používaní aplikácie';

  @override
  String get deviceAccessLocationApproximate =>
      'Povolené, iba približná poloha';

  @override
  String get deviceAccessLocationBlocked =>
      'Blokované v systémových nastaveniach';

  @override
  String get deviceAccessLocationNotAllowed => 'Nie je povolené';

  @override
  String get deviceAccessHealthUnavailable =>
      'Nie je k dispozícii na tomto zariadení';

  @override
  String get deviceAccessHealthRequired => 'Vyžaduje sa Health Connect';

  @override
  String get deviceAccessHealthSetUp => 'Prístup k zdravotným údajom nastavený';

  @override
  String get deviceAccessHealthNeedsAttention =>
      'Prístup si vyžaduje pozornosť';

  @override
  String get deviceAccessHealthNotAllowed => 'Nie je povolené';

  @override
  String get language => 'Jazyk';

  @override
  String get languageSystemDefault => 'Predvolené podľa systému';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Prihlásiť sa';

  @override
  String get signInConnectServerSubtitle =>
      'Zaznamenávajte offline teraz a aktivity synchronizujte neskôr';

  @override
  String get serverSettingsTitle => 'Nastavenia servera';

  @override
  String connectedToServer(String server) {
    return 'Pripojené k $server';
  }

  @override
  String get loggedIn => 'Prihlásené';

  @override
  String get serverNotSecure => 'Nezabezpečené (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Váš server Endurain je potrebné aktualizovať na verziu $minimumVersion alebo novšiu. Dovtedy zostanú aktivity v tomto telefóne a nahrajú sa po aktualizácii.';
  }

  @override
  String get serverSignInHintBanner =>
      'Aktivity sa ukladajú v tomto telefóne. Prihláste sa na svoj server Endurain a nahrajte ich.';

  @override
  String get serverSignInHintDismiss => 'Skryť';

  @override
  String get notConfigured => 'Nenastavené';

  @override
  String get notLoggedIn => 'Neprihlásené';

  @override
  String get serverUrl => 'Adresa URL servera';

  @override
  String get serverProtocol => 'Protokol';

  @override
  String get serverUrlHint => 'priklad.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Prihlásenie k $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Nezabezpečené pripojenie';

  @override
  String get warnHttpServerUrlMessage =>
      'Táto adresa URL servera používa nešifrované HTTP. Vaše prihlasovacie údaje a údaje budú prenášané bez šifrovania. Pokračujte iba vtedy, ak rozumiete riziku a prijímate ho.';

  @override
  String get warnHttpServerUrlConfirm => 'Napriek tomu pokračovať';

  @override
  String get tileServerUrl => 'Adresa URL servera mapových dlaždíc';

  @override
  String get mapTilesSettingsTitle => 'Mapové dlaždice';

  @override
  String get mapTilesSettingsSubtitle => 'Server dlaždíc na vykresľovanie máp';

  @override
  String get mapTilesSettingsNote =>
      'Platí, kým ste pripojení k tomuto serveru. Po opätovnom prihlásení sa nahradí nastavením dlaždíc vášho servera, ak ho server má.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Nastavenie mapových dlaždíc sa nepodarilo načítať.';

  @override
  String get tryAgain => 'Skúsiť znova';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Iný hostiteľ servera dlaždíc';

  @override
  String get tileServerHostWarningMessage =>
      'Hostiteľ servera dlaždíc sa líši od hostiteľa vášho servera Endurain. Dlaždice sa načítajú zo servera tretej strany. Chcete pokračovať?';

  @override
  String get savedSuccessfully => 'Nastavenia boli úspešne uložené';

  @override
  String get diagnostics => 'Diagnostika';

  @override
  String get diagnosticsSubtitle => 'Miestny kontext pádov';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Zásady ochrany osobných údajov';

  @override
  String get privacyPolicySubtitle => 'Ako Endurain nakladá s vašimi údajmi';

  @override
  String get openLinkFailed => 'Odkaz sa nepodarilo otvoriť';

  @override
  String get diagnosticsTitle => 'Diagnostika';

  @override
  String get diagnosticsCollection => 'Zhromažďovanie';

  @override
  String get diagnosticsEnable => 'Zhromažďovať diagnostiku';

  @override
  String get diagnosticsEnableSubtitle =>
      'Ukladať nedávne udalosti a chyby aplikácie v tomto zariadení';

  @override
  String get diagnosticsDisabled =>
      'Zhromažďovanie diagnostiky je vypnuté. Zapnite ho, ak chcete začať zaznamenávať udalosti a chyby aplikácie v tomto zariadení.';

  @override
  String get diagnosticsEmpty =>
      'Zatiaľ neboli zachytené žiadne diagnostické údaje.';

  @override
  String get diagnosticsCopy => 'Kopírovať';

  @override
  String get diagnosticsCopied => 'Diagnostika skopírovaná';

  @override
  String get diagnosticsClear => 'Vymazať';

  @override
  String get diagnosticsCleared => 'Diagnostika vymazaná';

  @override
  String get diagnosticsSummary => 'Súhrn';

  @override
  String get diagnosticsLastUpdated => 'Naposledy aktualizované';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Udalosti: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Chyby: $count';
  }

  @override
  String get diagnosticsEvents => 'Udalosti';

  @override
  String get diagnosticsNoEvents => 'Nezachytené žiadne udalosti';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Udalosť: $event';
  }

  @override
  String get diagnosticsErrors => 'Chyby';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Chyba: $type';
  }

  @override
  String get diagnosticsActions => 'Akcie';

  @override
  String get diagnosticsRawReport => 'Nespracovaná správa';

  @override
  String get healthSyncSettingsTitle => 'Synchronizácia zdravotných údajov';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importujte tréningy z vašej zdravotnej platformy';

  @override
  String get healthSyncScreenTitle => 'Synchronizácia zdravotných údajov';

  @override
  String get healthAccessScreenTitle => 'Prístup k zdravotným údajom';

  @override
  String get healthAccessSettingsSubtitle =>
      'Ukladať záznamy a importovať tréningy';

  @override
  String get healthAccessSaveSection => 'Ukladanie';

  @override
  String get healthAccessImportSection => 'Import';

  @override
  String get healthAccessImportSignedOut =>
      'Ak chcete importovať tréningy, prihláste sa na server Endurain.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS aplikáciám neoznamuje, či môžu čítať údaje zo Zdravia. Ak pri importe chýbajú tréningy, skontrolujte prístup Endurain na čítanie v aplikácii Zdravie.';

  @override
  String get healthAccessHowToChange => 'Ako zmeniť prístup';

  @override
  String get healthAccessHowToChangeIos =>
      'Otvorte aplikáciu Zdravie, klepnite na svoj profilový obrázok, potom na položku Aplikácie a služby a vyberte Endurain. Zapnite, čo môže Endurain zdieľať na ukladanie vašich záznamov a čo môže čítať na import vašich tréningov.';

  @override
  String get healthAccessAllow => 'Povoliť prístup';

  @override
  String get healthAccessWorkouts => 'Tréningy';

  @override
  String get healthAccessWorkoutRoutes => 'Tréningové trasy';

  @override
  String get healthAccessHeartRate => 'Srdcová frekvencia';

  @override
  String get healthAccessDistance => 'Vzdialenosť';

  @override
  String get healthAccessEnergy => 'Spálená energia';

  @override
  String get healthAccessAllowed => 'Povolené';

  @override
  String get healthAccessNeedsAttention => 'Vyžaduje pozornosť';

  @override
  String get healthAccessManagedBySystem =>
      'Spravované v systémových nastaveniach';

  @override
  String get healthAccessBlockedTitle => 'Povoľte prístup v Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect sa prestane pýtať po dvojnásobnom odmietnutí prístupu. Otvorte Health Connect a povoľte aplikácii Endurain ukladať a čítať tréningy, trasy, vzdialenosť a tepovú frekvenciu.';

  @override
  String get healthAccessOpenHealthConnect => 'Otvoriť Health Connect';

  @override
  String get healthSyncAuthorize => 'Spustiť import';

  @override
  String get healthSyncInstallProvider => 'Nainštalovať Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Na synchronizáciu tréningov sa vyžaduje Health Connect. Ak chcete pokračovať, nainštalujte ho.';

  @override
  String get healthSyncUnsupported =>
      'Synchronizácia zdravotných údajov nie je na tomto zariadení k dispozícii.';

  @override
  String get healthSyncSelectAll => 'Vybrať všetko';

  @override
  String get healthSyncClearSelection => 'Zrušiť výber';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importovať vybraté ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return 'Počet importovaných tréningov: $count.';
  }

  @override
  String get healthSyncNoRouteLabel => 'Bez trasy GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Vyžaduje sa prístup k trase';

  @override
  String get healthSyncEmptyState =>
      'Vo vybranom období sa nenašli žiadne tréningy.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Ak niektorý tréning chýba, skontrolujte v aplikácii Zdravie, či má Endurain povolené čítať tréningy. iOS Endurainu neoznamuje, keď je tento prístup vypnutý.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Niektoré tréningy nemožno importovať, kým nebude udelený prístup k trasám cvičení. Otvorte Health Connect → Povolenia a povoľte pre Endurain trasy cvičení.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Tréningy vonku bez GPS trasy sa nahrajú bez mapy. Ak aplikácia Zdravie zobrazuje trasu pri niektorom z nich, v aplikácii Zdravie otvorte svoj profil, potom Aplikácie a služby, vyberte Endurain a zapnite trasy cvičenia.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Niektoré staršie tréningy môžu chýbať. Ak nepovolíte „Prístup k minulým údajom“, Health Connect zdieľa iba tréningy od 30 dní pred tým, ako ste aplikácii Endurain prvýkrát udelili prístup.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Staršie tréningy sa nezobrazujú, pretože Endurain smie čítať len vašu nedávnu históriu v aplikácii Zdravie. Ak ich chcete importovať, otvorte aplikáciu Zdravie, klepnite na svoj profilový obrázok, potom na položku Aplikácie a služby, vyberte Endurain a povoľte mu čítať celú históriu.';

  @override
  String get healthSyncReviewAccess => 'Skontrolovať prístup';

  @override
  String get healthSyncAutoSyncTitle => 'Importovať automaticky';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Nové tréningy pri otvorení aplikácie a, ak je to povolené, na pozadí.';

  @override
  String get healthSyncStopImporting => 'Zastaviť import';

  @override
  String get healthSyncStopImportingTitle => 'Zastaviť import tréningov?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automatický import sa vypne a tento telefón zabudne, ktoré tréningy pre tento server importoval. Importované aktivity zostanú vo vašej histórii a Endurain si ponechá prístup k zdravotným údajom.';

  @override
  String get healthSyncBadgeNonImportable => 'Nemožno importovať';

  @override
  String get healthSaveToggleLabel => 'Ukladať záznamy';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Každý tréning zaznamenaný na tomto iPhone sa pridá do Apple Health aj s trasou, vzdialenosťou a tepovou frekvenciou. Apple Watch si svoje tréningy ukladajú samy.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Každý tréning zaznamenaný na tomto telefóne alebo na hodinkách s Wear OS sa pridá do Health Connect aj s trasou, vzdialenosťou a tepovou frekvenciou.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain nemá povolenie ukladať tréningy.';

  @override
  String get healthSyncViewAvailable => 'Dostupné';

  @override
  String get healthSyncViewImported => 'Importované';

  @override
  String get healthSyncDateRange => 'Obdobie tréningov';

  @override
  String get healthSyncRange30Days => 'Posledných 30 dní';

  @override
  String get healthSyncRange3Months => 'Posledné 3 mesiace';

  @override
  String get healthSyncRange6Months => 'Posledných 6 mesiacov';

  @override
  String get healthSyncRangeYear => 'Posledný rok';

  @override
  String get healthSyncRangeAll => 'Celá história';

  @override
  String get healthSyncRangeCustom => 'Vlastné obdobie';

  @override
  String get healthSyncImportedEmpty =>
      'Pre toto pripojenie nie sú importované tréningy.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importované: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Obnoviť';

  @override
  String get healthTab => 'Zdravie';

  @override
  String get healthGroupRecovery => 'Regenerácia';

  @override
  String get healthGroupBody => 'Telo';

  @override
  String get healthGroupHabits => 'Denné návyky';

  @override
  String get healthMetricSleep => 'Spánok';

  @override
  String get healthMetricRestingHeartRate => 'Pokojová tepová frekvencia';

  @override
  String get healthMetricOvernightHrv => 'Nočná HRV';

  @override
  String get healthMetricSkinTemperature => 'Teplota pokožky';

  @override
  String get healthMetricWeight => 'Hmotnosť';

  @override
  String get healthMetricSteps => 'Kroky';

  @override
  String get healthMetricWater => 'Voda';

  @override
  String get healthMetricFasting => 'Pôst';

  @override
  String get healthMetricBowelMovements => 'Stolica';

  @override
  String get healthFromBaseline => 'Od vašej bežnej hodnoty';

  @override
  String get healthNoDataToday => 'Dnes žiadne údaje';

  @override
  String get healthNoDataYet => 'Zatiaľ žiadne údaje';

  @override
  String healthTarget(String value) {
    return 'Cieľ: $value';
  }

  @override
  String get healthNoTarget => 'Bez cieľa';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent z $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Dnes';

  @override
  String get healthYesterday => 'Včera';

  @override
  String healthCountToday(String count) {
    return 'Dnes: $count';
  }

  @override
  String get healthLastFast => 'Posledný pôst';

  @override
  String get healthNotFasting => 'Bez pôstu';

  @override
  String get healthRangeWeek => '7 dní';

  @override
  String get healthRangeMonth => '30 dní';

  @override
  String get healthRangeQuarter => '90 dní';

  @override
  String get healthRangeYear => 'Rok';

  @override
  String get healthRangeAll => 'Všetko';

  @override
  String healthAveragePerDay(String period) {
    return 'Priemer za deň, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Priemer, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Najnovšia, $day';
  }

  @override
  String get healthBestDay => 'Najlepší deň';

  @override
  String get healthBestWeek => 'Najlepší týždeň';

  @override
  String get healthBestMonth => 'Najlepší mesiac';

  @override
  String get healthLongestNight => 'Najdlhšia noc';

  @override
  String get healthLowest => 'Najnižšia';

  @override
  String get healthHighest => 'Najvyššia';

  @override
  String get healthDaysOnTarget => 'Dni so splneným cieľom';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count z $total';
  }

  @override
  String get healthWeightChange => 'Zmena';

  @override
  String get healthBodyFat => 'Telesný tuk';

  @override
  String get healthDays => 'Dni';

  @override
  String get healthNights => 'Noci';

  @override
  String get healthEntries => 'Záznamy';

  @override
  String get healthFasts => 'Pôsty';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ďalších zdrojov',
      many: '$count ďalšieho zdroja',
      few: '$count ďalšie zdroje',
      one: '$count ďalší zdroj',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Zadané v Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin cez $app';
  }

  @override
  String get healthSourceUnnamed => 'Nepomenovaný zdroj';

  @override
  String get healthWeeklyAverages =>
      'Každý bod je priemerný deň jedného týždňa.';

  @override
  String get healthMonthlyAverages =>
      'Každý bod je priemerný deň jedného mesiaca.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Váš server zobrazuje zdravotné údaje za posledných $count dní.',
      many: 'Váš server zobrazuje zdravotné údaje za posledného $count dňa.',
      few: 'Váš server zobrazuje zdravotné údaje za posledné $count dni.',
      one: 'Váš server zobrazuje zdravotné údaje za posledný $count deň.',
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
    return '$metric, $period. Priemer $average, najnižšia hodnota $lowest, najvyššia $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, nedávny trend';
  }

  @override
  String get healthNoRecords => 'V tomto období nie sú žiadne záznamy';

  @override
  String get healthGuestTitle => 'Vaše zdravotné údaje na jednom mieste';

  @override
  String get healthGuestMessage =>
      'Prihláste sa na server Endurain a uvidíte svoj spánok, hmotnosť, kroky a ďalšie údaje.';

  @override
  String get healthServerTooOldTitle => 'Aktualizujte svoj server';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Vaše zdravotné údaje sa tu zobrazia po aktualizácii servera. Server používa Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Zatiaľ žiadne zdravotné údaje';

  @override
  String get healthLoadFailedTitle =>
      'Vaše zdravotné údaje sa nepodarilo načítať';

  @override
  String get healthRefreshFailed =>
      'Obnovenie zlyhalo. Tieto hodnoty sú staršie.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Spánok od $start do $end';
  }

  @override
  String get healthAsleep => 'Spánok';

  @override
  String healthSleepScore(String score) {
    return 'Skóre: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Skóre: $score, vypočítal Endurain';
  }

  @override
  String get healthStageAwake => 'Bdenie';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Ľahký';

  @override
  String get healthStageDeep => 'Hlboký';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ráz',
      many: '$count razu',
      few: '$count razy',
      one: '$count raz',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Fázy spánku od $start do $end';
  }

  @override
  String get healthDuringTheNight => 'Počas noci';

  @override
  String get healthHeartRate => 'Tepová frekvencia';

  @override
  String get healthBloodOxygen => 'Okysličenie krvi';

  @override
  String get healthBreathing => 'Dýchanie';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low až $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Najnižšia hodnota: $value';
  }

  @override
  String get healthHrvBalanced => 'Vyvážené';

  @override
  String get healthHrvUnbalanced => 'Nevyvážené';

  @override
  String get healthHrvLow => 'Nízke';

  @override
  String get healthHrvPoor => 'Slabé';

  @override
  String get healthFastInProgress => 'Prebieha pôst';

  @override
  String healthFastStarted(String time) {
    return 'Začiatok: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Cieľ dosiahnete: $time';
  }

  @override
  String get healthFastTargetReached => 'Cieľ dosiahnutý';

  @override
  String get healthFastTotal => 'Pôsty';

  @override
  String get healthFastStreak => 'Aktuálna séria';

  @override
  String get healthFastLongestStreak => 'Najdlhšia séria';

  @override
  String get healthFastAverage => 'Priemerné trvanie';

  @override
  String get healthFastTime => 'Celkový čas';

  @override
  String get healthFastCompletion => 'Dokončené';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      many: '$count dňa',
      few: '$count dni',
      one: '$count deň',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Jedno jedlo denne';

  @override
  String get healthFastCustom => 'Vlastné';

  @override
  String get healthFastStatusInProgress => 'Prebieha';

  @override
  String get healthFastStatusCompleted => 'Dokončené';

  @override
  String get healthFastStatusBroken => 'Prerušené';

  @override
  String get healthFastStatusCancelled => 'Zrušené';

  @override
  String get healthFastsEmpty => 'Zatiaľ žiadne pôsty';

  @override
  String healthBristolType(String type) {
    return 'Bristolský typ $type';
  }

  @override
  String get healthStoolBrown => 'Hnedá';

  @override
  String get healthStoolDarkBrown => 'Tmavohnedá';

  @override
  String get healthStoolLightBrown => 'Svetlohnedá';

  @override
  String get healthStoolYellow => 'Žltá';

  @override
  String get healthStoolGreen => 'Zelená';

  @override
  String get healthStoolBlack => 'Čierna';

  @override
  String get healthStoolRed => 'Červená';

  @override
  String get healthStoolWhite => 'Biela';

  @override
  String healthWaterOwnNow(String value) {
    return 'Zatiaľ $value';
  }

  @override
  String get healthAddComposition => 'Pridať zloženie tela';

  @override
  String get healthAddStages => 'Pridať fázy spánku';

  @override
  String get healthEnterTotal => 'Zadať celkové množstvo';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Tento čas ešte nenastal.';

  @override
  String get healthWaterTotal => 'Spolu za deň';

  @override
  String get healthFastLength => 'Trvanie';

  @override
  String get healthOrderUnsavedTitle => 'Zahodiť nové poradie?';

  @override
  String get healthOrderUnsavedMessage => 'Ešte ste ho neuložili.';

  @override
  String get healthLogTitle => 'Čo chcete zaznamenať?';

  @override
  String get healthLogEntry => 'Pridať záznam';

  @override
  String healthLogMetric(String metric) {
    return 'Zaznamenať: $metric';
  }

  @override
  String get healthEditEntry => 'Upraviť záznam';

  @override
  String get healthDeleteEntry => 'Odstrániť záznam';

  @override
  String get healthDeleteTitle => 'Odstrániť tento záznam?';

  @override
  String get healthDeleteMessage =>
      'Záznam sa odstráni z vášho servera. Túto akciu nie je možné vrátiť späť.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Záznam sa odstráni z vášho servera, ale nie zo zdroja „$source“. Túto akciu nie je možné vrátiť späť.';
  }

  @override
  String get healthDelete => 'Odstrániť';

  @override
  String get healthDay => 'Deň';

  @override
  String get healthWokeUpOn => 'Deň prebudenia';

  @override
  String get healthEmptyMessage =>
      'Pridajte prvý záznam alebo importujte to, čo už váš telefón má.';

  @override
  String healthSaveValue(String value) {
    return 'Uložiť $value';
  }

  @override
  String get healthFieldRequired => 'Zadajte hodnotu.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Zadajte hodnotu od $lowest do $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Uloží sa ako váš vlastný záznam. Endurain ho potom použije namiesto zdroja „$source“, pokiaľ zdroj „$source“ nedáte na prvé miesto v poradí zdrojov.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Zatiaľ $value, zdroj: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Voda v tele';

  @override
  String get healthMuscleMass => 'Svalová hmota';

  @override
  String get healthBoneMass => 'Kostná hmota';

  @override
  String get healthFellAsleep => 'Zaspatie';

  @override
  String get healthWokeUp => 'Prebudenie';

  @override
  String get healthTimeAsleep => 'Čas spánku';

  @override
  String get healthHours => 'Hodiny';

  @override
  String get healthMinutes => 'Minúty';

  @override
  String get healthSleepTooLong => 'Je to dlhšie ako noc.';

  @override
  String get healthStagesTooLong =>
      'Hlboký, ľahký a REM spánok spolu presahujú čas spánku.';

  @override
  String get healthNotSet => 'Nenastavené';

  @override
  String get healthDateTime => 'Dátum a čas';

  @override
  String get healthStoolType => 'Bristolský typ stolice';

  @override
  String get healthBristol1 => '1. Oddelené tvrdé hrudky';

  @override
  String get healthBristol2 => '2. Klobásovitá, hrudkovitá';

  @override
  String get healthBristol3 => '3. Klobásovitá s prasklinami';

  @override
  String get healthBristol4 => '4. Klobásovitá, hladká a mäkká';

  @override
  String get healthBristol5 => '5. Mäkké kúsky s jasnými okrajmi';

  @override
  String get healthBristol6 => '6. Kašovitá, s rozstrapkanými okrajmi';

  @override
  String get healthBristol7 => '7. Tekutá';

  @override
  String get healthStoolColor => 'Farba';

  @override
  String get healthNotes => 'Poznámky';

  @override
  String get healthStartFast => 'Začať pôst';

  @override
  String get healthEditFast => 'Upraviť pôst';

  @override
  String get healthFastType => 'Typ pôstu';

  @override
  String get healthFastStart => 'Začiatok';

  @override
  String get healthFastEnd => 'Koniec';

  @override
  String get healthFastResult => 'Výsledok';

  @override
  String get healthFastEndBeforeStart => 'Koniec musí byť po začiatku.';

  @override
  String get healthCompleteFast => 'Dokončiť pôst';

  @override
  String get healthBreakFast => 'Ukončiť skôr';

  @override
  String get healthBreakFastTitle => 'Ukončiť tento pôst skôr?';

  @override
  String get healthBreakFastMessage =>
      'Skončí sa teraz a uloží sa ako prerušený.';

  @override
  String get healthCancelFast => 'Zrušiť pôst';

  @override
  String get healthCancelFastTitle => 'Zrušiť tento pôst?';

  @override
  String get healthCancelFastMessage =>
      'Skončí sa teraz a uloží sa ako zrušený.';

  @override
  String get healthKeepFasting => 'Pokračovať v pôste';

  @override
  String get healthSetTarget => 'Nastaviť cieľ';

  @override
  String healthTargetTitle(String metric) {
    return 'Cieľ: $metric';
  }

  @override
  String get healthTargetPerDay => 'Za deň';

  @override
  String get healthTargetHint => 'Ak nechcete cieľ, nechajte pole prázdne.';

  @override
  String get healthUsed => 'Použitá';

  @override
  String get healthDaySourcesNote =>
      'Endurain použije prvý zdroj vo vašom poradí, ktorý má hodnotu.';

  @override
  String get healthChangeOrder => 'Zmeniť poradie zdrojov';

  @override
  String get healthSources => 'Zdroje';

  @override
  String get healthSourcesSubtitle =>
      'Odkiaľ pochádzajú vaše údaje a čo sa použije ako prvé';

  @override
  String get healthSourcesOrderNote =>
      'Keď má deň viacero hodnôt, použije sa prvý zdroj v tomto zozname, ktorý nejakú má. Platí to aj pre minulé dni.';

  @override
  String get healthSaveOrder => 'Uložiť poradie';

  @override
  String get healthOrderSaved => 'Poradie uložené.';

  @override
  String get healthYourSources => 'Vaše zdroje';

  @override
  String healthSourceSince(String date) {
    return 'Od $date';
  }

  @override
  String get healthRenameSource => 'Premenovať zdroj';

  @override
  String get healthSourceName => 'Názov';

  @override
  String get healthSourceNameHint =>
      'Ak chcete použiť vlastný názov aplikácie, nechajte pole prázdne.';

  @override
  String get sensorsTitle => 'Senzory';

  @override
  String get sensorsSettingsSubtitle =>
      'Snímače tepovej frekvencie a ďalšie externé senzory';

  @override
  String get sensorsHeartRateSection => 'Tep';

  @override
  String get sensorsHeartRateHelp =>
      'Spárujte snímač tepovej frekvencie Bluetooth, aby ste videli svoj tep naživo.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth je vypnuté. Zapnite ho na pripojenie senzora.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Povoľte prístup k Bluetooth na pripojenie senzora.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Toto zariadenie nepodporuje Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Hľadať senzory';

  @override
  String get sensorsScanning => 'Hľadanie…';

  @override
  String get sensorsStopScan => 'Zastaviť';

  @override
  String get sensorsNoDevices => 'Zatiaľ neboli nájdené žiadne snímače tepu.';

  @override
  String get sensorsAvailableSection => 'Dostupné senzory';

  @override
  String get sensorsSavedSection => 'Uložený senzor';

  @override
  String get sensorsConnect => 'Pripojiť';

  @override
  String get sensorsConnecting => 'Pripája sa…';

  @override
  String get sensorsConnected => 'Pripojené';

  @override
  String get sensorsDisconnect => 'Odpojiť';

  @override
  String get sensorsForget => 'Zabudnúť';

  @override
  String get sensorsConnectionFailed => 'Pripojenie zlyhalo. Skúste to znova.';

  @override
  String get sensorsPermissionRequired =>
      'Na hľadanie senzorov sa vyžaduje povolenie Bluetooth.';

  @override
  String get sensorsUnknownDevice => 'Neznámy senzor';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Výkon';

  @override
  String get sensorsPowerHelp =>
      'Spárujte merač výkonu Bluetooth, aby ste videli svoj výkon naživo.';

  @override
  String get sensorsNoPowerDevices =>
      'Zatiaľ neboli nájdené žiadne merače výkonu.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadencia';

  @override
  String get sensorsCadenceHelp =>
      'Spárujte snímač kadencie Bluetooth, aby ste videli svoju kadenciu naživo.';

  @override
  String get sensorsNoCadenceDevices =>
      'Zatiaľ neboli nájdené žiadne snímače kadencie.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Vzdialené hlásenie pádov';

  @override
  String get diagnosticsRemoteEnable => 'Odosielať hlásenia o pádoch';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Odosielajte hlásenia o pádoch a chybách na diagnostický server. Je to nezávislé od miestnej diagnostiky; môžete zapnúť oboje, jedno alebo nič.';

  @override
  String get diagnosticsRemoteActive => 'Hlásenia o pádoch sa odosielajú';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Vzdialené hlásenie pádov nie je v tejto verzii dostupné.';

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
  String get unitsTitle => 'Jednotky';

  @override
  String get unitsSubtitle =>
      'Jednotky vzdialenosti, rýchlosti, prevýšenia a hmotnosti';

  @override
  String get unitsSystemDefault => 'Podľa regiónu zariadenia';

  @override
  String get unitsMetric => 'Metrické (km, kg)';

  @override
  String get unitsImperial => 'Imperiálne (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Server sa pokúsil presmerovať na nezabezpečené pripojenie. Požiadavka bola zablokovaná na ochranu vašich prihlasovacích údajov.';

  @override
  String get errorTooManyRedirects =>
      'Server presmeroval príliš veľakrát. Skontrolujte adresu servera.';

  @override
  String get audioAnnouncementsTitle => 'Hlasové oznámenia';

  @override
  String get audioAnnouncementsSubtitle =>
      'Hlasové aktualizácie vzdialenosti, času, tempa alebo rýchlosti';

  @override
  String get audioAnnouncementsMasterSwitch => 'Oznamovať priebeh aktivity';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Počas záznamu nahlas oznamuje vzdialenosť, čas, tempo alebo rýchlosť';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Stlmiť iný zvuk počas rozprávania';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Dočasne zníži hlasitosť iného zvuku počas každého oznámenia';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Oznamovať pri týchto aktivitách';

  @override
  String get audioAnnouncementsByDistance => 'Vzdialenosť';

  @override
  String get audioAnnouncementsByTime => 'Čas';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Každých $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Každých $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Zmenšiť interval';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Zväčšiť interval';

  @override
  String get audioAnnouncementsPreview => 'Prehrať ukážku';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Ukážka hlásenia nie je na tomto zariadení dostupná';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Zmeny sa prejavia pri ďalšom zázname.';

  @override
  String get recordingViewStats => 'Štatistiky';

  @override
  String get activitySplitCurrent => 'Aktuálny úsek';

  @override
  String get activitySplitLast => 'Posledný úsek';

  @override
  String get activityLap => 'Okruh';

  @override
  String activityLapNumber(int number) {
    return 'Okruh $number';
  }

  @override
  String get activityLapLast => 'Posledný okruh';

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
  String get activityLapsHeading => 'Okruhy';

  @override
  String get recordingScreenSettingsTitle => 'Obrazovka záznamu';

  @override
  String get recordingScreenSettingsSubtitle => 'Čo záznam zobrazí po spustení';

  @override
  String get recordingScreenSettingsDescription =>
      'Vyberte zobrazenie, v ktorom sa začína nový záznam. Medzi štatistikami a mapou môžete kedykoľvek prepínať; prepnutie toto nastavenie nemení.';

  @override
  String get splitSettingsTitle => 'Úseky';

  @override
  String get splitSettingsSubtitle => 'Dĺžka úseku pre každú aktivitu';

  @override
  String get splitSettingsDescription =>
      'Úseky sa zobrazujú počas záznamu a hlasové oznamy zaznejú na konci každého úseku.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Obľúbené aktivity';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Aktivity zobrazené ako prvé';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Tieto štyri aktivity sa zobrazujú ako prvé, keď vyberáte aktivitu, v aplikácii aj na hodinkách. Ostatné nájdete v časti Ďalšie aktivity.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Obľúbená $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Oznamy zaznejú na konci každého úseku. Dĺžku úseku nastavíte v časti Úseky.';

  @override
  String get recordingViewMap => 'Mapa';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Vzdialenosť $distance. Čas $duration. Okruh: $lapMetric. Celkovo: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Bez tempa';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value na kilometer';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value na míľu';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Okruh $lap. Čas $duration. Vzdialenosť $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Ak chcete importovať svoje zdravotné údaje, prihláste sa znova.';

  @override
  String get errorHealthDataImportFailed =>
      'Vaše zdravotné údaje sa nepodarilo importovať. Skúste to znova.';

  @override
  String get errorHealthDataRefused => 'Server túto hodnotu neprijal.';

  @override
  String get errorHealthDataSourceLimit =>
      'Váš účet už obsahuje zdravotné údaje z maximálneho počtu aplikácií, ktorý server prijíma. Údaje z novej aplikácie nemožno importovať.';

  @override
  String get healthDataTitle => 'Denné zdravotné údaje';

  @override
  String get healthDataSettingsSubtitle =>
      'Importujte kroky, spánok, hmotnosť a vodu';

  @override
  String healthDataSetupIntro(String store) {
    return 'Vyberte, čo môže Endurain čítať z $store a odosielať na váš server. Nič sa neodošle, kým nespustíte import alebo nezapnete automatický import.';
  }

  @override
  String get healthDataTotalPerDay => 'Spolu za deň';

  @override
  String get healthDataSleepAndRecovery => 'Spánok a regenerácia';

  @override
  String get healthDataSleepDescription =>
      'Fázy, tepová frekvencia, pokojová tepová frekvencia, HRV, okysličenie krvi, dýchanie a teplota pokožky počas noci';

  @override
  String get healthDataWeightDescription =>
      'Spolu s telesným tukom, ak bol zmeraný';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Spolu s telesným tukom a vodou v tele, ak boli zmerané';

  @override
  String get healthDataHowFarBack => 'Ako ďaleko dozadu';

  @override
  String get healthDataRange90Days => 'Posledných 90 dní';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Odosiela sa na $server. Endurain tu nikdy nemení vaše údaje v $store.';
  }

  @override
  String get healthDataContinue => 'Pokračovať';

  @override
  String get healthDataAutoSubtitle =>
      'Pri otvorení aplikácie a, ak je to povolené, na pozadí';

  @override
  String get healthDataWhatToImport => 'Čo importovať';

  @override
  String get healthDataNothingSelected => 'Nič nie je vybraté';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dní s krokmi',
      many: 'Dňa s krokmi',
      few: 'Dni s krokmi',
      one: 'Deň s krokmi',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nocí spánku',
      many: 'Noci spánku',
      few: 'Noci spánku',
      one: 'Noc spánku',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Záznamov hmotnosti',
      many: 'Záznamu hmotnosti',
      few: 'Záznamy hmotnosti',
      one: 'Záznam hmotnosti',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dní s vodou',
      many: 'Dňa s vodou',
      few: 'Dni s vodou',
      one: 'Deň s vodou',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Zatiaľ neimportované';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted krokov',
      many: '$formatted kroku',
      few: '$formatted kroky',
      one: '$formatted krok',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return 'Spánok: $duration';
  }

  @override
  String healthDataWaterValue(String volume) {
    return 'Voda: $volume';
  }

  @override
  String get healthDataImport => 'Importovať';

  @override
  String healthDataImportFrom(String store) {
    return 'Importovať z $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importovať $count dní',
      many: 'Importovať $count dňa',
      few: 'Importovať $count dni',
      one: 'Importovať $count deň',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importujú sa dni: $done z $total';
  }

  @override
  String get healthDataStop => 'Zastaviť';

  @override
  String get healthDataStopping => 'Zastavuje sa…';

  @override
  String get healthDataUpToDate => 'Aktuálne';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Posledný import: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Posledný import sa nedokončil';

  @override
  String get healthDataNoneFound =>
      'Za tieto dni sa nenašli žiadne zdravotné údaje.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Prístup pre Endurain môže byť vypnutý. iOS to aplikáciám neoznamuje.';

  @override
  String get healthDataHowToChangeIos =>
      'Otvorte aplikáciu Zdravie, klepnite na svoj profilový obrázok, potom na položku Aplikácie a služby a vyberte Endurain. Zapnite údaje, ktoré chcete importovať.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Nepovolené v Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect zdieľa staršie dni, iba ak povolíte „Prístup k minulým údajom“.';

  @override
  String get healthDataHistoryLimitIos =>
      'Staršie dni sa nezobrazujú, pretože Endurain smie čítať len vašu nedávnu históriu v aplikácii Zdravie. Ak ich chcete importovať, otvorte aplikáciu Zdravie, klepnite na svoj profilový obrázok, potom na položku Aplikácie a služby, vyberte Endurain a povoľte mu čítať celú históriu.';

  @override
  String healthDataServerLimit(String date) {
    return 'Váš server prijíma zdravotné údaje od $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dni od $date. Import zahŕňa celé obdobie.';
  }

  @override
  String get healthDataImportedEmpty => 'Zatiaľ nebolo nič importované.';

  @override
  String get healthDataInstallDescription =>
      'Na import zdravotných údajov sa vyžaduje Health Connect. Ak chcete pokračovať, nainštalujte ho alebo ho aktualizujte.';

  @override
  String get healthDataSignInTitle =>
      'Ak chcete importovať, prihláste sa znova';

  @override
  String get healthDataSignInMessage =>
      'Váš server potrebuje vedieť, ktorá aplikácia tieto údaje odosiela. Prihlásili ste sa skôr, ako mu to Endurain začal oznamovať.';

  @override
  String get healthDataSignInKeepsData =>
      'Vaše záznamy a nastavenia zostanú v tomto telefóne.';

  @override
  String get healthDataSignInButton => 'Prihlásiť sa znova';

  @override
  String healthDataFromTo(String from, String to) {
    return 'Od $from do $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Zmena teploty pokožky';
}
