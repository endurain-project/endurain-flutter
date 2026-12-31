// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get error => 'Грешка';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Отказ';

  @override
  String get save => 'Запиши';

  @override
  String get back => 'Назад';

  @override
  String get requiredField => 'Това поле е задължително';

  @override
  String get invalidUrl => 'Въведете валиден URL адрес';

  @override
  String get errorActivityUploadFailed => 'Дейността не можа да бъде качена';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Дейността не можа да бъде качена: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Форматът на файла не се поддържа';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Файлът е повреден или не може да бъде прочетен';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'Във файла не са намерени дейности';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Нещо се обърка при импортирането на дейността. Опитайте отново.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Доставчикът на дейности в момента не е достъпен. Опитайте отново по-късно.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Качването на дейности още не е конфигурирано';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Временният файл на дейността не можа да бъде изтрит';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Файлът за качване на дейността не можа да бъде подготвен';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Тази локална дейност не можа да бъде намерена';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Локалната дейност не можа да бъде изтрита';

  @override
  String get errorLocalDataDeleteFailed =>
      'Излязохте, но някои локални данни не можаха да бъдат изтрити';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Завършете или отхвърлете текущия запис, преди да изтриете локалните данни';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Тези данни са запазени от по-нова версия на Endurain. Обновете приложението, за да ги отворите.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'Този акаунт вече се изтрива';

  @override
  String get errorAccountDeletionFailed =>
      'Акаунтът не можа да бъде изтрит. Опитайте отново';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Вие сте единственият администратор на този сървър. Направете друг потребител администратор, преди да изтриете акаунта си';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Данните за акаунта ви не можаха да бъдат заредени. Опитайте отново';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Паролата или кодът са неправилни';

  @override
  String get errorActivityLocalGpxMissing =>
      'Локалният файл на дейността не е наличен';

  @override
  String get errorActivityLocalLoadFailed =>
      'Локалните дейности не можаха да бъдат заредени';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Тази дейност не можа да бъде записана';

  @override
  String get errorActivityLocalSaveFailed =>
      'Дейността не можа да бъде записана локално';

  @override
  String get errorFetchProvidersFailed =>
      'Доставчиците за вход не можаха да бъдат заредени';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Доставчиците за вход не можаха да бъдат заредени: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Настройките на сървъра не можаха да бъдат заредени';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Настройките на сървъра не можаха да бъдат заредени: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Тренировката не можа да се преобразува във файл на дейността';

  @override
  String get errorHealthImportFailed => 'Тренировката не можа да се импортира';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Неуспешно импортиране на тренировка: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Достъпът до здравни данни беше отказан';

  @override
  String get errorHealthUnavailable =>
      'Данните за здравето не са налични на това устройство';

  @override
  String get errorHealthReadFailed =>
      'Здравните данни не можаха да бъдат прочетени';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Здравните ви данни не можаха да бъдат заредени. Опитайте отново.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Промяната ви не можа да бъде записана. Опитайте отново.';

  @override
  String get errorHealthEntryChanged =>
      'Междувременно това е променено другаде. Проверете го и го запишете отново.';

  @override
  String get errorHealthEntryExists =>
      'Вече имате ваш запис за този ден. Запишете отново, за да го промените.';

  @override
  String get errorHealthEntryInvalid =>
      'Сървърът не прие тези стойности. Проверете ги и опитайте отново.';

  @override
  String get errorHealthFastOverlaps =>
      'Това гладуване се припокрива с друго или друго гладуване все още е в ход.';

  @override
  String get errorHealthSaveFailed =>
      'Тренировката не можа да бъде записана в здравните данни';

  @override
  String get errorLoginError => 'Входът не бе успешен';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Входът не бе успешен: $details';
  }

  @override
  String get errorLoginFailed => 'Неуспешен вход';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Неуспешен вход: $details';
  }

  @override
  String get errorMfaVerificationError => 'MFA кодът не можа да бъде потвърден';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'MFA кодът не можа да бъде потвърден: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Неуспешно потвърждаване на MFA';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Неуспешно потвърждаване на MFA: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'Не е получен идентификатор на сесия от сървъра';

  @override
  String get errorMfaSessionMissing =>
      'Сесията ви за вход беше загубена. Моля, влезте отново.';

  @override
  String get errorSsoCallbackFailed =>
      'Единният вход (SSO) не можа да бъде завършен. Моля, опитайте отново.';

  @override
  String get errorNotAuthenticated => 'Не сте влезли';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Верификаторът за вход не бе намерен. Започнете входа отначало.';

  @override
  String get errorServerUrlNotConfigured =>
      'URL адресът на сървъра не е конфигуриран';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Този сървър изисква защитена (HTTPS) връзка';

  @override
  String get errorSessionExpired => 'Сесията ви изтече. Влезте отново.';

  @override
  String get errorSsoTokenExchangeError =>
      'Входът чрез SSO не можа да бъде завършен';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Входът чрез SSO не можа да бъде завършен: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Неуспешна размяна на токени';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Неуспешна размяна на токени: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Времето за заявката изтече. Проверете връзката си и опитайте отново.';

  @override
  String get errorNetworkUnavailable =>
      'Не може да се установи връзка със сървъра. Проверете връзката си и адреса на сървъра';

  @override
  String get errorSecureConnectionFailed =>
      'Не може да се установи защитена връзка със сървъра. Проверете дали сертификатът му е валиден и доверен от това устройство и дали датата и часът на устройството са верни.';

  @override
  String get errorServerUpgradeInProgress =>
      'Сървърът се обновява. Опитайте отново по-късно.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Този сървър използва по-стара версия на Endurain. Приложението изисква Endurain $minimumVersion или по-нова.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Не може да се изтрие от защитеното хранилище. Хранилището на устройството може да не е налично.';

  @override
  String get errorSecureStorageReadFailed =>
      'Не може да се чете от защитеното хранилище. Хранилището на устройството може да не е налично.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Не може да се записва в защитеното хранилище. Хранилището на устройството може да не е налично.';

  @override
  String get errorSettingSaveFailed =>
      'Тази настройка не можа да бъде записана';

  @override
  String get errorUnexpectedResponseFormat =>
      'Сървърът върна неочакван отговор';

  @override
  String get errorUnsupportedHttpMethod => 'Неподдържан HTTP метод';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Неподдържан HTTP метод: $details';
  }

  @override
  String get errorSignUpFailed => 'Акаунтът не можа да бъде създаден';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Акаунтът не можа да бъде създаден: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Имейлът за потвърждение не можа да бъде изпратен отново. Опитайте по-късно.';

  @override
  String get errorSignUpUsernameTaken => 'Това потребителско име вече е заето';

  @override
  String get errorSignUpDisabled => 'Този сървър не приема нови акаунти';

  @override
  String get errorSignUpStepUnsupported =>
      'Сървърът отговори на регистрацията със стъпка, която тази версия на приложението не поддържа. Обновете приложението и опитайте отново.';

  @override
  String get errorLoginInvalidCredentials =>
      'Грешно потребителско име или парола. Ако наскоро сте се регистрирали, акаунтът ви може все още да очаква потвърждение на имейла или одобрение от администратор.';

  @override
  String get loginTitle => 'Вход';

  @override
  String get login => 'Вход';

  @override
  String get logout => 'Изход';

  @override
  String get logoutConfirmTitle => 'Изход';

  @override
  String get logoutConfirmMessage => 'Наистина ли искате да излезете?';

  @override
  String get legacyDataTitle => 'Активности отпреди обновяването на сървъра';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'На това устройство има активности, запазени за акаунт в този сървър отпреди обновяването му. Ваши ли са, $username? Ако са, чакащите ще бъдат качени във вашия акаунт.';
  }

  @override
  String get legacyDataMessage =>
      'На това устройство има активности, запазени за акаунт в този сървър отпреди обновяването му. Принадлежат ли на акаунта, с който току-що влязохте? Ако е така, чакащите ще бъдат качени в него.';

  @override
  String get legacyDataConfirm => 'Мои са';

  @override
  String get legacyDataDecline => 'Не са мои';

  @override
  String get errorActivityUploadLimit =>
      'Сървърът има твърде много ваши качвания в процес. Приложението ще опита отново по-късно.';

  @override
  String get errorPasswordChangeFailed => 'Паролата не можа да бъде сменена';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Паролата не можа да бъде сменена: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Сървърът поиска стъпка за вход, която тази версия на приложението не поддържа. Обновете приложението и опитайте отново.';

  @override
  String get errorSsoEmailMissing =>
      'Доставчикът на самоличност не сподели имейл адрес, който е нужен за създаване на акаунта ви.';

  @override
  String get errorSsoEmailUnverified =>
      'Доставчикът на самоличност не е потвърдил имейл адреса ви. Потвърдете го там и опитайте отново.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Няма акаунт, който да съответства на този вход, а сървърът не създава акаунти автоматично. Попитайте администратора си.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Този имейл адрес вече се използва от акаунт, но този доставчик не може да влиза в него. Влезте по друг начин или попитайте администратора си.';

  @override
  String get errorSsoApprovalPending =>
      'Акаунтът ви чака одобрение от администратор.';

  @override
  String get errorSsoAccountDisabled =>
      'Този акаунт е деактивиран. Свържете се с администратора си.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Този сървър не позволява единен вход от това приложение. Помолете администратора си да добави com.endurain.endurain:/auth/sso/callback към ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Администраторът ви изисква двустепенна проверка. Настройте я в уеб приложението на Endurain и опитайте отново.';

  @override
  String get errorActivityFileTooLarge =>
      'Файлът с активността е твърде голям за този сървър';

  @override
  String get errorActivityUnsupportedFileType =>
      'Този сървър не приема този вид файл с активност';

  @override
  String get errorTooManyRequests =>
      'Твърде много опити. Изчакайте малко и опитайте отново.';

  @override
  String get passwordChangeTitle => 'Изберете нова парола';

  @override
  String get passwordChangeMessage =>
      'Администратор е задал паролата ви. Изберете нова, за да завършите влизането.';

  @override
  String get newPassword => 'Нова парола';

  @override
  String get confirmNewPassword => 'Потвърдете новата парола';

  @override
  String get passwordsDoNotMatch => 'Паролите не съвпадат';

  @override
  String get changePassword => 'Смяна на паролата';

  @override
  String get logoutServerFailedWarning =>
      'Изходът от сървъра не бе успешен, но излязохте локално';

  @override
  String get logoutAndDeleteLocalData => 'Изход и изтриване на локалните данни';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Дейностите, маршрутите, импортираните здравни данни и сесиите от часовника, съхранени на това устройство, ще бъдат изтрити, включително дейностите, които още не са качени. Това действие не може да бъде отменено.';

  @override
  String get deleteAccount => 'Изтриване на акаунта';

  @override
  String get deleteAccountWarning =>
      'Това изтрива за постоянно вашия акаунт в Endurain и всичко, което сървърът съхранява за него: дейности, здравни данни, екипировка и настройки. Дейностите и здравните импорти, съхранени на това устройство, също се изтриват.';

  @override
  String get deleteAccountInWebApp =>
      'Акаунтът ви влиза чрез доставчик на идентичност, затова изтриването се потвърждава с нов вход в уеб приложението на Endurain. Отворете уеб приложението и изтрийте акаунта в неговите настройки за сигурност. След това използвайте тук „Изход и изтриване на локалните данни“, за да премахнете данните, които това устройство съхранява.';

  @override
  String get deleteAccountOpenWebApp => 'Отваряне на уеб приложението';

  @override
  String get deleteAccountConfirmTitle => 'Да изтриете ли акаунта си?';

  @override
  String get deleteAccountConfirmMessage =>
      'Акаунтът ви и всички негови данни ще бъдат изтрити за постоянно. Това не може да бъде отменено.';

  @override
  String get deleteAccountDone => 'Акаунтът ви беше изтрит.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Входът чрез SSO не можа да бъде отворен в системния браузър';

  @override
  String ssoSignInWith(String provider) {
    return 'Вход чрез $provider';
  }

  @override
  String get ssoOrDivider => 'ИЛИ';

  @override
  String get next => 'Напред';

  @override
  String get username => 'Потребителско име';

  @override
  String get usernameHint => 'Въведете потребителското си име';

  @override
  String get password => 'Парола';

  @override
  String get passwordHint => 'Въведете паролата си';

  @override
  String get showPassword => 'Показване на паролата';

  @override
  String get mfaTitle => 'Двуфакторно удостоверяване';

  @override
  String get mfaCode => 'MFA код';

  @override
  String get mfaCodeHint => 'Въведете 6-цифрения код';

  @override
  String get mfaCodeRequired => 'Въведете MFA кода';

  @override
  String get mfaBackupCode => 'Резервен код';

  @override
  String get mfaBackupCodeHint =>
      'Въведете един от 8-символните си резервни кодове';

  @override
  String get mfaUseBackupCode => 'Използване на резервен код';

  @override
  String get mfaUseAuthenticatorCode =>
      'Използване на код от приложение за удостоверяване';

  @override
  String get verify => 'Потвърди';

  @override
  String get signUpLink => 'Нямате акаунт? Регистрирайте се';

  @override
  String get signUpCreateAccount => 'Създаване на акаунт';

  @override
  String get signUpName => 'Име';

  @override
  String get signUpEmail => 'Имейл';

  @override
  String get signUpConfirmPassword => 'Потвърдете паролата';

  @override
  String get signUpPasswordFromEmail =>
      'Ще изберете паролата си чрез връзката, която ще ви изпратим по имейл.';

  @override
  String get signUpInvalidUsername =>
      'Използвайте само латинските букви a–z без диакритика, цифри, точки, тирета и долни черти';

  @override
  String get signUpInvalidEmail => 'Въведете валиден имейл адрес';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Използвайте поне $min знака';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Проверете имейла си. Отворете връзката, изпратена до $email, за да потвърдите адреса си и да изберете парола.';
  }

  @override
  String get signUpAwaitApproval =>
      'Акаунтът ви е създаден. Администратор трябва да го одобри, преди да можете да влезете.';

  @override
  String get signUpReady => 'Акаунтът ви е създаден. Вече можете да влезете.';

  @override
  String get signUpBackToLogin => 'Обратно към входа';

  @override
  String get signUpResendVerification =>
      'Изпрати отново имейла за потвърждение';

  @override
  String get signUpResendSent =>
      'Ако този адрес очаква потвърждение, нов имейл е на път.';

  @override
  String get activityDiscard => 'Отхвърли';

  @override
  String get activityDiscardConfirmMessage =>
      'Това ще изтрие записаните точки на тази дейност.';

  @override
  String get activityDiscardConfirmTitle => 'Да се отхвърли ли дейността?';

  @override
  String get activityLocationPermissionDenied =>
      'За записване на дейност е необходимо разрешение за местоположение.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Разрешението за местоположение е блокирано. Отворете настройките, за да разрешите достъп до местоположението.';

  @override
  String get activityLocationPrecisionRequired =>
      'За записване е необходимо точно местоположение. Отворете настройките, за да разрешите точно местоположение.';

  @override
  String get activityLocationServiceDisabled =>
      'Услугите за местоположение са изключени.';

  @override
  String get activityLocationStreamFailed =>
      'Актуализациите на местоположението спряха неочаквано.';

  @override
  String get activityGpxGenerationFailed =>
      'GPX файлът на дейността не можа да бъде създаден.';

  @override
  String get activityLocalSaveFailed =>
      'Тази дейност не можа да бъде записана на това устройство.';

  @override
  String get activityOpenSettings => 'Отвори настройките';

  @override
  String get activityPause => 'Пауза';

  @override
  String get activityRecordingEmpty => 'Не бяха записани GPS точки.';

  @override
  String get activityRecordingFailed => 'Записването не бе успешно.';

  @override
  String get activityResume => 'Продължи';

  @override
  String get activityRetryUpload => 'Опитай качването отново';

  @override
  String get activityDone => 'Готово';

  @override
  String get activityViewHistory => 'Преглед на историята';

  @override
  String get activityDeleteLocal => 'Изтрий локалното копие';

  @override
  String get activityExportFile => 'Сподели файла на дейността';

  @override
  String get activityExportFileSubject => 'Дейност от Endurain';

  @override
  String get activityDeleteLocalConfirmTitle =>
      'Да се изтрие ли локалната дейност?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Това премахва записа на локалната дейност и файла на дейността от това устройство.';

  @override
  String get activityStart => 'Старт';

  @override
  String get activityTrackingNotificationTitle => 'Записване на дейност';

  @override
  String get activityTrackingNotificationText =>
      'Endurain проследява местоположението ви, за да запише тази дейност.';

  @override
  String get activityStatDistance => 'Разстояние';

  @override
  String get activityStatDuration => 'Време';

  @override
  String get activityStatElapsedTime => 'Изминало време';

  @override
  String get activityStatSpeed => 'Скорост';

  @override
  String get activityStatPace => 'Темпо';

  @override
  String get activityStatMaxSpeed => 'Макс. скорост';

  @override
  String get activityStatElevationGain => 'Изкачване';

  @override
  String get activityStatHeartRate => 'Пулс';

  @override
  String get activityStatAvgHeartRate => 'Ср. пулс';

  @override
  String get activityStatPower => 'Мощност';

  @override
  String get activityStatAvgPower => 'Ср. мощност';

  @override
  String get activityStatCadence => 'Каденс';

  @override
  String get activityStatAvgCadence => 'Ср. каденс';

  @override
  String get activityStop => 'Стоп';

  @override
  String get activityStopAndSave => 'Спри и запиши';

  @override
  String get activityStopConfirmMessage =>
      'Изберете дали да запазите този запис, или да го отхвърлите.';

  @override
  String get activityStopConfirmTitle => 'Да се приключи ли дейността?';

  @override
  String get activityStopping => 'Спиране';

  @override
  String get activityTypeHike => 'Планински преход';

  @override
  String get activityTypeLabel => 'Тип дейност';

  @override
  String get activityTypeOther => 'Друго';

  @override
  String get activityTypeRide => 'Колоездене';

  @override
  String get activityTypeRun => 'Бягане';

  @override
  String get activityTypeWalk => 'Ходене';

  @override
  String get activityTypeTrailRun => 'Бягане по пътеки';

  @override
  String get activityTypeTrackRun => 'Бягане на писта';

  @override
  String get activityTypeGravelRide => 'Гравел колоездене';

  @override
  String get activityTypeMtbRide => 'Планинско колоездене';

  @override
  String get activityTypeCommutingRide => 'Колоездене до работа';

  @override
  String get activityTypeEbikeRide => 'Електрическо колоездене';

  @override
  String get activityTypeEbikeMountainRide =>
      'Планинско електрическо колоездене';

  @override
  String get activityTypeSnowShoeing => 'Ходене със снегоходки';

  @override
  String get activityTypeSailing => 'Ветроходство';

  @override
  String get activityTypeRowing => 'Гребане';

  @override
  String get activityTypeKayaking => 'Каякинг';

  @override
  String get activityTypeStandUpPaddling => 'Гребане правостоящ (SUP)';

  @override
  String get activityTypeSurf => 'Сърф';

  @override
  String get activityTypeWindsurf => 'Уиндсърф';

  @override
  String get activityTypeOpenWaterSwimming => 'Плуване на открито';

  @override
  String get activityTypeAlpineSki => 'Алпийски ски';

  @override
  String get activityTypeNordicSki => 'Ски бягане';

  @override
  String get activityTypeSnowboard => 'Сноуборд';

  @override
  String get activityTypeIceSkate => 'Пързаляне с кънки';

  @override
  String get activityTypeInlineSkating => 'Ролкови кънки';

  @override
  String get activityTypeGroupRunning => 'Бягане';

  @override
  String get activityTypeGroupCycling => 'Колоездене';

  @override
  String get activityTypeGroupWalking => 'Ходене и преходи';

  @override
  String get activityTypeGroupWater => 'Водни спортове';

  @override
  String get activityTypeGroupWinter => 'Зимни спортове';

  @override
  String get activityTypeMore => 'Още активности';

  @override
  String get activityUploadFailed => 'Качването не бе успешно';

  @override
  String get activityUploadCleanupFailed =>
      'Качено, но почистването не бе успешно';

  @override
  String get activityUploadReady => 'Готово за качване';

  @override
  String get activityUploadAwaitingSignIn =>
      'Запазено на това устройство. Ще бъде качено, след като влезете.';

  @override
  String get activityUploaded => 'Качено';

  @override
  String get activityUploading => 'Качване';

  @override
  String get activityUploadStatusPending => 'Чакащо';

  @override
  String get activityUploadStatusUploaded => 'Качено';

  @override
  String get activityUploadStatusFailed => 'Неуспешно';

  @override
  String get activityHistoryTitle => 'История на дейностите';

  @override
  String get activityHistorySettingsSubtitle =>
      'Завършени дейности, записани на това устройство';

  @override
  String get activityRetainUploadedFiles =>
      'Запазвай качените файлове на дейности';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Записва завършените файлове на дейности в частното хранилище на приложението след качване.';

  @override
  String get activityAutoPauseTitle => 'Автоматична пауза';

  @override
  String get activityAutoPauseSubtitle =>
      'Автоматична пауза, когато спрете да се движите';

  @override
  String get activityAutoPauseToggleLabel => 'Автоматична пауза';

  @override
  String get activityAutoPauseToggleDescription =>
      'Записът се поставя на пауза автоматично, когато спрете да се движите, и се възобновява, щом отново започнете да се движите.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Изберете колко дълго да чака без движение, преди да постави записа на пауза.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Приложението за Wear OS също използва тази настройка. То прави пауза веднага щом спрете, без забавянето. Автоматичната пауза работи само за дейности, които часовникът поддържа. Тренировка, която вече е започнала на часовника, запазва настройката, с която е стартирана.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Приложението за Apple Watch също използва тези настройки. Тренировка, която вече е започнала на часовника, запазва настройката, с която е стартирана.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds секунди';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Пулс от Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Записва пулса от устройства като AirPods Pro 3. Тогава стартирането на запис прекратява тренировка в друго приложение. Не се използва, докато е свързан Bluetooth сензор за пулс.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Да се използва ли пулсът от Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Така се записва пулсът от устройства като AirPods Pro 3. iOS го позволява само докато Endurain изпълнява тренировка, което прекратява тренировка в друго приложение. Можете да промените това по-късно в Настройки > Сензори.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Използване на пулса';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Да не се използва';

  @override
  String get activityAutoPausedIndicator => 'Автоматична пауза';

  @override
  String get activityPausedIndicator => 'На пауза';

  @override
  String get activityLiveActivityStale =>
      'Отворете Endurain, за да продължи записът';

  @override
  String get startCountdownSettingsTitle => 'Обратно броене преди старт';

  @override
  String get startCountdownSettingsSubtitle =>
      'Обратно броене преди началото на записа';

  @override
  String get startCountdownToggleLabel => 'Броене преди старт';

  @override
  String get startCountdownToggleDescription =>
      'Дава ви време да приберете телефона, преди записът да започне.';

  @override
  String get startCountdownDurationHelperText =>
      'Изберете колко дълго трае обратното броене.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds секунди';
  }

  @override
  String get startCountdownVoiceLabel => 'Изговаряне на обратното броене';

  @override
  String get startCountdownVoiceDescription =>
      'Изговаря последните секунди и съобщава, когато записът е започнал.';

  @override
  String get activityStartCountdownTitle => 'Записът започва след';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Оставащи секунди: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Старт сега';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds с';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Записът започна';

  @override
  String get audioAnnouncementsAutoPaused => 'Записът е поставен на пауза';

  @override
  String get audioAnnouncementsAutoResumed => 'Записът е възобновен';

  @override
  String get activityHistoryEmpty =>
      'Няма завършени дейности, записани на това устройство.';

  @override
  String get activityHistoryLoadFailed =>
      'Локалните дейности не можаха да бъдат заредени.';

  @override
  String get activityHistoryRefresh => 'Опресни';

  @override
  String get activityHistoryLocalActivities => 'Локални дейности';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Продължителност: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Разстояние: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Качване: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Зареди още';

  @override
  String get activityHistoryDetailsTitle => 'Подробности за дейността';

  @override
  String get activityHistoryDetailsMissing =>
      'Тази локална дейност вече не е налична.';

  @override
  String get activityHistorySummary => 'Обобщение';

  @override
  String get activityHistoryActions => 'Действия';

  @override
  String get activityHistoryType => 'Тип';

  @override
  String get activityHistoryStartedAt => 'Начало';

  @override
  String get activityHistoryEndedAt => 'Край';

  @override
  String get activityHistoryDurationLabel => 'Продължителност';

  @override
  String get activityHistoryDistanceLabel => 'Разстояние';

  @override
  String get activityHistoryAverageSpeed => 'Средна скорост';

  @override
  String get activityHistoryPointCount => 'GPS точки';

  @override
  String get activityHistoryUploadStatusLabel => 'Качване';

  @override
  String get activityHistoryFileStatus => 'Файл на дейността';

  @override
  String get activityRouteMapSemanticsLabel =>
      'Карта на маршрута на активността';

  @override
  String get activityHistoryFileAvailable => 'Записано на това устройство';

  @override
  String get activityHistoryFileMissing => 'Не е налично на това устройство';

  @override
  String get recordTab => 'Запис';

  @override
  String get myLocation => 'Моето местоположение';

  @override
  String get mapSemanticsLabel =>
      'Карта на местоположението ви и записания маршрут';

  @override
  String get settingsTab => 'Настройки';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® е регистрирана търговска марка на João Vitória Silva';

  @override
  String get settingsScreen => 'Настройки';

  @override
  String get settingsSectionAccount => 'Акаунт';

  @override
  String get settingsSectionGeneral => 'Общи';

  @override
  String get settingsSectionRecording => 'Записване';

  @override
  String get settingsSectionDevices => 'Устройства и интеграции';

  @override
  String get settingsSectionData => 'Данни';

  @override
  String get settingsSectionPrivacySupport => 'Поверителност и поддръжка';

  @override
  String get deviceAccessTitle => 'Достъп до устройството';

  @override
  String get deviceAccessSubtitle =>
      'Управлявайте достъпа до местоположението и здравните данни';

  @override
  String get deviceAccessLocationSection => 'Местоположение';

  @override
  String get deviceAccessHealthSection => 'Здравни данни';

  @override
  String get deviceAccessLocationTitle => 'Достъп до местоположение';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Достъп до Bluetooth';

  @override
  String get deviceAccessBluetoothAllowed => 'Разрешено';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth е изключен';

  @override
  String get deviceAccessBluetoothBlocked => 'Блокирано в системните настройки';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Не е разрешено';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Не е налично на това устройство';

  @override
  String get deviceAccessChecking => 'Достъпът се проверява...';

  @override
  String get deviceAccessLocationServicesOff =>
      'Услугите за местоположение са изключени';

  @override
  String get deviceAccessLocationAlways => 'Разрешено през цялото време';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Разрешено при използване на приложението';

  @override
  String get deviceAccessLocationApproximate =>
      'Разрешено, само приблизително местоположение';

  @override
  String get deviceAccessLocationBlocked => 'Блокирано в системните настройки';

  @override
  String get deviceAccessLocationNotAllowed => 'Не е разрешено';

  @override
  String get deviceAccessHealthUnavailable => 'Не е налично на това устройство';

  @override
  String get deviceAccessHealthRequired => 'Изисква се Health Connect';

  @override
  String get deviceAccessHealthSetUp => 'Достъпът до здравни данни е настроен';

  @override
  String get deviceAccessHealthNeedsAttention => 'Достъпът изисква внимание';

  @override
  String get deviceAccessHealthNotAllowed => 'Не е разрешено';

  @override
  String get language => 'Език';

  @override
  String get languageSystemDefault => 'Системна по подразбиране';

  @override
  String get serverSettings => 'Сървър';

  @override
  String get signInConnectServer => 'Вход';

  @override
  String get signInConnectServerSubtitle =>
      'Записвайте офлайн сега и синхронизирайте дейностите си по-късно';

  @override
  String get serverSettingsTitle => 'Настройки на сървъра';

  @override
  String connectedToServer(String server) {
    return 'Свързан към $server';
  }

  @override
  String get loggedIn => 'Влезли сте';

  @override
  String get serverNotSecure => 'Не е защитено (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Сървърът ви Endurain трябва да бъде обновен до $minimumVersion или по-нова версия. Дотогава активностите остават на този телефон и се качват след обновяването.';
  }

  @override
  String get serverSignInHintBanner =>
      'Активностите се запазват на този телефон. Влезте в своя сървър Endurain, за да ги качите.';

  @override
  String get serverSignInHintDismiss => 'Скрий';

  @override
  String get notConfigured => 'Не е конфигурирано';

  @override
  String get notLoggedIn => 'Не сте влезли';

  @override
  String get serverUrl => 'URL адрес на сървъра';

  @override
  String get serverProtocol => 'Протокол';

  @override
  String get serverUrlHint => 'primer.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Влизане в $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Незащитена връзка';

  @override
  String get warnHttpServerUrlMessage =>
      'Този URL адрес на сървъра използва обикновен HTTP. Данните ви за вход и данните ви ще бъдат предадени без криптиране. Продължете само ако разбирате и приемате риска.';

  @override
  String get warnHttpServerUrlConfirm => 'Продължи въпреки това';

  @override
  String get tileServerUrl => 'URL адрес на сървъра за картови плочки';

  @override
  String get mapTilesSettingsTitle => 'Картови плочки';

  @override
  String get mapTilesSettingsSubtitle =>
      'Сървър за плочки, използван за картите';

  @override
  String get mapTilesSettingsNote =>
      'Важи, докато сте свързани с този сървър. При повторно влизане се заменя с настройката за плочки на вашия сървър, ако има такава.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Настройката за картови плочки не можа да се зареди.';

  @override
  String get tryAgain => 'Опитай отново';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Различен хост на сървъра за плочки';

  @override
  String get tileServerHostWarningMessage =>
      'Хостът на сървъра за плочки се различава от хоста на вашия сървър Endurain. Плочките ще се зареждат от сървър на трета страна. Искате ли да продължите?';

  @override
  String get savedSuccessfully => 'Настройките са записани успешно';

  @override
  String get diagnostics => 'Диагностика';

  @override
  String get diagnosticsSubtitle => 'Локален контекст на сривове';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Политика за поверителност';

  @override
  String get privacyPolicySubtitle => 'Как Endurain обработва вашите данни';

  @override
  String get openLinkFailed => 'Връзката не може да бъде отворена';

  @override
  String get diagnosticsTitle => 'Диагностика';

  @override
  String get diagnosticsCollection => 'Събиране';

  @override
  String get diagnosticsEnable => 'Събиране на диагностика';

  @override
  String get diagnosticsEnableSubtitle =>
      'Съхранявайте последните събития и грешки на приложението на това устройство';

  @override
  String get diagnosticsDisabled =>
      'Събирането на диагностика е изключено. Включете го, за да започнете да записвате събития и грешки на приложението на това устройство.';

  @override
  String get diagnosticsEmpty => 'Все още не са събрани диагностични данни.';

  @override
  String get diagnosticsCopy => 'Копирай';

  @override
  String get diagnosticsCopied => 'Диагностиката е копирана';

  @override
  String get diagnosticsClear => 'Изчисти';

  @override
  String get diagnosticsCleared => 'Диагностиката е изчистена';

  @override
  String get diagnosticsSummary => 'Обобщение';

  @override
  String get diagnosticsLastUpdated => 'Последно обновено';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Събития: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Грешки: $count';
  }

  @override
  String get diagnosticsEvents => 'Събития';

  @override
  String get diagnosticsNoEvents => 'Няма записани събития';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Събитие: $event';
  }

  @override
  String get diagnosticsErrors => 'Грешки';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Грешка: $type';
  }

  @override
  String get diagnosticsActions => 'Действия';

  @override
  String get diagnosticsRawReport => 'Необработен отчет';

  @override
  String get healthSyncSettingsTitle => 'Синхронизиране на здравни данни';

  @override
  String get healthSyncSettingsSubtitle =>
      'Импортирайте тренировки от вашата здравна платформа';

  @override
  String get healthSyncScreenTitle => 'Синхронизиране на здравни данни';

  @override
  String get healthAccessScreenTitle => 'Достъп до здравни данни';

  @override
  String get healthAccessSettingsSubtitle =>
      'Запис на тренировки и импортиране на тренировки';

  @override
  String get healthAccessSaveSection => 'Запис';

  @override
  String get healthAccessImportSection => 'Импортиране';

  @override
  String get healthAccessImportSignedOut =>
      'Влезте в сървър на Endurain, за да импортирате тренировки.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS не съобщава на приложенията дали могат да четат данни от Здраве. Ако при импортиране липсват тренировки, проверете достъпа за четене на Endurain в приложението Здраве.';

  @override
  String get healthAccessHowToChange => 'Как да промените достъпа';

  @override
  String get healthAccessHowToChangeIos =>
      'Отворете приложението Здраве, докоснете профилната си снимка, след това Приложения и услуги и изберете Endurain. Включете какво може да споделя Endurain, за да записва тренировките ви, и какво може да чете, за да импортира тренировките ви.';

  @override
  String get healthAccessAllow => 'Разрешаване на достъп';

  @override
  String get healthAccessWorkouts => 'Тренировки';

  @override
  String get healthAccessWorkoutRoutes => 'Тренировъчни маршрути';

  @override
  String get healthAccessHeartRate => 'Сърдечна честота';

  @override
  String get healthAccessDistance => 'Разстояние';

  @override
  String get healthAccessEnergy => 'Изразходвана енергия';

  @override
  String get healthAccessAllowed => 'Разрешено';

  @override
  String get healthAccessNeedsAttention => 'Изисква внимание';

  @override
  String get healthAccessManagedBySystem =>
      'Управлява се в системните настройки';

  @override
  String get healthAccessBlockedTitle => 'Разрешете достъп в Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect спира да пита, след като достъпът е отказан два пъти. Отворете Health Connect, за да разрешите на Endurain да записва и чете тренировки, маршрути, разстояние и пулс.';

  @override
  String get healthAccessOpenHealthConnect => 'Отвори Health Connect';

  @override
  String get healthSyncAuthorize => 'Започване на импортирането';

  @override
  String get healthSyncInstallProvider => 'Инсталирай Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect е необходим за синхронизиране на тренировки. Инсталирайте го, за да продължите.';

  @override
  String get healthSyncUnsupported =>
      'Синхронизирането на здравни данни не е налично на това устройство.';

  @override
  String get healthSyncSelectAll => 'Избери всички';

  @override
  String get healthSyncClearSelection => 'Изчисти избора';

  @override
  String healthSyncImportSelected(int count) {
    return 'Импортирай избраните ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортирани са $count тренировки.',
      one: 'Импортирана е $count тренировка.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Без GPS маршрут';

  @override
  String get healthSyncRouteWithheldLabel => 'Нужен е достъп до маршрута';

  @override
  String get healthSyncEmptyState =>
      'Няма намерени тренировки в избрания период.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Ако липсва тренировка, проверете в приложението Здраве дали Endurain има разрешение да чете тренировките. iOS не уведомява Endurain, когато този достъп е изключен.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Някои тренировки не могат да се импортират, докато не бъде предоставен достъп до маршрутите на упражненията. Отворете Health Connect → Разрешения и разрешете на Endurain достъп до маршрутите на упражненията.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Тренировките на открито без GPS маршрут се качват без карта. Ако Здраве показва маршрут за някоя от тях, отворете профила си в приложението Здраве, след това Приложения и услуги, изберете Endurain и включете Тренировъчни маршрути.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Възможно е някои по-стари тренировки да липсват. Ако не разрешите „Достъп до минали данни“, Health Connect споделя само тренировки от 30 дни преди първия път, когато сте дали достъп на Endurain, насам.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'По-старите тренировки не се показват, защото Endurain може да чете само скорошната ви история в Здраве. За да ги импортирате, отворете приложението Здраве, докоснете профилната си снимка, след това Приложения и услуги, изберете Endurain и му позволете да чете цялата ви история.';

  @override
  String get healthSyncReviewAccess => 'Прегледай достъпа';

  @override
  String get healthSyncAutoSyncTitle => 'Автоматично импортиране';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Нови тренировки – при отваряне на приложението и, ако е разрешено, във фонов режим.';

  @override
  String get healthSyncStopImporting => 'Спиране на импортирането';

  @override
  String get healthSyncStopImportingTitle =>
      'Да се спре ли импортирането на тренировки?';

  @override
  String get healthSyncStopImportingMessage =>
      'Автоматичното импортиране се изключва и този телефон забравя кои тренировки е импортирал за този сървър. Импортираните активности остават в историята ви, а Endurain запазва достъпа си до здравни данни.';

  @override
  String get healthSyncBadgeNonImportable => 'Не може да се импортира';

  @override
  String get healthSaveToggleLabel => 'Запис на тренировките';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Всяка тренировка, записана на този iPhone, се добавя в Apple Health с маршрута, разстоянието и пулса. Apple Watch записва своите тренировки сам.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Всяка тренировка, записана на този телефон или на часовника с Wear OS, се добавя в Health Connect с маршрута, разстоянието и пулса.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain няма разрешение да записва тренировки.';

  @override
  String get healthSyncViewAvailable => 'Налични';

  @override
  String get healthSyncViewImported => 'Импортирани';

  @override
  String get healthSyncDateRange => 'Период на тренировките';

  @override
  String get healthSyncRange30Days => 'Последните 30 дни';

  @override
  String get healthSyncRange3Months => 'Последните 3 месеца';

  @override
  String get healthSyncRange6Months => 'Последните 6 месеца';

  @override
  String get healthSyncRangeYear => 'Последната година';

  @override
  String get healthSyncRangeAll => 'Цялата история';

  @override
  String get healthSyncRangeCustom => 'Персонализиран период';

  @override
  String get healthSyncImportedEmpty =>
      'Няма импортирани тренировки за тази връзка.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Импортирано: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Възстанови';

  @override
  String get healthTab => 'Здраве';

  @override
  String get healthGroupRecovery => 'Възстановяване';

  @override
  String get healthGroupBody => 'Тяло';

  @override
  String get healthGroupHabits => 'Ежедневни навици';

  @override
  String get healthMetricSleep => 'Сън';

  @override
  String get healthMetricRestingHeartRate => 'Пулс в покой';

  @override
  String get healthMetricOvernightHrv => 'HRV през нощта';

  @override
  String get healthMetricSkinTemperature => 'Кожна температура';

  @override
  String get healthMetricWeight => 'Тегло';

  @override
  String get healthMetricSteps => 'Стъпки';

  @override
  String get healthMetricWater => 'Вода';

  @override
  String get healthMetricFasting => 'Гладуване';

  @override
  String get healthMetricBowelMovements => 'Дефекации';

  @override
  String get healthFromBaseline => 'Спрямо обичайната ви стойност';

  @override
  String get healthNoDataToday => 'Няма данни за днес';

  @override
  String get healthNoDataYet => 'Все още няма данни';

  @override
  String healthTarget(String value) {
    return 'Цел: $value';
  }

  @override
  String get healthNoTarget => 'Няма цел';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent от $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Днес';

  @override
  String get healthYesterday => 'Вчера';

  @override
  String healthCountToday(String count) {
    return 'Днес: $count';
  }

  @override
  String get healthLastFast => 'Последно гладуване';

  @override
  String get healthNotFasting => 'Не гладувате';

  @override
  String get healthRangeWeek => '7 дни';

  @override
  String get healthRangeMonth => '30 дни';

  @override
  String get healthRangeQuarter => '90 дни';

  @override
  String get healthRangeYear => 'Година';

  @override
  String get healthRangeAll => 'Всичко';

  @override
  String healthAveragePerDay(String period) {
    return 'Средно на ден, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Средно, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Последна стойност, $day';
  }

  @override
  String get healthBestDay => 'Най-добър ден';

  @override
  String get healthBestWeek => 'Най-добра седмица';

  @override
  String get healthBestMonth => 'Най-добър месец';

  @override
  String get healthLongestNight => 'Най-дълга нощ';

  @override
  String get healthLowest => 'Минимум';

  @override
  String get healthHighest => 'Максимум';

  @override
  String get healthDaysOnTarget => 'Дни с постигната цел';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count от $total';
  }

  @override
  String get healthWeightChange => 'Промяна';

  @override
  String get healthBodyFat => 'Телесни мазнини';

  @override
  String get healthDays => 'Дни';

  @override
  String get healthNights => 'Нощи';

  @override
  String get healthEntries => 'Записи';

  @override
  String get healthFasts => 'Гладувания';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count други източника',
      one: '$count друг източник',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Въведено в Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin чрез $app';
  }

  @override
  String get healthSourceUnnamed => 'Източник без име';

  @override
  String get healthWeeklyAverages =>
      'Всяка точка е средният ден от една седмица.';

  @override
  String get healthMonthlyAverages =>
      'Всяка точка е средният ден от един месец.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сървърът ви показва здравните данни за последните $count дни.',
      one: 'Сървърът ви показва здравните данни за последния $count ден.',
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
    return '$metric, $period. Средно $average, минимум $lowest, максимум $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, скорошна тенденция';
  }

  @override
  String get healthNoRecords => 'Няма записи за този период';

  @override
  String get healthGuestTitle => 'Здравните ви данни на едно място';

  @override
  String get healthGuestMessage =>
      'Влезте в сървър на Endurain, за да видите своя сън, тегло, стъпки и още.';

  @override
  String get healthServerTooOldTitle => 'Обновете сървъра си';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Здравните ви данни ще се показват тук, след като сървърът ви бъде обновен. В момента той използва Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Все още няма здравни данни';

  @override
  String get healthLoadFailedTitle =>
      'Здравните ви данни не можаха да се заредят';

  @override
  String get healthRefreshFailed =>
      'Обновяването не бе успешно. Тези стойности са отпреди.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Сън, $start–$end';
  }

  @override
  String get healthAsleep => 'Сън';

  @override
  String healthSleepScore(String score) {
    return 'Оценка: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Оценка: $score, изчислена от Endurain';
  }

  @override
  String get healthStageAwake => 'Буден';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Лек';

  @override
  String get healthStageDeep => 'Дълбок';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пъти',
      one: '$count път',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Фази на съня, от $start до $end';
  }

  @override
  String get healthDuringTheNight => 'През нощта';

  @override
  String get healthHeartRate => 'Пулс';

  @override
  String get healthBloodOxygen => 'Кислород в кръвта';

  @override
  String get healthBreathing => 'Дишане';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low до $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Минимум: $value';
  }

  @override
  String get healthHrvBalanced => 'Балансиран';

  @override
  String get healthHrvUnbalanced => 'Небалансиран';

  @override
  String get healthHrvLow => 'Нисък';

  @override
  String get healthHrvPoor => 'Лош';

  @override
  String get healthFastInProgress => 'Гладуване в ход';

  @override
  String healthFastStarted(String time) {
    return 'Начало: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Достигате целта си: $time';
  }

  @override
  String get healthFastTargetReached => 'Целта е постигната';

  @override
  String get healthFastTotal => 'Гладувания';

  @override
  String get healthFastStreak => 'Текуща серия';

  @override
  String get healthFastLongestStreak => 'Най-дълга серия';

  @override
  String get healthFastAverage => 'Средна продължителност';

  @override
  String get healthFastTime => 'Общо време';

  @override
  String get healthFastCompletion => 'Завършени';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дни',
      one: '$count ден',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Едно хранене на ден';

  @override
  String get healthFastCustom => 'Персонализирано';

  @override
  String get healthFastStatusInProgress => 'В ход';

  @override
  String get healthFastStatusCompleted => 'Завършено';

  @override
  String get healthFastStatusBroken => 'Прекъснато';

  @override
  String get healthFastStatusCancelled => 'Отменено';

  @override
  String get healthFastsEmpty => 'Все още няма гладувания';

  @override
  String healthBristolType(String type) {
    return 'Тип $type по Бристол';
  }

  @override
  String get healthStoolBrown => 'Кафяв';

  @override
  String get healthStoolDarkBrown => 'Тъмнокафяв';

  @override
  String get healthStoolLightBrown => 'Светлокафяв';

  @override
  String get healthStoolYellow => 'Жълт';

  @override
  String get healthStoolGreen => 'Зелен';

  @override
  String get healthStoolBlack => 'Черен';

  @override
  String get healthStoolRed => 'Червен';

  @override
  String get healthStoolWhite => 'Бял';

  @override
  String healthWaterOwnNow(String value) {
    return 'Досега $value';
  }

  @override
  String get healthAddComposition => 'Добавяне на телесен състав';

  @override
  String get healthAddStages => 'Добавяне на фази на съня';

  @override
  String get healthEnterTotal => 'Въвеждане на общо количество';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Това е в бъдещето.';

  @override
  String get healthWaterTotal => 'Общо за деня';

  @override
  String get healthFastLength => 'Продължителност';

  @override
  String get healthOrderUnsavedTitle => 'Да се отхвърли ли новият ред?';

  @override
  String get healthOrderUnsavedMessage => 'Все още не сте го записали.';

  @override
  String get healthLogTitle => 'Какво искате да запишете?';

  @override
  String get healthLogEntry => 'Добавяне на запис';

  @override
  String healthLogMetric(String metric) {
    return 'Запис: $metric';
  }

  @override
  String get healthEditEntry => 'Редактиране на записа';

  @override
  String get healthDeleteEntry => 'Изтриване на записа';

  @override
  String get healthDeleteTitle => 'Да се изтрие ли този запис?';

  @override
  String get healthDeleteMessage =>
      'Ще бъде изтрит от сървъра ви. Това действие не може да бъде отменено.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Изтрива се от сървъра ви, но не и от $source. Това действие не може да бъде отменено.';
  }

  @override
  String get healthDelete => 'Изтрий';

  @override
  String get healthDay => 'Ден';

  @override
  String get healthWokeUpOn => 'Ден на събуждане';

  @override
  String get healthEmptyMessage =>
      'Добавете първия си запис или импортирайте това, което телефонът ви вече има.';

  @override
  String healthSaveValue(String value) {
    return 'Запиши $value';
  }

  @override
  String get healthFieldRequired => 'Въведете стойност.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Въведете стойност от $lowest до $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Записва се като ваш запис. Тогава Endurain го използва вместо стойността от $source, освен ако не поставите $source на първо място в реда на източниците си.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return 'Досега $value, от $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Телесна вода';

  @override
  String get healthMuscleMass => 'Мускулна маса';

  @override
  String get healthBoneMass => 'Костна маса';

  @override
  String get healthFellAsleep => 'Заспиване';

  @override
  String get healthWokeUp => 'Събуждане';

  @override
  String get healthTimeAsleep => 'Време в сън';

  @override
  String get healthHours => 'Часове';

  @override
  String get healthMinutes => 'Минути';

  @override
  String get healthSleepTooLong => 'Това е по-дълго от самата нощ.';

  @override
  String get healthStagesTooLong =>
      'Дълбокият, лекият и REM сънят заедно надхвърлят времето в сън.';

  @override
  String get healthNotSet => 'Не е зададено';

  @override
  String get healthDateTime => 'Дата и час';

  @override
  String get healthStoolType => 'Тип по Бристолската скала';

  @override
  String get healthBristol1 => '1. Отделни твърди топчета';

  @override
  String get healthBristol2 => '2. Наденицовидни, на бучки';

  @override
  String get healthBristol3 => '3. Наденицовидни с пукнатини';

  @override
  String get healthBristol4 => '4. Наденицовидни, гладки и меки';

  @override
  String get healthBristol5 => '5. Меки парчета с ясни краища';

  @override
  String get healthBristol6 => '6. Кашави, с неравни краища';

  @override
  String get healthBristol7 => '7. Течни';

  @override
  String get healthStoolColor => 'Цвят';

  @override
  String get healthNotes => 'Бележки';

  @override
  String get healthStartFast => 'Започване на гладуване';

  @override
  String get healthEditFast => 'Редактиране на гладуването';

  @override
  String get healthFastType => 'Вид гладуване';

  @override
  String get healthFastStart => 'Начало';

  @override
  String get healthFastEnd => 'Край';

  @override
  String get healthFastResult => 'Резултат';

  @override
  String get healthFastEndBeforeStart => 'Краят трябва да е след началото.';

  @override
  String get healthCompleteFast => 'Завърши гладуването';

  @override
  String get healthBreakFast => 'Прекъсни по-рано';

  @override
  String get healthBreakFastTitle => 'Да се прекъсне ли гладуването по-рано?';

  @override
  String get healthBreakFastMessage =>
      'Приключва сега и се записва като прекъснато.';

  @override
  String get healthCancelFast => 'Отмени гладуването';

  @override
  String get healthCancelFastTitle => 'Да се отмени ли това гладуване?';

  @override
  String get healthCancelFastMessage =>
      'Приключва сега и се записва като отменено.';

  @override
  String get healthKeepFasting => 'Продължи гладуването';

  @override
  String get healthSetTarget => 'Задаване на цел';

  @override
  String healthTargetTitle(String metric) {
    return 'Цел: $metric';
  }

  @override
  String get healthTargetPerDay => 'На ден';

  @override
  String get healthTargetHint => 'Оставете празно, ако не искате цел.';

  @override
  String get healthUsed => 'Използва се';

  @override
  String get healthDaySourcesNote =>
      'Endurain използва първия източник от вашия ред, който има стойност.';

  @override
  String get healthChangeOrder => 'Промяна на реда на източниците';

  @override
  String get healthSources => 'Източници';

  @override
  String get healthSourcesSubtitle =>
      'Откъде идват данните ви и кое се използва с предимство';

  @override
  String get healthSourcesOrderNote =>
      'Когато за един ден има няколко стойности, се използва първият източник тук, който има стойност. Това важи и за минали дни.';

  @override
  String get healthSaveOrder => 'Запиши реда';

  @override
  String get healthOrderSaved => 'Редът е записан.';

  @override
  String get healthYourSources => 'Вашите източници';

  @override
  String healthSourceSince(String date) {
    return 'От $date';
  }

  @override
  String get healthRenameSource => 'Преименуване на източника';

  @override
  String get healthSourceName => 'Име';

  @override
  String get healthSourceNameHint =>
      'Оставете празно, за да се използва собственото име на приложението.';

  @override
  String get sensorsTitle => 'Сензори';

  @override
  String get sensorsSettingsSubtitle => 'Пулсомери и други външни сензори';

  @override
  String get sensorsHeartRateSection => 'Пулс';

  @override
  String get sensorsHeartRateHelp =>
      'Сдвоете Bluetooth пулсомер, за да виждате пулса си на живо.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth е изключен. Включете го, за да свържете сензор.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Разрешете достъпа до Bluetooth, за да свържете сензор.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Това устройство не поддържа Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Търсене на сензори';

  @override
  String get sensorsScanning => 'Търсене…';

  @override
  String get sensorsStopScan => 'Спиране';

  @override
  String get sensorsNoDevices => 'Все още не са намерени сензори за пулс.';

  @override
  String get sensorsAvailableSection => 'Налични сензори';

  @override
  String get sensorsSavedSection => 'Запазен сензор';

  @override
  String get sensorsConnect => 'Свързване';

  @override
  String get sensorsConnecting => 'Свързване…';

  @override
  String get sensorsConnected => 'Свързан';

  @override
  String get sensorsDisconnect => 'Прекъсване';

  @override
  String get sensorsForget => 'Забравяне';

  @override
  String get sensorsConnectionFailed =>
      'Свързването е неуспешно. Опитайте отново.';

  @override
  String get sensorsPermissionRequired =>
      'За намиране на сензори е необходимо разрешение за Bluetooth.';

  @override
  String get sensorsUnknownDevice => 'Неизвестен сензор';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Мощност';

  @override
  String get sensorsPowerHelp =>
      'Сдвоете Bluetooth измервател на мощност, за да виждате мощността си на живо.';

  @override
  String get sensorsNoPowerDevices =>
      'Все още не са намерени измерватели на мощност.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Каденс';

  @override
  String get sensorsCadenceHelp =>
      'Сдвоете Bluetooth сензор за каденс, за да виждате каденса си на живо.';

  @override
  String get sensorsNoCadenceDevices =>
      'Все още не са намерени сензори за каденс.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Дистанционно докладване за сривове';

  @override
  String get diagnosticsRemoteEnable => 'Изпращане на доклади за сривове';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Изпращайте доклади за сривове и грешки към диагностичен сървър. Това е независимо от локалната диагностика; можете да включите и двете, едното или нищо.';

  @override
  String get diagnosticsRemoteActive => 'Изпращат се доклади за сривове';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Дистанционното докладване за сривове не е налично в тази версия.';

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
    return '$value км/ч';
  }

  @override
  String unitMilesPerHour(String value) {
    return '$value ми/ч';
  }

  @override
  String unitMinutesPerKilometer(String value) {
    return '$value мин/км';
  }

  @override
  String unitMinutesPerMile(String value) {
    return '$value мин/ми';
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
    return '$value кг';
  }

  @override
  String unitPound(String value) {
    return '$value фунта';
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
    return '$value/мин';
  }

  @override
  String durationHoursMinutes(String hours, String minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String durationHours(String hours) {
    return '$hours ч';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes мин';
  }

  @override
  String get unitsTitle => 'Мерни единици';

  @override
  String get unitsSubtitle =>
      'Единици за разстояние, скорост, надморска височина и тегло';

  @override
  String get unitsSystemDefault => 'Според региона на устройството';

  @override
  String get unitsMetric => 'Метрични (км, кг)';

  @override
  String get unitsImperial => 'Имперски (ми, фунта)';

  @override
  String get errorInsecureRedirectRejected =>
      'Сървърът се опита да пренасочи към незащитена връзка. Заявката беше блокирана, за да защити данните ви за вход.';

  @override
  String get errorTooManyRedirects =>
      'Сървърът пренасочи твърде много пъти. Проверете адреса на сървъра.';

  @override
  String get audioAnnouncementsTitle => 'Аудио известия';

  @override
  String get audioAnnouncementsSubtitle =>
      'Гласови известия за разстояние, време, темпо или скорост';

  @override
  String get audioAnnouncementsMasterSwitch =>
      'Обявявай напредъка на тренировката';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Изговаря разстоянието, времето, темпото или скоростта по време на запис';

  @override
  String get audioAnnouncementsDuckSwitch =>
      'Намалявай друг звук по време на говорене';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Временно намалява силата на друг звук по време на всяко известие';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Съобщения при тези активности';

  @override
  String get audioAnnouncementsByDistance => 'Разстояние';

  @override
  String get audioAnnouncementsByTime => 'Време';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'На всеки $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'На всеки $minutes мин';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Намали интервала';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Увеличи интервала';

  @override
  String get audioAnnouncementsPreview => 'Прослушване';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Прослушването на съобщения не е налично на това устройство';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Промените важат за следващия ви запис.';

  @override
  String get recordingViewStats => 'Статистика';

  @override
  String get activitySplitCurrent => 'Текущ интервал';

  @override
  String get activitySplitLast => 'Последен интервал';

  @override
  String get activityLap => 'Обиколка';

  @override
  String activityLapNumber(int number) {
    return 'Обиколка $number';
  }

  @override
  String get activityLapLast => 'Последна обиколка';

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
  String get activityLapsHeading => 'Обиколки';

  @override
  String get recordingScreenSettingsTitle => 'Екран за запис';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Какво показва записът при стартиране';

  @override
  String get recordingScreenSettingsDescription =>
      'Изберете изгледа, с който започва нов запис. Можете да превключвате между статистиката и картата по всяко време; превключването не променя тази настройка.';

  @override
  String get splitSettingsTitle => 'Интервали';

  @override
  String get splitSettingsSubtitle => 'Дължина на интервала за всяка активност';

  @override
  String get splitSettingsDescription =>
      'Интервалите се показват по време на запис, а съобщенията се изговарят в края на всеки интервал.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Любими активности';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'Активностите, показани първи';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Тези четири активности се показват първи, когато избирате активност, в приложението и на часовника ви. Останалите са в „Още активности“.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Любима $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Съобщенията се изговарят в края на всеки интервал. Задайте дължината му в Интервали.';

  @override
  String get recordingViewMap => 'Карта';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Разстояние $distance. Време $duration. Обиколка: $lapMetric. Общо: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Няма темпо';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value на километър';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value на миля';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Обиколка $lap. Време $duration. Разстояние $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Влезте отново, за да импортирате здравните си данни.';

  @override
  String get errorHealthDataImportFailed =>
      'Здравните ви данни не можаха да бъдат импортирани. Опитайте отново.';

  @override
  String get errorHealthDataRefused => 'Сървърът не прие тази стойност.';

  @override
  String get errorHealthDataSourceLimit =>
      'Профилът ви вече съдържа здравни данни от максималния брой приложения, който сървърът приема. Не могат да се импортират данни от ново приложение.';

  @override
  String get healthDataTitle => 'Дневни здравни данни';

  @override
  String get healthDataSettingsSubtitle =>
      'Импортиране на стъпки, сън, тегло и вода';

  @override
  String healthDataSetupIntro(String store) {
    return 'Изберете какво Endurain може да чете от $store и да изпраща към вашия сървър. Нищо не се изпраща, докато не започнете импортиране или не включите автоматичното импортиране.';
  }

  @override
  String get healthDataTotalPerDay => 'Общо за деня';

  @override
  String get healthDataSleepAndRecovery => 'Сън и възстановяване';

  @override
  String get healthDataSleepDescription =>
      'Фази, пулс, пулс в покой, HRV, кислород в кръвта, дишане и кожна температура през нощта';

  @override
  String get healthDataWeightDescription =>
      'С телесните мазнини, когато са измерени';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'С телесните мазнини и телесната вода, когато са измерени';

  @override
  String get healthDataHowFarBack => 'Колко назад във времето';

  @override
  String get healthDataRange90Days => 'Последните 90 дни';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Изпращат се до $server. Тук Endurain никога не променя данните ви в $store.';
  }

  @override
  String get healthDataContinue => 'Продължаване';

  @override
  String get healthDataAutoSubtitle =>
      'При отваряне на приложението и, ако е разрешено, във фонов режим';

  @override
  String get healthDataWhatToImport => 'Какво да се импортира';

  @override
  String get healthDataNothingSelected => 'Нищо не е избрано';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Дни със стъпки',
      one: 'Ден със стъпки',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Нощи със сън',
      one: 'Нощ със сън',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Измервания на тегло',
      one: 'Измерване на тегло',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Дни с вода',
      one: 'Ден с вода',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Все още не са импортирани';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted стъпки',
      one: '$formatted стъпка',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration сън';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume вода';
  }

  @override
  String get healthDataImport => 'Импортиране';

  @override
  String healthDataImportFrom(String store) {
    return 'Импортиране от $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортиране на $count дни',
      one: 'Импортиране на $count ден',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Импортиране: $done от $total дни';
  }

  @override
  String get healthDataStop => 'Спиране';

  @override
  String get healthDataStopping => 'Спира се…';

  @override
  String get healthDataUpToDate => 'Всичко е актуално';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Последно импортиране: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Последното импортиране не завърши';

  @override
  String get healthDataNoneFound => 'За тези дни не са намерени здравни данни.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Достъпът на Endurain може да е изключен. iOS не уведомява приложенията, когато е така.';

  @override
  String get healthDataHowToChangeIos =>
      'Отворете приложението Здраве, докоснете профилната си снимка, след това Приложения и услуги и изберете Endurain. Включете данните, които искате да импортирате.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Без разрешение в Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect споделя по-стари дни само ако разрешите „Достъп до минали данни“.';

  @override
  String get healthDataHistoryLimitIos =>
      'По-старите дни не се показват, защото Endurain може да чете само скорошната ви история в Здраве. За да ги импортирате, отворете приложението Здраве, докоснете профилната си снимка, след това Приложения и услуги, изберете Endurain и му позволете да чете цялата ви история.';

  @override
  String healthDataServerLimit(String date) {
    return 'Вашият сървър приема здравни данни от $date нататък.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Дни от $date насам. Импортирането обхваща целия период.';
  }

  @override
  String get healthDataImportedEmpty => 'Все още нищо не е импортирано.';

  @override
  String get healthDataInstallDescription =>
      'За импортирането на здравни данни е необходим Health Connect. Инсталирайте го или го обновете, за да продължите.';

  @override
  String get healthDataSignInTitle => 'Влезте отново, за да импортирате';

  @override
  String get healthDataSignInMessage =>
      'Вашият сървър трябва да знае кое приложение изпраща тези данни. Влезли сте, преди Endurain да му го съобщава.';

  @override
  String get healthDataSignInKeepsData =>
      'Вашите записи и настройки остават на този телефон.';

  @override
  String get healthDataSignInButton => 'Повторно влизане';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from до $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Промяна в кожната температура';
}
