import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:healthcare_saas/config/constants.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/providers/auth_provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final profile = authProvider.profile;

    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              color: AppTheme.primaryBlue,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: AppTheme.white,
                  child: Icon(
                    Icons.local_hospital,
                    size: 30,
                    color: AppTheme.primaryBlue,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  profile?.fullName ?? 'User',
                  style: const TextStyle(
                    color: AppTheme.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  profile?.role.label ?? '',
                  style: TextStyle(
                    color: AppTheme.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: _buildMenuItems(context, profile?.role),
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppTheme.error),
            title: const Text(
              'Sign Out',
              style: TextStyle(color: AppTheme.error),
            ),
            onTap: () async {
              Navigator.pop(context);
              await authProvider.signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(
                    context, '/login', (route) => false);
              }
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  List<Widget> _buildMenuItems(BuildContext context, UserRole? role) {
    final items = <Widget>[];

    if (role == null) return items;

    // Common: Dashboard
    items.add(_drawerItem(
      context,
      icon: Icons.dashboard,
      title: 'Dashboard',
      route: '/dashboard',
    ));

    // Receptionist and Clinic Admin items
    if (role == UserRole.receptionist || role == UserRole.clinicAdmin) {
      items.add(_drawerItem(
        context,
        icon: Icons.person_add,
        title: 'Add Patient',
        route: '/add-patient',
      ));
      items.add(_drawerItem(
        context,
        icon: Icons.calendar_month,
        title: 'Book Appointment',
        route: '/book-appointment',
      ));
      items.add(_drawerItem(
        context,
        icon: Icons.list_alt,
        title: 'Appointments',
        route: '/appointments',
      ));
    }

    // Doctor items
    if (role == UserRole.doctor) {
      items.add(_drawerItem(
        context,
        icon: Icons.calendar_today,
        title: 'My Appointments',
        route: '/doctor-appointments',
      ));
    }

    return items;
  }

  Widget _drawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String route,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.primaryBlue),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushNamed(context, route);
      },
    );
  }
}
