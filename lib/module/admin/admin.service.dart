import 'package:dio/dio.dart';
import 'package:prontaentrega/core/dio_error.dart';
import 'package:prontaentrega/core/system_api.dart';
import 'package:prontaentrega/module/admin/admin.model.dart';

class AdminService {
  static const String _endpoint = '/admins';

  Future<List<AdminModel>> listAll() async {
    try {
      final response = await SystemApi.dio.get(_endpoint);
      final data = response.data;
      if (data is! List) return [];
      return data
          .map((e) => AdminModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<AdminModel?> getByUsername(String username) async {
    final list = await listAll();
    for (final a in list) {
      if (a.username == username) return a;
    }
    return null;
  }
}
