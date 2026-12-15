class UserModel {
  final int id;
  final String name;
  final String email;
  final String noWa;
  final String alamat;
  final String role; // 'admin' atau 'petani'

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.noWa,
    required this.alamat,
    required this.role,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isPetani => role.toLowerCase() == 'petani';

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: (json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      noWa: (json['no_wa'] ?? json['phone'] ?? '').toString(),
      alamat: (json['alamat'] ?? '-').toString(),
      role: (json['role'] ?? 'petani').toString().toLowerCase(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'no_wa': noWa,
      'alamat': alamat,
      'role': role,
    };
  }
}