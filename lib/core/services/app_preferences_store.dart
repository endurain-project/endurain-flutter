import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:endurain/core/utils/private_storage_paths.dart';
import 'package:endurain/core/utils/scoped_storage_key.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A simple file-backed key/value store for non-secret application preferences.
///
/// Values are persisted by [PrivateFilePreferencesBackend], outside device
/// backups. Existing values from the pre-0.3 JSON file are imported once on
/// first access.
///
/// Unlike `SecureStorageService`, this store does not use the platform keychain
/// and is suitable for display settings (map tile URL, attribution, color) that
/// do not require hardware-backed encryption. Secret credentials (tokens,
/// passwords) must remain in `SecureStorageService`.
class AppPreferencesStore {
  AppPreferencesStore({
    AppPreferencesBackend? backend,
    Future<Directory> Function()? supportDirectoryProvider,
  }) : _backend =
           backend ??
           (supportDirectoryProvider == null
               ? _defaultBackend
               : PrivateFilePreferencesBackend(
                   supportDirectoryProvider: supportDirectoryProvider,
                 )),
       _supportDirectoryProvider =
           supportDirectoryProvider ?? getApplicationSupportDirectory;

  /// Shared by every store on the default file: each backend caches the
  /// file's values, so two over the same file would overwrite each other's
  /// writes.
  static final PrivateFilePreferencesBackend _defaultBackend =
      PrivateFilePreferencesBackend();

  static const String _fileName = 'preferences.json';
  static const String _migrationKey =
      'endurain.preferences_json_migration_complete';

  /// Written once per install. Preferences are cleared when an iOS app is
  /// uninstalled but keychain items are not, so a missing marker next to a
  /// fresh preference store is how a reinstall is told apart from an upgrade.
  static const String _installMarkerKey = 'endurain.install_marker';

  /// Value of [_installMarkerKey] between [markInstallStarted] and
  /// [markInstalled].
  static const String _installStarted = 'started';

  final AppPreferencesBackend _backend;
  final Future<Directory> Function() _supportDirectoryProvider;

  /// The legacy import, shared by concurrent callers. A failed import is
  /// dropped so the next call retries it instead of every call failing until
  /// the app restarts.
  Future<void>? _migration;

  Future<void> _ensureMigrated() {
    return _migration ??= _migrateLegacyPreferences().catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _migration = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  /// Returns the stored value for [key], or `null` when absent.
  Future<String?> read({required String key}) async {
    await _ensureMigrated();
    return _backend.read(key);
  }

  /// Persists [value] for [key].
  Future<void> write({required String key, required String value}) async {
    await _ensureMigrated();
    await _backend.write(key, value);
  }

  /// Reads a boolean written by [writeBool]: `true` only for the stored text
  /// `true`, [defaultValue] when nothing is stored.
  Future<bool> readBool({
    required String key,
    bool defaultValue = false,
  }) async {
    final stored = await read(key: key);
    return stored == null ? defaultValue : stored == 'true';
  }

  /// Persists [value] as `true` / `false` text.
  Future<void> writeBool({required String key, required bool value}) {
    return write(key: key, value: value ? 'true' : 'false');
  }

  /// Reads an integer clamped to [min]..[max]; [defaultValue] when nothing
  /// valid is stored (absent or malformed).
  Future<int> readClampedInt({
    required String key,
    required int defaultValue,
    required int min,
    required int max,
  }) async {
    final stored = int.tryParse(await read(key: key) ?? '');
    return stored == null ? defaultValue : stored.clamp(min, max);
  }

  /// Persists [value], or removes [key] when [value] is `null`.
  Future<void> writeOrDelete({required String key, String? value}) {
    return value == null ? delete(key: key) : write(key: key, value: value);
  }

  /// Whether this launch is the first of a new install rather than an
  /// upgrade, judged before anything else touches the store.
  ///
  /// `true` when an earlier launch started handling the new install and did
  /// not finish ([markInstallStarted]), and `false` when it did
  /// ([markInstalled]). Without either marker, an existing install
  /// still shows other state: every version since 0.3 records the legacy
  /// import flag on its first preference access, and older ones left the
  /// legacy JSON file behind. Only a store with none of these is fresh.
  /// Does not write anything; call [markInstallStarted] before acting on the
  /// decision and [markInstalled] once that is done.
  Future<bool> isFreshInstall() async {
    final marker = await _backend.read(_installMarkerKey);
    if (marker != null) {
      return marker == _installStarted;
    }
    if (await _backend.read(_migrationKey) != null) {
      return false;
    }
    return (await _loadLegacyValues()).isEmpty;
  }

  /// Records that this launch handles a new install, so a later one still sees
  /// a fresh install when it does not finish: any other use of the store
  /// would make it look like an upgrade.
  Future<void> markInstallStarted() async {
    await _backend.write(_installMarkerKey, _installStarted);
  }

  /// Records that this install has been seen, so later launches never treat
  /// it as fresh.
  Future<void> markInstalled() async {
    await _backend.write(_installMarkerKey, 'true');
  }

  /// Removes [key] from the store. Silently succeeds when absent.
  Future<void> delete({required String key}) async {
    await _ensureMigrated();
    await _backend.delete(key);
  }

  /// Removes the values stored under [prefix] for every scope (see
  /// [scopedStorageKey]).
  Future<void> deleteAllScoped({required String prefix}) async {
    await _ensureMigrated();
    await _backend.deleteWhere((key) => isScopedStorageKeyOf(prefix, key));
  }

  Future<void> _migrateLegacyPreferences() async {
    if (await _backend.read(_migrationKey) != null) {
      return;
    }

    final legacyValues = await _loadLegacyValues();
    for (final entry in legacyValues.entries) {
      if (await _backend.read(entry.key) == null) {
        await _backend.write(entry.key, entry.value);
      }
    }
    await _backend.write(_migrationKey, 'true');
  }

  Future<File> _file() async {
    final dir = await _supportDirectoryProvider();
    return File('${dir.path}${Platform.pathSeparator}$_fileName');
  }

  Future<Map<String, String>> _loadLegacyValues() async {
    try {
      final file = await _file();
      if (!file.existsSync()) {
        return {};
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map) {
        return Map<String, String>.fromEntries(
          decoded.entries
              .where((e) => e.key is String && e.value is String)
              .map((e) => MapEntry(e.key as String, e.value as String)),
        );
      }
    } catch (_) {
      // An unavailable or corrupted legacy file must not block startup.
    }
    return {};
  }
}

/// Boundary around non-secret platform preference storage.
abstract interface class AppPreferencesBackend {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);

