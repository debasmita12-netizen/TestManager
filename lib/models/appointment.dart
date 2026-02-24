import 'package:healthcare_saas/config/constants.dart';

class Appointment {
  final String id;
  final String clinicId;
  final String patientId;
  final String doctorId;
  final DateTime appointmentTime;
  final AppointmentStatus status;
  final String? notes;
  final DateTime createdAt;

  // Joined fields (populated from queries with joins)
  final String? patientName;
  final String? doctorName;

  Appointment({
    required this.id,
    required this.clinicId,
    required this.patientId,
    required this.doctorId,
    required this.appointmentTime,
    required this.status,
    this.notes,
    required this.createdAt,
    this.patientName,
    this.doctorName,
  });

  factory Appointment.fromJson(Map<String, dynamic> json) {
    // Handle joined patient and doctor data
    String? patientName;
    String? doctorName;

    if (json['patients'] != null && json['patients'] is Map) {
      patientName = json['patients']['name'] as String?;
    }
    if (json['profiles'] != null && json['profiles'] is Map) {
      doctorName = json['profiles']['full_name'] as String?;
    }

    return Appointment(
      id: json['id'] as String,
      clinicId: json['clinic_id'] as String,
      patientId: json['patient_id'] as String,
      doctorId: json['doctor_id'] as String,
      appointmentTime:
          DateTime.parse(json['appointment_time'] as String),
      status: AppointmentStatus.fromString(json['status'] as String),
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      patientName: patientName,
      doctorName: doctorName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'clinic_id': clinicId,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'appointment_time': appointmentTime.toIso8601String(),
      'status': status.value,
      'notes': notes,
    };
  }

  Appointment copyWith({
    String? id,
    String? clinicId,
    String? patientId,
    String? doctorId,
    DateTime? appointmentTime,
    AppointmentStatus? status,
    String? notes,
    DateTime? createdAt,
    String? patientName,
    String? doctorName,
  }) {
    return Appointment(
      id: id ?? this.id,
      clinicId: clinicId ?? this.clinicId,
      patientId: patientId ?? this.patientId,
      doctorId: doctorId ?? this.doctorId,
      appointmentTime: appointmentTime ?? this.appointmentTime,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      patientName: patientName ?? this.patientName,
      doctorName: doctorName ?? this.doctorName,
    );
  }
}
