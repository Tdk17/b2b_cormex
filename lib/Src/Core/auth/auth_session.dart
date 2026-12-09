import '../storage/session_storage.dart';

class AuthSession {
  AuthSession._();

  static final _storage = SessionStorage();
  static String? token;

  static bool get isAuthenticated => token != null && token!.isNotEmpty;

  static Future<void> restore() async {
    token = _storage.readToken();
  }

  static Future<void> persist() async {
    final value = token;
    if (value == null || value.isEmpty) {
      _storage.clear();
    } else {
      _storage.writeToken(value);
    }
  }

  static Future<void> clear() async {
    token = null;
    _storage.clear();
  }
}
