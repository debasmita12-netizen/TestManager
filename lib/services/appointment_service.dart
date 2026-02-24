import 'package:healthcare_saas/config/app_config.dart';
import 'package:healthcare_saas/config/constants.dart';
import 'package:healthcare_saas/models/appointment.dart';

class AppointmentService {
  final _client = AppConfig.supabase;

  static const _selectWithJoins =
      '*, patients(name), profiles(full_name)';

  /// Get all appointments for a clinic
  Future<List<Appointment>> getAppointments(String clinicId) async {
    final response = await _client
        .from(AppConstants.appointmentsTable)
        .select(_selectWithJoins)
        .eq('clinic_id', clinicId)
        .order('appointment_time', ascending: false);

    return (response as List)
        .map((json) => Appointment.fromJson(json))
        .toList();
  }

  /// Get appointments for a specific doctor
  Future<List<Appointment>> getAppointmentsByDoctor(String doctorId) async {
    final response = await _client
        .from(AppConstants.appointmentsTable)
        .select(_selectWithJoins)
        .eq('doctor_id', doctorId)
        .order('appointment_time', ascending: false);

    return (response as List)
        .map((json) => Appointment.fromJson(json))
        .toList();
  }

  /// Get today's appointments for a doctor
  Future<List<Appointment>> getTodaysAppointments(String doctorId) async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final response = await _client
        .from(AppConstants.appointmentsTable)
        .select(_selectWithJoins)
        .eq('doctor_id', doctorId)
        .gte('appointment_time', startOfDay.toIso8601String())
        .lt('appointment_time', endOfDay.toIso8601String())
        .order('appointment_time');

    return (response as List)
        .map((json) => Appointment.fromJson(json))
        .toList();
  }

  /// Create a new appointment
  Future<Appointment> createAppointment({
    required String clinicId,
    required String patientId,
    required String doctorId,
    required DateTime appointmentTime,
    String? notes,
  }) async {
    final data = {
      'clinic_id': clinicId,
      'patient_id': patientId,
      'doctor_id': doctorId,
      'appointment_time': appointmentTime.toIso8601String(),
      'status': AppointmentStatus.scheduled.value,
      'notes': notes,
    };

    final response = await _client
        .from(AppConstants.appointmentsTable)
        .insert(data)
        .select(_selectWithJoins)
        .single();

    return Appointment.fromJson(response);
  }

  /// Update appointment status
  Future<Appointment> updateStatus(
      String appointmentId, AppointmentStatus status) async {
    final response = await _client
        .from(AppConstants.appointmentsTable)
        .update({'status': status.value})
        .eq('id', appointmentId)
        .select(_selectWithJoins)
        .single();

    return Appointment.fromJson(response);
  }

  /// Update appointment details
  Future<Appointment> updateAppointment(
      String appointmentId, Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.appointmentsTable)
        .update(data)
        .eq('id', appointmentId)
        .select(_selectWithJoins)
        .single();

    return Appointment.fromJson(response);
  }
}
