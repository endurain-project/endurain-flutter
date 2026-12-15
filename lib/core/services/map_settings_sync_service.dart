import 'package:endurain/core/auth/server_settings_service.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/services/map_settings_repository.dart';

/// Keeps the stored map tile source in step with the signed-in server, so a
/// tile setting the server's administrator changes reaches the map without
/// signing in again.
class MapSettingsSyncService {
  MapSettingsSyncService({
    required this._serverSettings,
    required this._repository,
    required this._authenticatedOrigin,
    DiagnosticsRecorder? diagnostics,
  }) : _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder();

  final ServerSettingsService _serverSettings;
  final MapSettingsRepository _repository;
  final Future<String?> Function() _authenticatedOrigin;
  final DiagnosticsRecorder _diagnostics;

  /// Reads the signed-in server's settings and stores its tile source. Does
  /// nothing while signed out. Best-effort: a failure (offline, a refused
  /// request, storage) is recorded and the stored source is kept.
  Future<void> sync() async {
    try {
      final origin = await _authenticatedOrigin();
      if (origin == null || origin.isEmpty) return;
      final settings = await _serverSettings.getServerSettings(
        serverUrl: origin,
      );
      await _repository.saveFromServerSettings(settings, origin: origin);
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.mapSettingsSyncFailed,
        details: diagnosticErrorDetails(error),
      );
    }
  }
}
