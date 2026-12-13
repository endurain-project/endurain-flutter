import 'package:endurain/core/auth/server_version_service.dart';
import 'package:endurain/core/diagnostics/diagnostics_service.dart';
import 'package:endurain/core/models/server_version.dart';
import 'package:endurain/shared/state/safe_notifier.dart';
import 'package:flutter/foundation.dart';

/// Whether the signed-in server runs a release this app supports.
///
/// App-lifetime: the root re-checks at launch, on every resume and after a
/// sign-in, and clears it at sign-out, so the banner it drives follows the
/// server being updated. Uploads ask through [ensureSupported] before
/// sending, so they wait for the update instead of failing.
class ServerCompatibilityController extends SafeNotifier {
  ServerCompatibilityController({
    required this._serverVersionService,
    this._onSupportRestored,
    DiagnosticsRecorder? diagnostics,
  }) : _diagnostics = diagnostics ?? const NoopDiagnosticsRecorder();

  final ServerVersionService _serverVersionService;

  /// Runs when a check finds that a server this app did not support has been
  /// updated, so the uploads held meanwhile start at once rather than at the
  /// next resume.
  final VoidCallback? _onSupportRestored;
  final DiagnosticsRecorder _diagnostics;

  ServerVersion? _unsupportedVersion;
  Future<void>? _inFlight;

  /// Bumped by [clear], so a check that started for an earlier session does
  /// not apply its answer, and the next [check] does not join it.
  int _epoch = 0;

  /// The signed-in server's version when it is older than this app supports,
  /// otherwise `null`.
  ServerVersion? get unsupportedVersion => _unsupportedVersion;

  /// Reads the stored server's version. A check already under way is joined.
  /// A version that cannot be read (offline, a refused request) leaves what
  /// was known, so a passing failure neither shows nor hides the warning.
  Future<void> check() {
    if (_inFlight case final running?) return running;
    late final Future<void> pass;
    pass = _check().whenComplete(() {
      if (identical(_inFlight, pass)) _inFlight = null;
    });
    return _inFlight = pass;
  }

  Future<void> _check() async {
    final epoch = _epoch;
    final ServerVersion version;
    try {
      version = await _serverVersionService.getServerVersion();
    } catch (error) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.serverVersionCheckFailed,
        details: diagnosticErrorDetails(error),
      );
      return;
    }
    if (epoch != _epoch || isDisposed) return;
    final unsupported = version.isSupported ? null : version;
    if (unsupported != null) {
      _diagnostics.recordBreadcrumbSync(
        DiagnosticsEvents.serverVersionUnsupported,
        details: {'version': unsupported.toString()},
      );
    }
    if (unsupported == _unsupportedVersion) return;
    final restored = unsupported == null;
    _unsupportedVersion = unsupported;
    notify();
    if (restored) _onSupportRestored?.call();
  }

  /// [check]s, then throws the `serverVersionUnsupported` failure while the
  /// server is older than this app supports.
  Future<void> ensureSupported() async {
    await check();
    final version = _unsupportedVersion;
    if (version != null) {
      throw ServerVersionService.unsupported(version);
    }
  }

  /// Forgets the server, at sign-out or session end.
  void clear() {
    _epoch++;
    _inFlight = null;
    if (_unsupportedVersion == null) return;
    _unsupportedVersion = null;
    notify();
  }
}
