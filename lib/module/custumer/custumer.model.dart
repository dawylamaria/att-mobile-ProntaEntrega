class CustumerModel {
  final String? id;
  final String name;
  final String username;
  final String email;
  final String phoneNumber;
  final String address;
  final String cnpj;
  final bool agreementTermsOfUsePrivacyPolicy;

  const CustumerModel({
    this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phoneNumber,
    required this.address,
    required this.cnpj,
    required this.agreementTermsOfUsePrivacyPolicy,
  });

  factory CustumerModel.fromJson(Map<String, dynamic> json) {
    return CustumerModel(
      id: json['id']?.toString(),
      name: (json['name'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phoneNumber: (json['phone_number'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      cnpj: (json['cnpj'] ?? '').toString(),
      agreementTermsOfUsePrivacyPolicy:
          json['agreement_terms_of_use_privacy_policy'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,
      'name': name,
      'username': username,
      'email': email,
      'phone_number': phoneNumber,
      'address': address,
      'cnpj': cnpj,
      'agreement_terms_of_use_privacy_policy': agreementTermsOfUsePrivacyPolicy,
    };
  }

  CustumerModel copyWith({
    String? id,
    String? name,
    String? username,
    String? email,
    String? phoneNumber,
    String? address,
    String? cnpj,
    bool? agreementTermsOfUsePrivacyPolicy,
  }) {
    return CustumerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      cnpj: cnpj ?? this.cnpj,
      agreementTermsOfUsePrivacyPolicy: agreementTermsOfUsePrivacyPolicy ??
          this.agreementTermsOfUsePrivacyPolicy,
    );
  }
}
