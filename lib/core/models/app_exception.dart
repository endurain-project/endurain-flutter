enum AppErrorCode {
  /// The server is already deleting this account.
  accountDeletionAlreadyPending,

  /// The account could not be deleted (an unexpected refusal or response).
  accountDeletionFailed,

  /// The account is the server's only administrator, which the server does not
  /// delete.
  accountDeletionLastAdministrator,

  /// What the account needs to confirm its deletion could not be read.
  accountDeletionLoadFailed,

  /// The password or MFA code confirming the deletion was refused.
  accountDeletionStepUpFailed,
  activeActivityStoreReadFailed,
  activeActivityStoreWriteFailed,
  activityGpxCleanupFailed,
  activityGpxFileWriteFailed,
  activityLocalActivityNotFound,
  activityLocalDeleteFailed,
  activityLocalGpxMissing,
  activityLocalLoadFailed,
  activityLocalRecordInvalid,
  activityLocalSaveFailed,
  activityUploadFailed,
  activityUploadNotConfigured,
  fetchProvidersFailed,
  fetchServerSettingsFailed,

  /// The server takes imported health data only from a session that names its
  /// app, and this one was signed in without. Lasts until the user signs in
  /// again.
  healthDataAppIdentityRequired,

  /// The daily health data could not be sent.
  healthDataImportFailed,

  /// The server does not accept a day's value; sending it again gives the same
  /// answer.
  healthDataRefused,

  /// The account already holds health data of the most apps the server takes,
  /// so it refuses that of another one.
  healthDataSourceLimit,

  /// Another device changed the health entry, the targets or the order of the
  /// sources since the user opened them.
  healthEntryChanged,

  /// The user already has an entry for the day they wanted to add one to.
  healthEntryExists,

  /// The server does not accept the values of a health entry.
  healthEntryInvalid,

  /// The fast overlaps another one, or another one is still in progress.
  healthFastOverlaps,
  healthGpxBuildFailed,
  healthImportFailed,
  healthPermissionDenied,
  healthReadFailed,

  /// The health records on the server could not be read.
  healthRecordsLoadFailed,

  /// A change to the health records on the server was refused.
  healthRecordsSaveFailed,
  healthSaveFailed,

  /// The health platform is missing or unsupported (for example Health
  /// Connect is not installed), as opposed to access being denied.
  healthUnavailable,

  /// A redirect tried to downgrade an `https` request to plain `http`.
  /// Refused outright rather than followed, because it is the standard way to
  /// strip TLS before harvesting a credential.
  insecureRedirectRejected,
  insecureTransportNotAllowed,
  invalidTileServerUrl,

  /// Signing out and deleting the local data finished signing out, but some
  /// of the data could not be deleted.
  localDataDeleteFailed,

  /// The local data cannot be deleted while a recording is in progress (or
  /// stopped and recoverable); nothing was signed out or deleted.
  localDataDeleteRecordingInProgress,

  /// A local database was written by a newer app version; this one cannot
  /// read it, so it is left as it is for the newer version.
  localDataFromNewerAppVersion,
  loginError,
  loginFailed,
  mfaVerificationError,
  mfaSessionMissing,
  mfaVerificationFailed,

  /// The server could not be reached, or the connection to it failed (no
  /// network, a refused connection or unknown host, a dropped connection).
  /// [AppException.cause] holds the transport error.
  networkUnavailable,
  noSessionIdReceived,
  notAuthenticated,

  /// The new password was refused at sign-in, usually by the password policy
  /// (the server's problem detail says why). The challenge stays valid.
  passwordChangeFailed,
  pkceVerifierMissingRestartLogin,
  requestTimeout,

  /// The TLS handshake with the server failed: its certificate is not trusted
  /// (self-signed, expired, issued for another host), the device's clock is
  /// wrong, or a network (such as a captive portal) intercepted the
  /// connection. Transient, since the network or the certificate may be fixed
  /// without the app. [AppException.cause] holds the TLS error.
  secureConnectionFailed,
  secureStorageDeleteFailed,
  secureStorageReadFailed,
  secureStorageWriteFailed,

  /// The server refuses every request while it upgrades its stored data to a
  /// new release, which can take hours. Transient: the same request succeeds
  /// once the upgrade is done.
  serverUpgradeInProgress,
  serverUrlNotConfigured,

  /// The server runs a release older than this app supports
  /// (`ServerVersion.minimumSupported`). [AppException.details] carries its
  /// version when it was read. Not transient: it lasts until the server is
  /// updated.
  serverVersionUnsupported,
  sessionExpired,

  /// A choice in the app's settings could not be stored on the device, so the
  /// previous one still applies. [AppException.cause] holds the storage error.
  settingSaveFailed,

  /// A sign-up was refused. [AppException.statusCode] says why: `403`
  /// sign-up is off, `409` the username is taken, `429` rate limited;
  /// otherwise the server's detail.
  signUpFailed,

  /// Sending a sign-up's verification email again was refused. The account
  /// was already created, so the message must not say it was not.
  signUpResendFailed,

  /// The server answered a sign-up `next_step` this app version does not
  /// know, so it cannot tell the user what happens next.
  signUpStepUnsupported,

  /// The server answered a sign-in `next_step` this app version does not
  /// know. The sign-in is abandoned and the user is told to update the app.
  signInStepUnsupported,

  /// The SSO deep-link callback reported a failure. The server-supplied text is
  /// deliberately discarded: the link is attacker-controllable.
  ///
  /// [AppException.details] carries one of the server's documented SSO failure
  /// codes (`sso_email_missing`, …) when the link named one, so the message
  /// can say why without showing attacker-supplied text.
  ssoCallbackFailed,

  /// The server's `allowed_redirect_uris` does not list this app's SSO
  /// callback, so the provider sign-in could not return to the app.
  ssoRedirectNotAllowed,
  ssoTokenExchangeError,
  tokenExchangeFailed,

  /// A request exceeded the redirect budget, which usually means a redirect
  /// loop on the configured server.
  tooManyRedirects,

  /// A token refresh could not be completed due to a transient network or
  /// server condition, but the stored session is still valid. Callers should
  /// treat this as retryable, unlike [sessionExpired], which is terminal.
  transientAuthUnavailable,
  unexpectedResponseFormat,
  unsupportedHttpMethod,
}

