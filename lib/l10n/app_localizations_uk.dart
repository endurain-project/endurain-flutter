// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get error => 'Помилка';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Скасувати';

  @override
  String get save => 'Зберегти';

  @override
  String get back => 'Назад';

  @override
  String get requiredField => 'Це поле обов\'язкове';

  @override
  String get invalidUrl => 'Введіть дійсний URL';

  @override
  String get errorActivityUploadFailed => 'Не вдалося завантажити активність';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Не вдалося завантажити активність: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Формат файлу не підтримується';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Файл пошкоджено або його не вдалося прочитати';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'У файлі не знайдено активностей';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Під час імпорту активності сталася помилка. Спробуйте ще раз.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Постачальник активностей зараз недоступний. Спробуйте пізніше.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Завантаження активностей ще не налаштовано';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Не вдалося видалити тимчасовий файл активності';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Не вдалося підготувати файл для завантаження активності';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Не вдалося знайти цю локальну активність';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Не вдалося видалити локальну активність';

  @override
  String get errorLocalDataDeleteFailed =>
      'Вихід виконано, але деякі локальні дані не вдалося видалити';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Завершіть або скасуйте поточний запис, перш ніж видаляти локальні дані';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Ці дані збережено новішою версією Endurain. Оновіть застосунок, щоб відкрити їх.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Цей обліковий запис уже видаляється';

  @override
  String get errorAccountDeletionFailed =>
      'Не вдалося видалити обліковий запис. Спробуйте ще раз';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Ви єдиний адміністратор цього сервера. Призначте адміністратором іншого користувача, перш ніж видаляти свій обліковий запис';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Не вдалося завантажити дані вашого облікового запису. Спробуйте ще раз';

  @override
  String get errorAccountDeletionStepUpFailed => 'Пароль або код неправильний';

  @override
  String get errorActivityLocalGpxMissing =>
      'Локальний файл активності недоступний';

  @override
  String get errorActivityLocalLoadFailed =>
      'Не вдалося завантажити локальні активності';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Не вдалося зберегти цю активність';

  @override
  String get errorActivityLocalSaveFailed =>
      'Не вдалося зберегти активність локально';

  @override
  String get errorFetchProvidersFailed =>
      'Не вдалося завантажити постачальників входу';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Не вдалося завантажити постачальників входу: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Не вдалося завантажити налаштування сервера';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Не вдалося завантажити налаштування сервера: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Не вдалося конвертувати тренування у файл активності';

  @override
  String get errorHealthImportFailed => 'Не вдалося імпортувати тренування';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Не вдалося імпортувати тренування: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'У доступі до даних про здоров’я відмовлено';

  @override
  String get errorHealthUnavailable =>
      'Дані про здоров’я недоступні на цьому пристрої';

  @override
  String get errorHealthReadFailed =>
      'Не вдалося прочитати дані про стан здоров\'я';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Не вдалося завантажити ваші дані про здоров’я. Спробуйте ще раз.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Не вдалося зберегти зміну. Спробуйте ще раз.';

  @override
  String get errorHealthEntryChanged =>
      'Тим часом це було змінено в іншому місці. Перевірте та збережіть ще раз.';

  @override
  String get errorHealthEntryExists =>
      'У вас уже є власний запис за цей день. Збережіть ще раз, щоб змінити його.';

  @override
  String get errorHealthEntryInvalid =>
      'Сервер не прийняв ці значення. Перевірте їх і спробуйте ще раз.';

  @override
  String get errorHealthFastOverlaps =>
      'Це голодування перетинається з іншим або інше голодування ще триває.';

  @override
  String get errorHealthSaveFailed =>
      'Не вдалося зберегти тренування в даних про здоров\'я';

  @override
  String get errorLoginError => 'Не вдалося увійти';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Не вдалося увійти: $details';
  }

  @override
  String get errorLoginFailed => 'Помилка входу';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Помилка входу: $details';
  }

  @override
  String get errorMfaVerificationError => 'Не вдалося перевірити код MFA';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Не вдалося перевірити код MFA: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Помилка перевірки MFA';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Помилка перевірки MFA: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Сервер не повернув ідентифікатор сеансу';

  @override
  String get errorMfaSessionMissing => 'Сеанс входу втрачено. Увійдіть знову.';

  @override
  String get errorSsoCallbackFailed =>
      'Не вдалося завершити єдиний вхід (SSO). Спробуйте ще раз.';

  @override
  String get errorNotAuthenticated => 'Ви не ввійшли';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Верифікатор входу не знайдено. Почніть вхід знову.';

  @override
  String get errorServerUrlNotConfigured => 'URL сервера не налаштовано';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Цей сервер потребує безпечного (HTTPS) з\'єднання';

  @override
  String get errorSessionExpired => 'Ваш сеанс завершився. Увійдіть знову.';

  @override
  String get errorSsoTokenExchangeError =>
      'Не вдалося завершити вхід через SSO';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Не вдалося завершити вхід через SSO: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Помилка обміну токенів';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Помилка обміну токенів: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Час очікування запиту вичерпано. Перевірте з\'єднання й повторіть спробу.';

  @override
  String get errorNetworkUnavailable =>
      'Не вдалося зв\'язатися із сервером. Перевірте з\'єднання й адресу сервера';

  @override
  String get errorSecureConnectionFailed =>
      'Не вдалося встановити захищене з\'єднання із сервером. Перевірте, чи його сертифікат дійсний і довірений на цьому пристрої, а також чи правильні дата й час пристрою.';

  @override
  String get errorServerUpgradeInProgress =>
      'Сервер оновлюється. Спробуйте ще раз пізніше.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'На цьому сервері працює старіша версія Endurain. Застосунку потрібен Endurain $minimumVersion або новіший.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Не вдалося видалити з безпечного сховища. Сховище пристрою може бути недоступним.';

  @override
  String get errorSecureStorageReadFailed =>
      'Не вдалося прочитати з безпечного сховища. Сховище пристрою може бути недоступним.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Не вдалося записати в безпечне сховище. Сховище пристрою може бути недоступним.';

  @override
  String get errorSettingSaveFailed => 'Не вдалося зберегти це налаштування';

  @override
  String get errorUnexpectedResponseFormat =>
      'Сервер повернув неочікувану відповідь';

  @override
  String get errorUnsupportedHttpMethod => 'Непідтримуваний метод HTTP';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Непідтримуваний метод HTTP: $details';
  }

  @override
  String get errorSignUpFailed => 'Не вдалося створити обліковий запис';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Не вдалося створити обліковий запис: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Не вдалося повторно надіслати лист підтвердження. Спробуйте пізніше.';

  @override
  String get errorSignUpUsernameTaken => 'Це ім\'я користувача вже зайняте';

  @override
  String get errorSignUpDisabled =>
      'Цей сервер не приймає нові облікові записи';

  @override
  String get errorSignUpStepUnsupported =>
      'Сервер відповів на реєстрацію кроком, який ця версія застосунку не підтримує. Оновіть застосунок і спробуйте ще раз.';

  @override
  String get errorLoginInvalidCredentials =>
      'Неправильне ім\'я користувача або пароль. Якщо ви нещодавно зареєструвалися, ваш обліковий запис, можливо, ще очікує підтвердження пошти або схвалення адміністратора.';

  @override
  String get loginTitle => 'Вхід';

  @override
  String get login => 'Увійти';

  @override
  String get logout => 'Вийти';

  @override
  String get logoutConfirmTitle => 'Вийти';

  @override
  String get logoutConfirmMessage => 'Ви впевнені, що хочете вийти?';

  @override
  String get legacyDataTitle => 'Активності до оновлення сервера';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'На цьому пристрої є активності, збережені для облікового запису на цьому сервері ще до його оновлення. Вони ваші, $username? Якщо так, ті, що ще очікують, буде завантажено до вашого облікового запису.';
  }

  @override
  String get legacyDataMessage =>
      'На цьому пристрої є активності, збережені для облікового запису на цьому сервері ще до його оновлення. Вони належать обліковому запису, у який ви щойно увійшли? Якщо так, ті, що ще очікують, буде завантажено до нього.';

  @override
  String get legacyDataConfirm => 'Вони мої';

  @override
  String get legacyDataDecline => 'Не мої';

  @override
  String get errorActivityUploadLimit =>
      'На сервері виконується забагато ваших завантажень. Застосунок спробує знову пізніше.';

  @override
  String get errorPasswordChangeFailed => 'Не вдалося змінити пароль';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Не вдалося змінити пароль: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Сервер запросив крок входу, який ця версія застосунку не підтримує. Оновіть застосунок і спробуйте знову.';

  @override
  String get errorSsoEmailMissing =>
      'Ваш постачальник ідентичності не надав адресу електронної пошти, потрібну для створення облікового запису.';

  @override
  String get errorSsoEmailUnverified =>
      'Ваш постачальник ідентичності не підтвердив вашу адресу електронної пошти. Підтвердьте її там і спробуйте знову.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Жоден обліковий запис не відповідає цьому входу, а цей сервер не створює облікові записи автоматично. Зверніться до адміністратора.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Цю адресу електронної пошти вже використовує обліковий запис, але цей постачальник не може в нього увійти. Увійдіть іншим способом або зверніться до адміністратора.';

  @override
  String get errorSsoApprovalPending =>
      'Ваш обліковий запис очікує схвалення адміністратора.';

  @override
  String get errorSsoAccountDisabled =>
      'Цей обліковий запис вимкнено. Зверніться до адміністратора.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Цей сервер не дозволяє єдиний вхід із цього застосунку. Попросіть адміністратора додати com.endurain.endurain:/auth/sso/callback до ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Ваш адміністратор вимагає двоетапної перевірки. Налаштуйте її у вебзастосунку Endurain і спробуйте знову.';

  @override
  String get errorActivityFileTooLarge =>
      'Файл активності завеликий для цього сервера';

  @override
  String get errorActivityUnsupportedFileType =>
      'Цей сервер не приймає такий тип файлу активності';

  @override
  String get errorTooManyRequests =>
      'Забагато спроб. Зачекайте трохи й спробуйте знову.';

  @override
  String get passwordChangeTitle => 'Виберіть новий пароль';

  @override
  String get passwordChangeMessage =>
      'Адміністратор установив ваш пароль. Виберіть новий, щоб завершити вхід.';

  @override
  String get newPassword => 'Новий пароль';

  @override
  String get confirmNewPassword => 'Підтвердьте новий пароль';

  @override
  String get passwordsDoNotMatch => 'Паролі не збігаються';

  @override
  String get changePassword => 'Змінити пароль';

  @override
  String get logoutServerFailedWarning =>
      'Не вдалося вийти із сервера, але вихід виконано локально';

  @override
  String get logoutAndDeleteLocalData => 'Вийти та видалити локальні дані';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Активності, маршрути, імпортовані дані про здоров\'я та сеанси з годинника, збережені на цьому пристрої, буде видалено, зокрема активності, які ще не вивантажено. Цю дію неможливо скасувати.';

  @override
  String get deleteAccount => 'Видалити обліковий запис';

  @override
  String get deleteAccountWarning =>
      'Це назавжди видаляє ваш обліковий запис Endurain і все, що сервер зберігає про нього: активності, дані про здоров’я, спорядження та налаштування. Активності та імпорт даних про здоров’я, збережені на цьому пристрої, також видаляються.';

  @override
  String get deleteAccountInWebApp =>
      'Ваш обліковий запис входить через провайдера ідентифікації, тому видалення підтверджується повторним входом у вебзастосунку Endurain. Відкрийте вебзастосунок і видаліть обліковий запис у його налаштуваннях безпеки. Потім скористайтеся тут пунктом «Вийти та видалити локальні дані», щоб прибрати те, що зберігає цей пристрій.';

  @override
  String get deleteAccountOpenWebApp => 'Відкрити вебзастосунок';

  @override
  String get deleteAccountConfirmTitle => 'Видалити обліковий запис?';

  @override
  String get deleteAccountConfirmMessage =>
      'Ваш обліковий запис і всі його дані буде видалено назавжди. Цю дію неможливо скасувати.';

  @override
  String get deleteAccountDone => 'Ваш обліковий запис видалено.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Не вдалося відкрити вхід через SSO у системному браузері';

  @override
  String ssoSignInWith(String provider) {
    return 'Увійти через $provider';
  }

  @override
  String get ssoOrDivider => 'АБО';

  @override
  String get next => 'Далі';

  @override
  String get username => 'Ім\'я користувача';

  @override
  String get usernameHint => 'Введіть своє ім\'я користувача';

  @override
  String get password => 'Пароль';

  @override
  String get passwordHint => 'Введіть свій пароль';

  @override
  String get showPassword => 'Показати пароль';

  @override
  String get mfaTitle => 'Двофакторна автентифікація';

  @override
  String get mfaCode => 'Код MFA';

  @override
  String get mfaCodeHint => 'Введіть 6-значний код';

  @override
  String get mfaCodeRequired => 'Введіть код MFA';

  @override
  String get mfaBackupCode => 'Резервний код';

  @override
  String get mfaBackupCodeHint =>
      'Введіть один зі своїх 8-символьних резервних кодів';

  @override
  String get mfaUseBackupCode => 'Використати резервний код';

  @override
  String get mfaUseAuthenticatorCode =>
      'Використати код із застосунку автентифікації';

  @override
  String get verify => 'Перевірити';

  @override
  String get signUpLink => 'Немає облікового запису? Зареєструйтеся';

  @override
  String get signUpCreateAccount => 'Створити обліковий запис';

  @override
  String get signUpName => 'Ім\'я';

  @override
  String get signUpEmail => 'Електронна пошта';

  @override
  String get signUpConfirmPassword => 'Підтвердьте пароль';

  @override
  String get signUpPasswordFromEmail =>
      'Пароль ви оберете за посиланням, яке ми надішлемо вам електронною поштою.';

  @override
  String get signUpInvalidUsername =>
      'Використовуйте лише латинські літери a–z без діакритики, цифри, крапки, дефіси та підкреслення';

  @override
  String get signUpInvalidEmail => 'Введіть дійсну адресу електронної пошти';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Використовуйте щонайменше $min символів';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Перевірте пошту. Відкрийте посилання, надіслане на $email, щоб підтвердити адресу й обрати пароль.';
  }

  @override
  String get signUpAwaitApproval =>
      'Обліковий запис створено. Адміністратор має схвалити його, перш ніж ви зможете увійти.';

  @override
  String get signUpReady => 'Обліковий запис створено. Тепер ви можете увійти.';

  @override
  String get signUpBackToLogin => 'Назад до входу';

  @override
  String get signUpResendVerification => 'Надіслати лист підтвердження ще раз';

  @override
  String get signUpResendSent =>
      'Якщо ця адреса очікує підтвердження, новий лист уже в дорозі.';

  @override
  String get activityDiscard => 'Відхилити';

  @override
  String get activityDiscardConfirmMessage =>
      'Це видалить записані точки цієї активності.';

  @override
  String get activityDiscardConfirmTitle => 'Відхилити активність?';

  @override
  String get activityLocationPermissionDenied =>
      'Для запису активності потрібен дозвіл на доступ до геопозиції.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Дозвіл на геопозицію заблоковано. Відкрийте налаштування, щоб дозволити доступ до геопозиції.';

  @override
  String get activityLocationPrecisionRequired =>
      'Для запису потрібна точна геопозиція. Відкрийте налаштування, щоб дозволити точну геопозицію.';

  @override
  String get activityLocationServiceDisabled => 'Служби геопозиції вимкнено.';

  @override
  String get activityLocationStreamFailed =>
      'Оновлення геопозиції несподівано припинилися.';

  @override
  String get activityGpxGenerationFailed =>
      'Не вдалося створити файл GPX активності.';

  @override
  String get activityLocalSaveFailed =>
      'Не вдалося зберегти цю активність на цьому пристрої.';

  @override
  String get activityOpenSettings => 'Відкрити налаштування';

  @override
  String get activityPause => 'Пауза';

  @override
  String get activityRecordingEmpty => 'Жодної точки GPS не записано.';

  @override
  String get activityRecordingFailed => 'Помилка запису.';

  @override
  String get activityResume => 'Продовжити';

  @override
  String get activityRetryUpload => 'Повторити завантаження';

  @override
  String get activityDone => 'Готово';

  @override
  String get activityViewHistory => 'Переглянути історію';

  @override
  String get activityDeleteLocal => 'Видалити локальну копію';

  @override
  String get activityExportFile => 'Поділитися файлом активності';

  @override
  String get activityExportFileSubject => 'Активність Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => 'Видалити локальну активність?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Це видалить запис локальної активності та файл активності із цього пристрою.';

  @override
  String get activityStart => 'Почати';

  @override
  String get activityTrackingNotificationTitle => 'Запис активності';

  @override
  String get activityTrackingNotificationText =>
      'Endurain відстежує вашу геопозицію, щоб записати цю активність.';

  @override
  String get activityStatDistance => 'Відстань';

  @override
  String get activityStatDuration => 'Час';

  @override
  String get activityStatElapsedTime => 'Загальний час';

  @override
  String get activityStatSpeed => 'Швидкість';

  @override
  String get activityStatPace => 'Темп';

  @override
  String get activityStatMaxSpeed => 'Макс. швидкість';

  @override
  String get activityStatElevationGain => 'Набір висоти';

  @override
  String get activityStatHeartRate => 'Пульс';

  @override
  String get activityStatAvgHeartRate => 'Сер. пульс';

  @override
  String get activityStatPower => 'Потужність';

  @override
  String get activityStatAvgPower => 'Сер. потужність';

  @override
  String get activityStatCadence => 'Каденс';

  @override
  String get activityStatAvgCadence => 'Сер. каденс';

  @override
  String get activityStop => 'Зупинити';

  @override
  String get activityStopAndSave => 'Зупинити та зберегти';

  @override
  String get activityStopConfirmMessage =>
      'Виберіть, чи зберегти цей запис, чи відхилити його.';

  @override
  String get activityStopConfirmTitle => 'Завершити активність?';

  @override
  String get activityStopping => 'Зупинка';

  @override
  String get activityTypeHike => 'Похід';

  @override
  String get activityTypeLabel => 'Тип активності';

  @override
  String get activityTypeOther => 'Інше';

  @override
  String get activityTypeRide => 'Велосипед';

  @override
  String get activityTypeRun => 'Біг';

  @override
  String get activityTypeWalk => 'Ходьба';

  @override
  String get activityTypeTrailRun => 'Трейловий біг';

  @override
  String get activityTypeTrackRun => 'Біг на стадіоні';

  @override
  String get activityTypeGravelRide => 'Гравійний велосипед';

  @override
  String get activityTypeMtbRide => 'Гірський велосипед';

  @override
  String get activityTypeCommutingRide => 'Велопоїздка на роботу';

  @override
  String get activityTypeEbikeRide => 'Електровелосипед';

  @override
  String get activityTypeEbikeMountainRide => 'Електричний гірський велосипед';

  @override
  String get activityTypeSnowShoeing => 'Ходьба на снігоступах';

  @override
  String get activityTypeSailing => 'Вітрильний спорт';

  @override
  String get activityTypeRowing => 'Веслування';

  @override
  String get activityTypeKayaking => 'Каякінг';

  @override
  String get activityTypeStandUpPaddling => 'Веслування стоячи (SUP)';

  @override
  String get activityTypeSurf => 'Серфінг';

  @override
  String get activityTypeWindsurf => 'Віндсерфінг';

  @override
  String get activityTypeOpenWaterSwimming => 'Плавання у відкритій воді';

  @override
  String get activityTypeAlpineSki => 'Гірськолижний спорт';

  @override
  String get activityTypeNordicSki => 'Бігові лижі';

  @override
  String get activityTypeSnowboard => 'Сноубординг';

  @override
  String get activityTypeIceSkate => 'Катання на ковзанах';

  @override
  String get activityTypeInlineSkating => 'Катання на роликах';

  @override
  String get activityTypeGroupRunning => 'Біг';

  @override
  String get activityTypeGroupCycling => 'Велосипед';

  @override
  String get activityTypeGroupWalking => 'Ходьба та походи';

  @override
  String get activityTypeGroupWater => 'Водні види спорту';

  @override
  String get activityTypeGroupWinter => 'Зимові види спорту';

  @override
  String get activityTypeMore => 'Більше активностей';

  @override
  String get activityUploadFailed => 'Помилка завантаження';

  @override
  String get activityUploadCleanupFailed =>
      'Завантажено, але не вдалося очистити';

  @override
  String get activityUploadReady => 'Готово до завантаження';

  @override
  String get activityUploadAwaitingSignIn =>
      'Збережено на цьому пристрої. Буде вивантажено після входу.';

  @override
  String get activityUploaded => 'Завантажено';

  @override
  String get activityUploading => 'Завантаження';

  @override
  String get activityUploadStatusPending => 'Очікує';

  @override
  String get activityUploadStatusUploaded => 'Завантажено';

  @override
  String get activityUploadStatusFailed => 'Не вдалося';

  @override
  String get activityHistoryTitle => 'Історія активностей';

  @override
  String get activityHistorySettingsSubtitle =>
      'Завершені активності, збережені на цьому пристрої';

  @override
  String get activityRetainUploadedFiles =>
      'Зберігати завантажені файли активностей';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Зберігає завершені файли активностей у приватному сховищі застосунку після завантаження.';

  @override
  String get activityAutoPauseTitle => 'Автоматична пауза';

  @override
  String get activityAutoPauseSubtitle =>
      'Автоматично призупиняє, коли ви припиняєте рух';

  @override
  String get activityAutoPauseToggleLabel => 'Автоматично призупиняти';

  @override
  String get activityAutoPauseToggleDescription =>
      'Запис автоматично призупиняється, коли ви припиняєте рух, і відновлюється, щойно ви знову починаєте рухатися.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Виберіть, скільки часу без руху чекати перед призупиненням.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Застосунок для Wear OS також використовує це налаштування. Він ставить на паузу, щойно ви зупинитеся, без затримки. Автоматична пауза працює лише для активностей, які підтримує годинник. Тренування, яке вже триває на годиннику, зберігає налаштування, з яким почалося.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Застосунок для Apple Watch також використовує ці налаштування. Тренування, яке вже триває на годиннику, зберігає налаштування, з яким почалося.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds с';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Пульс з Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Записує пульс із таких пристроїв, як AirPods Pro 3. Тоді початок запису завершує тренування, що триває в іншому застосунку. Не використовується, поки під\'єднано Bluetooth-датчик пульсу.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Використовувати пульс з Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Так записується пульс із таких пристроїв, як AirPods Pro 3. iOS дозволяє це лише тоді, коли в Endurain триває тренування, а це завершує тренування в іншому застосунку. Це можна змінити пізніше: Налаштування > Датчики.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Використовувати пульс';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Не використовувати';

  @override
  String get activityAutoPausedIndicator => 'Автоматично призупинено';

  @override
  String get activityPausedIndicator => 'Призупинено';

  @override
  String get activityLiveActivityStale =>
      'Відкрийте Endurain, щоб продовжити запис';

  @override
  String get startCountdownSettingsTitle => 'Зворотний відлік перед стартом';

  @override
  String get startCountdownSettingsSubtitle => 'Відлік перед початком запису';

  @override
  String get startCountdownToggleLabel => 'Відлік перед стартом';

  @override
  String get startCountdownToggleDescription =>
      'Дає час сховати телефон, перш ніж почнеться запис.';

  @override
  String get startCountdownDurationHelperText =>
      'Виберіть, скільки триває зворотний відлік.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds с';
  }

  @override
  String get startCountdownVoiceLabel => 'Озвучувати відлік';

  @override
  String get startCountdownVoiceDescription =>
      'Озвучує останні секунди й повідомляє, коли запис почався.';

  @override
  String get activityStartCountdownTitle => 'Запис почнеться через';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Залишилося секунд: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Почати зараз';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds с';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Запис розпочато';

  @override
  String get audioAnnouncementsAutoPaused => 'Запис призупинено';

  @override
  String get audioAnnouncementsAutoResumed => 'Запис відновлено';

  @override
  String get activityHistoryEmpty =>
      'На цьому пристрої немає збережених завершених активностей.';

  @override
  String get activityHistoryLoadFailed =>
      'Не вдалося завантажити локальні активності.';

  @override
  String get activityHistoryRefresh => 'Оновити';

  @override
  String get activityHistoryLocalActivities => 'Локальні активності';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Тривалість: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Відстань: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Завантаження: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Завантажити ще';

  @override
  String get activityHistoryDetailsTitle => 'Деталі активності';

  @override
  String get activityHistoryDetailsMissing =>
      'Ця локальна активність більше недоступна.';

  @override
  String get activityHistorySummary => 'Підсумок';

  @override
  String get activityHistoryActions => 'Дії';

  @override
  String get activityHistoryType => 'Тип';

  @override
  String get activityHistoryStartedAt => 'Початок';

  @override
  String get activityHistoryEndedAt => 'Завершення';

  @override
  String get activityHistoryDurationLabel => 'Тривалість';

  @override
  String get activityHistoryDistanceLabel => 'Відстань';

  @override
  String get activityHistoryAverageSpeed => 'Середня швидкість';

  @override
  String get activityHistoryPointCount => 'Точки GPS';

  @override
  String get activityHistoryUploadStatusLabel => 'Завантаження';

  @override
  String get activityHistoryFileStatus => 'Файл активності';

  @override
  String get activityRouteMapSemanticsLabel => 'Карта маршруту активності';

  @override
  String get activityHistoryFileAvailable => 'Збережено на цьому пристрої';

  @override
  String get activityHistoryFileMissing => 'Недоступно на цьому пристрої';

  @override
  String get recordTab => 'Запис';

  @override
  String get myLocation => 'Моє місцеположення';

  @override
  String get mapSemanticsLabel =>
      'Карта вашого місцезнаходження та записаного маршруту';

  @override
  String get settingsTab => 'Налаштування';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® є зареєстрованою торговельною маркою João Vitória Silva';

  @override
  String get settingsScreen => 'Налаштування';

  @override
  String get settingsSectionAccount => 'Обліковий запис';

  @override
  String get settingsSectionGeneral => 'Загальні';

  @override
  String get settingsSectionRecording => 'Запис';

  @override
  String get settingsSectionDevices => 'Пристрої та інтеграції';

  @override
  String get settingsSectionData => 'Дані';

  @override
  String get settingsSectionPrivacySupport => 'Конфіденційність і підтримка';

  @override
  String get deviceAccessTitle => 'Доступ до пристрою';

  @override
  String get deviceAccessSubtitle =>
      'Керуйте доступом до геопозиції та даних про здоров’я';

  @override
  String get deviceAccessLocationSection => 'Геопозиція';

  @override
  String get deviceAccessHealthSection => 'Дані про здоров\'я';

  @override
  String get deviceAccessLocationTitle => 'Доступ до геопозиції';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Доступ до Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Дозволено';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth вимкнено';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Заблоковано в системних налаштуваннях';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Не дозволено';

  @override
  String get deviceAccessBluetoothUnavailable => 'Недоступно на цьому пристрої';

  @override
  String get deviceAccessChecking => 'Перевірка доступу…';

  @override
  String get deviceAccessLocationServicesOff => 'Служби геопозиції вимкнено';

  @override
  String get deviceAccessLocationAlways => 'Завжди дозволено';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Дозволено під час використання застосунку';

  @override
  String get deviceAccessLocationApproximate =>
      'Дозволено, лише приблизна геопозиція';

  @override
  String get deviceAccessLocationBlocked =>
      'Заблоковано в системних налаштуваннях';

  @override
  String get deviceAccessLocationNotAllowed => 'Не дозволено';

  @override
  String get deviceAccessHealthUnavailable => 'Недоступно на цьому пристрої';

  @override
  String get deviceAccessHealthRequired => 'Потрібен Health Connect';

  @override
  String get deviceAccessHealthSetUp =>
      'Доступ до даних про здоров’я налаштовано';

  @override
  String get deviceAccessHealthNeedsAttention => 'Доступ потребує уваги';

  @override
  String get deviceAccessHealthNotAllowed => 'Не дозволено';

  @override
  String get language => 'Мова';

  @override
  String get languageSystemDefault => 'Системна за замовчуванням';

  @override
  String get serverSettings => 'Сервер';

  @override
  String get signInConnectServer => 'Увійти';

  @override
  String get signInConnectServerSubtitle =>
      'Записуйте офлайн зараз і синхронізуйте активності пізніше';

  @override
  String get serverSettingsTitle => 'Налаштування сервера';

  @override
  String connectedToServer(String server) {
    return 'Підключено до $server';
  }

  @override
  String get loggedIn => 'Ви ввійшли';

  @override
  String get serverNotSecure => 'Незахищено (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Ваш сервер Endurain потрібно оновити до версії $minimumVersion або новішої. Доти активності залишаються на цьому телефоні й будуть вивантажені після оновлення.';
  }

  @override
  String get serverSignInHintBanner =>
      'Активності зберігаються на цьому телефоні. Увійдіть на свій сервер Endurain, щоб вивантажити їх.';

  @override
  String get serverSignInHintDismiss => 'Сховати';

  @override
  String get notConfigured => 'Не налаштовано';

  @override
  String get notLoggedIn => 'Ви не ввійшли';

  @override
  String get serverUrl => 'URL сервера';

  @override
  String get serverProtocol => 'Протокол';

  @override
  String get serverUrlHint => 'example.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Вхід на $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Незахищене з\'єднання';

  @override
  String get warnHttpServerUrlMessage =>
      'Цей URL сервера використовує звичайний HTTP. Ваші облікові дані та дані передаватимуться без шифрування. Продовжуйте, лише якщо ви розумієте й приймаєте ризик.';

  @override
  String get warnHttpServerUrlConfirm => 'Усе одно продовжити';

  @override
  String get tileServerUrl => 'URL сервера картографічних плиток';

  @override
  String get mapTilesSettingsTitle => 'Картографічні плитки';

  @override
  String get mapTilesSettingsSubtitle => 'Сервер плиток для відображення карт';

  @override
  String get mapTilesSettingsNote =>
      'Діє, поки ви підключені до цього сервера. Після повторного входу замінюється налаштуванням плиток вашого сервера, якщо воно є.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Не вдалося завантажити налаштування картографічних плиток.';

  @override
  String get tryAgain => 'Спробувати ще раз';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Інший хост сервера плиток';

  @override
  String get tileServerHostWarningMessage =>
      'Хост сервера плиток відрізняється від хоста вашого сервера Endurain. Плитки завантажуватимуться зі стороннього сервера. Продовжити?';

  @override
  String get savedSuccessfully => 'Налаштування успішно збережено';

  @override
  String get diagnostics => 'Діагностика';

  @override
  String get diagnosticsSubtitle => 'Локальний контекст збоїв';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Політика конфіденційності';

  @override
  String get privacyPolicySubtitle => 'Як Endurain обробляє ваші дані';

  @override
  String get openLinkFailed => 'Не вдалося відкрити посилання';

  @override
  String get diagnosticsTitle => 'Діагностика';

  @override
  String get diagnosticsCollection => 'Збір';

  @override
  String get diagnosticsEnable => 'Збирати діагностику';

  @override
  String get diagnosticsEnableSubtitle =>
      'Зберігати останні події та помилки застосунку на цьому пристрої';

  @override
  String get diagnosticsDisabled =>
      'Збір діагностики вимкнено. Увімкніть його, щоб почати фіксувати події та помилки застосунку на цьому пристрої.';

  @override
  String get diagnosticsEmpty => 'Ще не зібрано жодних діагностичних даних.';

  @override
  String get diagnosticsCopy => 'Копіювати';

  @override
  String get diagnosticsCopied => 'Діагностику скопійовано';

  @override
  String get diagnosticsClear => 'Очистити';

  @override
  String get diagnosticsCleared => 'Діагностику очищено';

  @override
  String get diagnosticsSummary => 'Підсумок';

  @override
  String get diagnosticsLastUpdated => 'Останнє оновлення';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Події: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Помилки: $count';
  }

  @override
  String get diagnosticsEvents => 'Події';

  @override
  String get diagnosticsNoEvents => 'Подій не зафіксовано';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Подія: $event';
  }

  @override
  String get diagnosticsErrors => 'Помилки';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Помилка: $type';
  }

  @override
  String get diagnosticsActions => 'Дії';

  @override
  String get diagnosticsRawReport => 'Необроблений звіт';

  @override
  String get healthSyncSettingsTitle => 'Синхронізація даних про здоров’я';

  @override
  String get healthSyncSettingsSubtitle =>
      'Імпортуйте тренування зі своєї платформи здоров’я';

  @override
  String get healthSyncScreenTitle => 'Синхронізація даних про здоров’я';

  @override
  String get healthAccessScreenTitle => 'Доступ до даних про здоров’я';

  @override
  String get healthAccessSettingsSubtitle =>
      'Зберігати записи й імпортувати тренування';

  @override
  String get healthAccessSaveSection => 'Збереження';

  @override
  String get healthAccessImportSection => 'Імпорт';

  @override
  String get healthAccessImportSignedOut =>
      'Увійдіть на сервер Endurain, щоб імпортувати тренування.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS не повідомляє програмам, чи можуть вони читати дані «Здоровʼя». Якщо під час імпорту бракує тренувань, перевірте доступ Endurain до читання в програмі «Здоровʼя».';

  @override
  String get healthAccessHowToChange => 'Як змінити доступ';

  @override
  String get healthAccessHowToChangeIos =>
      'Відкрийте програму «Здоровʼя», торкніться свого зображення профілю, потім «Програми та служби» й виберіть Endurain. Увімкніть, чим Endurain може ділитися, щоб зберігати ваші записи, і що він може читати, щоб імпортувати ваші тренування.';

  @override
  String get healthAccessAllow => 'Дозволити доступ';

  @override
  String get healthAccessWorkouts => 'Тренування';

  @override
  String get healthAccessWorkoutRoutes => 'Маршрути тренувань';

  @override
  String get healthAccessHeartRate => 'Пульс';

  @override
  String get healthAccessDistance => 'Відстань';

  @override
  String get healthAccessEnergy => 'Спалена енергія';

  @override
  String get healthAccessAllowed => 'Дозволено';

  @override
  String get healthAccessNeedsAttention => 'Потребує уваги';

  @override
  String get healthAccessManagedBySystem => 'Керується в налаштуваннях системи';

  @override
  String get healthAccessBlockedTitle => 'Дозвольте доступ у Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect перестає питати після того, як доступ двічі відхилено. Відкрийте Health Connect, щоб дозволити Endurain зберігати й читати тренування, маршрути, відстань і пульс.';

  @override
  String get healthAccessOpenHealthConnect => 'Відкрити Health Connect';

  @override
  String get healthSyncAuthorize => 'Почати імпорт';

  @override
  String get healthSyncInstallProvider => 'Встановити Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Для синхронізації тренувань потрібен Health Connect. Встановіть його, щоб продовжити.';

  @override
  String get healthSyncUnsupported =>
      'Синхронізація даних про здоров’я недоступна на цьому пристрої.';

  @override
  String get healthSyncSelectAll => 'Вибрати все';

  @override
  String get healthSyncClearSelection => 'Очистити';

  @override
  String healthSyncImportSelected(int count) {
    return 'Імпортувати вибрані ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return 'Імпортовано тренувань: $count.';
  }

  @override
  String get healthSyncNoRouteLabel => 'Немає маршруту GPS';

  @override
  String get healthSyncRouteWithheldLabel => 'Потрібен доступ до маршруту';

  @override
  String get healthSyncEmptyState =>
      'Не знайдено тренувань за вибраний період.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Якщо якогось тренування бракує, перевірте в програмі «Здоровʼя», чи дозволено Endurain читати тренування. iOS не повідомляє Endurain, коли цей доступ вимкнено.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Деякі тренування не можна імпортувати, доки не надано доступ до маршрутів тренувань. Відкрийте Health Connect → Дозволи та дозвольте Endurain доступ до маршрутів тренувань.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Тренування просто неба без маршруту GPS завантажуються без карти. Якщо програма «Здоровʼя» показує маршрут для якогось із них, відкрийте в програмі «Здоровʼя» свій профіль, потім «Програми та служби», виберіть Endurain і ввімкніть «Маршрути тренувань».';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Деяких старіших тренувань може бракувати. Якщо не дозволити «Доступ до попередніх даних», Health Connect ділиться лише тренуваннями, починаючи з 30 днів до того, як ви вперше надали доступ Endurain.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Старіші тренування не показано, бо Endurain може читати лише вашу нещодавню історію в «Здоровʼї». Щоб імпортувати їх, відкрийте програму «Здоровʼя», торкніться свого зображення профілю, потім «Програми та служби», виберіть Endurain і дозвольте йому читати всю вашу історію.';

  @override
  String get healthSyncReviewAccess => 'Перевірити доступ';

  @override
  String get healthSyncAutoSyncTitle => 'Імпортувати автоматично';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Нові тренування під час відкриття застосунку та, якщо дозволено, у фоновому режимі.';

  @override
  String get healthSyncStopImporting => 'Припинити імпорт';

  @override
  String get healthSyncStopImportingTitle => 'Припинити імпорт тренувань?';

  @override
  String get healthSyncStopImportingMessage =>
      'Автоматичний імпорт вимикається, і цей телефон забуває, які тренування він імпортував для цього сервера. Імпортовані активності залишаються у вашій історії, а Endurain зберігає доступ до даних про здоровʼя.';

  @override
  String get healthSyncBadgeNonImportable => 'Не імпортується';

  @override
  String get healthSaveToggleLabel => 'Зберігати записи';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Кожне тренування, записане на цьому iPhone, додається до Apple Health із маршрутом, відстанню та пульсом. Apple Watch зберігає свої тренування самостійно.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Кожне тренування, записане на цьому телефоні або на годиннику з Wear OS, додається до Health Connect із маршрутом, відстанню та пульсом.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain не має дозволу зберігати тренування.';

  @override
  String get healthSyncViewAvailable => 'Доступні';

  @override
  String get healthSyncViewImported => 'Імпортовані';

  @override
  String get healthSyncDateRange => 'Період тренувань';

  @override
  String get healthSyncRange30Days => 'Останні 30 днів';

  @override
  String get healthSyncRange3Months => 'Останні 3 місяці';

  @override
  String get healthSyncRange6Months => 'Останні 6 місяців';

  @override
  String get healthSyncRangeYear => 'Останній рік';

  @override
  String get healthSyncRangeAll => 'Уся історія';

  @override
  String get healthSyncRangeCustom => 'Власний період';

  @override
  String get healthSyncImportedEmpty =>
      'Немає імпортованих тренувань для цього підключення.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Імпортовано: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Відновити';

  @override
  String get healthTab => 'Здоров’я';

  @override
  String get healthGroupRecovery => 'Відновлення';

  @override
  String get healthGroupBody => 'Тіло';

  @override
  String get healthGroupHabits => 'Щоденні звички';

  @override
  String get healthMetricSleep => 'Сон';

  @override
  String get healthMetricRestingHeartRate => 'Пульс у спокої';

  @override
  String get healthMetricOvernightHrv => 'Нічний HRV';

  @override
  String get healthMetricSkinTemperature => 'Температура шкіри';

  @override
  String get healthMetricWeight => 'Вага';

  @override
  String get healthMetricSteps => 'Кроки';

  @override
  String get healthMetricWater => 'Споживання води';

  @override
  String get healthMetricFasting => 'Голодування';

  @override
  String get healthMetricBowelMovements => 'Випорожнення';

  @override
  String get healthFromBaseline => 'Відносно вашої норми';

  @override
  String get healthNoDataToday => 'Сьогодні немає даних';

  @override
  String get healthNoDataYet => 'Ще немає даних';

  @override
  String healthTarget(String value) {
    return 'Ціль: $value';
  }

  @override
  String get healthNoTarget => 'Немає цілі';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent від $target';
  }

  @override
  String get healthBmi => 'ІМТ';

  @override
  String healthBmiValue(String value) {
    return 'ІМТ $value';
  }

  @override
  String get healthToday => 'Сьогодні';

  @override
  String get healthYesterday => 'Вчора';

  @override
  String healthCountToday(String count) {
    return 'Сьогодні: $count';
  }

  @override
  String get healthLastFast => 'Останнє голодування';

  @override
  String get healthNotFasting => 'Без голодування';

  @override
  String get healthRangeWeek => '7 днів';

  @override
  String get healthRangeMonth => '30 днів';

  @override
  String get healthRangeQuarter => '90 днів';

  @override
  String get healthRangeYear => 'Рік';

  @override
  String get healthRangeAll => 'Усе';

  @override
  String healthAveragePerDay(String period) {
    return 'Середнє за день, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Середнє, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Останнє, $day';
  }

  @override
  String get healthBestDay => 'Найкращий день';

  @override
  String get healthBestWeek => 'Найкращий тиждень';

  @override
  String get healthBestMonth => 'Найкращий місяць';

  @override
  String get healthLongestNight => 'Найдовша ніч';

  @override
  String get healthLowest => 'Мінімум';

  @override
  String get healthHighest => 'Максимум';

  @override
  String get healthDaysOnTarget => 'Дні з досягнутою ціллю';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count з $total';
  }

  @override
  String get healthWeightChange => 'Зміна';

  @override
  String get healthBodyFat => 'Жирова маса';

  @override
  String get healthDays => 'Дні';

  @override
  String get healthNights => 'Ночі';

  @override
  String get healthEntries => 'Записи';

  @override
  String get healthFasts => 'Голодування';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count додаткового джерела',
      many: '$count додаткових джерел',
      few: '$count додаткові джерела',
      one: '$count додаткове джерело',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Введено в Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin через $app';
  }

  @override
  String get healthSourceUnnamed => 'Джерело без назви';

  @override
  String get healthWeeklyAverages => 'Кожна точка показує середній день тижня.';

  @override
  String get healthMonthlyAverages =>
      'Кожна точка показує середній день місяця.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ваш сервер показує дані про здоров’я за останні $count дня.',
      many: 'Ваш сервер показує дані про здоров’я за останні $count днів.',
      few: 'Ваш сервер показує дані про здоров’я за останні $count дні.',
      one: 'Ваш сервер показує дані про здоров’я за останній $count день.',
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
    return '$metric, $period. Середнє $average, мінімум $lowest, максимум $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, нещодавня тенденція';
  }

  @override
  String get healthNoRecords => 'Немає записів за цей період';

  @override
  String get healthGuestTitle => 'Ваші дані про здоров’я в одному місці';

  @override
  String get healthGuestMessage =>
      'Увійдіть на сервер Endurain, щоб бачити свій сон, вагу, кроки тощо.';

  @override
  String get healthServerTooOldTitle => 'Оновіть свій сервер';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Ваші дані про здоров’я з’являться тут після оновлення сервера. На ньому працює Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Ще немає даних про здоров’я';

  @override
  String get healthLoadFailedTitle =>
      'Не вдалося завантажити дані про здоров’я';

  @override
  String get healthRefreshFailed =>
      'Не вдалося оновити. Показано раніше отримані значення.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Сон з $start до $end';
  }

  @override
  String get healthAsleep => 'Сон';

  @override
  String healthSleepScore(String score) {
    return 'Оцінка: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Оцінка: $score, розрахована Endurain';
  }

  @override
  String get healthStageAwake => 'Неспання';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Поверхневий';

  @override
  String get healthStageDeep => 'Глибокий';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раза',
      many: '$count разів',
      few: '$count рази',
      one: '$count раз',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Стадії сну з $start до $end';
  }

  @override
  String get healthDuringTheNight => 'Упродовж ночі';

  @override
  String get healthHeartRate => 'Пульс';

  @override
  String get healthBloodOxygen => 'Кисень у крові';

  @override
  String get healthBreathing => 'Дихання';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return 'від $low до $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Мінімум: $value';
  }

  @override
  String get healthHrvBalanced => 'Збалансований';

  @override
  String get healthHrvUnbalanced => 'Незбалансований';

  @override
  String get healthHrvLow => 'Низький';

  @override
  String get healthHrvPoor => 'Поганий';

  @override
  String get healthFastInProgress => 'Голодування триває';

  @override
  String healthFastStarted(String time) {
    return 'Початок: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Ціль буде досягнута: $time';
  }

  @override
  String get healthFastTargetReached => 'Ціль досягнута';

  @override
  String get healthFastTotal => 'Усього голодувань';

  @override
  String get healthFastStreak => 'Поточна серія';

  @override
  String get healthFastLongestStreak => 'Найдовша серія';

  @override
  String get healthFastAverage => 'Середня тривалість';

  @override
  String get healthFastTime => 'Загальний час';

  @override
  String get healthFastCompletion => 'Частка завершень';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count днів',
      few: '$count дні',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Один прийом їжі на день';

  @override
  String get healthFastCustom => 'Власне';

  @override
  String get healthFastStatusInProgress => 'Триває';

  @override
  String get healthFastStatusCompleted => 'Завершено';

  @override
  String get healthFastStatusBroken => 'Перервано';

  @override
  String get healthFastStatusCancelled => 'Скасовано';

  @override
  String get healthFastsEmpty => 'Ще немає голодувань';

  @override
  String healthBristolType(String type) {
    return 'Тип $type за Бристольською шкалою';
  }

  @override
  String get healthStoolBrown => 'Коричневий';

  @override
  String get healthStoolDarkBrown => 'Темно-коричневий';

  @override
  String get healthStoolLightBrown => 'Світло-коричневий';

  @override
  String get healthStoolYellow => 'Жовтий';

  @override
  String get healthStoolGreen => 'Зелений';

  @override
  String get healthStoolBlack => 'Чорний';

  @override
  String get healthStoolRed => 'Червоний';

  @override
  String get healthStoolWhite => 'Білий';

  @override
  String healthWaterOwnNow(String value) {
    return '$value на цей момент';
  }

  @override
  String get healthAddComposition => 'Додати склад тіла';

  @override
  String get healthAddStages => 'Додати стадії сну';

  @override
  String get healthEnterTotal => 'Ввести загальну кількість';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Цей час ще не настав.';

  @override
  String get healthWaterTotal => 'Усього за день';

  @override
  String get healthFastLength => 'Тривалість';

  @override
  String get healthOrderUnsavedTitle => 'Відхилити новий порядок?';

  @override
  String get healthOrderUnsavedMessage => 'Ви ще не зберегли його.';

  @override
  String get healthLogTitle => 'Що ви хочете записати?';

  @override
  String get healthLogEntry => 'Додати запис';

  @override
  String healthLogMetric(String metric) {
    return 'Записати: $metric';
  }

  @override
  String get healthEditEntry => 'Редагувати запис';

  @override
  String get healthDeleteEntry => 'Видалити запис';

  @override
  String get healthDeleteTitle => 'Видалити цей запис?';

  @override
  String get healthDeleteMessage =>
      'Запис буде видалено з вашого сервера. Цю дію неможливо скасувати.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Запис буде видалено з вашого сервера, але не з джерела «$source». Цю дію неможливо скасувати.';
  }

  @override
  String get healthDelete => 'Видалити';

  @override
  String get healthDay => 'День';

  @override
  String get healthWokeUpOn => 'День пробудження';

  @override
  String get healthEmptyMessage =>
      'Додайте перший запис або імпортуйте те, що вже є на вашому телефоні.';

  @override
  String healthSaveValue(String value) {
    return 'Зберегти $value';
  }

  @override
  String get healthFieldRequired => 'Введіть значення.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Введіть значення від $lowest до $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Буде збережено як ваш власний запис. Endurain використовуватиме його замість даних із джерела «$source», якщо ви не поставите джерело «$source» першим у порядку джерел.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value на цей момент, джерело: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Вода в організмі';

  @override
  String get healthMuscleMass => 'М’язова маса';

  @override
  String get healthBoneMass => 'Кісткова маса';

  @override
  String get healthFellAsleep => 'Засинання';

  @override
  String get healthWokeUp => 'Пробудження';

  @override
  String get healthTimeAsleep => 'Тривалість сну';

  @override
  String get healthHours => 'Години';

  @override
  String get healthMinutes => 'Хвилини';

  @override
  String get healthSleepTooLong => 'Це довше, ніж тривала ніч.';

  @override
  String get healthStagesTooLong =>
      'Глибокий, поверхневий і REM-сон разом перевищують тривалість сну.';

  @override
  String get healthNotSet => 'Не задано';

  @override
  String get healthDateTime => 'Дата і час';

  @override
  String get healthStoolType => 'Тип калу за Бристольською шкалою';

  @override
  String get healthBristol1 => '1. Окремі тверді грудки';

  @override
  String get healthBristol2 => '2. Грудкувата ковбаска';

  @override
  String get healthBristol3 => '3. Ковбаска з тріщинами';

  @override
  String get healthBristol4 => '4. Гладка м’яка ковбаска';

  @override
  String get healthBristol5 => '5. М’які шматочки з чіткими краями';

  @override
  String get healthBristol6 => '6. Кашоподібний, з нерівними краями';

  @override
  String get healthBristol7 => '7. Рідкий';

  @override
  String get healthStoolColor => 'Колір';

  @override
  String get healthNotes => 'Нотатки';

  @override
  String get healthStartFast => 'Почати голодування';

  @override
  String get healthEditFast => 'Редагувати голодування';

  @override
  String get healthFastType => 'Тип голодування';

  @override
  String get healthFastStart => 'Початок';

  @override
  String get healthFastEnd => 'Завершення';

  @override
  String get healthFastResult => 'Результат';

  @override
  String get healthFastEndBeforeStart =>
      'Завершення має бути пізніше за початок.';

  @override
  String get healthCompleteFast => 'Завершити голодування';

  @override
  String get healthBreakFast => 'Завершити достроково';

  @override
  String get healthBreakFastTitle => 'Завершити це голодування достроково?';

  @override
  String get healthBreakFastMessage =>
      'Голодування завершиться зараз і буде збережене як перерване.';

  @override
  String get healthCancelFast => 'Скасувати голодування';

  @override
  String get healthCancelFastTitle => 'Скасувати це голодування?';

  @override
  String get healthCancelFastMessage =>
      'Голодування завершиться зараз і буде збережене як скасоване.';

  @override
  String get healthKeepFasting => 'Продовжити голодування';

  @override
  String get healthSetTarget => 'Установити ціль';

  @override
  String healthTargetTitle(String metric) {
    return 'Ціль: $metric';
  }

  @override
  String get healthTargetPerDay => 'На день';

  @override
  String get healthTargetHint => 'Залиште порожнім, якщо ціль не потрібна.';

  @override
  String get healthUsed => 'Враховано';

  @override
  String get healthDaySourcesNote =>
      'Endurain використовує перше у вашому порядку джерело, яке має значення.';

  @override
  String get healthChangeOrder => 'Змінити порядок джерел';

  @override
  String get healthSources => 'Джерела';

  @override
  String get healthSourcesSubtitle =>
      'Звідки надходять ваші дані та що використовується першим';

  @override
  String get healthSourcesOrderNote =>
      'Коли за день є кілька значень, використовується перше джерело в цьому списку, яке має значення. Це стосується й минулих днів.';

  @override
  String get healthSaveOrder => 'Зберегти порядок';

  @override
  String get healthOrderSaved => 'Порядок збережено.';

  @override
  String get healthYourSources => 'Ваші джерела';

  @override
  String healthSourceSince(String date) {
    return 'З $date';
  }

  @override
  String get healthRenameSource => 'Перейменувати джерело';

  @override
  String get healthSourceName => 'Назва';

  @override
  String get healthSourceNameHint =>
      'Залиште порожнім, щоб використовувати назву самого застосунку.';

  @override
  String get sensorsTitle => 'Датчики';

  @override
  String get sensorsSettingsSubtitle =>
      'Монітори пульсу та інші зовнішні датчики';

  @override
  String get sensorsHeartRateSection => 'Пульс';

  @override
  String get sensorsHeartRateHelp =>
      'Підключіть Bluetooth-монітор пульсу, щоб бачити свій пульс у реальному часі.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth вимкнено. Увімкніть його, щоб підключити датчик.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Дозвольте доступ до Bluetooth, щоб підключити датчик.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Цей пристрій не підтримує Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Шукати датчики';

  @override
  String get sensorsScanning => 'Пошук…';

  @override
  String get sensorsStopScan => 'Зупинити';

  @override
  String get sensorsNoDevices => 'Датчиків пульсу ще не знайдено.';

  @override
  String get sensorsAvailableSection => 'Доступні датчики';

  @override
  String get sensorsSavedSection => 'Збережений датчик';

  @override
  String get sensorsConnect => 'Підключити';

  @override
  String get sensorsConnecting => 'Підключення…';

  @override
  String get sensorsConnected => 'Підключено';

  @override
  String get sensorsDisconnect => 'Відключити';

  @override
  String get sensorsForget => 'Забути';

  @override
  String get sensorsConnectionFailed =>
      'Не вдалося підключитися. Спробуйте ще раз.';

  @override
  String get sensorsPermissionRequired =>
      'Для пошуку датчиків потрібен дозвіл на Bluetooth.';

  @override
  String get sensorsUnknownDevice => 'Невідомий датчик';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Потужність';

  @override
  String get sensorsPowerHelp =>
      'Підключіть Bluetooth-вимірювач потужності, щоб бачити свою потужність у реальному часі.';

  @override
  String get sensorsNoPowerDevices => 'Вимірювачів потужності ще не знайдено.';

  @override
  String sensorsWatts(String watts) {
    return '$watts Вт';
  }

  @override
  String get sensorsCadenceSection => 'Каденс';

  @override
  String get sensorsCadenceHelp =>
      'Підключіть Bluetooth-датчик каденсу, щоб бачити свій каденс у реальному часі.';

  @override
  String get sensorsNoCadenceDevices => 'Датчиків каденсу ще не знайдено.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Віддалене звітування про збої';

  @override
  String get diagnosticsRemoteEnable => 'Надсилати звіти про збої';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Надсилайте звіти про збої та помилки на діагностичний сервер. Це незалежно від локальної діагностики; можна ввімкнути обидва варіанти, один із них або жодного.';

  @override
  String get diagnosticsRemoteActive => 'Звіти про збої надсилаються';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Віддалене звітування про збої недоступне в цій версії.';

  @override
  String unitMeter(String value) {
    return '$value м';
  }

  @override
  String unitKilometer(String value) {
    return '$value км';
  }

  @override
  String unitFoot(String value) {
    return '$value фут';
  }

  @override
  String unitMile(String value) {
    return '$value ми';
  }

  @override
  String unitKilometersPerHour(String value) {
    return '$value км/год';
  }

  @override
  String unitMilesPerHour(String value) {
    return '$value ми/год';
  }

  @override
  String unitMinutesPerKilometer(String value) {
    return '$value хв/км';
  }

  @override
  String unitMinutesPerMile(String value) {
    return '$value хв/ми';
  }

  @override
  String unitBpm(String value) {
    return '$value bpm';
  }

  @override
  String unitWatt(String value) {
    return '$value Вт';
  }

  @override
  String unitRpm(String value) {
    return '$value rpm';
  }

  @override
  String unitKilogram(String value) {
    return '$value кг';
  }

  @override
  String unitPound(String value) {
    return '$value фнт';
  }

  @override
  String unitMilliliter(String value) {
    return '$value мл';
  }

  @override
  String unitFluidOunce(String value) {
    return '$value fl oz';
  }

  @override
  String unitMilliseconds(String value) {
    return '$value мс';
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
    return '$value/хв';
  }

  @override
  String durationHoursMinutes(String hours, String minutes) {
    return '$hours год $minutes хв';
  }

  @override
  String durationHours(String hours) {
    return '$hours год';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes хв';
  }

  @override
  String get unitsTitle => 'Одиниці виміру';

  @override
  String get unitsSubtitle => 'Одиниці відстані, швидкості, висоти та ваги';

  @override
  String get unitsSystemDefault => 'За регіоном пристрою';

  @override
  String get unitsMetric => 'Метричні (км, кг)';

  @override
  String get unitsImperial => 'Імперські (ми, фнт)';

  @override
  String get errorInsecureRedirectRejected =>
      'Сервер спробував перенаправити на незахищене з\'єднання. Запит заблоковано для захисту ваших облікових даних.';

  @override
  String get errorTooManyRedirects =>
      'Сервер надто багато разів перенаправляв. Перевірте адресу сервера.';

  @override
  String get audioAnnouncementsTitle => 'Голосові оголошення';

  @override
  String get audioAnnouncementsSubtitle =>
      'Голосові оновлення про відстань, час, темп або швидкість';

  @override
  String get audioAnnouncementsMasterSwitch => 'Оголошувати прогрес активності';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Вимовляє вашу відстань, час, темп або швидкість під час запису';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Приглушувати інший звук під час озвучення';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Тимчасово знижує гучність іншого звуку під час кожного оголошення';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Оголошувати під час цих активностей';

  @override
  String get audioAnnouncementsByDistance => 'Відстань';

  @override
  String get audioAnnouncementsByTime => 'Час';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Кожні $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Кожні $minutes хв';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Зменшити інтервал';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Збільшити інтервал';

  @override
  String get audioAnnouncementsPreview => 'Прослухати приклад';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Попереднє відтворення оголошення недоступне на цьому пристрої';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Зміни застосуються до наступного запису.';

  @override
  String get recordingViewStats => 'Статистика';

  @override
  String get activitySplitCurrent => 'Поточний відрізок';

  @override
  String get activitySplitLast => 'Останній відрізок';

  @override
  String get activityLap => 'Коло';

  @override
  String activityLapNumber(int number) {
    return 'Коло $number';
  }

  @override
  String get activityLapLast => 'Останнє коло';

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
  String get activityLapsHeading => 'Кола';

  @override
  String get recordingScreenSettingsTitle => 'Екран запису';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Що показує запис під час старту';

  @override
  String get recordingScreenSettingsDescription =>
      'Виберіть вигляд, з яким починається новий запис. Можна будь-коли перемикатися між статистикою та картою; перемикання не змінює це налаштування.';

  @override
  String get splitSettingsTitle => 'Відрізки';

  @override
  String get splitSettingsSubtitle => 'Довжина відрізка для кожної активності';

  @override
  String get splitSettingsDescription =>
      'Відрізки показуються під час запису, а оголошення озвучуються наприкінці кожного відрізка.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Улюблені активності';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Активності, що показуються першими';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Ці чотири активності показуються першими, коли ви вибираєте активність, у застосунку та на годиннику. Решта — у розділі «Більше активностей».';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Улюблена $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Оголошення озвучуються наприкінці кожного відрізка. Задайте довжину в розділі Відрізки.';

  @override
  String get recordingViewMap => 'Карта';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Відстань $distance. Час $duration. Коло: $lapMetric. Загалом: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Немає темпу';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value на кілометр';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value на милю';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Коло $lap. Час $duration. Відстань $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Увійдіть знову, щоб імпортувати свої дані про здоров’я.';

  @override
  String get errorHealthDataImportFailed =>
      'Не вдалося імпортувати ваші дані про здоров’я. Спробуйте знову.';

  @override
  String get errorHealthDataRefused => 'Сервер не прийняв це значення.';

  @override
  String get errorHealthDataSourceLimit =>
      'У вашому обліковому записі вже є дані про здоров’я з максимальної кількості програм, яку приймає сервер. Дані з нової програми не можна імпортувати.';

  @override
  String get healthDataTitle => 'Щоденні дані про здоров’я';

  @override
  String get healthDataSettingsSubtitle => 'Імпорт кроків, сну, ваги та води';

  @override
  String healthDataSetupIntro(String store) {
    return 'Виберіть, що Endurain може читати з $store і надсилати на ваш сервер. Нічого не надсилається, доки ви не почнете імпорт або не ввімкнете автоматичний імпорт.';
  }

  @override
  String get healthDataTotalPerDay => 'Усього за день';

  @override
  String get healthDataSleepAndRecovery => 'Сон і відновлення';

  @override
  String get healthDataSleepDescription =>
      'Стадії, пульс, пульс у спокої, HRV, кисень у крові, дихання та температура шкіри за ніч';

  @override
  String get healthDataWeightDescription =>
      'Разом із жировою масою, якщо її виміряно';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Разом із жировою масою та водою в організмі, якщо їх виміряно';

  @override
  String get healthDataHowFarBack => 'За який період';

  @override
  String get healthDataRange90Days => 'Останні 90 днів';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Дані надсилаються на $server. Endurain тут ніколи не змінює ваші дані в $store.';
  }

  @override
  String get healthDataContinue => 'Продовжити';

  @override
  String get healthDataAutoSubtitle =>
      'Під час відкриття застосунку та, якщо дозволено, у фоновому режимі';

  @override
  String get healthDataWhatToImport => 'Що імпортувати';

  @override
  String get healthDataNothingSelected => 'Нічого не вибрано';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Дня з кроками',
      many: 'Днів із кроками',
      few: 'Дні з кроками',
      one: 'День із кроками',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ночі сну',
      many: 'Ночей сну',
      few: 'Ночі сну',
      one: 'Ніч сну',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вимірювання ваги',
      many: 'Вимірювань ваги',
      few: 'Вимірювання ваги',
      one: 'Вимірювання ваги',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Дня з водою',
      many: 'Днів із водою',
      few: 'Дні з водою',
      one: 'День із водою',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Ще не імпортовані';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted кроку',
      many: '$formatted кроків',
      few: '$formatted кроки',
      one: '$formatted крок',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration сну';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume води';
  }

  @override
  String get healthDataImport => 'Імпортувати';

  @override
  String healthDataImportFrom(String store) {
    return 'Імпортувати з $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Імпортувати $count дня',
      many: 'Імпортувати $count днів',
      few: 'Імпортувати $count дні',
      one: 'Імпортувати $count день',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Імпорт, днів: $done з $total';
  }

  @override
  String get healthDataStop => 'Зупинити';

  @override
  String get healthDataStopping => 'Зупинення…';

  @override
  String get healthDataUpToDate => 'Усе імпортовано';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Останній імпорт: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Останній імпорт не завершився';

  @override
  String get healthDataNoneFound => 'За ці дні не знайдено даних про здоров’я.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Можливо, доступ для Endurain вимкнено. iOS не повідомляє програмам, коли це так.';

  @override
  String get healthDataHowToChangeIos =>
      'Відкрийте програму «Здоровʼя», торкніться свого зображення профілю, потім «Програми та служби» й виберіть Endurain. Увімкніть дані, які хочете імпортувати.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Не дозволено в Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect ділиться старішими днями, лише якщо дозволити «Доступ до попередніх даних».';

  @override
  String get healthDataHistoryLimitIos =>
      'Старіші дні не показано, бо Endurain може читати лише вашу нещодавню історію в «Здоровʼї». Щоб імпортувати їх, відкрийте програму «Здоровʼя», торкніться свого зображення профілю, потім «Програми та служби», виберіть Endurain і дозвольте йому читати всю вашу історію.';

  @override
  String healthDataServerLimit(String date) {
    return 'Ваш сервер приймає дані про здоров’я, починаючи з $date.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Дні, починаючи з $date. Імпорт охоплює весь період.';
  }

  @override
  String get healthDataImportedEmpty => 'Ще нічого не імпортовано.';

  @override
  String get healthDataInstallDescription =>
      'Для імпорту даних про здоров’я потрібен Health Connect. Встановіть або оновіть його, щоб продовжити.';

  @override
  String get healthDataSignInTitle => 'Увійдіть знову, щоб імпортувати';

  @override
  String get healthDataSignInMessage =>
      'Вашому серверу потрібно знати, яка програма надсилає ці дані. Ви увійшли ще до того, як Endurain почав це повідомляти.';

  @override
  String get healthDataSignInKeepsData =>
      'Ваші записи та налаштування залишаться на цьому телефоні.';

  @override
  String get healthDataSignInButton => 'Увійти знову';

  @override
  String healthDataFromTo(String from, String to) {
    return 'Від $from до $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Зміна температури шкіри';
}
