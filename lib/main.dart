import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:healthcare_saas/config/app_config.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/config/routes.dart';
import 'package:healthcare_saas/config/constants.dart';
import 'package:healthcare_saas/providers/auth_provider.dart';
import 'package:healthcare_saas/providers/patient_provider.dart';
import 'package:healthcare_saas/providers/appointment_provider.dart';
import 'package:healthcare_saas/providers/clinic_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppConfig.initialize();
  runApp(const HealthCareSaaSApp());
}

class HealthCareSaaSApp extends StatelessWidget {
  const HealthCareSaaSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => PatientProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()),
        ChangeNotifierProvider(create: (_) => ClinicProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        initialRoute: '/',
        onGenerateRoute: AppRoutes.generateRoute,
      ),
    );
  }
}
