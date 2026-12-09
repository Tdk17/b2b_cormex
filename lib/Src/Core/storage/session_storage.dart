import 'dart:js_interop';
import 'package:web/web.dart' as web;

class SessionStorage {
  static const _tokenKey = 'cormex_b2b_session_token';

  String? readToken() => web.window.sessionStorage.getItem(_tokenKey.toJS)?.toDart;

  void writeToken(String token) {
    web.window.sessionStorage.setItem(_tokenKey.toJS, token.toJS);
  }

  void clear() {
    web.window.sessionStorage.removeItem(_tokenKey.toJS);
  }
}
