class AppConfig {
  const AppConfig({
    required this.environment,
    required this.parseServerUrl,
    required this.parseApplicationId,
  });

  final String environment;
  final String parseServerUrl;
  final String parseApplicationId;

  factory AppConfig.fromEnvironment() => AppConfig(
        environment: const String.fromEnvironment('APP_ENV', defaultValue: 'development'),
        parseServerUrl: const String.fromEnvironment('PARSE_SERVER_URL', defaultValue: ''),
        parseApplicationId: const String.fromEnvironment('PARSE_APPLICATION_ID', defaultValue: ''),
      );

  bool get isConfigured =>
      parseServerUrl.startsWith('https://') && parseApplicationId.isNotEmpty;
}
