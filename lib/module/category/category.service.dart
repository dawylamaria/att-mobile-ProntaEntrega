import 'package:dio/dio.dart';
import 'package:prontaentrega/core/dio_error.dart';
import 'package:prontaentrega/core/system_api.dart';
import 'package:prontaentrega/module/category/category.model.dart';

class CategoryService {
  static const String _endpoint = '/categories';

  Future<CategoryModel> create(CategoryModel obj) async {
    try {
      final response = await SystemApi.dio.post(_endpoint, data: obj.toJson());
      return CategoryModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<List<CategoryModel>> listAll() async {
    try {
      final response = await SystemApi.dio.get(_endpoint);
      final data = response.data;
      if (data is! List) return [];
      return data
          .map((e) => CategoryModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<void> update(CategoryModel obj) async {
    if (obj.id == null || obj.id!.isEmpty) throw 'ID inválido.';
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
