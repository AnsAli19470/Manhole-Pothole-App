class User {
  final String id;
  final String fullName;
  final String nationalId;
  final String phone;
  final String email;
  final String password;
  final UserRole role;
  /// Saudi citizen vs resident (only when [role] is [UserRole.citizen]).
  final CitizenResidency? residency;
  /// Set by Cloud Function after correct 4-digit email OTP (citizens only).
  final bool emailVerifiedByOtp;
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
    this.residency,
    this.emailVerifiedByOtp = false,
    this.points = 0,
    this.level = 1,
  }) : assert(
         role != UserRole.citizen || residency != null,
         'Citizen accounts must have a residency type',
       );

  User copyWith({
    String? id,
    String? fullName,
    String? nationalId,
    String? phone,
    String? email,
    String? password,
    UserRole? role,
    CitizenResidency? residency,
    bool? emailVerifiedByOtp,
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
      residency: residency ?? this.residency,
      emailVerifiedByOtp: emailVerifiedByOtp ?? this.emailVerifiedByOtp,
      points: points ?? this.points,
      level: level ?? this.level,
    );
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'fullName': fullName,
      'nationalId': nationalId,
      'phone': phone,
      'email': email,
      'role': role.name,
      'residency': residency?.name,
      'emailVerifiedByOtp': emailVerifiedByOtp,
      'points': points,
      'level': level,
    };
  }

  factory User.fromFirestoreCitizen({
    required String uid,
    required Map<String, dynamic> data,
  }) {
    final r = data['residency'] as String?;
    final residency = r == 'citizen'
        ? CitizenResidency.citizen
        : CitizenResidency.resident;
    return User(
      id: uid,
      fullName: data['fullName'] as String? ?? '',
      nationalId: data['nationalId'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      email: data['email'] as String? ?? '',
      password: '',
      role: UserRole.citizen,
      residency: residency,
      emailVerifiedByOtp: data['emailVerifiedByOtp'] as bool? ?? false,
      points: (data['points'] as num?)?.toInt() ?? 0,
      level: (data['level'] as num?)?.toInt() ?? 1,
    );
  }
}

enum UserRole { citizen, authority }

/// Classification from National ID / Iqama (first digit `1` → [citizen]).
enum CitizenResidency { citizen, resident }
