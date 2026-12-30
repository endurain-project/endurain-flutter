// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get error => '错误';

  @override
  String get ok => '确定';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get back => '返回';

  @override
  String get requiredField => '此字段为必填项';

  @override
  String get invalidUrl => '请输入有效的网址';

  @override
  String get errorActivityUploadFailed => '无法上传活动';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return '无法上传活动：$details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat => '不支持该文件格式';

  @override
  String get errorActivityIngestionInvalidFile => '文件已损坏或无法读取';

  @override
  String get errorActivityIngestionNoActivitiesFound => '文件中未找到任何活动';

  @override
  String get errorActivityIngestionProcessingFailed => '导入活动时出错，请重试。';

  @override
  String get errorActivityIngestionProviderUnavailable => '活动提供方当前不可用，请稍后重试。';

  @override
  String get errorActivityUploadNotConfigured => '尚未配置活动上传';

  @override
  String get errorActivityGpxCleanupFailed => '无法删除临时活动文件';

  @override
  String get errorActivityGpxFileWriteFailed => '无法准备活动上传文件';

  @override
  String get errorActivityLocalActivityNotFound => '找不到此本地活动';

  @override
  String get errorActivityLocalDeleteFailed => '无法删除本地活动';

  @override
  String get errorLocalDataDeleteFailed => '已退出登录，但部分本地数据无法删除';

  @override
  String get errorLocalDataDeleteRecordingInProgress => '请先完成或放弃当前记录，再删除本地数据';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      '这些数据由更新版本的 Endurain 保存。请更新应用后再打开。';

  @override
  String get errorAccountDeletionAlreadyPending => '此账户已在删除中';

  @override
  String get errorAccountDeletionFailed => '无法删除账户，请重试';

  @override
  String get errorAccountDeletionLastAdministrator =>
      '你是此服务器唯一的管理员。请先将其他用户设为管理员，再删除你的账户';

  @override
  String get errorAccountDeletionLoadFailed => '无法加载你的账户信息，请重试';

  @override
  String get errorAccountDeletionStepUpFailed => '密码或验证码不正确';

  @override
  String get errorActivityLocalGpxMissing => '本地活动文件不可用';

  @override
  String get errorActivityLocalLoadFailed => '无法加载本地活动';

  @override
  String get errorActivityLocalRecordInvalid => '无法保存此活动';

  @override
  String get errorActivityLocalSaveFailed => '无法在本地保存活动';

  @override
  String get errorFetchProvidersFailed => '无法加载登录提供商';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return '无法加载登录提供商：$details';
  }

  @override
  String get errorFetchServerSettingsFailed => '无法加载服务器设置';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return '无法加载服务器设置：$details';
  }

  @override
  String get errorHealthGpxBuildFailed => '无法将锻炼数据转换为活动文件';

  @override
  String get errorHealthImportFailed => '无法导入锻炼';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return '无法导入锻炼：$details';
  }

  @override
  String get errorHealthPermissionDenied => '健康数据访问被拒绝';

  @override
  String get errorHealthUnavailable => '此设备上无法使用健康数据';

  @override
  String get errorHealthReadFailed => '无法读取健康数据';

  @override
  String get errorHealthRecordsLoadFailed => '无法加载你的健康数据，请重试。';

  @override
  String get errorHealthRecordsSaveFailed => '无法保存你的更改，请重试。';

  @override
  String get errorHealthEntryChanged => '此内容在此期间已在其他地方被更改。请检查后重新保存。';

  @override
  String get errorHealthEntryExists => '你当天已有自己的记录。再次保存即可更改该记录。';

  @override
  String get errorHealthEntryInvalid => '服务器未接受这些数值。请检查后重试。';

  @override
  String get errorHealthFastOverlaps => '此次断食与另一次断食重叠，或另一次断食仍在进行中。';

  @override
  String get errorHealthSaveFailed => '无法将体能训练保存到健康';

  @override
  String get errorLoginError => '无法登录';

  @override
  String errorLoginErrorWithDetails(String details) {
    return '无法登录：$details';
  }

  @override
  String get errorLoginFailed => '登录失败';

  @override
  String errorLoginFailedWithDetails(String details) {
    return '登录失败：$details';
  }

  @override
  String get errorMfaVerificationError => '无法验证 MFA 代码';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return '无法验证 MFA 代码：$details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA 验证失败';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA 验证失败：$details';
  }

  @override
  String get errorNoSessionIdReceived => '未从服务器收到会话 ID';

  @override
  String get errorMfaSessionMissing => '你的登录会话已丢失。请重新登录。';

  @override
  String get errorSsoCallbackFailed => '无法完成单点登录。请重试。';

  @override
  String get errorNotAuthenticated => '你尚未登录';

  @override
  String get errorPkceVerifierMissingRestartLogin => '未找到登录验证器。请重新开始登录。';

  @override
  String get errorServerUrlNotConfigured => '未配置服务器网址';

  @override
  String get errorInsecureTransportNotAllowed => '此服务器需要安全（HTTPS）连接';

  @override
  String get errorSessionExpired => '你的会话已过期。请重新登录。';

  @override
  String get errorSsoTokenExchangeError => '无法完成 SSO 登录';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return '无法完成 SSO 登录：$details';
  }

  @override
  String get errorTokenExchangeFailed => '令牌交换失败';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return '令牌交换失败：$details';
  }

  @override
  String get errorRequestTimeout => '请求超时。请检查你的连接并重试。';

  @override
  String get errorNetworkUnavailable => '无法连接到服务器。请检查你的连接和服务器地址';

  @override
  String get errorSecureConnectionFailed =>
      '无法与服务器建立安全连接。请检查其证书是否有效且受此设备信任，以及设备的日期和时间是否正确。';

  @override
  String get errorServerUpgradeInProgress => '服务器正在升级。请稍后重试。';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return '此服务器运行的是旧版 Endurain。应用需要 Endurain $minimumVersion 或更高版本。';
  }

  @override
  String get errorSecureStorageDeleteFailed => '无法从安全存储中删除。你的设备存储可能不可用。';

  @override
  String get errorSecureStorageReadFailed => '无法从安全存储中读取。你的设备存储可能不可用。';

  @override
  String get errorSecureStorageWriteFailed => '无法写入安全存储。你的设备存储可能不可用。';

  @override
  String get errorSettingSaveFailed => '无法保存此设置';

  @override
  String get errorUnexpectedResponseFormat => '服务器返回了意外的响应';

  @override
  String get errorUnsupportedHttpMethod => '不支持的 HTTP 方法';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return '不支持的 HTTP 方法：$details';
  }

  @override
  String get errorSignUpFailed => '无法创建账户';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return '无法创建账户：$details';
  }

  @override
  String get errorSignUpResendFailed => '无法重新发送验证邮件。请稍后再试。';

  @override
  String get errorSignUpUsernameTaken => '该用户名已被占用';

  @override
  String get errorSignUpDisabled => '此服务器不接受新账户';

  @override
  String get errorSignUpStepUnsupported => '服务器以此版本应用不支持的步骤回应了注册。请更新应用后重试。';

  @override
  String get errorLoginInvalidCredentials =>
      '用户名或密码错误。如果你刚刚注册，你的账户可能仍在等待邮箱验证或管理员批准。';

  @override
  String get loginTitle => '登录';

  @override
  String get login => '登录';

  @override
  String get logout => '退出登录';

  @override
  String get logoutConfirmTitle => '退出登录';

  @override
  String get logoutConfirmMessage => '确定要退出登录吗？';

  @override
  String get legacyDataTitle => '服务器更新前的活动';

  @override
  String legacyDataMessageWithUsername(String username) {
    return '此设备上保存有服务器更新前属于此服务器上某个账户的活动。它们是你的吗，$username？如果是，仍在等待的活动将上传到你的账户。';
  }

  @override
  String get legacyDataMessage =>
      '此设备上保存有服务器更新前属于此服务器上某个账户的活动。它们属于你刚刚登录的账户吗？如果是，仍在等待的活动将上传到该账户。';

  @override
  String get legacyDataConfirm => '是我的';

  @override
  String get legacyDataDecline => '不是我的';

  @override
  String get errorActivityUploadLimit => '服务器上你正在进行的上传过多。应用稍后会重试。';

  @override
  String get errorPasswordChangeFailed => '无法更改密码';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return '无法更改密码：$details';
  }

  @override
  String get errorSignInStepUnsupported => '此服务器要求的登录步骤不受此版本应用支持。请更新应用后重试。';

  @override
  String get errorSsoEmailMissing => '你的身份提供方未共享电子邮件地址，而创建账户需要该地址。';

  @override
  String get errorSsoEmailUnverified => '你的身份提供方尚未验证你的电子邮件地址。请在那里验证后重试。';

  @override
  String get errorSsoAutoCreateDisabled => '没有与此次登录匹配的账户，且此服务器不会自动创建账户。请联系管理员。';

  @override
  String get errorSsoLinkByEmailDisabled =>
      '已有账户使用此电子邮件地址，但此身份提供方无法登录该账户。请改用其他方式登录，或联系管理员。';

  @override
  String get errorSsoApprovalPending => '你的账户正在等待管理员批准。';

  @override
  String get errorSsoAccountDisabled => '此账户已停用。请联系管理员。';

  @override
  String get errorSsoRedirectNotAllowed =>
      '此服务器不允许从此应用进行单点登录。请让管理员将 com.endurain.endurain:/auth/sso/callback 添加到 ALLOWED_REDIRECT_URIS。';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      '你的管理员要求启用两步验证。请在 Endurain 网页应用中设置，然后重试。';

  @override
  String get errorActivityFileTooLarge => '活动文件对此服务器来说太大';

  @override
  String get errorActivityUnsupportedFileType => '此服务器不接受这种类型的活动文件';

  @override
  String get errorTooManyRequests => '尝试次数过多。请稍候再试。';

  @override
  String get passwordChangeTitle => '选择新密码';

  @override
  String get passwordChangeMessage => '管理员为你设置了密码。请选择新密码以完成登录。';

  @override
  String get newPassword => '新密码';

  @override
  String get confirmNewPassword => '确认新密码';

  @override
  String get passwordsDoNotMatch => '两次输入的密码不一致';

  @override
  String get changePassword => '更改密码';

  @override
  String get logoutServerFailedWarning => '无法从服务器退出登录，但已在本地退出';

  @override
  String get logoutAndDeleteLocalData => '退出登录并删除本地数据';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      '此设备上存储的活动、路线、健康导入记录和手表会话将被删除，包括尚未上传的活动。此操作无法撤销。';

  @override
  String get deleteAccount => '删除账户';

  @override
  String get deleteAccountWarning =>
      '这将永久删除你的 Endurain 账户以及服务器为其保存的所有内容：活动、健康数据、装备和设置。存储在此设备上的活动和健康导入数据也会一并删除。';

  @override
  String get deleteAccountInWebApp =>
      '你的账户通过身份提供商登录，因此需要在 Endurain 网页应用中重新登录来确认删除。请打开网页应用，在其安全设置中删除账户。然后在此处使用“退出登录并删除本地数据”，清除此设备保存的内容。';

  @override
  String get deleteAccountOpenWebApp => '打开网页应用';

  @override
  String get deleteAccountConfirmTitle => '要删除你的账户吗？';

  @override
  String get deleteAccountConfirmMessage => '你的账户及其所有数据将被永久删除，且无法撤销。';

  @override
  String get deleteAccountDone => '你的账户已删除。';

  @override
  String get ssoBrowserLaunchFailed => '无法在系统浏览器中打开 SSO 登录';

  @override
  String ssoSignInWith(String provider) {
    return '使用 $provider 登录';
  }

  @override
  String get ssoOrDivider => '或';

  @override
  String get next => '下一步';

  @override
  String get username => '用户名';

  @override
  String get usernameHint => '请输入你的用户名';

  @override
  String get password => '密码';

  @override
  String get passwordHint => '请输入你的密码';

  @override
  String get showPassword => '显示密码';

  @override
  String get mfaTitle => '双重身份验证';

  @override
  String get mfaCode => 'MFA 代码';

  @override
  String get mfaCodeHint => '请输入 6 位代码';

  @override
  String get mfaCodeRequired => '请输入 MFA 代码';

  @override
  String get mfaBackupCode => '备用代码';

  @override
  String get mfaBackupCodeHint => '请输入一个 8 位备用代码';

  @override
  String get mfaUseBackupCode => '使用备用代码';

  @override
  String get mfaUseAuthenticatorCode => '使用身份验证器代码';

  @override
  String get verify => '验证';

  @override
  String get signUpLink => '还没有账户？注册';

  @override
  String get signUpCreateAccount => '创建账户';

  @override
  String get signUpName => '姓名';

  @override
  String get signUpEmail => '电子邮件';

  @override
  String get signUpConfirmPassword => '确认密码';

  @override
  String get signUpPasswordFromEmail => '你将通过我们发送到你邮箱的链接设置密码。';

  @override
  String get signUpInvalidUsername => '只能使用不带重音的拉丁字母 a–z、数字、点、连字符和下划线';

  @override
  String get signUpInvalidEmail => '请输入有效的电子邮件地址';

  @override
  String signUpPasswordTooShort(int min) {
    return '至少使用 $min 个字符';
  }

  @override
  String signUpCheckEmail(String email) {
    return '请查收邮件。打开我们发送到 $email 的链接，验证你的地址并设置密码。';
  }

  @override
  String get signUpAwaitApproval => '你的账户已创建。管理员批准后你才能登录。';

  @override
  String get signUpReady => '你的账户已创建。现在可以登录了。';

  @override
  String get signUpBackToLogin => '返回登录';

  @override
  String get signUpResendVerification => '重新发送验证邮件';

  @override
  String get signUpResendSent => '如果此地址正在等待验证，新的邮件已在路上。';

  @override
  String get activityDiscard => '放弃';

  @override
  String get activityDiscardConfirmMessage => '这将删除此活动已记录的点。';

  @override
  String get activityDiscardConfirmTitle => '放弃活动？';

  @override
  String get activityLocationPermissionDenied => '记录活动需要位置权限。';

  @override
  String get activityLocationPermissionDeniedForever =>
      '位置权限已被阻止。请打开设置以允许位置访问。';

  @override
  String get activityLocationPrecisionRequired => '记录需要精确位置。请打开设置以允许精确位置。';

  @override
  String get activityLocationServiceDisabled => '位置服务已禁用。';

  @override
  String get activityLocationStreamFailed => '位置更新意外停止。';

  @override
  String get activityGpxGenerationFailed => '无法创建活动 GPX 文件。';

  @override
  String get activityLocalSaveFailed => '无法在此设备上保存此活动。';

  @override
  String get activityOpenSettings => '打开设置';

  @override
  String get activityPause => '暂停';

  @override
  String get activityRecordingEmpty => '未记录任何 GPS 点。';

  @override
  String get activityRecordingFailed => '记录失败。';

  @override
  String get activityResume => '继续';

  @override
  String get activityRetryUpload => '重试上传';

  @override
  String get activityDone => '完成';

  @override
  String get activityViewHistory => '查看历史记录';

  @override
  String get activityDeleteLocal => '删除本地副本';

  @override
  String get activityExportFile => '分享活动文件';

  @override
  String get activityExportFileSubject => 'Endurain 活动';

  @override
  String get activityDeleteLocalConfirmTitle => '删除本地活动？';

  @override
  String get activityDeleteLocalConfirmMessage => '这将从此设备中移除本地活动记录和活动文件。';

  @override
  String get activityStart => '开始';

  @override
  String get activityTrackingNotificationTitle => '正在记录活动';

  @override
  String get activityTrackingNotificationText => 'Endurain 正在跟踪你的位置以记录此活动。';

  @override
  String get activityStatDistance => '距离';

  @override
  String get activityStatDuration => '时间';

  @override
  String get activityStatElapsedTime => '经过时间';

  @override
  String get activityStatSpeed => '速度';

  @override
  String get activityStatPace => '配速';

  @override
  String get activityStatMaxSpeed => '最高速度';

  @override
  String get activityStatElevationGain => '累计爬升';

  @override
  String get activityStatHeartRate => '心率';

  @override
  String get activityStatAvgHeartRate => '平均心率';

  @override
  String get activityStatPower => '功率';

  @override
  String get activityStatAvgPower => '平均功率';

  @override
  String get activityStatCadence => '踏频';

  @override
  String get activityStatAvgCadence => '平均踏频';

  @override
  String get activityStop => '停止';

  @override
  String get activityStopAndSave => '停止并保存';

  @override
  String get activityStopConfirmMessage => '请选择保留此记录还是放弃它。';

  @override
  String get activityStopConfirmTitle => '结束活动？';

  @override
  String get activityStopping => '正在停止';

  @override
  String get activityTypeHike => '徒步';

  @override
  String get activityTypeLabel => '活动类型';

  @override
  String get activityTypeOther => '其他';

  @override
  String get activityTypeRide => '骑行';

  @override
  String get activityTypeRun => '跑步';

  @override
  String get activityTypeWalk => '步行';

  @override
  String get activityTypeTrailRun => '越野跑';

  @override
  String get activityTypeTrackRun => '田径场跑步';

  @override
  String get activityTypeGravelRide => '砾石骑行';

  @override
  String get activityTypeMtbRide => '山地骑行';

  @override
  String get activityTypeCommutingRide => '通勤骑行';

  @override
  String get activityTypeEbikeRide => '电助力自行车骑行';

  @override
  String get activityTypeEbikeMountainRide => '电助力山地骑行';

  @override
  String get activityTypeSnowShoeing => '雪鞋徒步';

  @override
  String get activityTypeSailing => '帆船';

  @override
  String get activityTypeRowing => '赛艇';

  @override
  String get activityTypeKayaking => '皮划艇';

  @override
  String get activityTypeStandUpPaddling => '站立式桨板';

  @override
  String get activityTypeSurf => '冲浪';

  @override
  String get activityTypeWindsurf => '帆板';

  @override
  String get activityTypeOpenWaterSwimming => '公开水域游泳';

  @override
  String get activityTypeAlpineSki => '高山滑雪';

  @override
  String get activityTypeNordicSki => '越野滑雪';

  @override
  String get activityTypeSnowboard => '单板滑雪';

  @override
  String get activityTypeIceSkate => '滑冰';

  @override
  String get activityTypeInlineSkating => '轮滑';

  @override
  String get activityTypeGroupRunning => '跑步';

  @override
  String get activityTypeGroupCycling => '骑行';

  @override
  String get activityTypeGroupWalking => '步行与徒步';

  @override
  String get activityTypeGroupWater => '水上运动';

  @override
  String get activityTypeGroupWinter => '冬季运动';

  @override
  String get activityTypeMore => '更多活动';

  @override
  String get activityUploadFailed => '上传失败';

  @override
  String get activityUploadCleanupFailed => '已上传，但清理失败';

  @override
  String get activityUploadReady => '准备上传';

  @override
  String get activityUploadAwaitingSignIn => '已保存在此设备上。登录后将上传。';

  @override
  String get activityUploaded => '已上传';

  @override
  String get activityUploading => '正在上传';

  @override
  String get activityUploadStatusPending => '待处理';

  @override
  String get activityUploadStatusUploaded => '已上传';

  @override
  String get activityUploadStatusFailed => '失败';

  @override
  String get activityHistoryTitle => '活动历史记录';

  @override
  String get activityHistorySettingsSubtitle => '保存在此设备上的已完成活动';

  @override
  String get activityRetainUploadedFiles => '保留已上传的活动文件';

  @override
  String get activityRetainUploadedFilesSubtitle => '上传后将已完成的活动文件存储在应用的私有存储中。';

  @override
  String get activityAutoPauseTitle => '自动暂停';

  @override
  String get activityAutoPauseSubtitle => '停止移动时自动暂停';

  @override
  String get activityAutoPauseToggleLabel => '自动暂停';

  @override
  String get activityAutoPauseToggleDescription =>
      '当你停止移动时自动暂停记录，一旦你重新开始移动即恢复。';

  @override
  String get activityAutoPauseDelayHelperText => '选择在暂停前等待多长时间没有移动。';

  @override
  String get activityAutoPauseWearOsNote =>
      'Wear OS 应用也使用此设置。你一停下就会暂停，没有延迟。自动暂停仅适用于手表支持的活动。手表上已在进行的体能训练会保持开始时的设置。';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Apple Watch 应用也使用这些设置。手表上已在进行的体能训练会保持开始时的设置。';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get activityHealthHeartRateToggleLabel => '来自 Apple 健康的心率';

  @override
  String get activityHealthHeartRateToggleDescription =>
      '记录 AirPods Pro 3 等设备的心率。此时开始记录会结束其他应用中正在进行的体能训练。连接蓝牙心率传感器时不使用。';

  @override
  String get activityHealthHeartRateQuestionTitle => '要使用 Apple 健康中的心率吗？';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      '这样会记录 AirPods Pro 3 等设备的心率。iOS 仅在 Endurain 运行体能训练时允许这样做，而这会结束其他应用中正在进行的体能训练。你可以稍后在“设置”>“传感器”中更改。';

  @override
  String get activityHealthHeartRateQuestionAccept => '使用心率';

  @override
  String get activityHealthHeartRateQuestionDecline => '不使用';

  @override
  String get activityAutoPausedIndicator => '自动暂停中';

  @override
  String get activityPausedIndicator => '已暂停';

  @override
  String get activityLiveActivityStale => '打开 Endurain 以继续记录';

  @override
  String get startCountdownSettingsTitle => '开始倒计时';

  @override
  String get startCountdownSettingsSubtitle => '开始记录前倒计时';

  @override
  String get startCountdownToggleLabel => '开始前倒计时';

  @override
  String get startCountdownToggleDescription => '让你在记录开始前有时间收好手机。';

  @override
  String get startCountdownDurationHelperText => '选择倒计时的时长。';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get startCountdownVoiceLabel => '语音播报倒计时';

  @override
  String get startCountdownVoiceDescription => '播报最后几秒，并在记录开始时提示。';

  @override
  String get activityStartCountdownTitle => '距离开始记录';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return '剩余秒数：$seconds';
  }

  @override
  String get activityStartCountdownStartNow => '立即开始';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds 秒';
  }

  @override
  String get audioAnnouncementsRecordingStarted => '记录已开始';

  @override
  String get audioAnnouncementsAutoPaused => '记录已暂停';

  @override
  String get audioAnnouncementsAutoResumed => '记录已恢复';

  @override
  String get activityHistoryEmpty => '此设备上未保存已完成的活动。';

  @override
  String get activityHistoryLoadFailed => '无法加载本地活动。';

  @override
  String get activityHistoryRefresh => '刷新';

  @override
  String get activityHistoryLocalActivities => '本地活动';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return '时长：$duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return '距离：$distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return '上传：$status';
  }

  @override
  String get activityHistoryLoadMore => '加载更多';

  @override
  String get activityHistoryDetailsTitle => '活动详情';

  @override
  String get activityHistoryDetailsMissing => '此本地活动不再可用。';

  @override
  String get activityHistorySummary => '摘要';

  @override
  String get activityHistoryActions => '操作';

  @override
  String get activityHistoryType => '类型';

  @override
  String get activityHistoryStartedAt => '开始';

  @override
  String get activityHistoryEndedAt => '结束';

  @override
  String get activityHistoryDurationLabel => '时长';

  @override
  String get activityHistoryDistanceLabel => '距离';

  @override
  String get activityHistoryAverageSpeed => '平均速度';

  @override
  String get activityHistoryPointCount => 'GPS 点';

  @override
  String get activityHistoryUploadStatusLabel => '上传';

  @override
  String get activityHistoryFileStatus => '活动文件';

  @override
  String get activityRouteMapSemanticsLabel => '活动路线地图';

  @override
  String get activityHistoryFileAvailable => '已保存在此设备上';

  @override
  String get activityHistoryFileMissing => '此设备上不可用';

  @override
  String get recordTab => '记录';

  @override
  String get myLocation => '我的位置';

  @override
  String get mapSemanticsLabel => '显示你的位置和已记录路线的地图';

  @override
  String get settingsTab => '设置';

  @override
  String get endurainTrademarkNotice => 'Endurain® 是 João Vitória Silva 的注册商标。';

  @override
  String get settingsScreen => '设置';

  @override
  String get settingsSectionAccount => '账户';

  @override
  String get settingsSectionGeneral => '通用';

  @override
  String get settingsSectionRecording => '记录';

  @override
  String get settingsSectionDevices => '设备与集成';

  @override
  String get settingsSectionData => '数据';

  @override
  String get settingsSectionPrivacySupport => '隐私与支持';

  @override
  String get deviceAccessTitle => '设备访问权限';

  @override
  String get deviceAccessSubtitle => '管理位置和健康数据访问';

  @override
  String get deviceAccessLocationSection => '位置';

  @override
  String get deviceAccessHealthSection => '健康数据';

  @override
  String get deviceAccessLocationTitle => '位置访问权限';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => '蓝牙访问权限';

  @override
  String get deviceAccessBluetoothAllowed => '已允许';

  @override
  String get deviceAccessBluetoothOff => '蓝牙已关闭';

  @override
  String get deviceAccessBluetoothBlocked => '已在系统设置中阻止';

  @override
  String get deviceAccessBluetoothNotAllowed => '不允许';

  @override
  String get deviceAccessBluetoothUnavailable => '在此设备上不可用';

  @override
  String get deviceAccessChecking => '正在检查访问权限…';

  @override
  String get deviceAccessLocationServicesOff => '定位服务已关闭';

  @override
  String get deviceAccessLocationAlways => '一直允许';

  @override
  String get deviceAccessLocationWhileUsing => '使用应用期间允许';

  @override
  String get deviceAccessLocationApproximate => '已允许，仅限大致位置';

  @override
  String get deviceAccessLocationBlocked => '已在系统设置中阻止';

  @override
  String get deviceAccessLocationNotAllowed => '不允许';

  @override
  String get deviceAccessHealthUnavailable => '在此设备上不可用';

  @override
  String get deviceAccessHealthRequired => '需要 Health Connect';

  @override
  String get deviceAccessHealthSetUp => '已设置健康数据访问权限';

  @override
  String get deviceAccessHealthNeedsAttention => '访问需要注意';

  @override
  String get deviceAccessHealthNotAllowed => '不允许';

  @override
  String get language => '语言';

  @override
  String get languageSystemDefault => '系统默认';

  @override
  String get serverSettings => '服务器';

  @override
  String get signInConnectServer => '登录';

  @override
  String get signInConnectServerSubtitle => '立即离线记录，稍后同步你的活动';

  @override
  String get serverSettingsTitle => '服务器设置';

  @override
  String connectedToServer(String server) {
    return '已连接到$server';
  }

  @override
  String get loggedIn => '已登录';

  @override
  String get serverNotSecure => '不安全 (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return '你的 Endurain 服务器需要更新到 $minimumVersion 或更高版本。在此之前，活动会保留在这部手机上，并在更新后上传。';
  }

  @override
  String get serverSignInHintBanner => '活动会保存在这部手机上。登录你的 Endurain 服务器即可上传。';

  @override
  String get serverSignInHintDismiss => '隐藏';

  @override
  String get notConfigured => '未配置';

  @override
  String get notLoggedIn => '未登录';

  @override
  String get serverUrl => '服务器网址';

  @override
  String get serverProtocol => '协议';

  @override
  String get serverUrlHint => 'example.com';

  @override
  String loginDiscoveredServer(String url) {
    return '正在登录 $url';
  }

  @override
  String get warnHttpServerUrlTitle => '不安全的连接';

  @override
  String get warnHttpServerUrlMessage =>
      '此服务器网址使用普通 HTTP。你的登录凭据和数据将在不加密的情况下传输。仅在你了解并接受风险时才继续。';

  @override
  String get warnHttpServerUrlConfirm => '仍然继续';

  @override
  String get tileServerUrl => '地图瓦片服务器网址';

  @override
  String get mapTilesSettingsTitle => '地图瓦片';

  @override
  String get mapTilesSettingsSubtitle => '用于绘制地图的瓦片服务器';

  @override
  String get mapTilesSettingsNote => '仅在连接此服务器时生效。重新登录后，如果服务器有瓦片设置，将替换为该设置。';

  @override
  String get mapTilesSettingsLoadFailed => '无法加载地图瓦片设置。';

  @override
  String get tryAgain => '重试';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => '不同的瓦片服务器主机';

  @override
  String get tileServerHostWarningMessage =>
      '瓦片服务器主机与你的 Endurain 服务器主机不同。瓦片将从第三方服务器加载。是否要继续？';

  @override
  String get savedSuccessfully => '设置已成功保存';

  @override
  String get diagnostics => '诊断';

  @override
  String get diagnosticsSubtitle => '本地崩溃上下文';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get privacyPolicySubtitle => 'Endurain 如何处理你的数据';

  @override
  String get openLinkFailed => '无法打开链接';

  @override
  String get diagnosticsTitle => '诊断';

  @override
  String get diagnosticsCollection => '收集';

  @override
  String get diagnosticsEnable => '收集诊断信息';

  @override
  String get diagnosticsEnableSubtitle => '在此设备上存储最近的应用事件和错误';

  @override
  String get diagnosticsDisabled => '诊断信息收集已关闭。开启后即可开始在此设备上记录应用事件和错误。';

  @override
  String get diagnosticsEmpty => '尚未捕获任何诊断信息。';

  @override
  String get diagnosticsCopy => '复制';

  @override
  String get diagnosticsCopied => '诊断已复制';

  @override
  String get diagnosticsClear => '清除';

  @override
  String get diagnosticsCleared => '诊断已清除';

  @override
  String get diagnosticsSummary => '摘要';

  @override
  String get diagnosticsLastUpdated => '上次更新';

  @override
  String diagnosticsEventsCount(int count) {
    return '事件：$count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return '错误：$count';
  }

  @override
  String get diagnosticsEvents => '事件';

  @override
  String get diagnosticsNoEvents => '未捕获任何事件';

  @override
  String diagnosticsEventTitle(String event) {
    return '事件：$event';
  }

  @override
  String get diagnosticsErrors => '错误';

  @override
  String diagnosticsErrorTitle(String type) {
    return '错误：$type';
  }

  @override
  String get diagnosticsActions => '操作';

  @override
  String get diagnosticsRawReport => '原始报告';

  @override
  String get healthSyncSettingsTitle => '健康同步';

  @override
  String get healthSyncSettingsSubtitle => '从你的健康平台导入锻炼数据';

  @override
  String get healthSyncScreenTitle => '健康同步';

  @override
  String get healthAccessScreenTitle => '健康数据访问权限';

  @override
  String get healthAccessSettingsSubtitle => '保存记录并导入体能训练';

  @override
  String get healthAccessSaveSection => '保存';

  @override
  String get healthAccessImportSection => '导入';

  @override
  String get healthAccessImportSignedOut => '登录 Endurain 服务器以导入体能训练。';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS 不会告诉 App 是否可以读取“健康”数据。如果导入时缺少体能训练，请在“健康”App 中检查 Endurain 的读取权限。';

  @override
  String get healthAccessHowToChange => '如何更改访问权限';

  @override
  String get healthAccessHowToChangeIos =>
      '打开“健康”App，轻点你的个人资料图片，然后轻点“App 和服务”，并选择 Endurain。打开 Endurain 可以共享的项目以保存你的记录，以及可以读取的项目以导入你的体能训练。';

  @override
  String get healthAccessAllow => '允许访问';

  @override
  String get healthAccessWorkouts => '锻炼';

  @override
  String get healthAccessWorkoutRoutes => '锻炼路线';

  @override
  String get healthAccessHeartRate => '心率';

  @override
  String get healthAccessDistance => '距离';

  @override
  String get healthAccessEnergy => '消耗的能量';

  @override
  String get healthAccessAllowed => '已允许';

  @override
  String get healthAccessNeedsAttention => '需要注意';

  @override
  String get healthAccessManagedBySystem => '由系统设置管理';

  @override
  String get healthAccessBlockedTitle => '在 Health Connect 中允许访问';

  @override
  String get healthAccessBlockedMessage =>
      '访问权限被拒绝两次后，Health Connect 将不再询问。请打开 Health Connect，允许 Endurain 保存和读取体能训练、路线、距离和心率。';

  @override
  String get healthAccessOpenHealthConnect => '打开 Health Connect';

  @override
  String get healthSyncAuthorize => '开始导入';

  @override
  String get healthSyncInstallProvider => '安装 Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      '需要 Health Connect 才能同步锻炼。请安装后继续。';

  @override
  String get healthSyncUnsupported => '健康同步在此设备上不可用。';

  @override
  String get healthSyncSelectAll => '全选';

  @override
  String get healthSyncClearSelection => '清除';

  @override
  String healthSyncImportSelected(int count) {
    return '导入所选内容 ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return '已导入 $count 项锻炼。';
  }

  @override
  String get healthSyncNoRouteLabel => '没有 GPS 路线';

  @override
  String get healthSyncRouteWithheldLabel => '需要路线访问权限';

  @override
  String get healthSyncEmptyState => '所选日期范围内未找到锻炼。';

  @override
  String get healthSyncEmptyAccessHintIos =>
      '如果缺少某项锻炼，请在“健康”App 中检查是否允许 Endurain 读取锻炼。此权限关闭时，iOS 不会通知 Endurain。';

  @override
  String get healthSyncRouteConsentGuidance =>
      '在授予锻炼路线访问权限之前，部分锻炼无法导入。请打开 Health Connect → 权限，并允许 Endurain 访问锻炼路线。';

  @override
  String get healthSyncNoRouteHintIos =>
      '没有 GPS 路线的户外锻炼将不带地图上传。如果“健康”App 为其中某项显示了路线，请在“健康”App 中打开你的个人资料，然后打开“App 和服务”，选择 Endurain，并开启“体能训练路线”。';

  @override
  String get healthSyncHistoryAccessGuidance =>
      '部分较早的锻炼可能缺失。如果不允许“访问过往数据”，Health Connect 只会分享从你首次授予 Endurain 访问权限前 30 天开始的锻炼。';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      '未显示较早的体能训练，因为 Endurain 只能读取你在“健康”中的近期历史记录。要导入它们，请打开“健康”App，轻点你的个人资料图片，然后轻点“App 和服务”，选择 Endurain 并允许它读取你的全部历史记录。';

  @override
  String get healthSyncReviewAccess => '查看访问权限';

  @override
  String get healthSyncAutoSyncTitle => '自动导入';

  @override
  String get healthSyncAutoSyncSubtitle => '新的锻炼：在打开应用时导入，若获允许也会在后台导入。';

  @override
  String get healthSyncStopImporting => '停止导入';

  @override
  String get healthSyncStopImportingTitle => '要停止导入体能训练吗？';

  @override
  String get healthSyncStopImportingMessage =>
      '自动导入将关闭，此手机将忘记它为此服务器导入过哪些体能训练。已导入的活动仍保留在你的历史记录中，Endurain 也会保留其健康数据访问权限。';

  @override
  String get healthSyncBadgeNonImportable => '无法导入';

  @override
  String get healthSaveToggleLabel => '保存记录';

  @override
  String get healthSaveToggleDescriptionIos =>
      '你在这台 iPhone 上记录的每次体能训练都会连同路线、距离和心率添加到 Apple 健康。Apple Watch 会自行保存它的体能训练。';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      '你在这部手机或 Wear OS 手表上记录的每次锻炼都会连同路线、距离和心率添加到 Health Connect。';

  @override
  String get healthSaveAccessMissing => 'Endurain 没有保存体能训练的权限。';

  @override
  String get healthSyncViewAvailable => '可导入';

  @override
  String get healthSyncViewImported => '已导入';

  @override
  String get healthSyncDateRange => '锻炼日期范围';

  @override
  String get healthSyncRange30Days => '最近30天';

  @override
  String get healthSyncRange3Months => '最近3个月';

  @override
  String get healthSyncRange6Months => '最近6个月';

  @override
  String get healthSyncRangeYear => '最近一年';

  @override
  String get healthSyncRangeAll => '全部历史';

  @override
  String get healthSyncRangeCustom => '自定义范围';

  @override
  String get healthSyncImportedEmpty => '此连接没有已导入的锻炼。';

  @override
  String healthSyncImportedAt(String dateTime) {
    return '导入时间：$dateTime';
  }

  @override
  String get healthSyncRestore => '恢复';

  @override
  String get healthTab => '健康';

  @override
  String get healthGroupRecovery => '恢复';

  @override
  String get healthGroupBody => '身体';

  @override
  String get healthGroupHabits => '日常习惯';

  @override
  String get healthMetricSleep => '睡眠';

  @override
  String get healthMetricRestingHeartRate => '静息心率';

  @override
  String get healthMetricOvernightHrv => '夜间 HRV';

  @override
  String get healthMetricSkinTemperature => '皮肤温度';

  @override
  String get healthMetricWeight => '体重';

  @override
  String get healthMetricSteps => '步数';

  @override
  String get healthMetricWater => '饮水量';

  @override
  String get healthMetricFasting => '断食';

  @override
  String get healthMetricBowelMovements => '排便';

  @override
  String get healthFromBaseline => '相对于你的基线值';

  @override
  String get healthNoDataToday => '今天暂无数据';

  @override
  String get healthNoDataYet => '暂无数据';

  @override
  String healthTarget(String value) {
    return '目标：$value';
  }

  @override
  String get healthNoTarget => '未设置目标';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$target 的 $percent';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => '今天';

  @override
  String get healthYesterday => '昨天';

  @override
  String healthCountToday(String count) {
    return '今天 $count 次';
  }

  @override
  String get healthLastFast => '上次断食';

  @override
  String get healthNotFasting => '未在断食';

  @override
  String get healthRangeWeek => '7天';

  @override
  String get healthRangeMonth => '30天';

  @override
  String get healthRangeQuarter => '90天';

  @override
  String get healthRangeYear => '一年';

  @override
  String get healthRangeAll => '全部';

  @override
  String healthAveragePerDay(String period) {
    return '日均值，$period';
  }

  @override
  String healthAverageOver(String period) {
    return '平均值，$period';
  }

  @override
  String healthLatest(String day) {
    return '最新，$day';
  }

  @override
  String get healthBestDay => '最佳日';

  @override
  String get healthBestWeek => '最佳周';

  @override
  String get healthBestMonth => '最佳月份';

  @override
  String get healthLongestNight => '最长一晚';

  @override
  String get healthLowest => '最低';

  @override
  String get healthHighest => '最高';

  @override
  String get healthDaysOnTarget => '达标天数';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count/$total';
  }

  @override
  String get healthWeightChange => '变化';

  @override
  String get healthBodyFat => '体脂率';

  @override
  String get healthDays => '每日记录';

  @override
  String get healthNights => '每晚记录';

  @override
  String get healthEntries => '记录';

  @override
  String get healthFasts => '断食记录';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个其他来源',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => '在 Endurain 中录入';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin（经由 $app）';
  }

  @override
  String get healthSourceUnnamed => '未命名来源';

  @override
  String get healthWeeklyAverages => '每个点代表一周的日均值。';

  @override
  String get healthMonthlyAverages => '每个点代表一个月的日均值。';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你的服务器显示最近 $count 天的健康数据。',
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
    return '$metric，$period。平均 $average，最低 $lowest，最高 $highest。';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric，近期趋势';
  }

  @override
  String get healthNoRecords => '此时间段内没有记录';

  @override
  String get healthGuestTitle => '你的健康数据，尽在一处';

  @override
  String get healthGuestMessage => '登录 Endurain 服务器，即可查看你的睡眠、体重、步数等。';

  @override
  String get healthServerTooOldTitle => '请更新你的服务器';

  @override
  String healthServerTooOldMessage(String version) {
    return '服务器更新后，你的健康数据将显示在这里。服务器当前运行的是 Endurain $version。';
  }

  @override
  String get healthEmptyTitle => '暂无健康数据';

  @override
  String get healthLoadFailedTitle => '无法加载你的健康数据';

  @override
  String get healthRefreshFailed => '刷新失败。当前显示的是之前的数值。';

  @override
  String healthAsleepBetween(String start, String end) {
    return '睡眠时段：$start 至 $end';
  }

  @override
  String get healthAsleep => '睡眠';

  @override
  String healthSleepScore(String score) {
    return '评分：$score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return '评分：$score（由 Endurain 计算）';
  }

  @override
  String get healthStageAwake => '清醒';

  @override
  String get healthStageRem => '快速眼动';

  @override
  String get healthStageLight => '浅睡';

  @override
  String get healthStageDeep => '深睡';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return '睡眠阶段，$start 至 $end';
  }

  @override
  String get healthDuringTheNight => '夜间数据';

  @override
  String get healthHeartRate => '心率';

  @override
  String get healthBloodOxygen => '血氧';

  @override
  String get healthBreathing => '呼吸';

  @override
  String get healthHrvRmssd => 'HRV（rMSSD）';

  @override
  String get healthHrvSdnn => 'HRV（SDNN）';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low 至 $high';
  }

  @override
  String healthLowestValue(String value) {
    return '最低 $value';
  }

  @override
  String get healthHrvBalanced => '均衡';

  @override
  String get healthHrvUnbalanced => '失衡';

  @override
  String get healthHrvLow => '偏低';

  @override
  String get healthHrvPoor => '较差';

  @override
  String get healthFastInProgress => '断食进行中';

  @override
  String healthFastStarted(String time) {
    return '开始时间：$time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return '预计达标时间：$time';
  }

  @override
  String get healthFastTargetReached => '已达到目标';

  @override
  String get healthFastTotal => '总断食次数';

  @override
  String get healthFastStreak => '当前连续';

  @override
  String get healthFastLongestStreak => '最长连续';

  @override
  String get healthFastAverage => '平均时长';

  @override
  String get healthFastTime => '总时长';

  @override
  String get healthFastCompletion => '完成率';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => '每日一餐';

  @override
  String get healthFastCustom => '自定义';

  @override
  String get healthFastStatusInProgress => '进行中';

  @override
  String get healthFastStatusCompleted => '已完成';

  @override
  String get healthFastStatusBroken => '已中断';

  @override
  String get healthFastStatusCancelled => '已取消';

  @override
  String get healthFastsEmpty => '暂无断食记录';

  @override
  String healthBristolType(String type) {
    return 'Bristol $type 型';
  }

  @override
  String get healthStoolBrown => '棕色';

  @override
  String get healthStoolDarkBrown => '深棕色';

  @override
  String get healthStoolLightBrown => '浅棕色';

  @override
  String get healthStoolYellow => '黄色';

  @override
  String get healthStoolGreen => '绿色';

  @override
  String get healthStoolBlack => '黑色';

  @override
  String get healthStoolRed => '红色';

  @override
  String get healthStoolWhite => '白色';

  @override
  String healthWaterOwnNow(String value) {
    return '目前 $value';
  }

  @override
  String get healthAddComposition => '添加身体成分';

  @override
  String get healthAddStages => '添加睡眠阶段';

  @override
  String get healthEnterTotal => '输入总量';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label（$unit）';
  }

  @override
  String get healthTimeInFuture => '该时间在未来。';

  @override
  String get healthWaterTotal => '当日总量';

  @override
  String get healthFastLength => '时长';

  @override
  String get healthOrderUnsavedTitle => '放弃新顺序？';

  @override
  String get healthOrderUnsavedMessage => '你尚未保存该顺序。';

  @override
  String get healthLogTitle => '你想记录什么？';

  @override
  String get healthLogEntry => '添加记录';

  @override
  String healthLogMetric(String metric) {
    return '记录：$metric';
  }

  @override
  String get healthEditEntry => '编辑记录';

  @override
  String get healthDeleteEntry => '删除记录';

  @override
  String get healthDeleteTitle => '要删除此记录吗？';

  @override
  String get healthDeleteMessage => '该记录将从你的服务器中删除。此操作无法撤销。';

  @override
  String healthDeleteImportedMessage(String source) {
    return '该记录将从你的服务器中删除，但不会从 $source 中删除。此操作无法撤销。';
  }

  @override
  String get healthDelete => '删除';

  @override
  String get healthDay => '日期';

  @override
  String get healthWokeUpOn => '醒来日期';

  @override
  String get healthEmptyMessage => '添加第一条记录，或导入手机中已有的数据。';

  @override
  String healthSaveValue(String value) {
    return '保存 $value';
  }

  @override
  String get healthFieldRequired => '请输入数值。';

  @override
  String healthFieldRange(String lowest, String highest) {
    return '请输入 $lowest 到 $highest 之间的数值。';
  }

  @override
  String healthOwnEntryNote(String source) {
    return '将保存为你自己的记录。Endurain 将使用它来代替 $source 的数据，除非你在来源顺序中将 $source 排在首位。';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '目前 $value，来自 $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => '体水分率';

  @override
  String get healthMuscleMass => '肌肉量';

  @override
  String get healthBoneMass => '骨量';

  @override
  String get healthFellAsleep => '入睡时间';

  @override
  String get healthWokeUp => '醒来时间';

  @override
  String get healthTimeAsleep => '睡眠时长';

  @override
  String get healthHours => '小时';

  @override
  String get healthMinutes => '分钟';

  @override
  String get healthSleepTooLong => '该时长超过了整晚的时长。';

  @override
  String get healthStagesTooLong => '深睡、浅睡和快速眼动睡眠的总和超过了睡眠时长。';

  @override
  String get healthNotSet => '未设置';

  @override
  String get healthDateTime => '日期和时间';

  @override
  String get healthStoolType => 'Bristol 粪便类型';

  @override
  String get healthBristol1 => '1. 分散的硬块';

  @override
  String get healthBristol2 => '2. 表面凹凸的香肠状';

  @override
  String get healthBristol3 => '3. 表面有裂痕的香肠状';

  @override
  String get healthBristol4 => '4. 光滑柔软的香肠状';

  @override
  String get healthBristol5 => '5. 边缘清晰的软团块';

  @override
  String get healthBristol6 => '6. 边缘毛糙的糊状';

  @override
  String get healthBristol7 => '7. 水样';

  @override
  String get healthStoolColor => '颜色';

  @override
  String get healthNotes => '备注';

  @override
  String get healthStartFast => '开始断食';

  @override
  String get healthEditFast => '编辑断食';

  @override
  String get healthFastType => '断食类型';

  @override
  String get healthFastStart => '开始';

  @override
  String get healthFastEnd => '结束';

  @override
  String get healthFastResult => '结果';

  @override
  String get healthFastEndBeforeStart => '结束时间必须晚于开始时间。';

  @override
  String get healthCompleteFast => '完成断食';

  @override
  String get healthBreakFast => '提前结束';

  @override
  String get healthBreakFastTitle => '要提前结束此次断食吗？';

  @override
  String get healthBreakFastMessage => '断食将立即结束，并保存为已中断。';

  @override
  String get healthCancelFast => '取消断食';

  @override
  String get healthCancelFastTitle => '要取消此次断食吗？';

  @override
  String get healthCancelFastMessage => '断食将立即结束，并保存为已取消。';

  @override
  String get healthKeepFasting => '继续断食';

  @override
  String get healthSetTarget => '设置目标';

  @override
  String healthTargetTitle(String metric) {
    return '目标：$metric';
  }

  @override
  String get healthTargetPerDay => '每天';

  @override
  String get healthTargetHint => '留空表示不设目标。';

  @override
  String get healthUsed => '采用';

  @override
  String get healthDaySourcesNote => 'Endurain 会使用你的来源顺序中第一个有数值的来源。';

  @override
  String get healthChangeOrder => '更改来源顺序';

  @override
  String get healthSources => '数据来源';

  @override
  String get healthSourcesSubtitle => '你的数据来自哪里，以及优先使用哪些';

  @override
  String get healthSourcesOrderNote => '当某天有多个数值时，使用此列表中第一个有数值的来源。这也适用于过去的日期。';

  @override
  String get healthSaveOrder => '保存顺序';

  @override
  String get healthOrderSaved => '顺序已保存。';

  @override
  String get healthYourSources => '你的来源';

  @override
  String healthSourceSince(String date) {
    return '自 $date 起';
  }

  @override
  String get healthRenameSource => '重命名来源';

  @override
  String get healthSourceName => '名称';

  @override
  String get healthSourceNameHint => '留空则使用应用本身的名称。';

  @override
  String get sensorsTitle => '传感器';

  @override
  String get sensorsSettingsSubtitle => '心率监测器和其他外部传感器';

  @override
  String get sensorsHeartRateSection => '心率';

  @override
  String get sensorsHeartRateHelp => '配对蓝牙心率监测器以实时查看你的心率。';

  @override
  String get sensorsBluetoothOff => '蓝牙已关闭。请开启以连接传感器。';

  @override
  String get sensorsBluetoothUnauthorized => '请允许蓝牙访问以连接传感器。';

  @override
  String get sensorsBluetoothUnsupported =>
      '此设备不支持蓝牙低功耗（Bluetooth Low Energy）。';

  @override
  String get sensorsScan => '扫描传感器';

  @override
  String get sensorsScanning => '正在扫描…';

  @override
  String get sensorsStopScan => '停止';

  @override
  String get sensorsNoDevices => '尚未找到心率传感器。';

  @override
  String get sensorsAvailableSection => '可用传感器';

  @override
  String get sensorsSavedSection => '已保存的传感器';

  @override
  String get sensorsConnect => '连接';

  @override
  String get sensorsConnecting => '正在连接…';

  @override
  String get sensorsConnected => '已连接';

  @override
  String get sensorsDisconnect => '断开连接';

  @override
  String get sensorsForget => '忘记';

  @override
  String get sensorsConnectionFailed => '无法连接。请重试。';

  @override
  String get sensorsPermissionRequired => '查找传感器需要蓝牙权限。';

  @override
  String get sensorsUnknownDevice => '未知传感器';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => '功率';

  @override
  String get sensorsPowerHelp => '配对蓝牙功率计以实时查看你的功率。';

  @override
  String get sensorsNoPowerDevices => '尚未找到功率计。';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => '踏频';

  @override
  String get sensorsCadenceHelp => '配对蓝牙踏频传感器以实时查看你的踏频。';

  @override
  String get sensorsNoCadenceDevices => '尚未找到踏频传感器。';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => '远程崩溃报告';

  @override
  String get diagnosticsRemoteEnable => '发送崩溃报告';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      '将崩溃和错误报告发送到诊断服务器。这与本地诊断相互独立；你可以同时启用两者、其中之一或都不启用。';

  @override
  String get diagnosticsRemoteActive => '正在发送崩溃报告';

  @override
  String get diagnosticsRemoteNeedsServer => '此版本不支持远程崩溃报告。';

  @override
  String unitMeter(String value) {
    return '$value 米';
  }

  @override
  String unitKilometer(String value) {
    return '$value 公里';
  }

  @override
  String unitFoot(String value) {
    return '$value 英尺';
  }

  @override
  String unitMile(String value) {
    return '$value 英里';
  }

  @override
  String unitKilometersPerHour(String value) {
    return '$value 公里/小时';
  }

  @override
  String unitMilesPerHour(String value) {
    return '$value 英里/小时';
  }

  @override
  String unitMinutesPerKilometer(String value) {
    return '$value 分钟/公里';
  }

  @override
  String unitMinutesPerMile(String value) {
    return '$value 分钟/英里';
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
    return '$value 公斤';
  }

  @override
  String unitPound(String value) {
    return '$value 磅';
  }

  @override
  String unitMilliliter(String value) {
    return '$value 毫升';
  }

  @override
  String unitFluidOunce(String value) {
    return '$value 液量盎司';
  }

  @override
  String unitMilliseconds(String value) {
    return '$value 毫秒';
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
    return '$value/分钟';
  }

  @override
  String durationHoursMinutes(String hours, String minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String durationHours(String hours) {
    return '$hours 小时';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes 分钟';
  }

  @override
  String get unitsTitle => '单位';

  @override
  String get unitsSubtitle => '距离、速度、海拔和体重单位';

  @override
  String get unitsSystemDefault => '跟随设备区域';

  @override
  String get unitsMetric => '公制（公里、公斤）';

  @override
  String get unitsImperial => '英制（英里、磅）';

  @override
  String get errorInsecureRedirectRejected =>
      '服务器试图重定向到不安全的连接。为保护你的凭据，该请求已被拦截。';

  @override
  String get errorTooManyRedirects => '服务器重定向次数过多。请检查服务器地址。';

  @override
  String get audioAnnouncementsTitle => '语音播报';

  @override
  String get audioAnnouncementsSubtitle => '播报距离、时间以及配速或速度的语音更新';

  @override
  String get audioAnnouncementsMasterSwitch => '播报活动进度';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      '在记录过程中语音播报你的距离、时间以及配速或速度';

  @override
  String get audioAnnouncementsDuckSwitch => '播报时降低其他音频音量';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle => '在每次播报期间暂时降低其他音频的音量';

  @override
  String get audioAnnouncementsActivitiesHeader => '在这些活动中播报';

  @override
  String get audioAnnouncementsByDistance => '距离';

  @override
  String get audioAnnouncementsByTime => '时间';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return '每 $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return '每 $minutes 分钟';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => '减小间隔';

  @override
  String get audioAnnouncementsIncreaseInterval => '增大间隔';

  @override
  String get audioAnnouncementsPreview => '播放示例';

  @override
  String get audioAnnouncementsPreviewUnavailable => '此设备不支持播报试听';

  @override
  String get audioAnnouncementsAppliesNextRecording => '更改将在下次记录时生效。';

  @override
  String get recordingViewStats => '统计';

  @override
  String get activitySplitCurrent => '当前分段';

  @override
  String get activitySplitLast => '上一分段';

  @override
  String get activityLap => '计圈';

  @override
  String activityLapNumber(int number) {
    return '第 $number 圈';
  }

  @override
  String get activityLapLast => '上一圈';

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
  String get activityLapsHeading => '分圈';

  @override
  String get recordingScreenSettingsTitle => '记录界面';

  @override
  String get recordingScreenSettingsSubtitle => '记录开始时显示的内容';

  @override
  String get recordingScreenSettingsDescription =>
      '选择新记录开始时显示的视图。你可以随时在统计和地图之间切换；切换不会更改此设置。';

  @override
  String get splitSettingsTitle => '分段';

  @override
  String get splitSettingsSubtitle => '每种活动的分段长度';

  @override
  String get splitSettingsDescription => '记录时会显示分段，并在每个分段结束时播报语音提示。';

  @override
  String get favoriteActivitiesSettingsTitle => '常用活动';

  @override
  String get favoriteActivitiesSettingsSubtitle => '优先列出的活动';

  @override
  String get favoriteActivitiesSettingsDescription =>
      '选择活动时，这四项活动会优先列出，在应用和手表上都是如此。其他活动在“更多活动”中。';

  @override
  String favoriteActivitiesSlot(int position) {
    return '常用 $position';
  }

  @override
  String get audioAnnouncementsSplitNote => '语音播报会在每个分段结束时进行。请在“分段”中设置分段长度。';

  @override
  String get recordingViewMap => '地图';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return '距离$distance。时间$duration。本圈：$lapMetric。全程：$overallMetric。';
  }

  @override
  String get audioAnnouncementsNoPace => '无配速';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '每公里$value';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '每英里$value';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return '第$lap圈。时间$duration。距离$distance。$lapMetric。';
  }

  @override
  String get errorHealthDataAppIdentityRequired => '请重新登录以导入你的健康数据。';

  @override
  String get errorHealthDataImportFailed => '无法导入你的健康数据。请重试。';

  @override
  String get errorHealthDataRefused => '服务器未接受此数值。';

  @override
  String get errorHealthDataSourceLimit =>
      '向你的账户提供健康数据的应用数量已达到服务器上限。无法导入来自新应用的数据。';

  @override
  String get healthDataTitle => '每日健康数据';

  @override
  String get healthDataSettingsSubtitle => '导入步数、睡眠、体重和饮水数据';

  @override
  String healthDataSetupIntro(String store) {
    return '选择 Endurain 可以从 $store 读取并发送到你的服务器的内容。在你开始导入或开启自动导入之前，不会发送任何内容。';
  }

  @override
  String get healthDataTotalPerDay => '每日总量';

  @override
  String get healthDataSleepAndRecovery => '睡眠与恢复';

  @override
  String get healthDataSleepDescription => '整晚的睡眠阶段、心率、静息心率、HRV、血氧、呼吸和皮肤温度';

  @override
  String get healthDataWeightDescription => '包括体脂率（如有测量）';

  @override
  String get healthDataWeightDescriptionAndroid => '包括体脂率和体水分率（如有测量）';

  @override
  String get healthDataHowFarBack => '追溯范围';

  @override
  String get healthDataRange90Days => '最近90天';

  @override
  String healthDataSentTo(String server, String store) {
    return '发送至 $server。Endurain 在此绝不会更改你的 $store 数据。';
  }

  @override
  String get healthDataContinue => '继续';

  @override
  String get healthDataAutoSubtitle => '打开应用时导入，若获允许也会在后台导入';

  @override
  String get healthDataWhatToImport => '导入内容';

  @override
  String get healthDataNothingSelected => '未选择任何内容';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '天有步数记录',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '晚睡眠记录',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '条体重记录',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '天有饮水记录',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => '尚未导入';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted 步',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '睡眠 $duration';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '饮水 $volume';
  }

  @override
  String get healthDataImport => '导入';

  @override
  String healthDataImportFrom(String store) {
    return '从 $store 导入';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '导入 $count 天',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return '正在导入：$done/$total 天';
  }

  @override
  String get healthDataStop => '停止';

  @override
  String get healthDataStopping => '正在停止…';

  @override
  String get healthDataUpToDate => '已是最新';

  @override
  String healthDataLastImport(String dateTime) {
    return '上次导入：$dateTime';
  }

  @override
  String get healthDataNotFinished => '上次导入未完成';

  @override
  String get healthDataNoneFound => '这些日期中未找到健康数据。';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Endurain 的访问权限可能已关闭。权限关闭时，iOS 不会告知 App。';

  @override
  String get healthDataHowToChangeIos =>
      '打开“健康”App，轻点你的个人资料图片，然后轻点“App 和服务”，并选择 Endurain。打开你想导入的数据。';

  @override
  String healthDataNotAllowed(String kinds) {
    return '在 Health Connect 中未允许：$kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      '只有当你允许“访问过往数据”时，Health Connect 才会分享更早日期的数据。';

  @override
  String get healthDataHistoryLimitIos =>
      '未显示较早的日期，因为 Endurain 只能读取你在“健康”中的近期历史记录。要导入它们，请打开“健康”App，轻点你的个人资料图片，然后轻点“App 和服务”，选择 Endurain 并允许它读取你的全部历史记录。';

  @override
  String healthDataServerLimit(String date) {
    return '你的服务器接收 $date 起的健康数据。';
  }

  @override
  String healthDataReadSoFar(String date) {
    return '显示 $date 起的日期。导入涵盖整个范围。';
  }

  @override
  String get healthDataImportedEmpty => '尚未导入任何内容。';

  @override
  String get healthDataInstallDescription =>
      '导入健康数据需要 Health Connect。请安装或更新后继续。';

  @override
  String get healthDataSignInTitle => '重新登录后导入';

  @override
  String get healthDataSignInMessage =>
      '你的服务器需要知道是哪个应用在发送这些数据。你登录时，Endurain 尚未向服务器提供此信息。';

  @override
  String get healthDataSignInKeepsData => '你的记录和设置会保留在这部手机上。';

  @override
  String get healthDataSignInButton => '重新登录';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from 至 $to';
  }

  @override
  String get healthDataSkinTemperatureChange => '皮肤温度变化';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get error => '錯誤';

  @override
  String get ok => '確定';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get back => '返回';

  @override
  String get requiredField => '此欄位為必填';

  @override
  String get invalidUrl => '請輸入有效的網址';

  @override
  String get errorActivityUploadFailed => '無法上傳活動';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return '無法上傳活動：$details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat => '不支援此檔案格式';

  @override
  String get errorActivityIngestionInvalidFile => '檔案已損毀或無法讀取';

  @override
  String get errorActivityIngestionNoActivitiesFound => '檔案中找不到任何活動';

  @override
  String get errorActivityIngestionProcessingFailed => '匯入活動時發生錯誤，請重試。';

  @override
  String get errorActivityIngestionProviderUnavailable => '活動提供者目前無法使用，請稍後再試。';

  @override
  String get errorActivityUploadNotConfigured => '尚未設定活動上傳';

  @override
  String get errorActivityGpxCleanupFailed => '無法刪除暫存活動檔案';

  @override
  String get errorActivityGpxFileWriteFailed => '無法準備活動上傳檔案';

  @override
  String get errorActivityLocalActivityNotFound => '找不到此本機活動';

  @override
  String get errorActivityLocalDeleteFailed => '無法刪除本機活動';

  @override
  String get errorLocalDataDeleteFailed => '已登出，但部分本機資料無法刪除';

  @override
  String get errorLocalDataDeleteRecordingInProgress => '請先完成或捨棄目前的記錄，再刪除本機資料';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      '這些資料由較新版本的 Endurain 儲存。請更新 App 後再開啟。';

  @override
  String get errorAccountDeletionAlreadyPending => '此帳號已在刪除中';

  @override
  String get errorAccountDeletionFailed => '無法刪除帳號，請重試';

  @override
  String get errorAccountDeletionLastAdministrator =>
      '你是此伺服器唯一的管理員。請先將其他使用者設為管理員，再刪除你的帳號';

  @override
  String get errorAccountDeletionLoadFailed => '無法載入你的帳號資訊，請重試';

  @override
  String get errorAccountDeletionStepUpFailed => '密碼或驗證碼不正確';

  @override
  String get errorActivityLocalGpxMissing => '本機活動檔案無法使用';

  @override
  String get errorActivityLocalLoadFailed => '無法載入本機活動';

  @override
  String get errorActivityLocalRecordInvalid => '無法儲存此活動';

  @override
  String get errorActivityLocalSaveFailed => '無法在本機儲存活動';

  @override
  String get errorFetchProvidersFailed => '無法載入登入提供者';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return '無法載入登入提供者：$details';
  }

  @override
  String get errorFetchServerSettingsFailed => '無法載入伺服器設定';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return '無法載入伺服器設定：$details';
  }

  @override
  String get errorHealthGpxBuildFailed => '無法將運動轉換為活動檔案';

  @override
  String get errorHealthImportFailed => '無法匯入運動';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return '無法匯入運動：$details';
  }

  @override
  String get errorHealthPermissionDenied => '健康資料存取遭拒';

  @override
  String get errorHealthUnavailable => '此裝置無法使用健康資料';

  @override
  String get errorHealthReadFailed => '無法讀取健康資料';

  @override
  String get errorHealthRecordsLoadFailed => '無法載入你的健康資料，請重試。';

  @override
  String get errorHealthRecordsSaveFailed => '無法儲存你的變更，請重試。';

  @override
  String get errorHealthEntryChanged => '此內容在這段期間已在其他地方變更。請檢查後再儲存一次。';

  @override
  String get errorHealthEntryExists => '你當天已有自己的記錄。再次儲存即可變更該記錄。';

  @override
  String get errorHealthEntryInvalid => '伺服器未接受這些數值。請檢查後再試一次。';

  @override
  String get errorHealthFastOverlaps => '此次斷食與另一次斷食重疊，或另一次斷食仍在進行中。';

  @override
  String get errorHealthSaveFailed => '無法將體能訓練儲存到健康';

  @override
  String get errorLoginError => '無法登入';

  @override
  String errorLoginErrorWithDetails(String details) {
    return '無法登入：$details';
  }

  @override
  String get errorLoginFailed => '登入失敗';

  @override
  String errorLoginFailedWithDetails(String details) {
    return '登入失敗：$details';
  }

  @override
  String get errorMfaVerificationError => '無法驗證 MFA 代碼';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return '無法驗證 MFA 代碼：$details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA 驗證失敗';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA 驗證失敗：$details';
  }

  @override
  String get errorNoSessionIdReceived => '未從伺服器收到工作階段 ID';

  @override
  String get errorMfaSessionMissing => '你的登入工作階段已遺失。請重新登入。';

  @override
  String get errorSsoCallbackFailed => '無法完成單一登入。請重試。';

  @override
  String get errorNotAuthenticated => '你尚未登入';

  @override
  String get errorPkceVerifierMissingRestartLogin => '找不到登入驗證器。請重新開始登入。';

  @override
  String get errorServerUrlNotConfigured => '未設定伺服器網址';

  @override
  String get errorInsecureTransportNotAllowed => '此伺服器需要安全（HTTPS）連線';

  @override
  String get errorSessionExpired => '你的工作階段已過期。請重新登入。';

  @override
  String get errorSsoTokenExchangeError => '無法完成 SSO 登入';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return '無法完成 SSO 登入：$details';
  }

  @override
  String get errorTokenExchangeFailed => '權杖交換失敗';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return '權杖交換失敗：$details';
  }

  @override
  String get errorRequestTimeout => '要求逾時。請檢查你的連線並重試。';

  @override
  String get errorNetworkUnavailable => '無法連線到伺服器。請檢查你的連線和伺服器位址';

  @override
  String get errorSecureConnectionFailed =>
      '無法與伺服器建立安全連線。請檢查其憑證是否有效且受此裝置信任，以及裝置的日期和時間是否正確。';

  @override
  String get errorServerUpgradeInProgress => '伺服器正在升級。請稍後重試。';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return '此伺服器執行的是舊版 Endurain。應用程式需要 Endurain $minimumVersion 或更新版本。';
  }

  @override
  String get errorSecureStorageDeleteFailed => '無法從安全儲存空間刪除。你的裝置儲存空間可能無法使用。';

  @override
  String get errorSecureStorageReadFailed => '無法從安全儲存空間讀取。你的裝置儲存空間可能無法使用。';

  @override
  String get errorSecureStorageWriteFailed => '無法寫入安全儲存空間。你的裝置儲存空間可能無法使用。';

  @override
  String get errorSettingSaveFailed => '無法儲存此設定';

  @override
  String get errorUnexpectedResponseFormat => '伺服器傳回非預期的回應';

  @override
  String get errorUnsupportedHttpMethod => '不支援的 HTTP 方法';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return '不支援的 HTTP 方法：$details';
  }

  @override
  String get errorSignUpFailed => '無法建立帳號';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return '無法建立帳號：$details';
  }

  @override
  String get errorSignUpResendFailed => '無法重新寄送驗證郵件。請稍後再試。';

  @override
  String get errorSignUpUsernameTaken => '此使用者名稱已被使用';

  @override
  String get errorSignUpDisabled => '此伺服器不接受新帳號';

  @override
  String get errorSignUpStepUnsupported =>
      '伺服器以此版本 App 不支援的步驟回應了註冊。請更新 App 後再試一次。';

  @override
  String get errorLoginInvalidCredentials =>
      '使用者名稱或密碼錯誤。如果你剛註冊，你的帳號可能仍在等待電子郵件驗證或管理員核准。';

  @override
  String get loginTitle => '登入';

  @override
  String get login => '登入';

  @override
  String get logout => '登出';

  @override
  String get logoutConfirmTitle => '登出';

  @override
  String get logoutConfirmMessage => '確定要登出嗎？';

  @override
  String get legacyDataTitle => '伺服器更新前的活動';

  @override
  String legacyDataMessageWithUsername(String username) {
    return '此裝置上儲存了伺服器更新前屬於此伺服器上某個帳號的活動。這些是你的嗎，$username？如果是，仍在等待的活動將上傳到你的帳號。';
  }

  @override
  String get legacyDataMessage =>
      '此裝置上儲存了伺服器更新前屬於此伺服器上某個帳號的活動。這些屬於你剛剛登入的帳號嗎？如果是，仍在等待的活動將上傳到該帳號。';

  @override
  String get legacyDataConfirm => '是我的';

  @override
  String get legacyDataDecline => '不是我的';

  @override
  String get errorActivityUploadLimit => '伺服器上你正在進行的上傳過多。應用程式稍後會重試。';

  @override
  String get errorPasswordChangeFailed => '無法變更密碼';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return '無法變更密碼：$details';
  }

  @override
  String get errorSignInStepUnsupported => '此伺服器要求的登入步驟不受此版本應用程式支援。請更新應用程式後重試。';

  @override
  String get errorSsoEmailMissing => '你的身分提供者未分享電子郵件地址，而建立帳號需要該地址。';

  @override
  String get errorSsoEmailUnverified => '你的身分提供者尚未驗證你的電子郵件地址。請在那裡驗證後重試。';

  @override
  String get errorSsoAutoCreateDisabled => '沒有與此次登入相符的帳號，且此伺服器不會自動建立帳號。請聯絡管理員。';

  @override
  String get errorSsoLinkByEmailDisabled =>
      '已有帳號使用此電子郵件地址，但此身分提供者無法登入該帳號。請改用其他方式登入，或聯絡管理員。';

  @override
  String get errorSsoApprovalPending => '你的帳號正在等待管理員核准。';

  @override
  String get errorSsoAccountDisabled => '此帳號已停用。請聯絡管理員。';

  @override
  String get errorSsoRedirectNotAllowed =>
      '此伺服器不允許從此應用程式進行單一登入。請管理員將 com.endurain.endurain:/auth/sso/callback 加入 ALLOWED_REDIRECT_URIS。';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      '你的管理員要求啟用兩步驟驗證。請在 Endurain 網頁應用程式中設定，然後重試。';

  @override
  String get errorActivityFileTooLarge => '活動檔案對此伺服器來說太大';

  @override
  String get errorActivityUnsupportedFileType => '此伺服器不接受這種類型的活動檔案';

  @override
  String get errorTooManyRequests => '嘗試次數過多。請稍候再試。';

  @override
  String get passwordChangeTitle => '選擇新密碼';

  @override
  String get passwordChangeMessage => '管理員為你設定了密碼。請選擇新密碼以完成登入。';

  @override
  String get newPassword => '新密碼';

  @override
  String get confirmNewPassword => '確認新密碼';

  @override
  String get passwordsDoNotMatch => '兩次輸入的密碼不一致';

  @override
  String get changePassword => '變更密碼';

  @override
  String get logoutServerFailedWarning => '無法從伺服器登出，但已在本機登出';

  @override
  String get logoutAndDeleteLocalData => '登出並刪除本機資料';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      '此裝置上儲存的活動、路線、健康匯入記錄和手錶工作階段將被刪除，包括尚未上傳的活動。此操作無法復原。';

  @override
  String get deleteAccount => '刪除帳號';

  @override
  String get deleteAccountWarning =>
      '這將永久刪除你的 Endurain 帳號，以及伺服器為其保存的所有內容：活動、健康資料、裝備和設定。儲存在此裝置上的活動和健康匯入資料也會一併刪除。';

  @override
  String get deleteAccountInWebApp =>
      '你的帳號透過身分提供者登入，因此需要在 Endurain 網頁應用程式中重新登入來確認刪除。請開啟網頁應用程式，在其安全性設定中刪除帳號。然後在此處使用「登出並刪除本機資料」，清除此裝置保存的內容。';

  @override
  String get deleteAccountOpenWebApp => '開啟網頁應用程式';

  @override
  String get deleteAccountConfirmTitle => '要刪除你的帳號嗎？';

  @override
  String get deleteAccountConfirmMessage => '你的帳號及其所有資料將被永久刪除，且無法復原。';

  @override
  String get deleteAccountDone => '你的帳號已刪除。';

  @override
  String get ssoBrowserLaunchFailed => '無法在系統瀏覽器中開啟 SSO 登入';

  @override
  String ssoSignInWith(String provider) {
    return '使用 $provider 登入';
  }

  @override
  String get ssoOrDivider => '或';

  @override
  String get next => '下一步';

  @override
  String get username => '使用者名稱';

  @override
  String get usernameHint => '請輸入你的使用者名稱';

  @override
  String get password => '密碼';

  @override
  String get passwordHint => '請輸入你的密碼';

  @override
  String get showPassword => '顯示密碼';

  @override
  String get mfaTitle => '雙重驗證';

  @override
  String get mfaCode => 'MFA 代碼';

  @override
  String get mfaCodeHint => '請輸入 6 位數代碼';

  @override
  String get mfaCodeRequired => '請輸入 MFA 代碼';

  @override
  String get mfaBackupCode => '備用代碼';

  @override
  String get mfaBackupCodeHint => '請輸入一組 8 位備用代碼';

  @override
  String get mfaUseBackupCode => '使用備用代碼';

  @override
  String get mfaUseAuthenticatorCode => '使用驗證器代碼';

  @override
  String get verify => '驗證';

  @override
  String get signUpLink => '還沒有帳號？註冊';

  @override
  String get signUpCreateAccount => '建立帳號';

  @override
  String get signUpName => '姓名';

  @override
  String get signUpEmail => '電子郵件';

  @override
  String get signUpConfirmPassword => '確認密碼';

  @override
  String get signUpPasswordFromEmail => '你將透過我們寄到你信箱的連結設定密碼。';

  @override
  String get signUpInvalidUsername => '只能使用不帶重音的拉丁字母 a–z、數字、點、連字號和底線';

  @override
  String get signUpInvalidEmail => '請輸入有效的電子郵件地址';

  @override
  String signUpPasswordTooShort(int min) {
    return '至少使用 $min 個字元';
  }

  @override
  String signUpCheckEmail(String email) {
    return '請查收郵件。開啟我們寄到 $email 的連結，驗證你的地址並設定密碼。';
  }

  @override
  String get signUpAwaitApproval => '你的帳號已建立。管理員核准後你才能登入。';

  @override
  String get signUpReady => '你的帳號已建立。現在可以登入了。';

  @override
  String get signUpBackToLogin => '返回登入';

  @override
  String get signUpResendVerification => '重新寄送驗證郵件';

  @override
  String get signUpResendSent => '如果此地址正在等待驗證，新的郵件已在路上。';

  @override
  String get activityDiscard => '捨棄';

  @override
  String get activityDiscardConfirmMessage => '這將刪除此活動已記錄的點。';

  @override
  String get activityDiscardConfirmTitle => '捨棄活動？';

  @override
  String get activityLocationPermissionDenied => '記錄活動需要位置權限。';

  @override
  String get activityLocationPermissionDeniedForever =>
      '位置權限已遭封鎖。請開啟設定以允許位置存取。';

  @override
  String get activityLocationPrecisionRequired => '記錄需要精確位置。請開啟設定以允許精確位置。';

  @override
  String get activityLocationServiceDisabled => '定位服務已停用。';

  @override
  String get activityLocationStreamFailed => '位置更新意外停止。';

  @override
  String get activityGpxGenerationFailed => '無法建立活動 GPX 檔案。';

  @override
  String get activityLocalSaveFailed => '無法在此裝置上儲存此活動。';

  @override
  String get activityOpenSettings => '開啟設定';

  @override
  String get activityPause => '暫停';

  @override
  String get activityRecordingEmpty => '未記錄任何 GPS 點。';

  @override
  String get activityRecordingFailed => '記錄失敗。';

  @override
  String get activityResume => '繼續';

  @override
  String get activityRetryUpload => '重試上傳';

  @override
  String get activityDone => '完成';

  @override
  String get activityViewHistory => '查看歷史記錄';

  @override
  String get activityDeleteLocal => '刪除本機副本';

  @override
  String get activityExportFile => '分享活動檔案';

  @override
  String get activityExportFileSubject => 'Endurain 活動';

  @override
  String get activityDeleteLocalConfirmTitle => '刪除本機活動？';

  @override
  String get activityDeleteLocalConfirmMessage => '這將從此裝置移除本機活動記錄和活動檔案。';

  @override
  String get activityStart => '開始';

  @override
  String get activityTrackingNotificationTitle => '正在記錄活動';

  @override
  String get activityTrackingNotificationText => 'Endurain 正在追蹤你的位置以記錄此活動。';

  @override
  String get activityStatDistance => '距離';

  @override
  String get activityStatDuration => '時間';

  @override
  String get activityStatElapsedTime => '經過時間';

  @override
  String get activityStatSpeed => '速度';

  @override
  String get activityStatPace => '配速';

  @override
  String get activityStatMaxSpeed => '最高速度';

  @override
  String get activityStatElevationGain => '累計爬升';

  @override
  String get activityStatHeartRate => '心率';

  @override
  String get activityStatAvgHeartRate => '平均心率';

  @override
  String get activityStatPower => '功率';

  @override
  String get activityStatAvgPower => '平均功率';

  @override
  String get activityStatCadence => '踏頻';

  @override
  String get activityStatAvgCadence => '平均踏頻';

  @override
  String get activityStop => '停止';

  @override
  String get activityStopAndSave => '停止並儲存';

  @override
  String get activityStopConfirmMessage => '請選擇保留此記錄或捨棄它。';

  @override
  String get activityStopConfirmTitle => '結束活動？';

  @override
  String get activityStopping => '正在停止';

  @override
  String get activityTypeHike => '健行';

  @override
  String get activityTypeLabel => '活動類型';

  @override
  String get activityTypeOther => '其他';

  @override
  String get activityTypeRide => '騎行';

  @override
  String get activityTypeRun => '跑步';

  @override
  String get activityTypeWalk => '步行';

  @override
  String get activityTypeTrailRun => '越野跑';

  @override
  String get activityTypeTrackRun => '田徑場跑步';

  @override
  String get activityTypeGravelRide => '礫石騎行';

  @override
  String get activityTypeMtbRide => '山地騎行';

  @override
  String get activityTypeCommutingRide => '通勤騎行';

  @override
  String get activityTypeEbikeRide => '電動輔助自行車騎行';

  @override
  String get activityTypeEbikeMountainRide => '電動輔助山地騎行';

  @override
  String get activityTypeSnowShoeing => '雪鞋健行';

  @override
  String get activityTypeSailing => '帆船';

  @override
  String get activityTypeRowing => '賽艇';

  @override
  String get activityTypeKayaking => '獨木舟';

  @override
  String get activityTypeStandUpPaddling => '立式槳板';

  @override
  String get activityTypeSurf => '衝浪';

  @override
  String get activityTypeWindsurf => '風帆衝浪';

  @override
  String get activityTypeOpenWaterSwimming => '開放水域游泳';

  @override
  String get activityTypeAlpineSki => '高山滑雪';

  @override
  String get activityTypeNordicSki => '越野滑雪';

  @override
  String get activityTypeSnowboard => '單板滑雪';

  @override
  String get activityTypeIceSkate => '滑冰';

  @override
  String get activityTypeInlineSkating => '直排輪';

  @override
  String get activityTypeGroupRunning => '跑步';

  @override
  String get activityTypeGroupCycling => '騎行';

  @override
  String get activityTypeGroupWalking => '步行與健行';

  @override
  String get activityTypeGroupWater => '水上運動';

  @override
  String get activityTypeGroupWinter => '冬季運動';

  @override
  String get activityTypeMore => '更多活動';

  @override
  String get activityUploadFailed => '上傳失敗';

  @override
  String get activityUploadCleanupFailed => '已上傳，但清理失敗';

  @override
  String get activityUploadReady => '準備上傳';

  @override
  String get activityUploadAwaitingSignIn => '已儲存在此裝置上。登入後將上傳。';

  @override
  String get activityUploaded => '已上傳';

  @override
  String get activityUploading => '正在上傳';

  @override
  String get activityUploadStatusPending => '待處理';

  @override
  String get activityUploadStatusUploaded => '已上傳';

  @override
  String get activityUploadStatusFailed => '失敗';

  @override
  String get activityHistoryTitle => '活動歷史記錄';

  @override
  String get activityHistorySettingsSubtitle => '儲存在此裝置上的已完成活動';

  @override
  String get activityRetainUploadedFiles => '保留已上傳的活動檔案';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      '上傳後將已完成的活動檔案儲存在應用程式的私人儲存空間中。';

  @override
  String get activityAutoPauseTitle => '自動暫停';

  @override
  String get activityAutoPauseSubtitle => '停止移動時自動暫停';

  @override
  String get activityAutoPauseToggleLabel => '自動暫停';

  @override
  String get activityAutoPauseToggleDescription =>
      '當你停止移動時自動暫停記錄，一旦你重新開始移動即恢復。';

  @override
  String get activityAutoPauseDelayHelperText => '選擇在暫停前等待多長時間沒有移動。';

  @override
  String get activityAutoPauseWearOsNote =>
      'Wear OS 應用程式也使用此設定。你一停下就會暫停，沒有延遲。自動暫停僅適用於手錶支援的活動。手錶上已在進行的體能訓練會保持開始時的設定。';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'Apple Watch 應用程式也使用這些設定。手錶上已在進行的體能訓練會保持開始時的設定。';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get activityHealthHeartRateToggleLabel => '來自 Apple 健康的心率';

  @override
  String get activityHealthHeartRateToggleDescription =>
      '記錄 AirPods Pro 3 等裝置的心率。此時開始記錄會結束其他應用程式中正在進行的體能訓練。連接藍牙心率感測器時不使用。';

  @override
  String get activityHealthHeartRateQuestionTitle => '要使用 Apple 健康中的心率嗎？';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      '這樣會記錄 AirPods Pro 3 等裝置的心率。iOS 只在 Endurain 執行體能訓練時允許這樣做，而這會結束其他應用程式中正在進行的體能訓練。你可以稍後在「設定」>「感測器」中更改。';

  @override
  String get activityHealthHeartRateQuestionAccept => '使用心率';

  @override
  String get activityHealthHeartRateQuestionDecline => '不使用';

  @override
  String get activityAutoPausedIndicator => '自動暫停中';

  @override
  String get activityPausedIndicator => '已暫停';

  @override
  String get activityLiveActivityStale => '開啟 Endurain 以繼續記錄';

  @override
  String get startCountdownSettingsTitle => '開始倒數';

  @override
  String get startCountdownSettingsSubtitle => '開始記錄前倒數';

  @override
  String get startCountdownToggleLabel => '開始前倒數';

  @override
  String get startCountdownToggleDescription => '讓你在記錄開始前有時間收好手機。';

  @override
  String get startCountdownDurationHelperText => '選擇倒數的時長。';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get startCountdownVoiceLabel => '語音播報倒數';

  @override
  String get startCountdownVoiceDescription => '播報最後幾秒，並在記錄開始時提示。';

  @override
  String get activityStartCountdownTitle => '距離開始記錄';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return '剩餘秒數：$seconds';
  }

  @override
  String get activityStartCountdownStartNow => '立即開始';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds 秒';
  }

  @override
  String get audioAnnouncementsRecordingStarted => '記錄已開始';

  @override
  String get audioAnnouncementsAutoPaused => '記錄已暫停';

  @override
  String get audioAnnouncementsAutoResumed => '記錄已恢復';

  @override
  String get activityHistoryEmpty => '此裝置上未儲存已完成的活動。';

  @override
  String get activityHistoryLoadFailed => '無法載入本機活動。';

  @override
  String get activityHistoryRefresh => '重新整理';

  @override
  String get activityHistoryLocalActivities => '本機活動';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return '時長：$duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return '距離：$distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return '上傳：$status';
  }

  @override
  String get activityHistoryLoadMore => '載入更多';

  @override
  String get activityHistoryDetailsTitle => '活動詳細資料';

  @override
  String get activityHistoryDetailsMissing => '此本機活動已無法使用。';

  @override
  String get activityHistorySummary => '摘要';

  @override
  String get activityHistoryActions => '操作';

  @override
  String get activityHistoryType => '類型';

  @override
  String get activityHistoryStartedAt => '開始';

  @override
  String get activityHistoryEndedAt => '結束';

  @override
  String get activityHistoryDurationLabel => '時長';

  @override
  String get activityHistoryDistanceLabel => '距離';

  @override
  String get activityHistoryAverageSpeed => '平均速度';

  @override
  String get activityHistoryPointCount => 'GPS 點';

  @override
  String get activityHistoryUploadStatusLabel => '上傳';

  @override
  String get activityHistoryFileStatus => '活動檔案';

  @override
  String get activityRouteMapSemanticsLabel => '活動路線地圖';

  @override
  String get activityHistoryFileAvailable => '已儲存在此裝置上';

  @override
  String get activityHistoryFileMissing => '此裝置上無法使用';

  @override
  String get recordTab => '記錄';

  @override
  String get myLocation => '我的位置';

  @override
  String get mapSemanticsLabel => '顯示你的位置與已記錄路線的地圖';

  @override
  String get settingsTab => '設定';

  @override
  String get endurainTrademarkNotice => 'Endurain® 是 João Vitória Silva 的註冊商標。';

  @override
  String get settingsScreen => '設定';

  @override
  String get settingsSectionAccount => '帳戶';

  @override
  String get settingsSectionGeneral => '一般';

  @override
  String get settingsSectionRecording => '記錄';

  @override
  String get settingsSectionDevices => '裝置與整合';

  @override
  String get settingsSectionData => '資料';

  @override
  String get settingsSectionPrivacySupport => '隱私與支援';

  @override
  String get deviceAccessTitle => '裝置存取權限';

  @override
  String get deviceAccessSubtitle => '管理位置和健康資料存取權限';

  @override
  String get deviceAccessLocationSection => '位置';

  @override
  String get deviceAccessHealthSection => '健康資料';

  @override
  String get deviceAccessLocationTitle => '位置存取權限';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => '藍牙存取權限';

  @override
  String get deviceAccessBluetoothAllowed => '已允許';

  @override
  String get deviceAccessBluetoothOff => '藍牙已關閉';

  @override
  String get deviceAccessBluetoothBlocked => '已在系統設定中封鎖';

  @override
  String get deviceAccessBluetoothNotAllowed => '不允許';

  @override
  String get deviceAccessBluetoothUnavailable => '此裝置上無法使用';

  @override
  String get deviceAccessChecking => '正在檢查存取權限…';

  @override
  String get deviceAccessLocationServicesOff => '定位服務已關閉';

  @override
  String get deviceAccessLocationAlways => '永遠允許';

  @override
  String get deviceAccessLocationWhileUsing => '使用應用程式期間允許';

  @override
  String get deviceAccessLocationApproximate => '已允許，僅限概略位置';

  @override
  String get deviceAccessLocationBlocked => '已在系統設定中封鎖';

  @override
  String get deviceAccessLocationNotAllowed => '不允許';

  @override
  String get deviceAccessHealthUnavailable => '此裝置上無法使用';

  @override
  String get deviceAccessHealthRequired => '需要 Health Connect';

  @override
  String get deviceAccessHealthSetUp => '已設定健康資料存取權限';

  @override
  String get deviceAccessHealthNeedsAttention => '存取權限需要注意';

  @override
  String get deviceAccessHealthNotAllowed => '不允許';

  @override
  String get language => '語言';

  @override
  String get languageSystemDefault => '系統預設';

  @override
  String get serverSettings => '伺服器';

  @override
  String get signInConnectServer => '登入';

  @override
  String get signInConnectServerSubtitle => '立即離線記錄，稍後同步你的活動';

  @override
  String get serverSettingsTitle => '伺服器設定';

  @override
  String connectedToServer(String server) {
    return '已連線至 $server';
  }

  @override
  String get loggedIn => '已登入';

  @override
  String get serverNotSecure => '不安全 (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return '你的 Endurain 伺服器需要更新至 $minimumVersion 或更新版本。在此之前，活動會保留在這支手機上，並在更新後上傳。';
  }

  @override
  String get serverSignInHintBanner => '活動會儲存在這支手機上。登入你的 Endurain 伺服器即可上傳。';

  @override
  String get serverSignInHintDismiss => '隱藏';

  @override
  String get notConfigured => '未設定';

  @override
  String get notLoggedIn => '未登入';

  @override
  String get serverUrl => '伺服器網址';

  @override
  String get serverProtocol => '協定';

  @override
  String get serverUrlHint => 'example.com';

  @override
  String loginDiscoveredServer(String url) {
    return '正在登入 $url';
  }

  @override
  String get warnHttpServerUrlTitle => '不安全的連線';

  @override
  String get warnHttpServerUrlMessage =>
      '此伺服器網址使用一般 HTTP。你的登入憑證和資料將在未加密的情況下傳輸。僅在你了解並接受風險時才繼續。';

  @override
  String get warnHttpServerUrlConfirm => '仍要繼續';

  @override
  String get tileServerUrl => '地圖圖磚伺服器網址';

  @override
  String get mapTilesSettingsTitle => '地圖圖磚';

  @override
  String get mapTilesSettingsSubtitle => '用於繪製地圖的圖磚伺服器';

  @override
  String get mapTilesSettingsNote => '僅在連線此伺服器時生效。重新登入後，如果伺服器有圖磚設定，將改用該設定。';

  @override
  String get mapTilesSettingsLoadFailed => '無法載入地圖圖磚設定。';

  @override
  String get tryAgain => '重試';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => '不同的圖磚伺服器主機';

  @override
  String get tileServerHostWarningMessage =>
      '圖磚伺服器主機與你的 Endurain 伺服器主機不同。圖磚將從第三方伺服器載入。是否要繼續？';

  @override
  String get savedSuccessfully => '設定已成功儲存';

  @override
  String get diagnostics => '診斷';

  @override
  String get diagnosticsSubtitle => '本機當機內容';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => '隱私權政策';

  @override
  String get privacyPolicySubtitle => 'Endurain 如何處理你的資料';

  @override
  String get openLinkFailed => '無法開啟連結';

  @override
  String get diagnosticsTitle => '診斷';

  @override
  String get diagnosticsCollection => '收集';

  @override
  String get diagnosticsEnable => '收集診斷資訊';

  @override
  String get diagnosticsEnableSubtitle => '在此裝置上儲存最近的應用程式事件和錯誤';

  @override
  String get diagnosticsDisabled => '診斷資訊收集已關閉。開啟後即可開始在此裝置上記錄應用程式事件和錯誤。';

  @override
  String get diagnosticsEmpty => '尚未擷取任何診斷資料。';

  @override
  String get diagnosticsCopy => '複製';

  @override
  String get diagnosticsCopied => '診斷已複製';

  @override
  String get diagnosticsClear => '清除';

  @override
  String get diagnosticsCleared => '診斷已清除';

  @override
  String get diagnosticsSummary => '摘要';

  @override
  String get diagnosticsLastUpdated => '上次更新';

  @override
  String diagnosticsEventsCount(int count) {
    return '事件：$count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return '錯誤：$count';
  }

  @override
  String get diagnosticsEvents => '事件';

  @override
  String get diagnosticsNoEvents => '未擷取任何事件';

  @override
  String diagnosticsEventTitle(String event) {
    return '事件：$event';
  }

  @override
  String get diagnosticsErrors => '錯誤';

  @override
  String diagnosticsErrorTitle(String type) {
    return '錯誤：$type';
  }

  @override
  String get diagnosticsActions => '操作';

  @override
  String get diagnosticsRawReport => '原始報告';

  @override
  String get healthSyncSettingsTitle => '健康同步';

  @override
  String get healthSyncSettingsSubtitle => '從你的健康平台匯入運動';

  @override
  String get healthSyncScreenTitle => '健康同步';

  @override
  String get healthAccessScreenTitle => '健康資料存取權限';

  @override
  String get healthAccessSettingsSubtitle => '儲存記錄並匯入體能訓練';

  @override
  String get healthAccessSaveSection => '儲存';

  @override
  String get healthAccessImportSection => '匯入';

  @override
  String get healthAccessImportSignedOut => '登入 Endurain 伺服器以匯入體能訓練。';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS 不會告訴 App 是否可以讀取「健康」資料。如果匯入時缺少體能訓練，請在「健康」App 中檢查 Endurain 的讀取權限。';

  @override
  String get healthAccessHowToChange => '如何變更存取權限';

  @override
  String get healthAccessHowToChangeIos =>
      '開啟「健康」App，點一下你的個人資料照片，然後點一下「App 和服務」，並選擇 Endurain。開啟 Endurain 可以分享的項目以儲存你的記錄，以及可以讀取的項目以匯入你的體能訓練。';

  @override
  String get healthAccessAllow => '允許存取';

  @override
  String get healthAccessWorkouts => '運動';

  @override
  String get healthAccessWorkoutRoutes => '運動路線';

  @override
  String get healthAccessHeartRate => '心率';

  @override
  String get healthAccessDistance => '距離';

  @override
  String get healthAccessEnergy => '消耗的能量';

  @override
  String get healthAccessAllowed => '已允許';

  @override
  String get healthAccessNeedsAttention => '需要注意';

  @override
  String get healthAccessManagedBySystem => '由系統設定管理';

  @override
  String get healthAccessBlockedTitle => '在 Health Connect 中允許存取';

  @override
  String get healthAccessBlockedMessage =>
      '存取權限被拒絕兩次後，Health Connect 將不再詢問。請開啟 Health Connect，允許 Endurain 儲存和讀取體能訓練、路線、距離和心率。';

  @override
  String get healthAccessOpenHealthConnect => '開啟 Health Connect';

  @override
  String get healthSyncAuthorize => '開始匯入';

  @override
  String get healthSyncInstallProvider => '安裝 Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      '需要 Health Connect 才能同步運動。請安裝後繼續。';

  @override
  String get healthSyncUnsupported => '此裝置不支援健康同步。';

  @override
  String get healthSyncSelectAll => '全選';

  @override
  String get healthSyncClearSelection => '清除';

  @override
  String healthSyncImportSelected(int count) {
    return '匯入所選項目 ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return '已匯入 $count 項運動。';
  }

  @override
  String get healthSyncNoRouteLabel => '無 GPS 路線';

  @override
  String get healthSyncRouteWithheldLabel => '需要路線存取權限';

  @override
  String get healthSyncEmptyState => '所選日期範圍內找不到運動。';

  @override
  String get healthSyncEmptyAccessHintIos =>
      '如果缺少某項運動，請在「健康」App 中檢查是否允許 Endurain 讀取運動。此權限關閉時，iOS 不會通知 Endurain。';

  @override
  String get healthSyncRouteConsentGuidance =>
      '在授予運動路線存取權限之前，部分運動無法匯入。請開啟 Health Connect → 權限，並允許 Endurain 存取運動路線。';

  @override
  String get healthSyncNoRouteHintIos =>
      '沒有 GPS 路線的戶外運動將不含地圖上傳。如果「健康」App 為其中某項顯示了路線，請在「健康」App 中開啟你的個人資料，然後開啟「App 和服務」，選擇 Endurain，並開啟「體能訓練路線」。';

  @override
  String get healthSyncHistoryAccessGuidance =>
      '部分較早的運動可能缺少。如果不允許「存取過往資料」，Health Connect 只會分享從你首次授予 Endurain 存取權限前 30 天開始的運動。';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      '未顯示較早的體能訓練，因為 Endurain 只能讀取你在「健康」中的近期歷史記錄。若要匯入，請開啟「健康」App，點一下你的個人資料照片，然後點一下「App 和服務」，選擇 Endurain 並允許它讀取你的全部歷史記錄。';

  @override
  String get healthSyncReviewAccess => '檢查存取權限';

  @override
  String get healthSyncAutoSyncTitle => '自動匯入';

  @override
  String get healthSyncAutoSyncSubtitle => '新的運動：在開啟應用程式時匯入，若獲允許也會在背景匯入。';

  @override
  String get healthSyncStopImporting => '停止匯入';

  @override
  String get healthSyncStopImportingTitle => '要停止匯入體能訓練嗎？';

  @override
  String get healthSyncStopImportingMessage =>
      '自動匯入將關閉，此手機將忘記它為此伺服器匯入過哪些體能訓練。已匯入的活動仍保留在你的歷史記錄中，Endurain 也會保留其健康資料存取權限。';

  @override
  String get healthSyncBadgeNonImportable => '無法匯入';

  @override
  String get healthSaveToggleLabel => '儲存記錄';

  @override
  String get healthSaveToggleDescriptionIos =>
      '你在這部 iPhone 上記錄的每次體能訓練都會連同路線、距離和心率加入 Apple 健康。Apple Watch 會自行儲存它的體能訓練。';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      '你在這支手機或 Wear OS 手錶上記錄的每次運動都會連同路線、距離和心率加入 Health Connect。';

  @override
  String get healthSaveAccessMissing => 'Endurain 沒有儲存體能訓練的權限。';

  @override
  String get healthSyncViewAvailable => '可匯入';

  @override
  String get healthSyncViewImported => '已匯入';

  @override
  String get healthSyncDateRange => '運動日期範圍';

  @override
  String get healthSyncRange30Days => '最近30天';

  @override
  String get healthSyncRange3Months => '最近3個月';

  @override
  String get healthSyncRange6Months => '最近6個月';

  @override
  String get healthSyncRangeYear => '最近一年';

  @override
  String get healthSyncRangeAll => '全部歷史';

  @override
  String get healthSyncRangeCustom => '自訂範圍';

  @override
  String get healthSyncImportedEmpty => '此連線沒有已匯入的運動。';

  @override
  String healthSyncImportedAt(String dateTime) {
    return '匯入時間：$dateTime';
  }

  @override
  String get healthSyncRestore => '還原';

  @override
  String get healthTab => '健康';

  @override
  String get healthGroupRecovery => '恢復';

  @override
  String get healthGroupBody => '身體';

  @override
  String get healthGroupHabits => '日常習慣';

  @override
  String get healthMetricSleep => '睡眠';

  @override
  String get healthMetricRestingHeartRate => '靜止心率';

  @override
  String get healthMetricOvernightHrv => '夜間 HRV';

  @override
  String get healthMetricSkinTemperature => '皮膚溫度';

  @override
  String get healthMetricWeight => '體重';

  @override
  String get healthMetricSteps => '步數';

  @override
  String get healthMetricWater => '飲水量';

  @override
  String get healthMetricFasting => '斷食';

  @override
  String get healthMetricBowelMovements => '排便';

  @override
  String get healthFromBaseline => '相對於你的基準值';

  @override
  String get healthNoDataToday => '今天尚無資料';

  @override
  String get healthNoDataYet => '尚無資料';

  @override
  String healthTarget(String value) {
    return '目標：$value';
  }

  @override
  String get healthNoTarget => '未設定目標';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$target 的 $percent';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => '今天';

  @override
  String get healthYesterday => '昨天';

  @override
  String healthCountToday(String count) {
    return '今天 $count 次';
  }

  @override
  String get healthLastFast => '上次斷食';

  @override
  String get healthNotFasting => '未在斷食';

  @override
  String get healthRangeWeek => '7天';

  @override
  String get healthRangeMonth => '30天';

  @override
  String get healthRangeQuarter => '90天';

  @override
  String get healthRangeYear => '一年';

  @override
  String get healthRangeAll => '全部';

  @override
  String healthAveragePerDay(String period) {
    return '每日平均，$period';
  }

  @override
  String healthAverageOver(String period) {
    return '平均值，$period';
  }

  @override
  String healthLatest(String day) {
    return '最新，$day';
  }

  @override
  String get healthBestDay => '最佳日';

  @override
  String get healthBestWeek => '最佳週';

  @override
  String get healthBestMonth => '最佳月份';

  @override
  String get healthLongestNight => '最長一晚';

  @override
  String get healthLowest => '最低';

  @override
  String get healthHighest => '最高';

  @override
  String get healthDaysOnTarget => '達標天數';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count/$total';
  }

  @override
  String get healthWeightChange => '變化';

  @override
  String get healthBodyFat => '體脂肪';

  @override
  String get healthDays => '每日記錄';

  @override
  String get healthNights => '每晚記錄';

  @override
  String get healthEntries => '記錄';

  @override
  String get healthFasts => '斷食記錄';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個其他來源',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => '在 Endurain 中輸入';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin（透過 $app）';
  }

  @override
  String get healthSourceUnnamed => '未命名來源';

  @override
  String get healthWeeklyAverages => '每個點代表一週的每日平均值。';

  @override
  String get healthMonthlyAverages => '每個點代表一個月的每日平均值。';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你的伺服器顯示最近 $count 天的健康資料。',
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
    return '$metric，$period。平均 $average，最低 $lowest，最高 $highest。';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric，近期趨勢';
  }

  @override
  String get healthNoRecords => '此期間沒有記錄';

  @override
  String get healthGuestTitle => '你的健康資料，集中一處';

  @override
  String get healthGuestMessage => '登入 Endurain 伺服器，即可查看你的睡眠、體重、步數等。';

  @override
  String get healthServerTooOldTitle => '請更新你的伺服器';

  @override
  String healthServerTooOldMessage(String version) {
    return '伺服器更新後，你的健康資料會顯示在這裡。伺服器目前執行的是 Endurain $version。';
  }

  @override
  String get healthEmptyTitle => '尚無健康資料';

  @override
  String get healthLoadFailedTitle => '無法載入你的健康資料';

  @override
  String get healthRefreshFailed => '無法重新整理。目前顯示的是先前的數值。';

  @override
  String healthAsleepBetween(String start, String end) {
    return '睡眠時段：$start 至 $end';
  }

  @override
  String get healthAsleep => '睡眠';

  @override
  String healthSleepScore(String score) {
    return '分數：$score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return '分數：$score（由 Endurain 計算）';
  }

  @override
  String get healthStageAwake => '清醒';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => '淺層';

  @override
  String get healthStageDeep => '深層';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 次',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return '睡眠階段，$start 至 $end';
  }

  @override
  String get healthDuringTheNight => '夜間資料';

  @override
  String get healthHeartRate => '心率';

  @override
  String get healthBloodOxygen => '血氧';

  @override
  String get healthBreathing => '呼吸';

  @override
  String get healthHrvRmssd => 'HRV（rMSSD）';

  @override
  String get healthHrvSdnn => 'HRV（SDNN）';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low 至 $high';
  }

  @override
  String healthLowestValue(String value) {
    return '最低 $value';
  }

  @override
  String get healthHrvBalanced => '平衡';

  @override
  String get healthHrvUnbalanced => '不平衡';

  @override
  String get healthHrvLow => '偏低';

  @override
  String get healthHrvPoor => '差';

  @override
  String get healthFastInProgress => '斷食進行中';

  @override
  String healthFastStarted(String time) {
    return '開始時間：$time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return '預計達標時間：$time';
  }

  @override
  String get healthFastTargetReached => '已達成目標';

  @override
  String get healthFastTotal => '總斷食次數';

  @override
  String get healthFastStreak => '目前連續天數';

  @override
  String get healthFastLongestStreak => '最長連續天數';

  @override
  String get healthFastAverage => '平均時長';

  @override
  String get healthFastTime => '總時長';

  @override
  String get healthFastCompletion => '完成率';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 天',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => '每日一餐';

  @override
  String get healthFastCustom => '自訂';

  @override
  String get healthFastStatusInProgress => '進行中';

  @override
  String get healthFastStatusCompleted => '已完成';

  @override
  String get healthFastStatusBroken => '已中斷';

  @override
  String get healthFastStatusCancelled => '已取消';

  @override
  String get healthFastsEmpty => '尚無斷食記錄';

  @override
  String healthBristolType(String type) {
    return '布里斯托 $type 型';
  }

  @override
  String get healthStoolBrown => '棕色';

  @override
  String get healthStoolDarkBrown => '深棕色';

  @override
  String get healthStoolLightBrown => '淺棕色';

  @override
  String get healthStoolYellow => '黃色';

  @override
  String get healthStoolGreen => '綠色';

  @override
  String get healthStoolBlack => '黑色';

  @override
  String get healthStoolRed => '紅色';

  @override
  String get healthStoolWhite => '白色';

  @override
  String healthWaterOwnNow(String value) {
    return '目前 $value';
  }

  @override
  String get healthAddComposition => '新增身體組成';

  @override
  String get healthAddStages => '新增睡眠階段';

  @override
  String get healthEnterTotal => '輸入總量';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label（$unit）';
  }

  @override
  String get healthTimeInFuture => '此時間在未來。';

  @override
  String get healthWaterTotal => '當日總量';

  @override
  String get healthFastLength => '時長';

  @override
  String get healthOrderUnsavedTitle => '要捨棄新順序嗎？';

  @override
  String get healthOrderUnsavedMessage => '你尚未儲存此順序。';

  @override
  String get healthLogTitle => '你想記錄什麼？';

  @override
  String get healthLogEntry => '新增記錄';

  @override
  String healthLogMetric(String metric) {
    return '記錄：$metric';
  }

  @override
  String get healthEditEntry => '編輯記錄';

  @override
  String get healthDeleteEntry => '刪除記錄';

  @override
  String get healthDeleteTitle => '要刪除此記錄嗎？';

  @override
  String get healthDeleteMessage => '此記錄將從你的伺服器中刪除。此操作無法復原。';

  @override
  String healthDeleteImportedMessage(String source) {
    return '此記錄將從你的伺服器中刪除，但不會從 $source 中刪除。此操作無法復原。';
  }

  @override
  String get healthDelete => '刪除';

  @override
  String get healthDay => '日期';

  @override
  String get healthWokeUpOn => '醒來日期';

  @override
  String get healthEmptyMessage => '新增第一筆記錄，或匯入手機中已有的資料。';

  @override
  String healthSaveValue(String value) {
    return '儲存 $value';
  }

  @override
  String get healthFieldRequired => '請輸入數值。';

  @override
  String healthFieldRange(String lowest, String highest) {
    return '請輸入 $lowest 到 $highest 之間的數值。';
  }

  @override
  String healthOwnEntryNote(String source) {
    return '將儲存為你自己的記錄。Endurain 會使用它來取代 $source 的資料，除非你在來源順序中將 $source 排在第一位。';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '目前 $value，來自 $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => '體水分';

  @override
  String get healthMuscleMass => '肌肉量';

  @override
  String get healthBoneMass => '骨量';

  @override
  String get healthFellAsleep => '入睡時間';

  @override
  String get healthWokeUp => '醒來時間';

  @override
  String get healthTimeAsleep => '睡眠時長';

  @override
  String get healthHours => '小時';

  @override
  String get healthMinutes => '分鐘';

  @override
  String get healthSleepTooLong => '此時長超過整晚的時長。';

  @override
  String get healthStagesTooLong => '深層睡眠、淺層睡眠與 REM 睡眠的總和超過了睡眠時長。';

  @override
  String get healthNotSet => '未設定';

  @override
  String get healthDateTime => '日期與時間';

  @override
  String get healthStoolType => '布里斯托大便分類';

  @override
  String get healthBristol1 => '1. 分散的硬塊';

  @override
  String get healthBristol2 => '2. 表面凹凸的香腸狀';

  @override
  String get healthBristol3 => '3. 表面有裂痕的香腸狀';

  @override
  String get healthBristol4 => '4. 光滑柔軟的香腸狀';

  @override
  String get healthBristol5 => '5. 邊緣分明的軟塊';

  @override
  String get healthBristol6 => '6. 邊緣毛糙的糊狀';

  @override
  String get healthBristol7 => '7. 水狀';

  @override
  String get healthStoolColor => '顏色';

  @override
  String get healthNotes => '備註';

  @override
  String get healthStartFast => '開始斷食';

  @override
  String get healthEditFast => '編輯斷食';

  @override
  String get healthFastType => '斷食類型';

  @override
  String get healthFastStart => '開始';

  @override
  String get healthFastEnd => '結束';

  @override
  String get healthFastResult => '結果';

  @override
  String get healthFastEndBeforeStart => '結束時間必須晚於開始時間。';

  @override
  String get healthCompleteFast => '完成斷食';

  @override
  String get healthBreakFast => '提前結束';

  @override
  String get healthBreakFastTitle => '要提前結束此次斷食嗎？';

  @override
  String get healthBreakFastMessage => '斷食將立即結束，並儲存為已中斷。';

  @override
  String get healthCancelFast => '取消斷食';

  @override
  String get healthCancelFastTitle => '要取消此次斷食嗎？';

  @override
  String get healthCancelFastMessage => '斷食將立即結束，並儲存為已取消。';

  @override
  String get healthKeepFasting => '繼續斷食';

  @override
  String get healthSetTarget => '設定目標';

  @override
  String healthTargetTitle(String metric) {
    return '目標：$metric';
  }

  @override
  String get healthTargetPerDay => '每天';

  @override
  String get healthTargetHint => '留空表示不設目標。';

  @override
  String get healthUsed => '採用';

  @override
  String get healthDaySourcesNote => 'Endurain 會使用你的來源順序中第一個有數值的來源。';

  @override
  String get healthChangeOrder => '變更來源順序';

  @override
  String get healthSources => '資料來源';

  @override
  String get healthSourcesSubtitle => '你的資料來自哪裡，以及優先使用哪些';

  @override
  String get healthSourcesOrderNote => '當某天有多個數值時，會使用此清單中第一個有數值的來源。這也適用於過去的日期。';

  @override
  String get healthSaveOrder => '儲存順序';

  @override
  String get healthOrderSaved => '順序已儲存。';

  @override
  String get healthYourSources => '你的來源';

  @override
  String healthSourceSince(String date) {
    return '自 $date 起';
  }

  @override
  String get healthRenameSource => '重新命名來源';

  @override
  String get healthSourceName => '名稱';

  @override
  String get healthSourceNameHint => '留空則使用應用程式本身的名稱。';

  @override
  String get sensorsTitle => '感測器';

  @override
  String get sensorsSettingsSubtitle => '心率監測器和其他外部感測器';

  @override
  String get sensorsHeartRateSection => '心率';

  @override
  String get sensorsHeartRateHelp => '配對藍牙心率監測器以即時查看你的心率。';

  @override
  String get sensorsBluetoothOff => '藍牙已關閉。請開啟以連接感測器。';

  @override
  String get sensorsBluetoothUnauthorized => '請允許藍牙存取以連接感測器。';

  @override
  String get sensorsBluetoothUnsupported =>
      '此裝置不支援藍牙低功耗（Bluetooth Low Energy）。';

  @override
  String get sensorsScan => '掃描感測器';

  @override
  String get sensorsScanning => '正在掃描…';

  @override
  String get sensorsStopScan => '停止';

  @override
  String get sensorsNoDevices => '尚未找到心率感測器。';

  @override
  String get sensorsAvailableSection => '可用感測器';

  @override
  String get sensorsSavedSection => '已儲存的感測器';

  @override
  String get sensorsConnect => '連接';

  @override
  String get sensorsConnecting => '正在連接…';

  @override
  String get sensorsConnected => '已連接';

  @override
  String get sensorsDisconnect => '中斷連接';

  @override
  String get sensorsForget => '忘記';

  @override
  String get sensorsConnectionFailed => '無法連接。請重試。';

  @override
  String get sensorsPermissionRequired => '尋找感測器需要藍牙權限。';

  @override
  String get sensorsUnknownDevice => '未知感測器';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => '功率';

  @override
  String get sensorsPowerHelp => '配對藍牙功率計以即時查看你的功率。';

  @override
  String get sensorsNoPowerDevices => '尚未找到功率計。';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => '踏頻';

  @override
  String get sensorsCadenceHelp => '配對藍牙踏頻感測器以即時查看你的踏頻。';

  @override
  String get sensorsNoCadenceDevices => '尚未找到踏頻感測器。';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => '遠端當機報告';

  @override
  String get diagnosticsRemoteEnable => '傳送當機報告';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      '將當機和錯誤報告傳送到診斷伺服器。這與本機診斷相互獨立；你可以同時啟用兩者、其中之一或都不啟用。';

  @override
  String get diagnosticsRemoteActive => '正在傳送當機報告';

  @override
  String get diagnosticsRemoteNeedsServer => '此版本不支援遠端當機報告。';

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
    return '$value 公斤';
  }

  @override
  String unitPound(String value) {
    return '$value 磅';
  }

  @override
  String unitMilliliter(String value) {
    return '$value 毫升';
  }

  @override
  String unitFluidOunce(String value) {
    return '$value 液量盎司';
  }

  @override
  String unitMilliseconds(String value) {
    return '$value 毫秒';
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
    return '$value/分鐘';
  }

  @override
  String durationHoursMinutes(String hours, String minutes) {
    return '$hours 小時 $minutes 分鐘';
  }

  @override
  String durationHours(String hours) {
    return '$hours 小時';
  }

  @override
  String durationMinutes(String minutes) {
    return '$minutes 分鐘';
  }

  @override
  String get unitsTitle => '單位';

  @override
  String get unitsSubtitle => '距離、速度、海拔與體重單位';

  @override
  String get unitsSystemDefault => '依裝置地區設定';

  @override
  String get unitsMetric => '公制（公里、公斤）';

  @override
  String get unitsImperial => '英制（英里、磅）';

  @override
  String get errorInsecureRedirectRejected =>
      '伺服器嘗試重新導向至不安全的連線。為保護你的憑證，此請求已被封鎖。';

  @override
  String get errorTooManyRedirects => '伺服器重新導向次數過多。請檢查伺服器位址。';

  @override
  String get audioAnnouncementsTitle => '語音播報';

  @override
  String get audioAnnouncementsSubtitle => '播報距離、時間以及配速或速度的語音更新';

  @override
  String get audioAnnouncementsMasterSwitch => '播報活動進度';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      '在記錄過程中語音播報你的距離、時間以及配速或速度';

  @override
  String get audioAnnouncementsDuckSwitch => '播報時降低其他音訊音量';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle => '在每次播報期間暫時降低其他音訊的音量';

  @override
  String get audioAnnouncementsActivitiesHeader => '在這些活動中播報';

  @override
  String get audioAnnouncementsByDistance => '距離';

  @override
  String get audioAnnouncementsByTime => '時間';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return '每 $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return '每 $minutes 分鐘';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => '減小間隔';

  @override
  String get audioAnnouncementsIncreaseInterval => '增大間隔';

  @override
  String get audioAnnouncementsPreview => '播放範例';

  @override
  String get audioAnnouncementsPreviewUnavailable => '此裝置不支援播報試聽';

  @override
  String get audioAnnouncementsAppliesNextRecording => '變更將於下次記錄時生效。';

  @override
  String get recordingViewStats => '統計';

  @override
  String get activitySplitCurrent => '目前分段';

  @override
  String get activitySplitLast => '上一分段';

  @override
  String get activityLap => '計圈';

  @override
  String activityLapNumber(int number) {
    return '第 $number 圈';
  }

  @override
  String get activityLapLast => '上一圈';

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
  String get activityLapsHeading => '分圈';

  @override
  String get recordingScreenSettingsTitle => '記錄畫面';

  @override
  String get recordingScreenSettingsSubtitle => '記錄開始時顯示的內容';

  @override
  String get recordingScreenSettingsDescription =>
      '選擇新記錄開始時顯示的檢視。你可以隨時在統計和地圖之間切換；切換不會變更此設定。';

  @override
  String get splitSettingsTitle => '分段';

  @override
  String get splitSettingsSubtitle => '每種活動的分段長度';

  @override
  String get splitSettingsDescription => '記錄時會顯示分段，並在每個分段結束時播報語音提示。';

  @override
  String get favoriteActivitiesSettingsTitle => '常用活動';

  @override
  String get favoriteActivitiesSettingsSubtitle => '優先列出的活動';

  @override
  String get favoriteActivitiesSettingsDescription =>
      '選擇活動時，這四項活動會優先列出，在 App 和手錶上都是如此。其他活動在「更多活動」中。';

  @override
  String favoriteActivitiesSlot(int position) {
    return '常用 $position';
  }

  @override
  String get audioAnnouncementsSplitNote => '語音播報會在每個分段結束時進行。請在「分段」中設定分段長度。';

  @override
  String get recordingViewMap => '地圖';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return '距離$distance。時間$duration。本圈：$lapMetric。全程：$overallMetric。';
  }

  @override
  String get audioAnnouncementsNoPace => '無配速';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '每公里$value';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '每英里$value';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return '第$lap圈。時間$duration。距離$distance。$lapMetric。';
  }

  @override
  String get errorHealthDataAppIdentityRequired => '請重新登入以匯入你的健康資料。';

  @override
  String get errorHealthDataImportFailed => '無法匯入你的健康資料。請重試。';

  @override
  String get errorHealthDataRefused => '伺服器未接受此數值。';

  @override
  String get errorHealthDataSourceLimit =>
      '向你的帳號提供健康資料的應用程式數量已達伺服器上限。無法匯入來自新應用程式的資料。';

  @override
  String get healthDataTitle => '每日健康資料';

  @override
  String get healthDataSettingsSubtitle => '匯入步數、睡眠、體重和飲水資料';

  @override
  String healthDataSetupIntro(String store) {
    return '選擇 Endurain 可以從 $store 讀取並傳送到你伺服器的內容。在你開始匯入或開啟自動匯入之前，不會傳送任何內容。';
  }

  @override
  String get healthDataTotalPerDay => '每日總量';

  @override
  String get healthDataSleepAndRecovery => '睡眠與恢復';

  @override
  String get healthDataSleepDescription => '整晚的睡眠階段、心率、靜止心率、HRV、血氧、呼吸和皮膚溫度';

  @override
  String get healthDataWeightDescription => '包含體脂肪（如有測量）';

  @override
  String get healthDataWeightDescriptionAndroid => '包含體脂肪和體水分（如有測量）';

  @override
  String get healthDataHowFarBack => '回溯範圍';

  @override
  String get healthDataRange90Days => '最近90天';

  @override
  String healthDataSentTo(String server, String store) {
    return '傳送至 $server。Endurain 在此絕不會更改你的 $store 資料。';
  }

  @override
  String get healthDataContinue => '繼續';

  @override
  String get healthDataAutoSubtitle => '開啟應用程式時匯入，若獲允許也會在背景匯入';

  @override
  String get healthDataWhatToImport => '匯入內容';

  @override
  String get healthDataNothingSelected => '未選擇任何內容';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '天有步數記錄',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '晚睡眠記錄',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '筆體重記錄',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '天有飲水記錄',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => '尚未匯入';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted 步',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '睡眠 $duration';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '飲水 $volume';
  }

  @override
  String get healthDataImport => '匯入';

  @override
  String healthDataImportFrom(String store) {
    return '從 $store 匯入';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '匯入 $count 天',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return '正在匯入：$done/$total 天';
  }

  @override
  String get healthDataStop => '停止';

  @override
  String get healthDataStopping => '正在停止…';

  @override
  String get healthDataUpToDate => '已是最新';

  @override
  String healthDataLastImport(String dateTime) {
    return '上次匯入：$dateTime';
  }

  @override
  String get healthDataNotFinished => '上次匯入未完成';

  @override
  String get healthDataNoneFound => '這些日期中找不到健康資料。';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Endurain 的存取權限可能已關閉。權限關閉時，iOS 不會告知 App。';

  @override
  String get healthDataHowToChangeIos =>
      '開啟「健康」App，點一下你的個人資料照片，然後點一下「App 和服務」，並選擇 Endurain。開啟你想匯入的資料。';

  @override
  String healthDataNotAllowed(String kinds) {
    return '在 Health Connect 中未允許：$kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      '只有當你允許「存取過往資料」時，Health Connect 才會分享更早日期的資料。';

  @override
  String get healthDataHistoryLimitIos =>
      '未顯示較早的日期，因為 Endurain 只能讀取你在「健康」中的近期歷史記錄。若要匯入，請開啟「健康」App，點一下你的個人資料照片，然後點一下「App 和服務」，選擇 Endurain 並允許它讀取你的全部歷史記錄。';

  @override
  String healthDataServerLimit(String date) {
    return '你的伺服器接收 $date 起的健康資料。';
  }

  @override
  String healthDataReadSoFar(String date) {
    return '顯示 $date 起的日期。匯入涵蓋整個範圍。';
  }

  @override
  String get healthDataImportedEmpty => '尚未匯入任何內容。';

  @override
  String get healthDataInstallDescription =>
      '匯入健康資料需要 Health Connect。請安裝或更新後繼續。';

  @override
  String get healthDataSignInTitle => '重新登入後匯入';

  @override
  String get healthDataSignInMessage =>
      '你的伺服器需要知道是哪個應用程式在傳送這些資料。你登入時，Endurain 尚未向伺服器提供此資訊。';

  @override
  String get healthDataSignInKeepsData => '你的記錄和設定會保留在這支手機上。';

  @override
  String get healthDataSignInButton => '重新登入';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from 至 $to';
  }

  @override
  String get healthDataSkinTemperatureChange => '皮膚溫度變化';
}
