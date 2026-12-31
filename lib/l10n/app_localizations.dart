import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_bg.dart';
import 'app_localizations_ca.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_et.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_gl.dart';
import 'app_localizations_hr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_it.dart';
import 'app_localizations_lt.dart';
import 'app_localizations_lv.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sl.dart';
import 'app_localizations_sr.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
    Locale('bg'),
    Locale('ca'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('el'),
    Locale('es'),
    Locale('et'),
    Locale('fi'),
    Locale('fr'),
    Locale('gl'),
    Locale('hr'),
    Locale('hu'),
    Locale('it'),
    Locale('lt'),
    Locale('lv'),
    Locale('nb'),
    Locale('nl'),
    Locale('pl'),
    Locale('ro'),
    Locale('sk'),
    Locale('sl'),
    Locale('sr'),
    Locale('sv'),
    Locale('tr'),
    Locale('uk'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// Generic error title - Used in: dialog_utils.dart
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// OK button label - Used in: dialog_utils.dart
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// Cancel button label - Used in: dialog_utils.dart, server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Save button label - Used in: server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Back button label - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Validation message for required fields - Used in: validators.dart
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get requiredField;

  /// Validation message for invalid URL - Used in: validators.dart
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL'**
  String get invalidUrl;

  /// Generic activity upload error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not upload activity'**
  String get errorActivityUploadFailed;

  /// Activity upload error with safe status details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not upload activity: {details}'**
  String errorActivityUploadFailedWithDetails(String details);

  /// Upload failed because the file format is unsupported - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The file format isn\'t supported'**
  String get errorActivityIngestionUnsupportedFormat;

  /// Upload failed because the file is corrupt or unreadable - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The file is corrupt or couldn\'t be read'**
  String get errorActivityIngestionInvalidFile;

  /// Upload failed because the file contains no activities - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'No activities were found in the file'**
  String get errorActivityIngestionNoActivitiesFound;

  /// Upload failed because the server could not import the activity - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while importing the activity. Try again.'**
  String get errorActivityIngestionProcessingFailed;

  /// Upload failed because the activity provider is unavailable - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The activity provider is unavailable right now. Try again later.'**
  String get errorActivityIngestionProviderUnavailable;

  /// Activity upload blocked because endpoint and multipart field are not configured - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Activity upload is not configured yet'**
  String get errorActivityUploadNotConfigured;

  /// Activity GPX temporary file cleanup error without exposing file paths - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not delete the temporary activity file'**
  String get errorActivityGpxCleanupFailed;

  /// Activity GPX temporary file write error without exposing file paths - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the activity upload file'**
  String get errorActivityGpxFileWriteFailed;

  /// Local activity record not found error without exposing storage details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not find this local activity'**
  String get errorActivityLocalActivityNotFound;

  /// Local activity delete error without exposing file paths - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not delete the local activity'**
  String get errorActivityLocalDeleteFailed;

  /// Shown when logout succeeded but some local data could not be deleted - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Logged out, but some local data could not be deleted'**
  String get errorLocalDataDeleteFailed;

  /// Shown when local data cannot be deleted because a recording is in progress; the user stays logged in - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Finish or discard the current recording before deleting local data'**
  String get errorLocalDataDeleteRecordingInProgress;

  /// Shown when the app finds local data a newer app version saved, after the user went back to an older version - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This data was saved by a newer version of Endurain. Update the app to open it.'**
  String get errorLocalDataFromNewerAppVersion;

  /// Shown when the server is already deleting the account - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This account is already being deleted'**
  String get errorAccountDeletionAlreadyPending;

  /// Shown when the account deletion failed for an unexpected reason or the server could not be reached - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The account could not be deleted. Try again'**
  String get errorAccountDeletionFailed;

  /// Shown when the server refuses to delete its only administrator - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'You are this server\'s only administrator. Make another user an administrator before deleting your account'**
  String get errorAccountDeletionLastAdministrator;

  /// Shown when the delete-account screen cannot read what the deletion needs - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not load your account details. Try again'**
  String get errorAccountDeletionLoadFailed;

  /// Shown when the password or MFA code confirming the account deletion is refused - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The password or code is incorrect'**
  String get errorAccountDeletionStepUpFailed;

  /// Local activity file missing error without exposing file paths - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The local activity file is not available'**
  String get errorActivityLocalGpxMissing;

  /// Local activity load error without exposing file paths - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not load local activities'**
  String get errorActivityLocalLoadFailed;

  /// Local activity metadata validation error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not save this activity'**
  String get errorActivityLocalRecordInvalid;

  /// Local activity save error without exposing file paths - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not save the activity locally'**
  String get errorActivityLocalSaveFailed;

  /// Generic sign-in provider loading error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not load sign-in providers'**
  String get errorFetchProvidersFailed;

  /// Sign-in provider loading error with server details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not load sign-in providers: {details}'**
  String errorFetchProvidersFailedWithDetails(String details);

  /// Generic server settings loading error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not load server settings'**
  String get errorFetchServerSettingsFailed;

  /// Server settings loading error with server details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not load server settings: {details}'**
  String errorFetchServerSettingsFailedWithDetails(String details);

  /// Health workout activity file conversion error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not convert the workout to an activity file'**
  String get errorHealthGpxBuildFailed;

  /// Generic health workout import error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not import workout'**
  String get errorHealthImportFailed;

  /// Health workout import error with details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not import workout: {details}'**
  String errorHealthImportFailedWithDetails(String details);

  /// Health authorization denied error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Health data access was denied'**
  String get errorHealthPermissionDenied;

  /// Health platform missing or unsupported error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Health data is not available on this device'**
  String get errorHealthUnavailable;

  /// Health data read error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not read health data'**
  String get errorHealthReadFailed;

  /// Error when the user's health records on the server could not be read - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your health data. Please try again.'**
  String get errorHealthRecordsLoadFailed;

  /// Error when a change to the user's health records on the server was refused - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save your change. Please try again.'**
  String get errorHealthRecordsSaveFailed;

  /// Error when another device changed an entry, a target or the order of the sources first - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This was changed somewhere else in the meantime. Check it and save again.'**
  String get errorHealthEntryChanged;

  /// Error when the user adds a second entry of their own to a day - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'You already have an entry of your own for this day. Save again to change it.'**
  String get errorHealthEntryExists;

  /// Error when the server refuses the values of a health entry - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The server did not accept these values. Check them and try again.'**
  String get errorHealthEntryInvalid;

  /// Error when a fast cannot be saved because of another one - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This fast overlaps another one, or another fast is still in progress.'**
  String get errorHealthFastOverlaps;

  /// Health save error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not save the workout to health'**
  String get errorHealthSaveFailed;

  /// Generic login error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not sign in'**
  String get errorLoginError;

  /// Login error with technical details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not sign in: {details}'**
  String errorLoginErrorWithDetails(String details);

  /// Generic login failure - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed'**
  String get errorLoginFailed;

  /// Login failure with server details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed: {details}'**
  String errorLoginFailedWithDetails(String details);

  /// Generic MFA verification error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not verify MFA code'**
  String get errorMfaVerificationError;

  /// MFA verification error with technical details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not verify MFA code: {details}'**
  String errorMfaVerificationErrorWithDetails(String details);

  /// Generic MFA verification failure - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'MFA verification failed'**
  String get errorMfaVerificationFailed;

  /// MFA verification failure with server details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'MFA verification failed: {details}'**
  String errorMfaVerificationFailedWithDetails(String details);

  /// Error when auth succeeds without session ID - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'No session ID was received from the server'**
  String get errorNoSessionIdReceived;

  /// Error when the MFA step has no pending login username - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Your sign-in session was lost. Please sign in again.'**
  String get errorMfaSessionMissing;

  /// Generic error when the SSO deep-link callback reports a failure - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Single sign-on could not be completed. Please try again.'**
  String get errorSsoCallbackFailed;

  /// Error when an authenticated request has no token - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'You are not signed in'**
  String get errorNotAuthenticated;

  /// Recoverable PKCE error asking user to restart login - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The sign-in verifier was not found. Please start sign-in again.'**
  String get errorPkceVerifierMissingRestartLogin;

  /// Error when no server URL is configured - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Server URL is not configured'**
  String get errorServerUrlNotConfigured;

  /// Error when an http:// URL is used for an origin that requires HTTPS (the Endurain Cloud origin) - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This server requires a secure (HTTPS) connection'**
  String get errorInsecureTransportNotAllowed;

  /// Error when token refresh fails - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Your session expired. Please sign in again.'**
  String get errorSessionExpired;

  /// Generic SSO token exchange error - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not complete SSO sign-in'**
  String get errorSsoTokenExchangeError;

  /// SSO token exchange error with technical details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not complete SSO sign-in: {details}'**
  String errorSsoTokenExchangeErrorWithDetails(String details);

  /// Generic token exchange failure - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Token exchange failed'**
  String get errorTokenExchangeFailed;

  /// Token exchange failure with server details - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Token exchange failed: {details}'**
  String errorTokenExchangeFailedWithDetails(String details);

  /// Error shown when an API request or upload exceeds the time limit - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Check your connection and try again.'**
  String get errorRequestTimeout;

  /// Error shown when the server cannot be reached or the connection to it fails - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and the server address'**
  String get errorNetworkUnavailable;

  /// Error shown when the TLS handshake with the server fails (an untrusted, expired or mismatched certificate, a wrong device clock, or a network that intercepts the connection) - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not connect securely to the server. Check that its certificate is valid and trusted by this device, and that the device\'s date and time are correct.'**
  String get errorSecureConnectionFailed;

  /// Shown when the server refuses requests while it upgrades its stored data to a new release - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The server is being upgraded. Try again later.'**
  String get errorServerUpgradeInProgress;

  /// Shown when the server runs an Endurain release older than the app supports; minimumVersion is the oldest supported release - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This server runs an older version of Endurain. The app needs Endurain {minimumVersion} or newer.'**
  String errorServerVersionUnsupported(String minimumVersion);

  /// Error shown when the platform keychain or secure storage fails to delete - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Unable to delete from secure storage. Your device storage may be unavailable.'**
  String get errorSecureStorageDeleteFailed;

  /// Error shown when the platform keychain or secure storage fails to read (distinct from a missing key) - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Unable to read from secure storage. Your device storage may be unavailable.'**
  String get errorSecureStorageReadFailed;

  /// Error shown when the platform keychain or secure storage fails to write - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Unable to write to secure storage. Your device storage may be unavailable.'**
  String get errorSecureStorageWriteFailed;

  /// Error shown when a choice in the settings could not be stored on the device, so the previous one still applies - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not save this setting'**
  String get errorSettingSaveFailed;

  /// Error for unsupported API response shape - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The server returned an unexpected response'**
  String get errorUnexpectedResponseFormat;

  /// Error for unsupported HTTP method - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Unsupported HTTP method'**
  String get errorUnsupportedHttpMethod;

  /// Unsupported HTTP method error with method name - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Unsupported HTTP method: {details}'**
  String errorUnsupportedHttpMethodWithDetails(String details);

  /// Error when the server refuses a sign-up or a verification-email resend - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not create the account'**
  String get errorSignUpFailed;

  /// Same error with the server's reason - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not create the account: {details}'**
  String errorSignUpFailedWithDetails(String details);

  /// Error when the server refuses to send a sign-up's verification email again; the account already exists - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the verification email again. Try again later.'**
  String get errorSignUpResendFailed;

  /// Sign-up error when another account has the username - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'That username is already taken'**
  String get errorSignUpUsernameTaken;

  /// Sign-up error when the server has sign-up turned off - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This server doesn\'t accept new accounts'**
  String get errorSignUpDisabled;

  /// Error when the server answers a sign-up with a next step the app does not know - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This server answered the sign-up with a step this version of the app doesn\'t support. Update the app and try again.'**
  String get errorSignUpStepUnsupported;

  /// Password sign-in error for a wrong username or password, which the server also answers for an account awaiting email verification or approval - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Username or password is incorrect. If you signed up recently, your account may still be waiting for email verification or administrator approval.'**
  String get errorLoginInvalidCredentials;

  /// Title for login screen
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get loginTitle;

  /// Login button label
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// Logout button label - Used in: settings_screen.dart, server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// Logout confirmation dialog title - Used in: dialog_utils.dart (via server_settings_screen)
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutConfirmTitle;

  /// Logout confirmation dialog message - Used in: server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmMessage;

  /// Title of the dialog after sign-in that asks whether activities saved before the server upgraded its account ids belong to the signed-in account - Used in: legacy_profile_adoption_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Activities from before the server update'**
  String get legacyDataTitle;

  /// Body of that dialog after a password sign-in, naming the username that signed in - Used in: legacy_profile_adoption_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'This device has activities saved for an account on this server from before the server was updated. Are they yours, {username}? If they are, any still waiting will be uploaded to your account.'**
  String legacyDataMessageWithUsername(String username);

  /// Body of that dialog after an SSO sign-in, when no username is known - Used in: legacy_profile_adoption_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'This device has activities saved for an account on this server from before the server was updated. Do they belong to the account you just signed in to? If they do, any still waiting will be uploaded to it.'**
  String get legacyDataMessage;

  /// Button that keeps the activities with the signed-in account - Used in: legacy_profile_adoption_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'They\'re mine'**
  String get legacyDataConfirm;

  /// Button that says the activities belong to someone else - Used in: legacy_profile_adoption_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Not mine'**
  String get legacyDataDecline;

  /// Upload error when the server already has the maximum number of open uploads for the user; retried later - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The server has too many of your uploads in progress. The app will try again later.'**
  String get errorActivityUploadLimit;

  /// Error when the new password chosen at sign-in is refused - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not change the password'**
  String get errorPasswordChangeFailed;

  /// Same error with the server reason - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Could not change the password: {details}'**
  String errorPasswordChangeFailedWithDetails(String details);

  /// Error when the server asks for a sign-in step the app does not know - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This server asked for a sign-in step this version of the app doesn\'t support. Update the app and try again.'**
  String get errorSignInStepUnsupported;

  /// SSO failure: the identity provider shared no email address - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Your identity provider did not share an email address, which is needed to create your account.'**
  String get errorSsoEmailMissing;

  /// SSO failure: the identity provider has not verified the email address - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Your identity provider has not verified your email address. Verify it there, then try again.'**
  String get errorSsoEmailUnverified;

  /// SSO failure: no matching account and the server does not create one - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'No account matches this sign-in, and this server does not create accounts automatically. Ask your administrator.'**
  String get errorSsoAutoCreateDisabled;

  /// SSO failure: an account has the email but the provider does not link by email - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'An account already uses this email address, but this provider cannot sign in to it. Sign in another way, or ask your administrator.'**
  String get errorSsoLinkByEmailDisabled;

  /// SSO failure: the account awaits administrator approval - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Your account is waiting for an administrator\'s approval.'**
  String get errorSsoApprovalPending;

  /// SSO failure: the account is deactivated - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This account is disabled. Contact your administrator.'**
  String get errorSsoAccountDisabled;

  /// Error before SSO when the server does not list the app callback address; keep the address and variable name verbatim - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This server does not allow single sign-on from this app. Ask your administrator to add com.endurain.endurain:/auth/sso/callback to ALLOWED_REDIRECT_URIS.'**
  String get errorSsoRedirectNotAllowed;

  /// Upload error when the administrator requires two-step verification and the account has none - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Your administrator requires two-step verification. Set it up in the Endurain web app, then try again.'**
  String get errorActivityMfaEnrolmentRequired;

  /// Upload error when the server refuses the file as too large - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The activity file is too large for this server'**
  String get errorActivityFileTooLarge;

  /// Upload error when the server refuses the file type - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'This server doesn\'t accept this kind of activity file'**
  String get errorActivityUnsupportedFileType;

  /// Error when the server rate-limits sign-in attempts - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment and try again.'**
  String get errorTooManyRequests;

  /// Title of the sign-in step that asks for a new password - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Choose a new password'**
  String get passwordChangeTitle;

  /// Explanation on the new-password sign-in step - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'An administrator set your password. Choose a new one to finish signing in.'**
  String get passwordChangeMessage;

  /// Label of the new password field - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// Label of the field that repeats the new password - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Confirm new password'**
  String get confirmNewPassword;

  /// Validation error when the two new passwords differ - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'The passwords don\'t match'**
  String get passwordsDoNotMatch;

  /// Button that submits the new password - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// Warning shown when server logout fails but local logout succeeds - Used in: server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Could not logout from server, but logged out locally'**
  String get logoutServerFailedWarning;

  /// Label of the button and title of the dialog that log out and delete the data stored on the device - Used in: server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Logout and delete local data'**
  String get logoutAndDeleteLocalData;

  /// Confirmation message before logging out and deleting the local data - Used in: server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Activities, routes, health imports and watch sessions stored on this device will be deleted, including activities not uploaded yet. This cannot be undone.'**
  String get logoutAndDeleteLocalDataConfirmMessage;

  /// Entry, screen title, button and confirm action that delete the signed-in account on the server - Used in: server_settings_screen.dart, delete_account_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// Explanation at the top of the delete-account screen - Used in: delete_account_screen.dart
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your Endurain account and everything the server keeps for it: activities, health data, gear and settings. The activities and health imports stored on this device are deleted too.'**
  String get deleteAccountWarning;

  /// Shown instead of the password form for an account without a password (single sign-on only); “Logout and delete local data” is the label of that entry - Used in: delete_account_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Your account signs in through an identity provider, so the deletion is confirmed with a new sign-in in the Endurain web app. Open the web app and delete the account in its security settings. Then use “Logout and delete local data” here to remove what this device keeps.'**
  String get deleteAccountInWebApp;

  /// Button that opens the server's web app in the browser to delete an account without a password - Used in: delete_account_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Open the web app'**
  String get deleteAccountOpenWebApp;

  /// Title of the confirmation dialog before deleting the account - Used in: delete_account_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountConfirmTitle;

  /// Message of the confirmation dialog before deleting the account - Used in: delete_account_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Your account and all of its data will be deleted permanently. This cannot be undone.'**
  String get deleteAccountConfirmMessage;

  /// Shown once the server accepted the account deletion - Used in: delete_account_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get deleteAccountDone;

  /// Error shown when SSO system browser launch fails - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Could not open SSO sign-in in the system browser'**
  String get ssoBrowserLaunchFailed;

  /// SSO provider button label - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Sign in with {provider}'**
  String ssoSignInWith(String provider);

  /// Divider text between SSO and traditional login - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get ssoOrDivider;

  /// Next button label for multi-step flows - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// Username field label - Used in: login_screen.dart, server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// Username field hint text
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get usernameHint;

  /// Password field label - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Password field hint text
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// Show/hide password toggle label
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// MFA screen title
  ///
  /// In en, this message translates to:
  /// **'Two-Factor Authentication'**
  String get mfaTitle;

  /// MFA code field label
  ///
  /// In en, this message translates to:
  /// **'MFA code'**
  String get mfaCode;

  /// MFA code field hint text
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit code'**
  String get mfaCodeHint;

  /// MFA code validation error message
  ///
  /// In en, this message translates to:
  /// **'Please enter MFA code'**
  String get mfaCodeRequired;

  /// MFA backup code field label
  ///
  /// In en, this message translates to:
  /// **'Backup code'**
  String get mfaBackupCode;

  /// Helper text under the MFA backup code field
  ///
  /// In en, this message translates to:
  /// **'Enter one of your 8-character backup codes'**
  String get mfaBackupCodeHint;

  /// Button that switches the MFA step to a backup code
  ///
  /// In en, this message translates to:
  /// **'Use a backup code'**
  String get mfaUseBackupCode;

  /// Button that switches the MFA step back to an authenticator app code
  ///
  /// In en, this message translates to:
  /// **'Use an authenticator code'**
  String get mfaUseAuthenticatorCode;

  /// MFA verification button label
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// Button under the login button that opens the sign-up form - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Sign up'**
  String get signUpLink;

  /// Title of the sign-up screen and its submit button - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUpCreateAccount;

  /// Label of the new account's full name field - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get signUpName;

  /// Label of the new account's email address field - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get signUpEmail;

  /// Label of the field that repeats the new account's password - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get signUpConfirmPassword;

  /// Shown instead of the password fields when the server has the password chosen from the verification email - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'You\'ll choose your password from the link we email you.'**
  String get signUpPasswordFromEmail;

  /// Validation error for a username with characters the server refuses - Used in: validators.dart
  ///
  /// In en, this message translates to:
  /// **'Use only the letters a–z without accents, numbers, dots, hyphens and underscores'**
  String get signUpInvalidUsername;

  /// Validation error for a malformed email address - Used in: validators.dart
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get signUpInvalidEmail;

  /// Validation error for a new password shorter than the server's minimum - Used in: validators.dart
  ///
  /// In en, this message translates to:
  /// **'Use at least {min} characters'**
  String signUpPasswordTooShort(int min);

  /// Shown after signing up when a verification email was sent - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Check your email. Open the link we sent to {email} to verify your address and choose your password.'**
  String signUpCheckEmail(String email);

  /// Shown after signing up when an administrator must approve the account - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Your account was created. An administrator must approve it before you can sign in.'**
  String get signUpAwaitApproval;

  /// Shown after signing up when the account can sign in straight away - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Your account was created. You can sign in now.'**
  String get signUpReady;

  /// Button that returns from the finished sign-up to the login screen - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Back to login'**
  String get signUpBackToLogin;

  /// Button that sends the sign-up's verification email again - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Resend verification email'**
  String get signUpResendVerification;

  /// Shown after asking for the verification email again; the server does not say whether the address awaits verification - Used in: sign_up_screen.dart
  ///
  /// In en, this message translates to:
  /// **'If this address is waiting for verification, a new email is on its way.'**
  String get signUpResendSent;

  /// Discard activity button label - Used in: activity_stop_confirmation_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get activityDiscard;

  /// Discard activity confirmation message - Used in: activity_stop_confirmation_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'This will delete the recorded points for this activity.'**
  String get activityDiscardConfirmMessage;

  /// Discard activity confirmation dialog title - Used in: activity_stop_confirmation_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Discard activity?'**
  String get activityDiscardConfirmTitle;

  /// Recording error shown when location permission is denied - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Location permission is required to record an activity.'**
  String get activityLocationPermissionDenied;

  /// Recording error shown when location permission is permanently denied - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Location permission is blocked. Open settings to allow location access.'**
  String get activityLocationPermissionDeniedForever;

  /// Recording error shown when location access is approximate only - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Recording needs precise location. Open settings to allow precise location.'**
  String get activityLocationPrecisionRequired;

  /// Recording error shown when device location services are disabled - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled.'**
  String get activityLocationServiceDisabled;

  /// Recording error shown when GPS stream fails - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Location updates stopped unexpectedly.'**
  String get activityLocationStreamFailed;

  /// Recording error shown when GPX generation fails after stopping - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Could not create the activity GPX file.'**
  String get activityGpxGenerationFailed;

  /// Recording error shown when retained local activity storage fails - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Could not save this activity on this device.'**
  String get activityLocalSaveFailed;

  /// Button label to open app settings for location permission - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get activityOpenSettings;

  /// Pause recording button label and tooltip - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get activityPause;

  /// Recording error shown when stopping without GPS points - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'No GPS points were recorded.'**
  String get activityRecordingEmpty;

  /// Fallback recording error message - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Recording failed.'**
  String get activityRecordingFailed;

  /// Resume recording button label and tooltip - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get activityResume;

  /// Retry activity upload button label - Used in: activity_upload_status_panel.dart, activity_history_screen.dart, activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Retry upload'**
  String get activityRetryUpload;

  /// Non-destructive completion action after an activity is retained locally - Used in: activity_upload_status_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get activityDone;

  /// Action to open local activity history - Used in: activity_upload_status_panel.dart
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get activityViewHistory;

  /// Destructive action for deleting a retained local activity and its file - Used in: activity_upload_status_panel.dart, map_screen.dart, activity_history_screen.dart, activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Delete local copy'**
  String get activityDeleteLocal;

  /// Action that opens the OS share sheet with the activity file. Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Share activity file'**
  String get activityExportFile;

  /// Subject line used when sharing an activity file. Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Endurain activity'**
  String get activityExportFileSubject;

  /// Confirmation dialog title for deleting a retained local activity - Used in: map_screen.dart, activity_history_screen.dart, activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Delete local activity?'**
  String get activityDeleteLocalConfirmTitle;

  /// Confirmation dialog message for deleting a retained local activity - Used in: activity_history_screen.dart, activity_details_screen.dart, activity_recording_overlay.dart
  ///
  /// In en, this message translates to:
  /// **'This removes the local activity record and activity file from this device.'**
  String get activityDeleteLocalConfirmMessage;

  /// Start recording button label and tooltip - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get activityStart;

  /// Title of the persistent notification shown while tracking continues in the background - Used in: map_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Recording activity'**
  String get activityTrackingNotificationTitle;

  /// Body of the persistent notification shown while tracking continues in the background - Used in: map_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Endurain is tracking your location to record this activity.'**
  String get activityTrackingNotificationText;

  /// Recording stats distance label - Used in: activity_stats_display.dart
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get activityStatDistance;

  /// Recording stats duration label - Used in: activity_stats_display.dart
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get activityStatDuration;

  /// Elapsed time label, pauses included, shown when it differs from the moving time - Used in: activity_completion_summary.dart, activity_details_summary.dart
  ///
  /// In en, this message translates to:
  /// **'Elapsed time'**
  String get activityStatElapsedTime;

  /// Recording stats speed label - Used in: activity_stats_display.dart
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get activityStatSpeed;

  /// Recording stats pace label for runs - Used in: activity_stats_display.dart
  ///
  /// In en, this message translates to:
  /// **'Pace'**
  String get activityStatPace;

  /// Post-recording summary maximum speed label - Used in: activity_completion_summary.dart
  ///
  /// In en, this message translates to:
  /// **'Max speed'**
  String get activityStatMaxSpeed;

  /// Post-recording summary total ascent label - Used in: activity_completion_summary.dart
  ///
  /// In en, this message translates to:
  /// **'Elevation gain'**
  String get activityStatElevationGain;

  /// Recording stats current heart rate label - Used in: activity_stats_display.dart
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get activityStatHeartRate;

  /// Post-recording summary average heart rate label - Used in: activity_completion_summary.dart
  ///
  /// In en, this message translates to:
  /// **'Avg heart rate'**
  String get activityStatAvgHeartRate;

  /// Recording stats current power label - Used in: activity_stats_display.dart
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get activityStatPower;

  /// Post-recording summary average power label - Used in: activity_completion_summary.dart
  ///
  /// In en, this message translates to:
  /// **'Avg power'**
  String get activityStatAvgPower;

  /// Recording stats current cadence label - Used in: activity_stats_display.dart
  ///
  /// In en, this message translates to:
  /// **'Cadence'**
  String get activityStatCadence;

  /// Post-recording summary average cadence label - Used in: activity_completion_summary.dart
  ///
  /// In en, this message translates to:
  /// **'Avg cadence'**
  String get activityStatAvgCadence;

  /// Stop recording button label and tooltip - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get activityStop;

  /// Stop and keep activity button label - Used in: activity_stop_confirmation_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Stop and save'**
  String get activityStopAndSave;

  /// Stop activity confirmation message - Used in: activity_stop_confirmation_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Choose whether to keep this recording or discard it.'**
  String get activityStopConfirmMessage;

  /// Stop activity confirmation dialog title - Used in: activity_stop_confirmation_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'End activity?'**
  String get activityStopConfirmTitle;

  /// Disabled stop button label while a recording is stopping - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Stopping'**
  String get activityStopping;

  /// Activity type label for hiking - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Hike'**
  String get activityTypeHike;

  /// Dropdown label for selecting the activity type before recording - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Activity type'**
  String get activityTypeLabel;

  /// Activity type label for uncategorized activities - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get activityTypeOther;

  /// Activity type label for cycling - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Ride'**
  String get activityTypeRide;

  /// Activity type label for running - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get activityTypeRun;

  /// Activity type label for walking - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Walk'**
  String get activityTypeWalk;

  /// Activity type label for trail running - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Trail run'**
  String get activityTypeTrailRun;

  /// Activity type label for running on a track - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Track run'**
  String get activityTypeTrackRun;

  /// Activity type label for gravel cycling - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Gravel ride'**
  String get activityTypeGravelRide;

  /// Activity type label for mountain biking - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Mountain bike ride'**
  String get activityTypeMtbRide;

  /// Activity type label for commuting by bike - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Commuting ride'**
  String get activityTypeCommutingRide;

  /// Activity type label for electric bike rides - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'E-bike ride'**
  String get activityTypeEbikeRide;

  /// Activity type label for electric mountain bike rides - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'E-mountain bike ride'**
  String get activityTypeEbikeMountainRide;

  /// Activity type label for snowshoeing - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Snowshoeing'**
  String get activityTypeSnowShoeing;

  /// Activity type label for sailing - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Sailing'**
  String get activityTypeSailing;

  /// Activity type label for rowing - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Rowing'**
  String get activityTypeRowing;

  /// Activity type label for kayaking - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Kayaking'**
  String get activityTypeKayaking;

  /// Activity type label for stand-up paddling - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Stand-up paddling'**
  String get activityTypeStandUpPaddling;

  /// Activity type label for surfing - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Surfing'**
  String get activityTypeSurf;

  /// Activity type label for windsurfing - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Windsurfing'**
  String get activityTypeWindsurf;

  /// Activity type label for open water swimming - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Open water swim'**
  String get activityTypeOpenWaterSwimming;

  /// Activity type label for alpine skiing - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Alpine skiing'**
  String get activityTypeAlpineSki;

  /// Activity type label for cross-country skiing - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Cross-country skiing'**
  String get activityTypeNordicSki;

  /// Activity type label for snowboarding - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Snowboarding'**
  String get activityTypeSnowboard;

  /// Activity type label for ice skating - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Ice skating'**
  String get activityTypeIceSkate;

  /// Activity type label for inline skating - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Inline skating'**
  String get activityTypeInlineSkating;

  /// Activity type picker section title for running types - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get activityTypeGroupRunning;

  /// Activity type picker section title for cycling types - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Cycling'**
  String get activityTypeGroupCycling;

  /// Activity type picker section title for walking and hiking types - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Walking & hiking'**
  String get activityTypeGroupWalking;

  /// Activity type picker section title for water sport types - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Water sports'**
  String get activityTypeGroupWater;

  /// Activity type picker section title for winter sport types - Used in: activity_type_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Winter sports'**
  String get activityTypeGroupWinter;

  /// Entry of the activity type picker that opens the list of every activity type - Used in: activity_type_picker.dart, favorite_activity_types_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'More activities'**
  String get activityTypeMore;

  /// Activity upload failed status label - Used in: activity_upload_status_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Upload failed'**
  String get activityUploadFailed;

  /// Activity upload status shown when the server upload succeeded but temporary activity file cleanup failed - Used in: activity_upload_status_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Uploaded, but cleanup failed'**
  String get activityUploadCleanupFailed;

  /// Activity upload pending status label - Used in: activity_upload_status_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Ready to upload'**
  String get activityUploadReady;

  /// Activity upload status when the activity is saved locally and will upload after the user signs in - Used in: activity_upload_status_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Saved on this device. It will upload after you sign in.'**
  String get activityUploadAwaitingSignIn;

  /// Activity uploaded status label - Used in: activity_upload_status_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get activityUploaded;

  /// Activity uploading status label - Used in: activity_upload_status_panel.dart
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get activityUploading;

  /// Local activity upload status label - Used in: activity_history_screen.dart, activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get activityUploadStatusPending;

  /// Local activity uploaded status label - Used in: activity_history_screen.dart, activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get activityUploadStatusUploaded;

  /// Local activity failed upload status label - Used in: activity_history_screen.dart, activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get activityUploadStatusFailed;

  /// Local activity history screen title and settings navigation label - Used in: activity_history_screen.dart, settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Activity history'**
  String get activityHistoryTitle;

  /// Settings subtitle for local activity history - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Completed activities saved on this device'**
  String get activityHistorySettingsSubtitle;

  /// Switch label for local uploaded activity file retention - Used in: activity_history_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Keep uploaded activity files'**
  String get activityRetainUploadedFiles;

  /// Switch subtitle explaining private local activity file retention - Used in: activity_history_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Stores completed activity files in private app storage after upload.'**
  String get activityRetainUploadedFilesSubtitle;

  /// Auto-pause settings screen title and settings navigation label - Used in: auto_pause_settings_screen.dart, settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Auto-pause'**
  String get activityAutoPauseTitle;

  /// Settings subtitle for auto-pause navigation - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Pause automatically when you stop moving'**
  String get activityAutoPauseSubtitle;

  /// Auto-pause switch label - Used in: auto_pause_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Automatically pause'**
  String get activityAutoPauseToggleLabel;

  /// Auto-pause switch subtitle explaining the behavior - Used in: auto_pause_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Pauses recording when you stop moving, and resumes once you start moving again.'**
  String get activityAutoPauseToggleDescription;

  /// Helper text above the auto-pause delay options - Used in: auto_pause_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Choose how long to wait without movement before pausing.'**
  String get activityAutoPauseDelayHelperText;

  /// Note that the Wear OS app follows the auto-pause setting, without the delay and only for the activities the watch supports, and that a workout in progress keeps the setting it started with - Used in: auto_pause_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'The Wear OS app uses this setting too. It pauses as soon as you stop, without the delay. Auto-pause only works for activities the watch supports. A workout already running on the watch keeps the setting it started with.'**
  String get activityAutoPauseWearOsNote;

  /// Note that the Apple Watch app follows the auto-pause settings, and that a workout in progress keeps the setting it started with - Used in: auto_pause_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'The Apple Watch app uses these settings too. A workout already running on the watch keeps the setting it started with.'**
  String get activityAutoPauseAppleWatchNote;

  /// Auto-pause delay option label - Used in: auto_pause_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds'**
  String activityAutoPauseDelayOptionLabel(int seconds);

  /// Switch that lets recordings read heart rate from Apple Health - Used in: health_heart_rate_setting.dart
  ///
  /// In en, this message translates to:
  /// **'Heart rate from Apple Health'**
  String get activityHealthHeartRateToggleLabel;

  /// Description of the switch for heart rate from Apple Health; the devices are ones that only share heart rate through Apple Health - Used in: health_heart_rate_setting.dart
  ///
  /// In en, this message translates to:
  /// **'Records heart rate from devices such as AirPods Pro 3. Starting a recording then ends a workout running in another app. Not used while a Bluetooth heart rate sensor is connected.'**
  String get activityHealthHeartRateToggleDescription;

  /// Title of the one-time question before the first recording that could use heart rate from Apple Health - Used in: activity_recording_overlay.dart
  ///
  /// In en, this message translates to:
  /// **'Use heart rate from Apple Health?'**
  String get activityHealthHeartRateQuestionTitle;

  /// Text of the one-time question about heart rate from Apple Health; the path at the end names settingsTab and sensorsTitle - Used in: activity_recording_overlay.dart
  ///
  /// In en, this message translates to:
  /// **'This records heart rate from devices such as AirPods Pro 3. iOS only allows it while Endurain runs a workout, which ends any workout running in another app. You can change this later in Settings > Sensors.'**
  String get activityHealthHeartRateQuestionMessage;

  /// Button that turns on heart rate from Apple Health - Used in: activity_recording_overlay.dart
  ///
  /// In en, this message translates to:
  /// **'Use heart rate'**
  String get activityHealthHeartRateQuestionAccept;

  /// Button that leaves heart rate from Apple Health off - Used in: activity_recording_overlay.dart
  ///
  /// In en, this message translates to:
  /// **'Don\'t use'**
  String get activityHealthHeartRateQuestionDecline;

  /// Indicator shown on the recording screen while auto-paused - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Auto-paused'**
  String get activityAutoPausedIndicator;

  /// Shown on the Lock Screen and Dynamic Island Live Activity while a recording is paused by hand - Used in: activity_recording_overlay.dart
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get activityPausedIndicator;

  /// Shown on the Lock Screen and Dynamic Island Live Activity in place of the elapsed time once the app stopped updating a recording, for example after it was closed - Used in: activity_recording_overlay.dart
  ///
  /// In en, this message translates to:
  /// **'Open Endurain to keep recording'**
  String get activityLiveActivityStale;

  /// Start countdown settings screen title and settings navigation label - Used in: start_countdown_settings_screen.dart, settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Start countdown'**
  String get startCountdownSettingsTitle;

  /// Settings subtitle for start countdown navigation - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Count down before recording starts'**
  String get startCountdownSettingsSubtitle;

  /// Start countdown switch label - Used in: start_countdown_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Count down before starting'**
  String get startCountdownToggleLabel;

  /// Start countdown switch subtitle explaining the behavior - Used in: start_countdown_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Gives you time to put your phone away before recording begins.'**
  String get startCountdownToggleDescription;

  /// Helper text above the countdown length options - Used in: start_countdown_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Choose how long the countdown lasts.'**
  String get startCountdownDurationHelperText;

  /// Countdown length option label - Used in: start_countdown_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'{seconds} seconds'**
  String startCountdownDurationOptionLabel(int seconds);

  /// Switch label for speaking the countdown aloud - Used in: start_countdown_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Speak the countdown'**
  String get startCountdownVoiceLabel;

  /// Subtitle of the spoken countdown switch - Used in: start_countdown_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Reads out the last seconds and says when recording has started.'**
  String get startCountdownVoiceDescription;

  /// Text above the big countdown number shown before recording starts - Used in: start_countdown_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Recording starts in'**
  String get activityStartCountdownTitle;

  /// Screen reader label for the countdown number - Used in: start_countdown_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Seconds left: {seconds}'**
  String activityStartCountdownRemaining(int seconds);

  /// Button that skips the rest of the countdown and starts recording - Used in: start_countdown_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get activityStartCountdownStartNow;

  /// Button that adds time to the countdown - Used in: start_countdown_dialog.dart
  ///
  /// In en, this message translates to:
  /// **'+{seconds} s'**
  String activityStartCountdownAddSeconds(int seconds);

  /// Spoken cue when recording starts after the countdown - Used in: map_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Recording started'**
  String get audioAnnouncementsRecordingStarted;

  /// Spoken cue when automatic pause begins - Used in: audio_announcement_config.dart
  ///
  /// In en, this message translates to:
  /// **'Recording paused'**
  String get audioAnnouncementsAutoPaused;

  /// Spoken cue when recording automatically resumes - Used in: audio_announcement_config.dart
  ///
  /// In en, this message translates to:
  /// **'Recording resumed'**
  String get audioAnnouncementsAutoResumed;

  /// Empty state for local activity history - Used in: activity_history_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No completed activities saved on this device.'**
  String get activityHistoryEmpty;

  /// Load failure state for local activity history - Used in: activity_history_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Could not load local activities.'**
  String get activityHistoryLoadFailed;

  /// Refresh action for local activity history - Used in: activity_history_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get activityHistoryRefresh;

  /// List section header for retained local activities - Used in: activity_history_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Local activities'**
  String get activityHistoryLocalActivities;

  /// Title of an activity or Health workout in a list: its type and date - Used in: activity_record_tile.dart, health_sync_available_view.dart, health_sync_imported_view.dart
  ///
  /// In en, this message translates to:
  /// **'{activityType} • {date}'**
  String activityHistoryEntryTitle(String activityType, String date);

  /// Local activity list duration line - Used in: activity_history_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Duration: {duration}'**
  String activityHistoryDuration(String duration);

  /// Local activity list distance line - Used in: activity_history_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Distance: {distance}'**
  String activityHistoryDistance(String distance);

  /// Local activity list upload status line - Used in: activity_history_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Upload: {status}'**
  String activityHistoryUploadStatus(String status);

  /// Button to load the next page of activities in the history list - Used in: activity_history_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get activityHistoryLoadMore;

  /// Local activity details screen title - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Activity details'**
  String get activityHistoryDetailsTitle;

  /// Missing local activity details state - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'This local activity is no longer available.'**
  String get activityHistoryDetailsMissing;

  /// Local activity details summary section header - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get activityHistorySummary;

  /// Local activity details actions section header - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get activityHistoryActions;

  /// Local activity details type label - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get activityHistoryType;

  /// Local activity details started time label - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Started'**
  String get activityHistoryStartedAt;

  /// Local activity details ended time label - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get activityHistoryEndedAt;

  /// Local activity details duration label - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get activityHistoryDurationLabel;

  /// Local activity details distance label - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get activityHistoryDistanceLabel;

  /// Local activity details average speed label - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Average speed'**
  String get activityHistoryAverageSpeed;

  /// Local activity details point count label - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'GPS points'**
  String get activityHistoryPointCount;

  /// Local activity details upload status label - Used in: activity_details_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get activityHistoryUploadStatusLabel;

  /// Local activity details activity file availability label - Used in: activity_details_summary.dart
  ///
  /// In en, this message translates to:
  /// **'Activity file'**
  String get activityHistoryFileStatus;

  /// Screen reader label for the route preview map of a recorded activity - Used in: activity_route_map.dart
  ///
  /// In en, this message translates to:
  /// **'Map of the activity\'s route'**
  String get activityRouteMapSemanticsLabel;

  /// Local activity details activity file available status - Used in: activity_details_summary.dart
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get activityHistoryFileAvailable;

  /// Local activity details activity file missing status - Used in: activity_details_summary.dart, health_sync_imported_view.dart
  ///
  /// In en, this message translates to:
  /// **'Not available on this device'**
  String get activityHistoryFileMissing;

  /// Record tab label - Used in: app_bottom_nav.dart
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get recordTab;

  /// Tooltip for the map button that centers on the user's location - Used in: map_screen.dart
  ///
  /// In en, this message translates to:
  /// **'My Location'**
  String get myLocation;

  /// Screen reader label for the map on the map screen - Used in: map_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Map of your location and recorded route'**
  String get mapSemanticsLabel;

  /// Settings tab label - Used in: app_bottom_nav.dart
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTab;

  /// Registered trademark attribution shown in the settings footer - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Endurain® is a registered trademark of João Vitória Silva'**
  String get endurainTrademarkNotice;

  /// Settings screen title - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsScreen;

  /// Settings section header for account (server and sign-in) - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// Settings section header for general preferences (language, units) - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsSectionGeneral;

  /// Settings section header for activity recording behaviour - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get settingsSectionRecording;

  /// Settings section header for sensors and health sync - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Devices & integrations'**
  String get settingsSectionDevices;

  /// Settings section header for locally stored activities - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsSectionData;

  /// Settings section header for permissions, diagnostics and the source code link - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Privacy & support'**
  String get settingsSectionPrivacySupport;

  /// Settings entry and screen title for mobile permissions - Used in: settings_screen.dart, device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Device access'**
  String get deviceAccessTitle;

  /// Subtitle for the device access settings entry - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Manage location and health data access'**
  String get deviceAccessSubtitle;

  /// Device access screen section heading - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get deviceAccessLocationSection;

  /// Device access screen section heading - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Health data'**
  String get deviceAccessHealthSection;

  /// Location permission row title - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Location access'**
  String get deviceAccessLocationTitle;

  /// Device access screen section heading - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get deviceAccessBluetoothSection;

  /// Bluetooth permission row title - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Bluetooth access'**
  String get deviceAccessBluetoothTitle;

  /// Bluetooth row status when access is allowed and Bluetooth is on - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get deviceAccessBluetoothAllowed;

  /// Bluetooth row status when Bluetooth is turned off - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is turned off'**
  String get deviceAccessBluetoothOff;

  /// Bluetooth row status when access is blocked in system settings - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Blocked in system settings'**
  String get deviceAccessBluetoothBlocked;

  /// Bluetooth row status when access has not been allowed yet - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get deviceAccessBluetoothNotAllowed;

  /// Bluetooth row status when the device has no Bluetooth Low Energy support - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Not available on this device'**
  String get deviceAccessBluetoothUnavailable;

  /// Temporary status while device permissions are checked - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Checking access…'**
  String get deviceAccessChecking;

  /// Location status when device location services are disabled - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Location services are turned off'**
  String get deviceAccessLocationServicesOff;

  /// Location permission status - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Allowed all the time'**
  String get deviceAccessLocationAlways;

  /// Location permission status - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Allowed while using the app'**
  String get deviceAccessLocationWhileUsing;

  /// Location permission status when access is approximate only - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Allowed, approximate location only'**
  String get deviceAccessLocationApproximate;

  /// Location permission status - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Blocked in system settings'**
  String get deviceAccessLocationBlocked;

  /// Location permission status - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get deviceAccessLocationNotAllowed;

  /// Health platform status - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Not available on this device'**
  String get deviceAccessHealthUnavailable;

  /// Health platform status when provider is absent - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Health Connect is required'**
  String get deviceAccessHealthRequired;

  /// Health platform status without claiming individual read grants - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Health access set up'**
  String get deviceAccessHealthSetUp;

  /// Health platform status - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Access needs attention'**
  String get deviceAccessHealthNeedsAttention;

  /// Health platform status when the access request was not made yet - Used in: device_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get deviceAccessHealthNotAllowed;

  /// Language settings entry and screen title - Used in: settings_screen.dart, language_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Language option that follows the device locale - Used in: settings_screen.dart, language_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// Server settings navigation label - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get serverSettings;

  /// Settings entry shown in offline guest mode to sign in / connect a server - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInConnectServer;

  /// Subtitle for the offline guest sign-in entry - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Record offline now and sync your activities later'**
  String get signInConnectServerSubtitle;

  /// Server settings screen title - Used in: server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Server settings'**
  String get serverSettingsTitle;

  /// Server settings subtitle showing the connected server - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Connected to {server}'**
  String connectedToServer(String server);

  /// Logged in section header - Used in: server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Logged in'**
  String get loggedIn;

  /// Badge shown beside a server address that uses plain HTTP - Used in: settings_screen.dart, server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Not secure (HTTP)'**
  String get serverNotSecure;

  /// Banner above the app while the signed-in server runs an Endurain release older than the app supports; minimumVersion is the oldest supported release - Used in: server_banner.dart
  ///
  /// In en, this message translates to:
  /// **'Your Endurain server needs to be updated to {minimumVersion} or newer. Until then, activities stay on this phone and upload after the update.'**
  String serverVersionUnsupportedBanner(String minimumVersion);

  /// Hint above the app while no server is signed in (offline guest mode); tapping it opens sign-in - Used in: server_banner.dart
  ///
  /// In en, this message translates to:
  /// **'Activities are saved on this phone. Sign in to your Endurain server to upload them.'**
  String get serverSignInHintBanner;

  /// Tooltip of the button that hides the sign-in hint until the app next starts - Used in: server_banner.dart
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get serverSignInHintDismiss;

  /// Fallback shown when server settings have no configured value - Used in: server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Not configured'**
  String get notConfigured;

  /// Fallback shown when no username is stored - Used in: server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Not logged in'**
  String get notLoggedIn;

  /// Server URL field label - Used in: login_screen.dart, server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Server URL'**
  String get serverUrl;

  /// Server protocol selector label - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Protocol'**
  String get serverProtocol;

  /// Server address field hint text without a protocol - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'example.com'**
  String get serverUrlHint;

  /// Shown above the sign-in fields when the entered domain points to a server at another address - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Signing in to {url}'**
  String loginDiscoveredServer(String url);

  /// Warning dialog title shown when user enters an http:// server URL - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Insecure connection'**
  String get warnHttpServerUrlTitle;

  /// Warning dialog body when user enters an http:// server URL - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'This server URL uses plain HTTP. Your login credentials and data will be transmitted without encryption. Continue only if you understand and accept the risk.'**
  String get warnHttpServerUrlMessage;

  /// Confirm button for the HTTP server URL warning dialog - Used in: login_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Continue anyway'**
  String get warnHttpServerUrlConfirm;

  /// Tile server URL field label - Used in: tile_server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Map tile server URL'**
  String get tileServerUrl;

  /// Settings entry and screen title for the map tile server - Used in: settings_screen.dart, tile_server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Map tiles'**
  String get mapTilesSettingsTitle;

  /// Subtitle for the map tiles settings entry - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Tile server used to draw maps'**
  String get mapTilesSettingsSubtitle;

  /// Note under the tile server field explaining it is stored per server and reset on sign-in - Used in: tile_server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Applies while connected to this server. Signing in again replaces it with your server\'s tile setting, if it has one.'**
  String get mapTilesSettingsNote;

  /// Error shown when the map tiles setting cannot be read - Used in: tile_server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the map tiles setting.'**
  String get mapTilesSettingsLoadFailed;

  /// Generic retry button label - Used in: tile_server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Tile server URL field hint text
  ///
  /// In en, this message translates to:
  /// **'https://tile.openstreetmap.org/...'**
  String get tileServerUrlHint;

  /// Title for tile server host mismatch warning dialog - Used in: tile_server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Different tile server host'**
  String get tileServerHostWarningTitle;

  /// Body of tile server host mismatch warning dialog - Used in: tile_server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'The tile server host is different from your Endurain server host. Tiles will be loaded from a third-party server. Do you want to continue?'**
  String get tileServerHostWarningMessage;

  /// Settings save success message - Used in: server_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Settings saved successfully'**
  String get savedSuccessfully;

  /// Diagnostics settings navigation label - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnostics;

  /// Diagnostics settings navigation subtitle - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Local crash context'**
  String get diagnosticsSubtitle;

  /// Settings entry that opens the project's public GitHub organization - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'GitHub'**
  String get sourceCode;

  /// Subtitle showing the destination of the source code entry; the GitHub organization is not translated - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'github.com/endurain-project'**
  String get sourceCodeSubtitle;

  /// Settings entry that opens the app's privacy policy in the browser - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// Subtitle of the privacy policy entry - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'How Endurain handles your data'**
  String get privacyPolicySubtitle;

  /// Error shown when an external link cannot be opened in the browser - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Could not open the link'**
  String get openLinkFailed;

  /// Diagnostics screen title - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnosticsTitle;

  /// Diagnostics collection section header - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Collection'**
  String get diagnosticsCollection;

  /// Toggle label to enable local diagnostics collection - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Collect diagnostics'**
  String get diagnosticsEnable;

  /// Subtitle explaining what enabling diagnostics collection does - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Store recent app events and errors on this device'**
  String get diagnosticsEnableSubtitle;

  /// Message shown when diagnostics collection is disabled - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Diagnostics collection is off. Turn it on to start capturing app events and errors on this device.'**
  String get diagnosticsDisabled;

  /// Empty state for diagnostics report - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No diagnostics have been captured yet.'**
  String get diagnosticsEmpty;

  /// Copy diagnostics report button label - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get diagnosticsCopy;

  /// Message shown after copying diagnostics report - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Diagnostics copied'**
  String get diagnosticsCopied;

  /// Clear diagnostics report button label - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get diagnosticsClear;

  /// Message shown after clearing diagnostics report - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Diagnostics cleared'**
  String get diagnosticsCleared;

  /// Diagnostics summary section header - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get diagnosticsSummary;

  /// Diagnostics last updated label - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get diagnosticsLastUpdated;

  /// Diagnostics event count label - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Events: {count}'**
  String diagnosticsEventsCount(int count);

  /// Diagnostics error count label - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Errors: {count}'**
  String diagnosticsErrorsCount(int count);

  /// Diagnostics events section header - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get diagnosticsEvents;

  /// Diagnostics empty events row - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No events captured'**
  String get diagnosticsNoEvents;

  /// Diagnostics event row title - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Event: {event}'**
  String diagnosticsEventTitle(String event);

  /// Diagnostics errors section header - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get diagnosticsErrors;

  /// Diagnostics error row title - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Error: {type}'**
  String diagnosticsErrorTitle(String type);

  /// Diagnostics actions section header - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get diagnosticsActions;

  /// Diagnostics raw report section header - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Raw report'**
  String get diagnosticsRawReport;

  /// Settings tile label and screen title - Used in: settings_screen.dart, health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Health sync'**
  String get healthSyncSettingsTitle;

  /// Settings tile subtitle - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Import workouts from your health platform'**
  String get healthSyncSettingsSubtitle;

  /// Health sync screen title - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Health sync'**
  String get healthSyncScreenTitle;

  /// Title for health permission details - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Health access'**
  String get healthAccessScreenTitle;

  /// Subtitle of the Health access row - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Save recordings and import workouts'**
  String get healthAccessSettingsSubtitle;

  /// Header of the section about saving recordings to Health - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get healthAccessSaveSection;

  /// Header of the section about importing workouts from Health - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Importing'**
  String get healthAccessImportSection;

  /// Shown to a guest in place of the import section - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Sign in to an Endurain server to import workouts.'**
  String get healthAccessImportSignedOut;

  /// iOS note that read access cannot be seen by the app - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'iOS doesn\'t tell apps whether they may read Health data. If workouts are missing when you import, check Endurain\'s read access in the Health app.'**
  String get healthAccessReadNoticeIos;

  /// iOS button that explains where to change health access - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'How to change access'**
  String get healthAccessHowToChange;

  /// Where to change health access in the iOS Health app - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Open the Health app, tap your profile picture, then Apps and Services, and select Endurain. Turn on what Endurain may share to save your recordings, and what it may read to import your workouts.'**
  String get healthAccessHowToChangeIos;

  /// Button that asks for health access, for saving and importing, or for access to past data - Used in: health_access_screen.dart, health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Allow access'**
  String get healthAccessAllow;

  /// Health data category - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get healthAccessWorkouts;

  /// Health data category - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Workout routes'**
  String get healthAccessWorkoutRoutes;

  /// Health data category - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get healthAccessHeartRate;

  /// Health data category - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get healthAccessDistance;

  /// Health data category, the active energy a workout burned - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Energy burned'**
  String get healthAccessEnergy;

  /// Android health data permission status - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get healthAccessAllowed;

  /// Android health data permission status - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get healthAccessNeedsAttention;

  /// HealthKit data permission status - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Managed in system settings'**
  String get healthAccessManagedBySystem;

  /// Title of the dialog guiding the user to Health Connect after access was denied - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Allow access in Health Connect'**
  String get healthAccessBlockedTitle;

  /// Shown when Health Connect no longer shows its permission dialog - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Health Connect stops asking after access has been declined twice. Open Health Connect to allow Endurain to save and read workouts, routes, distance and heart rate.'**
  String get healthAccessBlockedMessage;

  /// Button that opens the Health Connect permission screen - Used in: health_access_screen.dart, health_sync_screen.dart, health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Open Health Connect'**
  String get healthAccessOpenHealthConnect;

  /// Button that starts the health import and asks for health access - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Start importing'**
  String get healthSyncAuthorize;

  /// Button shown when Health Connect is not installed - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Install Health Connect'**
  String get healthSyncInstallProvider;

  /// Explanation shown above the install button when Health Connect is not installed - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Health Connect is required to sync workouts. Install it to continue.'**
  String get healthSyncInstallProviderDescription;

  /// Message shown when the health SDK is unsupported - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Health sync is not available on this device.'**
  String get healthSyncUnsupported;

  /// Select all importable workouts - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get healthSyncSelectAll;

  /// Clear the workout selection - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get healthSyncClearSelection;

  /// Import the selected workouts - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Import selected ({count})'**
  String healthSyncImportSelected(int count);

  /// Result message after a successful import - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Imported {count} workout(s).'**
  String healthSyncImportedCount(int count);

  /// Label added to the subtitle of an importable workout without a GPS route - Used in: health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'No GPS route'**
  String get healthSyncNoRouteLabel;

  /// Subtitle of a workout whose route Health Connect withholds until the user allows exercise routes - Used in: health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Route access needed'**
  String get healthSyncRouteWithheldLabel;

  /// Empty state message when no importable workouts are found - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No workouts found in the selected date range.'**
  String get healthSyncEmptyState;

  /// iOS hint under the empty workout list, since HealthKit hides a missing read permission - Used in: health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'If a workout is missing, check in the Health app that Endurain is allowed to read Workouts. iOS doesn\'t tell Endurain when this access is off.'**
  String get healthSyncEmptyAccessHintIos;

  /// Guidance shown when a listed workout's route is withheld pending exercise-route access - Used in: health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Some workouts can\'t be imported until exercise-route access is granted. Open Health Connect → Permissions and allow exercise routes for Endurain.'**
  String get healthSyncRouteConsentGuidance;

  /// Hint shown on iOS when a listed outdoor workout has no GPS route and Workout Routes read access may be off - Used in: health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Outdoor workouts without a GPS route upload without a map. If Apple Health shows a route for one, open your profile in the Health app, then Apps and Services, select Endurain, and turn on Workout Routes.'**
  String get healthSyncNoRouteHintIos;

  /// Guidance shown on Android above the button that allows access to past data, when Health Connect may have left out older workouts - Used in: health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Some older workouts may be missing. Unless you allow \"Access past data\", Health Connect only shares workouts from 30 days before you first gave Endurain access.'**
  String get healthSyncHistoryAccessGuidance;

  /// Guidance shown on iOS when older workouts are hidden because the user lets Endurain read only recent Health history (iOS 27) - Used in: health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Older workouts aren\'t shown because Endurain may read only your recent Health history. To import them, open the Health app, tap your profile picture, then Apps and Services, select Endurain and let it read all your history.'**
  String get healthSyncHistoryAccessGuidanceIos;

  /// Button to request HealthKit permissions again - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Review access'**
  String get healthSyncReviewAccess;

  /// Title of the auto-sync toggle - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Import automatically'**
  String get healthSyncAutoSyncTitle;

  /// Subtitle of the auto-sync toggle - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'New workouts, when the app opens and, if allowed, in the background.'**
  String get healthSyncAutoSyncSubtitle;

  /// Button that stops importing workouts - Used in: health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Stop importing'**
  String get healthSyncStopImporting;

  /// Title of the dialog confirming to stop importing - Used in: health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Stop importing workouts?'**
  String get healthSyncStopImportingTitle;

  /// Message of the dialog confirming to stop importing - Used in: health_sync_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Automatic import turns off and this phone forgets which workouts it imported for this server. Imported activities stay in your history, and Endurain keeps its health access.'**
  String get healthSyncStopImportingMessage;

  /// Badge on a workout row whose route Health Connect withholds, so it cannot be imported yet - Used in: health_workout_row.dart
  ///
  /// In en, this message translates to:
  /// **'Non-importable'**
  String get healthSyncBadgeNonImportable;

  /// Switch label - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Save recordings'**
  String get healthSaveToggleLabel;

  /// Switch description on iOS - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Each workout you record on this iPhone is added to Apple Health, with its route, distance and heart rate. Apple Watch saves its own workouts.'**
  String get healthSaveToggleDescriptionIos;

  /// Switch description on Android - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Each workout you record on this phone or on your Wear OS watch is added to Health Connect, with its route, distance and heart rate.'**
  String get healthSaveToggleDescriptionAndroid;

  /// Shown when saving is on but access is missing - Used in: health_access_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Endurain is not allowed to save workouts.'**
  String get healthSaveAccessMissing;

  /// Segment label for workouts available to import - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get healthSyncViewAvailable;

  /// Segment label for imported workout history - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get healthSyncViewImported;

  /// Health workout discovery range label - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Workout date range'**
  String get healthSyncDateRange;

  /// Health import range preset - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get healthSyncRange30Days;

  /// Health import range preset - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Last 3 months'**
  String get healthSyncRange3Months;

  /// Health import range preset - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Last 6 months'**
  String get healthSyncRange6Months;

  /// Health import range preset - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Last year'**
  String get healthSyncRangeYear;

  /// Health import range preset - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'All history'**
  String get healthSyncRangeAll;

  /// Health import custom range option - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get healthSyncRangeCustom;

  /// Empty imported health history state - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No imported workouts for this connection.'**
  String get healthSyncImportedEmpty;

  /// Imported health workout timestamp - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Imported: {dateTime}'**
  String healthSyncImportedAt(String dateTime);

  /// Makes a deleted imported workout available to import again - Used in: health_sync_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get healthSyncRestore;

  /// Name of the Health tab and its title - Used in: app_bottom_nav.dart, health_records_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get healthTab;

  /// Heading of the sleep, heart rate and HRV cards - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get healthGroupRecovery;

  /// Heading of the weight card - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'Body'**
  String get healthGroupBody;

  /// Heading of the steps, water, fasting and bowel movement cards - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'Daily habits'**
  String get healthGroupHabits;

  /// Name of the sleep metric - Used in: health_data_label.dart, health_metric_label.dart
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get healthMetricSleep;

  /// Name of the resting heart rate metric - Used in: health_data_day_screen.dart, health_metric_label.dart, health_night_measurements.dart, sleep_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Resting heart rate'**
  String get healthMetricRestingHeartRate;

  /// Name of the overnight heart rate variability metric - Used in: health_metric_label.dart
  ///
  /// In en, this message translates to:
  /// **'Overnight HRV'**
  String get healthMetricOvernightHrv;

  /// Name of the skin temperature measured during sleep - Used in: health_data_day_screen.dart, health_night_measurements.dart, health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'Skin temperature'**
  String get healthMetricSkinTemperature;

  /// Name of the body weight metric - Used in: health_data_label.dart, health_metric_label.dart, health_values_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get healthMetricWeight;

  /// Name of the steps metric - Used in: health_data_label.dart, health_metric_label.dart, health_values_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get healthMetricSteps;

  /// Name of the water intake metric - Used in: health_data_label.dart, health_metric_label.dart
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get healthMetricWater;

  /// Name of the fasting metric - Used in: fasting_screen.dart, health_metric_label.dart
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get healthMetricFasting;

  /// Name of the bowel movements metric - Used in: bowel_movements_screen.dart, health_metric_label.dart
  ///
  /// In en, this message translates to:
  /// **'Bowel movements'**
  String get healthMetricBowelMovements;

  /// Under a skin temperature given as the difference from what is usual for the person - Used in: health_night_measurements.dart, health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'From your baseline'**
  String get healthFromBaseline;

  /// On the card of a metric without a value today - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'No data today'**
  String get healthNoDataToday;

  /// On the card of a metric that never had a value - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'No data yet'**
  String get healthNoDataYet;

  /// The user's target for a metric; value has its unit - Used in: health_chart_card.dart, health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'Target {value}'**
  String healthTarget(String value);

  /// On the card of a metric the user set no target for - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'No target'**
  String get healthNoTarget;

  /// How much of the target is reached, such as "78% of 8,000" - Used in: fasting_active_card.dart, health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'{percent} of {target}'**
  String healthShareOfTarget(String percent, String target);

  /// Body mass index, the label above or below its value - Used in: health_metric_stats.dart
  ///
  /// In en, this message translates to:
  /// **'BMI'**
  String get healthBmi;

  /// Body mass index with its value - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'BMI {value}'**
  String healthBmiValue(String value);

  /// The current day, in place of its date - Used in: health_day_labels.dart
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get healthToday;

  /// The day before, in place of its date - Used in: health_day_labels.dart
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get healthYesterday;

  /// How many bowel movements were logged today - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'{count} today'**
  String healthCountToday(String count);

  /// Under the length of the latest fast that ended - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'Last fast'**
  String get healthLastFast;

  /// On the fasting card of a user who never fasted - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'Not fasting'**
  String get healthNotFasting;

  /// Range of a chart; keep it short, five share a row - Used in: health_range_picker.dart
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get healthRangeWeek;

  /// Range of a chart; keep it short, five share a row - Used in: health_range_picker.dart
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get healthRangeMonth;

  /// Range of a chart; keep it short, five share a row - Used in: health_range_picker.dart
  ///
  /// In en, this message translates to:
  /// **'90 days'**
  String get healthRangeQuarter;

  /// Range of a chart, the last 365 days; keep it short, five share a row - Used in: health_range_picker.dart
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get healthRangeYear;

  /// Range of a chart, everything there is; keep it short, five share a row - Used in: health_range_picker.dart
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get healthRangeAll;

  /// Above the average of a daily total, such as steps; period is a range of dates - Used in: health_chart_card.dart
  ///
  /// In en, this message translates to:
  /// **'Average per day, {period}'**
  String healthAveragePerDay(String period);

  /// Above the average of a measurement, such as resting heart rate; period is a range of dates - Used in: health_chart_card.dart
  ///
  /// In en, this message translates to:
  /// **'Average, {period}'**
  String healthAverageOver(String period);

  /// Above the latest weight; day is a date, today or yesterday - Used in: health_chart_card.dart
  ///
  /// In en, this message translates to:
  /// **'Latest, {day}'**
  String healthLatest(String day);

  /// The highest daily value of the range - Used in: health_metric_stats.dart
  ///
  /// In en, this message translates to:
  /// **'Best day'**
  String get healthBestDay;

  /// The highest weekly average of the range - Used in: health_metric_stats.dart
  ///
  /// In en, this message translates to:
  /// **'Best week'**
  String get healthBestWeek;

  /// The highest monthly average of the range - Used in: health_metric_stats.dart
  ///
  /// In en, this message translates to:
  /// **'Best month'**
  String get healthBestMonth;

  /// The longest sleep of the range - Used in: health_metric_stats.dart
  ///
  /// In en, this message translates to:
  /// **'Longest night'**
  String get healthLongestNight;

  /// The lowest value of the range - Used in: health_metric_stats.dart
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get healthLowest;

  /// The highest value of the range - Used in: health_metric_stats.dart
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get healthHighest;

  /// Label of how many days reached the target - Used in: health_metric_stats.dart
  ///
  /// In en, this message translates to:
  /// **'Days on target'**
  String get healthDaysOnTarget;

  /// How many of the days with data reached the target - Used in: health_metric_stats.dart
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String healthDaysOnTargetValue(String count, String total);

  /// Difference between the first and the latest weight of the range - Used in: health_metric_stats.dart
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get healthWeightChange;

  /// Share of the body that is fat - Used in: health_data_day_screen.dart, health_day_sheet.dart, health_metric_stats.dart, health_values_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get healthBodyFat;

  /// Heading of the list of days with a value - Used in: health_metric_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get healthDays;

  /// Heading of the list of nights - Used in: health_metric_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Nights'**
  String get healthNights;

  /// Heading of the list of bowel movements - Used in: bowel_movements_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Entries'**
  String get healthEntries;

  /// Heading of the list of fasts - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Fasts'**
  String get healthFasts;

  /// Other sources with a value for the same day, after the name of the one used - Used in: health_metric_screen.dart, health_night_screen.dart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} more source} other {{count} more sources}}'**
  String healthMoreSources(int count);

  /// Source of the values the user typed in - Used in: health_source_label.dart
  ///
  /// In en, this message translates to:
  /// **'Entered in Endurain'**
  String get healthSourceManual;

  /// Data one app recorded and another one sent, such as "Oura via Gadgetbridge" - Used in: health_source_label.dart
  ///
  /// In en, this message translates to:
  /// **'{origin} via {app}'**
  String healthSourceVia(String origin, String app);

  /// A data source nothing is known about - Used in: health_source_label.dart
  ///
  /// In en, this message translates to:
  /// **'Unnamed source'**
  String get healthSourceUnnamed;

  /// Under a long chart, which shows weeks instead of days - Used in: health_chart_card.dart
  ///
  /// In en, this message translates to:
  /// **'Each point is the average day of a week.'**
  String get healthWeeklyAverages;

  /// Under a very long chart, which shows months instead of days - Used in: health_chart_card.dart
  ///
  /// In en, this message translates to:
  /// **'Each point is the average day of a month.'**
  String get healthMonthlyAverages;

  /// When the server's administrator limits how far back health data is shown - Used in: health_metric_view.dart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Your server shows the last {count} day of health data.} other {Your server shows the last {count} days of health data.}}'**
  String healthLimitedDays(int count);

  /// What a screen reader says of a chart - Used in: health_chart_card.dart
  ///
  /// In en, this message translates to:
  /// **'{metric}, {period}. Average {average}, lowest {lowest}, highest {highest}.'**
  String healthChartSummary(
    String metric,
    String period,
    String average,
    String lowest,
    String highest,
  );

  /// What a screen reader says of the small line on a card - Used in: health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'{metric}, recent trend'**
  String healthTrendSummary(String metric);

  /// A metric without data in the chosen range - Used in: health_day_sheet.dart, health_metric_view.dart, health_sources_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No records in this period'**
  String get healthNoRecords;

  /// Title of the Health tab before signing in - Used in: health_records_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Your health data, in one place'**
  String get healthGuestTitle;

  /// Text of the Health tab before signing in - Used in: health_records_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Sign in to an Endurain server to see your sleep, weight, steps and more.'**
  String get healthGuestMessage;

  /// Title of the Health tab while the server is too old - Used in: health_records_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Update your server'**
  String get healthServerTooOldTitle;

  /// Text of the Health tab while the server is too old - Used in: health_records_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Your health data shows here once your server is updated. It runs Endurain {version}.'**
  String healthServerTooOldMessage(String version);

  /// Title of the Health tab of a user without any data - Used in: health_records_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No health data yet'**
  String get healthEmptyTitle;

  /// Title of a health screen that has nothing to show because reading it failed; the reason follows - Used in: health_load_state.dart
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your health data'**
  String get healthLoadFailedTitle;

  /// Above health values that are still shown after refreshing them failed - Used in: health_load_state.dart
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh. These values are from earlier.'**
  String get healthRefreshFailed;

  /// Above how long the person slept; start and end are clock times - Used in: health_night_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Asleep, {start} to {end}'**
  String healthAsleepBetween(String start, String end);

  /// Above how long the person slept, when the times are not known - Used in: health_night_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Asleep'**
  String get healthAsleep;

  /// The sleep score its source gave, 0 to 100 - Used in: health_night_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Score {score}'**
  String healthSleepScore(String score);

  /// The sleep score Endurain worked out, 0 to 100 - Used in: health_night_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Score {score}, worked out by Endurain'**
  String healthSleepScoreByEndurain(String score);

  /// Stage of a night; keep it short, it labels a row of the chart - Used in: health_data_day_screen.dart, sleep_stage_label.dart
  ///
  /// In en, this message translates to:
  /// **'Awake'**
  String get healthStageAwake;

  /// Stage of a night; keep it short, it labels a row of the chart - Used in: health_data_day_screen.dart, sleep_stage_label.dart
  ///
  /// In en, this message translates to:
  /// **'REM'**
  String get healthStageRem;

  /// Light sleep, a stage of a night; keep it short, it labels a row of the chart - Used in: health_data_day_screen.dart, sleep_stage_label.dart
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get healthStageLight;

  /// Deep sleep, a stage of a night; keep it short, it labels a row of the chart - Used in: health_data_day_screen.dart, sleep_stage_label.dart
  ///
  /// In en, this message translates to:
  /// **'Deep'**
  String get healthStageDeep;

  /// How often the person woke up in a night - Used in: sleep_stage_table.dart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} time} other {{count} times}}'**
  String healthAwakeTimes(int count);

  /// What a screen reader says of the chart of a night; a table follows it - Used in: sleep_stage_chart.dart
  ///
  /// In en, this message translates to:
  /// **'Sleep stages, {start} to {end}'**
  String healthStageChart(String start, String end);

  /// Heading of the measurements of a night - Used in: health_night_screen.dart
  ///
  /// In en, this message translates to:
  /// **'During the night'**
  String get healthDuringTheNight;

  /// Average heart rate of a night - Used in: app_screens.dart, health_data_day_screen.dart, health_night_measurements.dart
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get healthHeartRate;

  /// Average blood oxygen of a night - Used in: health_data_day_screen.dart, health_night_measurements.dart
  ///
  /// In en, this message translates to:
  /// **'Blood oxygen'**
  String get healthBloodOxygen;

  /// Average breathing rate of a night - Used in: health_data_day_screen.dart, health_night_measurements.dart
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get healthBreathing;

  /// Heart rate variability of a night, measured as rMSSD - Used in: health_data_day_screen.dart, health_night_measurements.dart
  ///
  /// In en, this message translates to:
  /// **'HRV (rMSSD)'**
  String get healthHrvRmssd;

  /// Heart rate variability of a night, measured as SDNN - Used in: health_data_day_screen.dart, health_night_measurements.dart
  ///
  /// In en, this message translates to:
  /// **'HRV (SDNN)'**
  String get healthHrvSdnn;

  /// The lowest and the highest value of a night - Used in: health_night_measurements.dart
  ///
  /// In en, this message translates to:
  /// **'{low} to {high}'**
  String healthLowToHigh(String low, String high);

  /// The lowest value of a night - Used in: health_night_measurements.dart
  ///
  /// In en, this message translates to:
  /// **'Lowest {value}'**
  String healthLowestValue(String value);

  /// Heart rate variability status - Used in: hrv_status_label.dart
  ///
  /// In en, this message translates to:
  /// **'Balanced'**
  String get healthHrvBalanced;

  /// Heart rate variability status - Used in: hrv_status_label.dart
  ///
  /// In en, this message translates to:
  /// **'Unbalanced'**
  String get healthHrvUnbalanced;

  /// Heart rate variability status - Used in: hrv_status_label.dart
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get healthHrvLow;

  /// Heart rate variability status - Used in: hrv_status_label.dart
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get healthHrvPoor;

  /// Title of the running fast - Used in: fasting_active_card.dart, health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'Fast in progress'**
  String get healthFastInProgress;

  /// When the running fast started - Used in: fasting_active_card.dart
  ///
  /// In en, this message translates to:
  /// **'Started {time}'**
  String healthFastStarted(String time);

  /// When the running fast will reach its target - Used in: fasting_active_card.dart
  ///
  /// In en, this message translates to:
  /// **'Reaches your target {time}'**
  String healthFastReachesTarget(String time);

  /// The running fast has reached its target - Used in: fasting_active_card.dart
  ///
  /// In en, this message translates to:
  /// **'Target reached'**
  String get healthFastTargetReached;

  /// Label of how many fasts there are - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Fasts'**
  String get healthFastTotal;

  /// Label of the days in a row with a completed fast, up to now - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get healthFastStreak;

  /// Label of the most days in a row with a completed fast - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get healthFastLongestStreak;

  /// Label of the average length of a fast - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Average length'**
  String get healthFastAverage;

  /// Label of the length of all fasts together - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Total time'**
  String get healthFastTime;

  /// Label of the share of fasts that were completed, in percent - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get healthFastCompletion;

  /// A number of days - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {{count} day} other {{count} days}}'**
  String healthDayCount(int count);

  /// A fasting protocol, also called OMAD - Used in: fasting_label.dart
  ///
  /// In en, this message translates to:
  /// **'One meal a day'**
  String get healthFastOneMealADay;

  /// A fast whose length the user chose - Used in: fasting_label.dart
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get healthFastCustom;

  /// Status of a fast - Used in: fasting_label.dart
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get healthFastStatusInProgress;

  /// Status of a fast - Used in: fasting_label.dart
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get healthFastStatusCompleted;

  /// Status of a fast that ended before its target - Used in: fasting_label.dart
  ///
  /// In en, this message translates to:
  /// **'Broken'**
  String get healthFastStatusBroken;

  /// Status of a fast - Used in: fasting_label.dart
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get healthFastStatusCancelled;

  /// The list of fasts is empty - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No fasts yet'**
  String get healthFastsEmpty;

  /// Type 1 to 7 on the Bristol stool scale - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'Bristol type {type}'**
  String healthBristolType(String type);

  /// Color of a bowel movement - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get healthStoolBrown;

  /// Color of a bowel movement - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'Dark brown'**
  String get healthStoolDarkBrown;

  /// Color of a bowel movement - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'Light brown'**
  String get healthStoolLightBrown;

  /// Color of a bowel movement - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'Yellow'**
  String get healthStoolYellow;

  /// Color of a bowel movement - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get healthStoolGreen;

  /// Color of a bowel movement - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get healthStoolBlack;

  /// Color of a bowel movement - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get healthStoolRed;

  /// Color of a bowel movement - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get healthStoolWhite;

  /// The water of the day before what is being added, when the user entered it - Used in: water_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'{value} so far'**
  String healthWaterOwnNow(String value);

  /// Shows more fields when logging weight: body fat, body water, muscle and bone mass - Used in: health_values_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Add body composition'**
  String get healthAddComposition;

  /// Shows more fields when logging sleep: deep, light and REM sleep, and time awake - Used in: sleep_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Add sleep stages'**
  String get healthAddStages;

  /// Opens a field to type all the water of a day, instead of adding to it - Used in: water_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Enter a total'**
  String get healthEnterTotal;

  /// Label of a number field: what it is and its unit, such as "Weight (kg)" - Used in: health_input.dart
  ///
  /// In en, this message translates to:
  /// **'{label} ({unit})'**
  String healthFieldUnit(String label, String unit);

  /// Error below a time that has not come yet - Used in: sleep_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'This is in the future.'**
  String get healthTimeInFuture;

  /// Label of the field with all the water of a day - Used in: water_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Total for the day'**
  String get healthWaterTotal;

  /// Label of how long a fast is to last - Used in: fast_sheet.dart, health_target_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get healthFastLength;

  /// Title of the question when leaving the order of the sources without saving it - Used in: health_sources_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Discard the new order?'**
  String get healthOrderUnsavedTitle;

  /// Text of the question when leaving the order of the sources without saving it - Used in: health_sources_screen.dart
  ///
  /// In en, this message translates to:
  /// **'You have not saved it yet.'**
  String get healthOrderUnsavedMessage;

  /// Title of the list of what can be logged - Used in: health_sheets.dart
  ///
  /// In en, this message translates to:
  /// **'What do you want to log?'**
  String get healthLogTitle;

  /// Button that opens the list of what can be logged; also read by screen readers for the plus sign - Used in: health_records_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Log an entry'**
  String get healthLogEntry;

  /// What the plus sign on a card does, for screen readers, and the title of the sheet; metric is the name of the metric, such as Weight - Used in: health_day_sheet.dart, health_metric_actions.dart, health_overview_cards.dart
  ///
  /// In en, this message translates to:
  /// **'Log: {metric}'**
  String healthLogMetric(String metric);

  /// Title of the sheet that changes an entry, and what the pencil does, for screen readers - Used in: health_day_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get healthEditEntry;

  /// Button that deletes an entry of the user, and what the bin does, for screen readers - Used in: health_day_sheet.dart, health_form_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Delete entry'**
  String get healthDeleteEntry;

  /// Title of the question before deleting - Used in: health_day_sheet.dart, health_form_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get healthDeleteTitle;

  /// Text of the question before deleting an entry - Used in: health_day_sheet.dart, health_form_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'It is deleted from your server. This cannot be undone.'**
  String get healthDeleteMessage;

  /// Text of the question before deleting a value that an app or service recorded; source is its name - Used in: health_day_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'It is deleted from your server, not from {source}. This cannot be undone.'**
  String healthDeleteImportedMessage(String source);

  /// Button that confirms deleting - Used in: health_day_sheet.dart, health_form_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get healthDelete;

  /// Label of the day an entry is for - Used in: health_day_form.dart
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get healthDay;

  /// Label of the day a night ended on, when logging sleep - Used in: sleep_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Woke up on'**
  String get healthWokeUpOn;

  /// Below the message that there is no health data yet - Used in: health_records_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Log your first entry, or import what your phone already has.'**
  String get healthEmptyMessage;

  /// Button that saves the shown amount, such as "Save 1,500 ml" - Used in: water_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Save {value}'**
  String healthSaveValue(String value);

  /// Error below an empty field - Used in: health_form_fields.dart, sleep_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Enter a value.'**
  String get healthFieldRequired;

  /// Error below a field whose value is out of range - Used in: health_form_fields.dart
  ///
  /// In en, this message translates to:
  /// **'Enter a value from {lowest} to {highest}.'**
  String healthFieldRange(String lowest, String highest);

  /// Below the form when another source already has a value for the day; source is its name - Used in: health_day_form.dart
  ///
  /// In en, this message translates to:
  /// **'This will be saved as your own entry. Endurain then uses it instead of {source}, unless you put {source} first in the order of your sources.'**
  String healthOwnEntryNote(String source);

  /// The water of the day before what is being added; source is an app or a service - Used in: water_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'{value} so far, from {source}'**
  String healthWaterNow(String value, String source);

  /// Button that adds an amount of water; the unit is shown elsewhere - Used in: water_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'+{amount}'**
  String healthAddAmount(String amount);

  /// Share of the body that is water - Used in: health_data_day_screen.dart, health_day_sheet.dart, health_values_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Body water'**
  String get healthBodyWater;

  /// Mass of the muscles of the body - Used in: health_day_sheet.dart, health_values_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Muscle mass'**
  String get healthMuscleMass;

  /// Mass of the bones of the body - Used in: health_day_sheet.dart, health_values_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Bone mass'**
  String get healthBoneMass;

  /// Label of the time a night began - Used in: sleep_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Fell asleep'**
  String get healthFellAsleep;

  /// Label of the time a night ended - Used in: sleep_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Woke up'**
  String get healthWokeUp;

  /// Label of how long the user slept - Used in: sleep_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Time asleep'**
  String get healthTimeAsleep;

  /// Label of the hours of a duration - Used in: health_form_fields.dart
  ///
  /// In en, this message translates to:
  /// **'Hours'**
  String get healthHours;

  /// Label of the minutes of a duration - Used in: health_form_fields.dart
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get healthMinutes;

  /// Error when the time asleep is longer than from falling asleep to waking up - Used in: sleep_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'This is longer than the night.'**
  String get healthSleepTooLong;

  /// Error below the time asleep - Used in: sleep_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Deep, light and REM sleep add up to more than the time asleep.'**
  String get healthStagesTooLong;

  /// In place of a value the user has not chosen - Used in: bowel_movement_sheet.dart, health_form_fields.dart
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get healthNotSet;

  /// Label of when something happened - Used in: bowel_movement_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get healthDateTime;

  /// Label of the type of a bowel movement on the Bristol scale, 1 to 7 - Used in: bowel_movement_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Bristol stool type'**
  String get healthStoolType;

  /// Type on the Bristol stool scale; keep the number - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'1. Separate hard lumps'**
  String get healthBristol1;

  /// Type on the Bristol stool scale; keep the number - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'2. Lumpy sausage'**
  String get healthBristol2;

  /// Type on the Bristol stool scale; keep the number - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'3. Sausage with cracks'**
  String get healthBristol3;

  /// Type on the Bristol stool scale; keep the number - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'4. Smooth, soft sausage'**
  String get healthBristol4;

  /// Type on the Bristol stool scale; keep the number - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'5. Soft blobs with clear edges'**
  String get healthBristol5;

  /// Type on the Bristol stool scale; keep the number - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'6. Mushy, with ragged edges'**
  String get healthBristol6;

  /// Type on the Bristol stool scale; keep the number - Used in: bowel_movement_label.dart
  ///
  /// In en, this message translates to:
  /// **'7. Liquid'**
  String get healthBristol7;

  /// Label of the color of a bowel movement - Used in: bowel_movement_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get healthStoolColor;

  /// Label of free text - Used in: health_form_fields.dart
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get healthNotes;

  /// Button that starts a fast, and the title of its sheet - Used in: fast_sheet.dart, fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Start a fast'**
  String get healthStartFast;

  /// Title of the sheet that changes a fast - Used in: fast_sheet.dart, fasting_active_card.dart
  ///
  /// In en, this message translates to:
  /// **'Edit fast'**
  String get healthEditFast;

  /// Label of the fasting protocol, such as 16:8 - Used in: fast_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Type of fast'**
  String get healthFastType;

  /// Label of when a fast began - Used in: fast_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get healthFastStart;

  /// Label of when a fast ended - Used in: fast_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get healthFastEnd;

  /// Label of how a fast went: completed, broken or cancelled - Used in: fast_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get healthFastResult;

  /// Error when a fast ends before it began - Used in: fast_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'The end must be after the start.'**
  String get healthFastEndBeforeStart;

  /// Button that ends a fast that has reached its target - Used in: fasting_active_card.dart
  ///
  /// In en, this message translates to:
  /// **'Complete fast'**
  String get healthCompleteFast;

  /// Button that ends a fast before its target; it is saved as broken - Used in: fasting_active_card.dart, fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'End early'**
  String get healthBreakFast;

  /// Title of the question before ending a fast early - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'End this fast early?'**
  String get healthBreakFastTitle;

  /// Text of the question before ending a fast early - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'It ends now and is saved as broken.'**
  String get healthBreakFastMessage;

  /// Button that ends a fast that is not to count - Used in: fasting_active_card.dart, fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Cancel fast'**
  String get healthCancelFast;

  /// Title of the question before cancelling a fast - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Cancel this fast?'**
  String get healthCancelFastTitle;

  /// Text of the question before cancelling a fast - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'It ends now and is saved as cancelled.'**
  String get healthCancelFastMessage;

  /// Button that closes the question and lets the fast go on - Used in: fasting_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Keep fasting'**
  String get healthKeepFasting;

  /// What the flag in the title bar does, for screen readers - Used in: health_metric_actions.dart
  ///
  /// In en, this message translates to:
  /// **'Set target'**
  String get healthSetTarget;

  /// Title of the sheet that sets a target; metric is the name of the metric, such as Weight - Used in: health_target_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Target: {metric}'**
  String healthTargetTitle(String metric);

  /// Label of the field with a daily target - Used in: health_target_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Per day'**
  String get healthTargetPerDay;

  /// Below the field of a target - Used in: health_target_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Leave empty for no target.'**
  String get healthTargetHint;

  /// Mark of the value Endurain uses for the day, when several sources have one; keep it short - Used in: health_day_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get healthUsed;

  /// Below the values of one day from several sources - Used in: health_day_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Endurain uses the first source in your order that has a value.'**
  String get healthDaySourcesNote;

  /// Button that opens the order of the sources - Used in: health_day_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Change the order of sources'**
  String get healthChangeOrder;

  /// Title of the page with the sources of health data, and the entry that opens it - Used in: health_night_screen.dart, health_records_screen.dart, health_sources_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get healthSources;

  /// Below the entry that opens the sources - Used in: health_records_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Where your data comes from, and what is used first'**
  String get healthSourcesSubtitle;

  /// Above the order of the sources - Used in: health_sources_screen.dart
  ///
  /// In en, this message translates to:
  /// **'When a day has several values, the first source here that has one is used. This applies to past days too.'**
  String get healthSourcesOrderNote;

  /// Button that saves the order of the sources - Used in: health_sources_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Save order'**
  String get healthSaveOrder;

  /// Short message after saving the order of the sources - Used in: health_sources_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Order saved.'**
  String get healthOrderSaved;

  /// Heading of the list of all sources - Used in: health_sources_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Your sources'**
  String get healthYourSources;

  /// When a source was first seen - Used in: health_sources_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String healthSourceSince(String date);

  /// Title of the sheet with the name of a source, and what the pencil does, for screen readers - Used in: health_source_name_sheet.dart, health_sources_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Rename source'**
  String get healthRenameSource;

  /// Label of the name of a source - Used in: health_source_name_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get healthSourceName;

  /// Below the field with the name of a source - Used in: health_source_name_sheet.dart
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the app\'s own name.'**
  String get healthSourceNameHint;

  /// Sensors screen title and settings tile - Used in: sensor_settings_screen.dart, settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Sensors'**
  String get sensorsTitle;

  /// Settings tile subtitle - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Heart rate monitors and other external sensors'**
  String get sensorsSettingsSubtitle;

  /// Section header for heart-rate sensors - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Heart rate'**
  String get sensorsHeartRateSection;

  /// Intro text explaining external heart-rate sensors - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Pair a Bluetooth heart rate monitor to see your live heart rate.'**
  String get sensorsHeartRateHelp;

  /// Shown when the Bluetooth adapter is off - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off. Turn it on to connect a sensor.'**
  String get sensorsBluetoothOff;

  /// Shown when Bluetooth permission is not granted - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Allow Bluetooth access to connect a sensor.'**
  String get sensorsBluetoothUnauthorized;

  /// Shown when the device has no BLE support - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'This device doesn\'t support Bluetooth Low Energy.'**
  String get sensorsBluetoothUnsupported;

  /// Button to start scanning for sensors - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Scan for sensors'**
  String get sensorsScan;

  /// Status shown while scanning - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Scanning…'**
  String get sensorsScanning;

  /// Button to stop scanning - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get sensorsStopScan;

  /// Empty state when no sensors are discovered - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No heart rate sensors found yet.'**
  String get sensorsNoDevices;

  /// Section header for discovered sensors - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Available sensors'**
  String get sensorsAvailableSection;

  /// Section header for the remembered sensor - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Saved sensor'**
  String get sensorsSavedSection;

  /// Action to connect to a sensor - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get sensorsConnect;

  /// Status shown while connecting - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get sensorsConnecting;

  /// Status shown when a sensor is connected - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get sensorsConnected;

  /// Action to disconnect the sensor - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get sensorsDisconnect;

  /// Action to forget the remembered sensor - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get sensorsForget;

  /// Shown when a connection attempt fails - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect. Try again.'**
  String get sensorsConnectionFailed;

  /// Shown when scan permission is denied - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission is required to find sensors.'**
  String get sensorsPermissionRequired;

  /// Fallback name for an unnamed sensor - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Unknown sensor'**
  String get sensorsUnknownDevice;

  /// Heart rate value with unit - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'{bpm} bpm'**
  String sensorsBpm(String bpm);

  /// Section header for power sensors - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get sensorsPowerSection;

  /// Intro text explaining external power meters - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Pair a Bluetooth power meter to see your live power.'**
  String get sensorsPowerHelp;

  /// Empty state when no power meters are discovered - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No power meters found yet.'**
  String get sensorsNoPowerDevices;

  /// Power value with unit - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'{watts} W'**
  String sensorsWatts(String watts);

  /// Section header for cadence sensors - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Cadence'**
  String get sensorsCadenceSection;

  /// Intro text explaining external cadence sensors - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Pair a Bluetooth cadence sensor to see your live cadence.'**
  String get sensorsCadenceHelp;

  /// Empty state when no cadence sensors are discovered - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'No cadence sensors found yet.'**
  String get sensorsNoCadenceDevices;

  /// Cadence value with unit (revolutions or steps per minute) - Used in: sensor_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'{rpm} rpm'**
  String sensorsRpm(String rpm);

  /// Remote crash reporting section header - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Remote crash reporting'**
  String get diagnosticsRemoteTitle;

  /// Toggle label to enable remote crash reporting - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get diagnosticsRemoteEnable;

  /// Subtitle explaining remote crash reporting - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Send crash and error reports to a diagnostics server. This is separate from local diagnostics; you can enable either, both, or neither.'**
  String get diagnosticsRemoteEnableSubtitle;

  /// Status shown when remote crash reporting is active - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Crash reports are being sent'**
  String get diagnosticsRemoteActive;

  /// Status shown when remote crash reporting is on but this build has no managed diagnostics endpoint - Used in: diagnostics_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Remote crash reporting isn\'t available in this build.'**
  String get diagnosticsRemoteNeedsServer;

  /// Distance in metres - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} m'**
  String unitMeter(String value);

  /// Distance in kilometres - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} km'**
  String unitKilometer(String value);

  /// Elevation in feet - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} ft'**
  String unitFoot(String value);

  /// Distance in miles - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} mi'**
  String unitMile(String value);

  /// Speed in kilometres per hour - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} km/h'**
  String unitKilometersPerHour(String value);

  /// Speed in miles per hour - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} mph'**
  String unitMilesPerHour(String value);

  /// Pace in minutes per kilometre - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} min/km'**
  String unitMinutesPerKilometer(String value);

  /// Pace in minutes per mile - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} min/mi'**
  String unitMinutesPerMile(String value);

  /// Heart rate in beats per minute - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} bpm'**
  String unitBpm(String value);

  /// Power in watts - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} W'**
  String unitWatt(String value);

  /// Cadence in revolutions per minute - Used in: activity_stats_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} rpm'**
  String unitRpm(String value);

  /// Mass in kilograms - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String unitKilogram(String value);

  /// Mass in pounds - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} lb'**
  String unitPound(String value);

  /// Volume in millilitres - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} ml'**
  String unitMilliliter(String value);

  /// Volume in US fluid ounces - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} fl oz'**
  String unitFluidOunce(String value);

  /// Milliseconds, for heart rate variability - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} ms'**
  String unitMilliseconds(String value);

  /// Degrees Celsius - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} °C'**
  String unitDegreeCelsius(String value);

  /// Degrees Fahrenheit - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value} °F'**
  String unitDegreeFahrenheit(String value);

  /// Times per minute, for the breathing rate - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{value}/min'**
  String unitPerMinute(String value);

  /// Duration in hours and minutes - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(String hours, String minutes);

  /// Duration in whole hours - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String durationHours(String hours);

  /// Duration in minutes - Used in: health_value_formatter.dart
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(String minutes);

  /// Units settings entry title - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get unitsTitle;

  /// Units settings entry subtitle - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Distance, speed, elevation, and weight units'**
  String get unitsSubtitle;

  /// Follow-device-region units option - Used in: units_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Follow device region'**
  String get unitsSystemDefault;

  /// Metric units option - Used in: units_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Metric (km, kg)'**
  String get unitsMetric;

  /// Imperial units option - Used in: units_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Imperial (mi, lb)'**
  String get unitsImperial;

  /// Shown when a server redirect would downgrade HTTPS to HTTP - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The server tried to redirect to an insecure connection. The request was blocked to protect your credentials.'**
  String get errorInsecureRedirectRejected;

  /// Shown when a request exceeds the redirect limit - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The server redirected too many times. Check the server address.'**
  String get errorTooManyRedirects;

  /// Settings entry title and screen title for spoken progress announcements - Used in: settings_screen.dart, audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Audio Announcements'**
  String get audioAnnouncementsTitle;

  /// Settings entry subtitle for spoken progress announcements - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Voice updates on distance, time, and pace or speed'**
  String get audioAnnouncementsSubtitle;

  /// Master on/off switch label for spoken progress announcements - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Announce activity progress'**
  String get audioAnnouncementsMasterSwitch;

  /// Master on/off switch subtitle for spoken progress announcements - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Speaks your distance, time, and pace or speed during a recording'**
  String get audioAnnouncementsMasterSwitchSubtitle;

  /// Switch label to duck other audio (music, podcasts) during an announcement - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Lower other audio while speaking'**
  String get audioAnnouncementsDuckSwitch;

  /// Switch subtitle explaining audio ducking - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Temporarily reduces other audio volume during each announcement'**
  String get audioAnnouncementsDuckSwitchSubtitle;

  /// Section header above the list of activity types that announce - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Announce during these activities'**
  String get audioAnnouncementsActivitiesHeader;

  /// Segmented control option to announce by distance interval - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get audioAnnouncementsByDistance;

  /// Segmented control option to announce by time interval - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get audioAnnouncementsByTime;

  /// Subtitle showing the configured distance interval, e.g. "Every 1.0 km" - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Every {value} {unit}'**
  String audioAnnouncementsIntervalDistance(String value, String unit);

  /// Subtitle showing the configured time interval in minutes, e.g. "Every 5 min" - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Every {minutes} min'**
  String audioAnnouncementsIntervalTime(String minutes);

  /// Accessibility label for the button that lowers the announcement interval - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Decrease interval'**
  String get audioAnnouncementsDecreaseInterval;

  /// Accessibility label for the button that raises the announcement interval - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Increase interval'**
  String get audioAnnouncementsIncreaseInterval;

  /// Button that speaks one sample announcement so the user can confirm the device speech engine works - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Play sample'**
  String get audioAnnouncementsPreview;

  /// Shown when the platform rejected the sample announcement request - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Announcement preview is not available on this device'**
  String get audioAnnouncementsPreviewUnavailable;

  /// Footer clarifying that announcement settings take effect at the next recording start, not during an active recording - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Changes apply to your next recording.'**
  String get audioAnnouncementsAppliesNextRecording;

  /// Label of the button and option that show the large stats while recording - Used in: activity_recording_controls.dart, recording_screen_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get recordingViewStats;

  /// Label of the split in progress on the recording screen - Used in: recording_stats_view.dart
  ///
  /// In en, this message translates to:
  /// **'Current split'**
  String get activitySplitCurrent;

  /// Label of the last completed split on the recording screen - Used in: recording_stats_view.dart
  ///
  /// In en, this message translates to:
  /// **'Last split'**
  String get activitySplitLast;

  /// Button that closes the running lap and starts the next one while recording - Used in: activity_recording_controls.dart
  ///
  /// In en, this message translates to:
  /// **'Lap'**
  String get activityLap;

  /// Label of a lap by its number, from 1 - Used in: recording_stats_view.dart, activity_stats_display.dart, activity_lap_summary.dart
  ///
  /// In en, this message translates to:
  /// **'Lap {number}'**
  String activityLapNumber(int number);

  /// Label of the last completed lap on the recording screen - Used in: recording_stats_view.dart
  ///
  /// In en, this message translates to:
  /// **'Last lap'**
  String get activityLapLast;

  /// A lap's moving time and distance on the recording screen - Used in: recording_stats_view.dart
  ///
  /// In en, this message translates to:
  /// **'{duration} · {distance}'**
  String activityLapProgress(String duration, String distance);

  /// A lap's moving time, distance and pace or speed in a list of laps - Used in: activity_lap_summary.dart
  ///
  /// In en, this message translates to:
  /// **'{duration} · {distance} · {paceOrSpeed}'**
  String activityLapSummary(
    String duration,
    String distance,
    String paceOrSpeed,
  );

  /// Heading of the list of laps of a recorded activity - Used in: activity_completion_summary.dart, activity_details_laps.dart
  ///
  /// In en, this message translates to:
  /// **'Laps'**
  String get activityLapsHeading;

  /// Title of the setting that picks what a recording shows when it starts - Used in: settings_screen.dart, recording_screen_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Recording screen'**
  String get recordingScreenSettingsTitle;

  /// Subtitle of the recording screen settings entry - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'What a recording shows when it starts'**
  String get recordingScreenSettingsSubtitle;

  /// Note under the recording screen options - Used in: recording_screen_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Choose the view a new recording starts on. You can switch between the stats and the map at any time; switching does not change this setting.'**
  String get recordingScreenSettingsDescription;

  /// Title of the splits settings page - Used in: settings_screen.dart, split_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Splits'**
  String get splitSettingsTitle;

  /// Subtitle of the splits settings entry - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'How long a split is for each activity'**
  String get splitSettingsSubtitle;

  /// Text at the top of the splits settings page - Used in: split_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Splits are shown while you record, and announcements are spoken at the end of each one.'**
  String get splitSettingsDescription;

  /// Title of the favorite activities settings page - Used in: settings_screen.dart, favorite_activity_types_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Favorite activities'**
  String get favoriteActivitiesSettingsTitle;

  /// Subtitle of the favorite activities settings entry - Used in: settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'The activities listed first'**
  String get favoriteActivitiesSettingsSubtitle;

  /// Text at the top of the favorite activities settings page - Used in: favorite_activity_types_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'These four activities are listed first when you choose an activity, in the app and on your watch. The others are under More activities.'**
  String get favoriteActivitiesSettingsDescription;

  /// Label of one of the four favorite activity slots, by its position (1 to 4) - Used in: favorite_activity_types_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Favorite {position}'**
  String favoriteActivitiesSlot(int position);

  /// Note explaining that announcements are spoken at the end of each split - Used in: audio_announcement_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Announcements are spoken at the end of each split. Set the split length in Splits.'**
  String get audioAnnouncementsSplitNote;

  /// Label of the button and option that show the map while recording - Used in: activity_recording_controls.dart, recording_screen_settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get recordingViewMap;

  /// Spoken sentence template read aloud by the native recorder at each announcement threshold; {distance}/{duration}/{lapMetric}/{overallMetric} are replaced with already-formatted, localized fragments before speech - Used in: audio_announcement_config.dart
  ///
  /// In en, this message translates to:
  /// **'Distance {distance}. Time {duration}. Lap: {lapMetric}. Overall: {overallMetric}.'**
  String audioAnnouncementsSpokenMessage(
    String distance,
    String duration,
    String lapMetric,
    String overallMetric,
  );

  /// Spoken in place of the lap or overall pace in audioAnnouncementsSpokenMessage when it is slower than the slowest pace the app shows (standing still) - Used in: audio_announcement_config.dart
  ///
  /// In en, this message translates to:
  /// **'No pace'**
  String get audioAnnouncementsNoPace;

  /// Spoken pace; value is a duration in words, such as "5 minutes, 30 seconds" per kilometer - Used in: audio_announcement_config.dart
  ///
  /// In en, this message translates to:
  /// **'{value} per kilometer'**
  String audioAnnouncementsPacePerKilometer(String value);

  /// Spoken pace; value is a duration in words, such as "5 minutes, 30 seconds" per mile - Used in: audio_announcement_config.dart
  ///
  /// In en, this message translates to:
  /// **'{value} per mile'**
  String audioAnnouncementsPacePerMile(String value);

  /// Spoken sentence template read aloud by the native recorder when the Lap button closes a lap; {lap} is the lap number and {duration}/{distance}/{lapMetric} are replaced with the lap's already-formatted, localized time, distance and pace or speed before speech - Used in: audio_announcement_config.dart
  ///
  /// In en, this message translates to:
  /// **'Lap {lap}. Time {duration}. Distance {distance}. {lapMetric}.'**
  String audioAnnouncementsSpokenLap(
    String lap,
    String duration,
    String distance,
    String lapMetric,
  );

  /// Error when the server wants to know which app sends health data and the session does not say - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Sign in again to import your health data.'**
  String get errorHealthDataAppIdentityRequired;

  /// Error when daily health data could not be sent - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t import your health data. Please try again.'**
  String get errorHealthDataImportFailed;

  /// Error of one day's value the server refused - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'The server did not accept this value.'**
  String get errorHealthDataRefused;

  /// Error when the account has the most sources of health data the server allows - Used in: error_localizations.dart
  ///
  /// In en, this message translates to:
  /// **'Your account already has health data from as many apps as the server takes. Data from a new app can\'t be imported.'**
  String get errorHealthDataSourceLimit;

  /// Title of the screen that imports steps, sleep, weight and water, and of its entry in Settings - Used in: daily_health_data_screen.dart, settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Daily health data'**
  String get healthDataTitle;

  /// Subtitle of the entry in Settings - Used in: health_data_import_tile.dart, settings_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Import steps, sleep, weight and water'**
  String get healthDataSettingsSubtitle;

  /// Text above the choices the first time; store is Apple Health or Health Connect - Used in: health_data_setup_view.dart
  ///
  /// In en, this message translates to:
  /// **'Choose what Endurain may read from {store} and send to your server. Nothing is sent until you start an import or turn on automatic import.'**
  String healthDataSetupIntro(String store);

  /// What is imported of steps and of water - Used in: health_data_kind_switches.dart
  ///
  /// In en, this message translates to:
  /// **'Total per day'**
  String get healthDataTotalPerDay;

  /// Switch for importing nights and what was measured during them - Used in: health_data_kind_switches.dart
  ///
  /// In en, this message translates to:
  /// **'Sleep and recovery'**
  String get healthDataSleepAndRecovery;

  /// What is imported of a night - Used in: health_data_kind_switches.dart
  ///
  /// In en, this message translates to:
  /// **'Stages, heart rate, resting heart rate, HRV, blood oxygen, breathing and skin temperature of the night'**
  String get healthDataSleepDescription;

  /// What is imported of weight - Used in: health_data_kind_switches.dart
  ///
  /// In en, this message translates to:
  /// **'With body fat, when measured'**
  String get healthDataWeightDescription;

  /// What is imported of weight on Android, where Health Connect also has body water - Used in: health_data_kind_switches.dart
  ///
  /// In en, this message translates to:
  /// **'With body fat and body water, when measured'**
  String get healthDataWeightDescriptionAndroid;

  /// Choice of the days to import - Used in: health_data_range_tile.dart
  ///
  /// In en, this message translates to:
  /// **'How far back'**
  String get healthDataHowFarBack;

  /// Range option - Used in: health_data_label.dart
  ///
  /// In en, this message translates to:
  /// **'Last 90 days'**
  String get healthDataRange90Days;

  /// Text below the choices the first time; server is the address of the user's server - Used in: health_data_kinds_screen.dart, health_data_setup_view.dart
  ///
  /// In en, this message translates to:
  /// **'Sent to {server}. Endurain never changes your {store} data here.'**
  String healthDataSentTo(String server, String store);

  /// Button that asks for access to the health data - Used in: health_data_setup_view.dart
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get healthDataContinue;

  /// Subtitle of the switch for automatic import - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'When the app opens and, if allowed, in the background'**
  String get healthDataAutoSubtitle;

  /// Entry that opens the switches for steps, sleep, weight and water, and the title of their screen - Used in: health_data_available_view.dart, health_data_kinds_screen.dart
  ///
  /// In en, this message translates to:
  /// **'What to import'**
  String get healthDataWhatToImport;

  /// Subtitle when every kind of data is switched off - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Nothing selected'**
  String get healthDataNothingSelected;

  /// Label below the number of days with steps that can be imported; the number is shown above it - Used in: health_data_counts.dart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Day of steps} other {Days of steps}}'**
  String healthDataCountStepDays(int count);

  /// Label below the number of nights that can be imported - Used in: health_data_counts.dart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Night of sleep} other {Nights of sleep}}'**
  String healthDataCountNights(int count);

  /// Label below the number of weights that can be imported - Used in: health_data_counts.dart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Weight reading} other {Weight readings}}'**
  String healthDataCountWeights(int count);

  /// Label below the number of days with water that can be imported - Used in: health_data_counts.dart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Day of water} other {Days of water}}'**
  String healthDataCountWaterDays(int count);

  /// Header of the days that can be imported - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Not imported yet'**
  String get healthDataNotImported;

  /// Steps of a day in a line with its other values - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'{steps, plural, one {{formatted} step} other {{formatted} steps}}'**
  String healthDataStepsValue(int steps, String formatted);

  /// Sleep of a night in a line with the other values of the day - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'{duration} sleep'**
  String healthDataSleepValue(String duration);

  /// Water of a day in a line with its other values - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'{volume} water'**
  String healthDataWaterValue(String volume);

  /// Button that imports the chosen days - Used in: health_data_import_bar.dart
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get healthDataImport;

  /// Button of the empty Health tab; store is Apple Health or Health Connect - Used in: app_screens.dart
  ///
  /// In en, this message translates to:
  /// **'Import from {store}'**
  String healthDataImportFrom(String store);

  /// Button that imports the days listed - Used in: health_data_import_bar.dart
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one {Import {count} day} other {Import {count} days}}'**
  String healthDataImportDays(int count);

  /// How far a running import is - Used in: health_data_import_bar.dart, health_data_import_tile.dart
  ///
  /// In en, this message translates to:
  /// **'Importing: {done} of {total} days'**
  String healthDataImporting(int done, int total);

  /// Button that stops a running import - Used in: health_data_import_bar.dart
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get healthDataStop;

  /// Label of the stop button until the import ends - Used in: health_data_import_bar.dart
  ///
  /// In en, this message translates to:
  /// **'Stopping…'**
  String get healthDataStopping;

  /// Shown when everything on the phone was imported - Used in: health_data_status_tile.dart
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get healthDataUpToDate;

  /// When the last import finished - Used in: health_data_import_tile.dart, health_data_status_tile.dart
  ///
  /// In en, this message translates to:
  /// **'Last import: {dateTime}'**
  String healthDataLastImport(String dateTime);

  /// Title above the reason the last import stopped - Used in: health_data_status_tile.dart
  ///
  /// In en, this message translates to:
  /// **'The last import did not finish'**
  String get healthDataNotFinished;

  /// Shown when the phone returned nothing for the chosen days - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'No health data found in these days.'**
  String get healthDataNoneFound;

  /// Below the message that no data was found, on iPhone - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Endurain\'s access may be off. iOS doesn\'t tell apps when it is.'**
  String get healthDataAccessMayBeOffIos;

  /// Steps for changing the access to daily health data on iPhone - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Open the Health app, tap your profile picture, then Apps and Services, and select Endurain. Turn on the data you want to import.'**
  String get healthDataHowToChangeIos;

  /// The kinds of data that are switched on but that Endurain may not read, on Android - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Not allowed in Health Connect: {kinds}'**
  String healthDataNotAllowed(String kinds);

  /// Why the days end about 30 days ago, on Android - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Health Connect only shares older days if you allow \"Access past data\".'**
  String get healthDataHistoryLimitAndroid;

  /// Why older days are missing, on iPhone - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Older days aren\'t shown because Endurain may read only your recent Health history. To import them, open the Health app, tap your profile picture, then Apps and Services, select Endurain and let it read all your history.'**
  String get healthDataHistoryLimitIos;

  /// Why older days are missing when the server limits them - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Your server takes health data from {date} on.'**
  String healthDataServerLimit(String date);

  /// Tells that only the newest days of a long range are listed - Used in: health_data_available_view.dart
  ///
  /// In en, this message translates to:
  /// **'Days since {date}. Import covers the whole range.'**
  String healthDataReadSoFar(String date);

  /// Shown on the Imported tab before the first import - Used in: health_data_imported_view.dart
  ///
  /// In en, this message translates to:
  /// **'Nothing imported yet.'**
  String get healthDataImportedEmpty;

  /// Shown when Health Connect is missing or too old - Used in: daily_health_data_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Importing health data needs Health Connect. Install or update it to continue.'**
  String get healthDataInstallDescription;

  /// Title shown when the server wants to know the app and the session does not say - Used in: daily_health_data_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Sign in again to import'**
  String get healthDataSignInTitle;

  /// Why signing in again is needed - Used in: daily_health_data_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Your server needs to know which app sends this data. You signed in before Endurain told it.'**
  String get healthDataSignInMessage;

  /// Reassurance above the button that signs out and opens the sign-in screen - Used in: daily_health_data_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Your recordings and settings stay on this phone.'**
  String get healthDataSignInKeepsData;

  /// Button that signs out and opens the sign-in screen - Used in: daily_health_data_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get healthDataSignInButton;

  /// When a night began and ended, or the lowest and highest heart rate during it - Used in: health_data_day_screen.dart
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String healthDataFromTo(String from, String to);

  /// Label of the difference from the usual skin temperature - Used in: health_data_day_screen.dart
  ///
  /// In en, this message translates to:
  /// **'Skin temperature change'**
  String get healthDataSkinTemperatureChange;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'bg',
    'ca',
    'cs',
    'da',
    'de',
    'el',
    'en',
    'es',
    'et',
    'fi',
    'fr',
    'gl',
    'hr',
    'hu',
    'it',
    'lt',
    'lv',
    'nb',
    'nl',
    'pl',
    'pt',
    'ro',
    'sk',
    'sl',
    'sr',
    'sv',
    'tr',
    'uk',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'bg':
      return AppLocalizationsBg();
    case 'ca':
      return AppLocalizationsCa();
    case 'cs':
      return AppLocalizationsCs();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'et':
      return AppLocalizationsEt();
    case 'fi':
      return AppLocalizationsFi();
    case 'fr':
      return AppLocalizationsFr();
    case 'gl':
      return AppLocalizationsGl();
    case 'hr':
      return AppLocalizationsHr();
    case 'hu':
      return AppLocalizationsHu();
    case 'it':
      return AppLocalizationsIt();
    case 'lt':
      return AppLocalizationsLt();
    case 'lv':
      return AppLocalizationsLv();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'sk':
      return AppLocalizationsSk();
    case 'sl':
      return AppLocalizationsSl();
    case 'sr':
      return AppLocalizationsSr();
    case 'sv':
      return AppLocalizationsSv();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
