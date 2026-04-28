class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role; // 'customer', 'merchant', 'admin'
  final String? avatarUrl;
  final String locale;
  final DateTime createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.avatarUrl,
    this.locale = 'id',
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      role: json['role'] as String? ?? 'customer',
      avatarUrl: json['avatar_url'] as String?,
      locale: json['locale'] as String? ?? 'id',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
      'avatar_url': avatarUrl,
      'locale': locale,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isCustomer => role == 'customer';
  bool get isMerchant => role == 'merchant';
  bool get isAdmin => role == 'admin';

  UserModel copyWith({
    String? name,
    String? phone,
    String? avatarUrl,
    String? locale,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      email: email,
      phone: phone ?? this.phone,
      role: role,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      locale: locale ?? this.locale,
      createdAt: createdAt,
    );
  }
}
