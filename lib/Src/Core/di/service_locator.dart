import 'package:get_it/get_it.dart';
import '../config/app_config.dart';
import '../http/http_manager.dart';
import '../../Features/auth/data/remote_auth_repository.dart';
import '../../Features/auth/domain/auth_repository.dart';
import '../../Features/auth/presentation/controllers/auth_controller.dart';

final sl = GetIt.instance;

void setupDependencies(AppConfig config) {
  if (sl.isRegistered<AppConfig>()) return;
  sl.registerSingleton<AppConfig>(config);
  sl.registerLazySingleton<HttpManager>(() => HttpManager(config));
  sl.registerLazySingleton<AuthRepository>(() => RemoteAuthRepository(sl<HttpManager>()));
  sl.registerFactory<AuthController>(() => AuthController(sl<AuthRepository>()));
}
