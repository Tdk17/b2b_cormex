import 'package:signals_flutter/signals_flutter.dart';
import '../../domain/auth_repository.dart';
import '../../../../Core/http/http_manager.dart';

class AuthController {
  AuthController(this._repository);
  final AuthRepository _repository;

  final isSubmitting = signal(false);
  final error = signal<String?>(null);

  Future<AuthenticatedAccount?> login({
    required String username,
    required String password,
  }) async {
    if (isSubmitting.value) return null;
    isSubmitting.value = true;
    error.value = null;
    try {
      return await _repository.login(username: username, password: password);
    } on ApiFailure catch (e) {
      error.value = e.message;
      return null;
    } catch (_) {
      error.value = 'Não foi possível conectar ao servidor.';
      return null;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> signup({
    required String name,
    required String companyName,
    required String email,
    required String password,
  }) async {
    if (isSubmitting.value) return false;
    isSubmitting.value = true;
    error.value = null;
    try {
      await _repository.signup(
        name: name,
        companyName: companyName,
        email: email,
        password: password,
      );
      return true;
    } on ApiFailure catch (e) {
      error.value = e.message;
      return false;
    } catch (_) {
      error.value = 'Não foi possível conectar ao servidor.';
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }
}
