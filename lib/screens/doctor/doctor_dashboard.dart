import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/providers/auth_provider.dart';
import 'package:healthcare_saas/providers/appointment_provider.dart';
import 'package:healthcare_saas/widgets/app_drawer.dart';
import 'package:healthcare_saas/widgets/appointment_card.dart';
import 'package:healthcare_saas/widgets/loading_indicator.dart';
import 'package:healthcare_saas/widgets/error_display.dart';

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final userId = context.read<AuthProvider>().profile?.id;
    if (userId == null) return;

    await context.read<AppointmentProvider>().loadTodaysAppointments(userId);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Dashboard'),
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
              Text(
                'Welcome, Dr. ${authProvider.profile?.fullName ?? 'Doctor'}',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                "Today's Schedule",
                style: TextStyle(color: AppTheme.textMedium, fontSize: 14),
              ),
              const SizedBox(height: 24),

              // Stats
              Consumer<AppointmentProvider>(
                builder: (context, appt, _) {
                  return Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          title: "Today's Total",
                          value: '${appt.appointments.length}',
                          icon: Icons.calendar_today,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          title: 'Pending',
                          value: '${appt.scheduledAppointments.length}',
                          icon: Icons.schedule,
                          color: AppTheme.warning,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // Today's appointments
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Today's Appointments",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/doctor-appointments'),
                    child: const Text('View All'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Consumer<AppointmentProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const LoadingIndicator(
                        message: 'Loading appointments...');
                  }

                  if (provider.error != null) {
                    return ErrorDisplay(
                      message: provider.error!,
                      onRetry: _loadData,
                    );
                  }

                  if (provider.appointments.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(Icons.event_available,
                                  size: 48, color: AppTheme.textMedium),
                              SizedBox(height: 12),
                              Text(
                                'No appointments scheduled for today',
                                style: TextStyle(
                                    color: AppTheme.textMedium, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: provider.appointments.map((appointment) {
                      return AppointmentCard(
                        appointment: appointment,
                        onStatusChange: (status) async {
                          await provider.updateStatus(
                              appointment.id, status);
                        },
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/patient-detail',
                            arguments: appointment.patientId,
                          );
                        },
                      );
                    }).toList(),
                  );
                },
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
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
