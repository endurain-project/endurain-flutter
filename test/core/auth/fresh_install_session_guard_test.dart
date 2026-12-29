import 'package:endurain/core/auth/fresh_install_session_guard.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryBackend implements AppPreferencesBackend {
  _MemoryBackend([Map<String, String>? initial]) : values = {...?initial};

  final Map<String, String> values;
  bool failWrites = false;

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    if (failWrites) throw StateError('No space left on device');
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<void> deleteWhere(bool Function(String key) test) async =>
      values.removeWhere((key, _) => test(key));
}

/// Secure storage whose wipe fails while [failWipe] is set.
class _FlakySecureStorage extends SecureStorageService {
  _FlakySecureStorage({required super.preferences});

  bool failWipe = true;

  @override
  Future<void> resetAll() {
    if (failWipe) {
      throw const AppException(AppErrorCode.secureStorageDeleteFailed);
    }
    return super.resetAll();
  }
}

void main() {
  const migrationKey = 'endurain.preferences_json_migration_complete';
  const markerKey = 'endurain.install_marker';

  late AppPreferencesStore preferences;
  late _MemoryBackend backend;
  late SecureStorageService secureStorage;

  Future<void> setUpStores(Map<String, String> prefs) async {
    FlutterSecureStorage.setMockInitialValues({'auth_session_v2': 'session'});
    backend = _MemoryBackend(prefs);
    preferences = AppPreferencesStore(backend: backend);
    secureStorage = SecureStorageService(preferences: preferences);
  }

  FreshInstallSessionGuard guard(TargetPlatform platform) {
    return FreshInstallSessionGuard(
      preferences: preferences,
      secureStorage: secureStorage,
      platform: platform,
    );
  }

  test('wipes secure storage on a fresh iOS install and marks it', () async {
    await setUpStores({});

    expect(await guard(TargetPlatform.iOS).run(), isTrue);

    expect(await secureStorage.getAuthSession(), isNull);
    expect(backend.values[markerKey], 'true');
  });

  test('keeps the session of an upgrading iOS install', () async {
    await setUpStores({migrationKey: 'true'});

    expect(await guard(TargetPlatform.iOS).run(), isFalse);

    expect(await secureStorage.getAuthSession(), 'session');
    expect(backend.values[markerKey], 'true');
  });

  test('does not wipe again once the marker exists', () async {
    await setUpStores({});
    await guard(TargetPlatform.iOS).run();
    await secureStorage.setAuthSession('new-session');
    // The first preference access after the wipe records the legacy flag too.
    await preferences.read(key: 'anything');

    expect(await guard(TargetPlatform.iOS).run(), isFalse);

    expect(await secureStorage.getAuthSession(), 'new-session');
  });

  test('tries a failed wipe again at the next launch', () async {
    await setUpStores({});
    final storage = secureStorage = _FlakySecureStorage(
      preferences: preferences,
    );

    await expectLater(
      guard(TargetPlatform.iOS).run(),
      throwsA(isA<AppException>()),
    );
    // The rest of that launch uses the preferences, as an upgrade would have.
    await preferences.write(key: 'app_locale', value: 'en');

    storage.failWipe = false;
    preferences = AppPreferencesStore(backend: backend);
    expect(await guard(TargetPlatform.iOS).run(), isTrue);
    expect(await storage.getAuthSession(), isNull);

    expect(await guard(TargetPlatform.iOS).run(), isFalse);
  });

  test('wipes even when the preferences cannot be written', () async {
    await setUpStores({});
    backend.failWrites = true;

    await expectLater(guard(TargetPlatform.iOS).run(), throwsStateError);

    expect(await secureStorage.getAuthSession(), isNull);
  });

  test('does nothing on other platforms', () async {
    await setUpStores({});

    expect(await guard(TargetPlatform.android).run(), isFalse);

    expect(await secureStorage.getAuthSession(), 'session');
    expect(backend.values.containsKey(markerKey), isFalse);
  });
}
