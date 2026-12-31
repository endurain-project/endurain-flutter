// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get error => 'Błąd';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Anuluj';

  @override
  String get save => 'Zapisz';

  @override
  String get back => 'Wstecz';

  @override
  String get requiredField => 'To pole jest wymagane';

  @override
  String get invalidUrl => 'Wprowadź prawidłowy adres URL';

  @override
  String get errorActivityUploadFailed => 'Nie udało się przesłać aktywności';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Nie udało się przesłać aktywności: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Format pliku nie jest obsługiwany';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Plik jest uszkodzony lub nie można go odczytać';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'W pliku nie znaleziono żadnych aktywności';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Podczas importowania aktywności wystąpił błąd. Spróbuj ponownie.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Dostawca aktywności jest obecnie niedostępny. Spróbuj ponownie później.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Przesyłanie aktywności nie jest jeszcze skonfigurowane';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Nie udało się usunąć tymczasowego pliku aktywności';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Nie udało się przygotować pliku do przesłania aktywności';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Nie udało się znaleźć tej lokalnej aktywności';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Nie udało się usunąć lokalnej aktywności';

  @override
  String get errorLocalDataDeleteFailed =>
      'Wylogowano, ale nie udało się usunąć części danych lokalnych';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Zakończ lub odrzuć bieżące nagrywanie przed usunięciem danych lokalnych';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Te dane zapisała nowsza wersja Endurain. Zaktualizuj aplikację, aby je otworzyć.';

  @override
  String get errorAccountDeletionAlreadyPending => 'To konto jest już usuwane';

  @override
  String get errorAccountDeletionFailed =>
      'Nie udało się usunąć konta. Spróbuj ponownie';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Jesteś jedynym administratorem tego serwera. Przed usunięciem konta ustaw innego użytkownika jako administratora';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Nie udało się wczytać danych konta. Spróbuj ponownie';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Hasło lub kod jest nieprawidłowe';

  @override
  String get errorActivityLocalGpxMissing =>
      'Lokalny plik aktywności jest niedostępny';

  @override
  String get errorActivityLocalLoadFailed =>
      'Nie udało się wczytać lokalnych aktywności';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Nie udało się zapisać tej aktywności';

  @override
  String get errorActivityLocalSaveFailed =>
      'Nie udało się zapisać aktywności lokalnie';

  @override
  String get errorFetchProvidersFailed =>
      'Nie udało się wczytać dostawców logowania';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Nie udało się wczytać dostawców logowania: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Nie udało się wczytać ustawień serwera';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Nie udało się wczytać ustawień serwera: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Nie można przekonwertować treningu na plik aktywności';

  @override
  String get errorHealthImportFailed => 'Nie można zaimportować treningu';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Nie można zaimportować treningu: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Odmówiono dostępu do danych zdrowotnych';

  @override
  String get errorHealthUnavailable =>
      'Dane zdrowotne nie są dostępne na tym urządzeniu';

  @override
  String get errorHealthReadFailed =>
      'Nie udało się odczytać danych zdrowotnych';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Nie udało się wczytać danych o zdrowiu. Spróbuj ponownie.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Nie udało się zapisać zmiany. Spróbuj ponownie.';

  @override
  String get errorHealthEntryChanged =>
      'W międzyczasie zmieniono to w innym miejscu. Sprawdź i zapisz ponownie.';

  @override
  String get errorHealthEntryExists =>
      'Masz już własny wpis z tego dnia. Zapisz ponownie, aby go zmienić.';

  @override
  String get errorHealthEntryInvalid =>
      'Serwer nie przyjął tych wartości. Sprawdź je i spróbuj ponownie.';

  @override
  String get errorHealthFastOverlaps =>
      'Ten post nakłada się na inny albo inny post jeszcze trwa.';

  @override
  String get errorHealthSaveFailed =>
      'Nie udało się zapisać treningu w danych zdrowotnych';

  @override
  String get errorLoginError => 'Nie udało się zalogować';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Nie udało się zalogować: $details';
  }

  @override
  String get errorLoginFailed => 'Logowanie nie powiodło się';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Logowanie nie powiodło się: $details';
  }

  @override
  String get errorMfaVerificationError => 'Nie udało się zweryfikować kodu MFA';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Nie udało się zweryfikować kodu MFA: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Weryfikacja MFA nie powiodła się';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Weryfikacja MFA nie powiodła się: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Serwer nie zwrócił identyfikatora sesji';

  @override
  String get errorMfaSessionMissing =>
      'Twoja sesja logowania została utracona. Zaloguj się ponownie.';

  @override
  String get errorSsoCallbackFailed =>
      'Nie udało się ukończyć logowania jednokrotnego (SSO). Spróbuj ponownie.';

  @override
  String get errorNotAuthenticated => 'Nie jesteś zalogowany';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Nie znaleziono weryfikatora logowania. Rozpocznij logowanie ponownie.';

  @override
  String get errorServerUrlNotConfigured =>
      'Adres URL serwera nie jest skonfigurowany';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Ten serwer wymaga bezpiecznego połączenia (HTTPS)';

  @override
  String get errorSessionExpired =>
      'Twoja sesja wygasła. Zaloguj się ponownie.';

  @override
  String get errorSsoTokenExchangeError =>
      'Nie udało się ukończyć logowania SSO';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Nie udało się ukończyć logowania SSO: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Wymiana tokenów nie powiodła się';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Wymiana tokenów nie powiodła się: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Upłynął limit czasu żądania. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get errorNetworkUnavailable =>
      'Nie można połączyć się z serwerem. Sprawdź połączenie i adres serwera';

  @override
  String get errorSecureConnectionFailed =>
      'Nie można nawiązać bezpiecznego połączenia z serwerem. Sprawdź, czy jego certyfikat jest ważny i zaufany na tym urządzeniu oraz czy data i godzina urządzenia są prawidłowe.';

  @override
  String get errorServerUpgradeInProgress =>
      'Trwa aktualizacja serwera. Spróbuj ponownie później.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Ten serwer działa na starszej wersji Endurain. Aplikacja wymaga Endurain $minimumVersion lub nowszego.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Nie można usunąć z bezpiecznego magazynu. Magazyn urządzenia może być niedostępny.';

  @override
  String get errorSecureStorageReadFailed =>
      'Nie można odczytać z bezpiecznego magazynu. Magazyn urządzenia może być niedostępny.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Nie można zapisać w bezpiecznym magazynie. Magazyn urządzenia może być niedostępny.';

  @override
  String get errorSettingSaveFailed => 'Nie udało się zapisać tego ustawienia';

  @override
  String get errorUnexpectedResponseFormat =>
      'Serwer zwrócił nieoczekiwaną odpowiedź';

  @override
  String get errorUnsupportedHttpMethod => 'Nieobsługiwana metoda HTTP';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Nieobsługiwana metoda HTTP: $details';
  }

  @override
  String get errorSignUpFailed => 'Nie udało się utworzyć konta';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Nie udało się utworzyć konta: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Nie udało się ponownie wysłać e-maila weryfikacyjnego. Spróbuj ponownie później.';

  @override
  String get errorSignUpUsernameTaken => 'Ta nazwa użytkownika jest już zajęta';

  @override
  String get errorSignUpDisabled => 'Ten serwer nie przyjmuje nowych kont';

  @override
  String get errorSignUpStepUnsupported =>
      'Serwer odpowiedział na rejestrację krokiem, którego ta wersja aplikacji nie obsługuje. Zaktualizuj aplikację i spróbuj ponownie.';

  @override
  String get errorLoginInvalidCredentials =>
      'Nieprawidłowa nazwa użytkownika lub hasło. Jeśli niedawno się zarejestrowano, konto może nadal czekać na potwierdzenie adresu e-mail lub zatwierdzenie przez administratora.';

  @override
  String get loginTitle => 'Logowanie';

  @override
  String get login => 'Zaloguj się';

  @override
  String get logout => 'Wyloguj się';

  @override
  String get logoutConfirmTitle => 'Wyloguj się';

  @override
  String get logoutConfirmMessage => 'Czy na pewno chcesz się wylogować?';

  @override
  String get legacyDataTitle => 'Aktywności sprzed aktualizacji serwera';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'Na tym urządzeniu są aktywności zapisane dla konta na tym serwerze sprzed jego aktualizacji. Czy są Twoje, $username? Jeśli tak, te, które wciąż czekają, zostaną przesłane na Twoje konto.';
  }

  @override
  String get legacyDataMessage =>
      'Na tym urządzeniu są aktywności zapisane dla konta na tym serwerze sprzed jego aktualizacji. Czy należą do konta, na które właśnie się zalogowano? Jeśli tak, te, które wciąż czekają, zostaną na nie przesłane.';

  @override
  String get legacyDataConfirm => 'Są moje';

  @override
  String get legacyDataDecline => 'Nie są moje';

  @override
  String get errorActivityUploadLimit =>
      'Na serwerze trwa zbyt wiele Twoich przesyłań. Aplikacja spróbuje ponownie później.';

  @override
  String get errorPasswordChangeFailed => 'Nie udało się zmienić hasła';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Nie udało się zmienić hasła: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Serwer zażądał kroku logowania, którego ta wersja aplikacji nie obsługuje. Zaktualizuj aplikację i spróbuj ponownie.';

  @override
  String get errorSsoEmailMissing =>
      'Twój dostawca tożsamości nie udostępnił adresu e-mail, który jest potrzebny do utworzenia konta.';

  @override
  String get errorSsoEmailUnverified =>
      'Twój dostawca tożsamości nie zweryfikował Twojego adresu e-mail. Zweryfikuj go tam i spróbuj ponownie.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Żadne konto nie pasuje do tego logowania, a ten serwer nie tworzy kont automatycznie. Zapytaj administratora.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Ten adres e-mail jest już używany przez konto, ale ten dostawca nie może się na nie zalogować. Zaloguj się w inny sposób lub zapytaj administratora.';

  @override
  String get errorSsoApprovalPending =>
      'Twoje konto czeka na zatwierdzenie przez administratora.';

  @override
  String get errorSsoAccountDisabled =>
      'To konto jest wyłączone. Skontaktuj się z administratorem.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Ten serwer nie zezwala na logowanie jednokrotne z tej aplikacji. Poproś administratora o dodanie com.endurain.endurain:/auth/sso/callback do ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Twój administrator wymaga weryfikacji dwuetapowej. Skonfiguruj ją w aplikacji webowej Endurain i spróbuj ponownie.';

  @override
  String get errorActivityFileTooLarge =>
      'Plik aktywności jest za duży dla tego serwera';

  @override
  String get errorActivityUnsupportedFileType =>
      'Ten serwer nie przyjmuje tego rodzaju pliku aktywności';

  @override
  String get errorTooManyRequests =>
      'Zbyt wiele prób. Poczekaj chwilę i spróbuj ponownie.';

  @override
  String get passwordChangeTitle => 'Wybierz nowe hasło';

  @override
  String get passwordChangeMessage =>
      'Administrator ustawił Twoje hasło. Wybierz nowe, aby dokończyć logowanie.';

  @override
  String get newPassword => 'Nowe hasło';

  @override
  String get confirmNewPassword => 'Potwierdź nowe hasło';

  @override
  String get passwordsDoNotMatch => 'Hasła nie są zgodne';

  @override
  String get changePassword => 'Zmień hasło';

  @override
  String get logoutServerFailedWarning =>
      'Nie udało się wylogować z serwera, ale wylogowano lokalnie';

  @override
  String get logoutAndDeleteLocalData => 'Wyloguj się i usuń dane lokalne';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Aktywności, trasy, zaimportowane dane zdrowotne i sesje z zegarka zapisane na tym urządzeniu zostaną usunięte, w tym aktywności, które nie zostały jeszcze przesłane. Tej operacji nie można cofnąć.';

  @override
  String get deleteAccount => 'Usuń konto';

  @override
  String get deleteAccountWarning =>
      'Spowoduje to trwałe usunięcie Twojego konta Endurain i wszystkiego, co serwer dla niego przechowuje: aktywności, danych zdrowotnych, sprzętu i ustawień. Usunięte zostaną także aktywności i importy danych zdrowotnych zapisane na tym urządzeniu.';

  @override
  String get deleteAccountInWebApp =>
      'Twoje konto loguje się przez dostawcę tożsamości, więc usunięcie potwierdza się nowym logowaniem w aplikacji internetowej Endurain. Otwórz aplikację internetową i usuń konto w jej ustawieniach zabezpieczeń. Następnie użyj tutaj opcji „Wyloguj się i usuń dane lokalne”, aby usunąć to, co przechowuje to urządzenie.';

  @override
  String get deleteAccountOpenWebApp => 'Otwórz aplikację internetową';

  @override
  String get deleteAccountConfirmTitle => 'Usunąć konto?';

  @override
  String get deleteAccountConfirmMessage =>
      'Twoje konto i wszystkie jego dane zostaną trwale usunięte. Tej operacji nie można cofnąć.';

  @override
  String get deleteAccountDone => 'Twoje konto zostało usunięte.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Nie udało się otworzyć logowania SSO w przeglądarce systemowej';

  @override
  String ssoSignInWith(String provider) {
    return 'Zaloguj się przez $provider';
  }

  @override
  String get ssoOrDivider => 'LUB';

  @override
  String get next => 'Dalej';

  @override
  String get username => 'Nazwa użytkownika';

  @override
  String get usernameHint => 'Wprowadź nazwę użytkownika';

  @override
  String get password => 'Hasło';

  @override
  String get passwordHint => 'Wprowadź hasło';

  @override
  String get showPassword => 'Pokaż hasło';

  @override
  String get mfaTitle => 'Uwierzytelnianie dwuskładnikowe';

  @override
  String get mfaCode => 'Kod MFA';

  @override
  String get mfaCodeHint => 'Wprowadź 6-cyfrowy kod';

  @override
  String get mfaCodeRequired => 'Wprowadź kod MFA';

  @override
  String get mfaBackupCode => 'Kod zapasowy';

  @override
  String get mfaBackupCodeHint =>
      'Wprowadź jeden ze swoich 8-znakowych kodów zapasowych';

  @override
  String get mfaUseBackupCode => 'Użyj kodu zapasowego';

  @override
  String get mfaUseAuthenticatorCode =>
      'Użyj kodu z aplikacji uwierzytelniającej';

  @override
  String get verify => 'Zweryfikuj';

  @override
  String get signUpLink => 'Nie masz konta? Zarejestruj się';

  @override
  String get signUpCreateAccount => 'Utwórz konto';

  @override
  String get signUpName => 'Imię i nazwisko';

  @override
  String get signUpEmail => 'E-mail';

  @override
  String get signUpConfirmPassword => 'Potwierdź hasło';

  @override
  String get signUpPasswordFromEmail =>
      'Hasło wybierzesz za pomocą linku, który wyślemy Ci e-mailem.';

  @override
  String get signUpInvalidUsername =>
      'Używaj tylko liter a–z bez polskich znaków, cyfr, kropek, łączników i podkreśleń';

  @override
  String get signUpInvalidEmail => 'Wpisz prawidłowy adres e-mail';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Użyj co najmniej $min znaków';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Sprawdź pocztę. Otwórz link wysłany na adres $email, aby potwierdzić adres i wybrać hasło.';
  }

  @override
  String get signUpAwaitApproval =>
      'Konto zostało utworzone. Administrator musi je zatwierdzić, zanim będzie można się zalogować.';

  @override
  String get signUpReady =>
      'Konto zostało utworzone. Możesz się teraz zalogować.';

  @override
  String get signUpBackToLogin => 'Wróć do logowania';

  @override
  String get signUpResendVerification => 'Wyślij ponownie e-mail weryfikacyjny';

  @override
  String get signUpResendSent =>
      'Jeśli ten adres czeka na weryfikację, nowa wiadomość jest już w drodze.';

  @override
  String get activityDiscard => 'Odrzuć';

  @override
  String get activityDiscardConfirmMessage =>
      'Spowoduje to usunięcie zarejestrowanych punktów tej aktywności.';

  @override
  String get activityDiscardConfirmTitle => 'Odrzucić aktywność?';

  @override
  String get activityLocationPermissionDenied =>
      'Do zarejestrowania aktywności wymagane jest uprawnienie do lokalizacji.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Uprawnienie do lokalizacji jest zablokowane. Otwórz ustawienia, aby zezwolić na dostęp do lokalizacji.';

  @override
  String get activityLocationPrecisionRequired =>
      'Rejestrowanie wymaga dokładnej lokalizacji. Otwórz ustawienia, aby zezwolić na dokładną lokalizację.';

  @override
  String get activityLocationServiceDisabled =>
      'Usługi lokalizacji są wyłączone.';

  @override
  String get activityLocationStreamFailed =>
      'Aktualizacje lokalizacji nieoczekiwanie się zatrzymały.';

  @override
  String get activityGpxGenerationFailed =>
      'Nie udało się utworzyć pliku GPX aktywności.';

  @override
  String get activityLocalSaveFailed =>
      'Nie udało się zapisać tej aktywności na tym urządzeniu.';

  @override
  String get activityOpenSettings => 'Otwórz ustawienia';

  @override
  String get activityPause => 'Wstrzymaj';

  @override
  String get activityRecordingEmpty =>
      'Nie zarejestrowano żadnych punktów GPS.';

  @override
  String get activityRecordingFailed => 'Nagrywanie nie powiodło się.';

  @override
  String get activityResume => 'Wznów';

  @override
  String get activityRetryUpload => 'Ponów przesyłanie';

  @override
  String get activityDone => 'Gotowe';

  @override
  String get activityViewHistory => 'Wyświetl historię';

  @override
  String get activityDeleteLocal => 'Usuń lokalną kopię';

  @override
  String get activityExportFile => 'Udostępnij plik aktywności';

  @override
  String get activityExportFileSubject => 'Aktywność Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => 'Usunąć lokalną aktywność?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Spowoduje to usunięcie lokalnego rekordu aktywności i pliku aktywności z tego urządzenia.';

  @override
  String get activityStart => 'Rozpocznij';

  @override
  String get activityTrackingNotificationTitle => 'Nagrywanie aktywności';

  @override
  String get activityTrackingNotificationText =>
      'Endurain śledzi Twoją lokalizację, aby zarejestrować tę aktywność.';

  @override
  String get activityStatDistance => 'Dystans';

  @override
  String get activityStatDuration => 'Czas';

  @override
  String get activityStatElapsedTime => 'Czas, który upłynął';

  @override
  String get activityStatSpeed => 'Prędkość';

  @override
  String get activityStatPace => 'Tempo';

  @override
  String get activityStatMaxSpeed => 'Maks. prędkość';

  @override
  String get activityStatElevationGain => 'Przewyższenie';

  @override
  String get activityStatHeartRate => 'Tętno';

  @override
  String get activityStatAvgHeartRate => 'Śr. tętno';

  @override
  String get activityStatPower => 'Moc';

  @override
  String get activityStatAvgPower => 'Śr. moc';

  @override
  String get activityStatCadence => 'Kadencja';

  @override
  String get activityStatAvgCadence => 'Śr. kadencja';

  @override
  String get activityStop => 'Zatrzymaj';

  @override
  String get activityStopAndSave => 'Zatrzymaj i zapisz';

  @override
  String get activityStopConfirmMessage =>
      'Wybierz, czy chcesz zachować to nagranie, czy je odrzucić.';

  @override
  String get activityStopConfirmTitle => 'Zakończyć aktywność?';

  @override
  String get activityStopping => 'Zatrzymywanie';

  @override
  String get activityTypeHike => 'Wędrówka';

  @override
  String get activityTypeLabel => 'Typ aktywności';

  @override
  String get activityTypeOther => 'Inne';

  @override
  String get activityTypeRide => 'Jazda na rowerze';

  @override
  String get activityTypeRun => 'Bieg';

  @override
  String get activityTypeWalk => 'Spacer';

  @override
  String get activityTypeTrailRun => 'Bieg w terenie';

  @override
  String get activityTypeTrackRun => 'Bieg na bieżni';

  @override
  String get activityTypeGravelRide => 'Gravel';

  @override
  String get activityTypeMtbRide => 'Rower górski';

  @override
  String get activityTypeCommutingRide => 'Dojazd rowerem';

  @override
  String get activityTypeEbikeRide => 'Rower elektryczny';

  @override
  String get activityTypeEbikeMountainRide => 'Elektryczny rower górski';

  @override
  String get activityTypeSnowShoeing => 'Wędrówka w rakietach śnieżnych';

  @override
  String get activityTypeSailing => 'Żeglarstwo';

  @override
  String get activityTypeRowing => 'Wioślarstwo';

  @override
  String get activityTypeKayaking => 'Kajakarstwo';

  @override
  String get activityTypeStandUpPaddling => 'Stand up paddle';

  @override
  String get activityTypeSurf => 'Surfing';

  @override
  String get activityTypeWindsurf => 'Windsurfing';

  @override
  String get activityTypeOpenWaterSwimming => 'Pływanie na wodach otwartych';

  @override
  String get activityTypeAlpineSki => 'Narciarstwo alpejskie';

  @override
  String get activityTypeNordicSki => 'Narciarstwo biegowe';

  @override
  String get activityTypeSnowboard => 'Snowboard';

  @override
  String get activityTypeIceSkate => 'Łyżwiarstwo';

  @override
  String get activityTypeInlineSkating => 'Rolki';

  @override
  String get activityTypeGroupRunning => 'Bieganie';

  @override
  String get activityTypeGroupCycling => 'Jazda na rowerze';

  @override
  String get activityTypeGroupWalking => 'Spacery i wędrówki';

  @override
  String get activityTypeGroupWater => 'Sporty wodne';

  @override
  String get activityTypeGroupWinter => 'Sporty zimowe';

  @override
  String get activityTypeMore => 'Więcej aktywności';

  @override
  String get activityUploadFailed => 'Przesyłanie nie powiodło się';

  @override
  String get activityUploadCleanupFailed =>
      'Przesłano, ale czyszczenie nie powiodło się';

  @override
  String get activityUploadReady => 'Gotowe do przesłania';

  @override
  String get activityUploadAwaitingSignIn =>
      'Zapisano na tym urządzeniu. Zostanie przesłana po zalogowaniu.';

  @override
  String get activityUploaded => 'Przesłano';

  @override
  String get activityUploading => 'Przesyłanie';

  @override
  String get activityUploadStatusPending => 'Oczekujące';

  @override
  String get activityUploadStatusUploaded => 'Przesłano';

  @override
  String get activityUploadStatusFailed => 'Niepowodzenie';

  @override
  String get activityHistoryTitle => 'Historia aktywności';

  @override
  String get activityHistorySettingsSubtitle =>
      'Ukończone aktywności zapisane na tym urządzeniu';

  @override
  String get activityRetainUploadedFiles =>
      'Zachowaj przesłane pliki aktywności';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Zapisuje ukończone pliki aktywności w prywatnej pamięci aplikacji po przesłaniu.';

  @override
  String get activityAutoPauseTitle => 'Automatyczna pauza';

  @override
  String get activityAutoPauseSubtitle =>
      'Automatycznie wstrzymuje, gdy przestaniesz się poruszać';

  @override
  String get activityAutoPauseToggleLabel => 'Wstrzymuj automatycznie';

  @override
  String get activityAutoPauseToggleDescription =>
      'Nagrywanie jest automatycznie wstrzymywane, gdy przestaniesz się poruszać, i wznawiane, gdy znów zaczniesz się poruszać.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Wybierz, jak długo bez ruchu czekać przed wstrzymaniem.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Aplikacja na Wear OS też korzysta z tego ustawienia. Wstrzymuje się, gdy tylko się zatrzymasz, bez opóźnienia. Automatyczna pauza działa tylko w aktywnościach obsługiwanych przez zegarek. Trening, który już trwa na zegarku, zachowuje ustawienie, z którym się rozpoczął.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Aplikacja na Apple Watch też korzysta z tych ustawień. Trening, który już trwa na zegarku, zachowuje ustawienie, z którym się rozpoczął.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds s';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Tętno z Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Nagrywa tętno z urządzeń takich jak AirPods Pro 3. Rozpoczęcie nagrywania kończy wtedy trening trwający w innej aplikacji. Nieużywane, gdy połączony jest czujnik tętna Bluetooth.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Używać tętna z Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'W ten sposób nagrywane jest tętno z urządzeń takich jak AirPods Pro 3. iOS pozwala na to tylko wtedy, gdy w Endurain trwa trening, a to kończy trening trwający w innej aplikacji. Możesz to później zmienić w Ustawienia > Czujniki.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Używaj tętna';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Nie używaj';

  @override
  String get activityAutoPausedIndicator => 'Automatycznie wstrzymano';

  @override
  String get activityPausedIndicator => 'Wstrzymano';

  @override
  String get activityLiveActivityStale =>
      'Otwórz Endurain, aby kontynuować nagrywanie';

  @override
  String get startCountdownSettingsTitle => 'Odliczanie przed startem';

  @override
  String get startCountdownSettingsSubtitle =>
      'Odliczaj przed rozpoczęciem nagrywania';

  @override
  String get startCountdownToggleLabel => 'Włącz odliczanie przed startem';

  @override
  String get startCountdownToggleDescription =>
      'Daje czas na schowanie telefonu przed rozpoczęciem nagrywania.';

  @override
  String get startCountdownDurationHelperText =>
      'Wybierz, jak długo trwa odliczanie.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds s';
  }

  @override
  String get startCountdownVoiceLabel => 'Odczytuj odliczanie na głos';

  @override
  String get startCountdownVoiceDescription =>
      'Odczytuje na głos ostatnie sekundy i informuje, gdy nagrywanie się rozpoczęło.';

  @override
  String get activityStartCountdownTitle => 'Nagrywanie rozpocznie się za';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Pozostało sekund: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Rozpocznij teraz';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Nagrywanie rozpoczęte';

  @override
  String get audioAnnouncementsAutoPaused => 'Nagrywanie wstrzymane';

  @override
  String get audioAnnouncementsAutoResumed => 'Nagrywanie wznowione';

  @override
  String get activityHistoryEmpty =>
      'Brak ukończonych aktywności zapisanych na tym urządzeniu.';

  @override
  String get activityHistoryLoadFailed =>
      'Nie udało się wczytać lokalnych aktywności.';

  @override
  String get activityHistoryRefresh => 'Odśwież';

  @override
  String get activityHistoryLocalActivities => 'Lokalne aktywności';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Czas trwania: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Dystans: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Przesyłanie: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Wczytaj więcej';

  @override
  String get activityHistoryDetailsTitle => 'Szczegóły aktywności';

  @override
  String get activityHistoryDetailsMissing =>
      'Ta lokalna aktywność nie jest już dostępna.';

  @override
  String get activityHistorySummary => 'Podsumowanie';

  @override
  String get activityHistoryActions => 'Akcje';

  @override
  String get activityHistoryType => 'Typ';

  @override
  String get activityHistoryStartedAt => 'Rozpoczęto';

  @override
  String get activityHistoryEndedAt => 'Zakończono';

  @override
  String get activityHistoryDurationLabel => 'Czas trwania';

  @override
  String get activityHistoryDistanceLabel => 'Dystans';

  @override
  String get activityHistoryAverageSpeed => 'Średnia prędkość';

  @override
  String get activityHistoryPointCount => 'Punkty GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Przesyłanie';

  @override
  String get activityHistoryFileStatus => 'Plik aktywności';

  @override
  String get activityRouteMapSemanticsLabel => 'Mapa trasy aktywności';

  @override
  String get activityHistoryFileAvailable => 'Zapisano na tym urządzeniu';

  @override
  String get activityHistoryFileMissing => 'Niedostępne na tym urządzeniu';

  @override
  String get recordTab => 'Nagrywaj';

  @override
  String get myLocation => 'Moja lokalizacja';

  @override
  String get mapSemanticsLabel =>
      'Mapa Twojej lokalizacji i zarejestrowanej trasy';

  @override
  String get settingsTab => 'Ustawienia';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® jest zarejestrowanym znakiem towarowym João Vitória Silva';

  @override
  String get settingsScreen => 'Ustawienia';

  @override
  String get settingsSectionAccount => 'Konto';

  @override
  String get settingsSectionGeneral => 'Ogólne';

  @override
  String get settingsSectionRecording => 'Nagrywanie';

  @override
  String get settingsSectionDevices => 'Urządzenia i integracje';

  @override
  String get settingsSectionData => 'Dane';

  @override
  String get settingsSectionPrivacySupport => 'Prywatność i pomoc';

  @override
  String get deviceAccessTitle => 'Dostęp do urządzenia';

  @override
  String get deviceAccessSubtitle =>
      'Zarządzaj dostępem do lokalizacji i danych zdrowotnych';

  @override
  String get deviceAccessLocationSection => 'Lokalizacja';

  @override
  String get deviceAccessHealthSection => 'Dane dotyczące zdrowia';

  @override
  String get deviceAccessLocationTitle => 'Dostęp do lokalizacji';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Dostęp do Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Dozwolone';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth jest wyłączony';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Zablokowane w ustawieniach systemu';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Niedozwolone';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Niedostępne na tym urządzeniu';

  @override
  String get deviceAccessChecking => 'Sprawdzam dostęp…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Usługi lokalizacji są wyłączone';

  @override
  String get deviceAccessLocationAlways => 'Dozwolone cały czas';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Dozwolone podczas korzystania z aplikacji';

  @override
  String get deviceAccessLocationApproximate =>
      'Dozwolone, tylko przybliżona lokalizacja';

  @override
  String get deviceAccessLocationBlocked =>
      'Zablokowane w ustawieniach systemu';

  @override
  String get deviceAccessLocationNotAllowed => 'Niedozwolone';

  @override
  String get deviceAccessHealthUnavailable => 'Niedostępne na tym urządzeniu';

  @override
  String get deviceAccessHealthRequired =>
      'Wymagana jest aplikacja Health Connect';

  @override
  String get deviceAccessHealthSetUp =>
      'Skonfigurowano dostęp do danych zdrowotnych';

  @override
  String get deviceAccessHealthNeedsAttention => 'Dostęp wymaga uwagi';

  @override
  String get deviceAccessHealthNotAllowed => 'Niedozwolone';

  @override
  String get language => 'Język';

  @override
  String get languageSystemDefault => 'Domyślny systemowy';

  @override
  String get serverSettings => 'Serwer';

  @override
  String get signInConnectServer => 'Zaloguj się';

  @override
  String get signInConnectServerSubtitle =>
      'Nagrywaj offline teraz i zsynchronizuj aktywności później';

  @override
  String get serverSettingsTitle => 'Ustawienia serwera';

  @override
  String connectedToServer(String server) {
    return 'Połączono z $server';
  }

  @override
  String get loggedIn => 'Zalogowano';

  @override
  String get serverNotSecure => 'Niezabezpieczone (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Twój serwer Endurain musi zostać zaktualizowany do wersji $minimumVersion lub nowszej. Do tego czasu aktywności pozostają na tym telefonie i zostaną przesłane po aktualizacji.';
  }

  @override
  String get serverSignInHintBanner =>
      'Aktywności są zapisywane na tym telefonie. Zaloguj się na swój serwer Endurain, aby je przesłać.';

  @override
  String get serverSignInHintDismiss => 'Ukryj';

  @override
  String get notConfigured => 'Nie skonfigurowano';

  @override
  String get notLoggedIn => 'Nie zalogowano';

  @override
  String get serverUrl => 'Adres URL serwera';

  @override
  String get serverProtocol => 'Protokół';

  @override
  String get serverUrlHint => 'przyklad.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Logowanie do $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Niezabezpieczone połączenie';

  @override
  String get warnHttpServerUrlMessage =>
      'Ten adres URL serwera używa zwykłego HTTP. Twoje dane logowania i dane będą przesyłane bez szyfrowania. Kontynuuj tylko wtedy, gdy rozumiesz i akceptujesz ryzyko.';

  @override
  String get warnHttpServerUrlConfirm => 'Kontynuuj mimo to';

  @override
  String get tileServerUrl => 'Adres URL serwera kafelków mapy';

  @override
  String get mapTilesSettingsTitle => 'Kafelki mapy';

  @override
  String get mapTilesSettingsSubtitle =>
      'Serwer kafelków używany do rysowania map';

  @override
  String get mapTilesSettingsNote =>
      'Obowiązuje, gdy jesteś połączony z tym serwerem. Ponowne zalogowanie zastępuje je ustawieniem kafelków Twojego serwera, jeśli je ma.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Nie udało się wczytać ustawienia kafelków mapy.';

  @override
  String get tryAgain => 'Spróbuj ponownie';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Inny host serwera kafelków';

  @override
  String get tileServerHostWarningMessage =>
      'Host serwera kafelków różni się od hosta Twojego serwera Endurain. Kafelki będą ładowane z serwera zewnętrznego. Czy chcesz kontynuować?';

  @override
  String get savedSuccessfully => 'Ustawienia zostały zapisane';

  @override
  String get diagnostics => 'Diagnostyka';

  @override
  String get diagnosticsSubtitle => 'Lokalny kontekst awarii';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Polityka prywatności';

  @override
  String get privacyPolicySubtitle => 'Jak Endurain przetwarza Twoje dane';

  @override
  String get openLinkFailed => 'Nie można otworzyć linku';

  @override
  String get diagnosticsTitle => 'Diagnostyka';

  @override
  String get diagnosticsCollection => 'Zbieranie';

  @override
  String get diagnosticsEnable => 'Zbieraj dane diagnostyczne';

  @override
  String get diagnosticsEnableSubtitle =>
      'Przechowuj ostatnie zdarzenia i błędy aplikacji na tym urządzeniu';

  @override
  String get diagnosticsDisabled =>
      'Zbieranie danych diagnostycznych jest wyłączone. Włącz je, aby rozpocząć rejestrowanie zdarzeń i błędów aplikacji na tym urządzeniu.';

  @override
  String get diagnosticsEmpty =>
      'Nie przechwycono jeszcze żadnych danych diagnostycznych.';

  @override
  String get diagnosticsCopy => 'Kopiuj';

  @override
  String get diagnosticsCopied => 'Skopiowano diagnostykę';

  @override
  String get diagnosticsClear => 'Wyczyść';

  @override
  String get diagnosticsCleared => 'Wyczyszczono diagnostykę';

  @override
  String get diagnosticsSummary => 'Podsumowanie';

  @override
  String get diagnosticsLastUpdated => 'Ostatnia aktualizacja';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Zdarzenia: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Błędy: $count';
  }

  @override
  String get diagnosticsEvents => 'Zdarzenia';

  @override
  String get diagnosticsNoEvents => 'Nie przechwycono żadnych zdarzeń';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Zdarzenie: $event';
  }

  @override
  String get diagnosticsErrors => 'Błędy';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Błąd: $type';
  }

  @override
  String get diagnosticsActions => 'Akcje';

  @override
  String get diagnosticsRawReport => 'Nieprzetworzony raport';

  @override
  String get healthSyncSettingsTitle => 'Synchronizacja danych zdrowotnych';

  @override
  String get healthSyncSettingsSubtitle =>
      'Importuj treningi ze swojej platformy zdrowotnej';

  @override
  String get healthSyncScreenTitle => 'Synchronizacja danych zdrowotnych';

  @override
  String get healthAccessScreenTitle => 'Dostęp do danych zdrowotnych';

  @override
  String get healthAccessSettingsSubtitle =>
      'Zapisuj nagrania i importuj treningi';

  @override
  String get healthAccessSaveSection => 'Zapisywanie';

  @override
  String get healthAccessImportSection => 'Importowanie';

  @override
  String get healthAccessImportSignedOut =>
      'Zaloguj się na serwerze Endurain, aby importować treningi.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS nie informuje aplikacji, czy mogą odczytywać dane ze Zdrowia. Jeśli podczas importu brakuje treningów, sprawdź dostęp Endurain do odczytu w aplikacji Zdrowie.';

  @override
  String get healthAccessHowToChange => 'Jak zmienić dostęp';

  @override
  String get healthAccessHowToChangeIos =>
      'Otwórz aplikację Zdrowie, dotknij swojego zdjęcia profilowego, a następnie Aplikacje i usługi, i wybierz Endurain. Włącz to, co Endurain może udostępniać, aby zapisywać Twoje nagrania, oraz to, co może odczytywać, aby importować Twoje treningi.';

  @override
  String get healthAccessAllow => 'Zezwól na dostęp';

  @override
  String get healthAccessWorkouts => 'Treningi';

  @override
  String get healthAccessWorkoutRoutes => 'Trasy treningów';

  @override
  String get healthAccessHeartRate => 'Tętno';

  @override
  String get healthAccessDistance => 'Dystans';

  @override
  String get healthAccessEnergy => 'Spalona energia';

  @override
  String get healthAccessAllowed => 'Dozwolone';

  @override
  String get healthAccessNeedsAttention => 'Wymaga uwagi';

  @override
  String get healthAccessManagedBySystem => 'Zarządzane w ustawieniach systemu';

  @override
  String get healthAccessBlockedTitle => 'Zezwól na dostęp w Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect przestaje pytać po dwukrotnej odmowie dostępu. Otwórz Health Connect, aby pozwolić Endurain zapisywać i odczytywać treningi, trasy, dystans i tętno.';

  @override
  String get healthAccessOpenHealthConnect => 'Otwórz Health Connect';

  @override
  String get healthSyncAuthorize => 'Rozpocznij importowanie';

  @override
  String get healthSyncInstallProvider => 'Zainstaluj Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Do synchronizacji treningów wymagana jest aplikacja Health Connect. Zainstaluj, aby kontynuować.';

  @override
  String get healthSyncUnsupported =>
      'Synchronizacja danych zdrowotnych nie jest dostępna na tym urządzeniu.';

  @override
  String get healthSyncSelectAll => 'Zaznacz wszystko';

  @override
  String get healthSyncClearSelection => 'Wyczyść';

  @override
  String healthSyncImportSelected(int count) {
    return 'Importuj wybrane ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaimportowano $count treningu.',
      many: 'Zaimportowano $count treningów.',
      few: 'Zaimportowano $count treningi.',
      one: 'Zaimportowano $count trening.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Brak trasy GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Wymagany dostęp do trasy';

  @override
  String get healthSyncEmptyState =>
      'Nie znaleziono treningów w wybranym okresie.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Jeśli brakuje treningu, sprawdź w aplikacji Zdrowie, czy Endurain ma pozwolenie na odczyt treningów. iOS nie informuje Endurain, gdy ten dostęp jest wyłączony.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Niektórych treningów nie można zaimportować, dopóki nie zostanie przyznany dostęp do tras ćwiczeń. Otwórz Health Connect → Uprawnienia i zezwól aplikacji Endurain na dostęp do tras ćwiczeń.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Treningi na zewnątrz bez trasy GPS są przesyłane bez mapy. Jeśli aplikacja Zdrowie pokazuje trasę któregoś z nich, w aplikacji Zdrowie otwórz swój profil, a następnie Aplikacje i usługi, wybierz Endurain i włącz Trasy treningów.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Może brakować niektórych starszych treningów. Jeśli nie zezwolisz na „Dostęp do wcześniejszych danych”, Health Connect udostępnia tylko treningi od 30 dni przed pierwszym przyznaniem dostępu aplikacji Endurain.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Starsze treningi nie są wyświetlane, ponieważ Endurain może odczytywać tylko Twoją najnowszą historię w aplikacji Zdrowie. Aby je zaimportować, otwórz aplikację Zdrowie, dotknij swojego zdjęcia profilowego, a następnie Aplikacje i usługi, wybierz Endurain i pozwól mu odczytywać całą historię.';

  @override
  String get healthSyncReviewAccess => 'Sprawdź dostęp';

  @override
  String get healthSyncAutoSyncTitle => 'Importuj automatycznie';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Nowe treningi po otwarciu aplikacji i, jeśli to dozwolone, w tle.';

  @override
  String get healthSyncStopImporting => 'Zatrzymaj import';

  @override
  String get healthSyncStopImportingTitle => 'Zatrzymać import treningów?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automatyczny import zostanie wyłączony, a ten telefon zapomni, które treningi zaimportował dla tego serwera. Zaimportowane aktywności pozostaną w Twojej historii, a Endurain zachowa dostęp do danych zdrowotnych.';

  @override
  String get healthSyncBadgeNonImportable => 'Nie można zaimportować';

  @override
  String get healthSaveToggleLabel => 'Zapisuj nagrania';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Każdy trening nagrany na tym iPhonie jest dodawany do Apple Health wraz z trasą, dystansem i tętnem. Apple Watch sam zapisuje swoje treningi.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Każdy trening nagrany na tym telefonie lub na zegarku z Wear OS jest dodawany do Health Connect wraz z trasą, dystansem i tętnem.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain nie ma uprawnień do zapisywania treningów.';

  @override
  String get healthSyncViewAvailable => 'Dostępne';

  @override
  String get healthSyncViewImported => 'Zaimportowane';

  @override
  String get healthSyncDateRange => 'Okres treningów';

  @override
  String get healthSyncRange30Days => 'Ostatnie 30 dni';

  @override
  String get healthSyncRange3Months => 'Ostatnie 3 miesiące';

  @override
  String get healthSyncRange6Months => 'Ostatnie 6 miesięcy';

  @override
  String get healthSyncRangeYear => 'Ostatni rok';

  @override
  String get healthSyncRangeAll => 'Cała historia';

  @override
  String get healthSyncRangeCustom => 'Własny okres';

  @override
  String get healthSyncImportedEmpty =>
      'Brak zaimportowanych treningów dla tego połączenia.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Zaimportowano: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Przywróć';

  @override
  String get healthTab => 'Zdrowie';

  @override
  String get healthGroupRecovery => 'Regeneracja';

  @override
  String get healthGroupBody => 'Ciało';

  @override
  String get healthGroupHabits => 'Codzienne nawyki';

  @override
  String get healthMetricSleep => 'Sen';

  @override
  String get healthMetricRestingHeartRate => 'Tętno spoczynkowe';

  @override
  String get healthMetricOvernightHrv => 'Nocne HRV';

  @override
  String get healthMetricSkinTemperature => 'Temperatura skóry';

  @override
  String get healthMetricWeight => 'Waga';

  @override
  String get healthMetricSteps => 'Kroki';

  @override
  String get healthMetricWater => 'Woda';

  @override
  String get healthMetricFasting => 'Post';

  @override
  String get healthMetricBowelMovements => 'Wypróżnienia';

  @override
  String get healthFromBaseline => 'Względem Twojej normy';

  @override
  String get healthNoDataToday => 'Brak danych z dzisiaj';

  @override
  String get healthNoDataYet => 'Brak danych';

  @override
  String healthTarget(String value) {
    return 'Cel: $value';
  }

  @override
  String get healthNoTarget => 'Brak celu';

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
  String get healthToday => 'Dzisiaj';

  @override
  String get healthYesterday => 'Wczoraj';

  @override
  String healthCountToday(String count) {
    return 'Dzisiaj: $count';
  }

  @override
  String get healthLastFast => 'Ostatni post';

  @override
  String get healthNotFasting => 'Bez postu';

  @override
  String get healthRangeWeek => '7 dni';

  @override
  String get healthRangeMonth => '30 dni';

  @override
  String get healthRangeQuarter => '90 dni';

  @override
  String get healthRangeYear => 'Rok';

  @override
  String get healthRangeAll => 'Całość';

  @override
  String healthAveragePerDay(String period) {
    return 'Średnio na dzień, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Średnia, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Ostatni pomiar, $day';
  }

  @override
  String get healthBestDay => 'Najlepszy dzień';

  @override
  String get healthBestWeek => 'Najlepszy tydzień';

  @override
  String get healthBestMonth => 'Najlepszy miesiąc';

  @override
  String get healthLongestNight => 'Najdłuższa noc';

  @override
  String get healthLowest => 'Minimum';

  @override
  String get healthHighest => 'Maksimum';

  @override
  String get healthDaysOnTarget => 'Dni z osiągniętym celem';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count z $total';
  }

  @override
  String get healthWeightChange => 'Zmiana';

  @override
  String get healthBodyFat => 'Tkanka tłuszczowa';

  @override
  String get healthDays => 'Dni';

  @override
  String get healthNights => 'Noce';

  @override
  String get healthEntries => 'Wpisy';

  @override
  String get healthFasts => 'Posty';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dodatkowego źródła',
      many: '$count dodatkowych źródeł',
      few: '$count dodatkowe źródła',
      one: '$count dodatkowe źródło',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Wpisane w Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin przez $app';
  }

  @override
  String get healthSourceUnnamed => 'Źródło bez nazwy';

  @override
  String get healthWeeklyAverages =>
      'Każdy punkt to przeciętny dzień jednego tygodnia.';

  @override
  String get healthMonthlyAverages =>
      'Każdy punkt to przeciętny dzień jednego miesiąca.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Twój serwer pokazuje dane o zdrowiu z ostatnich $count dnia.',
      many: 'Twój serwer pokazuje dane o zdrowiu z ostatnich $count dni.',
      few: 'Twój serwer pokazuje dane o zdrowiu z ostatnich $count dni.',
      one: 'Twój serwer pokazuje dane o zdrowiu z ostatniego $count dnia.',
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
    return '$metric, $period. Średnia $average, minimum $lowest, maksimum $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, ostatni trend';
  }

  @override
  String get healthNoRecords => 'Brak wpisów w tym okresie';

  @override
  String get healthGuestTitle => 'Twoje dane o zdrowiu w jednym miejscu';

  @override
  String get healthGuestMessage =>
      'Zaloguj się na serwerze Endurain, aby zobaczyć swój sen, wagę, kroki i nie tylko.';

  @override
  String get healthServerTooOldTitle => 'Zaktualizuj serwer';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Twoje dane o zdrowiu pojawią się tutaj po aktualizacji serwera. Działa na nim Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Brak danych o zdrowiu';

  @override
  String get healthLoadFailedTitle => 'Nie udało się wczytać danych o zdrowiu';

  @override
  String get healthRefreshFailed =>
      'Nie udało się odświeżyć. Widoczne są wcześniejsze wartości.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Sen od $start do $end';
  }

  @override
  String get healthAsleep => 'Sen';

  @override
  String healthSleepScore(String score) {
    return 'Wynik: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Wynik: $score, obliczony przez Endurain';
  }

  @override
  String get healthStageAwake => 'Czuwanie';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Lekki';

  @override
  String get healthStageDeep => 'Głęboki';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count raza',
      many: '$count razy',
      few: '$count razy',
      one: '$count raz',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Fazy snu od $start do $end';
  }

  @override
  String get healthDuringTheNight => 'W ciągu nocy';

  @override
  String get healthHeartRate => 'Tętno';

  @override
  String get healthBloodOxygen => 'Natlenienie krwi';

  @override
  String get healthBreathing => 'Oddech';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return 'Od $low do $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Minimum: $value';
  }

  @override
  String get healthHrvBalanced => 'Zrównoważone';

  @override
  String get healthHrvUnbalanced => 'Niezrównoważone';

  @override
  String get healthHrvLow => 'Niskie';

  @override
  String get healthHrvPoor => 'Słabe';

  @override
  String get healthFastInProgress => 'Post w toku';

  @override
  String healthFastStarted(String time) {
    return 'Rozpoczęto: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Osiągnięcie celu: $time';
  }

  @override
  String get healthFastTargetReached => 'Cel osiągnięty';

  @override
  String get healthFastTotal => 'Posty';

  @override
  String get healthFastStreak => 'Aktualna seria';

  @override
  String get healthFastLongestStreak => 'Najdłuższa seria';

  @override
  String get healthFastAverage => 'Średni czas trwania';

  @override
  String get healthFastTime => 'Łączny czas';

  @override
  String get healthFastCompletion => 'Ukończone';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia',
      many: '$count dni',
      few: '$count dni',
      one: '$count dzień',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Jeden posiłek dziennie';

  @override
  String get healthFastCustom => 'Niestandardowy';

  @override
  String get healthFastStatusInProgress => 'W toku';

  @override
  String get healthFastStatusCompleted => 'Ukończony';

  @override
  String get healthFastStatusBroken => 'Przerwany';

  @override
  String get healthFastStatusCancelled => 'Anulowany';

  @override
  String get healthFastsEmpty => 'Brak postów';

  @override
  String healthBristolType(String type) {
    return 'Typ $type w skali bristolskiej';
  }

  @override
  String get healthStoolBrown => 'Brązowy';

  @override
  String get healthStoolDarkBrown => 'Ciemnobrązowy';

  @override
  String get healthStoolLightBrown => 'Jasnobrązowy';

  @override
  String get healthStoolYellow => 'Żółty';

  @override
  String get healthStoolGreen => 'Zielony';

  @override
  String get healthStoolBlack => 'Czarny';

  @override
  String get healthStoolRed => 'Czerwony';

  @override
  String get healthStoolWhite => 'Biały';

  @override
  String healthWaterOwnNow(String value) {
    return 'Do tej pory: $value';
  }

  @override
  String get healthAddComposition => 'Dodaj skład ciała';

  @override
  String get healthAddStages => 'Dodaj fazy snu';

  @override
  String get healthEnterTotal => 'Wpisz sumę';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Ten czas jeszcze nie nadszedł.';

  @override
  String get healthWaterTotal => 'Suma z całego dnia';

  @override
  String get healthFastLength => 'Czas trwania';

  @override
  String get healthOrderUnsavedTitle => 'Odrzucić nową kolejność?';

  @override
  String get healthOrderUnsavedMessage => 'Nie została jeszcze zapisana.';

  @override
  String get healthLogTitle => 'Co chcesz zapisać?';

  @override
  String get healthLogEntry => 'Dodaj wpis';

  @override
  String healthLogMetric(String metric) {
    return 'Zapisz: $metric';
  }

  @override
  String get healthEditEntry => 'Edytuj wpis';

  @override
  String get healthDeleteEntry => 'Usuń wpis';

  @override
  String get healthDeleteTitle => 'Usunąć ten wpis?';

  @override
  String get healthDeleteMessage =>
      'Wpis zostanie usunięty z Twojego serwera. Tej operacji nie można cofnąć.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Wpis zostanie usunięty z Twojego serwera, ale nie ze źródła „$source”. Tej operacji nie można cofnąć.';
  }

  @override
  String get healthDelete => 'Usuń';

  @override
  String get healthDay => 'Dzień';

  @override
  String get healthWokeUpOn => 'Dzień pobudki';

  @override
  String get healthEmptyMessage =>
      'Dodaj pierwszy wpis lub zaimportuj to, co już jest w Twoim telefonie.';

  @override
  String healthSaveValue(String value) {
    return 'Zapisz $value';
  }

  @override
  String get healthFieldRequired => 'Wpisz wartość.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Wpisz wartość od $lowest do $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Zostanie zapisane jako Twój własny wpis. Endurain użyje go wtedy zamiast źródła „$source”, chyba że ustawisz źródło „$source” jako pierwsze w kolejności źródeł.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Do tej pory: $value, źródło: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Woda w organizmie';

  @override
  String get healthMuscleMass => 'Masa mięśniowa';

  @override
  String get healthBoneMass => 'Masa kostna';

  @override
  String get healthFellAsleep => 'Zaśnięcie';

  @override
  String get healthWokeUp => 'Pobudka';

  @override
  String get healthTimeAsleep => 'Czas snu';

  @override
  String get healthHours => 'Godziny';

  @override
  String get healthMinutes => 'Minuty';

  @override
  String get healthSleepTooLong => 'To więcej, niż trwała noc.';

  @override
  String get healthStagesTooLong =>
      'Sen głęboki, lekki i REM trwają łącznie dłużej niż czas snu.';

  @override
  String get healthNotSet => 'Nie ustawiono';

  @override
  String get healthDateTime => 'Data i godzina';

  @override
  String get healthStoolType => 'Typ stolca w skali bristolskiej';

  @override
  String get healthBristol1 => '1. Oddzielne twarde grudki';

  @override
  String get healthBristol2 => '2. Kształt kiełbasy, grudkowaty';

  @override
  String get healthBristol3 => '3. Kształt kiełbasy z pęknięciami';

  @override
  String get healthBristol4 => '4. Kształt kiełbasy, gładki i miękki';

  @override
  String get healthBristol5 => '5. Miękkie kawałki o wyraźnych brzegach';

  @override
  String get healthBristol6 => '6. Papkowaty, o postrzępionych brzegach';

  @override
  String get healthBristol7 => '7. Płynny';

  @override
  String get healthStoolColor => 'Kolor';

  @override
  String get healthNotes => 'Notatki';

  @override
  String get healthStartFast => 'Rozpocznij post';

  @override
  String get healthEditFast => 'Edytuj post';

  @override
  String get healthFastType => 'Rodzaj postu';

  @override
  String get healthFastStart => 'Początek';

  @override
  String get healthFastEnd => 'Koniec';

  @override
  String get healthFastResult => 'Wynik';

  @override
  String get healthFastEndBeforeStart =>
      'Koniec musi być później niż początek.';

  @override
  String get healthCompleteFast => 'Ukończ post';

  @override
  String get healthBreakFast => 'Zakończ wcześniej';

  @override
  String get healthBreakFastTitle => 'Zakończyć ten post wcześniej?';

  @override
  String get healthBreakFastMessage =>
      'Post zakończy się teraz i zostanie zapisany jako przerwany.';

  @override
  String get healthCancelFast => 'Anuluj post';

  @override
  String get healthCancelFastTitle => 'Anulować ten post?';

  @override
  String get healthCancelFastMessage =>
      'Post zakończy się teraz i zostanie zapisany jako anulowany.';

  @override
  String get healthKeepFasting => 'Kontynuuj post';

  @override
  String get healthSetTarget => 'Ustaw cel';

  @override
  String healthTargetTitle(String metric) {
    return 'Cel: $metric';
  }

  @override
  String get healthTargetPerDay => 'Dziennie';

  @override
  String get healthTargetHint => 'Pozostaw puste, aby nie mieć celu.';

  @override
  String get healthUsed => 'Używana';

  @override
  String get healthDaySourcesNote =>
      'Endurain używa pierwszego źródła w Twojej kolejności, które ma wartość.';

  @override
  String get healthChangeOrder => 'Zmień kolejność źródeł';

  @override
  String get healthSources => 'Źródła';

  @override
  String get healthSourcesSubtitle =>
      'Skąd pochodzą Twoje dane i co jest używane w pierwszej kolejności';

  @override
  String get healthSourcesOrderNote =>
      'Gdy dzień ma kilka wartości, używane jest pierwsze źródło z tej listy, które ma wartość. Dotyczy to również minionych dni.';

  @override
  String get healthSaveOrder => 'Zapisz kolejność';

  @override
  String get healthOrderSaved => 'Zapisano kolejność.';

  @override
  String get healthYourSources => 'Twoje źródła';

  @override
  String healthSourceSince(String date) {
    return 'Od $date';
  }

  @override
  String get healthRenameSource => 'Zmień nazwę źródła';

  @override
  String get healthSourceName => 'Nazwa';

  @override
  String get healthSourceNameHint =>
      'Pozostaw puste, aby używać nazwy samej aplikacji.';

  @override
  String get sensorsTitle => 'Czujniki';

  @override
  String get sensorsSettingsSubtitle =>
      'Monitory tętna i inne czujniki zewnętrzne';

  @override
  String get sensorsHeartRateSection => 'Tętno';

  @override
  String get sensorsHeartRateHelp =>
      'Sparuj monitor tętna Bluetooth, aby widzieć swoje tętno na żywo.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth jest wyłączony. Włącz go, aby połączyć czujnik.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Zezwól na dostęp do Bluetooth, aby połączyć czujnik.';

  @override
  String get sensorsBluetoothUnsupported =>
      'To urządzenie nie obsługuje Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Szukaj czujników';

  @override
  String get sensorsScanning => 'Szukanie…';

  @override
  String get sensorsStopScan => 'Zatrzymaj';

  @override
  String get sensorsNoDevices =>
      'Nie znaleziono jeszcze żadnych czujników tętna.';

  @override
  String get sensorsAvailableSection => 'Dostępne czujniki';

  @override
  String get sensorsSavedSection => 'Zapisany czujnik';

  @override
  String get sensorsConnect => 'Połącz';

  @override
  String get sensorsConnecting => 'Łączenie…';

  @override
  String get sensorsConnected => 'Połączono';

  @override
  String get sensorsDisconnect => 'Rozłącz';

  @override
  String get sensorsForget => 'Zapomnij';

  @override
  String get sensorsConnectionFailed =>
      'Nie udało się połączyć. Spróbuj ponownie.';

  @override
  String get sensorsPermissionRequired =>
      'Do znalezienia czujników wymagane jest uprawnienie Bluetooth.';

  @override
  String get sensorsUnknownDevice => 'Nieznany czujnik';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Moc';

  @override
  String get sensorsPowerHelp =>
      'Sparuj miernik mocy Bluetooth, aby widzieć swoją moc na żywo.';

  @override
  String get sensorsNoPowerDevices =>
      'Nie znaleziono jeszcze żadnych mierników mocy.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Kadencja';

  @override
  String get sensorsCadenceHelp =>
      'Sparuj czujnik kadencji Bluetooth, aby widzieć swoją kadencję na żywo.';

  @override
  String get sensorsNoCadenceDevices =>
      'Nie znaleziono jeszcze żadnych czujników kadencji.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Zdalne raportowanie awarii';

  @override
  String get diagnosticsRemoteEnable => 'Wysyłaj raporty o awariach';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Wysyłaj raporty o awariach i błędach na serwer diagnostyczny. Jest to niezależne od lokalnej diagnostyki; możesz włączyć oba, jedno lub żadne.';

  @override
  String get diagnosticsRemoteActive => 'Raporty o awariach są wysyłane';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Zdalne raportowanie awarii nie jest dostępne w tej wersji.';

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
    return '$hours godz. $minutes min';
  }

  @override
  String durationHours(String hours) {
    return '$hours godz.';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes min';
  }

  @override
  String get unitsTitle => 'Jednostki';

  @override
  String get unitsSubtitle =>
      'Jednostki odległości, prędkości, wysokości i wagi';

  @override
  String get unitsSystemDefault => 'Zgodnie z regionem urządzenia';

  @override
  String get unitsMetric => 'Metryczne (km, kg)';

  @override
  String get unitsImperial => 'Imperialne (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Serwer próbował przekierować na niezabezpieczone połączenie. Żądanie zostało zablokowane, aby chronić Twoje dane logowania.';

  @override
  String get errorTooManyRedirects =>
      'Serwer przekierowywał zbyt wiele razy. Sprawdź adres serwera.';

  @override
  String get audioAnnouncementsTitle => 'Komunikaty głosowe';

  @override
  String get audioAnnouncementsSubtitle =>
      'Głosowe aktualizacje dystansu, czasu, tempa lub prędkości';

  @override
  String get audioAnnouncementsMasterSwitch => 'Ogłaszaj postęp aktywności';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Odczytuje na głos dystans, czas, tempo lub prędkość podczas nagrywania';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Przycisz inne dźwięki podczas mówienia';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Tymczasowo zmniejsza głośność innych dźwięków podczas każdego komunikatu';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Ogłaszaj podczas tych aktywności';

  @override
  String get audioAnnouncementsByDistance => 'Dystans';

  @override
  String get audioAnnouncementsByTime => 'Czas';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Co $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Co $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Zmniejsz interwał';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Zwiększ interwał';

  @override
  String get audioAnnouncementsPreview => 'Odtwórz przykład';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Podgląd komunikatu jest niedostępny na tym urządzeniu';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Zmiany zostaną zastosowane przy następnym nagraniu.';

  @override
  String get recordingViewStats => 'Statystyki';

  @override
  String get activitySplitCurrent => 'Bieżący odcinek';

  @override
  String get activitySplitLast => 'Ostatni odcinek';

  @override
  String get activityLap => 'Okrążenie';

  @override
  String activityLapNumber(int number) {
    return 'Okrążenie $number';
  }

  @override
  String get activityLapLast => 'Ostatnie okrążenie';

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
  String get activityLapsHeading => 'Okrążenia';

  @override
  String get recordingScreenSettingsTitle => 'Ekran nagrywania';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Co pokazuje nagranie po uruchomieniu';

  @override
  String get recordingScreenSettingsDescription =>
      'Wybierz widok, od którego zaczyna się nowe nagranie. W każdej chwili możesz przełączać się między statystykami a mapą; przełączenie nie zmienia tego ustawienia.';

  @override
  String get splitSettingsTitle => 'Odcinki';

  @override
  String get splitSettingsSubtitle => 'Długość odcinka dla każdej aktywności';

  @override
  String get splitSettingsDescription =>
      'Odcinki są pokazywane podczas nagrywania, a komunikaty głosowe odczytywane na końcu każdego odcinka.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Ulubione aktywności';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Aktywności wyświetlane jako pierwsze';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Te cztery aktywności są wyświetlane jako pierwsze, gdy wybierasz aktywność, w aplikacji i na zegarku. Pozostałe znajdziesz w sekcji Więcej aktywności.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Ulubiona $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Komunikaty są odczytywane na końcu każdego odcinka. Ustaw jego długość w sekcji Odcinki.';

  @override
  String get recordingViewMap => 'Mapa';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Dystans $distance. Czas $duration. Okrążenie: $lapMetric. Łącznie: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Brak tempa';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value na kilometr';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value na milę';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Okrążenie $lap. Czas $duration. Dystans $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Zaloguj się ponownie, aby zaimportować swoje dane zdrowotne.';

  @override
  String get errorHealthDataImportFailed =>
      'Nie można zaimportować Twoich danych zdrowotnych. Spróbuj ponownie.';

  @override
  String get errorHealthDataRefused => 'Serwer nie przyjął tej wartości.';

  @override
  String get errorHealthDataSourceLimit =>
      'Na Twoim koncie są już dane zdrowotne z tylu aplikacji, ile maksymalnie przyjmuje serwer. Nie można zaimportować danych z nowej aplikacji.';

  @override
  String get healthDataTitle => 'Codzienne dane zdrowotne';

  @override
  String get healthDataSettingsSubtitle => 'Importuj kroki, sen, wagę i wodę';

  @override
  String healthDataSetupIntro(String store) {
    return 'Wybierz, co Endurain może odczytywać z $store i wysyłać na Twój serwer. Nic nie zostanie wysłane, dopóki nie rozpoczniesz importu lub nie włączysz automatycznego importu.';
  }

  @override
  String get healthDataTotalPerDay => 'Suma z każdego dnia';

  @override
  String get healthDataSleepAndRecovery => 'Sen i regeneracja';

  @override
  String get healthDataSleepDescription =>
      'Fazy, tętno, tętno spoczynkowe, HRV, natlenienie krwi, oddech i temperatura skóry w nocy';

  @override
  String get healthDataWeightDescription =>
      'Wraz z tkanką tłuszczową, jeśli ją zmierzono';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Wraz z tkanką tłuszczową i wodą w organizmie, jeśli je zmierzono';

  @override
  String get healthDataHowFarBack => 'Jak daleko wstecz';

  @override
  String get healthDataRange90Days => 'Ostatnie 90 dni';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Wysyłane na $server. Endurain nigdy nie zmienia tutaj Twoich danych w $store.';
  }

  @override
  String get healthDataContinue => 'Dalej';

  @override
  String get healthDataAutoSubtitle =>
      'Po otwarciu aplikacji i, jeśli to dozwolone, w tle';

  @override
  String get healthDataWhatToImport => 'Co importować';

  @override
  String get healthDataNothingSelected => 'Nic nie wybrano';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dnia z krokami',
      many: 'Dni z krokami',
      few: 'Dni z krokami',
      one: 'Dzień z krokami',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nocy snu',
      many: 'Nocy snu',
      few: 'Noce snu',
      one: 'Noc snu',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pomiaru wagi',
      many: 'Pomiarów wagi',
      few: 'Pomiary wagi',
      one: 'Pomiar wagi',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dnia z wodą',
      many: 'Dni z wodą',
      few: 'Dni z wodą',
      one: 'Dzień z wodą',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Jeszcze niezaimportowane';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted kroku',
      many: '$formatted kroków',
      few: '$formatted kroki',
      one: '$formatted krok',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return 'Sen: $duration';
  }

  @override
  String healthDataWaterValue(String volume) {
    return 'Woda: $volume';
  }

  @override
  String get healthDataImport => 'Importuj';

  @override
  String healthDataImportFrom(String store) {
    return 'Importuj z $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importuj $count dnia',
      many: 'Importuj $count dni',
      few: 'Importuj $count dni',
      one: 'Importuj $count dzień',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importowanie dni: $done z $total';
  }

  @override
  String get healthDataStop => 'Zatrzymaj';

  @override
  String get healthDataStopping => 'Zatrzymywanie…';

  @override
  String get healthDataUpToDate => 'Wszystko aktualne';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Ostatni import: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Ostatni import nie został ukończony';

  @override
  String get healthDataNoneFound =>
      'Nie znaleziono danych zdrowotnych z tych dni.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Dostęp Endurain może być wyłączony. iOS nie informuje o tym aplikacji.';

  @override
  String get healthDataHowToChangeIos =>
      'Otwórz aplikację Zdrowie, dotknij swojego zdjęcia profilowego, a następnie Aplikacje i usługi, i wybierz Endurain. Włącz dane, które chcesz importować.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Brak zezwolenia w Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect udostępnia starsze dni tylko wtedy, gdy zezwolisz na „Dostęp do wcześniejszych danych”.';

  @override
  String get healthDataHistoryLimitIos =>
      'Starsze dni nie są wyświetlane, ponieważ Endurain może odczytywać tylko Twoją najnowszą historię w aplikacji Zdrowie. Aby je zaimportować, otwórz aplikację Zdrowie, dotknij swojego zdjęcia profilowego, a następnie Aplikacje i usługi, wybierz Endurain i pozwól mu odczytywać całą historię.';

  @override
  String healthDataServerLimit(String date) {
    return 'Twój serwer przyjmuje dane zdrowotne od $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Dni od $date. Import obejmuje cały okres.';
  }

  @override
  String get healthDataImportedEmpty => 'Nic jeszcze nie zaimportowano.';

  @override
  String get healthDataInstallDescription =>
      'Do importowania danych zdrowotnych wymagana jest aplikacja Health Connect. Zainstaluj ją lub zaktualizuj, aby kontynuować.';

  @override
  String get healthDataSignInTitle => 'Zaloguj się ponownie, aby importować';

  @override
  String get healthDataSignInMessage =>
      'Twój serwer musi wiedzieć, która aplikacja wysyła te dane. Twoje logowanie nastąpiło, zanim Endurain zaczął to przekazywać.';

  @override
  String get healthDataSignInKeepsData =>
      'Twoje nagrania i ustawienia pozostaną na tym telefonie.';

  @override
  String get healthDataSignInButton => 'Zaloguj się ponownie';

  @override
  String healthDataFromTo(String from, String to) {
    return 'Od $from do $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Zmiana temperatury skóry';
}
