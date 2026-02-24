import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/models/patient.dart';
import 'package:healthcare_saas/services/patient_service.dart';
import 'package:healthcare_saas/widgets/loading_indicator.dart';
import 'package:healthcare_saas/widgets/error_display.dart';

class PatientDetailScreen extends StatefulWidget {
  final String patientId;

  const PatientDetailScreen({super.key, required this.patientId});

  @override
  State<PatientDetailScreen> createState() => _PatientDetailScreenState();
}

class _PatientDetailScreenState extends State<PatientDetailScreen> {
  final PatientService _patientService = PatientService();
  Patient? _patient;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadPatient();
  }

  Future<void> _loadPatient() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      _patient = await _patientService.getPatientById(widget.patientId);
      if (_patient == null) {
        _error = 'Patient not found';
      }
    } catch (e) {
      _error = 'Failed to load patient details';
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Patient Details'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingIndicator(message: 'Loading patient details...');
    }

    if (_error != null) {
      return ErrorDisplay(message: _error!, onRetry: _loadPatient);
    }

    if (_patient == null) {
      return const ErrorDisplay(message: 'Patient not found');
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Avatar
          CircleAvatar(
            radius: 48,
            backgroundColor: AppTheme.accentBlue,
            child: Text(
              _patient!.name.isNotEmpty
                  ? _patient!.name[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _patient!.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 32),

          // Details card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.badge,
                    label: 'Patient ID',
                    value: _patient!.id.substring(0, 8).toUpperCase(),
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.phone,
                    label: 'Phone',
                    value: _patient!.phone ?? 'Not provided',
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.cake,
                    label: 'Date of Birth',
                    value: _patient!.dob != null
                        ? DateFormat('MMM d, yyyy').format(_patient!.dob!)
                        : 'Not provided',
                  ),
                  const Divider(height: 24),
                  _DetailRow(
                    icon: Icons.calendar_today,
                    label: 'Registered On',
                    value:
                        DateFormat('MMM d, yyyy').format(_patient!.createdAt),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryBlue, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textMedium,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
