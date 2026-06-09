class AdminModel {
  final String? id;
  final String name;
  final String username;
  final String email;

  const AdminModel({
    this.id,
    required this.name,
    required this.username,
    required this.email,
  });

  factory AdminModel.fromJson(Map<String, dynamic> json) {
    return AdminModel(
      id: json['id']?.toString(),
      name: (json['name'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null && id!.isNotEmpty) 'id': id,
      'name': name,
      'username': username,
      'email': email,
    };
  }
}
