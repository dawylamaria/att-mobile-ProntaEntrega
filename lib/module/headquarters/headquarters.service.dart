import 'package:dio/dio.dart';
import 'package:prontaentrega/core/dio_error.dart';
import 'package:prontaentrega/core/system_api.dart';
import 'package:prontaentrega/module/headquarters/headquarters.model.dart';

class HeadquartersService {
  static const String _endpoint = '/headquarters';

  Future<HeadquartersModel> create(HeadquartersModel obj) async {
    try {
      final response = await SystemApi.dio.post(_endpoint, data: obj.toJson());
      return HeadquartersModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<List<HeadquartersModel>> listAll({String? distributorId}) async {
    try {
      final response = await SystemApi.dio.get(_endpoint);
      final data = response.data;
      if (data is! List) return [];
      final all = data
          .map(
            (e) => HeadquartersModel.fromJson(Map<String, dynamic>.from(e)),
          )
          .toList();
      if (distributorId == null) return all;
      return all.where((h) => h.distributorId == distributorId).toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<HeadquartersModel> getById(String id) async {
    try {
      final response = await SystemApi.dio.get('$_endpoint/$id');
      return HeadquartersModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<void> update(HeadquartersModel obj) async {
    if (obj.id == null || obj.id!.isEmpty) {
      throw 'ID inválido.';
    }
    try {
      await SystemApi.dio.put('$_endpoint/${obj.id}', data: obj.toJson());
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await SystemApi.dio.delete('$_endpoint/$id');
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
