import 'package:healthcare_saas/config/app_config.dart';
import 'package:healthcare_saas/config/constants.dart';
import 'package:healthcare_saas/models/clinic.dart';

class ClinicService {
  final _client = AppConfig.supabase;

  /// Get a single clinic by ID
  Future<Clinic?> getClinic(String clinicId) async {
    final response = await _client
        .from(AppConstants.clinicsTable)
        .select()
        .eq('id', clinicId)
        .maybeSingle();

    if (response == null) return null;
    return Clinic.fromJson(response);
  }

  /// Get all clinics (super admin only)
  Future<List<Clinic>> getClinics() async {
    final response = await _client
        .from(AppConstants.clinicsTable)
        .select()
        .order('name');

    return (response as List)
        .map((json) => Clinic.fromJson(json))
        .toList();
  }

  /// Create a new clinic
  Future<Clinic> createClinic({
    required String name,
    String subscriptionStatus = 'trial',
  }) async {
    final response = await _client
        .from(AppConstants.clinicsTable)
        .insert({
          'name': name,
          'subscription_status': subscriptionStatus,
        })
        .select()
        .single();

    return Clinic.fromJson(response);
  }

  /// Update a clinic
  Future<Clinic> updateClinic(
      String clinicId, Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.clinicsTable)
        .update(data)
        .eq('id', clinicId)
        .select()
        .single();

    return Clinic.fromJson(response);
  }
}
