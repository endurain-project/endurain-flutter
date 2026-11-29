import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/auth/models/account_deletion_requirements.dart';
import 'package:endurain/features/auth/services/account_deletion_service.dart';
import 'package:endurain/shared/state/safe_notifier.dart';

/// State of the delete-account screen: what the deletion needs, and the
/// deletion in flight.
class AccountDeletionController extends SafeNotifier {
  AccountDeletionController({
    required AccountDeletionService service,
    required bool Function() isRecordingInProgress,
    required Future<bool> Function() signOutAndDeleteLocalData,
  }) : _service = service,
       _isRecordingInProgress = isRecordingInProgress,
       _signOutAndDeleteLocalData = signOutAndDeleteLocalData;

  final AccountDeletionService _service;

  /// Whether a recording is active, stopping, or stopped and recoverable; the
  /// local data cannot be deleted then.
  final bool Function() _isRecordingInProgress;

  /// Signs out and deletes the data this device keeps for its users.
  final Future<bool> Function() _signOutAndDeleteLocalData;

  bool _isLoading = true;
  bool _isDeleting = false;
  AccountDeletionRequirements? _requirements;

  /// Whether [load] is still reading what the deletion needs.
  bool get isLoading => _isLoading;

  /// Whether the deletion is in flight.
  bool get isDeleting => _isDeleting;

  /// What the deletion needs; `null` until [load] succeeds.
  AccountDeletionRequirements? get requirements => _requirements;

  /// Reads what the deletion needs. Rethrows the service's `AppException` for
  /// the screen to show.
  Future<void> load() async {
    _isLoading = true;
    notify();
    try {
      _requirements = await _service.loadRequirements();
    } finally {
      _isLoading = false;
      notify();
    }
  }

  /// Deletes the account on the server, then signs out and deletes the data
  /// this device keeps.
  ///
  /// Throws [AppErrorCode.localDataDeleteRecordingInProgress] before reaching
  /// the server while a recording is in progress, since its local data could
  /// not be deleted afterwards. Rethrows the service's `AppException` when
  /// the server refuses; nothing changed then.
  ///
  /// Once the account is deleted, returns the error that kept the local data
  /// from being deleted completely, or `null`.
  Future<Object?> deleteAccount({
    required String password,
    String? mfaCode,
  }) async {
    if (_isRecordingInProgress()) {
      throw const AppException(AppErrorCode.localDataDeleteRecordingInProgress);
    }
    _isDeleting = true;
    notify();
    try {
      await _service.deleteAccount(password: password, mfaCode: mfaCode);
      try {
        // The server already ended the session, so whether its sign-out
        // succeeds says nothing; the local session is cleared either way.
        await _signOutAndDeleteLocalData();
        return null;
      } catch (error) {
        return error;
      }
    } finally {
      _isDeleting = false;
      notify();
    }
  }

  /// See [AccountDeletionService.webAccountSettingsUri].
  Future<Uri> webAccountSettingsUri() => _service.webAccountSettingsUri();
}