  /// Removes every key that passes [test].
  Future<void> deleteWhere(bool Function(String key) test);
}

/// [AppPreferencesBackend] keeping every preference in one JSON file in the
/// private storage directory, which device backups exclude on both platforms.
///
/// Platform preferences cannot be kept out of an iOS backup, and a restored
/// copy would bring back another install's server, settings and install
/// marker. The values earlier versions kept there move into the file on first
/// use and are then removed from the platform store, so later backups no
/// longer carry them. Only text values move: the app only ever stored text
/// there, while the native code keeps its own flags and lists in the same
/// iOS defaults domain.
///
/// Each save writes a staging file that is renamed over the file, so a process
/// killed mid-write keeps the last complete set.
final class PrivateFilePreferencesBackend implements AppPreferencesBackend {
  PrivateFilePreferencesBackend({
    Future<Directory> Function()? supportDirectoryProvider,
  }) : _supportDirectoryProvider =
           supportDirectoryProvider ?? getApplicationSupportDirectory;

  static const String fileName = 'app_preferences.json';
  static const String _stagingSuffix = '.tmp';

  /// Recorded in the file once the platform values have moved, so a value
  /// written to the platform store later is never taken for one of them.
  static const String _movedFromPlatformKey =
      'endurain.platform_preferences_moved';

  final Future<Directory> Function() _supportDirectoryProvider;

  /// The committed values, loaded once and shared by concurrent callers. A
  /// failed load is dropped so the next call retries it.
  Future<Map<String, String>>? _values;

  /// The tail of the save queue: saves run one after another, each starting
  /// from the values the previous one committed.
  Future<void> _saves = Future<void>.value();

  @override
  Future<String?> read(String key) async => (await _load())[key];

  @override
  Future<void> write(String key, String value) {
    return _update((values) => values[key] = value);
  }

  @override
  Future<void> delete(String key) => _update((values) => values.remove(key));

  @override
  Future<void> deleteWhere(bool Function(String key) test) {
    return _update((values) => values.removeWhere((key, _) => test(key)));
  }

  Future<Map<String, String>> _load() {
    return _values ??= _loadAndMovePlatformValues().catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _values = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }

  Future<void> _update(void Function(Map<String, String> values) change) {
    final update = _saves.then((_) async {
      final next = Map.of(await _load());
      change(next);
      await _save(next);
      _values = Future.value(next);
    });
    // The caller gets the failure; the queue only needs to know it finished.
    _saves = update.then<void>((_) {}, onError: (Object _) {});
    return update;
  }

  Future<Map<String, String>> _loadAndMovePlatformValues() async {
    var values = await _readFile();
    if (values.containsKey(_movedFromPlatformKey)) {
      return values;
    }
    final platform = SharedPreferencesAsync();
    final platformValues = {
      for (final entry in (await platform.getAll()).entries)
        if (entry.value case final String value) entry.key: value,
    };
    if (platformValues.isNotEmpty) {
      values = {...platformValues, ...values};
      // Saved before the platform copies go, so a failure in between keeps
      // both and the next load finishes the move.
      await _save(values);
      await platform.clear(allowList: platformValues.keys.toSet());
    }
    values = {...values, _movedFromPlatformKey: 'true'};
    await _save(values);
    return values;
  }

  Future<File> _file() async {
    final directory = privateStorageDirectory(
      await _supportDirectoryProvider(),
    );
    return File('${directory.path}${Platform.pathSeparator}$fileName');
  }

  Future<Map<String, String>> _readFile() async {
    final file = await _file();
    if (!file.existsSync()) {
      return {};
    }
    final decoded = jsonDecode(await file.readAsString());
    if (decoded is! Map || decoded.values.any((value) => value is! String)) {
      throw FormatException('Preferences file is not a map of text', file.path);
    }
    return decoded.cast<String, String>();
  }

  Future<void> _save(Map<String, String> values) async {
    final file = await _file();
    final staging = File('${file.path}$_stagingSuffix');
    await staging.writeAsString(jsonEncode(values), flush: true);
    await staging.rename(file.path);
  }
}
