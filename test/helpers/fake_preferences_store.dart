import 'dart:io';

import 'package:endurain/core/services/app_preferences_store.dart';

/// An in-memory [AppPreferencesStore] for use in widget tests.
class FakePreferencesStore extends AppPreferencesStore {
  FakePreferencesStore() : this._(_InMemoryPreferencesBackend());

  FakePreferencesStore._(this._backend) : super(backend: _backend);

  final _InMemoryPreferencesBackend _backend;

  /// Whether every write and delete fails, as on a device with full storage.
  set failWrites(bool value) => _backend.failWrites = value;
}

class _InMemoryPreferencesBackend implements AppPreferencesBackend {
  final Map<String, String> _map = {
    'endurain.preferences_json_migration_complete': 'true',
  };
  bool failWrites = false;

  void _checkWritable() {
    if (failWrites) {
      throw const FileSystemException('No space left on device');
    }
  }

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> write(String key, String value) async {
    _checkWritable();
    _map[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    _checkWritable();
    _map.remove(key);
  }

  @override
  Future<void> deleteWhere(bool Function(String key) test) async {
    _checkWritable();
    _map.removeWhere((key, _) => test(key));
  }
}
