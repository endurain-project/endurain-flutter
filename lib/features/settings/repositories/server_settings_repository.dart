import 'package:endurain/core/auth/auth_service.dart';
import 'package:endurain/core/auth/auth_session_store.dart';
import 'package:endurain/core/auth/secure_storage_service.dart';

class StoredServerSettings {
  const StoredServerSettings({required this.serverUrl, required this.username});

  final String? serverUrl;
  final String? username;
}

/// Screen-scoped facade for the server & account settings screen.
///
/// Composes the concerns that screen needs — the stored server URL
/// (`SecureStorageService`), the signed-in account's username
/// (`AuthSessionStore`), logout (`AuthService`), and logout with
/// deleting the local data (injected by the composition root, since it spans
/// other features) — behind one dependency so the screen stays thin. It is deliberately NOT a
/// general-purpose repository: each concern still lives in its own owner. The
/// tile-server URL is a map concern and has its own screen
/// (`TileServerSettingsScreen`).
class ServerSettingsRepository {
  const ServerSettingsRepository({
    required this._storage,
    required AuthService authService,
    required this._sessionStore,
    required this._logoutAndDeleteLocalData,
  }) : _authService = authService;

  final SecureStorageService _storage;
  final AuthService _authService;
  final AuthSessionStore _sessionStore;
  final Future<bool> Function() _logoutAndDeleteLocalData;

  Future<StoredServerSettings> loadSettings() async {
    final serverUrl = await _storage.getServerUrl();
    final username = (await _sessionStore.readSession())?.username;

    return StoredServerSettings(serverUrl: serverUrl, username: username);
  }

  Future<bool> logout() {
    return _authService.logout();
  }

  /// Logs out like [logout], then deletes the data this device keeps for its
  /// users.
  Future<bool> logoutAndDeleteLocalData() => _logoutAndDeleteLocalData();
}
