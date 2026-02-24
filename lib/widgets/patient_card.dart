import 'package:flutter/material.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/models/patient.dart';
import 'package:intl/intl.dart';

class PatientCard extends StatelessWidget {
  final Patient patient;
  final VoidCallback? onTap;

  const PatientCard({
    super.key,
    required this.patient,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppTheme.accentBlue,
          child: Text(
            patient.name.isNotEmpty ? patient.name[0].toUpperCase() : '?',
            style: const TextStyle(
              color: AppTheme.primaryBlue,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          patient.name,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppTheme.textDark,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (patient.phone != null && patient.phone!.isNotEmpty)
              Row(
                children: [
                  const Icon(Icons.phone, size: 14, color: AppTheme.textMedium),
                  const SizedBox(width: 4),
                  Text(
                    patient.phone!,
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            if (patient.dob != null)
              Row(
                children: [
                  const Icon(Icons.cake, size: 14, color: AppTheme.textMedium),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('MMM d, yyyy').format(patient.dob!),
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
          ],
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: AppTheme.textMedium,
        ),
      ),
    );
  }
}
