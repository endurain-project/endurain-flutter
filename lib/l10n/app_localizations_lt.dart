// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Lithuanian (`lt`).
class AppLocalizationsLt extends AppLocalizations {
  AppLocalizationsLt([String locale = 'lt']) : super(locale);

  @override
  String get error => 'Klaida';

  @override
  String get ok => 'Gerai';

  @override
  String get cancel => 'Atšaukti';

  @override
  String get save => 'Įrašyti';

  @override
  String get back => 'Atgal';

  @override
  String get requiredField => 'Šis laukas privalomas';

  @override
  String get invalidUrl => 'Įveskite galiojantį URL';

  @override
  String get errorActivityUploadFailed => 'Nepavyko įkelti veiklos';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Nepavyko įkelti veiklos: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Failo formatas nepalaikomas';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Failas sugadintas arba jo nepavyko perskaityti';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Faile nerasta jokių veiklų';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Importuojant veiklą įvyko klaida. Bandykite dar kartą.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Veiklų teikėjas šiuo metu nepasiekiamas. Bandykite vėliau.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Veiklų įkėlimas dar nesukonfigūruotas';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Nepavyko ištrinti laikinojo veiklos failo';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Nepavyko paruošti veiklos įkėlimo failo';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Nepavyko rasti šios vietinės veiklos';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Nepavyko ištrinti vietinės veiklos';

  @override
  String get errorLocalDataDeleteFailed =>
      'Atsijungta, bet kai kurių vietinių duomenų nepavyko ištrinti';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Prieš ištrindami vietinius duomenis užbaikite arba atmeskite dabartinį įrašą';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Šiuos duomenis išsaugojo naujesnė Endurain versija. Atnaujinkite programą, kad juos atidarytumėte.';

  @override
  String get errorAccountDeletionAlreadyPending => 'Ši paskyra jau trinama';

  @override
  String get errorAccountDeletionFailed =>
      'Paskyros ištrinti nepavyko. Bandykite dar kartą';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Esate vienintelis šio serverio administratorius. Prieš ištrindami paskyrą paskirkite administratoriumi kitą naudotoją';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Paskyros informacijos įkelti nepavyko. Bandykite dar kartą';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Slaptažodis arba kodas neteisingas';

  @override
  String get errorActivityLocalGpxMissing =>
      'Vietinis veiklos failas nepasiekiamas';

  @override
  String get errorActivityLocalLoadFailed => 'Nepavyko įkelti vietinių veiklų';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Nepavyko išsaugoti šios veiklos';

  @override
  String get errorActivityLocalSaveFailed =>
      'Nepavyko išsaugoti veiklos vietoje';

  @override
  String get errorFetchProvidersFailed =>
      'Nepavyko įkelti prisijungimo tiekėjų';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Nepavyko įkelti prisijungimo tiekėjų: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Nepavyko įkelti serverio nustatymų';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Nepavyko įkelti serverio nustatymų: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Nepavyko konvertuoti treniruotės į veiklos failą';

  @override
  String get errorHealthImportFailed => 'Nepavyko importuoti treniruotės';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Nepavyko importuoti treniruotės: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Prieiga prie sveikatos duomenų buvo uždrausta';

  @override
  String get errorHealthUnavailable =>
      'Sveikatos duomenys šiame įrenginyje nepasiekiami';

  @override
  String get errorHealthReadFailed => 'Nepavyko perskaityti sveikatos duomenų';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Nepavyko įkelti jūsų sveikatos duomenų. Bandykite dar kartą.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Nepavyko išsaugoti pakeitimo. Bandykite dar kartą.';

  @override
  String get errorHealthEntryChanged =>
      'Per tą laiką tai buvo pakeista kitur. Patikrinkite ir įrašykite dar kartą.';

  @override
  String get errorHealthEntryExists =>
      'Šiai dienai jau turite savo įrašą. Įrašykite dar kartą, kad jį pakeistumėte.';

  @override
  String get errorHealthEntryInvalid =>
      'Serveris nepriėmė šių reikšmių. Patikrinkite jas ir bandykite dar kartą.';

  @override
  String get errorHealthFastOverlaps =>
      'Šis badavimas persidengia su kitu arba dar vyksta kitas badavimas.';

  @override
  String get errorHealthSaveFailed =>
      'Nepavyko išsaugoti treniruotės sveikatos duomenyse';

