import 'package:dio/dio.dart';
import 'package:prontaentrega/core/dio_error.dart';
import 'package:prontaentrega/core/system_api.dart';
import 'package:prontaentrega/module/order/order.model.dart';

class OrderService {
  static const String _endpoint = '/orders';

  Future<OrderModel> create(OrderModel obj) async {
    try {
      final response = await SystemApi.dio.post(_endpoint, data: obj.toJson());
      return OrderModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<List<OrderModel>> list({
    String? custumerId,
    String? distributorId,
  }) async {
    try {
      final response = await SystemApi.dio.get(_endpoint);
      final data = response.data;
      if (data is! List) return [];
      final all = data
          .map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return all.where((o) {
        if (custumerId != null && o.custumerId != custumerId) return false;
        if (distributorId != null && o.distributorId != distributorId) {
          return false;
        }
        return true;
      }).toList();
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<OrderModel> getById(String id) async {
    try {
      final response = await SystemApi.dio.get('$_endpoint/$id');
      return OrderModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }

  Future<OrderModel> update(OrderModel obj) async {
    if (obj.id == null || obj.id!.isEmpty) throw 'ID inválido.';
    try {
      final response =
          await SystemApi.dio.put('$_endpoint/${obj.id}', data: obj.toJson());
      return OrderModel.fromJson(Map<String, dynamic>.from(response.data));
    } on DioException catch (e) {
      throw handleDioError(e);
    }
  }
}
