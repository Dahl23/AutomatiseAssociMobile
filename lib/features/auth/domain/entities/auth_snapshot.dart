class AuthSnapshot {
  const AuthSnapshot({
    required this.hasAccount,
    required this.isAuthenticated,
    this.email,
  });

  final bool hasAccount;
  final bool isAuthenticated;
  final String? email;

  static const empty = AuthSnapshot(hasAccount: false, isAuthenticated: false);
}