  @override
  String get errorLoginError => 'Nepavyko prisijungti';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Nepavyko prisijungti: $details';
  }

  @override
  String get errorLoginFailed => 'Prisijungti nepavyko';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Prisijungti nepavyko: $details';
  }

  @override
  String get errorMfaVerificationError => 'Nepavyko patvirtinti MFA kodo';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Nepavyko patvirtinti MFA kodo: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA patvirtinimas nepavyko';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA patvirtinimas nepavyko: $details';
  }

  @override
  String get errorNoSessionIdReceived => 'Iš serverio negautas seanso ID';

  @override
  String get errorMfaSessionMissing =>
      'Jūsų prisijungimo sesija prarasta. Prisijunkite iš naujo.';

  @override
  String get errorSsoCallbackFailed =>
      'Nepavyko užbaigti vieningo prisijungimo (SSO). Bandykite dar kartą.';

  @override
  String get errorNotAuthenticated => 'Nesate prisijungę';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Prisijungimo tikrintuvas nerastas. Pradėkite prisijungimą iš naujo.';

  @override
  String get errorServerUrlNotConfigured => 'Serverio URL nesukonfigūruotas';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Šis serveris reikalauja saugaus (HTTPS) ryšio';

  @override
  String get errorSessionExpired =>
      'Jūsų seansas baigėsi. Prisijunkite iš naujo.';

  @override
  String get errorSsoTokenExchangeError => 'Nepavyko užbaigti SSO prisijungimo';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Nepavyko užbaigti SSO prisijungimo: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Prieigos raktų mainai nepavyko';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Prieigos raktų mainai nepavyko: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Baigėsi užklausos laikas. Patikrinkite ryšį ir bandykite dar kartą.';

  @override
  String get errorNetworkUnavailable =>
      'Nepavyko pasiekti serverio. Patikrinkite ryšį ir serverio adresą';

  @override
  String get errorSecureConnectionFailed =>
      'Nepavyko užmegzti saugaus ryšio su serveriu. Patikrinkite, ar jo sertifikatas galioja ir yra patikimas šiame įrenginyje, ir ar įrenginio data bei laikas teisingi.';

  @override
  String get errorServerUpgradeInProgress =>
      'Serveris naujinamas. Bandykite dar kartą vėliau.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Šiame serveryje veikia senesnė Endurain versija. Programėlei reikia Endurain $minimumVersion arba naujesnės versijos.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Nepavyksta ištrinti iš saugios saugyklos. Įrenginio saugykla gali būti nepasiekiama.';

  @override
  String get errorSecureStorageReadFailed =>
      'Nepavyksta nuskaityti iš saugios saugyklos. Įrenginio saugykla gali būti nepasiekiama.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Nepavyksta įrašyti į saugią saugyklą. Įrenginio saugykla gali būti nepasiekiama.';

  @override
  String get errorSettingSaveFailed => 'Nepavyko įrašyti šio nustatymo';

  @override
  String get errorUnexpectedResponseFormat =>
      'Serveris grąžino netikėtą atsakymą';

  @override
  String get errorUnsupportedHttpMethod => 'Nepalaikomas HTTP metodas';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Nepalaikomas HTTP metodas: $details';
  }

  @override
  String get errorSignUpFailed => 'Nepavyko sukurti paskyros';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Nepavyko sukurti paskyros: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Nepavyko iš naujo išsiųsti patvirtinimo laiško. Bandykite vėliau.';

  @override
  String get errorSignUpUsernameTaken => 'Šis naudotojo vardas jau užimtas';

  @override
  String get errorSignUpDisabled => 'Šis serveris nepriima naujų paskyrų';

  @override
  String get errorSignUpStepUnsupported =>
      'Serveris į registraciją atsakė žingsniu, kurio ši programėlės versija nepalaiko. Atnaujinkite programėlę ir bandykite dar kartą.';

  @override
  String get errorLoginInvalidCredentials =>
      'Neteisingas naudotojo vardas arba slaptažodis. Jei neseniai užsiregistravote, jūsų paskyra gali vis dar laukti el. pašto patvirtinimo arba administratoriaus pritarimo.';

  @override
  String get loginTitle => 'Prisijungimas';

  @override
  String get login => 'Prisijungti';

  @override
  String get logout => 'Atsijungti';

  @override
  String get logoutConfirmTitle => 'Atsijungti';

  @override
  String get logoutConfirmMessage => 'Ar tikrai norite atsijungti?';

  @override
  String get legacyDataTitle =>
      'Veiklos iš laikotarpio prieš serverio atnaujinimą';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Šiame įrenginyje yra veiklų, išsaugotų šio serverio paskyrai prieš jį atnaujinant. Ar jos jūsų, $username? Jei taip, dar laukiančios bus įkeltos į jūsų paskyrą.';
  }

  @override
  String get legacyDataMessage =>
      'Šiame įrenginyje yra veiklų, išsaugotų šio serverio paskyrai prieš jį atnaujinant. Ar jos priklauso paskyrai, prie kurios ką tik prisijungėte? Jei taip, dar laukiančios bus įkeltos į ją.';

  @override
  String get legacyDataConfirm => 'Jos mano';

  @override
  String get legacyDataDecline => 'Ne mano';

  @override
  String get errorActivityUploadLimit =>
      'Serveryje vykdoma per daug jūsų įkėlimų. Programa bandys dar kartą vėliau.';

  @override
  String get errorPasswordChangeFailed => 'Nepavyko pakeisti slaptažodžio';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Nepavyko pakeisti slaptažodžio: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Serveris paprašė prisijungimo žingsnio, kurio ši programos versija nepalaiko. Atnaujinkite programą ir bandykite dar kartą.';

  @override
  String get errorSsoEmailMissing =>
      'Jūsų tapatybės teikėjas nepateikė el. pašto adreso, kurio reikia paskyrai sukurti.';

  @override
  String get errorSsoEmailUnverified =>
      'Jūsų tapatybės teikėjas nepatvirtino jūsų el. pašto adreso. Patvirtinkite jį ten ir bandykite dar kartą.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Šį prisijungimą atitinkančios paskyros nėra, o šis serveris paskyrų automatiškai nekuria. Kreipkitės į administratorių.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Šį el. pašto adresą jau naudoja paskyra, bet šis teikėjas negali prie jos prisijungti. Prisijunkite kitu būdu arba kreipkitės į administratorių.';

  @override
  String get errorSsoApprovalPending =>
      'Jūsų paskyra laukia administratoriaus patvirtinimo.';

  @override
  String get errorSsoAccountDisabled =>
      'Ši paskyra išjungta. Kreipkitės į administratorių.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Šis serveris neleidžia vieningo prisijungimo iš šios programos. Paprašykite administratoriaus įtraukti com.endurain.endurain:/auth/sso/callback į ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Jūsų administratorius reikalauja dviejų žingsnių patvirtinimo. Nustatykite jį „Endurain“ žiniatinklio programoje ir bandykite dar kartą.';

  @override
  String get errorActivityFileTooLarge =>
      'Veiklos failas per didelis šiam serveriui';

  @override
  String get errorActivityUnsupportedFileType =>
      'Šis serveris nepriima tokio tipo veiklos failo';

  @override
  String get errorTooManyRequests =>
      'Per daug bandymų. Šiek tiek palaukite ir bandykite dar kartą.';

  @override
  String get passwordChangeTitle => 'Pasirinkite naują slaptažodį';

  @override
  String get passwordChangeMessage =>
      'Administratorius nustatė jūsų slaptažodį. Norėdami baigti prisijungimą, pasirinkite naują.';

  @override
  String get newPassword => 'Naujas slaptažodis';

  @override
  String get confirmNewPassword => 'Patvirtinkite naują slaptažodį';

  @override
  String get passwordsDoNotMatch => 'Slaptažodžiai nesutampa';

  @override
  String get changePassword => 'Keisti slaptažodį';

  @override
  String get logoutServerFailedWarning =>
      'Nepavyko atsijungti nuo serverio, bet atsijungta vietoje';

  @override
  String get logoutAndDeleteLocalData =>
      'Atsijungti ir ištrinti vietinius duomenis';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Šiame įrenginyje saugomos veiklos, maršrutai, sveikatos duomenų importai ir laikrodžio sesijos bus ištrinti, įskaitant dar neįkeltas veiklas. Šio veiksmo atšaukti negalima.';

  @override
  String get deleteAccount => 'Ištrinti paskyrą';

  @override
  String get deleteAccountWarning =>
      'Tai visam laikui ištrina jūsų Endurain paskyrą ir viską, ką serveris apie ją saugo: veiklas, sveikatos duomenis, įrangą ir nustatymus. Taip pat ištrinamos šiame įrenginyje saugomos veiklos ir sveikatos importai.';

  @override
  String get deleteAccountInWebApp =>
      'Jūsų paskyra prisijungia per tapatybės teikėją, todėl ištrynimas patvirtinamas naujai prisijungus Endurain žiniatinklio programoje. Atidarykite žiniatinklio programą ir ištrinkite paskyrą jos saugos nustatymuose. Tada čia naudokite „Atsijungti ir ištrinti vietinius duomenis“, kad pašalintumėte tai, ką saugo šis įrenginys.';

  @override
  String get deleteAccountOpenWebApp => 'Atidaryti žiniatinklio programą';

  @override
  String get deleteAccountConfirmTitle => 'Ištrinti paskyrą?';

  @override
  String get deleteAccountConfirmMessage =>
      'Jūsų paskyra ir visi jos duomenys bus ištrinti visam laikui. Šio veiksmo atšaukti negalima.';

  @override
  String get deleteAccountDone => 'Jūsų paskyra ištrinta.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Nepavyko atidaryti SSO prisijungimo sistemos naršyklėje';

  @override
  String ssoSignInWith(String provider) {
    return 'Prisijungti naudojant $provider';
  }

  @override
  String get ssoOrDivider => 'ARBA';

  @override
  String get next => 'Toliau';

  @override
  String get username => 'Naudotojo vardas';

  @override
  String get usernameHint => 'Įveskite naudotojo vardą';

  @override
  String get password => 'Slaptažodis';

  @override
  String get passwordHint => 'Įveskite slaptažodį';

  @override
  String get showPassword => 'Rodyti slaptažodį';

  @override
  String get mfaTitle => 'Dviejų veiksnių autentifikavimas';

  @override
  String get mfaCode => 'MFA kodas';

  @override
  String get mfaCodeHint => 'Įveskite 6 skaitmenų kodą';

  @override
  String get mfaCodeRequired => 'Įveskite MFA kodą';

  @override
  String get mfaBackupCode => 'Atsarginis kodas';

  @override
  String get mfaBackupCodeHint =>
      'Įveskite vieną iš savo 8 simbolių atsarginių kodų';

  @override
  String get mfaUseBackupCode => 'Naudoti atsarginį kodą';

  @override
  String get mfaUseAuthenticatorCode =>
      'Naudoti autentifikavimo programėlės kodą';

  @override
  String get verify => 'Patvirtinti';

  @override
  String get signUpLink => 'Neturite paskyros? Užsiregistruokite';

  @override
  String get signUpCreateAccount => 'Sukurti paskyrą';

  @override
  String get signUpName => 'Vardas';

  @override
  String get signUpEmail => 'El. paštas';

  @override
  String get signUpConfirmPassword => 'Patvirtinkite slaptažodį';

  @override
  String get signUpPasswordFromEmail =>
      'Slaptažodį pasirinksite per nuorodą, kurią atsiųsime el. paštu.';

  @override
  String get signUpInvalidUsername =>
      'Naudokite tik raides a–z be diakritinių ženklų, skaitmenis, taškus, brūkšnelius ir pabraukimus';

  @override
  String get signUpInvalidEmail => 'Įveskite galiojantį el. pašto adresą';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Naudokite bent $min simbolius';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Patikrinkite el. paštą. Atidarykite nuorodą, kurią išsiuntėme adresu $email, kad patvirtintumėte adresą ir pasirinktumėte slaptažodį.';
  }

  @override
  String get signUpAwaitApproval =>
      'Paskyra sukurta. Administratorius turi ją patvirtinti, kad galėtumėte prisijungti.';

  @override
  String get signUpReady => 'Paskyra sukurta. Dabar galite prisijungti.';

  @override
  String get signUpBackToLogin => 'Grįžti į prisijungimą';

  @override
  String get signUpResendVerification => 'Iš naujo siųsti patvirtinimo laišką';

  @override
  String get signUpResendSent =>
      'Jei šis adresas laukia patvirtinimo, naujas laiškas jau keliauja.';

  @override
  String get activityDiscard => 'Atmesti';

  @override
  String get activityDiscardConfirmMessage =>
      'Bus ištrinti šios veiklos įrašyti taškai.';

  @override
  String get activityDiscardConfirmTitle => 'Atmesti veiklą?';

  @override
  String get activityLocationPermissionDenied =>
      'Norint įrašyti veiklą, reikia vietos nustatymo leidimo.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Vietos nustatymo leidimas užblokuotas. Atidarykite nustatymus, kad leistumėte prieigą prie vietos.';

  @override
  String get activityLocationPrecisionRequired =>
      'Įrašymui reikia tikslios vietos. Atidarykite nustatymus, kad leistumėte tikslią vietą.';

  @override
  String get activityLocationServiceDisabled =>
      'Vietos nustatymo paslaugos išjungtos.';

  @override
  String get activityLocationStreamFailed =>
      'Vietos naujinimai netikėtai sustojo.';

  @override
  String get activityGpxGenerationFailed =>
      'Nepavyko sukurti veiklos GPX failo.';

  @override
  String get activityLocalSaveFailed =>
      'Nepavyko išsaugoti šios veiklos šiame įrenginyje.';

  @override
  String get activityOpenSettings => 'Atidaryti nustatymus';

  @override
  String get activityPause => 'Pristabdyti';

  @override
  String get activityRecordingEmpty => 'Neįrašyta nė vieno GPS taško.';

  @override
  String get activityRecordingFailed => 'Įrašymas nepavyko.';

  @override
  String get activityResume => 'Tęsti';

  @override
  String get activityRetryUpload => 'Bandyti įkelti dar kartą';

  @override
  String get activityDone => 'Atlikta';

  @override
  String get activityViewHistory => 'Peržiūrėti istoriją';

  @override
  String get activityDeleteLocal => 'Ištrinti vietinę kopiją';

  @override
  String get activityExportFile => 'Bendrinti veiklos failą';

  @override
  String get activityExportFileSubject => 'Endurain veikla';

  @override
  String get activityDeleteLocalConfirmTitle => 'Ištrinti vietinę veiklą?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Iš šio įrenginio bus pašalintas vietinės veiklos įrašas ir veiklos failas.';

  @override
  String get activityStart => 'Pradėti';

  @override
  String get activityTrackingNotificationTitle => 'Įrašoma veikla';

  @override
  String get activityTrackingNotificationText =>
      'Endurain stebi jūsų vietą, kad įrašytų šią veiklą.';

  @override
  String get activityStatDistance => 'Atstumas';

  @override
  String get activityStatDuration => 'Laikas';

  @override
  String get activityStatElapsedTime => 'Praėjęs laikas';

  @override
  String get activityStatSpeed => 'Greitis';

  @override
  String get activityStatPace => 'Tempas';

  @override
  String get activityStatMaxSpeed => 'Didž. greitis';

  @override
  String get activityStatElevationGain => 'Pakilimas';

  @override
  String get activityStatHeartRate => 'Pulsas';

  @override
  String get activityStatAvgHeartRate => 'Vid. pulsas';

  @override
  String get activityStatPower => 'Galia';

  @override
  String get activityStatAvgPower => 'Vid. galia';

  @override
  String get activityStatCadence => 'Kadencija';

  @override
  String get activityStatAvgCadence => 'Vid. kadencija';

  @override
  String get activityStop => 'Sustabdyti';

  @override
  String get activityStopAndSave => 'Sustabdyti ir išsaugoti';

  @override
  String get activityStopConfirmMessage =>
      'Pasirinkite, ar norite išsaugoti šį įrašą, ar jį atmesti.';

  @override
  String get activityStopConfirmTitle => 'Baigti veiklą?';

  @override
  String get activityStopping => 'Stabdoma';

  @override
  String get activityTypeHike => 'Žygis';

  @override
  String get activityTypeLabel => 'Veiklos tipas';

  @override
  String get activityTypeOther => 'Kita';

  @override
  String get activityTypeRide => 'Dviratis';

  @override
  String get activityTypeRun => 'Bėgimas';

  @override
  String get activityTypeWalk => 'Ėjimas';

  @override
  String get activityTypeTrailRun => 'Bėgimas takais';

  @override
  String get activityTypeTrackRun => 'Bėgimas stadione';

  @override
  String get activityTypeGravelRide => 'Gravel dviratis';

  @override
  String get activityTypeMtbRide => 'Kalnų dviratis';

  @override
  String get activityTypeCommutingRide => 'Važiavimas į darbą dviračiu';

  @override
  String get activityTypeEbikeRide => 'Elektrinis dviratis';

  @override
  String get activityTypeEbikeMountainRide => 'Elektrinis kalnų dviratis';

  @override
  String get activityTypeSnowShoeing => 'Žygis sniegbačiais';

  @override
  String get activityTypeSailing => 'Buriavimas';

  @override
  String get activityTypeRowing => 'Irklavimas';

  @override
  String get activityTypeKayaking => 'Baidarių plaukimas';

  @override
  String get activityTypeStandUpPaddling => 'Irklavimas stovint (SUP)';

  @override
  String get activityTypeSurf => 'Banglenčių sportas';

  @override
  String get activityTypeWindsurf => 'Burlenčių sportas';

  @override
  String get activityTypeOpenWaterSwimming => 'Plaukimas atvirame vandenyje';

  @override
  String get activityTypeAlpineSki => 'Kalnų slidinėjimas';

  @override
  String get activityTypeNordicSki => 'Distancinis slidinėjimas';

  @override
  String get activityTypeSnowboard => 'Snieglenčių sportas';

  @override
  String get activityTypeIceSkate => 'Čiuožimas ledu';

  @override
  String get activityTypeInlineSkating => 'Riedučių čiuožimas';

  @override
  String get activityTypeGroupRunning => 'Bėgimas';

  @override
  String get activityTypeGroupCycling => 'Dviračių sportas';

  @override
  String get activityTypeGroupWalking => 'Ėjimas ir žygiai';

  @override
  String get activityTypeGroupWater => 'Vandens sportas';

  @override
  String get activityTypeGroupWinter => 'Žiemos sportas';

  @override
  String get activityTypeMore => 'Daugiau veiklų';

  @override
  String get activityUploadFailed => 'Įkelti nepavyko';

  @override
  String get activityUploadCleanupFailed => 'Įkelta, bet valymas nepavyko';

  @override
  String get activityUploadReady => 'Paruošta įkelti';

  @override
  String get activityUploadAwaitingSignIn =>
      'Išsaugota šiame įrenginyje. Bus įkelta, kai prisijungsite.';

  @override
  String get activityUploaded => 'Įkelta';

  @override
  String get activityUploading => 'Įkeliama';

  @override
  String get activityUploadStatusPending => 'Laukiama';

  @override
  String get activityUploadStatusUploaded => 'Įkelta';

  @override
  String get activityUploadStatusFailed => 'Nepavyko';

  @override
  String get activityHistoryTitle => 'Veiklos istorija';

  @override
  String get activityHistorySettingsSubtitle =>
      'Užbaigtos veiklos, įrašytos šiame įrenginyje';

  @override
  String get activityRetainUploadedFiles => 'Išsaugoti įkeltus veiklos failus';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Po įkėlimo užbaigtus veiklos failus saugo privačioje programos saugykloje.';

  @override
  String get activityAutoPauseTitle => 'Automatinė pauzė';

  @override
  String get activityAutoPauseSubtitle =>
      'Automatiškai pristabdo, kai nustojate judėti';

  @override
  String get activityAutoPauseToggleLabel => 'Automatiškai pristabdyti';

  @override
  String get activityAutoPauseToggleDescription =>
      'Įrašymas automatiškai pristabdomas, kai nustojate judėti, ir tęsiamas, kai vėl pradedate judėti.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Pasirinkite, kiek laiko be judėjimo laukti prieš pristabdant.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Wear OS programa taip pat naudoja šį nustatymą. Ji pristabdo vos sustojus, be delsos. Automatinė pauzė veikia tik su veiklomis, kurias palaiko laikrodis. Laikrodyje jau vykstanti treniruotė išlaiko nustatymą, su kuriuo prasidėjo.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Apple Watch programa taip pat naudoja šiuos nustatymus. Laikrodyje jau vykstanti treniruotė išlaiko nustatymą, su kuriuo prasidėjo.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds sek.';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Pulsas iš Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Įrašo pulsą iš tokių įrenginių kaip AirPods Pro 3. Pradėjus įrašymą, užbaigiama kitoje programoje vykstanti treniruotė. Nenaudojama, kol prijungtas Bluetooth pulso jutiklis.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Naudoti pulsą iš Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Taip įrašomas pulsas iš tokių įrenginių kaip AirPods Pro 3. iOS tai leidžia tik tada, kai Endurain vyksta treniruotė, o tai užbaigia kitoje programoje vykstančią treniruotę. Vėliau tai galite pakeisti: Nustatymai > Jutikliai.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Naudoti pulsą';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Nenaudoti';

  @override
  String get activityAutoPausedIndicator => 'Automatiškai pristabdyta';

  @override
  String get activityPausedIndicator => 'Pristabdyta';

  @override
  String get activityLiveActivityStale =>
      'Atidarykite Endurain, kad tęstumėte įrašymą';

  @override
  String get startCountdownSettingsTitle => 'Pradžios atgalinis skaičiavimas';

  @override
  String get startCountdownSettingsSubtitle =>
      'Atgalinis skaičiavimas prieš pradedant įrašymą';

  @override
  String get startCountdownToggleLabel => 'Skaičiuoti atgal prieš pradedant';

  @override
  String get startCountdownToggleDescription =>
      'Suteikia laiko pasidėti telefoną prieš prasidedant įrašymui.';

  @override
  String get startCountdownDurationHelperText =>
      'Pasirinkite, kiek truks atgalinis skaičiavimas.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds sek.';
  }

  @override
  String get startCountdownVoiceLabel => 'Garsiai skaičiuoti atgal';

  @override
  String get startCountdownVoiceDescription =>
      'Garsiai perskaito paskutines sekundes ir praneša, kai įrašymas prasidėjo.';

  @override
  String get activityStartCountdownTitle => 'Iki įrašymo pradžios';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Liko sekundžių: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Pradėti dabar';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Įrašymas pradėtas';

  @override
  String get audioAnnouncementsAutoPaused => 'Įrašymas pristabdytas';

  @override
  String get audioAnnouncementsAutoResumed => 'Įrašymas atnaujintas';

  @override
  String get activityHistoryEmpty =>
      'Šiame įrenginyje nėra įrašytų užbaigtų veiklų.';

  @override
  String get activityHistoryLoadFailed => 'Nepavyko įkelti vietinių veiklų.';

  @override
  String get activityHistoryRefresh => 'Atnaujinti';

  @override
  String get activityHistoryLocalActivities => 'Vietinės veiklos';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Trukmė: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Atstumas: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Įkėlimas: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Įkelti daugiau';

  @override
  String get activityHistoryDetailsTitle => 'Veiklos informacija';

  @override
  String get activityHistoryDetailsMissing =>
      'Ši vietinė veikla nebepasiekiama.';

  @override
  String get activityHistorySummary => 'Santrauka';

  @override
  String get activityHistoryActions => 'Veiksmai';

  @override
  String get activityHistoryType => 'Tipas';

  @override
  String get activityHistoryStartedAt => 'Pradėta';

  @override
  String get activityHistoryEndedAt => 'Baigta';

  @override
  String get activityHistoryDurationLabel => 'Trukmė';

  @override
  String get activityHistoryDistanceLabel => 'Atstumas';

  @override
  String get activityHistoryAverageSpeed => 'Vidutinis greitis';

  @override
  String get activityHistoryPointCount => 'GPS taškai';

  @override
  String get activityHistoryUploadStatusLabel => 'Įkėlimas';

  @override
  String get activityHistoryFileStatus => 'Veiklos failas';

  @override
  String get activityRouteMapSemanticsLabel => 'Veiklos maršruto žemėlapis';

  @override
  String get activityHistoryFileAvailable => 'Įrašyta šiame įrenginyje';

  @override
  String get activityHistoryFileMissing => 'Nepasiekiama šiame įrenginyje';

  @override
  String get recordTab => 'Įrašyti';

  @override
  String get myLocation => 'Mano vieta';

  @override
  String get mapSemanticsLabel => 'Jūsų vietos ir įrašyto maršruto žemėlapis';

  @override
  String get settingsTab => 'Nustatymai';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® yra registruotasis João Vitória Silva prekių ženklas.';

  @override
  String get settingsScreen => 'Nustatymai';

  @override
  String get settingsSectionAccount => 'Paskyra';

  @override
  String get settingsSectionGeneral => 'Bendrieji';

  @override
  String get settingsSectionRecording => 'Įrašymas';

  @override
  String get settingsSectionDevices => 'Įrenginiai ir integracijos';

  @override
  String get settingsSectionData => 'Duomenys';

  @override
  String get settingsSectionPrivacySupport => 'Privatumas ir pagalba';

  @override
  String get deviceAccessTitle => 'Prieiga prie įrenginio';

  @override
  String get deviceAccessSubtitle =>
      'Tvarkykite prieigą prie vietos ir sveikatos duomenų';

  @override
  String get deviceAccessLocationSection => 'Vieta';

  @override
  String get deviceAccessHealthSection => 'Sveikatos duomenys';

  @override
  String get deviceAccessLocationTitle => 'Prieiga prie vietos';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Prieiga prie Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Leidžiama';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth išjungtas';

  @override
  String get deviceAccessBluetoothBlocked => 'Užblokuota sistemos nustatymuose';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Neleidžiama';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Šiame įrenginyje nepasiekiama';

  @override
  String get deviceAccessChecking => 'Tikrinama prieiga…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Vietos nustatymo paslaugos išjungtos';

  @override
  String get deviceAccessLocationAlways => 'Leidžiama visada';

  @override
  String get deviceAccessLocationWhileUsing => 'Leidžiama naudojant programą';

  @override
  String get deviceAccessLocationApproximate =>
      'Leidžiama, tik apytikslė vieta';

  @override
  String get deviceAccessLocationBlocked => 'Užblokuota sistemos nustatymuose';

  @override
  String get deviceAccessLocationNotAllowed => 'Neleidžiama';

  @override
  String get deviceAccessHealthUnavailable => 'Šiame įrenginyje nepasiekiama';

  @override
  String get deviceAccessHealthRequired => 'Reikalinga „Health Connect“';

  @override
  String get deviceAccessHealthSetUp =>
      'Prieiga prie sveikatos duomenų nustatyta';

  @override
  String get deviceAccessHealthNeedsAttention => 'Prieigai reikia dėmesio';

  @override
  String get deviceAccessHealthNotAllowed => 'Neleidžiama';

  @override
  String get language => 'Kalba';

  @override
  String get languageSystemDefault => 'Sistemos numatytoji';

  @override
  String get serverSettings => 'Serveris';

  @override
  String get signInConnectServer => 'Prisijungti';

  @override
  String get signInConnectServerSubtitle =>
      'Įrašykite neprisijungę dabar ir sinchronizuokite veiklas vėliau';

  @override
  String get serverSettingsTitle => 'Serverio nustatymai';

  @override
  String connectedToServer(String server) {
    return 'Prisijungta prie $server';
  }

  @override
  String get loggedIn => 'Prisijungta';

  @override
  String get serverNotSecure => 'Nesaugu (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Jūsų Endurain serverį reikia atnaujinti į $minimumVersion arba naujesnę versiją. Iki tol veiklos lieka šiame telefone ir bus įkeltos po atnaujinimo.';
  }

  @override
  String get serverSignInHintBanner =>
      'Veiklos išsaugomos šiame telefone. Prisijunkite prie savo Endurain serverio, kad jas įkeltumėte.';

  @override
  String get serverSignInHintDismiss => 'Slėpti';

  @override
  String get notConfigured => 'Nesukonfigūruota';

  @override
  String get notLoggedIn => 'Neprisijungta';

  @override
  String get serverUrl => 'Serverio URL';

  @override
  String get serverProtocol => 'Protokolas';

  @override
  String get serverUrlHint => 'pavyzdys.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Jungiamasi prie $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Nesaugus ryšys';

  @override
  String get warnHttpServerUrlMessage =>
      'Šis serverio URL naudoja paprastą HTTP. Jūsų prisijungimo duomenys ir duomenys bus perduodami be šifravimo. Tęskite tik jei suprantate ir sutinkate su rizika.';

  @override
  String get warnHttpServerUrlConfirm => 'Vis tiek tęsti';

  @override
  String get tileServerUrl => 'Žemėlapio išklotinės serverio URL';

  @override
  String get mapTilesSettingsTitle => 'Žemėlapio išklotinės';

  @override
  String get mapTilesSettingsSubtitle =>
      'Išklotinių serveris žemėlapiams piešti';

  @override
  String get mapTilesSettingsNote =>
      'Galioja, kol esate prisijungę prie šio serverio. Prisijungus iš naujo, jis pakeičiamas jūsų serverio išklotinių nustatymu, jei serveris jį turi.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Nepavyko įkelti žemėlapio išklotinių nustatymo.';

  @override
  String get tryAgain => 'Bandyti dar kartą';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle =>
      'Kitas išklotinės serverio prieglobis';

  @override
  String get tileServerHostWarningMessage =>
      'Išklotinės serverio prieglobis skiriasi nuo jūsų Endurain serverio prieglobio. Išklotinės bus įkeltos iš trečiosios šalies serverio. Ar norite tęsti?';

  @override
  String get savedSuccessfully => 'Nustatymai sėkmingai įrašyti';

  @override
  String get diagnostics => 'Diagnostika';

  @override
  String get diagnosticsSubtitle => 'Vietinis strigčių kontekstas';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Privatumo politika';

  @override
  String get privacyPolicySubtitle => 'Kaip Endurain tvarko jūsų duomenis';

  @override
  String get openLinkFailed => 'Nepavyko atidaryti nuorodos';

  @override
  String get diagnosticsTitle => 'Diagnostika';

  @override
  String get diagnosticsCollection => 'Rinkimas';

  @override
  String get diagnosticsEnable => 'Rinkti diagnostiką';

  @override
  String get diagnosticsEnableSubtitle =>
      'Saugoti naujausius programos įvykius ir klaidas šiame įrenginyje';

  @override
  String get diagnosticsDisabled =>
      'Diagnostikos rinkimas išjungtas. Įjunkite jį, kad pradėtumėte fiksuoti programos įvykius ir klaidas šiame įrenginyje.';

  @override
  String get diagnosticsEmpty => 'Diagnostikos duomenų dar neužfiksuota.';

  @override
  String get diagnosticsCopy => 'Kopijuoti';

  @override
  String get diagnosticsCopied => 'Diagnostika nukopijuota';

  @override
  String get diagnosticsClear => 'Išvalyti';

  @override
  String get diagnosticsCleared => 'Diagnostika išvalyta';

  @override
  String get diagnosticsSummary => 'Santrauka';

  @override
  String get diagnosticsLastUpdated => 'Paskutinį kartą atnaujinta';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Įvykiai: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Klaidos: $count';
  }

  @override
  String get diagnosticsEvents => 'Įvykiai';

  @override
  String get diagnosticsNoEvents => 'Įvykių neužfiksuota';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Įvykis: $event';
  }

  @override
  String get diagnosticsErrors => 'Klaidos';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Klaida: $type';
  }

  @override
  String get diagnosticsActions => 'Veiksmai';

  @override
  String get diagnosticsRawReport => 'Neapdorota ataskaita';

  @override
  String get healthSyncSettingsTitle => 'Sveikatos sinchronizavimas';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importuokite treniruotes iš savo sveikatos platformos';

  @override
  String get healthSyncScreenTitle => 'Sveikatos sinchronizavimas';

  @override
  String get healthAccessScreenTitle => 'Prieiga prie sveikatos duomenų';

  @override
  String get healthAccessSettingsSubtitle =>
      'Išsaugoti įrašus ir importuoti treniruotes';

  @override
  String get healthAccessSaveSection => 'Išsaugojimas';

  @override
  String get healthAccessImportSection => 'Importavimas';

  @override
  String get healthAccessImportSignedOut =>
      'Norėdami importuoti treniruotes, prisijunkite prie Endurain serverio.';

  @override
  String get healthAccessReadNoticeIos =>
      '„iOS“ nepraneša programoms, ar jos gali skaityti „Sveikatos“ duomenis. Jei importuojant trūksta treniruočių, patikrinkite Endurain skaitymo prieigą programoje „Sveikata“.';

  @override
  String get healthAccessHowToChange => 'Kaip pakeisti prieigą';

  @override
  String get healthAccessHowToChangeIos =>
      'Atidarykite programą „Sveikata“, bakstelėkite savo profilio nuotrauką, tada „Programos ir paslaugos“ ir pasirinkite Endurain. Įjunkite, ką Endurain gali bendrinti, kad išsaugotų jūsų treniruotes, ir ką gali skaityti, kad importuotų jūsų treniruotes.';

  @override
  String get healthAccessAllow => 'Leisti prieigą';

  @override
  String get healthAccessWorkouts => 'Treniruotės';

  @override
  String get healthAccessWorkoutRoutes => 'Treniruočių maršrutai';

  @override
  String get healthAccessHeartRate => 'Pulsas';

  @override
  String get healthAccessDistance => 'Atstumas';

  @override
  String get healthAccessEnergy => 'Sudeginta energija';

  @override
  String get healthAccessAllowed => 'Leidžiama';

  @override
  String get healthAccessNeedsAttention => 'Reikia dėmesio';

  @override
  String get healthAccessManagedBySystem => 'Tvarkoma sistemos nustatymuose';

  @override
  String get healthAccessBlockedTitle => 'Leiskite prieigą „Health Connect“';

  @override
  String get healthAccessBlockedMessage =>
      '„Health Connect“ nustoja klausti, kai prieiga atmetama du kartus. Atidarykite „Health Connect“ ir leiskite Endurain išsaugoti bei skaityti treniruotes, maršrutus, atstumą ir pulsą.';

  @override
  String get healthAccessOpenHealthConnect => 'Atidaryti „Health Connect“';

  @override
  String get healthSyncAuthorize => 'Pradėti importuoti';

  @override
  String get healthSyncInstallProvider => 'Įdiegti „Health Connect“';

  @override
  String get healthSyncInstallProviderDescription =>
      'Treniruotėms sinchronizuoti reikalinga „Health Connect“. Norėdami tęsti, ją įdiekite.';

  @override
  String get healthSyncUnsupported =>
      'Sveikatos sinchronizavimas šiame įrenginyje nepasiekiamas.';

  @override
  String get healthSyncSelectAll => 'Pasirinkti viską';

  @override
  String get healthSyncClearSelection => 'Išvalyti';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importuoti pasirinktas ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return 'Importuota treniruočių: $count.';
  }

  @override
  String get healthSyncNoRouteLabel => 'Nėra GPS maršruto';

  @override
  String get healthSyncRouteWithheldLabel => 'Reikalinga prieiga prie maršruto';

  @override
  String get healthSyncEmptyState =>
      'Pasirinktu laikotarpiu treniruočių nerasta.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Jei trūksta treniruotės, programoje „Sveikata“ patikrinkite, ar Endurain leidžiama skaityti treniruotes. „iOS“ nepraneša Endurain, kai ši prieiga išjungta.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Kai kurių treniruočių negalima importuoti, kol nesuteikta prieiga prie treniruočių maršrutų. Atidarykite „Health Connect“ → „Leidimai“ ir leiskite Endurain pasiekti treniruočių maršrutus.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Lauke atliktos treniruotės be GPS maršruto įkeliamos be žemėlapio. Jei programa „Sveikata“ rodo kurios nors maršrutą, programoje „Sveikata“ atidarykite savo profilį, tada „Programos ir paslaugos“, pasirinkite Endurain ir įjunkite „Treniruočių maršrutai“.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Kai kurių senesnių treniruočių gali trūkti. Jei neleisite „Prieiga prie ankstesnių duomenų“, „Health Connect“ bendrins tik treniruotes nuo 30 dienų iki tada, kai pirmą kartą suteikėte Endurain prieigą.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Senesnės treniruotės nerodomos, nes Endurain gali skaityti tik naujausią jūsų „Sveikatos“ istoriją. Norėdami jas importuoti, atidarykite programą „Sveikata“, bakstelėkite savo profilio nuotrauką, tada „Programos ir paslaugos“, pasirinkite Endurain ir leiskite jam skaityti visą jūsų istoriją.';

  @override
  String get healthSyncReviewAccess => 'Peržiūrėti prieigą';

  @override
  String get healthSyncAutoSyncTitle => 'Importuoti automatiškai';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Naujas treniruotes atidarius programą ir, jei leidžiama, fone.';

  @override
  String get healthSyncStopImporting => 'Sustabdyti importavimą';

  @override
  String get healthSyncStopImportingTitle =>
      'Sustabdyti treniruočių importavimą?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automatinis importavimas išjungiamas, o šis telefonas pamiršta, kurias treniruotes importavo šiam serveriui. Importuotos veiklos lieka jūsų istorijoje, o Endurain išlaiko prieigą prie sveikatos duomenų.';

  @override
  String get healthSyncBadgeNonImportable => 'Negalima importuoti';

  @override
  String get healthSaveToggleLabel => 'Išsaugoti įrašus';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Kiekviena šiuo iPhone įrašyta treniruotė pridedama į Apple Health su maršrutu, atstumu ir pulsu. Apple Watch savo treniruotes išsaugo pats.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Kiekviena šiuo telefonu ar Wear OS laikrodžiu įrašyta treniruotė pridedama į Health Connect su maršrutu, atstumu ir pulsu.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain neleidžiama išsaugoti treniruočių.';

  @override
  String get healthSyncViewAvailable => 'Galimos';

  @override
  String get healthSyncViewImported => 'Importuotos';

  @override
  String get healthSyncDateRange => 'Treniruočių laikotarpis';

  @override
  String get healthSyncRange30Days => 'Paskutinės 30 dienų';

  @override
  String get healthSyncRange3Months => 'Paskutiniai 3 mėnesiai';

  @override
  String get healthSyncRange6Months => 'Paskutiniai 6 mėnesiai';

  @override
  String get healthSyncRangeYear => 'Paskutiniai metai';

  @override
  String get healthSyncRangeAll => 'Visa istorija';

  @override
  String get healthSyncRangeCustom => 'Pasirinktinis laikotarpis';

  @override
  String get healthSyncImportedEmpty =>
      'Šiam ryšiui nėra importuotų treniruočių.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Importuota: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Atkurti';

  @override
  String get healthTab => 'Sveikata';

  @override
  String get healthGroupRecovery => 'Atsigavimas';

  @override
  String get healthGroupBody => 'Kūnas';

  @override
  String get healthGroupHabits => 'Kasdieniai įpročiai';

  @override
  String get healthMetricSleep => 'Miegas';

  @override
  String get healthMetricRestingHeartRate => 'Ramybės pulsas';

  @override
  String get healthMetricOvernightHrv => 'Nakties HRV';

  @override
  String get healthMetricSkinTemperature => 'Odos temperatūra';

  @override
  String get healthMetricWeight => 'Svoris';

  @override
  String get healthMetricSteps => 'Žingsniai';

  @override
  String get healthMetricWater => 'Vanduo';

  @override
  String get healthMetricFasting => 'Badavimas';

  @override
  String get healthMetricBowelMovements => 'Tuštinimasis';

  @override
  String get healthFromBaseline => 'Nuo įprastos jūsų reikšmės';

  @override
  String get healthNoDataToday => 'Šiandien duomenų nėra';

  @override
  String get healthNoDataYet => 'Duomenų dar nėra';

  @override
  String healthTarget(String value) {
    return 'Tikslas: $value';
  }

  @override
  String get healthNoTarget => 'Tikslo nėra';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent iš $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Šiandien';

  @override
  String get healthYesterday => 'Vakar';

  @override
  String healthCountToday(String count) {
    return 'Šiandien: $count';
  }

  @override
  String get healthLastFast => 'Paskutinis badavimas';

  @override
  String get healthNotFasting => 'Nebadaujama';

  @override
  String get healthRangeWeek => '7 d.';

  @override
  String get healthRangeMonth => '30 d.';

  @override
  String get healthRangeQuarter => '90 d.';

  @override
  String get healthRangeYear => 'Metai';

  @override
  String get healthRangeAll => 'Viskas';

  @override
  String healthAveragePerDay(String period) {
    return 'Dienos vidurkis, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Vidurkis, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Naujausias, $day';
  }

  @override
  String get healthBestDay => 'Geriausia diena';

  @override
  String get healthBestWeek => 'Geriausia savaitė';

  @override
  String get healthBestMonth => 'Geriausias mėnuo';

  @override
  String get healthLongestNight => 'Ilgiausia naktis';

  @override
  String get healthLowest => 'Mažiausia';

  @override
  String get healthHighest => 'Didžiausia';

  @override
  String get healthDaysOnTarget => 'Dienos, kai pasiektas tikslas';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count iš $total';
  }

  @override
  String get healthWeightChange => 'Pokytis';

  @override
  String get healthBodyFat => 'Kūno riebalai';

  @override
  String get healthDays => 'Dienos';

  @override
  String get healthNights => 'Naktys';

  @override
  String get healthEntries => 'Įrašai';

  @override
  String get healthFasts => 'Badavimai';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count papildomų šaltinių',
      many: '$count papildomo šaltinio',
      few: '$count papildomi šaltiniai',
      one: '$count papildomas šaltinis',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Įvesta „Endurain“';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin per $app';
  }

  @override
  String get healthSourceUnnamed => 'Šaltinis be pavadinimo';

  @override
  String get healthWeeklyAverages =>
      'Kiekvienas taškas yra vidutinė savaitės diena.';

  @override
  String get healthMonthlyAverages =>
      'Kiekvienas taškas yra vidutinė mėnesio diena.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jūsų serveris rodo paskutinių $count dienų sveikatos duomenis.',
      many: 'Jūsų serveris rodo paskutinės $count dienos sveikatos duomenis.',
      few: 'Jūsų serveris rodo paskutinių $count dienų sveikatos duomenis.',
      one: 'Jūsų serveris rodo paskutinės $count dienos sveikatos duomenis.',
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
    return '$metric, $period. Vidurkis $average, mažiausia reikšmė $lowest, didžiausia $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, naujausia tendencija';
  }

  @override
  String get healthNoRecords => 'Šiuo laikotarpiu įrašų nėra';

  @override
  String get healthGuestTitle => 'Jūsų sveikatos duomenys vienoje vietoje';

  @override
  String get healthGuestMessage =>
      'Prisijunkite prie „Endurain“ serverio, kad matytumėte savo miegą, svorį, žingsnius ir dar daugiau.';

  @override
  String get healthServerTooOldTitle => 'Atnaujinkite serverį';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Jūsų sveikatos duomenys bus rodomi čia, kai serveris bus atnaujintas. Jame veikia „Endurain“ $version.';
  }

  @override
  String get healthEmptyTitle => 'Sveikatos duomenų dar nėra';

  @override
  String get healthLoadFailedTitle => 'Nepavyko įkelti jūsų sveikatos duomenų';

  @override
  String get healthRefreshFailed =>
      'Nepavyko atnaujinti. Šios reikšmės yra ankstesnės.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Miegota nuo $start iki $end';
  }

  @override
  String get healthAsleep => 'Miegota';

  @override
  String healthSleepScore(String score) {
    return 'Įvertis: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Įvertis: $score, apskaičiavo „Endurain“';
  }

  @override
  String get healthStageAwake => 'Budrumas';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Lengvas';

  @override
  String get healthStageDeep => 'Gilus';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kartų',
      many: '$count karto',
      few: '$count kartai',
      one: '$count kartas',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Miego fazės nuo $start iki $end';
  }

  @override
  String get healthDuringTheNight => 'Nakties metu';

  @override
  String get healthHeartRate => 'Pulsas';

  @override
  String get healthBloodOxygen => 'Kraujo deguonis';

  @override
  String get healthBreathing => 'Kvėpavimas';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return 'Nuo $low iki $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Mažiausia reikšmė: $value';
  }

  @override
  String get healthHrvBalanced => 'Subalansuotas';

  @override
  String get healthHrvUnbalanced => 'Nesubalansuotas';

  @override
  String get healthHrvLow => 'Žemas';

  @override
  String get healthHrvPoor => 'Prastas';

  @override
  String get healthFastInProgress => 'Vyksta badavimas';

  @override
  String healthFastStarted(String time) {
    return 'Pradėta: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Tikslą pasieksite: $time';
  }

  @override
  String get healthFastTargetReached => 'Tikslas pasiektas';

  @override
  String get healthFastTotal => 'Badavimai';

  @override
  String get healthFastStreak => 'Dabartinė serija';

  @override
  String get healthFastLongestStreak => 'Ilgiausia serija';

  @override
  String get healthFastAverage => 'Vidutinė trukmė';

  @override
  String get healthFastTime => 'Bendra trukmė';

  @override
  String get healthFastCompletion => 'Užbaigta';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dienų',
      many: '$count dienos',
      few: '$count dienos',
      one: '$count diena',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Vienas valgis per dieną';

  @override
  String get healthFastCustom => 'Pasirinktinis';

  @override
  String get healthFastStatusInProgress => 'Vyksta';

  @override
  String get healthFastStatusCompleted => 'Užbaigta';

  @override
  String get healthFastStatusBroken => 'Nutraukta';

  @override
  String get healthFastStatusCancelled => 'Atšaukta';

  @override
  String get healthFastsEmpty => 'Badavimų dar nėra';

  @override
  String healthBristolType(String type) {
    return 'Bristolio $type tipas';
  }

  @override
  String get healthStoolBrown => 'Ruda';

  @override
  String get healthStoolDarkBrown => 'Tamsiai ruda';

  @override
  String get healthStoolLightBrown => 'Šviesiai ruda';

  @override
  String get healthStoolYellow => 'Geltona';

  @override
  String get healthStoolGreen => 'Žalia';

  @override
  String get healthStoolBlack => 'Juoda';

  @override
  String get healthStoolRed => 'Raudona';

  @override
  String get healthStoolWhite => 'Balta';

  @override
  String healthWaterOwnNow(String value) {
    return 'Kol kas $value';
  }

  @override
  String get healthAddComposition => 'Pridėti kūno sudėtį';

  @override
  String get healthAddStages => 'Pridėti miego fazes';

  @override
  String get healthEnterTotal => 'Įvesti bendrą kiekį';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Šis laikas dar neatėjo.';

  @override
  String get healthWaterTotal => 'Iš viso per dieną';

  @override
  String get healthFastLength => 'Trukmė';

  @override
  String get healthOrderUnsavedTitle => 'Atmesti naują tvarką?';

  @override
  String get healthOrderUnsavedMessage => 'Jos dar neįrašėte.';

  @override
  String get healthLogTitle => 'Ką norite įrašyti?';

  @override
  String get healthLogEntry => 'Pridėti įrašą';

  @override
  String healthLogMetric(String metric) {
    return 'Įrašyti: $metric';
  }

  @override
  String get healthEditEntry => 'Redaguoti įrašą';

  @override
  String get healthDeleteEntry => 'Ištrinti įrašą';

  @override
  String get healthDeleteTitle => 'Ištrinti šį įrašą?';

  @override
  String get healthDeleteMessage =>
      'Įrašas bus ištrintas iš jūsų serverio. Šio veiksmo atšaukti negalima.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Įrašas bus ištrintas iš jūsų serverio, bet ne iš šaltinio „$source“. Šio veiksmo atšaukti negalima.';
  }

  @override
  String get healthDelete => 'Ištrinti';

  @override
  String get healthDay => 'Diena';

  @override
  String get healthWokeUpOn => 'Pabudimo diena';

  @override
  String get healthEmptyMessage =>
      'Pridėkite pirmą įrašą arba importuokite tai, kas jau yra jūsų telefone.';

  @override
  String healthSaveValue(String value) {
    return 'Įrašyti: $value';
  }

  @override
  String get healthFieldRequired => 'Įveskite reikšmę.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Įveskite reikšmę nuo $lowest iki $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Bus įrašyta kaip jūsų įrašas. Tada „Endurain“ naudos jį, o ne šaltinį „$source“, nebent šaltinių tvarkoje šaltinį „$source“ perkelsite į pirmą vietą.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Kol kas $value, šaltinis: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Kūno vanduo';

  @override
  String get healthMuscleMass => 'Raumenų masė';

  @override
  String get healthBoneMass => 'Kaulų masė';

  @override
  String get healthFellAsleep => 'Užmigimo laikas';

  @override
  String get healthWokeUp => 'Pabudimo laikas';

  @override
  String get healthTimeAsleep => 'Miego trukmė';

  @override
  String get healthHours => 'Valandos';

  @override
  String get healthMinutes => 'Minutės';

  @override
  String get healthSleepTooLong => 'Tai ilgiau nei visa naktis.';

  @override
  String get healthStagesTooLong =>
      'Gilus, lengvas ir REM miegas kartu viršija miego trukmę.';

  @override
  String get healthNotSet => 'Nenustatyta';

  @override
  String get healthDateTime => 'Data ir laikas';

  @override
  String get healthStoolType => 'Bristolio išmatų tipas';

  @override
  String get healthBristol1 => '1. Atskiri kieti gumulėliai';

  @override
  String get healthBristol2 => '2. Dešros formos, gumbuotos';

  @override
  String get healthBristol3 => '3. Dešros formos, su įtrūkimais';

  @override
  String get healthBristol4 => '4. Dešros formos, lygios ir minkštos';

  @override
  String get healthBristol5 => '5. Minkšti gabalėliai aiškiais kraštais';

  @override
  String get healthBristol6 => '6. Košės pavidalo, nelygiais kraštais';

  @override
  String get healthBristol7 => '7. Skystos';

  @override
  String get healthStoolColor => 'Spalva';

  @override
  String get healthNotes => 'Pastabos';

  @override
  String get healthStartFast => 'Pradėti badavimą';

  @override
  String get healthEditFast => 'Redaguoti badavimą';

  @override
  String get healthFastType => 'Badavimo tipas';

  @override
  String get healthFastStart => 'Pradžia';

  @override
  String get healthFastEnd => 'Pabaiga';

  @override
  String get healthFastResult => 'Rezultatas';

  @override
  String get healthFastEndBeforeStart =>
      'Pabaiga turi būti vėlesnė už pradžią.';

  @override
  String get healthCompleteFast => 'Užbaigti badavimą';

  @override
  String get healthBreakFast => 'Baigti anksčiau';

  @override
  String get healthBreakFastTitle => 'Baigti šį badavimą anksčiau?';

  @override
  String get healthBreakFastMessage =>
      'Jis baigsis dabar ir bus įrašytas kaip nutrauktas.';

  @override
  String get healthCancelFast => 'Atšaukti badavimą';

  @override
  String get healthCancelFastTitle => 'Atšaukti šį badavimą?';

  @override
  String get healthCancelFastMessage =>
      'Jis baigsis dabar ir bus įrašytas kaip atšauktas.';

  @override
  String get healthKeepFasting => 'Tęsti badavimą';

  @override
  String get healthSetTarget => 'Nustatyti tikslą';

  @override
  String healthTargetTitle(String metric) {
    return 'Tikslas: $metric';
  }

  @override
  String get healthTargetPerDay => 'Per dieną';

  @override
  String get healthTargetHint => 'Palikite tuščią, jei tikslo nenorite.';

  @override
  String get healthUsed => 'Naudojama';

  @override
  String get healthDaySourcesNote =>
      '„Endurain“ naudoja pirmą reikšmę turintį šaltinį pagal jūsų nustatytą tvarką.';

  @override
  String get healthChangeOrder => 'Keisti šaltinių tvarką';

  @override
  String get healthSources => 'Šaltiniai';

  @override
  String get healthSourcesSubtitle =>
      'Iš kur gaunami jūsų duomenys ir kas naudojama pirmiausia';

  @override
  String get healthSourcesOrderNote =>
      'Kai dienai yra kelios reikšmės, naudojamas pirmas šiame sąraše esantis šaltinis, turintis reikšmę. Tai taikoma ir praėjusioms dienoms.';

  @override
  String get healthSaveOrder => 'Įrašyti tvarką';

  @override
  String get healthOrderSaved => 'Tvarka įrašyta.';

  @override
  String get healthYourSources => 'Jūsų šaltiniai';

  @override
  String healthSourceSince(String date) {
    return 'Nuo: $date';
  }

  @override
  String get healthRenameSource => 'Pervadinti šaltinį';

  @override
  String get healthSourceName => 'Pavadinimas';

  @override
  String get healthSourceNameHint =>
      'Palikite tuščią, kad būtų naudojamas pačios programėlės pavadinimas.';

  @override
  String get sensorsTitle => 'Jutikliai';

  @override
  String get sensorsSettingsSubtitle =>
      'Pulso matuokliai ir kiti išoriniai jutikliai';

  @override
  String get sensorsHeartRateSection => 'Pulsas';

  @override
  String get sensorsHeartRateHelp =>
      'Susiekite Bluetooth pulso matuoklį, kad matytumėte savo pulsą tiesiogiai.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth išjungtas. Įjunkite jį, kad prijungtumėte jutiklį.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Leiskite prieigą prie Bluetooth, kad prijungtumėte jutiklį.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Šis įrenginys nepalaiko Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Ieškoti jutiklių';

  @override
  String get sensorsScanning => 'Ieškoma…';

  @override
  String get sensorsStopScan => 'Stabdyti';

  @override
  String get sensorsNoDevices => 'Pulso jutiklių dar nerasta.';

  @override
  String get sensorsAvailableSection => 'Pasiekiami jutikliai';

  @override
  String get sensorsSavedSection => 'Išsaugotas jutiklis';

  @override
  String get sensorsConnect => 'Prijungti';

  @override
  String get sensorsConnecting => 'Jungiamasi…';

  @override
  String get sensorsConnected => 'Prijungta';

  @override
  String get sensorsDisconnect => 'Atjungti';

  @override
  String get sensorsForget => 'Pamiršti';

  @override
  String get sensorsConnectionFailed =>
      'Nepavyko prisijungti. Bandykite dar kartą.';

  @override
  String get sensorsPermissionRequired =>
      'Norint rasti jutiklius, reikalingas Bluetooth leidimas.';

  @override
  String get sensorsUnknownDevice => 'Nežinomas jutiklis';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Galia';

  @override
  String get sensorsPowerHelp =>
      'Susiekite Bluetooth galios matuoklį, kad matytumėte savo galią tiesiogiai.';

  @override
  String get sensorsNoPowerDevices => 'Galios matuoklių dar nerasta.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadencija';

  @override
  String get sensorsCadenceHelp =>
      'Susiekite Bluetooth kadencijos jutiklį, kad matytumėte savo kadenciją tiesiogiai.';

  @override
  String get sensorsNoCadenceDevices => 'Kadencijos jutiklių dar nerasta.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Nuotolinis strigčių pranešimas';

  @override
  String get diagnosticsRemoteEnable => 'Siųsti strigčių ataskaitas';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Siųskite strigčių ir klaidų ataskaitas į diagnostikos serverį. Tai nepriklauso nuo vietinės diagnostikos; galite įjungti abu, vieną arba nė vieno.';

  @override
  String get diagnosticsRemoteActive => 'Strigčių ataskaitos siunčiamos';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Nuotolinis strigčių pranešimas šioje versijoje nepasiekiamas.';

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
    return '$hours val. $minutes min.';
  }

  @override
  String durationHours(String hours) {
    return '$hours val.';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes min.';
  }

  @override
  String get unitsTitle => 'Matavimo vienetai';

  @override
  String get unitsSubtitle => 'Atstumo, greičio, aukščio ir svorio vienetai';

  @override
  String get unitsSystemDefault => 'Sekti įrenginio regioną';

  @override
  String get unitsMetric => 'Metrinė (km, kg)';

  @override
  String get unitsImperial => 'Imperinė (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Serveris bandė nukreipti į nesaugų ryšį. Užklausa užblokuota siekiant apsaugoti jūsų prisijungimo duomenis.';

  @override
  String get errorTooManyRedirects =>
      'Serveris nukreipė per daug kartų. Patikrinkite serverio adresą.';

  @override
  String get audioAnnouncementsTitle => 'Balso pranešimai';

  @override
  String get audioAnnouncementsSubtitle =>
      'Balso pranešimai apie atstumą, laiką, tempą arba greitį';

  @override
  String get audioAnnouncementsMasterSwitch => 'Skelbti veiklos eigą';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Įrašymo metu balsu praneša atstumą, laiką, tempą arba greitį';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Pritildyti kitą garsą kalbėjimo metu';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Laikinai sumažina kito garso garsumą kiekvieno pranešimo metu';

  @override
  String get audioAnnouncementsActivitiesHeader => 'Pranešti per šias veiklas';

  @override
  String get audioAnnouncementsByDistance => 'Atstumas';

  @override
  String get audioAnnouncementsByTime => 'Laikas';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Kas $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Kas $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Sumažinti intervalą';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Padidinti intervalą';

  @override
  String get audioAnnouncementsPreview => 'Klausytis pavyzdžio';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Pranešimo pavyzdys šiame įrenginyje negalimas';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Pakeitimai bus taikomi kitam įrašui.';

  @override
  String get recordingViewStats => 'Statistika';

  @override
  String get activitySplitCurrent => 'Dabartinė atkarpa';

  @override
  String get activitySplitLast => 'Paskutinė atkarpa';

  @override
  String get activityLap => 'Ratas';

  @override
  String activityLapNumber(int number) {
    return 'Ratas $number';
  }

  @override
  String get activityLapLast => 'Paskutinis ratas';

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
  String get activityLapsHeading => 'Ratai';

  @override
  String get recordingScreenSettingsTitle => 'Įrašymo ekranas';

  @override
  String get recordingScreenSettingsSubtitle => 'Ką rodo įrašymas pradėjus';

  @override
  String get recordingScreenSettingsDescription =>
      'Pasirinkite rodinį, kuriuo prasideda naujas įrašas. Bet kada galite perjungti statistiką ir žemėlapį; perjungimas šio nustatymo nekeičia.';

  @override
  String get splitSettingsTitle => 'Atkarpos';

  @override
  String get splitSettingsSubtitle => 'Atkarpos ilgis kiekvienai veiklai';

  @override
  String get splitSettingsDescription =>
      'Atkarpos rodomos įrašymo metu, o pranešimai ištariami kiekvienos atkarpos pabaigoje.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Mėgstamos veiklos';

  @override
  String get favoriteActivitiesSettingsSubtitle => 'Pirmiausia rodomos veiklos';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Šios keturios veiklos rodomos pirmiausia, kai renkatės veiklą, programėlėje ir laikrodyje. Kitos yra skiltyje Daugiau veiklų.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Mėgstama $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Pranešimai ištariami kiekvienos atkarpos pabaigoje. Atkarpos ilgį nustatykite skiltyje Atkarpos.';

  @override
  String get recordingViewMap => 'Žemėlapis';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Atstumas $distance. Laikas $duration. Ratas: $lapMetric. Iš viso: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Nėra tempo';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value vienam kilometrui';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value vienai myliai';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Ratas $lap. Laikas $duration. Atstumas $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Norėdami importuoti sveikatos duomenis, prisijunkite iš naujo.';

  @override
  String get errorHealthDataImportFailed =>
      'Nepavyko importuoti jūsų sveikatos duomenų. Bandykite dar kartą.';

  @override
  String get errorHealthDataRefused => 'Serveris nepriėmė šios reikšmės.';

  @override
  String get errorHealthDataSourceLimit =>
      'Jūsų paskyroje jau yra sveikatos duomenų iš didžiausio serverio priimamo programų skaičiaus. Duomenų iš naujos programos importuoti negalima.';

  @override
  String get healthDataTitle => 'Kasdieniai sveikatos duomenys';

  @override
  String get healthDataSettingsSubtitle =>
      'Importuokite žingsnius, miegą, svorį ir vandenį';

  @override
  String healthDataSetupIntro(String store) {
    return 'Pasirinkite, ką Endurain gali skaityti iš „$store“ ir siųsti į jūsų serverį. Niekas nebus išsiųsta, kol nepradėsite importavimo arba neįjungsite automatinio importavimo.';
  }

  @override
  String get healthDataTotalPerDay => 'Iš viso per dieną';

  @override
  String get healthDataSleepAndRecovery => 'Miegas ir atsigavimas';

  @override
  String get healthDataSleepDescription =>
      'Miego fazės, pulsas, ramybės pulsas, HRV, kraujo deguonis, kvėpavimas ir odos temperatūra naktį';

  @override
  String get healthDataWeightDescription =>
      'Su kūno riebalais, kai jie išmatuoti';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Su kūno riebalais ir kūno vandeniu, kai jie išmatuoti';

  @override
  String get healthDataHowFarBack => 'Kiek laiko atgal';

  @override
  String get healthDataRange90Days => 'Paskutinės 90 dienų';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Siunčiama į $server. Endurain čia niekada nekeičia jūsų „$store“ duomenų.';
  }

  @override
  String get healthDataContinue => 'Tęsti';

  @override
  String get healthDataAutoSubtitle =>
      'Atidarius programą ir, jei leidžiama, fone';

  @override
  String get healthDataWhatToImport => 'Ką importuoti';

  @override
  String get healthDataNothingSelected => 'Nieko nepasirinkta';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dienų su žingsniais',
      many: 'Dienos su žingsniais',
      few: 'Dienos su žingsniais',
      one: 'Diena su žingsniais',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Miego naktų',
      many: 'Miego nakties',
      few: 'Miego naktys',
      one: 'Miego naktis',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Svorio įrašų',
      many: 'Svorio įrašo',
      few: 'Svorio įrašai',
      one: 'Svorio įrašas',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dienų su vandeniu',
      many: 'Dienos su vandeniu',
      few: 'Dienos su vandeniu',
      one: 'Diena su vandeniu',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Dar neimportuota';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted žingsnių',
      many: '$formatted žingsnio',
      few: '$formatted žingsniai',
      one: '$formatted žingsnis',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return 'Miegas: $duration';
  }

  @override
  String healthDataWaterValue(String volume) {
    return 'Vanduo: $volume';
  }

  @override
  String get healthDataImport => 'Importuoti';

  @override
  String healthDataImportFrom(String store) {
    return 'Importuoti iš „$store“';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importuoti $count dienų',
      many: 'Importuoti $count dienos',
      few: 'Importuoti $count dienas',
      one: 'Importuoti $count dieną',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importuojama dienų: $done iš $total';
  }

  @override
  String get healthDataStop => 'Sustabdyti';

  @override
  String get healthDataStopping => 'Stabdoma…';

  @override
  String get healthDataUpToDate => 'Viskas importuota';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Paskutinis importavimas: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Paskutinis importavimas nebuvo baigtas';

  @override
  String get healthDataNoneFound =>
      'Šiomis dienomis sveikatos duomenų nerasta.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Endurain prieiga gali būti išjungta. „iOS“ programoms apie tai nepraneša.';

  @override
  String get healthDataHowToChangeIos =>
      'Atidarykite programą „Sveikata“, bakstelėkite savo profilio nuotrauką, tada „Programos ir paslaugos“ ir pasirinkite Endurain. Įjunkite duomenis, kuriuos norite importuoti.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Neleidžiama „Health Connect“: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      '„Health Connect“ bendrina senesnes dienas tik tada, jei leidžiate „Prieiga prie ankstesnių duomenų“.';

  @override
  String get healthDataHistoryLimitIos =>
      'Senesnės dienos nerodomos, nes Endurain gali skaityti tik naujausią jūsų „Sveikatos“ istoriją. Norėdami jas importuoti, atidarykite programą „Sveikata“, bakstelėkite savo profilio nuotrauką, tada „Programos ir paslaugos“, pasirinkite Endurain ir leiskite jam skaityti visą jūsų istoriją.';

  @override
  String healthDataServerLimit(String date) {
    return 'Jūsų serveris priima sveikatos duomenis nuo $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dienos nuo $date. Importuojamas visas laikotarpis.';
  }

  @override
  String get healthDataImportedEmpty => 'Dar nieko neimportuota.';

  @override
  String get healthDataInstallDescription =>
      'Norint importuoti sveikatos duomenis, reikia „Health Connect“. Norėdami tęsti, ją įdiekite arba atnaujinkite.';

  @override
  String get healthDataSignInTitle =>
      'Norėdami importuoti, prisijunkite iš naujo';

  @override
  String get healthDataSignInMessage =>
      'Jūsų serveris turi žinoti, kuri programa siunčia šiuos duomenis. Prisijungėte dar prieš tai, kai Endurain pradėjo tai nurodyti.';

  @override
  String get healthDataSignInKeepsData =>
      'Jūsų įrašai ir nustatymai lieka šiame telefone.';

  @override
  String get healthDataSignInButton => 'Prisijungti iš naujo';

  @override
  String healthDataFromTo(String from, String to) {
    return 'Nuo $from iki $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Odos temperatūros pokytis';
}
