import 'package:endurain/core/services/app_preferences_store.dart';

/// Whether an activity's file is kept on the device after a successful
/// upload.
///
/// A feature toggle rather than a credential, so it is persisted in
/// [AppPreferencesStore] rather than the platform keychain.
class ActivityRetentionSettingsRepository {
  const ActivityRetentionSettingsRepository({required this._preferences});

  /// The stored key keeps the name it had when only GPX files were kept, so
  /// an existing choice still applies.
  static const String retainUploadedFilesKey = 'activity_retain_uploaded_gpx';

  final AppPreferencesStore _preferences;

  Future<bool> isRetainUploadedFilesEnabled() {
    return _preferences.readBool(
      key: retainUploadedFilesKey,
      defaultValue: true,
    );
  }

  Future<void> setRetainUploadedFilesEnabled(bool enabled) {
    return _preferences.writeBool(key: retainUploadedFilesKey, value: enabled);
  }
}
