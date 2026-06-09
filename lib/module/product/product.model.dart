class ProductStatus {
  ProductStatus._();
  static const String pendente = 'pendente';
  static const String aprovado = 'aprovado';
  static const String reprovado = 'reprovado';
}

class ProductModel {
  final String? id;
  final String name;
  final String? categoryId;
  final String? headquartersId;
  final String? distributorId;
  final int minimumPurchase;
  final double value;
  final int quantity;
  final String status;
  final String? approvalReason;

  const ProductModel({
    this.id,
    required this.name,
    this.categoryId,
    this.headquartersId,
    this.distributorId,
    this.minimumPurchase = 1,
    this.value = 0,
    this.quantity = 0,
    this.status = ProductStatus.pendente,
    this.approvalReason,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id']?.toString(),
      name: (json['name'] ?? '').toString(),
      categoryId: json['categoryId']?.toString(),
      headquartersId: json['headquartersId']?.toString(),
      distributorId: json['distributorId']?.toString(),
      minimumPurchase: _toInt(json['minimumPurchase']),
      value: _toDouble(json['value']),
      quantity: _toInt(json['quantity']),
      status: (json['status'] ?? ProductStatus.pendente).toString(),
      approvalReason: json['approvalReason']?.toString(),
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
      'name': name,
      if (categoryId != null) 'categoryId': categoryId,
      if (headquartersId != null) 'headquartersId': headquartersId,
      if (distributorId != null) 'distributorId': distributorId,
      'minimumPurchase': minimumPurchase,
      'value': value,
      'quantity': quantity,
      'status': status,
      if (approvalReason != null) 'approvalReason': approvalReason,
    };
  }

  ProductModel copyWith({
    String? status,
    String? approvalReason,
  }) {
    return ProductModel(
      id: id,
      name: name,
      categoryId: categoryId,
      headquartersId: headquartersId,
      distributorId: distributorId,
      minimumPurchase: minimumPurchase,
      value: value,
      quantity: quantity,
      status: status ?? this.status,
      approvalReason: approvalReason ?? this.approvalReason,
    );
  }
}
