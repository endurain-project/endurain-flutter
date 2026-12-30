import 'package:endurain/core/auth/secure_storage_service.dart';
import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/core/utils/scoped_storage_key.dart';
import 'package:endurain/features/health/models/health_metric_kind.dart';
import 'package:endurain/features/health/models/health_metric_range.dart';

/// What each profile chose for the import of daily health data.
///
/// The choices are portable preferences. That the import was set up stays in
/// [SecureStorageService], whose Apple items do not migrate in backups: a new
/// phone has not asked for access yet.
class HealthMetricSettingsRepository {
  const HealthMetricSettingsRepository({
    required this._preferences,
    required this._storage,
  });

  static const String _keyKinds = 'health_daily_kinds';
  static const String _keyRange = 'health_daily_range';
  static const String _keyAutoImport = 'health_daily_auto_import';
  static const String _keySetUp = 'health_daily_set_up';

  /// What is switched on before the user chooses. Few people log water, and
  /// those who do may do it in Endurain.
  static const _defaultKinds = {
    HealthMetricKind.steps,
    HealthMetricKind.sleep,
    HealthMetricKind.weight,
  };

  final AppPreferencesStore _preferences;
  final SecureStorageService _storage;

  /// Whether the user chose what to import and was asked for access.
  Future<bool> isSetUp(String profileId) async =>
      await _storage.read(key: scopedStorageKey(_keySetUp, profileId)) ==
      'true';

  Future<void> setSetUp(String profileId) => _storage.write(
    key: scopedStorageKey(_keySetUp, profileId),
    value: 'true',
  );

  /// What the import reads and sends.
  Future<Set<HealthMetricKind>> kinds(String profileId) async {
    final stored = await _preferences.read(
      key: scopedStorageKey(_keyKinds, profileId),
    );
    if (stored == null) return _defaultKinds;
    final names = stored.split(',');
    return {
      for (final kind in HealthMetricKind.values)
        if (names.contains(kind.name)) kind,
    };
  }

  Future<void> setKinds(String profileId, Set<HealthMetricKind> kinds) =>
      _preferences.write(
        key: scopedStorageKey(_keyKinds, profileId),
        value: kinds.map((kind) => kind.name).join(','),
      );

  /// How far back an import the user starts reaches.
  Future<HealthMetricRange> range(String profileId) async {
    final stored = await _preferences.read(
      key: scopedStorageKey(_keyRange, profileId),
    );
    return HealthMetricRange.values.asNameMap()[stored] ??
        HealthMetricRange.last30Days;
  }

  Future<void> setRange(String profileId, HealthMetricRange range) =>
      _preferences.write(
        key: scopedStorageKey(_keyRange, profileId),
        value: range.name,
      );

  /// Whether new data is imported without the user asking.
  Future<bool> isAutoImportEnabled(String profileId) =>
      _preferences.readBool(key: scopedStorageKey(_keyAutoImport, profileId));

  Future<void> setAutoImportEnabled(String profileId, bool enabled) =>
      _preferences.writeBool(
        key: scopedStorageKey(_keyAutoImport, profileId),
        value: enabled,
      );

  /// Deletes the settings of every profile that ever used this device.
  Future<void> clearAll() => Future.wait([
    for (final prefix in [_keyKinds, _keyRange, _keyAutoImport])
      _preferences.deleteAllScoped(prefix: prefix),
    _storage.deleteAllScoped(prefix: _keySetUp),
  ]);
}
