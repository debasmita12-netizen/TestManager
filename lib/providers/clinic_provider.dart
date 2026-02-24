import 'package:flutter/foundation.dart';
import 'package:healthcare_saas/models/clinic.dart';
import 'package:healthcare_saas/services/clinic_service.dart';

class ClinicProvider extends ChangeNotifier {
  final ClinicService _clinicService = ClinicService();

  Clinic? _currentClinic;
  List<Clinic> _clinics = [];
  bool _isLoading = false;
  String? _error;

  Clinic? get currentClinic => _currentClinic;
  List<Clinic> get clinics => _clinics;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Load a specific clinic
  Future<void> loadClinic(String clinicId) async {
    _setLoading(true);
    _clearError();

    try {
      _currentClinic = await _clinicService.getClinic(clinicId);
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load clinic: ${_parseError(e)}');
      _setLoading(false);
    }
  }

  /// Load all clinics (super admin)
  Future<void> loadAllClinics() async {
    _setLoading(true);
    _clearError();

    try {
      _clinics = await _clinicService.getClinics();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load clinics: ${_parseError(e)}');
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
