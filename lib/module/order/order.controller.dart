import 'package:prontaentrega/core/session.dart';
import 'package:prontaentrega/module/custumer/custumer.controller.dart';
import 'package:prontaentrega/module/distributor/distributor.model.dart';
import 'package:prontaentrega/module/headquarters/headquarters.model.dart';
import 'package:prontaentrega/module/order/order.model.dart';
import 'package:prontaentrega/module/order/order.service.dart';
import 'package:prontaentrega/module/product/product.model.dart';

class OrderController {
  OrderController._();

  static final OrderService _service = OrderService();

  static String _formatIsoDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  static Future<OrderModel> create({
    required ProductModel product,
    required HeadquartersModel headquarters,
    required DistributorModel? distributor,
    required int quantity,
    required String deliveryAddress,
    required String paymentMethod,
  }) async {
    if (quantity < product.minimumPurchase) {
      throw 'Quantidade abaixo do mínimo (${product.minimumPurchase}).';
    }
    if (quantity > product.quantity) {
      throw 'Quantidade indisponível em estoque.';
    }
    if (deliveryAddress.trim().isEmpty) {
      throw 'Informe o endereço de entrega.';
    }

    final totalValue =
        (product.value * quantity) + headquarters.deliveryCost;

    final days = (distributor?.deliveryDays ?? 0) > 0
        ? distributor!.deliveryDays
        : 1;
    final deliveryDate = DateTime.now().add(Duration(days: days));

    String? buyerCnpj;
    try {
      final me = await CustumerController.getCurrent();
      buyerCnpj = me.cnpj;
    } catch (_) {}

    return _service.create(
      OrderModel(
        custumerName: Session.userName ?? '',
        custumerId: Session.userId,
        distributorName: distributor?.name ?? '',
        distributorId: distributor?.id ?? product.distributorId,
        deliveryAddress: deliveryAddress.trim(),
        productQuantity: quantity,
        totalValue: totalValue,
        deliveryDate: _formatIsoDate(deliveryDate),
        deliveryCost: headquarters.deliveryCost,
        headquartersId: headquarters.id,
        productId: product.id,
        productName: product.name,
        status: OrderStatus.pendente,
        paymentMethod: paymentMethod,
        sellerCnpj: distributor?.cnpj,
        buyerCnpj: buyerCnpj,
      ),
    );
  }

  static Future<List<OrderModel>> listForCustumer() =>
      _service.list(custumerId: Session.userId);

  static Future<List<OrderModel>> listForDistributor() =>
      _service.list(distributorId: Session.userId);

  static Future<OrderModel> ship(OrderModel order) async {
    if (order.status != OrderStatus.pendente) {
      throw 'Só é possível enviar pedidos pendentes.';
    }
    return _service.update(order.copyWith(status: OrderStatus.transito));
  }

  static Future<OrderModel> cancel(OrderModel order, String reason) async {
    if (order.status != OrderStatus.pendente) {
      throw 'Só é possível cancelar pedidos pendentes.';
    }
    if (reason.trim().isEmpty) {
      throw 'Informe o motivo do cancelamento.';
    }
    return _service.update(
      order.copyWith(
        status: OrderStatus.cancelado,
        cancellationReason: reason.trim(),
      ),
    );
  }

  static Future<OrderModel> markDelivered(OrderModel order) async {
    if (order.status != OrderStatus.transito) {
      throw 'Só é possível confirmar entrega de pedidos em trânsito.';
    }
    return _service.update(order.copyWith(status: OrderStatus.entregue));
  }
}
