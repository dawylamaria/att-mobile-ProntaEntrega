import 'package:dio/dio.dart';
import 'package:prontaentrega/core/auth_api.dart';
import 'package:prontaentrega/core/dio_error.dart';

class AuthService {
  Future<Map<String, dynamic>> register({
    required String name,
    required String username,
    required String email,
    required String phoneNumber,
    required String password,
    required String confirmPassword,
    required bool agreement,
  }) async {
    try {
      final response = await AuthApi.dio.post(
        '/auth/register/',
        data: {
          'name': name,
          'username': username,
          'email': email,
          'phone_number': phoneNumber,
          'password': password,
          'confirm_password': confirmPassword,
          'agreement_terms_of_use_privacy_policy': agreement,
        },
      );
      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> login({
    required String login,
    required String password,
  }) async {
    try {
      final response = await AuthApi.dio.post(
        '/auth/login/',
        data: {'login': login, 'password': password},
      );
      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<void> logout() async {
    try {
      await AuthApi.dio.post('/auth/logout/', data: {});
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<Map<String, dynamic>> me() async {
    try {
      final response = await AuthApi.dio.get('/profile/me/');
      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
