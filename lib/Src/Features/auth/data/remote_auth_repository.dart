import '../../../Core/api/endpoints.dart';
import '../../../Core/http/http_manager.dart';
import '../domain/auth_repository.dart';

class RemoteAuthRepository implements AuthRepository {
  RemoteAuthRepository(this._http);
  final HttpManager _http;

  @override
  Future<AuthenticatedAccount> login({
    required String username,
    required String password,
  }) async {
    final response = await _http.call(Endpoints.authLogin, {
      'username': username,
      'password': password,
    });
    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw const ApiFailure(code: 'INVALID_RESPONSE', message: 'Resposta de autenticação inválida.');
    }
    try {
      return AuthenticatedAccount.fromMap(data);
    } on FormatException {
      throw const ApiFailure(code: 'INVALID_RESPONSE', message: 'Resposta de autenticação inválida.');
    }
  }

  @override
  Future<void> signup({
    required String name,
    required String companyName,
    required String email,
    required String password,
  }) async {
    await _http.call(Endpoints.authSignup, {
      'name': name,
      'companyName': companyName,
      'email': email,
      'password': password,
    });
  }
}
