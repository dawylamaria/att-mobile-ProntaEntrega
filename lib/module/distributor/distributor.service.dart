import 'package:dio/dio.dart';
import 'package:prontaentrega/core/dio_error.dart';
import 'package:prontaentrega/core/system_api.dart';
import 'package:prontaentrega/module/distributor/distributor.model.dart';

class DistributorService {
  static const String _endpoint = '/distributors';

  Future<DistributorModel> create(DistributorModel obj) async {
    try {
      final response = await SystemApi.dio.post(_endpoint, data: obj.toJson());
      return DistributorModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<List<DistributorModel>> listAll() async {
    try {
      final response = await SystemApi.dio.get(_endpoint);
      final data = response.data;
      if (data is! List) return [];
      return data
          .map((e) => DistributorModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<DistributorModel?> getByUsername(String username) async {
    final list = await listAll();
    for (final d in list) {
      if (d.username == username) return d;
    }
    return null;
  }

  Future<DistributorModel> getById(String id) async {
    try {
      final response = await SystemApi.dio.get('$_endpoint/$id');
      return DistributorModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<DistributorModel> update(DistributorModel obj) async {
    if (obj.id == null || obj.id!.isEmpty) throw 'ID inválido.';
    try {
      final response =
          await SystemApi.dio.put('$_endpoint/${obj.id}', data: obj.toJson());
      return DistributorModel.fromJson(
        Map<String, dynamic>.from(response.data),
      );
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
