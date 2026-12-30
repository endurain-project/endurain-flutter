// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get error => 'Chyba';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Zrušit';

  @override
  String get save => 'Uložit';

  @override
  String get back => 'Zpět';

  @override
  String get requiredField => 'Toto pole je povinné';

  @override
  String get invalidUrl => 'Zadejte platnou adresu URL';

  @override
  String get errorActivityUploadFailed => 'Aktivitu se nepodařilo nahrát';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Aktivitu se nepodařilo nahrát: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Formát souboru není podporován';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Soubor je poškozený nebo ho nelze přečíst';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'V souboru nebyly nalezeny žádné aktivity';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Při importu aktivity došlo k chybě. Zkuste to znovu.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Poskytovatel aktivit je momentálně nedostupný. Zkuste to později.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Nahrávání aktivit ještě není nastaveno';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Dočasný soubor aktivity se nepodařilo odstranit';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Soubor pro nahrání aktivity se nepodařilo připravit';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Tuto místní aktivitu se nepodařilo najít';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Místní aktivitu se nepodařilo odstranit';

  @override
  String get errorLocalDataDeleteFailed =>
      'Odhlášení proběhlo, ale některá místní data se nepodařilo odstranit';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Před odstraněním místních dat dokončete nebo zahoďte aktuální záznam';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Tato data uložila novější verze aplikace Endurain. Aktualizujte aplikaci, abyste je mohli otevřít.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Tento účet se již odstraňuje';

  @override
  String get errorAccountDeletionFailed =>
      'Účet se nepodařilo odstranit. Zkuste to znovu';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Jste jediným správcem tohoto serveru. Před odstraněním účtu nastavte správcem jiného uživatele';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Údaje o vašem účtu se nepodařilo načíst. Zkuste to znovu';

  @override
  String get errorAccountDeletionStepUpFailed => 'Heslo nebo kód je nesprávné';

  @override
  String get errorActivityLocalGpxMissing =>
      'Místní soubor aktivity není k dispozici';

  @override
  String get errorActivityLocalLoadFailed =>
      'Místní aktivity se nepodařilo načíst';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Tuto aktivitu se nepodařilo uložit';

  @override
  String get errorActivityLocalSaveFailed =>
      'Aktivitu se nepodařilo uložit místně';

  @override
  String get errorFetchProvidersFailed =>
      'Poskytovatele přihlášení se nepodařilo načíst';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Poskytovatele přihlášení se nepodařilo načíst: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Nastavení serveru se nepodařilo načíst';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Nastavení serveru se nepodařilo načíst: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Trénink se nepodařilo převést na soubor aktivity';

  @override
  String get errorHealthImportFailed => 'Trénink nelze importovat';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Trénink nelze importovat: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Přístup ke zdravotním údajům byl odepřen';

  @override
  String get errorHealthUnavailable =>
      'Zdravotní data nejsou na tomto zařízení k dispozici';

  @override
  String get errorHealthReadFailed => 'Nepodařilo se přečíst zdravotní údaje';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Vaše zdravotní data se nepodařilo načíst. Zkuste to znovu.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Změnu se nepodařilo uložit. Zkuste to znovu.';

  @override
  String get errorHealthEntryChanged =>
      'Údaj byl mezitím změněn jinde. Zkontrolujte ho a uložte znovu.';

  @override
  String get errorHealthEntryExists =>
      'Pro tento den už máte vlastní záznam. Chcete-li ho změnit, uložte znovu.';

  @override
  String get errorHealthEntryInvalid =>
      'Server tyto hodnoty nepřijal. Zkontrolujte je a zkuste to znovu.';

  @override
  String get errorHealthFastOverlaps =>
      'Tento půst se překrývá s jiným, nebo jiný půst stále probíhá.';

  @override
  String get errorHealthSaveFailed =>
      'Trénink se nepodařilo uložit do zdravotních údajů';

  @override
  String get errorLoginError => 'Nepodařilo se přihlásit';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Nepodařilo se přihlásit: $details';
  }

  @override
  String get errorLoginFailed => 'Přihlášení se nezdařilo';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Přihlášení se nezdařilo: $details';
  }

  @override
  String get errorMfaVerificationError => 'Kód MFA se nepodařilo ověřit';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Kód MFA se nepodařilo ověřit: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Ověření MFA se nezdařilo';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Ověření MFA se nezdařilo: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Ze serveru nebylo přijato žádné ID relace';

  @override
  String get errorMfaSessionMissing =>
      'Vaše přihlašovací relace byla ztracena. Přihlaste se prosím znovu.';

  @override
  String get errorSsoCallbackFailed =>
      'Jednotné přihlášení se nepodařilo dokončit. Zkuste to prosím znovu.';

  @override
  String get errorNotAuthenticated => 'Nejste přihlášeni';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Ověřovač přihlášení nebyl nalezen. Zahajte přihlášení znovu.';

  @override
  String get errorServerUrlNotConfigured => 'Adresa URL serveru není nastavena';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Tento server vyžaduje zabezpečené připojení (HTTPS)';

  @override
  String get errorSessionExpired =>
      'Platnost vaší relace vypršela. Přihlaste se znovu.';

  @override
  String get errorSsoTokenExchangeError =>
      'Přihlášení přes SSO se nepodařilo dokončit';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Přihlášení přes SSO se nepodařilo dokončit: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Výměna tokenů se nezdařila';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Výměna tokenů se nezdařila: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Vypršel časový limit požadavku. Zkontrolujte připojení a zkuste to znovu.';

  @override
  String get errorNetworkUnavailable =>
      'Server není dostupný. Zkontrolujte připojení a adresu serveru';

  @override
  String get errorSecureConnectionFailed =>
      'Nepodařilo se navázat zabezpečené připojení k serveru. Zkontrolujte, že je jeho certifikát platný a důvěryhodný pro toto zařízení a že má zařízení správné datum a čas.';

  @override
  String get errorServerUpgradeInProgress =>
      'Server se právě aktualizuje. Zkuste to znovu později.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Tento server používá starší verzi Endurainu. Aplikace vyžaduje Endurain $minimumVersion nebo novější.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Ze zabezpečeného úložiště nelze odstranit. Úložiště zařízení nemusí být dostupné.';

  @override
  String get errorSecureStorageReadFailed =>
      'Ze zabezpečeného úložiště nelze číst. Úložiště zařízení nemusí být dostupné.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Do zabezpečeného úložiště nelze zapisovat. Úložiště zařízení nemusí být dostupné.';

  @override
  String get errorSettingSaveFailed => 'Toto nastavení se nepodařilo uložit';

  @override
  String get errorUnexpectedResponseFormat =>
      'Server vrátil neočekávanou odpověď';

  @override
  String get errorUnsupportedHttpMethod => 'Nepodporovaná metoda HTTP';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Nepodporovaná metoda HTTP: $details';
  }

  @override
  String get errorSignUpFailed => 'Účet se nepodařilo vytvořit';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Účet se nepodařilo vytvořit: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Ověřovací e-mail se nepodařilo znovu odeslat. Zkuste to později.';

  @override
  String get errorSignUpUsernameTaken =>
      'Toto uživatelské jméno je už obsazené';

  @override
  String get errorSignUpDisabled => 'Tento server nepřijímá nové účty';

  @override
  String get errorSignUpStepUnsupported =>
      'Server odpověděl na registraci krokem, který tato verze aplikace nepodporuje. Aktualizujte aplikaci a zkuste to znovu.';

  @override
  String get errorLoginInvalidCredentials =>
      'Nesprávné uživatelské jméno nebo heslo. Pokud jste se nedávno zaregistrovali, váš účet možná stále čeká na ověření e-mailu nebo na schválení správcem.';

  @override
  String get loginTitle => 'Přihlášení';

  @override
  String get login => 'Přihlásit se';

  @override
  String get logout => 'Odhlásit se';

  @override
  String get logoutConfirmTitle => 'Odhlásit se';

  @override
  String get logoutConfirmMessage => 'Opravdu se chcete odhlásit?';

  @override
  String get legacyDataTitle => 'Aktivity z doby před aktualizací serveru';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'V tomto zařízení jsou aktivity uložené pro účet na tomto serveru z doby před jeho aktualizací. Jsou vaše, $username? Pokud ano, ty, které ještě čekají, se nahrají do vašeho účtu.';
  }

  @override
  String get legacyDataMessage =>
      'V tomto zařízení jsou aktivity uložené pro účet na tomto serveru z doby před jeho aktualizací. Patří k účtu, ke kterému jste se právě přihlásili? Pokud ano, ty, které ještě čekají, se do něj nahrají.';

  @override
  String get legacyDataConfirm => 'Jsou moje';

  @override
  String get legacyDataDecline => 'Nejsou moje';

  @override
  String get errorActivityUploadLimit =>
      'Server má rozpracováno příliš mnoho vašich nahrávání. Aplikace to zkusí znovu později.';

  @override
  String get errorPasswordChangeFailed => 'Heslo se nepodařilo změnit';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Heslo se nepodařilo změnit: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Server požádal o krok přihlášení, který tato verze aplikace nepodporuje. Aktualizujte aplikaci a zkuste to znovu.';

  @override
  String get errorSsoEmailMissing =>
      'Váš poskytovatel identity nesdílel e-mailovou adresu, která je potřeba k vytvoření účtu.';

  @override
  String get errorSsoEmailUnverified =>
      'Váš poskytovatel identity neověřil vaši e-mailovou adresu. Ověřte ji tam a zkuste to znovu.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Tomuto přihlášení neodpovídá žádný účet a tento server nevytváří účty automaticky. Obraťte se na správce.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Tuto e-mailovou adresu už používá jiný účet, ale tento poskytovatel se k němu nemůže přihlásit. Přihlaste se jinak nebo se obraťte na správce.';

  @override
  String get errorSsoApprovalPending => 'Váš účet čeká na schválení správcem.';

  @override
  String get errorSsoAccountDisabled =>
      'Tento účet je zakázán. Obraťte se na správce.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Tento server nepovoluje jednotné přihlášení z této aplikace. Požádejte správce, aby přidal com.endurain.endurain:/auth/sso/callback do ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Váš správce vyžaduje dvoufázové ověření. Nastavte ho ve webové aplikaci Endurain a zkuste to znovu.';

  @override
  String get errorActivityFileTooLarge =>
      'Soubor aktivity je pro tento server příliš velký';

  @override
  String get errorActivityUnsupportedFileType =>
      'Tento server tento druh souboru aktivity nepřijímá';

  @override
  String get errorTooManyRequests =>
      'Příliš mnoho pokusů. Chvíli počkejte a zkuste to znovu.';

  @override
  String get passwordChangeTitle => 'Zvolte nové heslo';

  @override
  String get passwordChangeMessage =>
      'Správce vám nastavil heslo. Pro dokončení přihlášení zvolte nové.';

  @override
  String get newPassword => 'Nové heslo';

  @override
  String get confirmNewPassword => 'Potvrďte nové heslo';

  @override
  String get passwordsDoNotMatch => 'Hesla se neshodují';

  @override
  String get changePassword => 'Změnit heslo';

  @override
  String get logoutServerFailedWarning =>
      'Odhlášení ze serveru se nezdařilo, ale odhlášení proběhlo místně';

  @override
  String get logoutAndDeleteLocalData => 'Odhlásit se a odstranit místní data';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Aktivity, trasy, importy zdravotních dat a relace z hodinek uložené v tomto zařízení budou odstraněny, včetně aktivit, které ještě nebyly nahrány. Tuto akci nelze vrátit zpět.';

  @override
  String get deleteAccount => 'Odstranit účet';

  @override
  String get deleteAccountWarning =>
      'Tím se natrvalo odstraní váš účet Endurain a vše, co o něm server uchovává: aktivity, zdravotní data, vybavení a nastavení. Odstraní se také aktivity a zdravotní importy uložené v tomto zařízení.';

  @override
  String get deleteAccountInWebApp =>
      'Váš účet se přihlašuje přes poskytovatele identity, takže odstranění se potvrzuje novým přihlášením ve webové aplikaci Endurain. Otevřete webovou aplikaci a účet odstraňte v jejím nastavení zabezpečení. Poté zde pomocí „Odhlásit se a odstranit místní data“ odstraňte data uložená v tomto zařízení.';

  @override
  String get deleteAccountOpenWebApp => 'Otevřít webovou aplikaci';

  @override
  String get deleteAccountConfirmTitle => 'Odstranit váš účet?';

  @override
  String get deleteAccountConfirmMessage =>
      'Váš účet a všechna jeho data budou natrvalo odstraněna. Tuto akci nelze vrátit zpět.';

  @override
  String get deleteAccountDone => 'Váš účet byl odstraněn.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Přihlášení přes SSO se nepodařilo otevřít v systémovém prohlížeči';

  @override
  String ssoSignInWith(String provider) {
    return 'Přihlásit se pomocí $provider';
  }

  @override
  String get ssoOrDivider => 'NEBO';

  @override
  String get next => 'Další';

  @override
  String get username => 'Uživatelské jméno';

  @override
  String get usernameHint => 'Zadejte své uživatelské jméno';

  @override
  String get password => 'Heslo';

  @override
  String get passwordHint => 'Zadejte své heslo';

  @override
  String get showPassword => 'Zobrazit heslo';

  @override
  String get mfaTitle => 'Dvoufaktorové ověření';

  @override
  String get mfaCode => 'Kód MFA';

  @override
  String get mfaCodeHint => 'Zadejte 6místný kód';

  @override
  String get mfaCodeRequired => 'Zadejte kód MFA';

  @override
  String get mfaBackupCode => 'Záložní kód';

  @override
  String get mfaBackupCodeHint =>
      'Zadejte jeden ze svých 8znakových záložních kódů';

  @override
  String get mfaUseBackupCode => 'Použít záložní kód';

  @override
  String get mfaUseAuthenticatorCode => 'Použít kód z ověřovací aplikace';

  @override
  String get verify => 'Ověřit';

  @override
  String get signUpLink => 'Nemáte účet? Zaregistrujte se';

  @override
  String get signUpCreateAccount => 'Vytvořit účet';

  @override
  String get signUpName => 'Jméno';

  @override
  String get signUpEmail => 'E-mail';

  @override
  String get signUpConfirmPassword => 'Potvrďte heslo';

  @override
  String get signUpPasswordFromEmail =>
      'Heslo si zvolíte pomocí odkazu, který vám pošleme e-mailem.';

  @override
  String get signUpInvalidUsername =>
      'Používejte jen písmena a–z bez diakritiky, číslice, tečky, spojovníky a podtržítka';

  @override
  String get signUpInvalidEmail => 'Zadejte platnou e-mailovou adresu';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Použijte alespoň $min znaků';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Zkontrolujte e-mail. Otevřete odkaz, který jsme poslali na $email, ověřte adresu a zvolte heslo.';
  }

  @override
  String get signUpAwaitApproval =>
      'Účet byl vytvořen. Než se budete moci přihlásit, musí ho schválit správce.';

  @override
  String get signUpReady => 'Účet byl vytvořen. Nyní se můžete přihlásit.';

  @override
  String get signUpBackToLogin => 'Zpět na přihlášení';

  @override
  String get signUpResendVerification => 'Znovu odeslat ověřovací e-mail';

  @override
  String get signUpResendSent =>
      'Pokud tato adresa čeká na ověření, je nový e-mail na cestě.';

  @override
  String get activityDiscard => 'Zahodit';

  @override
  String get activityDiscardConfirmMessage =>
      'Tímto odstraníte zaznamenané body této aktivity.';

  @override
  String get activityDiscardConfirmTitle => 'Zahodit aktivitu?';

  @override
  String get activityLocationPermissionDenied =>
      'K zaznamenání aktivity je vyžadováno oprávnění k poloze.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Oprávnění k poloze je blokováno. Otevřete nastavení a povolte přístup k poloze.';

  @override
  String get activityLocationPrecisionRequired =>
      'Záznam vyžaduje přesnou polohu. Otevřete nastavení a povolte přesnou polohu.';

  @override
  String get activityLocationServiceDisabled =>
      'Služby určování polohy jsou vypnuté.';

  @override
  String get activityLocationStreamFailed =>
      'Aktualizace polohy se neočekávaně zastavily.';

  @override
  String get activityGpxGenerationFailed =>
      'Soubor GPX aktivity se nepodařilo vytvořit.';

  @override
  String get activityLocalSaveFailed =>
      'Tuto aktivitu se nepodařilo uložit do tohoto zařízení.';

  @override
  String get activityOpenSettings => 'Otevřít nastavení';

  @override
  String get activityPause => 'Pozastavit';

  @override
  String get activityRecordingEmpty => 'Nebyly zaznamenány žádné body GPS.';

  @override
  String get activityRecordingFailed => 'Záznam se nezdařil.';

  @override
  String get activityResume => 'Pokračovat';

  @override
  String get activityRetryUpload => 'Zkusit nahrát znovu';

  @override
  String get activityDone => 'Hotovo';

  @override
  String get activityViewHistory => 'Zobrazit historii';

  @override
  String get activityDeleteLocal => 'Odstranit místní kopii';

  @override
  String get activityExportFile => 'Sdílet soubor aktivity';

  @override
  String get activityExportFileSubject => 'Aktivita Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => 'Odstranit místní aktivitu?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Tímto z tohoto zařízení odeberete záznam místní aktivity a soubor aktivity.';

  @override
  String get activityStart => 'Spustit';

  @override
  String get activityTrackingNotificationTitle => 'Zaznamenávání aktivity';

  @override
  String get activityTrackingNotificationText =>
      'Endurain sleduje vaši polohu, aby zaznamenal tuto aktivitu.';

  @override
  String get activityStatDistance => 'Vzdálenost';

  @override
  String get activityStatDuration => 'Čas';

  @override
  String get activityStatElapsedTime => 'Uplynulý čas';

  @override
  String get activityStatSpeed => 'Rychlost';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Nejvyšší rychlost';

  @override
  String get activityStatElevationGain => 'Převýšení';

  @override
  String get activityStatHeartRate => 'Tep';

  @override
  String get activityStatAvgHeartRate => 'Prům. tep';

  @override
  String get activityStatPower => 'Výkon';

  @override
  String get activityStatAvgPower => 'Prům. výkon';

  @override
  String get activityStatCadence => 'Kadence';

  @override
  String get activityStatAvgCadence => 'Prům. kadence';

  @override
  String get activityStop => 'Zastavit';

  @override
  String get activityStopAndSave => 'Zastavit a uložit';

  @override
  String get activityStopConfirmMessage =>
      'Zvolte, zda chcete tento záznam ponechat, nebo zahodit.';

  @override
  String get activityStopConfirmTitle => 'Ukončit aktivitu?';

  @override
  String get activityStopping => 'Zastavování';

  @override
  String get activityTypeHike => 'Turistika';

  @override
  String get activityTypeLabel => 'Typ aktivity';

  @override
  String get activityTypeOther => 'Jiné';

  @override
  String get activityTypeRide => 'Cyklistika';

  @override
  String get activityTypeRun => 'Běh';

  @override
  String get activityTypeWalk => 'Chůze';

  @override
  String get activityTypeTrailRun => 'Trailový běh';

  @override
  String get activityTypeTrackRun => 'Běh na dráze';

  @override
  String get activityTypeGravelRide => 'Gravel';

  @override
  String get activityTypeMtbRide => 'Horské kolo';

  @override
  String get activityTypeCommutingRide => 'Dojíždění na kole';

  @override
  String get activityTypeEbikeRide => 'Elektrokolo';

  @override
  String get activityTypeEbikeMountainRide => 'Elektrické horské kolo';

  @override
  String get activityTypeSnowShoeing => 'Sněžnice';

  @override
  String get activityTypeSailing => 'Plachtění';

  @override
  String get activityTypeRowing => 'Veslování';

  @override
  String get activityTypeKayaking => 'Kajak';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddleboarding';

  @override
  String get activityTypeSurf => 'Surfing';

  @override
  String get activityTypeWindsurf => 'Windsurfing';

  @override
  String get activityTypeOpenWaterSwimming => 'Plavání ve volné vodě';

  @override
  String get activityTypeAlpineSki => 'Alpské lyžování';

  @override
  String get activityTypeNordicSki => 'Běžecké lyžování';

  @override
  String get activityTypeSnowboard => 'Snowboarding';

  @override
  String get activityTypeIceSkate => 'Bruslení';

  @override
  String get activityTypeInlineSkating => 'Inline bruslení';

  @override
  String get activityTypeGroupRunning => 'Běh';

  @override
  String get activityTypeGroupCycling => 'Cyklistika';

  @override
  String get activityTypeGroupWalking => 'Chůze a turistika';

  @override
  String get activityTypeGroupWater => 'Vodní sporty';

  @override
  String get activityTypeGroupWinter => 'Zimní sporty';

  @override
  String get activityTypeMore => 'Další aktivity';

  @override
  String get activityUploadFailed => 'Nahrání se nezdařilo';

  @override
  String get activityUploadCleanupFailed =>
      'Nahráno, ale vyčištění se nezdařilo';

  @override
  String get activityUploadReady => 'Připraveno k nahrání';

  @override
  String get activityUploadAwaitingSignIn =>
      'Uloženo v tomto zařízení. Nahraje se po přihlášení.';

  @override
  String get activityUploaded => 'Nahráno';

  @override
  String get activityUploading => 'Nahrávání';

  @override
  String get activityUploadStatusPending => 'Čeká';

  @override
  String get activityUploadStatusUploaded => 'Nahráno';

  @override
  String get activityUploadStatusFailed => 'Nezdařilo se';

  @override
  String get activityHistoryTitle => 'Historie aktivit';

  @override
  String get activityHistorySettingsSubtitle =>
      'Dokončené aktivity uložené v tomto zařízení';

  @override
  String get activityRetainUploadedFiles => 'Ponechat nahrané soubory aktivit';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Po nahrání ukládá dokončené soubory aktivit do soukromého úložiště aplikace.';

  @override
  String get activityAutoPauseTitle => 'Automatická pauza';

  @override
  String get activityAutoPauseSubtitle =>
      'Automaticky pozastaví, když se přestanete pohybovat';

  @override
  String get activityAutoPauseToggleLabel => 'Automaticky pozastavit';

  @override
  String get activityAutoPauseToggleDescription =>
      'Záznam se pozastaví, když se přestanete pohybovat, a obnoví se, jakmile se znovu začnete pohybovat.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Vyberte, jak dlouho čekat bez pohybu, než dojde k pozastavení.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Aplikace pro Wear OS toto nastavení používá také. Pozastaví se hned, jak se zastavíte, bez prodlevy. Automatická pauza funguje jen u aktivit, které hodinky podporují. Trénink, který už na hodinkách běží, si ponechá nastavení, se kterým začal.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Aplikace pro Apple Watch tato nastavení používá také. Trénink, který už na hodinkách běží, si ponechá nastavení, se kterým začal.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekund',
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
      'Zaznamenává tep ze zařízení, jako jsou AirPods Pro 3. Spuštění záznamu pak ukončí trénink běžící v jiné aplikaci. Nepoužívá se, když je připojený snímač tepu Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Používat tep z Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Zaznamená se tak tep ze zařízení, jako jsou AirPods Pro 3. iOS to dovoluje jen tehdy, když v Endurainu běží trénink, čímž se ukončí trénink běžící v jiné aplikaci. Později to můžete změnit v Nastavení > Senzory.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Používat tep';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Nepoužívat';

  @override
  String get activityAutoPausedIndicator => 'Automatická pauza';

  @override
  String get activityPausedIndicator => 'Pozastaveno';

  @override
  String get activityLiveActivityStale =>
      'Otevřete Endurain a pokračujte v záznamu';

  @override
  String get startCountdownSettingsTitle => 'Odpočet před startem';

  @override
  String get startCountdownSettingsSubtitle =>
      'Odpočítávat před zahájením záznamu';

  @override
  String get startCountdownToggleLabel => 'Odpočítávat před startem';

  @override
  String get startCountdownToggleDescription =>
      'Dá vám čas schovat telefon, než začne záznam.';

  @override
  String get startCountdownDurationHelperText =>
      'Zvolte, jak dlouho odpočet trvá.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds sekund',
      many: '$seconds sekundy',
      few: '$seconds sekundy',
      one: '$seconds sekunda',
    );
    return '$_temp0';
  }

  @override
  String get startCountdownVoiceLabel => 'Odpočet nahlas';

  @override
  String get startCountdownVoiceDescription =>
      'Přečte nahlas poslední sekundy a oznámí, kdy záznam začal.';

  @override
  String get activityStartCountdownTitle => 'Záznam začne za';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Zbývá sekund: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Spustit hned';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Záznam zahájen';

  @override
  String get audioAnnouncementsAutoPaused => 'Záznam pozastaven';

  @override
  String get audioAnnouncementsAutoResumed => 'Záznam obnoven';

  @override
  String get activityHistoryEmpty =>
      'V tomto zařízení nejsou uloženy žádné dokončené aktivity.';

  @override
  String get activityHistoryLoadFailed =>
      'Místní aktivity se nepodařilo načíst.';

  @override
  String get activityHistoryRefresh => 'Obnovit';

  @override
  String get activityHistoryLocalActivities => 'Místní aktivity';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Doba trvání: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Vzdálenost: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Nahrání: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Načíst více';

  @override
  String get activityHistoryDetailsTitle => 'Podrobnosti aktivity';

  @override
  String get activityHistoryDetailsMissing =>
      'Tato místní aktivita již není k dispozici.';

  @override
  String get activityHistorySummary => 'Souhrn';

  @override
  String get activityHistoryActions => 'Akce';

  @override
  String get activityHistoryType => 'Typ';

  @override
  String get activityHistoryStartedAt => 'Zahájeno';

  @override
  String get activityHistoryEndedAt => 'Ukončeno';

  @override
  String get activityHistoryDurationLabel => 'Doba trvání';

  @override
  String get activityHistoryDistanceLabel => 'Vzdálenost';

  @override
  String get activityHistoryAverageSpeed => 'Průměrná rychlost';

  @override
  String get activityHistoryPointCount => 'Body GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Nahrání';

  @override
  String get activityHistoryFileStatus => 'Soubor aktivity';

  @override
  String get activityRouteMapSemanticsLabel => 'Mapa trasy aktivity';

  @override
  String get activityHistoryFileAvailable => 'Uloženo v tomto zařízení';

  @override
  String get activityHistoryFileMissing => 'Není k dispozici v tomto zařízení';

  @override
  String get recordTab => 'Záznam';

  @override
  String get myLocation => 'Moje poloha';

  @override
  String get mapSemanticsLabel => 'Mapa vaší polohy a zaznamenané trasy';

  @override
  String get settingsTab => 'Nastavení';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® je registrovaná ochranná známka João Vitória Silva';

  @override
  String get settingsScreen => 'Nastavení';

  @override
  String get settingsSectionAccount => 'Účet';

  @override
  String get settingsSectionGeneral => 'Obecné';

  @override
  String get settingsSectionRecording => 'Záznam';

  @override
  String get settingsSectionDevices => 'Zařízení a integrace';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsSectionPrivacySupport => 'Soukromí a podpora';

  @override
  String get deviceAccessTitle => 'Přístup k zařízení';

  @override
  String get deviceAccessSubtitle =>
      'Spravujte přístup k údajům o poloze a zdraví';

  @override
  String get deviceAccessLocationSection => 'Poloha';

  @override
  String get deviceAccessHealthSection => 'Zdravotní údaje';

  @override
  String get deviceAccessLocationTitle => 'Přístup k poloze';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Přístup k Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Povoleno';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth je vypnutý';

  @override
  String get deviceAccessBluetoothBlocked => 'Blokováno v nastavení systému';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Není povoleno';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Není k dispozici na tomto zařízení';

  @override
  String get deviceAccessChecking => 'Kontrola přístupu…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Služby určování polohy jsou vypnuté';

  @override
  String get deviceAccessLocationAlways => 'Povoleno vždy';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Povoleno při používání aplikace';

  @override
  String get deviceAccessLocationApproximate =>
      'Povoleno, pouze přibližná poloha';

  @override
  String get deviceAccessLocationBlocked => 'Blokováno v nastavení systému';

  @override
  String get deviceAccessLocationNotAllowed => 'Není povoleno';

  @override
  String get deviceAccessHealthUnavailable =>
      'Není k dispozici na tomto zařízení';

  @override
  String get deviceAccessHealthRequired => 'Vyžaduje se Health Connect';

  @override
  String get deviceAccessHealthSetUp => 'Přístup ke zdravotním údajům nastaven';

  @override
  String get deviceAccessHealthNeedsAttention => 'Přístup vyžaduje pozornost';

  @override
  String get deviceAccessHealthNotAllowed => 'Není povoleno';

  @override
  String get language => 'Jazyk';

  @override
  String get languageSystemDefault => 'Výchozí podle systému';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Přihlásit se';

  @override
  String get signInConnectServerSubtitle =>
      'Zaznamenávejte offline nyní a aktivity synchronizujte později';

  @override
  String get serverSettingsTitle => 'Nastavení serveru';

  @override
  String connectedToServer(String server) {
    return 'Připojeno k $server';
  }

  @override
  String get loggedIn => 'Přihlášeno';

  @override
  String get serverNotSecure => 'Nezabezpečeno (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Váš server Endurain je potřeba aktualizovat na verzi $minimumVersion nebo novější. Do té doby zůstanou aktivity v tomto telefonu a nahrají se po aktualizaci.';
  }

  @override
  String get serverSignInHintBanner =>
      'Aktivity se ukládají v tomto telefonu. Přihlaste se ke svému serveru Endurain a nahrajte je.';

  @override
  String get serverSignInHintDismiss => 'Skrýt';

  @override
  String get notConfigured => 'Nenastaveno';

  @override
  String get notLoggedIn => 'Nepřihlášeno';

  @override
  String get serverUrl => 'Adresa URL serveru';

  @override
  String get serverProtocol => 'Protokol';

  @override
  String get serverUrlHint => 'priklad.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Přihlášení k $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Nezabezpečené připojení';

  @override
  String get warnHttpServerUrlMessage =>
      'Tato adresa URL serveru používá nešifrované HTTP. Vaše přihlašovací údaje a data budou přenášeny bez šifrování. Pokračujte pouze v případě, že rozumíte riziku a přijímáte ho.';

  @override
  String get warnHttpServerUrlConfirm => 'Přesto pokračovat';

  @override
  String get tileServerUrl => 'Adresa URL serveru mapových dlaždic';

  @override
  String get mapTilesSettingsTitle => 'Mapové dlaždice';

  @override
  String get mapTilesSettingsSubtitle => 'Server dlaždic pro vykreslování map';

  @override
  String get mapTilesSettingsNote =>
      'Platí, dokud jste připojeni k tomuto serveru. Po opětovném přihlášení se nahradí nastavením dlaždic vašeho serveru, pokud ho server má.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Nastavení mapových dlaždic se nepodařilo načíst.';

  @override
  String get tryAgain => 'Zkusit znovu';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Jiný hostitel serveru dlaždic';

  @override
  String get tileServerHostWarningMessage =>
      'Hostitel serveru dlaždic se liší od hostitele vašeho serveru Endurain. Dlaždice budou načteny ze serveru třetí strany. Chcete pokračovat?';

  @override
  String get savedSuccessfully => 'Nastavení bylo úspěšně uloženo';

  @override
  String get diagnostics => 'Diagnostika';

  @override
  String get diagnosticsSubtitle => 'Místní kontext pádů';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Zásady ochrany osobních údajů';

  @override
  String get privacyPolicySubtitle => 'Jak Endurain nakládá s vašimi daty';

  @override
  String get openLinkFailed => 'Odkaz se nepodařilo otevřít';

  @override
  String get diagnosticsTitle => 'Diagnostika';

  @override
  String get diagnosticsCollection => 'Shromažďování';

  @override
  String get diagnosticsEnable => 'Shromažďovat diagnostiku';

  @override
  String get diagnosticsEnableSubtitle =>
      'Ukládat nedávné události a chyby aplikace v tomto zařízení';

  @override
  String get diagnosticsDisabled =>
      'Shromažďování diagnostiky je vypnuto. Zapněte je, chcete-li začít zaznamenávat události a chyby aplikace v tomto zařízení.';

  @override
  String get diagnosticsEmpty => 'Zatím nebyla zachycena žádná diagnostika.';

  @override
  String get diagnosticsCopy => 'Kopírovat';

  @override
  String get diagnosticsCopied => 'Diagnostika zkopírována';

  @override
  String get diagnosticsClear => 'Vymazat';

  @override
  String get diagnosticsCleared => 'Diagnostika vymazána';

  @override
  String get diagnosticsSummary => 'Souhrn';

  @override
  String get diagnosticsLastUpdated => 'Naposledy aktualizováno';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Události: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Chyby: $count';
  }

  @override
  String get diagnosticsEvents => 'Události';

  @override
  String get diagnosticsNoEvents => 'Nezachyceny žádné události';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Událost: $event';
  }

  @override
  String get diagnosticsErrors => 'Chyby';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Chyba: $type';
  }

  @override
  String get diagnosticsActions => 'Akce';

  @override
  String get diagnosticsRawReport => 'Nezpracovaná zpráva';

  @override
  String get healthSyncSettingsTitle => 'Synchronizace zdravotních dat';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importujte tréninky z vaší zdravotní platformy';

  @override
  String get healthSyncScreenTitle => 'Synchronizace zdravotních dat';

  @override
  String get healthAccessScreenTitle => 'Přístup ke zdravotním údajům';

  @override
  String get healthAccessSettingsSubtitle =>
      'Ukládat záznamy a importovat tréninky';

  @override
  String get healthAccessSaveSection => 'Ukládání';

  @override
  String get healthAccessImportSection => 'Import';

  @override
  String get healthAccessImportSignedOut =>
      'Chcete-li importovat tréninky, přihlaste se k serveru Endurain.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS aplikacím neříká, zda mohou číst data ze Zdraví. Pokud při importu chybí tréninky, zkontrolujte přístup Endurain ke čtení v aplikaci Zdraví.';

  @override
  String get healthAccessHowToChange => 'Jak změnit přístup';

  @override
  String get healthAccessHowToChangeIos =>
      'Otevřete aplikaci Zdraví, klepněte na svůj profilový obrázek, poté na Aplikace a služby a vyberte Endurain. Zapněte, co může Endurain sdílet pro ukládání záznamů a co může číst pro import tréninků.';

  @override
  String get healthAccessAllow => 'Povolit přístup';

  @override
  String get healthAccessWorkouts => 'Tréninky';

  @override
  String get healthAccessWorkoutRoutes => 'Tréninkové trasy';

  @override
  String get healthAccessHeartRate => 'Srdeční frekvence';

  @override
  String get healthAccessDistance => 'Vzdálenost';

  @override
  String get healthAccessEnergy => 'Spálená energie';

  @override
  String get healthAccessAllowed => 'Povoleno';

  @override
  String get healthAccessNeedsAttention => 'Vyžaduje pozornost';

  @override
  String get healthAccessManagedBySystem => 'Spravováno v nastavení systému';

  @override
  String get healthAccessBlockedTitle => 'Povolte přístup v Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect se přestane ptát, když je přístup dvakrát odmítnut. Otevřete Health Connect a povolte aplikaci Endurain ukládat a číst tréninky, trasy, vzdálenost a tepovou frekvenci.';

  @override
  String get healthAccessOpenHealthConnect => 'Otevřít Health Connect';

  @override
  String get healthSyncAuthorize => 'Začít importovat';

  @override
  String get healthSyncInstallProvider => 'Nainstalovat Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect je vyžadován pro synchronizaci tréninků. Chcete-li pokračovat, nainstalujte jej.';

  @override
  String get healthSyncUnsupported =>
      'Synchronizace zdravotních dat není na tomto zařízení k dispozici.';

  @override
  String get healthSyncSelectAll => 'Vybrat vše';

  @override
  String get healthSyncClearSelection => 'Zrušit výběr';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importovat vybrané ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return 'Importováno tréninků: $count.';
  }

  @override
  String get healthSyncNoRouteLabel => 'Bez trasy GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Vyžaduje přístup k trase';

  @override
  String get healthSyncEmptyState =>
      'Ve vybraném období nebyly nalezeny žádné tréninky.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Pokud některý trénink chybí, zkontrolujte v aplikaci Zdraví, že Endurain smí číst tréninky. iOS Endurainu nesděluje, když je tento přístup vypnutý.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Některé tréninky nelze importovat, dokud nebude udělen přístup k trasám cvičení. Otevřete Health Connect → Oprávnění a povolte pro Endurain trasy cvičení.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Tréninky venku bez GPS trasy se nahrají bez mapy. Pokud aplikace Zdraví u některého trasu zobrazuje, otevřete v aplikaci Zdraví svůj profil, poté Aplikace a služby, vyberte Endurain a zapněte trasy cvičení.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Některé starší tréninky mohou chybět. Pokud nepovolíte „Přístup k minulým datům“, Health Connect sdílí jen tréninky od 30 dnů před tím, než jste aplikaci Endurain poprvé udělili přístup.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Starší tréninky se nezobrazují, protože Endurain smí číst jen vaši nedávnou historii ve Zdraví. Chcete-li je importovat, otevřete aplikaci Zdraví, klepněte na svůj profilový obrázek, poté na Aplikace a služby, vyberte Endurain a povolte mu číst celou historii.';

  @override
  String get healthSyncReviewAccess => 'Zkontrolovat přístup';

  @override
  String get healthSyncAutoSyncTitle => 'Importovat automaticky';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Nové tréninky, při otevření aplikace a, pokud je to povoleno, na pozadí.';

  @override
  String get healthSyncStopImporting => 'Ukončit import';

  @override
  String get healthSyncStopImportingTitle => 'Ukončit import tréninků?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automatický import se vypne a tento telefon zapomene, které tréninky pro tento server importoval. Importované aktivity zůstanou v historii a Endurain si ponechá přístup ke zdravotním údajům.';

  @override
  String get healthSyncBadgeNonImportable => 'Nelze importovat';

  @override
  String get healthSaveToggleLabel => 'Ukládat záznamy';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Každý trénink zaznamenaný na tomto iPhonu se přidá do Apple Health i s trasou, vzdáleností a tepovou frekvencí. Apple Watch si své tréninky ukládají samy.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Každý trénink zaznamenaný na tomto telefonu nebo na hodinkách s Wear OS se přidá do Health Connect i s trasou, vzdáleností a tepovou frekvencí.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain nemá povolení ukládat tréninky.';

  @override
  String get healthSyncViewAvailable => 'Dostupné';

  @override
  String get healthSyncViewImported => 'Importované';

  @override
  String get healthSyncDateRange => 'Období tréninků';

  @override
  String get healthSyncRange30Days => 'Posledních 30 dní';

  @override
  String get healthSyncRange3Months => 'Poslední 3 měsíce';

  @override
  String get healthSyncRange6Months => 'Posledních 6 měsíců';

  @override
  String get healthSyncRangeYear => 'Poslední rok';

  @override
  String get healthSyncRangeAll => 'Celá historie';

  @override
  String get healthSyncRangeCustom => 'Vlastní období';

  @override
  String get healthSyncImportedEmpty =>
      'Pro toto připojení nejsou importované tréninky.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importováno: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Obnovit';

  @override
  String get healthTab => 'Zdraví';

  @override
  String get healthGroupRecovery => 'Regenerace';

  @override
  String get healthGroupBody => 'Tělo';

  @override
  String get healthGroupHabits => 'Denní návyky';

  @override
  String get healthMetricSleep => 'Spánek';

  @override
  String get healthMetricRestingHeartRate => 'Klidová tepová frekvence';

  @override
  String get healthMetricOvernightHrv => 'Noční HRV';

  @override
  String get healthMetricSkinTemperature => 'Teplota kůže';

  @override
  String get healthMetricWeight => 'Hmotnost';

  @override
  String get healthMetricSteps => 'Kroky';

  @override
  String get healthMetricWater => 'Voda';

  @override
  String get healthMetricFasting => 'Půst';

  @override
  String get healthMetricBowelMovements => 'Stolice';

  @override
  String get healthFromBaseline => 'Oproti vaší obvyklé hodnotě';

  @override
  String get healthNoDataToday => 'Dnes žádná data';

  @override
  String get healthNoDataYet => 'Zatím žádná data';

  @override
  String healthTarget(String value) {
    return 'Cíl: $value';
  }

  @override
  String get healthNoTarget => 'Bez cíle';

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
  String get healthLastFast => 'Poslední půst';

  @override
  String get healthNotFasting => 'Bez půstu';

  @override
  String get healthRangeWeek => '7 dní';

  @override
  String get healthRangeMonth => '30 dní';

  @override
  String get healthRangeQuarter => '90 dní';

  @override
  String get healthRangeYear => 'Rok';

  @override
  String get healthRangeAll => 'Vše';

  @override
  String healthAveragePerDay(String period) {
    return 'Denní průměr, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Průměr, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Poslední hodnota, $day';
  }

  @override
  String get healthBestDay => 'Nejlepší den';

  @override
  String get healthBestWeek => 'Nejlepší týden';

  @override
  String get healthBestMonth => 'Nejlepší měsíc';

  @override
  String get healthLongestNight => 'Nejdelší noc';

  @override
  String get healthLowest => 'Minimum';

  @override
  String get healthHighest => 'Maximum';

  @override
  String get healthDaysOnTarget => 'Dny se splněným cílem';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count z $total';
  }

  @override
  String get healthWeightChange => 'Změna';

  @override
  String get healthBodyFat => 'Tělesný tuk';

  @override
  String get healthDays => 'Dny';

  @override
  String get healthNights => 'Noci';

  @override
  String get healthEntries => 'Záznamy';

  @override
  String get healthFasts => 'Půsty';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dalších zdrojů',
      many: '$count dalšího zdroje',
      few: '$count další zdroje',
      one: '$count další zdroj',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Zadáno v Endurainu';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin přes $app';
  }

  @override
  String get healthSourceUnnamed => 'Nepojmenovaný zdroj';

  @override
  String get healthWeeklyAverages =>
      'Každý bod představuje průměrný den jednoho týdne.';

  @override
  String get healthMonthlyAverages =>
      'Každý bod představuje průměrný den jednoho měsíce.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Váš server zobrazuje zdravotní data za posledních $count dní.',
      many: 'Váš server zobrazuje zdravotní data za posledního $count dne.',
      few: 'Váš server zobrazuje zdravotní data za poslední $count dny.',
      one: 'Váš server zobrazuje zdravotní data za poslední $count den.',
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
    return '$metric, $period. Průměr $average, minimum $lowest, maximum $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, nedávný trend';
  }

  @override
  String get healthNoRecords => 'V tomto období nejsou žádné záznamy';

  @override
  String get healthGuestTitle => 'Vaše zdravotní data na jednom místě';

  @override
  String get healthGuestMessage =>
      'Přihlaste se k serveru Endurain a uvidíte svůj spánek, hmotnost, kroky a další údaje.';

  @override
  String get healthServerTooOldTitle => 'Aktualizujte svůj server';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Vaše zdravotní data se zde zobrazí po aktualizaci serveru. Nyní na něm běží Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Zatím žádná zdravotní data';

  @override
  String get healthLoadFailedTitle =>
      'Vaše zdravotní data se nepodařilo načíst';

  @override
  String get healthRefreshFailed =>
      'Obnovení se nezdařilo. Tyto hodnoty jsou starší.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Spánek, $start–$end';
  }

  @override
  String get healthAsleep => 'Spánek';

  @override
  String healthSleepScore(String score) {
    return 'Skóre: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Skóre: $score, vypočítal Endurain';
  }

  @override
  String get healthStageAwake => 'Bdění';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Lehký';

  @override
  String get healthStageDeep => 'Hluboký';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '${count}krát',
      many: '${count}krát',
      few: '${count}krát',
      one: '${count}krát',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Fáze spánku od $start do $end';
  }

  @override
  String get healthDuringTheNight => 'Během noci';

  @override
  String get healthHeartRate => 'Tepová frekvence';

  @override
  String get healthBloodOxygen => 'Okysličení krve';

  @override
  String get healthBreathing => 'Dýchání';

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
    return 'Minimum: $value';
  }

  @override
  String get healthHrvBalanced => 'Vyvážená';

  @override
  String get healthHrvUnbalanced => 'Nevyvážená';

  @override
  String get healthHrvLow => 'Nízká';

  @override
  String get healthHrvPoor => 'Špatná';

  @override
  String get healthFastInProgress => 'Probíhá půst';

  @override
  String healthFastStarted(String time) {
    return 'Začátek: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Cíle dosáhnete: $time';
  }

  @override
  String get healthFastTargetReached => 'Cíl dosažen';

  @override
  String get healthFastTotal => 'Půsty';

  @override
  String get healthFastStreak => 'Aktuální série';

  @override
  String get healthFastLongestStreak => 'Nejdelší série';

  @override
  String get healthFastAverage => 'Průměrná délka';

  @override
  String get healthFastTime => 'Celkový čas';

  @override
  String get healthFastCompletion => 'Dokončeno';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      many: '$count dne',
      few: '$count dny',
      one: '$count den',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Jedno jídlo denně';

  @override
  String get healthFastCustom => 'Vlastní';

  @override
  String get healthFastStatusInProgress => 'Probíhá';

  @override
  String get healthFastStatusCompleted => 'Dokončeno';

  @override
  String get healthFastStatusBroken => 'Přerušeno';

  @override
  String get healthFastStatusCancelled => 'Zrušeno';

  @override
  String get healthFastsEmpty => 'Zatím žádné půsty';

  @override
  String healthBristolType(String type) {
    return 'Bristolský typ $type';
  }

  @override
  String get healthStoolBrown => 'Hnědá';

  @override
  String get healthStoolDarkBrown => 'Tmavě hnědá';

  @override
  String get healthStoolLightBrown => 'Světle hnědá';

  @override
  String get healthStoolYellow => 'Žlutá';

  @override
  String get healthStoolGreen => 'Zelená';

  @override
  String get healthStoolBlack => 'Černá';

  @override
  String get healthStoolRed => 'Červená';

  @override
  String get healthStoolWhite => 'Bílá';

  @override
  String healthWaterOwnNow(String value) {
    return 'Zatím $value';
  }

  @override
  String get healthAddComposition => 'Přidat složení těla';

  @override
  String get healthAddStages => 'Přidat fáze spánku';

  @override
  String get healthEnterTotal => 'Zadat celkové množství';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Tento čas je v budoucnosti.';

  @override
  String get healthWaterTotal => 'Celkem za den';

  @override
  String get healthFastLength => 'Délka';

  @override
  String get healthOrderUnsavedTitle => 'Zahodit nové pořadí?';

  @override
  String get healthOrderUnsavedMessage => 'Zatím jste ho neuložili.';

  @override
  String get healthLogTitle => 'Co chcete zaznamenat?';

  @override
  String get healthLogEntry => 'Přidat záznam';

  @override
  String healthLogMetric(String metric) {
    return 'Zaznamenat: $metric';
  }

  @override
  String get healthEditEntry => 'Upravit záznam';

  @override
  String get healthDeleteEntry => 'Odstranit záznam';

  @override
  String get healthDeleteTitle => 'Odstranit tento záznam?';

  @override
  String get healthDeleteMessage =>
      'Záznam se odstraní z vašeho serveru. Tuto akci nelze vrátit zpět.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Údaj se odstraní z vašeho serveru, ne však ze zdroje $source. Tuto akci nelze vrátit zpět.';
  }

  @override
  String get healthDelete => 'Odstranit';

  @override
  String get healthDay => 'Den';

  @override
  String get healthWokeUpOn => 'Den probuzení';

  @override
  String get healthEmptyMessage =>
      'Přidejte první záznam nebo importujte, co už máte v telefonu.';

  @override
  String healthSaveValue(String value) {
    return 'Uložit $value';
  }

  @override
  String get healthFieldRequired => 'Zadejte hodnotu.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Zadejte hodnotu od $lowest do $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Uloží se jako váš vlastní záznam. Endurain ho pak použije místo zdroje $source, pokud v pořadí svých zdrojů nedáte zdroj $source na první místo.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Zatím $value, zdroj: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Tělesná voda';

  @override
  String get healthMuscleMass => 'Svalová hmota';

  @override
  String get healthBoneMass => 'Hmotnost kostí';

  @override
  String get healthFellAsleep => 'Usnutí';

  @override
  String get healthWokeUp => 'Probuzení';

  @override
  String get healthTimeAsleep => 'Doba spánku';

  @override
  String get healthHours => 'Hodiny';

  @override
  String get healthMinutes => 'Minuty';

  @override
  String get healthSleepTooLong => 'To je delší než celá noc.';

  @override
  String get healthStagesTooLong =>
      'Hluboký, lehký a REM spánek dohromady přesahují dobu spánku.';

  @override
  String get healthNotSet => 'Nenastaveno';

  @override
  String get healthDateTime => 'Datum a čas';

  @override
  String get healthStoolType => 'Bristolský typ stolice';

  @override
  String get healthBristol1 => '1. Oddělené tvrdé hrudky';

  @override
  String get healthBristol2 => '2. Klobásovitá, hrudkovitá';

  @override
  String get healthBristol3 => '3. Klobásovitá s prasklinami';

  @override
  String get healthBristol4 => '4. Klobásovitá, hladká a měkká';

  @override
  String get healthBristol5 => '5. Měkké kousky s ostrými okraji';

  @override
  String get healthBristol6 => '6. Kašovitá, s roztřepenými okraji';

  @override
  String get healthBristol7 => '7. Tekutá';

  @override
  String get healthStoolColor => 'Barva';

  @override
  String get healthNotes => 'Poznámky';

  @override
  String get healthStartFast => 'Zahájit půst';

  @override
  String get healthEditFast => 'Upravit půst';

  @override
  String get healthFastType => 'Typ půstu';

  @override
  String get healthFastStart => 'Začátek';

  @override
  String get healthFastEnd => 'Konec';

  @override
  String get healthFastResult => 'Výsledek';

  @override
  String get healthFastEndBeforeStart => 'Konec musí být po začátku.';

  @override
  String get healthCompleteFast => 'Dokončit půst';

  @override
  String get healthBreakFast => 'Ukončit dříve';

  @override
  String get healthBreakFastTitle => 'Ukončit tento půst dříve?';

  @override
  String get healthBreakFastMessage =>
      'Půst skončí teď a uloží se jako přerušený.';

  @override
  String get healthCancelFast => 'Zrušit půst';

  @override
  String get healthCancelFastTitle => 'Zrušit tento půst?';

  @override
  String get healthCancelFastMessage =>
      'Půst skončí teď a uloží se jako zrušený.';

  @override
  String get healthKeepFasting => 'Pokračovat v půstu';

  @override
  String get healthSetTarget => 'Nastavit cíl';

  @override
  String healthTargetTitle(String metric) {
    return 'Cíl: $metric';
  }

  @override
  String get healthTargetPerDay => 'Za den';

  @override
  String get healthTargetHint => 'Pokud nechcete cíl, nechte pole prázdné.';

  @override
  String get healthUsed => 'Používá se';

  @override
  String get healthDaySourcesNote =>
      'Endurain použije první zdroj ve vašem pořadí, který má hodnotu.';

  @override
  String get healthChangeOrder => 'Změnit pořadí zdrojů';

  @override
  String get healthSources => 'Zdroje';

  @override
  String get healthSourcesSubtitle =>
      'Odkud pocházejí vaše data a co se použije přednostně';

  @override
  String get healthSourcesOrderNote =>
      'Když má den více hodnot, použije se první zdroj v tomto seznamu, který hodnotu má. Platí to i pro minulé dny.';

  @override
  String get healthSaveOrder => 'Uložit pořadí';

  @override
  String get healthOrderSaved => 'Pořadí uloženo.';

  @override
  String get healthYourSources => 'Vaše zdroje';

  @override
  String healthSourceSince(String date) {
    return 'Od $date';
  }

  @override
  String get healthRenameSource => 'Přejmenovat zdroj';

  @override
  String get healthSourceName => 'Název';

  @override
  String get healthSourceNameHint =>
      'Pokud chcete použít vlastní název aplikace, nechte pole prázdné.';

  @override
  String get sensorsTitle => 'Senzory';

  @override
  String get sensorsSettingsSubtitle =>
      'Snímače tepové frekvence a další externí senzory';

  @override
  String get sensorsHeartRateSection => 'Tep';

  @override
  String get sensorsHeartRateHelp =>
      'Spárujte snímač tepové frekvence Bluetooth, abyste viděli svůj tep živě.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth je vypnuté. Zapněte ho pro připojení senzoru.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Povolte přístup k Bluetooth pro připojení senzoru.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Toto zařízení nepodporuje Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Hledat senzory';

  @override
  String get sensorsScanning => 'Hledání…';

  @override
  String get sensorsStopScan => 'Zastavit';

  @override
  String get sensorsNoDevices => 'Zatím nebyly nalezeny žádné snímače tepu.';

  @override
  String get sensorsAvailableSection => 'Dostupné senzory';

  @override
  String get sensorsSavedSection => 'Uložený senzor';

  @override
  String get sensorsConnect => 'Připojit';

  @override
  String get sensorsConnecting => 'Připojování…';

  @override
  String get sensorsConnected => 'Připojeno';

  @override
  String get sensorsDisconnect => 'Odpojit';

  @override
  String get sensorsForget => 'Zapomenout';

  @override
  String get sensorsConnectionFailed =>
      'Připojení se nezdařilo. Zkuste to znovu.';

  @override
  String get sensorsPermissionRequired =>
      'Pro hledání senzorů je vyžadováno oprávnění Bluetooth.';

  @override
  String get sensorsUnknownDevice => 'Neznámý senzor';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Výkon';

  @override
  String get sensorsPowerHelp =>
      'Spárujte měřič výkonu Bluetooth, abyste viděli svůj výkon živě.';

  @override
  String get sensorsNoPowerDevices =>
      'Zatím nebyly nalezeny žádné měřiče výkonu.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadence';

  @override
  String get sensorsCadenceHelp =>
      'Spárujte snímač kadence Bluetooth, abyste viděli svou kadenci živě.';

  @override
  String get sensorsNoCadenceDevices =>
      'Zatím nebyly nalezeny žádné snímače kadence.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Vzdálené hlášení pádů';

  @override
  String get diagnosticsRemoteEnable => 'Odesílat hlášení o pádech';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Odesílejte hlášení o pádech a chybách na diagnostický server. Je to nezávislé na místní diagnostice; můžete zapnout obojí, jedno, nebo nic.';

  @override
  String get diagnosticsRemoteActive => 'Hlášení o pádech se odesílají';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Vzdálené hlášení pádů není v této verzi dostupné.';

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
      'Jednotky vzdálenosti, rychlosti, převýšení a hmotnosti';

  @override
  String get unitsSystemDefault => 'Podle regionu zařízení';

  @override
  String get unitsMetric => 'Metrické (km, kg)';

  @override
  String get unitsImperial => 'Imperiální (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Server se pokusil přesměrovat na nezabezpečené připojení. Požadavek byl zablokován na ochranu vašich přihlašovacích údajů.';

  @override
  String get errorTooManyRedirects =>
      'Server přesměroval příliš mnohokrát. Zkontrolujte adresu serveru.';

  @override
  String get audioAnnouncementsTitle => 'Hlasová oznámení';

  @override
  String get audioAnnouncementsSubtitle =>
      'Hlasové aktualizace vzdálenosti, času, tempa nebo rychlosti';

  @override
  String get audioAnnouncementsMasterSwitch => 'Oznamovat průběh aktivity';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Během záznamu nahlas oznamuje vzdálenost, čas, tempo nebo rychlost';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Ztlumit ostatní zvuk během mluvení';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Dočasně sníží hlasitost ostatního zvuku během každého oznámení';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Oznamovat při těchto aktivitách';

  @override
  String get audioAnnouncementsByDistance => 'Vzdálenost';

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
  String get audioAnnouncementsDecreaseInterval => 'Zmenšit interval';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Zvětšit interval';

  @override
  String get audioAnnouncementsPreview => 'Přehrát ukázku';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Ukázka hlášení není na tomto zařízení dostupná';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Změny se projeví při příštím záznamu.';

  @override
  String get recordingViewStats => 'Statistiky';

  @override
  String get activitySplitCurrent => 'Aktuální úsek';

  @override
  String get activitySplitLast => 'Poslední úsek';

  @override
  String get activityLap => 'Okruh';

  @override
  String activityLapNumber(int number) {
    return 'Okruh $number';
  }

  @override
  String get activityLapLast => 'Poslední okruh';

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
  String get recordingScreenSettingsSubtitle => 'Co záznam zobrazí po spuštění';

  @override
  String get recordingScreenSettingsDescription =>
      'Vyberte pohled, ve kterém začíná nový záznam. Mezi statistikami a mapou můžete kdykoli přepínat; přepnutí toto nastavení nemění.';

  @override
  String get splitSettingsTitle => 'Úseky';

  @override
  String get splitSettingsSubtitle => 'Délka úseku pro každou aktivitu';

  @override
  String get splitSettingsDescription =>
      'Úseky se zobrazují během záznamu a hlasová oznámení zazní na konci každého úseku.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Oblíbené aktivity';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Aktivity zobrazené jako první';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Tyto čtyři aktivity se zobrazují jako první, když vybíráte aktivitu, v aplikaci i na hodinkách. Ostatní najdete v části Další aktivity.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Oblíbená $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Oznámení zazní na konci každého úseku. Délku úseku nastavíte v části Úseky.';

  @override
  String get recordingViewMap => 'Mapa';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Vzdálenost $distance. Čas $duration. Okruh: $lapMetric. Celkem: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Bez tempa';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value na kilometr';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value na míli';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Okruh $lap. Čas $duration. Vzdálenost $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Chcete-li importovat svá zdravotní data, přihlaste se znovu.';

  @override
  String get errorHealthDataImportFailed =>
      'Vaše zdravotní data se nepodařilo importovat. Zkuste to znovu.';

  @override
  String get errorHealthDataRefused => 'Server tuto hodnotu nepřijal.';

  @override
  String get errorHealthDataSourceLimit =>
      'Váš účet už má zdravotní data z tolika aplikací, kolik server nanejvýš přijímá. Data z nové aplikace nelze importovat.';

  @override
  String get healthDataTitle => 'Denní zdravotní data';

  @override
  String get healthDataSettingsSubtitle =>
      'Import kroků, spánku, hmotnosti a vody';

  @override
  String healthDataSetupIntro(String store) {
    return 'Vyberte, co smí Endurain číst z $store a odesílat na váš server. Nic se neodešle, dokud nespustíte import nebo nezapnete automatický import.';
  }

  @override
  String get healthDataTotalPerDay => 'Celkem za den';

  @override
  String get healthDataSleepAndRecovery => 'Spánek a regenerace';

  @override
  String get healthDataSleepDescription =>
      'Fáze, tepová frekvence, klidová tepová frekvence, HRV, okysličení krve, dýchání a teplota kůže během noci';

  @override
  String get healthDataWeightDescription =>
      'Včetně tělesného tuku, pokud byl změřen';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Včetně tělesného tuku a tělesné vody, pokud byly změřeny';

  @override
  String get healthDataHowFarBack => 'Jak daleko zpět';

  @override
  String get healthDataRange90Days => 'Posledních 90 dní';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Odesílá se na $server. Endurain tady vaše data v $store nikdy nemění.';
  }

  @override
  String get healthDataContinue => 'Pokračovat';

  @override
  String get healthDataAutoSubtitle =>
      'Při otevření aplikace a, pokud je to povoleno, na pozadí';

  @override
  String get healthDataWhatToImport => 'Co importovat';

  @override
  String get healthDataNothingSelected => 'Nic není vybráno';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dní s kroky',
      many: 'Dne s kroky',
      few: 'Dny s kroky',
      one: 'Den s kroky',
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
      other: 'Záznamů hmotnosti',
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
      many: 'Dne s vodou',
      few: 'Dny s vodou',
      one: 'Den s vodou',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Zatím neimportováno';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted kroků',
      many: '$formatted kroku',
      few: '$formatted kroky',
      one: '$formatted krok',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration spánku';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume vody';
  }

  @override
  String get healthDataImport => 'Importovat';

  @override
  String healthDataImportFrom(String store) {
    return 'Importovat z $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importovat $count dní',
      many: 'Importovat $count dne',
      few: 'Importovat $count dny',
      one: 'Importovat $count den',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importované dny: $done z $total';
  }

  @override
  String get healthDataStop => 'Zastavit';

  @override
  String get healthDataStopping => 'Zastavování…';

  @override
  String get healthDataUpToDate => 'Aktuální';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Poslední import: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Poslední import se nedokončil';

  @override
  String get healthDataNoneFound =>
      'Pro tyto dny nebyla nalezena žádná zdravotní data.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Přístup aplikace Endurain může být vypnutý. iOS to aplikacím nesděluje.';

  @override
  String get healthDataHowToChangeIos =>
      'Otevřete aplikaci Zdraví, klepněte na svůj profilový obrázek, poté na Aplikace a služby a vyberte Endurain. Zapněte data, která chcete importovat.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Nepovoleno v Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect sdílí starší dny, jen pokud povolíte „Přístup k minulým datům“.';

  @override
  String get healthDataHistoryLimitIos =>
      'Starší dny se nezobrazují, protože Endurain smí číst jen vaši nedávnou historii ve Zdraví. Chcete-li je importovat, otevřete aplikaci Zdraví, klepněte na svůj profilový obrázek, poté na Aplikace a služby, vyberte Endurain a povolte mu číst celou historii.';

  @override
  String healthDataServerLimit(String date) {
    return 'Váš server přijímá zdravotní data od $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dny od $date. Import zahrne celé období.';
  }

  @override
  String get healthDataImportedEmpty => 'Zatím nebylo nic importováno.';

  @override
  String get healthDataInstallDescription =>
      'K importu zdravotních dat je potřeba Health Connect. Chcete-li pokračovat, nainstalujte jej nebo aktualizujte.';

  @override
  String get healthDataSignInTitle => 'Pro import se přihlaste znovu';

  @override
  String get healthDataSignInMessage =>
      'Váš server potřebuje vědět, která aplikace tato data posílá. Přihlásili jste se dříve, než mu to Endurain začal sdělovat.';

  @override
  String get healthDataSignInKeepsData =>
      'Vaše záznamy a nastavení zůstanou v tomto telefonu.';

  @override
  String get healthDataSignInButton => 'Přihlásit se znovu';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from až $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Změna teploty kůže';
}
