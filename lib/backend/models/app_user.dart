enum AppRole { farmer, mitra, industri }

String appRoleToStorage(AppRole role) {
  switch (role) {
    case AppRole.farmer:
      return 'farmer';
    case AppRole.mitra:
      return 'mitra';
    case AppRole.industri:
      return 'industri';
  }
}

AppRole appRoleFromStorage(String value) {
  switch (value) {
    case 'mitra':
      return AppRole.mitra;
    case 'industri':
      return AppRole.industri;
    case 'farmer':
    default:
      return AppRole.farmer;
  }
}

String appRoleLabel(AppRole role) {
  switch (role) {
    case AppRole.farmer:
      return 'Petani';
    case AppRole.mitra:
      return 'Mitra Pengolah';
    case AppRole.industri:
      return 'Industri';
  }
}

class AppUser {
  final String fullName;
  final String waNumber;
  final String organizationName;
  final AppRole role;
  final String rolePin;
  final DateTime registeredAt;

  const AppUser({
    required this.fullName,
    required this.waNumber,
    required this.organizationName,
    required this.role,
    required this.rolePin,
    required this.registeredAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'fullName': fullName,
      'waNumber': waNumber,
      'organizationName': organizationName,
      'role': appRoleToStorage(role),
      'rolePin': rolePin,
      'registeredAt': registeredAt.toIso8601String(),
    };
  }

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      fullName: json['fullName'] as String? ?? '',
      waNumber: json['waNumber'] as String? ?? '',
      organizationName: json['organizationName'] as String? ?? '',
      role: appRoleFromStorage(json['role'] as String? ?? 'farmer'),
      rolePin: json['rolePin'] as String? ?? '0000',
      registeredAt:
          DateTime.tryParse(json['registeredAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  AppUser copyWith({
    String? fullName,
    String? waNumber,
    String? organizationName,
    AppRole? role,
    String? rolePin,
  }) {
    return AppUser(
      fullName: fullName ?? this.fullName,
      waNumber: waNumber ?? this.waNumber,
      organizationName: organizationName ?? this.organizationName,
      role: role ?? this.role,
      rolePin: rolePin ?? this.rolePin,
      registeredAt: registeredAt,
    );
  }
}