/// Single canonical lookup of [AppErrorCode] by its `name`, built once.
///
/// Use this instead of scanning `AppErrorCode.values` per call.
final Map<String, AppErrorCode> _appErrorCodesByName = {
  for (final code in AppErrorCode.values) code.name: code,
};

/// Returns the [AppErrorCode] whose `name` equals [value], or `null` when
/// [value] is null or does not match a known code.
AppErrorCode? appErrorCodeByName(Object? value) =>
    value is String ? _appErrorCodesByName[value] : null;

class AppException implements Exception {
  const AppException(
    this.code, {
    this.details,
    this.cause,
    this.statusCode,
    this.problemType,
    this.isTransient = false,
    this.retryAfter,
  });

  /// [error] itself when it already is an [AppException], otherwise one of
  /// code [fallback] caused by it.
  factory AppException.from(Object error, {required AppErrorCode fallback}) =>
      error is AppException ? error : AppException(fallback, cause: error);

  final AppErrorCode code;
  final String? details;
  final Object? cause;

  /// HTTP status of the failed response, when the failure came from one.
  final int? statusCode;

  /// The RFC 9457 problem `type` of the failed response (for example
  /// `urn:endurain:error:step-up-failed`), when it carried one. Stable across
  /// server releases and languages, unlike [details].
  final String? problemType;

  /// Whether the same call may succeed if retried later (a rate limit, a busy
  /// platform service, a locked device). Callers use it to avoid treating a
  /// passing failure as a lasting one, such as a lost authorization.
  final bool isTransient;

  /// How long the server asked the client to wait before retrying (its
  /// `Retry-After`), when the failed response carried one.
  final Duration? retryAfter;

  @override
  String toString() {
    final parts = [
      code.name,
      if (details != null) details,
      if (cause != null) cause,
    ];
    return parts.join(': ');
  }
}
