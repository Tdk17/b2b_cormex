import 'package:flutter/material.dart';
import 'Src/App/app.dart';
import 'Src/Core/api/endpoints.dart';
import 'Src/Core/auth/auth_session.dart';
import 'Src/Core/config/app_config.dart';
import 'Src/Core/di/service_locator.dart';
import 'Src/Core/http/http_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  setupDependencies(config);

  await AuthSession.restore();
  if (AuthSession.isAuthenticated) {
    final http = sl<HttpManager>();
    http.setSessionToken(AuthSession.token);
    try {
      await http.call(Endpoints.authMe);
    } on ApiFailure catch (error) {
      if (error.code == 'UNAUTHENTICATED' || error.code == 'FORBIDDEN') {
        await AuthSession.clear();
        http.setSessionToken(null);
      }
    } catch (_) {
      // Indisponibilidade temporária não apaga a sessão local.
    }
  }
  runApp(const CormexB2BApp());
}
