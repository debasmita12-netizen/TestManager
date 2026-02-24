import 'package:healthcare_saas/config/app_config.dart';
import 'package:healthcare_saas/config/constants.dart';
import 'package:healthcare_saas/models/patient.dart';

class PatientService {
  final _client = AppConfig.supabase;

  /// Get all patients for a clinic
  Future<List<Patient>> getPatients(String clinicId) async {
    final response = await _client
        .from(AppConstants.patientsTable)
        .select()
        .eq('clinic_id', clinicId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => Patient.fromJson(json))
        .toList();
  }

  /// Get a single patient by ID
  Future<Patient?> getPatientById(String patientId) async {
    final response = await _client
        .from(AppConstants.patientsTable)
        .select()
        .eq('id', patientId)
        .maybeSingle();

    if (response == null) return null;
    return Patient.fromJson(response);
  }

  /// Add a new patient
  Future<Patient> addPatient({
    required String clinicId,
    required String name,
    String? phone,
    DateTime? dob,
  }) async {
    final data = {
      'clinic_id': clinicId,
      'name': name,
      'phone': phone,
      'dob': dob?.toIso8601String().split('T').first,
    };

    final response = await _client
        .from(AppConstants.patientsTable)
        .insert(data)
        .select()
        .single();

    return Patient.fromJson(response);
  }

  /// Update a patient
  Future<Patient> updatePatient(
      String patientId, Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.patientsTable)
        .update(data)
        .eq('id', patientId)
        .select()
        .single();

    return Patient.fromJson(response);
  }

  /// Search patients by name
  Future<List<Patient>> searchPatients(String clinicId, String query) async {
    final response = await _client
        .from(AppConstants.patientsTable)
        .select()
        .eq('clinic_id', clinicId)
        .ilike('name', '%$query%')
        .order('name');

    return (response as List)
        .map((json) => Patient.fromJson(json))
        .toList();
  }
}
