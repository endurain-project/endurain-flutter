import 'package:endurain/core/config/app_config.dart';
import 'package:endurain/core/constants/map_constants.dart';
import 'package:endurain/core/models/server_settings.dart';
import 'package:endurain/core/services/app_preferences_store.dart';
import 'package:endurain/core/utils/scoped_storage_key.dart';
import 'package:endurain/core/utils/validators.dart';
import 'package:flutter/foundation.dart';

/// Signals that the effective tile-server URL may have changed: the server's
/// tile settings were stored, or the active connection (and so the origin-scoped key)
/// changed. Shared by every [MapSettingsRepository] the app builds, so a
/// long-lived map can reload without being rebuilt.
class TileServerUrlChanges extends ChangeNotifier {
  /// Tells listeners to re-read the tile-server URL.
  void notifyChanged() => notifyListeners();
}

/// Reads and persists the map tile source (URL and attribution) the server
/// sets, per server origin.
class MapSettingsRepository {
  const MapSettingsRepository({
    required this._preferences,
    this.config = AppConfig.defaults,
    this.activeConnectionOrigin,
    this.changes,
  });

  static const _tileServerUrlKey = 'tile_server_url';
  static const _tileAttributionKey = 'tile_server_attribution';

  final AppPreferencesStore _preferences;
  final AppConfig config;
  final Future<String?> Function()? activeConnectionOrigin;

  /// Notified after every write, so listeners re-read [getTileServerUrl].
  final TileServerUrlChanges? changes;

  Future<String> getTileServerUrl({String? origin}) async {
    final resolvedOrigin = origin ?? await activeConnectionOrigin?.call();
    if (activeConnectionOrigin != null &&
        (resolvedOrigin == null || resolvedOrigin.isEmpty)) {
      return MapConstants.defaultTileServerUrl;
    }
    final tileUrl = await _preferences.read(key: _keyForOrigin(resolvedOrigin));
    if (tileUrl == null || tileUrl.isEmpty) {
      return MapConstants.defaultTileServerUrl;
    }
    // Re-validate on read: a stored URL can become disallowed after an app
    // update (a tighter allowedTileServerHosts allowlist, or a managed build
    // that now requires HTTPS). Fall back to the default rather than serve a
    // host that current policy rejects.
    if (!_isValidTileServerUrl(tileUrl)) {
      return MapConstants.defaultTileServerUrl;
    }
    return tileUrl;
  }

  /// The attribution text for the tile source stored for [origin], or null
  /// when the default OpenStreetMap source is in use or none was provided.
  Future<String?> getTileAttribution({String? origin}) async {
    final resolvedOrigin = origin ?? await activeConnectionOrigin?.call();
    if (activeConnectionOrigin != null &&
        (resolvedOrigin == null || resolvedOrigin.isEmpty)) {
      return null;
    }
    final url = await getTileServerUrl(origin: resolvedOrigin);
    if (url == MapConstants.defaultTileServerUrl) {
      return null;
    }
    final text = await _preferences.read(
      key: _attributionKeyForOrigin(resolvedOrigin),
    );
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }

  /// Stores the tile source [settings] sets for the server at [origin], so
  /// the map draws what the server's administrator chose.
  ///
  /// The stored values mirror the server: a server that sets no tile URL, or
  /// one this build cannot use, leaves nothing stored and the map uses the
  /// default OpenStreetMap source.
  Future<void> saveFromServerSettings(
    ServerSettings settings, {
    required String origin,
  }) async {
    final url = settings.tileserverUrl?.trim();
    final attribution = settings.tileserverAttribution?.trim();
    final urlKey = _keyForOrigin(origin);
    final attributionKey = _attributionKeyForOrigin(origin);
    if (url == null || !_isValidTileServerUrl(url)) {
      await _preferences.delete(key: urlKey);
      await _preferences.delete(key: attributionKey);
    } else {
      await _preferences.write(key: urlKey, value: url);
      if (attribution == null || attribution.isEmpty) {
        await _preferences.delete(key: attributionKey);
      } else {
        await _preferences.write(key: attributionKey, value: attribution);
      }
    }
    changes?.notifyChanged();
  }

  /// Whether [url] is a tile-server URL the map may use: a well-formed
  /// absolute `http`/`https` URL with a host, whose template has the `{z}`,
  /// `{x}` and `{y}` placeholders and no other placeholder the map cannot fill
  /// (see [Validators.isTileUrlTemplate]), on a host the build allows.
  bool _isValidTileServerUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.isScheme('http') || uri.isScheme('https')) &&
        uri.host.isNotEmpty &&
        Validators.isTileUrlTemplate(url) &&
        config.isTileServerHostAllowed(uri.host) &&
        (!config.isManagedOrigin(url) || uri.isScheme('https'));
  }

  String _attributionKeyForOrigin(String? origin) {
    if (origin == null || origin.isEmpty) return _tileAttributionKey;
    return scopedStorageKey(_tileAttributionKey, origin);
  }

  String _keyForOrigin(String? origin) {
    if (origin == null || origin.isEmpty) return _tileServerUrlKey;
    return scopedStorageKey(_tileServerUrlKey, origin);
  }
}
