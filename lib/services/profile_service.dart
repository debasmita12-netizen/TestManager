import 'package:healthcare_saas/config/app_config.dart';
import 'package:healthcare_saas/config/constants.dart';
import 'package:healthcare_saas/models/profile.dart';

class ProfileService {
  final _client = AppConfig.supabase;

  /// Get the current user's profile
  Future<Profile?> getCurrentProfile() async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return null;

    final response = await _client
        .from(AppConstants.profilesTable)
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return Profile.fromJson(response);
  }

  /// Get profile by user ID
  Future<Profile?> getProfileById(String userId) async {
    final response = await _client
        .from(AppConstants.profilesTable)
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return Profile.fromJson(response);
  }

  /// Get all doctors in a clinic
  Future<List<Profile>> getDoctorsByClinic(String clinicId) async {
    final response = await _client
        .from(AppConstants.profilesTable)
        .select()
        .eq('clinic_id', clinicId)
        .eq('role', UserRole.doctor.value)
        .order('full_name');

    return (response as List)
        .map((json) => Profile.fromJson(json))
        .toList();
  }

  /// Get all staff in a clinic
  Future<List<Profile>> getClinicStaff(String clinicId) async {
    final response = await _client
        .from(AppConstants.profilesTable)
        .select()
        .eq('clinic_id', clinicId)
        .order('role')
        .order('full_name');

    return (response as List)
        .map((json) => Profile.fromJson(json))
        .toList();
  }

  /// Update profile
  Future<Profile> updateProfile(String userId, Map<String, dynamic> data) async {
    final response = await _client
        .from(AppConstants.profilesTable)
        .update(data)
        .eq('id', userId)
        .select()
        .single();

    return Profile.fromJson(response);
  }
}
