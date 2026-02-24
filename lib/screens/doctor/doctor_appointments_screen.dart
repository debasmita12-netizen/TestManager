import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/providers/auth_provider.dart';
import 'package:healthcare_saas/providers/appointment_provider.dart';
import 'package:healthcare_saas/widgets/appointment_card.dart';
import 'package:healthcare_saas/widgets/loading_indicator.dart';
import 'package:healthcare_saas/widgets/error_display.dart';

class DoctorAppointmentsScreen extends StatefulWidget {
  const DoctorAppointmentsScreen({super.key});

  @override
  State<DoctorAppointmentsScreen> createState() =>
      _DoctorAppointmentsScreenState();
}

class _DoctorAppointmentsScreenState extends State<DoctorAppointmentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAppointments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointments() async {
    final userId = context.read<AuthProvider>().profile?.id;
    if (userId == null) return;

    await context.read<AppointmentProvider>().loadDoctorAppointments(userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Appointments'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.white,
          labelColor: AppTheme.white,
          unselectedLabelColor: AppTheme.white.withOpacity(0.6),
          tabs: const [
            Tab(text: 'Scheduled'),
            Tab(text: 'Completed'),
            Tab(text: 'Cancelled'),
          ],
        ),
      ),
      body: Consumer<AppointmentProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const LoadingIndicator(message: 'Loading appointments...');
          }

          if (provider.error != null) {
            return ErrorDisplay(
              message: provider.error!,
              onRetry: _loadAppointments,
            );
          }

          return TabBarView(
            controller: _tabController,
            children: [
              _buildList(provider.scheduledAppointments),
              _buildList(provider.completedAppointments),
              _buildList(provider.cancelledAppointments),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(List appointments) {
    if (appointments.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 48, color: AppTheme.textMedium),
            SizedBox(height: 16),
            Text(
              'No appointments found',
              style: TextStyle(color: AppTheme.textMedium, fontSize: 16),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAppointments,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: appointments.length,
        itemBuilder: (context, index) {
          final appointment = appointments[index];
          return AppointmentCard(
            appointment: appointment,
            onStatusChange: (status) async {
              await context
                  .read<AppointmentProvider>()
                  .updateStatus(appointment.id, status);
            },
            onTap: () {
              Navigator.pushNamed(
                context,
                '/patient-detail',
                arguments: appointment.patientId,
              );
            },
          );
        },
      ),
    );
  }
}
