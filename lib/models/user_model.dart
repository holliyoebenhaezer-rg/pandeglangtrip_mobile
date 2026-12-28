class UserModel {
  final int id;
  final String name;
  final String email;
  final String role;
  final int? idPengelola;
  final String? phone;
  final String? address;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.idPengelola,
    this.phone,
    this.address,
  });

  bool get isWisatawan => role == 'wisatawan';
  bool get isPengelola => role == 'pengelola';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      role: (json['role'] ?? 'wisatawan').toString(),
      idPengelola: (json['id_pengelola'] as num?)?.toInt(),
      phone: json['phone']?.toString(),
      address: json['address']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'id_pengelola': idPengelola,
    'phone': phone,
    'address': address,
  };
}
