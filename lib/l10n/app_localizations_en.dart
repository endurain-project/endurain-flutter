// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get error => 'Error';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get back => 'Back';

  @override
  String get requiredField => 'This field is required';

  @override
  String get invalidUrl => 'Please enter a valid URL';

  @override
  String get errorActivityUploadFailed => 'Could not upload activity';

  @override
  String errorActivityUploadFailedWithDetails(String details) {
    return 'Could not upload activity: $details';
  }

  @override
  String get errorActivityIngestionUnsupportedFormat =>
      'The file format isn\'t supported';

  @override
  String get errorActivityIngestionInvalidFile =>
      'The file is corrupt or couldn\'t be read';

  @override
  String get errorActivityIngestionNoActivitiesFound =>
      'No activities were found in the file';

  @override
  String get errorActivityIngestionProcessingFailed =>
      'Something went wrong while importing the activity. Try again.';

  @override
  String get errorActivityIngestionProviderUnavailable =>
      'The activity provider is unavailable right now. Try again later.';

  @override
  String get errorActivityUploadNotConfigured =>
      'Activity upload is not configured yet';

  @override
  String get errorActivityGpxCleanupFailed =>
      'Could not delete the temporary activity file';

  @override
  String get errorActivityGpxFileWriteFailed =>
      'Could not prepare the activity upload file';

  @override
  String get errorActivityLocalActivityNotFound =>
      'Could not find this local activity';

  @override
  String get errorActivityLocalDeleteFailed =>
      'Could not delete the local activity';

  @override
  String get errorLocalDataDeleteFailed =>
      'Logged out, but some local data could not be deleted';

  @override
  String get errorLocalDataDeleteRecordingInProgress =>
      'Finish or discard the current recording before deleting local data';

  @override
  String get errorLocalDataFromNewerAppVersion =>
      'This data was saved by a newer version of Endurain. Update the app to open it.';

  @override
  String get errorAccountDeletionAlreadyPending =>
      'This account is already being deleted';

  @override
  String get errorAccountDeletionFailed =>
      'The account could not be deleted. Try again';

  @override
  String get errorAccountDeletionLastAdministrator =>
      'You are this server\'s only administrator. Make another user an administrator before deleting your account';

  @override
  String get errorAccountDeletionLoadFailed =>
      'Could not load your account details. Try again';

  @override
  String get errorAccountDeletionStepUpFailed =>
      'The password or code is incorrect';

  @override
  String get errorActivityLocalGpxMissing =>
      'The local activity file is not available';

  @override
  String get errorActivityLocalLoadFailed => 'Could not load local activities';

  @override
  String get errorActivityLocalRecordInvalid => 'Could not save this activity';

  @override
  String get errorActivityLocalSaveFailed =>
      'Could not save the activity locally';

  @override
  String get errorFetchProvidersFailed => 'Could not load sign-in providers';

  @override
  String errorFetchProvidersFailedWithDetails(String details) {
    return 'Could not load sign-in providers: $details';
  }

  @override
  String get errorFetchServerSettingsFailed => 'Could not load server settings';

  @override
  String errorFetchServerSettingsFailedWithDetails(String details) {
    return 'Could not load server settings: $details';
  }

  @override
  String get errorHealthGpxBuildFailed =>
      'Could not convert the workout to an activity file';

  @override
  String get errorHealthImportFailed => 'Could not import workout';

  @override
  String errorHealthImportFailedWithDetails(String details) {
    return 'Could not import workout: $details';
  }

  @override
  String get errorHealthPermissionDenied => 'Health data access was denied';

  @override
  String get errorHealthUnavailable =>
      'Health data is not available on this device';

  @override
  String get errorHealthReadFailed => 'Could not read health data';

  @override
  String get errorHealthRecordsLoadFailed =>
      'Couldn\'t load your health data. Please try again.';

  @override
  String get errorHealthRecordsSaveFailed =>
      'Couldn\'t save your change. Please try again.';

  @override
  String get errorHealthEntryChanged =>
      'This was changed somewhere else in the meantime. Check it and save again.';

  @override
  String get errorHealthEntryExists =>
      'You already have an entry of your own for this day. Save again to change it.';

  @override
  String get errorHealthEntryInvalid =>
      'The server did not accept these values. Check them and try again.';

  @override
  String get errorHealthFastOverlaps =>
      'This fast overlaps another one, or another fast is still in progress.';

  @override
  String get errorHealthSaveFailed => 'Could not save the workout to health';

  @override
  String get errorLoginError => 'Could not sign in';

  @override
  String errorLoginErrorWithDetails(String details) {
    return 'Could not sign in: $details';
  }

  @override
  String get errorLoginFailed => 'Sign-in failed';

  @override
  String errorLoginFailedWithDetails(String details) {
    return 'Sign-in failed: $details';
  }

  @override
  String get errorMfaVerificationError => 'Could not verify MFA code';

  @override
  String errorMfaVerificationErrorWithDetails(String details) {
    return 'Could not verify MFA code: $details';
  }

  @override
  String get errorMfaVerificationFailed => 'MFA verification failed';

  @override
  String errorMfaVerificationFailedWithDetails(String details) {
    return 'MFA verification failed: $details';
  }

  @override
  String get errorNoSessionIdReceived =>
      'No session ID was received from the server';

  @override
  String get errorMfaSessionMissing =>
      'Your sign-in session was lost. Please sign in again.';

  @override
  String get errorSsoCallbackFailed =>
      'Single sign-on could not be completed. Please try again.';

  @override
  String get errorNotAuthenticated => 'You are not signed in';

  @override
  String get errorPkceVerifierMissingRestartLogin =>
      'The sign-in verifier was not found. Please start sign-in again.';

  @override
  String get errorServerUrlNotConfigured => 'Server URL is not configured';

  @override
  String get errorInsecureTransportNotAllowed =>
      'This server requires a secure (HTTPS) connection';

  @override
  String get errorSessionExpired =>
      'Your session expired. Please sign in again.';

  @override
  String get errorSsoTokenExchangeError => 'Could not complete SSO sign-in';

  @override
  String errorSsoTokenExchangeErrorWithDetails(String details) {
    return 'Could not complete SSO sign-in: $details';
  }

  @override
  String get errorTokenExchangeFailed => 'Token exchange failed';

  @override
  String errorTokenExchangeFailedWithDetails(String details) {
    return 'Token exchange failed: $details';
  }

  @override
  String get errorRequestTimeout =>
      'The request timed out. Check your connection and try again.';

  @override
  String get errorNetworkUnavailable =>
      'Could not reach the server. Check your connection and the server address';

  @override
  String get errorSecureConnectionFailed =>
      'Could not connect securely to the server. Check that its certificate is valid and trusted by this device, and that the device\'s date and time are correct.';

  @override
  String get errorServerUpgradeInProgress =>
      'The server is being upgraded. Try again later.';

  @override
  String errorServerVersionUnsupported(String minimumVersion) {
    return 'This server runs an older version of Endurain. The app needs Endurain $minimumVersion or newer.';
  }

  @override
  String get errorSecureStorageDeleteFailed =>
      'Unable to delete from secure storage. Your device storage may be unavailable.';

  @override
  String get errorSecureStorageReadFailed =>
      'Unable to read from secure storage. Your device storage may be unavailable.';

  @override
  String get errorSecureStorageWriteFailed =>
      'Unable to write to secure storage. Your device storage may be unavailable.';

  @override
  String get errorSettingSaveFailed => 'Could not save this setting';

  @override
  String get errorUnexpectedResponseFormat =>
      'The server returned an unexpected response';

  @override
  String get errorUnsupportedHttpMethod => 'Unsupported HTTP method';

  @override
  String errorUnsupportedHttpMethodWithDetails(String details) {
    return 'Unsupported HTTP method: $details';
  }

  @override
  String get errorSignUpFailed => 'Could not create the account';

  @override
  String errorSignUpFailedWithDetails(String details) {
    return 'Could not create the account: $details';
  }

  @override
  String get errorSignUpResendFailed =>
      'Couldn\'t send the verification email again. Try again later.';

  @override
  String get errorSignUpUsernameTaken => 'That username is already taken';

  @override
  String get errorSignUpDisabled => 'This server doesn\'t accept new accounts';

  @override
  String get errorSignUpStepUnsupported =>
      'This server answered the sign-up with a step this version of the app doesn\'t support. Update the app and try again.';

  @override
  String get errorLoginInvalidCredentials =>
      'Username or password is incorrect. If you signed up recently, your account may still be waiting for email verification or administrator approval.';

  @override
  String get loginTitle => 'Login';

  @override
  String get login => 'Login';

  @override
  String get logout => 'Logout';

  @override
  String get logoutConfirmTitle => 'Logout';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to logout?';

  @override
  String get legacyDataTitle => 'Activities from before the server update';

  @override
  String legacyDataMessageWithUsername(String username) {
    return 'This device has activities saved for an account on this server from before the server was updated. Are they yours, $username? If they are, any still waiting will be uploaded to your account.';
  }

  @override
  String get legacyDataMessage =>
      'This device has activities saved for an account on this server from before the server was updated. Do they belong to the account you just signed in to? If they do, any still waiting will be uploaded to it.';

  @override
  String get legacyDataConfirm => 'They\'re mine';

  @override
  String get legacyDataDecline => 'Not mine';

  @override
  String get errorActivityUploadLimit =>
      'The server has too many of your uploads in progress. The app will try again later.';

  @override
  String get errorPasswordChangeFailed => 'Could not change the password';

  @override
  String errorPasswordChangeFailedWithDetails(String details) {
    return 'Could not change the password: $details';
  }

  @override
  String get errorSignInStepUnsupported =>
      'This server asked for a sign-in step this version of the app doesn\'t support. Update the app and try again.';

  @override
  String get errorSsoEmailMissing =>
      'Your identity provider did not share an email address, which is needed to create your account.';

  @override
  String get errorSsoEmailUnverified =>
      'Your identity provider has not verified your email address. Verify it there, then try again.';

  @override
  String get errorSsoAutoCreateDisabled =>
      'No account matches this sign-in, and this server does not create accounts automatically. Ask your administrator.';

  @override
  String get errorSsoLinkByEmailDisabled =>
      'An account already uses this email address, but this provider cannot sign in to it. Sign in another way, or ask your administrator.';

  @override
  String get errorSsoApprovalPending =>
      'Your account is waiting for an administrator\'s approval.';

  @override
  String get errorSsoAccountDisabled =>
      'This account is disabled. Contact your administrator.';

  @override
  String get errorSsoRedirectNotAllowed =>
      'This server does not allow single sign-on from this app. Ask your administrator to add com.endurain.endurain:/auth/sso/callback to ALLOWED_REDIRECT_URIS.';

  @override
  String get errorActivityMfaEnrolmentRequired =>
      'Your administrator requires two-step verification. Set it up in the Endurain web app, then try again.';

  @override
  String get errorActivityFileTooLarge =>
      'The activity file is too large for this server';

  @override
  String get errorActivityUnsupportedFileType =>
      'This server doesn\'t accept this kind of activity file';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Wait a moment and try again.';

  @override
  String get passwordChangeTitle => 'Choose a new password';

  @override
  String get passwordChangeMessage =>
      'An administrator set your password. Choose a new one to finish signing in.';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get passwordsDoNotMatch => 'The passwords don\'t match';

  @override
  String get changePassword => 'Change password';

  @override
  String get logoutServerFailedWarning =>
      'Could not logout from server, but logged out locally';

  @override
  String get logoutAndDeleteLocalData => 'Logout and delete local data';

  @override
  String get logoutAndDeleteLocalDataConfirmMessage =>
      'Activities, routes, health imports and watch sessions stored on this device will be deleted, including activities not uploaded yet. This cannot be undone.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountWarning =>
      'This permanently deletes your Endurain account and everything the server keeps for it: activities, health data, gear and settings. The activities and health imports stored on this device are deleted too.';

  @override
  String get deleteAccountInWebApp =>
      'Your account signs in through an identity provider, so the deletion is confirmed with a new sign-in in the Endurain web app. Open the web app and delete the account in its security settings. Then use “Logout and delete local data” here to remove what this device keeps.';

  @override
  String get deleteAccountOpenWebApp => 'Open the web app';

  @override
  String get deleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get deleteAccountConfirmMessage =>
      'Your account and all of its data will be deleted permanently. This cannot be undone.';

  @override
  String get deleteAccountDone => 'Your account was deleted.';

  @override
  String get ssoBrowserLaunchFailed =>
      'Could not open SSO sign-in in the system browser';

  @override
  String ssoSignInWith(String provider) {
    return 'Sign in with $provider';
  }

  @override
  String get ssoOrDivider => 'OR';

  @override
  String get next => 'Next';

  @override
  String get username => 'Username';

  @override
  String get usernameHint => 'Enter your username';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get showPassword => 'Show password';

  @override
  String get mfaTitle => 'Two-Factor Authentication';

  @override
  String get mfaCode => 'MFA code';

  @override
  String get mfaCodeHint => 'Enter 6-digit code';

  @override
  String get mfaCodeRequired => 'Please enter MFA code';

  @override
  String get mfaBackupCode => 'Backup code';

  @override
  String get mfaBackupCodeHint => 'Enter one of your 8-character backup codes';

  @override
  String get mfaUseBackupCode => 'Use a backup code';

  @override
  String get mfaUseAuthenticatorCode => 'Use an authenticator code';

  @override
  String get verify => 'Verify';

  @override
  String get signUpLink => 'Don\'t have an account? Sign up';

  @override
  String get signUpCreateAccount => 'Create account';

  @override
  String get signUpName => 'Name';

  @override
  String get signUpEmail => 'Email';

  @override
  String get signUpConfirmPassword => 'Confirm password';

  @override
  String get signUpPasswordFromEmail =>
      'You\'ll choose your password from the link we email you.';

  @override
  String get signUpInvalidUsername =>
      'Use only the letters a–z without accents, numbers, dots, hyphens and underscores';

  @override
  String get signUpInvalidEmail => 'Enter a valid email address';

  @override
  String signUpPasswordTooShort(int min) {
    return 'Use at least $min characters';
  }

  @override
  String signUpCheckEmail(String email) {
    return 'Check your email. Open the link we sent to $email to verify your address and choose your password.';
  }

  @override
  String get signUpAwaitApproval =>
      'Your account was created. An administrator must approve it before you can sign in.';

  @override
  String get signUpReady => 'Your account was created. You can sign in now.';

  @override
  String get signUpBackToLogin => 'Back to login';

  @override
  String get signUpResendVerification => 'Resend verification email';

  @override
  String get signUpResendSent =>
      'If this address is waiting for verification, a new email is on its way.';

  @override
  String get activityDiscard => 'Discard';

  @override
  String get activityDiscardConfirmMessage =>
      'This will delete the recorded points for this activity.';

  @override
  String get activityDiscardConfirmTitle => 'Discard activity?';

  @override
  String get activityLocationPermissionDenied =>
      'Location permission is required to record an activity.';

  @override
  String get activityLocationPermissionDeniedForever =>
      'Location permission is blocked. Open settings to allow location access.';

  @override
  String get activityLocationPrecisionRequired =>
      'Recording needs precise location. Open settings to allow precise location.';

  @override
  String get activityLocationServiceDisabled =>
      'Location services are disabled.';

  @override
  String get activityLocationStreamFailed =>
      'Location updates stopped unexpectedly.';

  @override
  String get activityGpxGenerationFailed =>
      'Could not create the activity GPX file.';

  @override
  String get activityLocalSaveFailed =>
      'Could not save this activity on this device.';

  @override
  String get activityOpenSettings => 'Open settings';

  @override
  String get activityPause => 'Pause';

  @override
  String get activityRecordingEmpty => 'No GPS points were recorded.';

  @override
  String get activityRecordingFailed => 'Recording failed.';

  @override
  String get activityResume => 'Resume';

  @override
  String get activityRetryUpload => 'Retry upload';

  @override
  String get activityDone => 'Done';

  @override
  String get activityViewHistory => 'View history';

  @override
  String get activityDeleteLocal => 'Delete local copy';

  @override
  String get activityExportFile => 'Share activity file';

  @override
  String get activityExportFileSubject => 'Endurain activity';

  @override
  String get activityDeleteLocalConfirmTitle => 'Delete local activity?';

  @override
  String get activityDeleteLocalConfirmMessage =>
      'This removes the local activity record and activity file from this device.';

  @override
  String get activityStart => 'Start';

  @override
  String get activityTrackingNotificationTitle => 'Recording activity';

  @override
  String get activityTrackingNotificationText =>
      'Endurain is tracking your location to record this activity.';

  @override
  String get activityStatDistance => 'Distance';

  @override
  String get activityStatDuration => 'Time';

  @override
  String get activityStatElapsedTime => 'Elapsed time';

  @override
  String get activityStatSpeed => 'Speed';

  @override
  String get activityStatPace => 'Pace';

  @override
  String get activityStatMaxSpeed => 'Max speed';

  @override
  String get activityStatElevationGain => 'Elevation gain';

  @override
  String get activityStatHeartRate => 'Heart rate';

  @override
  String get activityStatAvgHeartRate => 'Avg heart rate';

  @override
  String get activityStatPower => 'Power';

  @override
  String get activityStatAvgPower => 'Avg power';

  @override
  String get activityStatCadence => 'Cadence';

  @override
  String get activityStatAvgCadence => 'Avg cadence';

  @override
  String get activityStop => 'Stop';

  @override
  String get activityStopAndSave => 'Stop and save';

  @override
  String get activityStopConfirmMessage =>
      'Choose whether to keep this recording or discard it.';

  @override
  String get activityStopConfirmTitle => 'End activity?';

  @override
  String get activityStopping => 'Stopping';

  @override
  String get activityTypeHike => 'Hike';

  @override
  String get activityTypeLabel => 'Activity type';

  @override
  String get activityTypeOther => 'Other';

  @override
  String get activityTypeRide => 'Ride';

  @override
  String get activityTypeRun => 'Run';

  @override
  String get activityTypeWalk => 'Walk';

  @override
  String get activityTypeTrailRun => 'Trail run';

  @override
  String get activityTypeTrackRun => 'Track run';

  @override
  String get activityTypeGravelRide => 'Gravel ride';

  @override
  String get activityTypeMtbRide => 'Mountain bike ride';

  @override
  String get activityTypeCommutingRide => 'Commuting ride';

  @override
  String get activityTypeEbikeRide => 'E-bike ride';

  @override
  String get activityTypeEbikeMountainRide => 'E-mountain bike ride';

  @override
  String get activityTypeSnowShoeing => 'Snowshoeing';

  @override
  String get activityTypeSailing => 'Sailing';

  @override
  String get activityTypeRowing => 'Rowing';

  @override
  String get activityTypeKayaking => 'Kayaking';

  @override
  String get activityTypeStandUpPaddling => 'Stand-up paddling';

  @override
  String get activityTypeSurf => 'Surfing';

  @override
  String get activityTypeWindsurf => 'Windsurfing';

  @override
  String get activityTypeOpenWaterSwimming => 'Open water swim';

  @override
  String get activityTypeAlpineSki => 'Alpine skiing';

  @override
  String get activityTypeNordicSki => 'Cross-country skiing';

  @override
  String get activityTypeSnowboard => 'Snowboarding';

  @override
  String get activityTypeIceSkate => 'Ice skating';

  @override
  String get activityTypeInlineSkating => 'Inline skating';

  @override
  String get activityTypeGroupRunning => 'Running';

  @override
  String get activityTypeGroupCycling => 'Cycling';

  @override
  String get activityTypeGroupWalking => 'Walking & hiking';

  @override
  String get activityTypeGroupWater => 'Water sports';

  @override
  String get activityTypeGroupWinter => 'Winter sports';

  @override
  String get activityTypeMore => 'More activities';

  @override
  String get activityUploadFailed => 'Upload failed';

  @override
  String get activityUploadCleanupFailed => 'Uploaded, but cleanup failed';

  @override
  String get activityUploadReady => 'Ready to upload';

  @override
  String get activityUploadAwaitingSignIn =>
      'Saved on this device. It will upload after you sign in.';

  @override
  String get activityUploaded => 'Uploaded';

  @override
  String get activityUploading => 'Uploading';

  @override
  String get activityUploadStatusPending => 'Pending';

  @override
  String get activityUploadStatusUploaded => 'Uploaded';

  @override
  String get activityUploadStatusFailed => 'Failed';

  @override
  String get activityHistoryTitle => 'Activity history';

  @override
  String get activityHistorySettingsSubtitle =>
      'Completed activities saved on this device';

  @override
  String get activityRetainUploadedFiles => 'Keep uploaded activity files';

  @override
  String get activityRetainUploadedFilesSubtitle =>
      'Stores completed activity files in private app storage after upload.';

  @override
  String get activityAutoPauseTitle => 'Auto-pause';

  @override
  String get activityAutoPauseSubtitle =>
      'Pause automatically when you stop moving';

  @override
  String get activityAutoPauseToggleLabel => 'Automatically pause';

  @override
  String get activityAutoPauseToggleDescription =>
      'Pauses recording when you stop moving, and resumes once you start moving again.';

  @override
  String get activityAutoPauseDelayHelperText =>
      'Choose how long to wait without movement before pausing.';

  @override
  String get activityAutoPauseWearOsNote =>
      'The Wear OS app uses this setting too. It pauses as soon as you stop, without the delay. Auto-pause only works for activities the watch supports. A workout already running on the watch keeps the setting it started with.';

  @override
  String get activityAutoPauseAppleWatchNote =>
      'The Apple Watch app uses these settings too. A workout already running on the watch keeps the setting it started with.';

  @override
  String activityAutoPauseDelayOptionLabel(int seconds) {
    return '$seconds seconds';
  }

  @override
  String get activityHealthHeartRateToggleLabel =>
      'Heart rate from Apple Health';

  @override
  String get activityHealthHeartRateToggleDescription =>
      'Records heart rate from devices such as AirPods Pro 3. Starting a recording then ends a workout running in another app. Not used while a Bluetooth heart rate sensor is connected.';

  @override
  String get activityHealthHeartRateQuestionTitle =>
      'Use heart rate from Apple Health?';

  @override
  String get activityHealthHeartRateQuestionMessage =>
      'This records heart rate from devices such as AirPods Pro 3. iOS only allows it while Endurain runs a workout, which ends any workout running in another app. You can change this later in Settings > Sensors.';

  @override
  String get activityHealthHeartRateQuestionAccept => 'Use heart rate';

  @override
  String get activityHealthHeartRateQuestionDecline => 'Don\'t use';

  @override
  String get activityAutoPausedIndicator => 'Auto-paused';

  @override
  String get activityPausedIndicator => 'Paused';

  @override
  String get activityLiveActivityStale => 'Open Endurain to keep recording';

  @override
  String get startCountdownSettingsTitle => 'Start countdown';

  @override
  String get startCountdownSettingsSubtitle =>
      'Count down before recording starts';

  @override
  String get startCountdownToggleLabel => 'Count down before starting';

  @override
  String get startCountdownToggleDescription =>
      'Gives you time to put your phone away before recording begins.';

  @override
  String get startCountdownDurationHelperText =>
      'Choose how long the countdown lasts.';

  @override
  String startCountdownDurationOptionLabel(int seconds) {
    return '$seconds seconds';
  }

  @override
  String get startCountdownVoiceLabel => 'Speak the countdown';

  @override
  String get startCountdownVoiceDescription =>
      'Reads out the last seconds and says when recording has started.';

  @override
  String get activityStartCountdownTitle => 'Recording starts in';

  @override
  String activityStartCountdownRemaining(int seconds) {
    return 'Seconds left: $seconds';
  }

  @override
  String get activityStartCountdownStartNow => 'Start now';

  @override
  String activityStartCountdownAddSeconds(int seconds) {
    return '+$seconds s';
  }

  @override
  String get audioAnnouncementsRecordingStarted => 'Recording started';

  @override
  String get audioAnnouncementsAutoPaused => 'Recording paused';

  @override
  String get audioAnnouncementsAutoResumed => 'Recording resumed';

  @override
  String get activityHistoryEmpty =>
      'No completed activities saved on this device.';

  @override
  String get activityHistoryLoadFailed => 'Could not load local activities.';

  @override
  String get activityHistoryRefresh => 'Refresh';

  @override
  String get activityHistoryLocalActivities => 'Local activities';

  @override
  String activityHistoryEntryTitle(String activityType, String date) {
    return '$activityType • $date';
  }

  @override
  String activityHistoryDuration(String duration) {
    return 'Duration: $duration';
  }

  @override
  String activityHistoryDistance(String distance) {
    return 'Distance: $distance';
  }

  @override
  String activityHistoryUploadStatus(String status) {
    return 'Upload: $status';
  }

  @override
  String get activityHistoryLoadMore => 'Load more';

  @override
  String get activityHistoryDetailsTitle => 'Activity details';

  @override
  String get activityHistoryDetailsMissing =>
      'This local activity is no longer available.';

  @override
  String get activityHistorySummary => 'Summary';

  @override
  String get activityHistoryActions => 'Actions';

  @override
  String get activityHistoryType => 'Type';

  @override
  String get activityHistoryStartedAt => 'Started';

  @override
  String get activityHistoryEndedAt => 'Ended';

  @override
  String get activityHistoryDurationLabel => 'Duration';

  @override
  String get activityHistoryDistanceLabel => 'Distance';

  @override
  String get activityHistoryAverageSpeed => 'Average speed';

  @override
  String get activityHistoryPointCount => 'GPS points';

  @override
  String get activityHistoryUploadStatusLabel => 'Upload';

  @override
  String get activityHistoryFileStatus => 'Activity file';

  @override
  String get activityRouteMapSemanticsLabel => 'Map of the activity\'s route';

  @override
  String get activityHistoryFileAvailable => 'Saved on this device';

  @override
  String get activityHistoryFileMissing => 'Not available on this device';

  @override
  String get recordTab => 'Record';

  @override
  String get myLocation => 'My Location';

  @override
  String get mapSemanticsLabel => 'Map of your location and recorded route';

  @override
  String get settingsTab => 'Settings';

  @override
  String get endurainTrademarkNotice =>
      'Endurain® is a registered trademark of João Vitória Silva';

  @override
  String get settingsScreen => 'Settings';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsSectionGeneral => 'General';

  @override
  String get settingsSectionRecording => 'Recording';

  @override
  String get settingsSectionDevices => 'Devices & integrations';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsSectionPrivacySupport => 'Privacy & support';

  @override
  String get deviceAccessTitle => 'Device access';

  @override
  String get deviceAccessSubtitle => 'Manage location and health data access';

  @override
  String get deviceAccessLocationSection => 'Location';

  @override
  String get deviceAccessHealthSection => 'Health data';

  @override
  String get deviceAccessLocationTitle => 'Location access';

  @override
  String get deviceAccessBluetoothSection => 'Bluetooth';

  @override
  String get deviceAccessBluetoothTitle => 'Bluetooth access';

  @override
  String get deviceAccessBluetoothAllowed => 'Allowed';

  @override
  String get deviceAccessBluetoothOff => 'Bluetooth is turned off';

  @override
  String get deviceAccessBluetoothBlocked => 'Blocked in system settings';

  @override
  String get deviceAccessBluetoothNotAllowed => 'Not allowed';

  @override
  String get deviceAccessBluetoothUnavailable => 'Not available on this device';

  @override
  String get deviceAccessChecking => 'Checking access…';

  @override
  String get deviceAccessLocationServicesOff =>
      'Location services are turned off';

  @override
  String get deviceAccessLocationAlways => 'Allowed all the time';

  @override
  String get deviceAccessLocationWhileUsing => 'Allowed while using the app';

  @override
  String get deviceAccessLocationApproximate =>
      'Allowed, approximate location only';

  @override
  String get deviceAccessLocationBlocked => 'Blocked in system settings';

  @override
  String get deviceAccessLocationNotAllowed => 'Not allowed';

  @override
  String get deviceAccessHealthUnavailable => 'Not available on this device';

  @override
  String get deviceAccessHealthRequired => 'Health Connect is required';

  @override
  String get deviceAccessHealthSetUp => 'Health access set up';

  @override
  String get deviceAccessHealthNeedsAttention => 'Access needs attention';

  @override
  String get deviceAccessHealthNotAllowed => 'Not allowed';

  @override
  String get language => 'Language';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String get serverSettings => 'Server';

  @override
  String get signInConnectServer => 'Sign in';

  @override
  String get signInConnectServerSubtitle =>
      'Record offline now and sync your activities later';

  @override
  String get serverSettingsTitle => 'Server settings';

  @override
  String connectedToServer(String server) {
    return 'Connected to $server';
  }

  @override
  String get loggedIn => 'Logged in';

  @override
  String get serverNotSecure => 'Not secure (HTTP)';

  @override
  String serverVersionUnsupportedBanner(String minimumVersion) {
    return 'Your Endurain server needs to be updated to $minimumVersion or newer. Until then, activities stay on this phone and upload after the update.';
  }

  @override
  String get serverSignInHintBanner =>
      'Activities are saved on this phone. Sign in to your Endurain server to upload them.';

  @override
  String get serverSignInHintDismiss => 'Hide';

  @override
  String get notConfigured => 'Not configured';

  @override
  String get notLoggedIn => 'Not logged in';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get serverProtocol => 'Protocol';

  @override
  String get serverUrlHint => 'example.com';

  @override
  String loginDiscoveredServer(String url) {
    return 'Signing in to $url';
  }

  @override
  String get warnHttpServerUrlTitle => 'Insecure connection';

  @override
  String get warnHttpServerUrlMessage =>
      'This server URL uses plain HTTP. Your login credentials and data will be transmitted without encryption. Continue only if you understand and accept the risk.';

  @override
  String get warnHttpServerUrlConfirm => 'Continue anyway';

  @override
  String get tileServerUrl => 'Map tile server URL';

  @override
  String get mapTilesSettingsTitle => 'Map tiles';

  @override
  String get mapTilesSettingsSubtitle => 'Tile server used to draw maps';

  @override
  String get mapTilesSettingsNote =>
      'Applies while connected to this server. Signing in again replaces it with your server\'s tile setting, if it has one.';

  @override
  String get mapTilesSettingsLoadFailed =>
      'Couldn\'t load the map tiles setting.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get tileServerUrlHint => 'https://tile.openstreetmap.org/...';

  @override
  String get tileServerHostWarningTitle => 'Different tile server host';

  @override
  String get tileServerHostWarningMessage =>
      'The tile server host is different from your Endurain server host. Tiles will be loaded from a third-party server. Do you want to continue?';

  @override
  String get savedSuccessfully => 'Settings saved successfully';

  @override
  String get diagnostics => 'Diagnostics';

  @override
  String get diagnosticsSubtitle => 'Local crash context';

  @override
  String get sourceCode => 'GitHub';

  @override
  String get sourceCodeSubtitle => 'github.com/endurain-project';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacyPolicySubtitle => 'How Endurain handles your data';

  @override
  String get openLinkFailed => 'Could not open the link';

  @override
  String get diagnosticsTitle => 'Diagnostics';

  @override
  String get diagnosticsCollection => 'Collection';

  @override
  String get diagnosticsEnable => 'Collect diagnostics';

  @override
  String get diagnosticsEnableSubtitle =>
      'Store recent app events and errors on this device';

  @override
  String get diagnosticsDisabled =>
      'Diagnostics collection is off. Turn it on to start capturing app events and errors on this device.';

  @override
  String get diagnosticsEmpty => 'No diagnostics have been captured yet.';

  @override
  String get diagnosticsCopy => 'Copy';

  @override
  String get diagnosticsCopied => 'Diagnostics copied';

  @override
  String get diagnosticsClear => 'Clear';

  @override
  String get diagnosticsCleared => 'Diagnostics cleared';

  @override
  String get diagnosticsSummary => 'Summary';

  @override
  String get diagnosticsLastUpdated => 'Last updated';

  @override
  String diagnosticsEventsCount(int count) {
    return 'Events: $count';
  }

  @override
  String diagnosticsErrorsCount(int count) {
    return 'Errors: $count';
  }

  @override
  String get diagnosticsEvents => 'Events';

  @override
  String get diagnosticsNoEvents => 'No events captured';

  @override
  String diagnosticsEventTitle(String event) {
    return 'Event: $event';
  }

  @override
  String get diagnosticsErrors => 'Errors';

  @override
  String diagnosticsErrorTitle(String type) {
    return 'Error: $type';
  }

  @override
  String get diagnosticsActions => 'Actions';

  @override
  String get diagnosticsRawReport => 'Raw report';

  @override
  String get healthSyncSettingsTitle => 'Health sync';

  @override
  String get healthSyncSettingsSubtitle =>
      'Import workouts from your health platform';

  @override
  String get healthSyncScreenTitle => 'Health sync';

  @override
  String get healthAccessScreenTitle => 'Health access';

  @override
  String get healthAccessSettingsSubtitle =>
      'Save recordings and import workouts';

  @override
  String get healthAccessSaveSection => 'Saving';

  @override
  String get healthAccessImportSection => 'Importing';

  @override
  String get healthAccessImportSignedOut =>
      'Sign in to an Endurain server to import workouts.';

  @override
  String get healthAccessReadNoticeIos =>
      'iOS doesn\'t tell apps whether they may read Health data. If workouts are missing when you import, check Endurain\'s read access in the Health app.';

  @override
  String get healthAccessHowToChange => 'How to change access';

  @override
  String get healthAccessHowToChangeIos =>
      'Open the Health app, tap your profile picture, then Apps and Services, and select Endurain. Turn on what Endurain may share to save your recordings, and what it may read to import your workouts.';

  @override
  String get healthAccessAllow => 'Allow access';

  @override
  String get healthAccessWorkouts => 'Workouts';

  @override
  String get healthAccessWorkoutRoutes => 'Workout routes';

  @override
  String get healthAccessHeartRate => 'Heart rate';

  @override
  String get healthAccessDistance => 'Distance';

  @override
  String get healthAccessEnergy => 'Energy burned';

  @override
  String get healthAccessAllowed => 'Allowed';

  @override
  String get healthAccessNeedsAttention => 'Needs attention';

  @override
  String get healthAccessManagedBySystem => 'Managed in system settings';

  @override
  String get healthAccessBlockedTitle => 'Allow access in Health Connect';

  @override
  String get healthAccessBlockedMessage =>
      'Health Connect stops asking after access has been declined twice. Open Health Connect to allow Endurain to save and read workouts, routes, distance and heart rate.';

  @override
  String get healthAccessOpenHealthConnect => 'Open Health Connect';

  @override
  String get healthSyncAuthorize => 'Start importing';

  @override
  String get healthSyncInstallProvider => 'Install Health Connect';

  @override
  String get healthSyncInstallProviderDescription =>
      'Health Connect is required to sync workouts. Install it to continue.';

  @override
  String get healthSyncUnsupported =>
      'Health sync is not available on this device.';

  @override
  String get healthSyncSelectAll => 'Select all';

  @override
  String get healthSyncClearSelection => 'Clear';

  @override
  String healthSyncImportSelected(int count) {
    return 'Import selected ($count)';
  }

  @override
  String healthSyncImportedCount(int count) {
    return 'Imported $count workout(s).';
  }

  @override
  String get healthSyncNoRouteLabel => 'No GPS route';

  @override
  String get healthSyncRouteWithheldLabel => 'Route access needed';

  @override
  String get healthSyncEmptyState =>
      'No workouts found in the selected date range.';

  @override
  String get healthSyncEmptyAccessHintIos =>
      'If a workout is missing, check in the Health app that Endurain is allowed to read Workouts. iOS doesn\'t tell Endurain when this access is off.';

  @override
  String get healthSyncRouteConsentGuidance =>
      'Some workouts can\'t be imported until exercise-route access is granted. Open Health Connect → Permissions and allow exercise routes for Endurain.';

  @override
  String get healthSyncNoRouteHintIos =>
      'Outdoor workouts without a GPS route upload without a map. If Apple Health shows a route for one, open your profile in the Health app, then Apps and Services, select Endurain, and turn on Workout Routes.';

  @override
  String get healthSyncHistoryAccessGuidance =>
      'Some older workouts may be missing. Unless you allow \"Access past data\", Health Connect only shares workouts from 30 days before you first gave Endurain access.';

  @override
  String get healthSyncHistoryAccessGuidanceIos =>
      'Older workouts aren\'t shown because Endurain may read only your recent Health history. To import them, open the Health app, tap your profile picture, then Apps and Services, select Endurain and let it read all your history.';

  @override
  String get healthSyncReviewAccess => 'Review access';

  @override
  String get healthSyncAutoSyncTitle => 'Import automatically';

  @override
  String get healthSyncAutoSyncSubtitle =>
      'New workouts, when the app opens and, if allowed, in the background.';

  @override
  String get healthSyncStopImporting => 'Stop importing';

  @override
  String get healthSyncStopImportingTitle => 'Stop importing workouts?';

  @override
  String get healthSyncStopImportingMessage =>
      'Automatic import turns off and this phone forgets which workouts it imported for this server. Imported activities stay in your history, and Endurain keeps its health access.';

  @override
  String get healthSyncBadgeNonImportable => 'Non-importable';

  @override
  String get healthSaveToggleLabel => 'Save recordings';

  @override
  String get healthSaveToggleDescriptionIos =>
      'Each workout you record on this iPhone is added to Apple Health, with its route, distance and heart rate. Apple Watch saves its own workouts.';

  @override
  String get healthSaveToggleDescriptionAndroid =>
      'Each workout you record on this phone or on your Wear OS watch is added to Health Connect, with its route, distance and heart rate.';

  @override
  String get healthSaveAccessMissing =>
      'Endurain is not allowed to save workouts.';

  @override
  String get healthSyncViewAvailable => 'Available';

  @override
  String get healthSyncViewImported => 'Imported';

  @override
  String get healthSyncDateRange => 'Workout date range';

  @override
  String get healthSyncRange30Days => 'Last 30 days';

  @override
  String get healthSyncRange3Months => 'Last 3 months';

  @override
  String get healthSyncRange6Months => 'Last 6 months';

  @override
  String get healthSyncRangeYear => 'Last year';

  @override
  String get healthSyncRangeAll => 'All history';

  @override
  String get healthSyncRangeCustom => 'Custom range';

  @override
  String get healthSyncImportedEmpty =>
      'No imported workouts for this connection.';

  @override
  String healthSyncImportedAt(String dateTime) {
    return 'Imported: $dateTime';
  }

  @override
  String get healthSyncRestore => 'Restore';

  @override
  String get healthTab => 'Health';

  @override
  String get healthGroupRecovery => 'Recovery';

  @override
  String get healthGroupBody => 'Body';

  @override
  String get healthGroupHabits => 'Daily habits';

  @override
  String get healthMetricSleep => 'Sleep';

  @override
  String get healthMetricRestingHeartRate => 'Resting heart rate';

  @override
  String get healthMetricOvernightHrv => 'Overnight HRV';

  @override
  String get healthMetricSkinTemperature => 'Skin temperature';

  @override
  String get healthMetricWeight => 'Weight';

  @override
  String get healthMetricSteps => 'Steps';

  @override
  String get healthMetricWater => 'Water';

  @override
  String get healthMetricFasting => 'Fasting';

  @override
  String get healthMetricBowelMovements => 'Bowel movements';

  @override
  String get healthFromBaseline => 'From your baseline';

  @override
  String get healthNoDataToday => 'No data today';

  @override
  String get healthNoDataYet => 'No data yet';

  @override
  String healthTarget(String value) {
    return 'Target $value';
  }

  @override
  String get healthNoTarget => 'No target';

  @override
  String healthShareOfTarget(String percent, String target) {
    return '$percent of $target';
  }

  @override
  String get healthBmi => 'BMI';

  @override
  String healthBmiValue(String value) {
    return 'BMI $value';
  }

  @override
  String get healthToday => 'Today';

  @override
  String get healthYesterday => 'Yesterday';

  @override
  String healthCountToday(String count) {
    return '$count today';
  }

  @override
  String get healthLastFast => 'Last fast';

  @override
  String get healthNotFasting => 'Not fasting';

  @override
  String get healthRangeWeek => '7 days';

  @override
  String get healthRangeMonth => '30 days';

  @override
  String get healthRangeQuarter => '90 days';

  @override
  String get healthRangeYear => 'Year';

  @override
  String get healthRangeAll => 'All';

  @override
  String healthAveragePerDay(String period) {
    return 'Average per day, $period';
  }

  @override
  String healthAverageOver(String period) {
    return 'Average, $period';
  }

  @override
  String healthLatest(String day) {
    return 'Latest, $day';
  }

  @override
  String get healthBestDay => 'Best day';

  @override
  String get healthBestWeek => 'Best week';

  @override
  String get healthBestMonth => 'Best month';

  @override
  String get healthLongestNight => 'Longest night';

  @override
  String get healthLowest => 'Lowest';

  @override
  String get healthHighest => 'Highest';

  @override
  String get healthDaysOnTarget => 'Days on target';

  @override
  String healthDaysOnTargetValue(String count, String total) {
    return '$count of $total';
  }

  @override
  String get healthWeightChange => 'Change';

  @override
  String get healthBodyFat => 'Body fat';

  @override
  String get healthDays => 'Days';

  @override
  String get healthNights => 'Nights';

  @override
  String get healthEntries => 'Entries';

  @override
  String get healthFasts => 'Fasts';

  @override
  String healthMoreSources(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more sources',
      one: '$count more source',
    );
    return '$_temp0';
  }

  @override
  String get healthSourceManual => 'Entered in Endurain';

  @override
  String healthSourceVia(String origin, String app) {
    return '$origin via $app';
  }

  @override
  String get healthSourceUnnamed => 'Unnamed source';

  @override
  String get healthWeeklyAverages => 'Each point is the average day of a week.';

  @override
  String get healthMonthlyAverages =>
      'Each point is the average day of a month.';

  @override
  String healthLimitedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Your server shows the last $count days of health data.',
      one: 'Your server shows the last $count day of health data.',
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
    return '$metric, $period. Average $average, lowest $lowest, highest $highest.';
  }

  @override
  String healthTrendSummary(String metric) {
    return '$metric, recent trend';
  }

  @override
  String get healthNoRecords => 'No records in this period';

  @override
  String get healthGuestTitle => 'Your health data, in one place';

  @override
  String get healthGuestMessage =>
      'Sign in to an Endurain server to see your sleep, weight, steps and more.';

  @override
  String get healthServerTooOldTitle => 'Update your server';

  @override
  String healthServerTooOldMessage(String version) {
    return 'Your health data shows here once your server is updated. It runs Endurain $version.';
  }

  @override
  String get healthEmptyTitle => 'No health data yet';

  @override
  String get healthLoadFailedTitle => 'Couldn\'t load your health data';

  @override
  String get healthRefreshFailed =>
      'Couldn\'t refresh. These values are from earlier.';

  @override
  String healthAsleepBetween(String start, String end) {
    return 'Asleep, $start to $end';
  }

  @override
  String get healthAsleep => 'Asleep';

  @override
  String healthSleepScore(String score) {
    return 'Score $score';
  }

  @override
  String healthSleepScoreByEndurain(String score) {
    return 'Score $score, worked out by Endurain';
  }

  @override
  String get healthStageAwake => 'Awake';

  @override
  String get healthStageRem => 'REM';

  @override
  String get healthStageLight => 'Light';

  @override
  String get healthStageDeep => 'Deep';

  @override
  String healthAwakeTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '$count time',
    );
    return '$_temp0';
  }

  @override
  String healthStageChart(String start, String end) {
    return 'Sleep stages, $start to $end';
  }

  @override
  String get healthDuringTheNight => 'During the night';

  @override
  String get healthHeartRate => 'Heart rate';

  @override
  String get healthBloodOxygen => 'Blood oxygen';

  @override
  String get healthBreathing => 'Breathing';

  @override
  String get healthHrvRmssd => 'HRV (rMSSD)';

  @override
  String get healthHrvSdnn => 'HRV (SDNN)';

  @override
  String healthLowToHigh(String low, String high) {
    return '$low to $high';
  }

  @override
  String healthLowestValue(String value) {
    return 'Lowest $value';
  }

  @override
  String get healthHrvBalanced => 'Balanced';

  @override
  String get healthHrvUnbalanced => 'Unbalanced';

  @override
  String get healthHrvLow => 'Low';

  @override
  String get healthHrvPoor => 'Poor';

  @override
  String get healthFastInProgress => 'Fast in progress';

  @override
  String healthFastStarted(String time) {
    return 'Started $time';
  }

  @override
  String healthFastReachesTarget(String time) {
    return 'Reaches your target $time';
  }

  @override
  String get healthFastTargetReached => 'Target reached';

  @override
  String get healthFastTotal => 'Fasts';

  @override
  String get healthFastStreak => 'Current streak';

  @override
  String get healthFastLongestStreak => 'Longest streak';

  @override
  String get healthFastAverage => 'Average length';

  @override
  String get healthFastTime => 'Total time';

  @override
  String get healthFastCompletion => 'Completed';

  @override
  String healthDayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '$count day',
    );
    return '$_temp0';
  }

  @override
  String get healthFastOneMealADay => 'One meal a day';

  @override
  String get healthFastCustom => 'Custom';

  @override
  String get healthFastStatusInProgress => 'In progress';

  @override
  String get healthFastStatusCompleted => 'Completed';

  @override
  String get healthFastStatusBroken => 'Broken';

  @override
  String get healthFastStatusCancelled => 'Cancelled';

  @override
  String get healthFastsEmpty => 'No fasts yet';

  @override
  String healthBristolType(String type) {
    return 'Bristol type $type';
  }

  @override
  String get healthStoolBrown => 'Brown';

  @override
  String get healthStoolDarkBrown => 'Dark brown';

  @override
  String get healthStoolLightBrown => 'Light brown';

  @override
  String get healthStoolYellow => 'Yellow';

  @override
  String get healthStoolGreen => 'Green';

  @override
  String get healthStoolBlack => 'Black';

  @override
  String get healthStoolRed => 'Red';

  @override
  String get healthStoolWhite => 'White';

  @override
  String healthWaterOwnNow(String value) {
    return '$value so far';
  }

  @override
  String get healthAddComposition => 'Add body composition';

  @override
  String get healthAddStages => 'Add sleep stages';

  @override
  String get healthEnterTotal => 'Enter a total';

  @override
  String healthFieldUnit(String label, String unit) {
    return '$label ($unit)';
  }

  @override
  String get healthTimeInFuture => 'This is in the future.';

  @override
  String get healthWaterTotal => 'Total for the day';

  @override
  String get healthFastLength => 'Length';

  @override
  String get healthOrderUnsavedTitle => 'Discard the new order?';

  @override
  String get healthOrderUnsavedMessage => 'You have not saved it yet.';

  @override
  String get healthLogTitle => 'What do you want to log?';

  @override
  String get healthLogEntry => 'Log an entry';

  @override
  String healthLogMetric(String metric) {
    return 'Log: $metric';
  }

  @override
  String get healthEditEntry => 'Edit entry';

  @override
  String get healthDeleteEntry => 'Delete entry';

  @override
  String get healthDeleteTitle => 'Delete this entry?';

  @override
  String get healthDeleteMessage =>
      'It is deleted from your server. This cannot be undone.';

  @override
  String healthDeleteImportedMessage(String source) {
    return 'It is deleted from your server, not from $source. This cannot be undone.';
  }

  @override
  String get healthDelete => 'Delete';

  @override
  String get healthDay => 'Day';

  @override
  String get healthWokeUpOn => 'Woke up on';

  @override
  String get healthEmptyMessage =>
      'Log your first entry, or import what your phone already has.';

  @override
  String healthSaveValue(String value) {
    return 'Save $value';
  }

  @override
  String get healthFieldRequired => 'Enter a value.';

  @override
  String healthFieldRange(String lowest, String highest) {
    return 'Enter a value from $lowest to $highest.';
  }

  @override
  String healthOwnEntryNote(String source) {
    return 'This will be saved as your own entry. Endurain then uses it instead of $source, unless you put $source first in the order of your sources.';
  }

  @override
  String healthWaterNow(String value, String source) {
    return '$value so far, from $source';
  }

  @override
  String healthAddAmount(String amount) {
    return '+$amount';
  }

  @override
  String get healthBodyWater => 'Body water';

  @override
  String get healthMuscleMass => 'Muscle mass';

  @override
  String get healthBoneMass => 'Bone mass';

  @override
  String get healthFellAsleep => 'Fell asleep';

  @override
  String get healthWokeUp => 'Woke up';

  @override
  String get healthTimeAsleep => 'Time asleep';

  @override
  String get healthHours => 'Hours';

  @override
  String get healthMinutes => 'Minutes';

  @override
  String get healthSleepTooLong => 'This is longer than the night.';

  @override
  String get healthStagesTooLong =>
      'Deep, light and REM sleep add up to more than the time asleep.';

  @override
  String get healthNotSet => 'Not set';

  @override
  String get healthDateTime => 'Date and time';

  @override
  String get healthStoolType => 'Bristol stool type';

  @override
  String get healthBristol1 => '1. Separate hard lumps';

  @override
  String get healthBristol2 => '2. Lumpy sausage';

  @override
  String get healthBristol3 => '3. Sausage with cracks';

  @override
  String get healthBristol4 => '4. Smooth, soft sausage';

  @override
  String get healthBristol5 => '5. Soft blobs with clear edges';

  @override
  String get healthBristol6 => '6. Mushy, with ragged edges';

  @override
  String get healthBristol7 => '7. Liquid';

  @override
  String get healthStoolColor => 'Color';

  @override
  String get healthNotes => 'Notes';

  @override
  String get healthStartFast => 'Start a fast';

  @override
  String get healthEditFast => 'Edit fast';

  @override
  String get healthFastType => 'Type of fast';

  @override
  String get healthFastStart => 'Start';

  @override
  String get healthFastEnd => 'End';

  @override
  String get healthFastResult => 'Result';

  @override
  String get healthFastEndBeforeStart => 'The end must be after the start.';

  @override
  String get healthCompleteFast => 'Complete fast';

  @override
  String get healthBreakFast => 'End early';

  @override
  String get healthBreakFastTitle => 'End this fast early?';

  @override
  String get healthBreakFastMessage => 'It ends now and is saved as broken.';

  @override
  String get healthCancelFast => 'Cancel fast';

  @override
  String get healthCancelFastTitle => 'Cancel this fast?';

  @override
  String get healthCancelFastMessage =>
      'It ends now and is saved as cancelled.';

  @override
  String get healthKeepFasting => 'Keep fasting';

  @override
  String get healthSetTarget => 'Set target';

  @override
  String healthTargetTitle(String metric) {
    return 'Target: $metric';
  }

  @override
  String get healthTargetPerDay => 'Per day';

  @override
  String get healthTargetHint => 'Leave empty for no target.';

  @override
  String get healthUsed => 'Used';

  @override
  String get healthDaySourcesNote =>
      'Endurain uses the first source in your order that has a value.';

  @override
  String get healthChangeOrder => 'Change the order of sources';

  @override
  String get healthSources => 'Sources';

  @override
  String get healthSourcesSubtitle =>
      'Where your data comes from, and what is used first';

  @override
  String get healthSourcesOrderNote =>
      'When a day has several values, the first source here that has one is used. This applies to past days too.';

  @override
  String get healthSaveOrder => 'Save order';

  @override
  String get healthOrderSaved => 'Order saved.';

  @override
  String get healthYourSources => 'Your sources';

  @override
  String healthSourceSince(String date) {
    return 'Since $date';
  }

  @override
  String get healthRenameSource => 'Rename source';

  @override
  String get healthSourceName => 'Name';

  @override
  String get healthSourceNameHint => 'Leave empty to use the app\'s own name.';

  @override
  String get sensorsTitle => 'Sensors';

  @override
  String get sensorsSettingsSubtitle =>
      'Heart rate monitors and other external sensors';

  @override
  String get sensorsHeartRateSection => 'Heart rate';

  @override
  String get sensorsHeartRateHelp =>
      'Pair a Bluetooth heart rate monitor to see your live heart rate.';

  @override
  String get sensorsBluetoothOff =>
      'Bluetooth is off. Turn it on to connect a sensor.';

  @override
  String get sensorsBluetoothUnauthorized =>
      'Allow Bluetooth access to connect a sensor.';

  @override
  String get sensorsBluetoothUnsupported =>
      'This device doesn\'t support Bluetooth Low Energy.';

  @override
  String get sensorsScan => 'Scan for sensors';

  @override
  String get sensorsScanning => 'Scanning…';

  @override
  String get sensorsStopScan => 'Stop';

  @override
  String get sensorsNoDevices => 'No heart rate sensors found yet.';

  @override
  String get sensorsAvailableSection => 'Available sensors';

  @override
  String get sensorsSavedSection => 'Saved sensor';

  @override
  String get sensorsConnect => 'Connect';

  @override
  String get sensorsConnecting => 'Connecting…';

  @override
  String get sensorsConnected => 'Connected';

  @override
  String get sensorsDisconnect => 'Disconnect';

  @override
  String get sensorsForget => 'Forget';

  @override
  String get sensorsConnectionFailed => 'Couldn\'t connect. Try again.';

  @override
  String get sensorsPermissionRequired =>
      'Bluetooth permission is required to find sensors.';

  @override
  String get sensorsUnknownDevice => 'Unknown sensor';

  @override
  String sensorsBpm(String bpm) {
    return '$bpm bpm';
  }

  @override
  String get sensorsPowerSection => 'Power';

  @override
  String get sensorsPowerHelp =>
      'Pair a Bluetooth power meter to see your live power.';

  @override
  String get sensorsNoPowerDevices => 'No power meters found yet.';

  @override
  String sensorsWatts(String watts) {
    return '$watts W';
  }

  @override
  String get sensorsCadenceSection => 'Cadence';

  @override
  String get sensorsCadenceHelp =>
      'Pair a Bluetooth cadence sensor to see your live cadence.';

  @override
  String get sensorsNoCadenceDevices => 'No cadence sensors found yet.';

  @override
  String sensorsRpm(String rpm) {
    return '$rpm rpm';
  }

  @override
  String get diagnosticsRemoteTitle => 'Remote crash reporting';

  @override
  String get diagnosticsRemoteEnable => 'Send crash reports';

  @override
  String get diagnosticsRemoteEnableSubtitle =>
      'Send crash and error reports to a diagnostics server. This is separate from local diagnostics; you can enable either, both, or neither.';

  @override
  String get diagnosticsRemoteActive => 'Crash reports are being sent';

  @override
  String get diagnosticsRemoteNeedsServer =>
      'Remote crash reporting isn\'t available in this build.';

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
  String get unitsTitle => 'Units';

  @override
  String get unitsSubtitle => 'Distance, speed, elevation, and weight units';

  @override
  String get unitsSystemDefault => 'Follow device region';

  @override
  String get unitsMetric => 'Metric (km, kg)';

  @override
  String get unitsImperial => 'Imperial (mi, lb)';

  @override
  String get errorInsecureRedirectRejected =>
      'The server tried to redirect to an insecure connection. The request was blocked to protect your credentials.';

  @override
  String get errorTooManyRedirects =>
      'The server redirected too many times. Check the server address.';

  @override
  String get audioAnnouncementsTitle => 'Audio Announcements';

  @override
  String get audioAnnouncementsSubtitle =>
      'Voice updates on distance, time, and pace or speed';

  @override
  String get audioAnnouncementsMasterSwitch => 'Announce activity progress';

  @override
  String get audioAnnouncementsMasterSwitchSubtitle =>
      'Speaks your distance, time, and pace or speed during a recording';

  @override
  String get audioAnnouncementsDuckSwitch => 'Lower other audio while speaking';

  @override
  String get audioAnnouncementsDuckSwitchSubtitle =>
      'Temporarily reduces other audio volume during each announcement';

  @override
  String get audioAnnouncementsActivitiesHeader =>
      'Announce during these activities';

  @override
  String get audioAnnouncementsByDistance => 'Distance';

  @override
  String get audioAnnouncementsByTime => 'Time';

  @override
  String audioAnnouncementsIntervalDistance(String value, String unit) {
    return 'Every $value $unit';
  }

  @override
  String audioAnnouncementsIntervalTime(String minutes) {
    return 'Every $minutes min';
  }

  @override
  String get audioAnnouncementsDecreaseInterval => 'Decrease interval';

  @override
  String get audioAnnouncementsIncreaseInterval => 'Increase interval';

  @override
  String get audioAnnouncementsPreview => 'Play sample';

  @override
  String get audioAnnouncementsPreviewUnavailable =>
      'Announcement preview is not available on this device';

  @override
  String get audioAnnouncementsAppliesNextRecording =>
      'Changes apply to your next recording.';

  @override
  String get recordingViewStats => 'Stats';

  @override
  String get activitySplitCurrent => 'Current split';

  @override
  String get activitySplitLast => 'Last split';

  @override
  String get activityLap => 'Lap';

  @override
  String activityLapNumber(int number) {
    return 'Lap $number';
  }

  @override
  String get activityLapLast => 'Last lap';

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
  String get activityLapsHeading => 'Laps';

  @override
  String get recordingScreenSettingsTitle => 'Recording screen';

  @override
  String get recordingScreenSettingsSubtitle =>
      'What a recording shows when it starts';

  @override
  String get recordingScreenSettingsDescription =>
      'Choose the view a new recording starts on. You can switch between the stats and the map at any time; switching does not change this setting.';

  @override
  String get splitSettingsTitle => 'Splits';

  @override
  String get splitSettingsSubtitle => 'How long a split is for each activity';

  @override
  String get splitSettingsDescription =>
      'Splits are shown while you record, and announcements are spoken at the end of each one.';

  @override
  String get favoriteActivitiesSettingsTitle => 'Favorite activities';

  @override
  String get favoriteActivitiesSettingsSubtitle =>
      'The activities listed first';

  @override
  String get favoriteActivitiesSettingsDescription =>
      'These four activities are listed first when you choose an activity, in the app and on your watch. The others are under More activities.';

  @override
  String favoriteActivitiesSlot(int position) {
    return 'Favorite $position';
  }

  @override
  String get audioAnnouncementsSplitNote =>
      'Announcements are spoken at the end of each split. Set the split length in Splits.';

  @override
  String get recordingViewMap => 'Map';

  @override
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  ) {
    return 'Distance $distance. Time $duration. Lap: $lapMetric. Overall: $overallMetric.';
  }

  @override
  String get audioAnnouncementsNoPace => 'No pace';

  @override
  String audioAnnouncementsPacePerKilometer(String value) {
    return '$value per kilometer';
  }

  @override
  String audioAnnouncementsPacePerMile(String value) {
    return '$value per mile';
  }

  @override
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  ) {
    return 'Lap $lap. Time $duration. Distance $distance. $lapMetric.';
  }

  @override
  String get errorHealthDataAppIdentityRequired =>
      'Sign in again to import your health data.';

  @override
  String get errorHealthDataImportFailed =>
      'Couldn\'t import your health data. Please try again.';

  @override
  String get errorHealthDataRefused => 'The server did not accept this value.';

  @override
  String get errorHealthDataSourceLimit =>
      'Your account already has health data from as many apps as the server takes. Data from a new app can\'t be imported.';

  @override
  String get healthDataTitle => 'Daily health data';

  @override
  String get healthDataSettingsSubtitle =>
      'Import steps, sleep, weight and water';

  @override
  String healthDataSetupIntro(String store) {
    return 'Choose what Endurain may read from $store and send to your server. Nothing is sent until you start an import or turn on automatic import.';
  }

  @override
  String get healthDataTotalPerDay => 'Total per day';

  @override
  String get healthDataSleepAndRecovery => 'Sleep and recovery';

  @override
  String get healthDataSleepDescription =>
      'Stages, heart rate, resting heart rate, HRV, blood oxygen, breathing and skin temperature of the night';

  @override
  String get healthDataWeightDescription => 'With body fat, when measured';

  @override
  String get healthDataWeightDescriptionAndroid =>
      'With body fat and body water, when measured';

  @override
  String get healthDataHowFarBack => 'How far back';

  @override
  String get healthDataRange90Days => 'Last 90 days';

  @override
  String healthDataSentTo(String server, String store) {
    return 'Sent to $server. Endurain never changes your $store data here.';
  }

  @override
  String get healthDataContinue => 'Continue';

  @override
  String get healthDataAutoSubtitle =>
      'When the app opens and, if allowed, in the background';

  @override
  String get healthDataWhatToImport => 'What to import';

  @override
  String get healthDataNothingSelected => 'Nothing selected';

  @override
  String healthDataCountStepDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Days of steps',
      one: 'Day of steps',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountNights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nights of sleep',
      one: 'Night of sleep',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWeights(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Weight readings',
      one: 'Weight reading',
    );
    return '$_temp0';
  }

  @override
  String healthDataCountWaterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Days of water',
      one: 'Day of water',
    );
    return '$_temp0';
  }

  @override
  String get healthDataNotImported => 'Not imported yet';

  @override
  String healthDataStepsValue(int steps, String formatted) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$formatted steps',
      one: '$formatted step',
    );
    return '$_temp0';
  }

  @override
  String healthDataSleepValue(String duration) {
    return '$duration sleep';
  }

  @override
  String healthDataWaterValue(String volume) {
    return '$volume water';
  }

  @override
  String get healthDataImport => 'Import';

  @override
  String healthDataImportFrom(String store) {
    return 'Import from $store';
  }

  @override
  String healthDataImportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count days',
      one: 'Import $count day',
    );
    return '$_temp0';
  }

  @override
  String healthDataImporting(int done, int total) {
    return 'Importing: $done of $total days';
  }

  @override
  String get healthDataStop => 'Stop';

  @override
  String get healthDataStopping => 'Stopping…';

  @override
  String get healthDataUpToDate => 'Up to date';

  @override
  String healthDataLastImport(String dateTime) {
    return 'Last import: $dateTime';
  }

  @override
  String get healthDataNotFinished => 'The last import did not finish';

  @override
  String get healthDataNoneFound => 'No health data found in these days.';

  @override
  String get healthDataAccessMayBeOffIos =>
      'Endurain\'s access may be off. iOS doesn\'t tell apps when it is.';

  @override
  String get healthDataHowToChangeIos =>
      'Open the Health app, tap your profile picture, then Apps and Services, and select Endurain. Turn on the data you want to import.';

  @override
  String healthDataNotAllowed(String kinds) {
    return 'Not allowed in Health Connect: $kinds';
  }

  @override
  String get healthDataHistoryLimitAndroid =>
      'Health Connect only shares older days if you allow \"Access past data\".';

  @override
  String get healthDataHistoryLimitIos =>
      'Older days aren\'t shown because Endurain may read only your recent Health history. To import them, open the Health app, tap your profile picture, then Apps and Services, select Endurain and let it read all your history.';

  @override
  String healthDataServerLimit(String date) {
    return 'Your server takes health data from $date on.';
  }

  @override
  String healthDataReadSoFar(String date) {
    return 'Days since $date. Import covers the whole range.';
  }

  @override
  String get healthDataImportedEmpty => 'Nothing imported yet.';

  @override
  String get healthDataInstallDescription =>
      'Importing health data needs Health Connect. Install or update it to continue.';

  @override
  String get healthDataSignInTitle => 'Sign in again to import';

  @override
  String get healthDataSignInMessage =>
      'Your server needs to know which app sends this data. You signed in before Endurain told it.';

  @override
  String get healthDataSignInKeepsData =>
      'Your recordings and settings stay on this phone.';

  @override
  String get healthDataSignInButton => 'Sign in again';

  @override
  String healthDataFromTo(String from, String to) {
    return '$from to $to';
  }

  @override
  String get healthDataSkinTemperatureChange => 'Skin temperature change';
}
