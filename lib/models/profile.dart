import 'package:healthcare_saas/config/constants.dart';

class Profile {
  final String id;
  final UserRole role;
  final String? clinicId;
  final String? fullName;
  final String? email;
  final DateTime? createdAt;

  Profile({
    required this.id,
    required this.role,
    this.clinicId,
    this.fullName,
    this.email,
    this.createdAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      role: UserRole.fromString(json['role'] as String),
      clinicId: json['clinic_id'] as String?,
      fullName: json['full_name'] as String?,
      email: json['email'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'role': role.value,
      'clinic_id': clinicId,
      'full_name': fullName,
      'email': email,
    };
  }

  bool get isSuperAdmin => role == UserRole.superAdmin;
  bool get isClinicAdmin => role == UserRole.clinicAdmin;
  bool get isReceptionist => role == UserRole.receptionist;
  bool get isDoctor => role == UserRole.doctor;

  Profile copyWith({
    String? id,
    UserRole? role,
    String? clinicId,
    String? fullName,
    String? email,
    DateTime? createdAt,
  }) {
    return Profile(
      id: id ?? this.id,
      role: role ?? this.role,
      clinicId: clinicId ?? this.clinicId,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
