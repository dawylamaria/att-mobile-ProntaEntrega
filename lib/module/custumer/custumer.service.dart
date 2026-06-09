import 'package:dio/dio.dart';
import 'package:prontaentrega/core/dio_error.dart';
import 'package:prontaentrega/core/system_api.dart';
import 'package:prontaentrega/module/custumer/custumer.model.dart';

class CustumerService {
  static const String _endpoint = '/custumers';

  Future<CustumerModel> create(CustumerModel obj) async {
    try {
      final response = await SystemApi.dio.post(_endpoint, data: obj.toJson());
      return CustumerModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<List<CustumerModel>> listAll() async {
    try {
      final response = await SystemApi.dio.get(_endpoint);
      final data = response.data;
      if (data is! List) return [];
      return data
          .map((e) => CustumerModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<CustumerModel?> getByUsername(String username) async {
    final list = await listAll();
    for (final c in list) {
      if (c.username == username) return c;
    }
    return null;
  }

  Future<CustumerModel> getById(String id) async {
    try {
      final response = await SystemApi.dio.get('$_endpoint/$id');
      return CustumerModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<CustumerModel> update(CustumerModel obj) async {
    if (obj.id == null || obj.id!.isEmpty) throw 'ID inválido.';
    try {
      final response =
          await SystemApi.dio.put('$_endpoint/${obj.id}', data: obj.toJson());
      return CustumerModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
