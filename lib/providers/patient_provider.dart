import 'package:flutter/foundation.dart';
import 'package:healthcare_saas/models/patient.dart';
import 'package:healthcare_saas/services/patient_service.dart';

class PatientProvider extends ChangeNotifier {
  final PatientService _patientService = PatientService();

  List<Patient> _patients = [];
  bool _isLoading = false;
  String? _error;

  List<Patient> get patients => _patients;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load all patients for a clinic
  Future<void> loadPatients(String clinicId) async {
    _setLoading(true);
    _clearError();

    try {
      _patients = await _patientService.getPatients(clinicId);
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load patients: ${_parseError(e)}');
      _setLoading(false);
    }
  }

  /// Add a new patient
  Future<Patient?> addPatient({
    required String clinicId,
    required String name,
    String? phone,
    DateTime? dob,
  }) async {
    _clearError();

    try {
      final patient = await _patientService.addPatient(
        clinicId: clinicId,
        name: name,
        phone: phone,
        dob: dob,
      );
      _patients.insert(0, patient);
      notifyListeners();
      return patient;
    } catch (e) {
      _setError('Failed to add patient: ${_parseError(e)}');
      return null;
    }
  }

  /// Search patients
  Future<void> searchPatients(String clinicId, String query) async {
    _setLoading(true);
    _clearError();

    try {
      if (query.isEmpty) {
        _patients = await _patientService.getPatients(clinicId);
      } else {
        _patients = await _patientService.searchPatients(clinicId, query);
      }
      _setLoading(false);
    } catch (e) {
      _setError('Search failed: ${_parseError(e)}');
      _setLoading(false);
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
