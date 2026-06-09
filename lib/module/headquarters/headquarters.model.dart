class HeadquartersModel {
  final String? id;
  final String name;
  final double deliveryCost;
  final String address;
  final String? distributorId;

  const HeadquartersModel({
    this.id,
    required this.name,
    required this.deliveryCost,
    required this.address,
    this.distributorId,
  });

  factory HeadquartersModel.fromJson(Map<String, dynamic> json) {
    return HeadquartersModel(
      id: json['id']?.toString(),
      name: (json['name'] ?? '').toString(),
      deliveryCost: _toDouble(json['deliveryCost']),
      address: (json['address'] ?? '').toString(),
      distributorId: json['distributorId']?.toString(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0;
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,
      'name': name,
      'deliveryCost': deliveryCost,
      'address': address,
      if (distributorId != null) 'distributorId': distributorId,
    };
  }

  HeadquartersModel copyWith({
    String? id,
    String? name,
    double? deliveryCost,
    String? address,
    String? distributorId,
  }) {
    return HeadquartersModel(
      id: id ?? this.id,
      name: name ?? this.name,
      deliveryCost: deliveryCost ?? this.deliveryCost,
      address: address ?? this.address,
      distributorId: distributorId ?? this.distributorId,
    );
  }
}
