import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/providers/auth_provider.dart';
import 'package:healthcare_saas/providers/appointment_provider.dart';
import 'package:healthcare_saas/providers/patient_provider.dart';
import 'package:healthcare_saas/widgets/app_drawer.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final clinicId = context.read<AuthProvider>().clinicId;
    if (clinicId == null) return;

    await Future.wait([
      context.read<AppointmentProvider>().loadClinicAppointments(clinicId),
      context.read<PatientProvider>().loadPatients(clinicId),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clinic Admin'),
      ),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Consumer<AuthProvider>(
                builder: (context, auth, _) {
                  return Text(
                    'Welcome, ${auth.profile?.fullName ?? 'Admin'}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  );
                },
              ),
              const SizedBox(height: 4),
              const Text(
                'Clinic Administration Overview',
                style: TextStyle(color: AppTheme.textMedium, fontSize: 14),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: Consumer<PatientProvider>(
                      builder: (context, pat, _) {
                        return _StatCard(
                          title: 'Total Patients',
                          value: '${pat.patients.length}',
                          icon: Icons.people,
                          color: AppTheme.primaryBlue,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Consumer<AppointmentProvider>(
                      builder: (context, appt, _) {
                        return _StatCard(
                          title: 'Appointments',
                          value: '${appt.appointments.length}',
                          icon: Icons.calendar_month,
                          color: AppTheme.success,
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Consumer<AppointmentProvider>(
                      builder: (context, appt, _) {
                        return _StatCard(
                          title: 'Scheduled',
                          value: '${appt.scheduledAppointments.length}',
                          icon: Icons.schedule,
                          color: AppTheme.warning,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Consumer<AppointmentProvider>(
                      builder: (context, appt, _) {
                        return _StatCard(
                          title: 'Completed',
                          value: '${appt.completedAppointments.length}',
                          icon: Icons.check_circle,
                          color: AppTheme.success,
                        );
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              const Text(
                'Management',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 12),
              _ActionTile(
                icon: Icons.person_add,
                title: 'Add Patient',
                subtitle: 'Register a new patient',
                onTap: () => Navigator.pushNamed(context, '/add-patient'),
              ),
              _ActionTile(
                icon: Icons.calendar_month,
                title: 'Book Appointment',
                subtitle: 'Schedule a new appointment',
                onTap: () => Navigator.pushNamed(context, '/book-appointment'),
              ),
              _ActionTile(
                icon: Icons.list_alt,
                title: 'View Appointments',
                subtitle: 'See all clinic appointments',
                onTap: () => Navigator.pushNamed(context, '/appointments'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: AppTheme.textMedium),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.accentBlue,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppTheme.primaryBlue),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
