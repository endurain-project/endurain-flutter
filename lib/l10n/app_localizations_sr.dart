// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Serbian (`sr`).
class AppLocalizationsSr extends AppLocalizations {
  AppLocalizationsSr([String locale = 'sr']) : super(locale);

  @override
  String get error => 'Грешка';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Откажи';

  @override
  String get save => 'Сачувај';

  @override
  String get back => 'Назад';

  @override
  String get requiredField => 'Ово поље је обавезно';

  @override
  String get invalidUrl => 'Унесите важећи URL';

  @override
  String get errorActivityUploadFailed => 'Није могуће отпремити активност';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Није могуће отпремити активност: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'Формат датотеке није подржан';

  @override
  String get errorActivityIngestionInvalidFile =>
      'Датотека је оштећена или није могла да се прочита';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'У датотеци нису пронађене активности';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Дошло је до грешке при увозу активности. Покушајте поново.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'Пружалац активности тренутно није доступан. Покушајте поново касније.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Отпремање активности још није подешено';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Није могуће избрисати привремену датотеку активности';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Није могуће припремити датотеку за отпремање активности';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Ову локалну активност није могуће пронаћи';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Није могуће избрисати локалну активност';

  @override
  String get errorLocalDataDeleteFailed =>
      'Одјављени сте, али неке локалне податке није било могуће избрисати';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Завршите или одбаците тренутно снимање пре брисања локалних података';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'Ове податке је сачувала новија верзија апликације Endurain. Ажурирајте апликацију да бисте их отворили.';

  @override
  String get errorAccountDeletionAlreadyPending => 'Овај налог се већ брише';

  @override
  String get errorAccountDeletionFailed =>
      'Налог није било могуће избрисати. Покушајте поново';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'Ви сте једини администратор овог сервера. Поставите другог корисника за администратора пре брисања налога';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Податке о вашем налогу није било могуће учитати. Покушајте поново';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'Лозинка или кôд нису исправни';

  @override
  String get errorActivityLocalGpxMissing =>
      'Локална датотека активности није доступна';

  @override
  String get errorActivityLocalLoadFailed =>
      'Није могуће учитати локалне активности';

  @override
  String get errorActivityLocalRecordInvalid =>
      'Ову активност није могуће сачувати';

  @override
  String get errorActivityLocalSaveFailed =>
      'Није могуће локално сачувати активност';

