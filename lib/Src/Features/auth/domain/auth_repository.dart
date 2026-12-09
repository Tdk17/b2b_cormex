class AuthenticatedAccount {
  const AuthenticatedAccount({
    required this.sessionToken,
    required this.userId,
    required this.companyId,
    required this.role,
  });

  final String sessionToken;
  final String userId;
  final String companyId;
  final String role;

  factory AuthenticatedAccount.fromMap(Map<String, dynamic> data) {
    final user = data['user'];
    final company = data['company'];
    final membership = data['membership'];
    if (data['sessionToken'] is! String ||
        user is! Map<String, dynamic> ||
        company is! Map<String, dynamic> ||
        membership is! Map<String, dynamic>) {
      throw const FormatException('Resposta de autenticação incompleta.');
    }
    return AuthenticatedAccount(
      sessionToken: data['sessionToken'] as String,
      userId: user['id']?.toString() ?? '',
      companyId: company['id']?.toString() ?? '',
      role: membership['role']?.toString() ?? '',
    );
  }
}

abstract interface class AuthRepository {
  Future<AuthenticatedAccount> login({
    required String username,
    required String password,
  });

  Future<void> signup({
    required String name,
    required String companyName,
    required String email,
    required String password,
  });
}
