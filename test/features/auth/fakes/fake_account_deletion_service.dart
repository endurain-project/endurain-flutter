import 'package:endurain/core/models/app_exception.dart';
import 'package:endurain/features/auth/models/account_deletion_requirements.dart';
import 'package:endurain/features/auth/services/account_deletion_service.dart';

/// An [AccountDeletionService] that answers from its fields and records the
/// deletions it was asked for.
class FakeAccountDeletionService implements AccountDeletionService {
  FakeAccountDeletionService({
    this.requirements = const AccountDeletionRequirements(
      hasLocalPassword: true,
      mfaEnabled: false,
    ),
    this.loadError,
    this.deleteError,
  });

  final AccountDeletionRequirements requirements;
  final AppException? loadError;
  final AppException? deleteError;
  final List<(String, String?)> deletions = [];
  void Function()? onDelete;

  @override
  Future<AccountDeletionRequirements> loadRequirements() async {
    if (loadError case final error?) throw error;
    return requirements;
  }

  @override
  Future<void> deleteAccount({
    required String password,
    String? mfaCode,
  }) async {
    if (deleteError case final error?) throw error;
    deletions.add((password, mfaCode));
    onDelete?.call();
  }

  @override
  Future<Uri> webAccountSettingsUri() async =>
      Uri.parse('https://example.test/settings/security');
}
