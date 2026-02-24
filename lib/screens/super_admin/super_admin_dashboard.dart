import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/providers/auth_provider.dart';
import 'package:healthcare_saas/providers/clinic_provider.dart';
import 'package:healthcare_saas/widgets/app_drawer.dart';
import 'package:healthcare_saas/widgets/loading_indicator.dart';
import 'package:healthcare_saas/widgets/error_display.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ClinicProvider>().loadAllClinics();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Super Admin'),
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
                'Platform Overview',
                style: TextStyle(color: AppTheme.textMedium, fontSize: 14),
              ),
              const SizedBox(height: 24),

              Consumer<ClinicProvider>(
                builder: (context, clinicProvider, _) {
                  return _StatCard(
                    title: 'Total Clinics',
                    value: '${clinicProvider.clinics.length}',
                    icon: Icons.local_hospital,
                    color: AppTheme.primaryBlue,
                  );
                },
              ),
              const SizedBox(height: 24),

              const Text(
                'Registered Clinics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
              const SizedBox(height: 12),

              Consumer<ClinicProvider>(
                builder: (context, provider, _) {
                  if (provider.isLoading) {
                    return const LoadingIndicator(
                        message: 'Loading clinics...');
                  }

                  if (provider.error != null) {
                    return ErrorDisplay(
                      message: provider.error!,
                      onRetry: _loadData,
                    );
                  }

                  if (provider.clinics.isEmpty) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No clinics registered yet',
                            style: TextStyle(color: AppTheme.textMedium),
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: provider.clinics.map((clinic) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.accentBlue,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.local_hospital,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                          title: Text(
                            clinic.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            'Status: ${clinic.subscriptionStatus.value}',
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: clinic.subscriptionStatus.value == 'active'
                                  ? AppTheme.success.withOpacity(0.1)
                                  : AppTheme.warning.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              clinic.subscriptionStatus.value.toUpperCase(),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color:
                                    clinic.subscriptionStatus.value == 'active'
                                        ? AppTheme.success
                                        : AppTheme.warning,
                              ),
                            ),
                          ),
                        ),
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
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textMedium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
