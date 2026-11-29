import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/core/models/auth_session.dart';

/// Signs out and deletes what the app stored on this device for the people
/// who used it, so whoever uses the device next does not see their tracks.
///
/// Deleted: the local activities and their GPX tracks, the health-import
/// records and every profile's Health Sync settings, the sessions waiting in
/// the companion-watch inbox and the ledger of those already received, the
/// pre-v0.21 profile aliases, the stored username, and the diagnostics report.
/// Kept: device settings (language, units, map tiles, sensor pairings,
/// recording preferences) and the server URL.
///
/// The steps span the activity, health, watch and account-migration features,
/// so the composition root wires each to its owner. Each owner runs its step
/// behind its own work in progress, so nothing in flight writes data back.
class LocalDataDeletion {
  LocalDataDeletion({
    required this._isRecordingInProgress,
    required this._readActiveProfile,
    required this._signOut,
    required this._discardWatchSessions,
    required this._deleteHealthData,
    required this._deleteActivities,
    required this._clearWatchLedger,
    required this._clearLegacyProfileAliases,
    required this._clearUsername,
    required this._clearDiagnostics,
  });

  /// Whether a recording is active, stopping, or stopped and recoverable;
  /// its track would be stored after the delete.
  final bool Function() _isRecordingInProgress;
  final Future<ConnectionProfile?> Function() _readActiveProfile;

  /// Signs out of the server and clears the local session; returns whether
  /// the server-side sign-out succeeded.
  final Future<bool> Function() _signOut;
  final Future<void> Function() _discardWatchSessions;

  /// Takes the id of the profile that signed out, whose Health Sync settings
  /// may exist without any import.
  final Future<void> Function(String? signedOutProfileId) _deleteHealthData;
  final Future<void> Function() _deleteActivities;
  final Future<void> Function() _clearWatchLedger;
  final Future<void> Function() _clearLegacyProfileAliases;
  final Future<void> Function() _clearUsername;
  final Future<void> Function() _clearDiagnostics;

  /// Signs out, then deletes the local data. Returns whether the server-side
  /// sign-out succeeded; the local session is cleared either way.
  ///
  /// Throws [AppErrorCode.localDataDeleteRecordingInProgress] before doing
  /// anything while a recording is in progress. Otherwise every step runs
  /// even when an earlier one fails, and the first failure is thrown at the
  /// end: the sign-out's own error, or [AppErrorCode.localDataDeleteFailed].
  Future<bool> signOutAndDelete() async {
    if (_isRecordingInProgress()) {
      throw const AppException(AppErrorCode.localDataDeleteRecordingInProgress);
    }
    // Read before signing out, which clears it. An unreadable session must
    // not block the delete; the other profiles' data is still found.
    final profile = await _readActiveProfile().then<ConnectionProfile?>(
      (value) => value,
      onError: (Object _) => null,
    );

    Object? firstError;
    StackTrace? firstStackTrace;
    var signedOutOfServer = false;
    try {
      signedOutOfServer = await _signOut();
    } catch (error, stackTrace) {
      firstError = error;
      firstStackTrace = stackTrace;
    }

    // Watch sessions first: discarding waits for a watch sync in progress,
    // whose activities the activity step then deletes.
    for (final step in <Future<void> Function()>[
      _discardWatchSessions,
      () => _deleteHealthData(profile?.id),
      _deleteActivities,
      _clearWatchLedger,
      _clearLegacyProfileAliases,
      _clearUsername,
      _clearDiagnostics,
    ]) {
      try {
        await step();
      } catch (error, stackTrace) {
        firstError ??= AppException(
          AppErrorCode.localDataDeleteFailed,
          cause: error,
        );
        firstStackTrace ??= stackTrace;
      }
    }

    if (firstError != null) {
      Error.throwWithStackTrace(firstError, firstStackTrace!);
    }
    return signedOutOfServer;
  }
}
