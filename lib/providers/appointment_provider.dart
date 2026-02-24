import 'package:flutter/foundation.dart';
import 'package:healthcare_saas/config/constants.dart';
import 'package:healthcare_saas/models/appointment.dart';
import 'package:healthcare_saas/services/appointment_service.dart';

class AppointmentProvider extends ChangeNotifier {
  final AppointmentService _appointmentService = AppointmentService();

  List<Appointment> _appointments = [];
  bool _isLoading = false;
  String? _error;

  List<Appointment> get appointments => _appointments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Filtered lists
  List<Appointment> get scheduledAppointments =>
      _appointments.where((a) => a.status == AppointmentStatus.scheduled).toList();

  List<Appointment> get completedAppointments =>
      _appointments.where((a) => a.status == AppointmentStatus.completed).toList();

  List<Appointment> get cancelledAppointments =>
      _appointments.where((a) => a.status == AppointmentStatus.cancelled).toList();

  /// Load all appointments for a clinic (receptionist/admin view)
  Future<void> loadClinicAppointments(String clinicId) async {
    _setLoading(true);
    _clearError();

    try {
      _appointments = await _appointmentService.getAppointments(clinicId);
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load appointments: ${_parseError(e)}');
      _setLoading(false);
    }
  }

  /// Load appointments for a specific doctor
  Future<void> loadDoctorAppointments(String doctorId) async {
    _setLoading(true);
    _clearError();

    try {
      _appointments = await _appointmentService.getAppointmentsByDoctor(doctorId);
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load appointments: ${_parseError(e)}');
      _setLoading(false);
    }
  }

  /// Load today's appointments for a doctor
  Future<void> loadTodaysAppointments(String doctorId) async {
    _setLoading(true);
    _clearError();

    try {
      _appointments = await _appointmentService.getTodaysAppointments(doctorId);
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load appointments: ${_parseError(e)}');
      _setLoading(false);
    }
  }

  /// Create a new appointment
  Future<Appointment?> createAppointment({
    required String clinicId,
    required String patientId,
    required String doctorId,
    required DateTime appointmentTime,
    String? notes,
  }) async {
    _clearError();

    try {
      final appointment = await _appointmentService.createAppointment(
        clinicId: clinicId,
        patientId: patientId,
        doctorId: doctorId,
        appointmentTime: appointmentTime,
        notes: notes,
      );
      _appointments.insert(0, appointment);
      notifyListeners();
      return appointment;
    } catch (e) {
      _setError('Failed to create appointment: ${_parseError(e)}');
      return null;
    }
  }

  /// Update appointment status
  Future<bool> updateStatus(
      String appointmentId, AppointmentStatus status) async {
    _clearError();

    try {
      final updated =
          await _appointmentService.updateStatus(appointmentId, status);
      final index = _appointments.indexWhere((a) => a.id == appointmentId);
      if (index >= 0) {
        _appointments[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError('Failed to update status: ${_parseError(e)}');
      return false;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  String _parseError(dynamic e) {
    if (e is Exception) {
      return e.toString().replaceAll('Exception: ', '');
    }
    return e.toString();
  }
}
