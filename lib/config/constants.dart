class AppConstants {
  static const String appName = 'HealthCare SaaS';
  static const String appTagline = 'Multi-Clinic Management Platform';

  // Table names
  static const String clinicsTable = 'clinics';
  static const String profilesTable = 'profiles';
  static const String patientsTable = 'patients';
  static const String appointmentsTable = 'appointments';
}

enum UserRole {
  superAdmin('super_admin', 'Super Admin'),
  clinicAdmin('clinic_admin', 'Clinic Admin'),
  receptionist('receptionist', 'Receptionist'),
  doctor('doctor', 'Doctor');

  final String value;
  final String label;
  const UserRole(this.value, this.label);

  static UserRole fromString(String role) {
    return UserRole.values.firstWhere(
      (e) => e.value == role,
      orElse: () => UserRole.receptionist,
    );
  }
}

enum AppointmentStatus {
  scheduled('scheduled', 'Scheduled'),
  completed('completed', 'Completed'),
  cancelled('cancelled', 'Cancelled');

  final String value;
  final String label;
  const AppointmentStatus(this.value, this.label);

  static AppointmentStatus fromString(String status) {
    return AppointmentStatus.values.firstWhere(
      (e) => e.value == status,
      orElse: () => AppointmentStatus.scheduled,
    );
  }
}

enum SubscriptionStatus {
  active('active'),
  inactive('inactive'),
  trial('trial');

  final String value;
  const SubscriptionStatus(this.value);

  static SubscriptionStatus fromString(String status) {
    return SubscriptionStatus.values.firstWhere(
      (e) => e.value == status,
      orElse: () => SubscriptionStatus.trial,
    );
  }
}
