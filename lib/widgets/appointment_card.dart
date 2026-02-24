import 'package:flutter/material.dart';
import 'package:healthcare_saas/config/constants.dart';
import 'package:healthcare_saas/config/theme.dart';
import 'package:healthcare_saas/models/appointment.dart';
import 'package:intl/intl.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onTap;
  final void Function(AppointmentStatus)? onStatusChange;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.onStatusChange,
  });

  Color _statusColor(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.scheduled:
        return AppTheme.primaryBlue;
      case AppointmentStatus.completed:
        return AppTheme.success;
      case AppointmentStatus.cancelled:
        return AppTheme.error;
    }
  }

  IconData _statusIcon(AppointmentStatus status) {
    switch (status) {
      case AppointmentStatus.scheduled:
        return Icons.schedule;
      case AppointmentStatus.completed:
        return Icons.check_circle;
      case AppointmentStatus.cancelled:
        return Icons.cancel;
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('MMM d, yyyy - h:mm a');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _statusIcon(appointment.status),
                    color: _statusColor(appointment.status),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor(appointment.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      appointment.status.label,
                      style: TextStyle(
                        color: _statusColor(appointment.status),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (onStatusChange != null)
                    PopupMenuButton<AppointmentStatus>(
                      icon: const Icon(Icons.more_vert, size: 20),
                      onSelected: onStatusChange,
                      itemBuilder: (context) => AppointmentStatus.values
                          .where((s) => s != appointment.status)
                          .map((s) => PopupMenuItem(
                                value: s,
                                child: Row(
                                  children: [
                                    Icon(_statusIcon(s),
                                        color: _statusColor(s), size: 18),
                                    const SizedBox(width: 8),
                                    Text(s.label),
                                  ],
                                ),
                              ))
                          .toList(),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.person, size: 16, color: AppTheme.textMedium),
                  const SizedBox(width: 6),
                  Text(
                    appointment.patientName ?? 'Unknown Patient',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.medical_services,
                      size: 16, color: AppTheme.textMedium),
                  const SizedBox(width: 6),
                  Text(
                    'Dr. ${appointment.doctorName ?? 'Unknown'}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.access_time,
                      size: 16, color: AppTheme.textMedium),
                  const SizedBox(width: 6),
                  Text(
                    timeFormat.format(appointment.appointmentTime),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textMedium,
                    ),
                  ),
                ],
              ),
              if (appointment.notes != null &&
                  appointment.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  appointment.notes!,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textMedium,
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
