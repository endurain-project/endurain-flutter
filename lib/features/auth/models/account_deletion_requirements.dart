/// What the server needs before it deletes the signed-in account.
class AccountDeletionRequirements {
  const AccountDeletionRequirements({
    required this.hasLocalPassword,
    required this.mfaEnabled,
  });

  /// Whether the account has a password to confirm the deletion with. An
  /// account without one signs in only through an identity provider.
  final bool hasLocalPassword;

  /// Whether an MFA code must accompany the password.
  final bool mfaEnabled;
}
