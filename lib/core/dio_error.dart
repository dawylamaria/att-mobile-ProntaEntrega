import 'package:dio/dio.dart';

String handleDioError(DioException e) {
  if (e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout ||
      e.type == DioExceptionType.receiveTimeout ||
      e.type == DioExceptionType.sendTimeout) {
    return 'Falha na conexão com o servidor.';
  }

  final status = e.response?.statusCode;
  final data = e.response?.data;

  if (data is Map) {
    for (final key in ['detail', 'message', 'error']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value;
    }
  } else if (data is String && data.trim().isNotEmpty) {
    return data;
  }

  if (status == 400) return 'Requisição inválida.';
  if (status == 401) return 'Não autenticado.';
  if (status == 403) return 'Sem permissão.';
  if (status == 404) return 'Recurso não encontrado.';
  if (status == 409) return 'Conflito nos dados enviados.';
  if (status != null && status >= 500) return 'Erro interno do servidor.';

  return 'Erro inesperado.';
}
