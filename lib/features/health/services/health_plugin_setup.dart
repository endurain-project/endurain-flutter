import 'package:health/health.dart';

/// Runs [Health.configure], which the `health` plugin asks for before any
/// other call, once for the plugin instance an adapter uses.
class HealthPluginSetup {
  HealthPluginSetup(this._health);

  final Health _health;

  /// The setup, shared by concurrent callers. A failed one is dropped so the
  /// next call tries again instead of every call failing until the app
  /// restarts.
  Future<void>? _setup;

  /// Completes once the plugin is configured, or throws why it could not be.
  Future<void> ensureConfigured() {
    return _setup ??= _health.configure().catchError((
      Object error,
      StackTrace stackTrace,
    ) {
      _setup = null;
      Error.throwWithStackTrace(error, stackTrace);
    });
  }
}
