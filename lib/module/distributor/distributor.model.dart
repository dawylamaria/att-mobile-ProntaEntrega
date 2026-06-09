class DistributorModel {
  final String? id;
  final String name;
  final String username;
  final String email;
  final String phoneNumber;
  final String cnpj;
  final bool agreementTermsOfUsePrivacyPolicy;
  final int deliveryDays;

  const DistributorModel({
    this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.cnpj,
    required this.agreementTermsOfUsePrivacyPolicy,
    this.deliveryDays = 0,
  });

  factory DistributorModel.fromJson(Map<String, dynamic> json) {
    return DistributorModel(
      id: json['id']?.toString(),
      name: (json['name'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phone_number'] ?? '').toString(),
      cnpj: (json['cnpj'] ?? '').toString(),
      agreementTermsOfUsePrivacyPolicy:
          json['agreement_terms_of_use_privacy_policy'] == true,
      deliveryDays: _toInt(json['deliveryDays']),
    );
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
      'username': username,
      'email': email,
      'phone_number': phoneNumber,
      'cnpj': cnpj,
      'agreement_terms_of_use_privacy_policy': agreementTermsOfUsePrivacyPolicy,
      'deliveryDays': deliveryDays,
    };
  }

  DistributorModel copyWith({
    String? id,
    String? name,
    String? username,
    String? email,
    String? phoneNumber,
    String? cnpj,
    bool? agreementTermsOfUsePrivacyPolicy,
    int? deliveryDays,
  }) {
    return DistributorModel(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      cnpj: cnpj ?? this.cnpj,
      agreementTermsOfUsePrivacyPolicy: agreementTermsOfUsePrivacyPolicy ??
          this.agreementTermsOfUsePrivacyPolicy,
      deliveryDays: deliveryDays ?? this.deliveryDays,
    );
  }
}
