class UserModel {
  final int id;
  final String name;
  final String email;
  final String? role;     // ✅ dibuat nullable
  final String? avatar;  // ✅ sudah benar nullable

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.role,
    this.avatar,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      role: json['role'],       // ✅ boleh null sekarang
      avatar: json['avatar'],  // ✅ boleh null
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'avatar': avatar,
    };
  }
}
