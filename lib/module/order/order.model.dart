class OrderStatus {
  OrderStatus._();
  static const String pendente = 'pendente';
  static const String transito = 'transito';
  static const String cancelado = 'cancelado';
  static const String entregue = 'entregue';
}

class PaymentMethod {
  PaymentMethod._();
  static const String pix = 'pix';
  static const String credito = 'credito';
  static const String debito = 'debito';
  static const String boleto = 'boleto';

  static String label(String method) {
    switch (method) {
      case pix:
        return 'PIX';
      case credito:
        return 'Cartão de Crédito';
      case debito:
        return 'Cartão de Débito';
      case boleto:
        return 'Boleto';
      default:
        return method;
    }
  }
}

class OrderModel {
  final String? id;
  final String custumerName;
  final String distributorName;
  final String deliveryAddress;
  final int productQuantity;
  final double totalValue;
  final String deliveryDate;
  final double deliveryCost;
  final String? custumerId;
  final String? distributorId;
  final String? headquartersId;
  final String? productId;
  final String? productName;
  final String status;
  final String? cancellationReason;
  final String paymentMethod;
  final String? sellerCnpj;
  final String? buyerCnpj;

  const OrderModel({
    this.id,
    required this.custumerName,
    required this.distributorName,
    required this.deliveryAddress,
    required this.productQuantity,
    required this.totalValue,
    required this.deliveryDate,
    required this.deliveryCost,
    this.custumerId,
    this.distributorId,
    this.headquartersId,
    this.productId,
    this.productName,
    this.status = OrderStatus.pendente,
    this.cancellationReason,
    this.paymentMethod = PaymentMethod.pix,
    this.sellerCnpj,
    this.buyerCnpj,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString(),
      custumerName: (json['custumerName'] ?? '').toString(),
      distributorName: (json['distributorName'] ?? '').toString(),
      deliveryAddress: (json['deliveryAddress'] ?? '').toString(),
      productQuantity: _toInt(json['productQuantity']),
      totalValue: _toDouble(json['totalValue']),
      deliveryDate: (json['deliveryDate'] ?? '').toString(),
      deliveryCost: _toDouble(json['deliveryCost']),
      custumerId: json['custumerId']?.toString(),
      distributorId: json['distributorId']?.toString(),
      headquartersId: json['headquartersId']?.toString(),
      productId: json['productId']?.toString(),
      productName: json['productName']?.toString(),
      status: (json['status'] ?? OrderStatus.pendente).toString(),
      cancellationReason: json['cancellationReason']?.toString(),
      paymentMethod: (json['paymentMethod'] ?? PaymentMethod.pix).toString(),
      sellerCnpj: json['sellerCnpj']?.toString(),
      buyerCnpj: json['buyerCnpj']?.toString(),
    );
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,
      'custumerName': custumerName,
      'distributorName': distributorName,
      'deliveryAddress': deliveryAddress,
      'productQuantity': productQuantity,
      'totalValue': totalValue,
      'deliveryDate': deliveryDate,
      'deliveryCost': deliveryCost,
      if (custumerId != null) 'custumerId': custumerId,
      if (distributorId != null) 'distributorId': distributorId,
      if (headquartersId != null) 'headquartersId': headquartersId,
      if (productId != null) 'productId': productId,
      if (productName != null) 'productName': productName,
      'status': status,
      if (cancellationReason != null) 'cancellationReason': cancellationReason,
      'paymentMethod': paymentMethod,
      if (sellerCnpj != null) 'sellerCnpj': sellerCnpj,
      if (buyerCnpj != null) 'buyerCnpj': buyerCnpj,
    };
  }

  OrderModel copyWith({
    String? status,
    String? cancellationReason,
  }) {
    return OrderModel(
      id: id,
      custumerName: custumerName,
      distributorName: distributorName,
      deliveryAddress: deliveryAddress,
      productQuantity: productQuantity,
      totalValue: totalValue,
      deliveryDate: deliveryDate,
      deliveryCost: deliveryCost,
      custumerId: custumerId,
      distributorId: distributorId,
      headquartersId: headquartersId,
      productId: productId,
      productName: productName,
      status: status ?? this.status,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      paymentMethod: paymentMethod,
      sellerCnpj: sellerCnpj,
      buyerCnpj: buyerCnpj,
    );
  }
}
