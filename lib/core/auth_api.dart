import 'package:dio/dio.dart';
import 'package:prontaentrega/core/session.dart';

class AuthApi {
  AuthApi._();

  static const String baseUrl = 'http://localhost:8080/api/v1';

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: const {'Content-Type': 'application/json'},
    ),
  )..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (Session.token != null && Session.token!.isNotEmpty) {
            options.headers['Authorization'] = Session.token;
          }
          return handler.next(options);
        },
      ),
    );
}
