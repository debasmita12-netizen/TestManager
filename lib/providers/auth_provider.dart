import 'package:flutter/foundation.dart';
import 'package:healthcare_saas/models/profile.dart';
import 'package:healthcare_saas/services/auth_service.dart';
import 'package:healthcare_saas/services/profile_service.dart';
import 'package:healthcare_saas/config/constants.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final ProfileService _profileService = ProfileService();

  Profile? _profile;
  bool _isLoading = false;
  String? _error;

  Profile? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _authService.isAuthenticated;
  UserRole? get role => _profile?.role;
  String? get clinicId => _profile?.clinicId;

  /// Initialize - check existing session and load profile
  Future<void> initialize() async {
    if (_authService.isAuthenticated) {
      await _loadProfile();
    }
  }

  /// Sign in with email and password
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      await _authService.signInWithEmail(
        email: email,
        password: password,
      );
      await _loadProfile();
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_parseError(e));
      _setLoading(false);
      return false;
    }
  }

  /// Sign in with GitHub OAuth
  Future<bool> signInWithGitHub() async {
    _setLoading(true);
    _clearError();

    try {
      final success = await _authService.signInWithGitHub();
      if (!success) {
        _setError('GitHub sign-in was cancelled or failed');
        _setLoading(false);
        return false;
      }
      // OAuth redirects the user; profile loading happens on return via initialize()
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(_parseError(e));
      _setLoading(false);
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _authService.signOut();
      _profile = null;
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(_parseError(e));
      _setLoading(false);
    }
  }

  /// Load user profile from Supabase
  Future<void> _loadProfile() async {
    try {
      _profile = await _profileService.getCurrentProfile();
      notifyListeners();
    } catch (e) {
      _setError('Failed to load profile: ${_parseError(e)}');
    }
  }

  /// Refresh profile data
  Future<void> refreshProfile() async {
    await _loadProfile();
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
