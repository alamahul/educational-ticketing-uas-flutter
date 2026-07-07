import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_client.dart';
import '../core/constants.dart';
import '../models/login_request.dart';
import '../models/register_request.dart';
import '../models/update_profile_request.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final ProfileService _profileService;
  User? _user;
  bool _isLoading = false;
  bool _isAuthenticated = false;
  String? _error;

  AuthProvider(ApiClient client)
      : _authService = AuthService(client),
        _profileService = ProfileService(client);

  User? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _isAuthenticated;
  String? get error => _error;

  Future<void> checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    if (token != null) {
      try {
        _user = await _profileService.getProfile();
        _isAuthenticated = true;
      } catch (_) {
        await _clearAuth();
      }
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _authService.login(
        LoginRequest(email: email, password: password),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.tokenKey, result.data.accessToken);
      _user = result.data.user;
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _parseError(e);
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _authService.register(
        RegisterRequest(name: name, email: email, password: password),
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.tokenKey, result.data.accessToken);
      _user = result.data.user;
      _isAuthenticated = true;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      _error = _parseError(e);
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (_) {}
    await _clearAuth();
    notifyListeners();
  }

  Future<void> updateProfile(String name) async {
    try {
      _user = await _profileService.updateProfile(
        UpdateProfileRequest(name: name),
      );
      notifyListeners();
    } catch (e) {
      _error = _parseError(e);
      notifyListeners();
    }
  }

  Future<void> _clearAuth() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.tokenKey);
    _user = null;
    _isAuthenticated = false;
  }

  String _parseError(Object e) {
    if (e is Exception) {
      final str = e.toString();
      if (str.contains('message')) return str;
      return 'An error occurred';
    }
    return 'An error occurred';
  }
}
