import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'Src/App/app.dart';
import 'Src/Core/config/app_config.dart';
import 'Src/Core/http/http_manager.dart';

final sl = GetIt.instance;

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  sl.registerSingleton<AppConfig>(config);
  sl.registerLazySingleton<HttpManager>(() => HttpManager(config));
  runApp(const CormexB2BApp());
}
