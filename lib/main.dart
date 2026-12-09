import 'package:flutter/material.dart';
import 'Src/App/app.dart';
import 'Src/Core/config/app_config.dart';
import 'Src/Core/di/service_locator.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  setupDependencies(config);
  runApp(const CormexB2BApp());
}
