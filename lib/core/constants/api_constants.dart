/// API endpoint constants
class ApiConstants {
  /// Names this app to the server at password sign-in, so the session and what
  /// it uploads can be shown as coming from Endurain Mobile. It is the bundle
  /// id and package name of the phone app; the ids of its watch apps extend it
  /// (`com.endurain.endurain.watchkitapp`).
  static const String appId = 'com.endurain.endurain';

  // Headers
  static const String clientTypeHeader = 'X-Client-Type';
  static const String clientTypeValue = 'mobile';
  static const String authorizationHeader = 'Authorization';
  static const String contentTypeHeader = 'Content-Type';

  /// Precondition of an edit: the entity tag of the version the client read.
  static const String ifMatchHeader = 'If-Match';
  static const String contentTypeJson = 'application/json';
  static const String contentTypeFormUrlEncoded =
      'application/x-www-form-urlencoded';

  /// Header used to make activity uploads idempotent. The client sends a stable
  /// key (the local activity id) that stays constant across retries of the same
  /// activity, so the server answers a repeated upload with the first one's job.
  /// The value is an RFC 9651 string, in double quotes; the server refuses a
  /// bare one with `400`.
  static const String idempotencyKeyHeader = 'Idempotency-Key';

  /// Names this app installation to the server on sign-in, with the id the
  /// server returned as `device_id` at an earlier sign-in.
  static const String deviceIdHeader = 'X-Device-Id';

  // Response headers of a `202` and of a job read.
  static const String contentLocationHeader = 'content-location';
  static const String retryAfterHeader = 'retry-after';

  // Request timeouts
  static const Duration defaultRequestTimeout = Duration(seconds: 30);

  /// How long an upload may go without sending more of its file, or, once
  /// the file is sent, without the server answering.
  static const Duration uploadIdleTimeout = Duration(seconds: 120);

  /// The largest response body `BaseHttpClient` reads. Its answers are small
  /// JSON documents; a larger body is refused instead of buffered.
  static const int maxResponseBytes = 8 * 1024 * 1024;

  /// Maximum redirect hops followed by `RedirectPolicyClient`. Matches the
  /// `dart:io` default so behaviour is unchanged for well-behaved servers.
  static const int maxRedirects = 5;

  // SSO PKCE flow TTL — flows older than this are rejected on exchange.
  static const Duration ssoPkceTtl = Duration(minutes: 10);

  // Multipart field name for activity uploads. Endpoint paths live in
  // ApiEndpoints, which derives them from AppConfig.apiBasePath.
  static const String activityUploadFieldName = 'file';

  /// Query parameters of an activity upload that name the app that recorded
  /// the activity, when it is not Endurain.
  static const String originAppParameter = 'origin_app';
  static const String originNameParameter = 'origin_name';
}
