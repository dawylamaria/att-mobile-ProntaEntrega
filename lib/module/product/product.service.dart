import 'package:dio/dio.dart';
import 'package:prontaentrega/core/dio_error.dart';
import 'package:prontaentrega/core/system_api.dart';
import 'package:prontaentrega/module/product/product.model.dart';

class ProductService {
  static const String _endpoint = '/products';

  Future<ProductModel> create(ProductModel obj) async {
    try {
      final response = await SystemApi.dio.post(_endpoint, data: obj.toJson());
      return ProductModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<List<ProductModel>> list({
    String? headquartersId,
    String? categoryId,
    String? distributorId,
    String? status,
  }) async {
    try {
      final response = await SystemApi.dio.get(_endpoint);
      final data = response.data;
      if (data is! List) return [];
      final all = data
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return all.where((p) {
        if (headquartersId != null && p.headquartersId != headquartersId) {
          return false;
        }
        if (categoryId != null && p.categoryId != categoryId) {
          return false;
        }
        if (distributorId != null && p.distributorId != distributorId) {
          return false;
        }
        if (status != null && p.status != status) {
          return false;
        }
        return true;
      }).toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<ProductModel> getById(String id) async {
    try {
      final response = await SystemApi.dio.get('$_endpoint/$id');
      return ProductModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<ProductModel> update(ProductModel obj) async {
    if (obj.id == null || obj.id!.isEmpty) throw 'ID inválido.';
    try {
      final response =
          await SystemApi.dio.put('$_endpoint/${obj.id}', data: obj.toJson());
      return ProductModel.fromJson(Map<String, dynamic>.from(response.data));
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
