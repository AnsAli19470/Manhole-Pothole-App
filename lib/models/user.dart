class User {
  final String id;
  final String fullName;
  final String nationalId;
  final String phone;
  final String email;
  final String password;
  final UserRole role;
  final int points;
  final int level;

  User({
    required this.id,
    required this.fullName,
    required this.nationalId,
    required this.phone,
    required this.email,
    required this.password,
    required this.role,
    this.points = 0,
    this.level = 1,
  });

  User copyWith({
    String? id,
    String? fullName,
    String? nationalId,
    String? phone,
    String? email,
    String? password,
    UserRole? role,
    int? points,
    int? level,
  }) {
    return User(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      nationalId: nationalId ?? this.nationalId,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      points: points ?? this.points,
      level: level ?? this.level,
    );
  }
}

enum UserRole { citizen, authority }
