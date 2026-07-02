class User {
  final int id;
  final String name;
  final String email;
  final String role; // admin | petugas | mahasiswa | dosen
  final String? nimNip;
  final String? phone;
  final String? avatar;
  final bool isActive;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.nimNip,
    this.phone,
    this.avatar,
    this.isActive = true,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      nimNip: json['nim_nip'] as String?,
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
      isActive: (json['is_active'] == 1 || json['is_active'] == true),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'nim_nip': nimNip,
      'phone': phone,
      'avatar': avatar,
      'is_active': isActive,
    };
  }

  User copyWith({
    int? id,
    String? name,
    String? email,
    String? role,
    String? nimNip,
    String? phone,
    String? avatar,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      nimNip: nimNip ?? this.nimNip,
      phone: phone ?? this.phone,
      avatar: avatar ?? this.avatar,
      isActive: isActive ?? this.isActive,
    );
  }
}
