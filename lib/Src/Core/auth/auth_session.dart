class AuthSession {
  AuthSession._();
  static String? token;
  static bool get isAuthenticated => token != null && token!.isNotEmpty;
  static void clear() => token = null;
}
