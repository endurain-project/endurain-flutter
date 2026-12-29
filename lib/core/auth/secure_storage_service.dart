import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/core/utils/scoped_storage_key.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  SecureStorageService({
    FlutterSecureStorage? storage,
    AppPreferencesStore? preferences,
    DiagnosticsRecorder? diagnostics,
  }) : _storage = storage ?? _defaultStorage(),
       _preferences = preferences ?? AppPreferencesStore(),
       _diagnostics = diagnostics;

  final FlutterSecureStorage _storage;

  /// Non-secret mirror of the server URL. Secure storage can lose its contents
  /// when the Android Keystore is unavailable or invalidated; the URL is not
  /// sensitive, so it is kept here as well to survive that.
  final AppPreferencesStore _preferences;

  final DiagnosticsRecorder? _diagnostics;

  /// Builds the production [FlutterSecureStorage] with hardened platform
  /// options rather than relying on package defaults (which can shift between
  /// versions):
  ///
  /// - **Android:** values are stored via Android Keystore-backed AES ciphers
  ///   (the flutter_secure_storage default since v10; the former
  ///   `encryptedSharedPreferences` flag was deprecated in v10 and migrated
  ///   automatically).
  /// - **Apple (iOS/macOS):** `first_unlock_this_device` keychain
  ///   accessibility so tokens are unreadable before the first device unlock
  ///   after boot and never sync to iCloud Keychain or device backups.
  ///
  /// `resetOnError` is disabled on Android. Its default (`true`) makes the
  /// plugin delete stored values whenever a native read or write throws (for
  /// example a transient Keystore failure), which silently wiped the server
  /// configuration and session. A storage failure now surfaces as an
  /// [AppException] instead of erasing data.
  static FlutterSecureStorage _defaultStorage() {
    return const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: false),
      iOptions: IOSOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
      mOptions: MacOsOptions(
        accessibility: KeychainAccessibility.first_unlock_this_device,
      ),
    );
  }

  // Keys for stored values
  static const _serverUrlKey = 'server_url';
  // Written by app versions that kept the username outside the session.
  static const _legacyUsernameKey = 'username';
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _sessionIdKey = 'session_id';
  static const _accessTokenExpiresAtKey = 'access_token_expires_at';
  static const _authSessionKey = 'auth_session_v2';
  static const _deviceIdKeyPrefix = 'device_id';

  // Read a value. Returns null when the key is absent.
  // Throws [AppException] with [AppErrorCode.secureStorageReadFailed] when the
  // platform storage itself is unavailable (e.g. keychain locked, hardware
  // failure) — a distinct condition from a missing key.
  Future<String?> read({required String key}) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      throw AppException(AppErrorCode.secureStorageReadFailed, cause: e);
    }
  }

  // Write a value
  //
  // A first write attempt can fail on Apple platforms when a keychain item for
  // [key] already exists with a different accessibility class than the one
  // configured in [_defaultStorage] (e.g. an item persisted by an older build
  // before `first_unlock_this_device` hardening was adopted). In that case the
  // platform may surface an `errSecDuplicateItem`-style failure because the
  // stale item cannot be updated in place. We self-heal by deleting the
  // existing key and retrying once so upgrading users are not locked out, while
  // still keeping the hardened accessibility for the rewritten value.
  //
  // The keychain cannot replace an item atomically, so the stale value is read
  // first: if the rewrite fails it is put back, and a failed write leaves the
  // key as it was rather than empty.
  Future<void> write({required String key, required String value}) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (error) {
      if (!_isDuplicateKeychainItem(error)) {
        throw AppException(AppErrorCode.secureStorageWriteFailed, cause: error);
      }
      String? previous;
      try {
        previous = await _storage.read(key: key);
      } catch (e) {
        // Without the old value a failed rewrite would lose it: leave the
        // stale item in place.
        throw AppException(AppErrorCode.secureStorageWriteFailed, cause: e);
      }
      try {
        await _storage.delete(key: key);
      } catch (e) {
        throw AppException(AppErrorCode.secureStorageWriteFailed, cause: e);
      }
      try {
        await _storage.write(key: key, value: value);
      } catch (e) {
        if (previous != null) {
          try {
            await _storage.write(key: key, value: previous);
          } catch (_) {
            // Nothing more can be done; the original failure is reported.
          }
        }
        throw AppException(AppErrorCode.secureStorageWriteFailed, cause: e);
      }
    }
  }

  bool _isDuplicateKeychainItem(Object error) {
    // PlatformException.toString() includes its code, message and details, so
    // the numeric keychain status (-25299) is matched there too.
    final message = error.toString().toLowerCase();
    return message.contains('errsecduplicateitem') ||
        message.contains('duplicate item') ||
        message.contains('-25299');
  }

  // Delete a value
  Future<void> delete({required String key}) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      throw AppException(AppErrorCode.secureStorageDeleteFailed, cause: e);
    }
  }

  /// Deletes the values stored under [prefix] for every scope (see
  /// [scopedStorageKey]).
  ///
  /// The platform lists keys only together with their values, so this throws
  /// [AppErrorCode.secureStorageReadFailed] when a stored value is unreadable.
  Future<void> deleteAllScoped({required String prefix}) async {
    final List<String> keys;
    try {
      keys = [
        for (final key in (await _storage.readAll()).keys)
          if (isScopedStorageKeyOf(prefix, key)) key,
      ];
    } catch (e) {
      throw AppException(AppErrorCode.secureStorageReadFailed, cause: e);
    }
    for (final key in keys) {
      await delete(key: key);
    }
  }

  // Server-specific methods
  //
  // The URL is mirrored to [_preferences] so a secure-storage failure or reset
  // does not lose the configured server. Mirror errors never fail the call.
  Future<String?> getServerUrl() async {
    String? secureValue;
    Object? secureError;
    StackTrace? secureStackTrace;
    try {
      secureValue = await read(key: _serverUrlKey);
    } catch (e, stackTrace) {
      secureError = e;
      secureStackTrace = stackTrace;
    }
    if (secureValue != null && secureValue.isNotEmpty) {
      return secureValue;
    }

    String? mirrored;
    try {
      mirrored = await _preferences.read(key: _serverUrlKey);
    } catch (_) {
      mirrored = null;
    }
    if (mirrored != null && mirrored.isNotEmpty) {
      if (secureError != null) {
        // read() wraps platform failures in AppException, so record the wrapped
        // cause's type. Only types are recorded; the text may carry platform
        // detail.
        final cause = secureError is AppException ? secureError.cause : null;
        _diagnostics?.recordBreadcrumbSync(
          DiagnosticsEvents.secureStorageServerUrlFallback,
          details: {'errorType': (cause ?? secureError).runtimeType.toString()},
        );
      }
      return mirrored;
    }
    if (secureError != null) {
      // Rethrow with the original stack; the stored error is typed Object.
      Error.throwWithStackTrace(secureError, secureStackTrace!);
    }
    return secureValue;
  }

  Future<void> setServerUrl(String url) async {
    try {
      await _preferences.write(key: _serverUrlKey, value: url);
    } catch (_) {
      // The mirror is best-effort; secure storage remains authoritative.
    }
    await write(key: _serverUrlKey, value: url);
  }

  // Token-specific methods. Only the pre-v2 credential keys are handled here;
  // the session lives in the `auth_session_v2` blob.
  @visibleForTesting
  Future<String?> getAccessToken() => read(key: _accessTokenKey);
  Future<void> deleteAccessToken() => delete(key: _accessTokenKey);

  @visibleForTesting
  Future<String?> getRefreshToken() => read(key: _refreshTokenKey);
  Future<void> deleteRefreshToken() => delete(key: _refreshTokenKey);

  Future<void> deleteSessionId() => delete(key: _sessionIdKey);

  Future<void> deleteAccessTokenExpiresAt() =>
      delete(key: _accessTokenExpiresAtKey);

  /// The device id the server [origin] issued at an earlier sign-in, sent as
  /// `X-Device-Id` so the server recognizes this app as a known device.
  ///
  /// Kept per origin, so one server's id never reaches another, and kept on
  /// sign-out: it names the device, not the session, and is not a credential.
  Future<String?> getDeviceId(String origin) =>
      read(key: scopedStorageKey(_deviceIdKeyPrefix, origin));

  Future<void> setDeviceId(String origin, String deviceId) =>
      write(key: scopedStorageKey(_deviceIdKeyPrefix, origin), value: deviceId);

  Future<String?> getAuthSession() => read(key: _authSessionKey);

  Future<void> setAuthSession(String session) =>
      write(key: _authSessionKey, value: session);

  Future<void> deleteAuthSession() => delete(key: _authSessionKey);

  /// Purges the individual credential keys and the separate username key
  /// written by app versions before the single `auth_session_v2` blob. Called on every canonical session write so
  /// stale pre-v2 keys never linger in the keychain.
  Future<void> clearLegacyAuthTokens() async {
    await deleteAccessToken();
    await deleteRefreshToken();
    await deleteSessionId();
    await deleteAccessTokenExpiresAt();
    await delete(key: _legacyUsernameKey);
  }

  /// Deletes every value in secure storage.
  ///
  /// Recovery path for an unreadable store (e.g. an invalidated Android
  /// Keystore key). Because `resetOnError` is disabled, such a store would
  /// otherwise keep failing forever; call this only from an explicit user
  /// action that replaces the stored session (sign-in).
  Future<void> resetAll() async {
    try {
      await _storage.deleteAll();
    } catch (e) {
      throw AppException(AppErrorCode.secureStorageDeleteFailed, cause: e);
    }
  }

  /// Deletes every auth key, the session and the pre-v2 credential keys.
  ///
  /// Each key is attempted even when an earlier delete fails, so one stuck
  /// item does not leave the others behind; the first failure is then
  /// rethrown.
  Future<void> clearAuthTokens() async {
    Object? firstError;
    StackTrace? firstStackTrace;
    for (final delete in <Future<void> Function()>[
      deleteAuthSession,
      deleteAccessToken,
      deleteRefreshToken,
      deleteSessionId,
      deleteAccessTokenExpiresAt,
    ]) {
      try {
        await delete();
      } catch (error, stackTrace) {
        firstError ??= error;
        firstStackTrace ??= stackTrace;
      }
    }
    if (firstError != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace!);
    }
  }
}