  @override
  String get errorFetchProvidersFailed =>
      'Није могуће учитати добављаче пријаве';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Није могуће учитати добављаче пријаве: $details';
  }

  @override
  String get errorFetchServerSettingsFailed =>
      'Није могуће учитати подешавања сервера';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Није могуће учитати подешавања сервера: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Није могуће конвертовати тренинг у датотеку активности';

  @override
  String get errorHealthImportFailed => 'Није могуће увести тренинг';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Није могуће увести тренинг: $details';
  }

  @override
  String get errorHealthPermissionDenied =>
      'Приступ здравственим подацима је одбијен';

  @override
  String get errorHealthUnavailable =>
      'Здравствени подаци нису доступни на овом уређају';

  @override
  String get errorHealthReadFailed =>
      'Није могуће прочитати здравствене податке';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Није могуће учитати ваше здравствене податке. Покушајте поново.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Није могуће сачувати вашу измену. Покушајте поново.';

  @override
  String get errorHealthEntryChanged =>
      'Ово је у међувремену измењено на другом месту. Проверите и сачувајте поново.';

  @override
  String get errorHealthEntryExists =>
      'За овај дан већ имате свој унос. Сачувајте поново да бисте га изменили.';

  @override
  String get errorHealthEntryInvalid =>
      'Сервер није прихватио ове вредности. Проверите их и покушајте поново.';

  @override
  String get errorHealthFastOverlaps =>
      'Овај пост се преклапа са другим или је други пост још у току.';

  @override
  String get errorHealthSaveFailed =>
      'Тренинг није могуће сачувати у здравствене податке';

  @override
  String get errorLoginError => 'Пријава није успела';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Пријава није успела: $details';
  }

  @override
  String get errorLoginFailed => 'Неуспела пријава';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Неуспела пријава: $details';
  }

  @override
  String get errorMfaVerificationError => 'Није могуће верификовати MFA кôд';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Није могуће верификовати MFA кôд: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'Верификација MFA није успела';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'Верификација MFA није успела: $details';
  }

  @override
  String get errorNoSessionIdReceived => 'Са сервера није примљен ИД сесије';

  @override
  String get errorMfaSessionMissing =>
      'Ваша сесија пријаве је изгубљена. Пријавите се поново.';

  @override
  String get errorSsoCallbackFailed =>
      'Јединствену пријаву (SSO) није било могуће завршити. Покушајте поново.';

  @override
  String get errorNotAuthenticated => 'Нисте пријављени';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'Верификатор пријаве није пронађен. Поново започните пријаву.';

  @override
  String get errorServerUrlNotConfigured => 'URL сервера није подешен';

  @override
  String get errorInsecureTransportNotAllowed =>
      'Овај сервер захтева безбедну (HTTPS) везу';

  @override
  String get errorSessionExpired =>
      'Ваша сесија је истекла. Пријавите се поново.';

  @override
  String get errorSsoTokenExchangeError => 'Није могуће завршити SSO пријаву';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Није могуће завршити SSO пријаву: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Размена токена није успела';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Размена токена није успела: $details';
  }

  @override
  String get errorRequestTimeout =>
      'Захтев је истекао. Проверите везу и покушајте поново.';

  @override
  String get errorNetworkUnavailable =>
      'Сервер није доступан. Проверите везу и адресу сервера';

  @override
  String get errorSecureConnectionFailed =>
      'Није могуће успоставити безбедну везу са сервером. Проверите да ли је његов сертификат важећи и поуздан на овом уређају и да ли су датум и време уређаја тачни.';

  @override
  String get errorServerUpgradeInProgress =>
      'Сервер се надограђује. Покушајте поново касније.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'Овај сервер користи старију верзију Endurain-а. Апликацији је потребан Endurain $minimumVersion или новији.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Није могуће брисати из безбедног складишта. Складиште уређаја можда није доступно.';

  @override
  String get errorSecureStorageReadFailed =>
      'Није могуће читати из безбедног складишта. Складиште уређаја можда није доступно.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Није могуће уписивати у безбедно складиште. Складиште уређаја можда није доступно.';

  @override
  String get errorSettingSaveFailed => 'Није могуће сачувати ово подешавање';

  @override
  String get errorUnexpectedResponseFormat =>
      'Сервер је вратио неочекивани одговор';

  @override
  String get errorUnsupportedHttpMethod => 'Неподржана HTTP метода';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Неподржана HTTP метода: $details';
  }

  @override
  String get errorSignUpFailed => 'Налог није могуће направити';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Налог није могуће направити: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Имејл за потврду није могуће поново послати. Покушајте поново касније.';

  @override
  String get errorSignUpUsernameTaken => 'То корисничко име је већ заузето';

  @override
  String get errorSignUpDisabled => 'Овај сервер не прима нове налоге';

  @override
  String get errorSignUpStepUnsupported =>
      'Сервер је на регистрацију одговорио кораком који ова верзија апликације не подржава. Ажурирајте апликацију и покушајте поново.';

  @override
  String get errorLoginInvalidCredentials =>
      'Погрешно корисничко име или лозинка. Ако сте се недавно регистровали, ваш налог можда још чека потврду имејла или одобрење администратора.';

  @override
  String get loginTitle => 'Пријава';

  @override
  String get login => 'Пријава';

  @override
  String get logout => 'Одјава';

  @override
  String get logoutConfirmTitle => 'Одјава';

  @override
  String get logoutConfirmMessage =>
      'Да ли сте сигурни да желите да се одјавите?';

  @override
  String get legacyDataTitle => 'Активности од пре ажурирања сервера';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'На овом уређају постоје активности сачуване за налог на овом серверу од пре његовог ажурирања. Да ли су ваше, $username? Ако јесу, оне које још чекају биће отпремљене на ваш налог.';
  }

  @override
  String get legacyDataMessage =>
      'На овом уређају постоје активности сачуване за налог на овом серверу од пре његовог ажурирања. Да ли припадају налогу са којим сте се управо пријавили? Ако да, оне које још чекају биће отпремљене на њега.';

  @override
  String get legacyDataConfirm => 'Моје су';

  @override
  String get legacyDataDecline => 'Нису моје';

  @override
  String get errorActivityUploadLimit =>
      'Сервер има превише ваших отпремања у току. Апликација ће покушати поново касније.';

  @override
  String get errorPasswordChangeFailed => 'Лозинка није могла да се промени';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Лозинка није могла да се промени: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'Сервер је затражио корак пријаве који ова верзија апликације не подржава. Ажурирајте апликацију и покушајте поново.';

  @override
  String get errorSsoEmailMissing =>
      'Ваш добављач идентитета није поделио адресу е-поште, која је потребна за прављење налога.';

  @override
  String get errorSsoEmailUnverified =>
      'Ваш добављач идентитета није потврдио вашу адресу е-поште. Потврдите је тамо и покушајте поново.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'Ниједан налог не одговара овој пријави, а овај сервер не прави налоге аутоматски. Обратите се администратору.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'Налог већ користи ову адресу е-поште, али овај добављач не може да се пријави на њега. Пријавите се на други начин или се обратите администратору.';

  @override
  String get errorSsoApprovalPending =>
      'Ваш налог чека одобрење администратора.';

  @override
  String get errorSsoAccountDisabled =>
      'Овај налог је онемогућен. Обратите се администратору.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'Овај сервер не дозвољава јединствену пријаву из ове апликације. Замолите администратора да дода com.endurain.endurain:/auth/sso/callback у ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Ваш администратор захтева верификацију у два корака. Подесите је у веб апликацији Endurain и покушајте поново.';

  @override
  String get errorActivityFileTooLarge =>
      'Датотека активности је превелика за овај сервер';

  @override
  String get errorActivityUnsupportedFileType =>
      'Овај сервер не прихвата ову врсту датотеке активности';

  @override
  String get errorTooManyRequests =>
      'Превише покушаја. Сачекајте тренутак и покушајте поново.';

  @override
  String get passwordChangeTitle => 'Изаберите нову лозинку';

  @override
  String get passwordChangeMessage =>
      'Администратор вам је поставио лозинку. Изаберите нову да бисте довршили пријаву.';

  @override
  String get newPassword => 'Нова лозинка';

  @override
  String get confirmNewPassword => 'Потврдите нову лозинку';

  @override
  String get passwordsDoNotMatch => 'Лозинке се не подударају';

  @override
  String get changePassword => 'Промени лозинку';

  @override
  String get logoutServerFailedWarning =>
      'Одјава са сервера није успела, али сте одјављени локално';

  @override
  String get logoutAndDeleteLocalData => 'Одјава и брисање локалних података';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Активности, руте, увезени здравствени подаци и сесије са сата сачувани на овом уређају биће избрисани, укључујући активности које још нису отпремљене. Ово се не може опозвати.';

  @override
  String get deleteAccount => 'Избриши налог';

  @override
  String get deleteAccountWarning =>
      'Ово трајно брише ваш Endurain налог и све што сервер чува о њему: активности, здравствене податке, опрему и подешавања. Бришу се и активности и здравствени увози сачувани на овом уређају.';

  @override
  String get deleteAccountInWebApp =>
      'Ваш налог се пријављује преко провајдера идентитета, па се брисање потврђује новом пријавом у Endurain веб апликацији. Отворите веб апликацију и избришите налог у њеним безбедносним подешавањима. Затим овде користите „Одјава и брисање локалних података“ да уклоните оно што овај уређај чува.';

  @override
  String get deleteAccountOpenWebApp => 'Отвори веб апликацију';

  @override
  String get deleteAccountConfirmTitle => 'Избрисати ваш налог?';

  @override
  String get deleteAccountConfirmMessage =>
      'Ваш налог и сви његови подаци биће трајно избрисани. Ово се не може опозвати.';

  @override
  String get deleteAccountDone => 'Ваш налог је избрисан.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Није могуће отворити SSO пријаву у системском прегледачу';

  @override
  String ssoSignInWith(String provider) {
    return 'Пријава преко $provider';
  }

  @override
  String get ssoOrDivider => 'ИЛИ';

  @override
  String get next => 'Даље';

  @override
  String get username => 'Корисничко име';

  @override
  String get usernameHint => 'Унесите своје корисничко име';

  @override
  String get password => 'Лозинка';

  @override
  String get passwordHint => 'Унесите своју лозинку';

  @override
  String get showPassword => 'Прикажи лозинку';

  @override
  String get mfaTitle => 'Двофакторска аутентификација';

  @override
  String get mfaCode => 'MFA кôд';

  @override
  String get mfaCodeHint => 'Унесите шестоцифрени кôд';

  @override
  String get mfaCodeRequired => 'Унесите MFA кôд';

  @override
  String get mfaBackupCode => 'Резервни кôд';

  @override
  String get mfaBackupCodeHint =>
      'Унесите један од својих резервних кôдова од 8 знакова';

  @override
  String get mfaUseBackupCode => 'Користи резервни кôд';

  @override
  String get mfaUseAuthenticatorCode =>
      'Користи кôд из апликације за аутентификацију';

  @override
  String get verify => 'Верификуј';

  @override
  String get signUpLink => 'Немате налог? Региструјте се';

  @override
  String get signUpCreateAccount => 'Направи налог';

  @override
  String get signUpName => 'Име';

  @override
  String get signUpEmail => 'Имејл';

  @override
  String get signUpConfirmPassword => 'Потврдите лозинку';

  @override
  String get signUpPasswordFromEmail =>
      'Лозинку ћете изабрати преко везе коју ћемо вам послати имејлом.';

  @override
  String get signUpInvalidUsername =>
      'Користите само латинична слова a–z без дијакритика, бројеве, тачке, цртице и доње црте';

  @override
  String get signUpInvalidEmail => 'Унесите исправну имејл адресу';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Користите најмање $min знакова';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Проверите имејл. Отворите везу коју смо послали на $email да бисте потврдили адресу и изабрали лозинку.';
  }

  @override
  String get signUpAwaitApproval =>
      'Налог је направљен. Администратор мора да га одобри пре него што се пријавите.';

  @override
  String get signUpReady => 'Налог је направљен. Сада можете да се пријавите.';

  @override
  String get signUpBackToLogin => 'Назад на пријаву';

  @override
  String get signUpResendVerification => 'Поново пошаљи имејл за потврду';

  @override
  String get signUpResendSent =>
      'Ако ова адреса чека потврду, нова порука је на путу.';

  @override
  String get activityDiscard => 'Одбаци';

  @override
  String get activityDiscardConfirmMessage =>
      'Ово ће избрисати забележене тачке ове активности.';

  @override
  String get activityDiscardConfirmTitle => 'Одбацити активност?';

  @override
  String get activityLocationPermissionDenied =>
      'За снимање активности потребна је дозвола за локацију.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Дозвола за локацију је блокирана. Отворите подешавања да бисте дозволили приступ локацији.';

  @override
  String get activityLocationPrecisionRequired =>
      'За снимање је потребна прецизна локација. Отворите подешавања да бисте дозволили прецизну локацију.';

  @override
  String get activityLocationServiceDisabled =>
      'Услуге локације су онемогућене.';

  @override
  String get activityLocationStreamFailed =>
      'Ажурирања локације су се неочекивано зауставила.';

  @override
  String get activityGpxGenerationFailed =>
      'Није могуће креирати GPX датотеку активности.';

  @override
  String get activityLocalSaveFailed =>
      'Није могуће сачувати ову активност на овом уређају.';

  @override
  String get activityOpenSettings => 'Отвори подешавања';

  @override
  String get activityPause => 'Паузирај';

  @override
  String get activityRecordingEmpty => 'Није забележена ниједна GPS тачка.';

  @override
  String get activityRecordingFailed => 'Снимање није успело.';

  @override
  String get activityResume => 'Настави';

  @override
  String get activityRetryUpload => 'Покушај отпремање поново';

  @override
  String get activityDone => 'Готово';

  @override
  String get activityViewHistory => 'Прикажи историју';

  @override
  String get activityDeleteLocal => 'Избриши локалну копију';

  @override
  String get activityExportFile => 'Дели датотеку активности';

  @override
  String get activityExportFileSubject => 'Активност Endurain';

  @override
  String get activityDeleteLocalConfirmTitle => 'Избрисати локалну активност?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'Ово уклања запис локалне активности и датотеку активности са овог уређаја.';

  @override
  String get activityStart => 'Започни';

  @override
  String get activityTrackingNotificationTitle => 'Снимање активности';

  @override
  String get activityTrackingNotificationText =>
      'Endurain прати вашу локацију да би снимио ову активност.';

  @override
  String get activityStatDistance => 'Раздаљина';

  @override
  String get activityStatDuration => 'Време';

  @override
  String get activityStatElapsedTime => 'Протекло време';

  @override
  String get activityStatSpeed => 'Брзина';

  @override
  String get activityStatPace => 'Темпо';

  @override
  String get activityStatMaxSpeed => 'Макс. брзина';

  @override
  String get activityStatElevationGain => 'Успон';

  @override
  String get activityStatHeartRate => 'Пулс';

  @override
  String get activityStatAvgHeartRate => 'Прос. пулс';

  @override
  String get activityStatPower => 'Снага';

  @override
  String get activityStatAvgPower => 'Прос. снага';

  @override
  String get activityStatCadence => 'Каденца';

  @override
  String get activityStatAvgCadence => 'Прос. каденца';

  @override
  String get activityStop => 'Заустави';

  @override
  String get activityStopAndSave => 'Заустави и сачувај';

  @override
  String get activityStopConfirmMessage =>
      'Изаберите да ли желите да задржите ово снимање или да га одбаците.';

  @override
  String get activityStopConfirmTitle => 'Завршити активност?';

  @override
  String get activityStopping => 'Заустављање';

  @override
  String get activityTypeHike => 'Планинарење';

  @override
  String get activityTypeLabel => 'Тип активности';

  @override
  String get activityTypeOther => 'Друго';

  @override
  String get activityTypeRide => 'Бициклизам';

  @override
  String get activityTypeRun => 'Трчање';

  @override
  String get activityTypeWalk => 'Ходање';

  @override
  String get activityTypeTrailRun => 'Трејл трчање';

  @override
  String get activityTypeTrackRun => 'Трчање на стази';

  @override
  String get activityTypeGravelRide => 'Гравел бициклизам';

  @override
  String get activityTypeMtbRide => 'Брдски бициклизам';

  @override
  String get activityTypeCommutingRide => 'Вожња до посла бициклом';

  @override
  String get activityTypeEbikeRide => 'Електрични бицикл';

  @override
  String get activityTypeEbikeMountainRide => 'Електрични брдски бицикл';

  @override
  String get activityTypeSnowShoeing => 'Ходање на крпљама';

  @override
  String get activityTypeSailing => 'Једрење';

  @override
  String get activityTypeRowing => 'Веслање';

  @override
  String get activityTypeKayaking => 'Кајак';

  @override
  String get activityTypeStandUpPaddling => 'Стенд-ап падлинг';

  @override
  String get activityTypeSurf => 'Сурфовање';

  @override
  String get activityTypeWindsurf => 'Виндсурфинг';

  @override
  String get activityTypeOpenWaterSwimming => 'Пливање на отвореним водама';

  @override
  String get activityTypeAlpineSki => 'Алпско скијање';

  @override
  String get activityTypeNordicSki => 'Нордијско скијање';

  @override
  String get activityTypeSnowboard => 'Сноуборд';

  @override
  String get activityTypeIceSkate => 'Клизање';

  @override
  String get activityTypeInlineSkating => 'Ролање';

  @override
  String get activityTypeGroupRunning => 'Трчање';

  @override
  String get activityTypeGroupCycling => 'Бициклизам';

  @override
  String get activityTypeGroupWalking => 'Ходање и планинарење';

  @override
  String get activityTypeGroupWater => 'Водени спортови';

  @override
  String get activityTypeGroupWinter => 'Зимски спортови';

  @override
  String get activityTypeMore => 'Више активности';

  @override
  String get activityUploadFailed => 'Отпремање није успело';

  @override
  String get activityUploadCleanupFailed =>
      'Отпремљено, али чишћење није успело';

  @override
  String get activityUploadReady => 'Спремно за отпремање';

  @override
  String get activityUploadAwaitingSignIn =>
      'Сачувано на овом уређају. Биће отпремљено када се пријавите.';

  @override
  String get activityUploaded => 'Отпремљено';

  @override
  String get activityUploading => 'Отпремање';

  @override
  String get activityUploadStatusPending => 'На чекању';

  @override
  String get activityUploadStatusUploaded => 'Отпремљено';

  @override
  String get activityUploadStatusFailed => 'Неуспело';

  @override
  String get activityHistoryTitle => 'Историја активности';

  @override
  String get activityHistorySettingsSubtitle =>
      'Завршене активности сачуване на овом уређају';

  @override
  String get activityRetainUploadedFiles =>
      'Задржи отпремљене датотеке активности';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Чува завршене датотеке активности у приватном складишту апликације након отпремања.';

  @override
  String get activityAutoPauseTitle => 'Аутоматска пауза';

  @override
  String get activityAutoPauseSubtitle =>
      'Аутоматски паузира када престанете да се крећете';

  @override
  String get activityAutoPauseToggleLabel => 'Аутоматски паузирај';

  @override
  String get activityAutoPauseToggleDescription =>
      'Снимање се аутоматски паузира када престанете да се крећете и наставља чим поново почнете да се крећете.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Изаберите колико дуго без покрета треба сачекати пре паузирања.';

  @override
  String get activityAutoPauseWearOsNote =>
      'Апликација за Wear OS такође користи ово подешавање. Паузира чим станете, без одлагања. Аутоматска пауза ради само за активности које сат подржава. Тренинг који је већ у току на сату задржава подешавање са којим је почео.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Апликација за Apple Watch такође користи ова подешавања. Тренинг који је већ у току на сату задржава подешавање са којим је почео.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунди',
      few: '$seconds секунде',
      one: '$seconds секунда',
    );
    return '$_temp0';
  }

  @override
  String get activityHealthHeartRateToggleLabel => 'Пулс из Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Снима пулс са уређаја као што су AirPods Pro 3. Покретање снимања тада завршава тренинг који је у току у другој апликацији. Не користи се док је повезан Bluetooth сензор пулса.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Користити пулс из Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'Тако се снима пулс са уређаја као што су AirPods Pro 3. iOS то дозвољава само док је у Endurain-у тренинг у току, а то завршава тренинг у другој апликацији. Касније то можете променити у Подешавања > Сензори.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Користи пулс';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Не користи';

  @override
  String get activityAutoPausedIndicator => 'Аутоматски паузирано';

  @override
  String get activityPausedIndicator => 'Паузирано';

  @override
  String get activityLiveActivityStale =>
      'Отворите Endurain да бисте наставили снимање';

  @override
  String get startCountdownSettingsTitle => 'Одбројавање пре почетка';

  @override
  String get startCountdownSettingsSubtitle => 'Одбројавај пре почетка снимања';

  @override
  String get startCountdownToggleLabel => 'Одбројавај пре почетка';

  @override
  String get startCountdownToggleDescription =>
      'Даје вам времена да склоните телефон пре него што снимање почне.';

  @override
  String get startCountdownDurationHelperText =>
      'Изаберите колико дуго траје одбројавање.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: '$seconds секунди',
      few: '$seconds секунде',
      one: '$seconds секунда',
    );
    return '$_temp0';
  }

  @override
  String get startCountdownVoiceLabel => 'Одбројавај наглас';

  @override
  String get startCountdownVoiceDescription =>
      'Наглас чита последње секунде и јавља када је снимање почело.';

  @override
  String get activityStartCountdownTitle => 'Снимање почиње за';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Преостало секунди: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Почни одмах';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds с';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Снимање је почело';

  @override
  String get audioAnnouncementsAutoPaused => 'Снимање паузирано';

  @override
  String get audioAnnouncementsAutoResumed => 'Снимање настављено';

  @override
  String get activityHistoryEmpty =>
      'Нема завршених активности сачуваних на овом уређају.';

  @override
  String get activityHistoryLoadFailed =>
      'Није могуће учитати локалне активности.';

  @override
  String get activityHistoryRefresh => 'Освежи';

  @override
  String get activityHistoryLocalActivities => 'Локалне активности';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Трајање: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Раздаљина: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Отпремање: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Учитај још';

  @override
  String get activityHistoryDetailsTitle => 'Детаљи активности';

  @override
  String get activityHistoryDetailsMissing =>
      'Ова локална активност више није доступна.';

  @override
  String get activityHistorySummary => 'Резиме';

  @override
  String get activityHistoryActions => 'Радње';

  @override
  String get activityHistoryType => 'Тип';

  @override
  String get activityHistoryStartedAt => 'Почетак';

  @override
  String get activityHistoryEndedAt => 'Крај';

  @override
  String get activityHistoryDurationLabel => 'Трајање';

  @override
  String get activityHistoryDistanceLabel => 'Раздаљина';

  @override
  String get activityHistoryAverageSpeed => 'Просечна брзина';

  @override
  String get activityHistoryPointCount => 'GPS тачке';

  @override
  String get activityHistoryUploadStatusLabel => 'Отпремање';

  @override
  String get activityHistoryFileStatus => 'Датотека активности';

  @override
  String get activityRouteMapSemanticsLabel => 'Мапа руте активности';

  @override
  String get activityHistoryFileAvailable => 'Сачувано на овом уређају';

  @override
  String get activityHistoryFileMissing => 'Није доступно на овом уређају';

  @override
  String get recordTab => 'Снимање';

  @override
  String get myLocation => 'Моја локација';

  @override
  String get mapSemanticsLabel => 'Мапа ваше локације и снимљене руте';

  @override
  String get settingsTab => 'Подешавања';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® је регистровани жиг João Vitória Silva';

  @override
  String get settingsScreen => 'Подешавања';

  @override
  String get settingsSectionAccount => 'Налог';

  @override
  String get settingsSectionGeneral => 'Опште';

  @override
  String get settingsSectionRecording => 'Снимање';

  @override
  String get settingsSectionDevices => 'Уређаји и интеграције';

  @override
  String get settingsSectionData => 'Подаци';

  @override
  String get settingsSectionPrivacySupport => 'Приватност и подршка';

  @override
  String get deviceAccessTitle => 'Приступ уређају';

  @override
  String get deviceAccessSubtitle =>
      'Управљајте приступом локацији и здравственим подацима';

  @override
  String get deviceAccessLocationSection => 'Локација';

  @override
  String get deviceAccessHealthSection => 'Здравствени подаци';

  @override
  String get deviceAccessLocationTitle => 'Приступ локацији';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Приступ Bluetooth-у';

  @override
  String get deviceAccessBluetoothAllowed => 'Дозвољено';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth је искључен';

  @override
  String get deviceAccessBluetoothBlocked =>
      'Блокирано у системским подешавањима';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Није дозвољено';

  @override
  String get deviceAccessBluetoothUnavailable =>
      'Није доступно на овом уређају';

  @override
  String get deviceAccessChecking => 'Провера приступа…';

  @override
  String get deviceAccessLocationServicesOff => 'Услуге локације су искључене';

  @override
  String get deviceAccessLocationAlways => 'Дозвољено све време';

  @override
  String get deviceAccessLocationWhileUsing =>
      'Дозвољено док користите апликацију';

  @override
  String get deviceAccessLocationApproximate =>
      'Дозвољено, само приближна локација';

  @override
  String get deviceAccessLocationBlocked =>
      'Блокирано у системским подешавањима';

  @override
  String get deviceAccessLocationNotAllowed => 'Није дозвољено';

  @override
  String get deviceAccessHealthUnavailable => 'Није доступно на овом уређају';

  @override
  String get deviceAccessHealthRequired => 'Потребан је Health Connect';

  @override
  String get deviceAccessHealthSetUp => 'Приступ здравственим подацима подешен';

  @override
  String get deviceAccessHealthNeedsAttention => 'Приступ захтева пажњу';

  @override
  String get deviceAccessHealthNotAllowed => 'Није дозвољено';

  @override
  String get language => 'Језик';

  @override
  String get languageSystemDefault => 'Подразумевано за систем';

  @override
  String get serverSettings => 'Сервер';

  @override
  String get signInConnectServer => 'Пријава';

  @override
  String get signInConnectServerSubtitle =>
      'Снимајте офлајн сада и синхронизујте активности касније';

  @override
  String get serverSettingsTitle => 'Подешавања сервера';

  @override
  String connectedToServer(String server) {
    return 'Повезано са $server';
  }

  @override
  String get loggedIn => 'Пријављени';

  @override
  String get serverNotSecure => 'Није безбедно (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Ваш Endurain сервер треба ажурирати на верзију $minimumVersion или новију. До тада активности остају на овом телефону и биће отпремљене након ажурирања.';
  }

  @override
  String get serverSignInHintBanner =>
      'Активности се чувају на овом телефону. Пријавите се на свој Endurain сервер да бисте их отпремили.';

  @override
  String get serverSignInHintDismiss => 'Сакриј';

  @override
  String get notConfigured => 'Није подешено';

  @override
  String get notLoggedIn => 'Нисте пријављени';

  @override
  String get serverUrl => 'URL сервера';

  @override
  String get serverProtocol => 'Протокол';

  @override
  String get serverUrlHint => 'primer.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Пријављивање на $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Небезбедна веза';

  @override
  String get warnHttpServerUrlMessage =>
      'Овај URL сервера користи обичан HTTP. Ваши подаци за пријаву и подаци биће пренети без шифровања. Наставите само ако разумете и прихватате ризик.';

  @override
  String get warnHttpServerUrlConfirm => 'Ипак настави';

  @override
  String get tileServerUrl => 'URL сервера плочица мапе';

  @override
  String get mapTilesSettingsTitle => 'Плочице мапе';

  @override
  String get mapTilesSettingsSubtitle => 'Сервер плочица за цртање мапа';

  @override
  String get mapTilesSettingsNote =>
      'Важи док сте повезани са овим сервером. Поновном пријавом замењује се подешавањем плочица вашег сервера, ако га има.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Подешавање плочица мапе није могло да се учита.';

  @override
  String get tryAgain => 'Покушај поново';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Другачији хост сервера плочица';

  @override
  String get tileServerHostWarningMessage =>
      'Хост сервера плочица разликује се од хоста вашег Endurain сервера. Плочице ће се учитати са сервера треће стране. Желите ли да наставите?';

  @override
  String get savedSuccessfully => 'Подешавања су успешно сачувана';

  @override
  String get diagnostics => 'Дијагностика';

  @override
  String get diagnosticsSubtitle => 'Локални контекст падова';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Политика приватности';

  @override
  String get privacyPolicySubtitle => 'Како Endurain поступа са вашим подацима';

  @override
  String get openLinkFailed => 'Није могуће отворити везу';

  @override
  String get diagnosticsTitle => 'Дијагностика';

  @override
  String get diagnosticsCollection => 'Прикупљање';

  @override
  String get diagnosticsEnable => 'Прикупљај дијагностику';

  @override
  String get diagnosticsEnableSubtitle =>
      'Чувај недавне догађаје и грешке апликације на овом уређају';

  @override
  String get diagnosticsDisabled =>
      'Прикупљање дијагностике је искључено. Укључите га да бисте почели да бележите догађаје и грешке апликације на овом уређају.';

  @override
  String get diagnosticsEmpty =>
      'Још увек нису прикупљени дијагностички подаци.';

  @override
  String get diagnosticsCopy => 'Копирај';

  @override
  String get diagnosticsCopied => 'Дијагностика је копирана';

  @override
  String get diagnosticsClear => 'Обриши';

  @override
  String get diagnosticsCleared => 'Дијагностика је обрисана';

  @override
  String get diagnosticsSummary => 'Резиме';

  @override
  String get diagnosticsLastUpdated => 'Последње ажурирање';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Догађаји: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Грешке: $count';
  }

  @override
  String get diagnosticsEvents => 'Догађаји';

  @override
  String get diagnosticsNoEvents => 'Нема забележених догађаја';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Догађај: $event';
  }

  @override
  String get diagnosticsErrors => 'Грешке';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Грешка: $type';
  }

  @override
  String get diagnosticsActions => 'Радње';

  @override
  String get diagnosticsRawReport => 'Необрађени извештај';

  @override
  String get healthSyncSettingsTitle => 'Синхронизација здравствених података';

  @override
  String get healthSyncSettingsSubtitle =>
      'Увезите тренинге са своје здравствене платформе';

  @override
  String get healthSyncScreenTitle => 'Синхронизација здравствених података';

  @override
  String get healthAccessScreenTitle => 'Приступ здравственим подацима';

  @override
  String get healthAccessSettingsSubtitle => 'Чување снимака и увоз тренинга';

  @override
  String get healthAccessSaveSection => 'Чување';

  @override
  String get healthAccessImportSection => 'Увоз';

  @override
  String get healthAccessImportSignedOut =>
      'Пријавите се на Endurain сервер да бисте увезли тренинге.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS не говори апликацијама да ли смеју да читају податке из Здравља. Ако при увозу недостају тренинзи, проверите Endurain приступ за читање у апликацији Здравље.';

  @override
  String get healthAccessHowToChange => 'Како променити приступ';

  @override
  String get healthAccessHowToChangeIos =>
      'Отворите апликацију Здравље, додирните своју слику профила, затим Апликације и услуге и изаберите Endurain. Укључите шта Endurain сме да дели да би чувао ваше снимке и шта сме да чита да би увезао ваше тренинге.';

  @override
  String get healthAccessAllow => 'Дозволи приступ';

  @override
  String get healthAccessWorkouts => 'Тренинзи';

  @override
  String get healthAccessWorkoutRoutes => 'Руте тренинга';

  @override
  String get healthAccessHeartRate => 'Откуцаји срца';

  @override
  String get healthAccessDistance => 'Раздаљина';

  @override
  String get healthAccessEnergy => 'Потрошена енергија';

  @override
  String get healthAccessAllowed => 'Дозвољено';

  @override
  String get healthAccessNeedsAttention => 'Потребна је пажња';

  @override
  String get healthAccessManagedBySystem =>
      'Управља се у системским подешавањима';

  @override
  String get healthAccessBlockedTitle => 'Дозволите приступ у Health Connect-у';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect престаје да пита након што је приступ два пута одбијен. Отворите Health Connect да бисте дозволили Endurain-у да чува и чита тренинге, руте, удаљеност и откуцаје срца.';

  @override
  String get healthAccessOpenHealthConnect => 'Отвори Health Connect';

  @override
  String get healthSyncAuthorize => 'Започни увоз';

  @override
  String get healthSyncInstallProvider => 'Инсталирај Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect је неопходан за синхронизацију тренинга. Инсталирајте га да бисте наставили.';

  @override
  String get healthSyncUnsupported =>
      'Синхронизација здравствених података није доступна на овом уређају.';

  @override
  String get healthSyncSelectAll => 'Изабери све';

  @override
  String get healthSyncClearSelection => 'Поништи избор';

  @override
  String healthSyncImportSelected(int count) {
    return 'Увези изабране ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Увезено је $count тренинга.',
      few: 'Увезена су $count тренинга.',
      one: 'Увезен је $count тренинг.',
    );
    return '$_temp0';
  }

  @override
  String get healthSyncNoRouteLabel => 'Без GPS руте';

  @override
  String get healthSyncRouteWithheldLabel => 'Потребан је приступ рути';

  @override
  String get healthSyncEmptyState =>
      'Није пронађен ниједан тренинг у изабраном периоду.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'Ако неки тренинг недостаје, проверите у апликацији Здравље да ли Endurain има дозволу да чита тренинге. iOS не обавештава Endurain када је овај приступ искључен.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Неки тренинзи се не могу увести док се не одобри приступ рутама вежбања. Отворите Health Connect → Дозволе и дозволите руте вежбања за Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Тренинзи на отвореном без GPS руте шаљу се без мапе. Ако апликација Здравље приказује руту за неки од њих, у апликацији Здравље отворите свој профил, затим Апликације и услуге, изаберите Endurain и укључите Руте тренинга.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Неки старији тренинзи можда недостају. Ако не дозволите „Приступ претходним подацима”, Health Connect дели само тренинге од 30 дана пре него што сте Endurain-у први пут дали приступ.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Старији тренинзи се не приказују јер Endurain сме да чита само вашу недавну историју у апликацији Здравље. Да бисте их увезли, отворите апликацију Здравље, додирните своју слику профила, затим Апликације и услуге, изаберите Endurain и дозволите му да чита целу историју.';

  @override
  String get healthSyncReviewAccess => 'Прегледај приступ';

  @override
  String get healthSyncAutoSyncTitle => 'Аутоматски увоз';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'Нове тренинге, када се апликација отвори и, ако је дозвољено, у позадини.';

  @override
  String get healthSyncStopImporting => 'Заустави увоз';

  @override
  String get healthSyncStopImportingTitle => 'Зауставити увоз тренинга?';

  @override
  String get healthSyncStopImportingMessage =>
      'Аутоматски увоз се искључује и овај телефон заборавља које је тренинге увезао за овај сервер. Увезене активности остају у вашој историји, а Endurain задржава приступ здравственим подацима.';

  @override
  String get healthSyncBadgeNonImportable => 'Није могуће увести';

  @override
  String get healthSaveToggleLabel => 'Чувај снимке';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Сваки тренинг снимљен на овом iPhone уређају додаје се у Apple Health, са рутом, раздаљином и пулсом. Apple Watch сам чува своје тренинге.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Сваки тренинг снимљен на овом телефону или на Wear OS сату додаје се у Health Connect, са рутом, раздаљином и пулсом.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain нема дозволу да чува тренинге.';

  @override
  String get healthSyncViewAvailable => 'Доступно';

  @override
  String get healthSyncViewImported => 'Увезено';

  @override
  String get healthSyncDateRange => 'Период тренинга';

  @override
  String get healthSyncRange30Days => 'Последњих 30 дана';

  @override
  String get healthSyncRange3Months => 'Последња 3 месеца';

  @override
  String get healthSyncRange6Months => 'Последњих 6 месеци';

  @override
  String get healthSyncRangeYear => 'Последња година';

  @override
  String get healthSyncRangeAll => 'Цела историја';

  @override
  String get healthSyncRangeCustom => 'Прилагођени период';

  @override
  String get healthSyncImportedEmpty => 'Нема увезених тренинга за ову везу.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Увезено: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Врати';

  @override
  String get healthTab => 'Здравље';

  @override
  String get healthGroupRecovery => 'Опоравак';

  @override
  String get healthGroupBody => 'Тело';

  @override
  String get healthGroupHabits => 'Дневне навике';

  @override
  String get healthMetricSleep => 'Сан';

  @override
  String get healthMetricRestingHeartRate => 'Пулс у мировању';

  @override
  String get healthMetricOvernightHrv => 'Ноћни HRV';

  @override
  String get healthMetricSkinTemperature => 'Температура коже';

  @override
  String get healthMetricWeight => 'Тежина';

  @override
  String get healthMetricSteps => 'Кораци';

  @override
  String get healthMetricWater => 'Унос воде';

  @override
  String get healthMetricFasting => 'Пост';

  @override
  String get healthMetricBowelMovements => 'Пражњење црева';

  @override
  String get healthFromBaseline => 'У односу на ваш уобичајени ниво';

  @override
  String get healthNoDataToday => 'Данас нема података';

  @override
  String get healthNoDataYet => 'Још нема података';

  @override
  String healthTarget(String value) {
    return 'Циљ: $value';
  }

  @override
  String get healthNoTarget => 'Нема циља';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent од $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Данас';

  @override
  String get healthYesterday => 'Јуче';

  @override
  String healthCountToday(String count) {
    return 'Данас: $count';
  }

  @override
  String get healthLastFast => 'Последњи пост';

  @override
  String get healthNotFasting => 'Без поста';

  @override
  String get healthRangeWeek => '7 дана';

  @override
  String get healthRangeMonth => '30 дана';

  @override
  String get healthRangeQuarter => '90 дана';

  @override
  String get healthRangeYear => 'Година';

  @override
  String get healthRangeAll => 'Све';

  @override
  String healthAveragePerDay(String period) {
    return 'Дневни просек, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Просек, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Последње мерење, $day';
  }

  @override
  String get healthBestDay => 'Најбољи дан';

  @override
  String get healthBestWeek => 'Најбоља недеља';

  @override
  String get healthBestMonth => 'Најбољи месец';

  @override
  String get healthLongestNight => 'Најдужа ноћ';

  @override
  String get healthLowest => 'Најниже';

  @override
  String get healthHighest => 'Највише';

  @override
  String get healthDaysOnTarget => 'Дани са испуњеним циљем';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count од $total';
  }

  @override
  String get healthWeightChange => 'Промена';

  @override
  String get healthBodyFat => 'Телесне масти';

  @override
  String get healthDays => 'Дани';

  @override
  String get healthNights => 'Ноћи';

  @override
  String get healthEntries => 'Уноси';

  @override
  String get healthFasts => 'Постови';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count додатних извора',
      few: '$count додатна извора',
      one: '$count додатни извор',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Унето у Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin преко $app';
  }

  @override
  String get healthSourceUnnamed => 'Извор без назива';

  @override
  String get healthWeeklyAverages =>
      'Свака тачка је просечан дан једне недеље.';

  @override
  String get healthMonthlyAverages =>
      'Свака тачка је просечан дан једног месеца.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Ваш сервер приказује здравствене податке за последњих $count дана.',
      few: 'Ваш сервер приказује здравствене податке за последња $count дана.',
      one: 'Ваш сервер приказује здравствене податке за последњи $count дан.',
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
    return '$metric, $period. Просек $average, најниже $lowest, највише $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, недавни тренд';
  }

  @override
  String get healthNoRecords => 'Нема уноса у овом периоду';

  @override
  String get healthGuestTitle => 'Ваши здравствени подаци на једном месту';

  @override
  String get healthGuestMessage =>
      'Пријавите се на Endurain сервер да бисте видели свој сан, тежину, кораке и друго.';

  @override
  String get healthServerTooOldTitle => 'Ажурирајте сервер';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Ваши здравствени подаци ће се приказати овде када сервер буде ажуриран. На њему ради Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'Још нема здравствених података';

  @override
  String get healthLoadFailedTitle =>
      'Није могуће учитати ваше здравствене податке';

  @override
  String get healthRefreshFailed =>
      'Освежавање није успело. Ове вредности су од раније.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Спавање од $start до $end';
  }

  @override
  String get healthAsleep => 'Спавање';

  @override
  String healthSleepScore(String score) {
    return 'Резултат: $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Резултат: $score, израчунао Endurain';
  }

  @override
  String get healthStageAwake => 'Будан';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Лаган';

  @override
  String get healthStageDeep => 'Дубок';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пута',
      few: '$count пута',
      one: '$count пут',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Фазе сна од $start до $end';
  }

  @override
  String get healthDuringTheNight => 'Током ноћи';

  @override
  String get healthHeartRate => 'Пулс';

  @override
  String get healthBloodOxygen => 'Кисеоник у крви';

  @override
  String get healthBreathing => 'Дисање';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return 'од $low до $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Најниже: $value';
  }

  @override
  String get healthHrvBalanced => 'Уравнотежено';

  @override
  String get healthHrvUnbalanced => 'Неуравнотежено';

  @override
  String get healthHrvLow => 'Ниско';

  @override
  String get healthHrvPoor => 'Лоше';

  @override
  String get healthFastInProgress => 'Пост у току';

  @override
  String healthFastStarted(String time) {
    return 'Почетак: $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Достижете циљ: $time';
  }

  @override
  String get healthFastTargetReached => 'Циљ је достигнут';

  @override
  String get healthFastTotal => 'Укупно постова';

  @override
  String get healthFastStreak => 'Тренутни низ';

  @override
  String get healthFastLongestStreak => 'Најдужи низ';

  @override
  String get healthFastAverage => 'Просечно трајање';

  @override
  String get healthFastTime => 'Укупно време';

  @override
  String get healthFastCompletion => 'Стопа завршетка';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дана',
      few: '$count дана',
      one: '$count дан',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'Један оброк дневно';

  @override
  String get healthFastCustom => 'Прилагођено';

  @override
  String get healthFastStatusInProgress => 'У току';

  @override
  String get healthFastStatusCompleted => 'Завршено';

  @override
  String get healthFastStatusBroken => 'Прекинуто';

  @override
  String get healthFastStatusCancelled => 'Отказано';

  @override
  String get healthFastsEmpty => 'Још нема постова';

  @override
  String healthBristolType(String type) {
    return 'Бристол тип $type';
  }

  @override
  String get healthStoolBrown => 'Браон';

  @override
  String get healthStoolDarkBrown => 'Тамнобраон';

  @override
  String get healthStoolLightBrown => 'Светлобраон';

  @override
  String get healthStoolYellow => 'Жута';

  @override
  String get healthStoolGreen => 'Зелена';

  @override
  String get healthStoolBlack => 'Црна';

  @override
  String get healthStoolRed => 'Црвена';

  @override
  String get healthStoolWhite => 'Бела';

  @override
  String healthWaterOwnNow(String value) {
    return '$value досад';
  }

  @override
  String get healthAddComposition => 'Додај телесни састав';

  @override
  String get healthAddStages => 'Додај фазе сна';

  @override
  String get healthEnterTotal => 'Унеси укупну количину';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'Ово је у будућности.';

  @override
  String get healthWaterTotal => 'Укупно за дан';

  @override
  String get healthFastLength => 'Трајање';

  @override
  String get healthOrderUnsavedTitle => 'Одбацити нови редослед?';

  @override
  String get healthOrderUnsavedMessage => 'Још га нисте сачували.';

  @override
  String get healthLogTitle => 'Шта желите да забележите?';

  @override
  String get healthLogEntry => 'Забележи унос';

  @override
  String healthLogMetric(String metric) {
    return 'Забележи: $metric';
  }

  @override
  String get healthEditEntry => 'Измени унос';

  @override
  String get healthDeleteEntry => 'Избриши унос';

  @override
  String get healthDeleteTitle => 'Избрисати овај унос?';

  @override
  String get healthDeleteMessage =>
      'Унос ће бити избрисан са вашег сервера. Ово се не може опозвати.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'Унос ће бити избрисан са вашег сервера, али не и из извора $source. Ово се не може опозвати.';
  }

  @override
  String get healthDelete => 'Избриши';

  @override
  String get healthDay => 'Дан';

  @override
  String get healthWokeUpOn => 'Дан буђења';

  @override
  String get healthEmptyMessage =>
      'Забележите први унос или увезите оно што ваш телефон већ има.';

  @override
  String healthSaveValue(String value) {
    return 'Сачувај $value';
  }

  @override
  String get healthFieldRequired => 'Унесите вредност.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Унесите вредност од $lowest до $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'Биће сачувано као ваш унос. Endurain га тада користи уместо података извора $source, осим ако извор $source не ставите на прво место у редоследу извора.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value досад, извор: $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Телесна вода';

  @override
  String get healthMuscleMass => 'Мишићна маса';

  @override
  String get healthBoneMass => 'Маса костију';

  @override
  String get healthFellAsleep => 'Почетак сна';

  @override
  String get healthWokeUp => 'Буђење';

  @override
  String get healthTimeAsleep => 'Време спавања';

  @override
  String get healthHours => 'Сати';

  @override
  String get healthMinutes => 'Минути';

  @override
  String get healthSleepTooLong => 'Ово је дуже од ноћи.';

  @override
  String get healthStagesTooLong =>
      'Дубок, лаган и REM сан заједно трају дуже од времена спавања.';

  @override
  String get healthNotSet => 'Није подешено';

  @override
  String get healthDateTime => 'Датум и време';

  @override
  String get healthStoolType => 'Бристол тип столице';

  @override
  String get healthBristol1 => '1. Одвојене тврде грудвице';

  @override
  String get healthBristol2 => '2. Грудваста кобасица';

  @override
  String get healthBristol3 => '3. Кобасица са пукотинама';

  @override
  String get healthBristol4 => '4. Глатка, мека кобасица';

  @override
  String get healthBristol5 => '5. Меки комадићи јасних ивица';

  @override
  String get healthBristol6 => '6. Кашаста, са неравним ивицама';

  @override
  String get healthBristol7 => '7. Течна';

  @override
  String get healthStoolColor => 'Боја';

  @override
  String get healthNotes => 'Белешке';

  @override
  String get healthStartFast => 'Започни пост';

  @override
  String get healthEditFast => 'Измени пост';

  @override
  String get healthFastType => 'Врста поста';

  @override
  String get healthFastStart => 'Почетак';

  @override
  String get healthFastEnd => 'Крај';

  @override
  String get healthFastResult => 'Резултат';

  @override
  String get healthFastEndBeforeStart => 'Крај мора бити после почетка.';

  @override
  String get healthCompleteFast => 'Заврши пост';

  @override
  String get healthBreakFast => 'Заврши раније';

  @override
  String get healthBreakFastTitle => 'Завршити овај пост раније?';

  @override
  String get healthBreakFastMessage =>
      'Пост се завршава сада и чува се као прекинут.';

  @override
  String get healthCancelFast => 'Откажи пост';

  @override
  String get healthCancelFastTitle => 'Отказати овај пост?';

  @override
  String get healthCancelFastMessage =>
      'Пост се завршава сада и чува се као отказан.';

  @override
  String get healthKeepFasting => 'Настави са постом';

  @override
  String get healthSetTarget => 'Постави циљ';

  @override
  String healthTargetTitle(String metric) {
    return 'Циљ: $metric';
  }

  @override
  String get healthTargetPerDay => 'Дневно';

  @override
  String get healthTargetHint => 'Оставите празно ако не желите циљ.';

  @override
  String get healthUsed => 'Користи се';

  @override
  String get healthDaySourcesNote =>
      'Endurain користи први извор у вашем редоследу који има вредност.';

  @override
  String get healthChangeOrder => 'Промени редослед извора';

  @override
  String get healthSources => 'Извори';

  @override
  String get healthSourcesSubtitle =>
      'Одакле долазе ваши подаци и шта се користи прво';

  @override
  String get healthSourcesOrderNote =>
      'Када дан има више вредности, користи се први извор на овом списку који има вредност. Ово важи и за прошле дане.';

  @override
  String get healthSaveOrder => 'Сачувај редослед';

  @override
  String get healthOrderSaved => 'Редослед је сачуван.';

  @override
  String get healthYourSources => 'Ваши извори';

  @override
  String healthSourceSince(String date) {
    return 'Од $date';
  }

  @override
  String get healthRenameSource => 'Преименуј извор';

  @override
  String get healthSourceName => 'Назив';

  @override
  String get healthSourceNameHint =>
      'Оставите празно да би се користио назив апликације.';

  @override
  String get sensorsTitle => 'Сензори';

  @override
  String get sensorsSettingsSubtitle => 'Мерачи пулса и други спољни сензори';

  @override
  String get sensorsHeartRateSection => 'Пулс';

  @override
  String get sensorsHeartRateHelp =>
      'Упарите Bluetooth мерач пулса да бисте видели свој пулс уживо.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth је искључен. Укључите га да бисте повезали сензор.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Дозволите приступ Bluetooth-у да бисте повезали сензор.';

  @override
  String get sensorsBluetoothUnsupported =>
      'Овај уређај не подржава Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Тражи сензоре';

  @override
  String get sensorsScanning => 'Тражење…';

  @override
  String get sensorsStopScan => 'Заустави';

  @override
  String get sensorsNoDevices => 'Још нема пронађених сензора пулса.';

  @override
  String get sensorsAvailableSection => 'Доступни сензори';

  @override
  String get sensorsSavedSection => 'Сачувани сензор';

  @override
  String get sensorsConnect => 'Повежи';

  @override
  String get sensorsConnecting => 'Повезивање…';

  @override
  String get sensorsConnected => 'Повезано';

  @override
  String get sensorsDisconnect => 'Прекини везу';

  @override
  String get sensorsForget => 'Заборави';

  @override
  String get sensorsConnectionFailed =>
      'Повезивање није успело. Покушајте поново.';

  @override
  String get sensorsPermissionRequired =>
      'За проналажење сензора потребна је дозвола за Bluetooth.';

  @override
  String get sensorsUnknownDevice => 'Непознат сензор';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Снага';

  @override
  String get sensorsPowerHelp =>
      'Упарите Bluetooth мерач снаге да бисте видели своју снагу уживо.';

  @override
  String get sensorsNoPowerDevices => 'Још нема пронађених мерача снаге.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Каденца';

  @override
  String get sensorsCadenceHelp =>
      'Упарите Bluetooth сензор каденце да бисте видели своју каденцу уживо.';

  @override
  String get sensorsNoCadenceDevices => 'Још нема пронађених сензора каденце.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Удаљено пријављивање падова';

  @override
  String get diagnosticsRemoteEnable => 'Шаљи извештаје о падовима';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Шаљи извештаје о падовима и грешкама на дијагностички сервер. Независно је од локалне дијагностике; можете укључити обоје, једно или ништа.';

  @override
  String get diagnosticsRemoteActive => 'Извештаји о падовима се шаљу';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Удаљено пријављивање падова није доступно у овој верзији.';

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
    return '$value ст';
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
  String get unitsTitle => 'Јединице';

  @override
  String get unitsSubtitle =>
      'Јединице за раздаљину, брзину, надморску висину и тежину';

  @override
  String get unitsSystemDefault => 'Према региону уређаја';

  @override
  String get unitsMetric => 'Метричке (км, kg)';

  @override
  String get unitsImperial => 'Империјалне (ми, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'Сервер је покушао да преусмери на небезбедну везу. Захтев је блокиран ради заштите ваших акредитива.';

  @override
  String get errorTooManyRedirects =>
      'Сервер је преусмеравао превише пута. Проверите адресу сервера.';

  @override
  String get audioAnnouncementsTitle => 'Гласовна обавештења';

  @override
  String get audioAnnouncementsSubtitle =>
      'Гласовна ажурирања о раздаљини, времену, темпу или брзини';

  @override
  String get audioAnnouncementsMasterSwitch => 'Најави напредак активности';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Изговара вашу раздаљину, време, темпо или брзину током снимања';

  @override
  String get audioAnnouncementsDuckSwitch => 'Стишај други звук током говора';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Привремено смањује јачину другог звука током сваког обавештења';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Обавештавај током ових активности';

  @override
  String get audioAnnouncementsByDistance => 'Раздаљина';

  @override
  String get audioAnnouncementsByTime => 'Време';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Сваких $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Сваких $minutes мин';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Смањи интервал';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Повећај интервал';

  @override
  String get audioAnnouncementsPreview => 'Пусти пример';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Преглед најаве није доступан на овом уређају';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Промене важе за следеће снимање.';

  @override
  String get recordingViewStats => 'Статистика';

  @override
  String get activitySplitCurrent => 'Тренутна деоница';

  @override
  String get activitySplitLast => 'Последња деоница';

  @override
  String get activityLap => 'Круг';

  @override
  String activityLapNumber(int number) {
    return 'Круг $number';
  }

  @override
  String get activityLapLast => 'Последњи круг';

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
  String get activityLapsHeading => 'Кругови';

  @override
  String get recordingScreenSettingsTitle => 'Екран снимања';

  @override
  String get recordingScreenSettingsSubtitle =>
      'Шта снимање приказује при покретању';

  @override
  String get recordingScreenSettingsDescription =>
      'Изаберите приказ којим почиње ново снимање. У сваком тренутку можете да пребацујете између статистике и мапе; пребацивање не мења ово подешавање.';

  @override
  String get splitSettingsTitle => 'Деонице';

  @override
  String get splitSettingsSubtitle => 'Дужина деонице за сваку активност';

  @override
  String get splitSettingsDescription =>
      'Деонице се приказују током снимања, а обавештења се изговарају на крају сваке деонице.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Омиљене активности';

  @override
  String get favoriteActivitiesSettingsSubtitle => 'Активности приказане прве';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'Ове четири активности приказују се прве када бирате активност, у апликацији и на сату. Остале су под Више активности.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Омиљена $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Обавештења се изговарају на крају сваке деонице. Дужину деонице подесите у Деонице.';

  @override
  String get recordingViewMap => 'Мапа';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Раздаљина $distance. Време $duration. Круг: $lapMetric. Укупно: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'Нема темпа';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value по километру';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value по миљи';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Круг $lap. Време $duration. Раздаљина $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Пријавите се поново да бисте увезли своје здравствене податке.';

  @override
  String get errorHealthDataImportFailed =>
      'Није могуће увести ваше здравствене податке. Покушајте поново.';

  @override
  String get errorHealthDataRefused => 'Сервер није прихватио ову вредност.';

  @override
  String get errorHealthDataSourceLimit =>
      'Ваш налог већ има здравствене податке из онолико апликација колико сервер највише прихвата. Подаци из нове апликације не могу се увести.';

  @override
  String get healthDataTitle => 'Дневни здравствени подаци';

  @override
  String get healthDataSettingsSubtitle => 'Увезите кораке, сан, тежину и воду';

  @override
  String healthDataSetupIntro(String store) {
    return 'Изаберите шта Endurain сме да чита из $store и шаље на ваш сервер. Ништа се не шаље док не покренете увоз или не укључите аутоматски увоз.';
  }

  @override
  String get healthDataTotalPerDay => 'Укупно по дану';

  @override
  String get healthDataSleepAndRecovery => 'Сан и опоравак';

  @override
  String get healthDataSleepDescription =>
      'Фазе, пулс, пулс у мировању, HRV, кисеоник у крви, дисање и температура коже током ноћи';

  @override
  String get healthDataWeightDescription =>
      'Са телесним мастима, ако су измерене';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'Са телесним мастима и телесном водом, ако су измерене';

  @override
  String get healthDataHowFarBack => 'Колико уназад';

  @override
  String get healthDataRange90Days => 'Последњих 90 дана';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Подаци се шаљу на $server. Endurain овде никада не мења ваше податке у $store.';
  }

  @override
  String get healthDataContinue => 'Настави';

  @override
  String get healthDataAutoSubtitle =>
      'Када се апликација отвори и, ако је дозвољено, у позадини';

  @override
  String get healthDataWhatToImport => 'Шта увести';

  @override
  String get healthDataNothingSelected => 'Ништа није изабрано';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Дана са корацима',
      few: 'Дана са корацима',
      one: 'Дан са корацима',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ноћи сна',
      few: 'Ноћи сна',
      one: 'Ноћ сна',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Мерења тежине',
      few: 'Мерења тежине',
      one: 'Мерење тежине',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Дана са уносом воде',
      few: 'Дана са уносом воде',
      one: 'Дан са уносом воде',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Још није увезено';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted корака',
      few: '$formatted корака',
      one: '$formatted корак',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration сна';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume воде';
  }

  @override
  String get healthDataImport => 'Увези';

  @override
  String healthDataImportFrom(String store) {
    return 'Увези из $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Увези $count дана',
      few: 'Увези $count дана',
      one: 'Увези $count дан',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Увоз, дани: $done од $total';
  }

  @override
  String get healthDataStop => 'Заустави';

  @override
  String get healthDataStopping => 'Заустављање…';

  @override
  String get healthDataUpToDate => 'Све је увезено';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Последњи увоз: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'Последњи увоз није довршен';

  @override
  String get healthDataNoneFound =>
      'Нису пронађени здравствени подаци за ове дане.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Приступ за Endurain је можда искључен. iOS не говори апликацијама када је искључен.';

  @override
  String get healthDataHowToChangeIos =>
      'Отворите апликацију Здравље, додирните своју слику профила, затим Апликације и услуге и изаберите Endurain. Укључите податке које желите да увезете.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Није дозвољено у Health Connect-у: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect дели старије дане само ако дозволите „Приступ претходним подацима”.';

  @override
  String get healthDataHistoryLimitIos =>
      'Старији дани се не приказују јер Endurain сме да чита само вашу недавну историју у апликацији Здравље. Да бисте их увезли, отворите апликацију Здравље, додирните своју слику профила, затим Апликације и услуге, изаберите Endurain и дозволите му да чита целу историју.';

  @override
  String healthDataServerLimit(String date) {
    return 'Ваш сервер прима здравствене податке од $date надаље.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Приказани су дани од $date. Увоз обухвата цео период.';
  }

  @override
  String get healthDataImportedEmpty => 'Још ништа није увезено.';

  @override
  String get healthDataInstallDescription =>
      'За увоз здравствених података неопходан је Health Connect. Инсталирајте га или ажурирајте да бисте наставили.';

  @override
  String get healthDataSignInTitle => 'Пријавите се поново да бисте увезли';

  @override
  String get healthDataSignInMessage =>
      'Ваш сервер мора да зна која апликација шаље ове податке. Пријавили сте се пре него што је Endurain почео то да му јавља.';

  @override
  String get healthDataSignInKeepsData =>
      'Ваши снимци и подешавања остају на овом телефону.';

  @override
  String get healthDataSignInButton => 'Пријавите се поново';

  @override
  String healthDataFromTo(String from, String to) {
    return 'Од $from до $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Промена температуре коже';
}
