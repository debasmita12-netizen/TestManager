import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:healthcare_saas/config/constants.dart';
import 'package:healthcare_saas/providers/auth_provider.dart';
import 'package:healthcare_saas/screens/splash_screen.dart';
import 'package:healthcare_saas/screens/login_screen.dart';
import 'package:healthcare_saas/screens/receptionist/receptionist_dashboard.dart';
import 'package:healthcare_saas/screens/receptionist/add_patient_screen.dart';
import 'package:healthcare_saas/screens/receptionist/book_appointment_screen.dart';
import 'package:healthcare_saas/screens/receptionist/appointment_list_screen.dart';
import 'package:healthcare_saas/screens/doctor/doctor_dashboard.dart';
import 'package:healthcare_saas/screens/doctor/doctor_appointments_screen.dart';
import 'package:healthcare_saas/screens/doctor/patient_detail_screen.dart';
import 'package:healthcare_saas/screens/admin/admin_dashboard.dart';
import 'package:healthcare_saas/screens/super_admin/super_admin_dashboard.dart';

class AppRoutes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return _buildRoute(const SplashScreen());

      case '/login':
        return _buildRoute(const LoginScreen());

      case '/dashboard':
        return _buildRoute(const _RoleDashboard());

      case '/admin-dashboard':
        return _buildRoute(const AdminDashboard());

      case '/super-admin-dashboard':
        return _buildRoute(const SuperAdminDashboard());

      case '/add-patient':
        return _buildRoute(const AddPatientScreen());

      case '/book-appointment':
        return _buildRoute(const BookAppointmentScreen());

      case '/appointments':
        return _buildRoute(const AppointmentListScreen());

      case '/doctor-appointments':
        return _buildRoute(const DoctorAppointmentsScreen());

      case '/patient-detail':
        final patientId = settings.arguments as String;
        return _buildRoute(PatientDetailScreen(patientId: patientId));

      default:
        return _buildRoute(
          Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }

  static MaterialPageRoute _buildRoute(Widget page) {
    return MaterialPageRoute(builder: (_) => page);
  }
}

/// Automatically routes to the correct dashboard based on role
class _RoleDashboard extends StatelessWidget {
  const _RoleDashboard();

  @override
  Widget build(BuildContext context) {
    final role = context.watch<AuthProvider>().role;

    switch (role) {
      case UserRole.superAdmin:
        return const SuperAdminDashboard();
      case UserRole.clinicAdmin:
        return const AdminDashboard();
      case UserRole.doctor:
        return const DoctorDashboard();
      case UserRole.receptionist:
        return const ReceptionistDashboard();
      default:
        return const LoginScreen();
    }
  }
}
