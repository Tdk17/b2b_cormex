import 'package:dio/dio.dart';
import '../config/app_config.dart';

class HttpManager {
  HttpManager(AppConfig config)
      : _config = config,
        _dio = Dio(BaseOptions(
          baseUrl: config.parseServerUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 30),
          headers: {
            'X-Parse-Application-Id': config.parseApplicationId,
            'Content-Type': 'application/json',
          },
        ));

  final AppConfig _config;
  final Dio _dio;
  String? _sessionToken;

  void setSessionToken(String? token) => _sessionToken = token;

  Future<Map<String, dynamic>> call(
    String functionName, [
    Map<String, dynamic> body = const {},
  ]) async {
    if (!_config.isConfigured) {
      throw const ApiFailure(
        code: 'CONFIGURATION_ERROR',
        message: 'Configure o ambiente Parse antes de conectar o sistema.',
      );
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/functions/$functionName',
        data: body,
        options: Options(headers: {
          if (_sessionToken != null) 'X-Parse-Session-Token': _sessionToken!,
        }),
      );
      final result = response.data?['result'];
      if (result is! Map<String, dynamic>) {
        throw const ApiFailure(
          code: 'UNEXPECTED_RESPONSE',
          message: 'O servidor retornou uma resposta inesperada.',
        );
      }
      if (result['ok'] != true) {
        final error = result['error'];
        if (error is Map<String, dynamic>) {
          throw ApiFailure(
            code: error['code']?.toString() ?? 'REQUEST_FAILED',
            message: error['message']?.toString() ?? 'Não foi possível concluir a operação.',
            correlationId: error['correlationId']?.toString(),
          );
        }
        throw const ApiFailure(
          code: 'REQUEST_FAILED',
          message: 'Não foi possível concluir a operação.',
        );
      }
      return result;
    } on DioException catch (error) {
      final payload = error.response?.data;
      if (payload is Map<String, dynamic> && payload['error'] is Map<String, dynamic>) {
        final parseError = payload['error'] as Map<String, dynamic>;
        throw ApiFailure(
          code: parseError['code']?.toString() ?? 'NETWORK_ERROR',
          message: parseError['error']?.toString() ?? 'Falha de comunicação com o servidor.',
        );
      }
      throw const ApiFailure(
        code: 'NETWORK_ERROR',
        message: 'Falha de comunicação. Tente novamente.',
      );
    }
  }
}

class ApiFailure implements Exception {
  const ApiFailure({required this.code, required this.message, this.correlationId});
  final String code;
  final String message;
  final String? correlationId;
  @override
  String toString() => message;
}
