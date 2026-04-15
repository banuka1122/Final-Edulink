import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

// ============================================================
// AUTH PROVIDER
// Manages authentication state across the entire app.
// Any widget can listen to this provider to know:
//   - Is a user logged in?
//   - Who is the current user?
//   - What role do they have?
//
// VIVA POINT: "Provider pattern separates state from UI.
// My screens don't contain any business logic — they just
// read from providers and call provider methods."
// ============================================================

// Enum to track the current auth state clearly
enum AuthStatus {
  initial,      // App just started, checking auth
  authenticated, // User is logged in
  unauthenticated, // No user logged in
  loading,      // Auth operation in progress
}

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  // ----------------------------------------------------------
  // STATE VARIABLES
  // ----------------------------------------------------------
  AuthStatus _status = AuthStatus.initial;
  UserModel? _currentUser;
  String? _errorMessage;

  // ----------------------------------------------------------
  // GETTERS
  // Screens read these to get current state.
  // ----------------------------------------------------------
  AuthStatus get status => _status;
  UserModel? get currentUser => _currentUser;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _status == AuthStatus.loading;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isTeacher => _currentUser?.isTeacher ?? false;
  bool get isParent => _currentUser?.isParent ?? false;

  // ----------------------------------------------------------
  // CHECK AUTH STATUS
  // Called on app startup to check if user is already logged in.
  // If yes, fetch their profile and go to correct dashboard.
  // ----------------------------------------------------------
  Future<void> checkAuthStatus() async {
    final user = _authService.currentUser;

    if (user != null) {
      try {
        // User is logged in — fetch their full profile
        _currentUser = await _authService.getUserById(user.uid);
        _status = AuthStatus.authenticated;
      } catch (e) {
        // Profile fetch failed — treat as unauthenticated
        _status = AuthStatus.unauthenticated;
      }
    } else {
      _status = AuthStatus.unauthenticated;
    }

    notifyListeners();
  }

  // ----------------------------------------------------------
  // REGISTER
  // Creates new account and sets current user on success.
  // Returns true if successful, false if error occurred.
  // ----------------------------------------------------------
  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    _setLoading();

    try {
      _currentUser = await _authService.register(
        name: name,
        email: email,
        phone: phone,
        password: password,
        role: role,
      );

      _status = AuthStatus.authenticated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ----------------------------------------------------------
  // LOGIN
  // Signs in user and sets current user on success.
  // Returns true if successful, false if error occurred.
  // ----------------------------------------------------------
  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _setLoading();

    try {
      _currentUser = await _authService.login(
        email: email,
        password: password,
      );

      _status = AuthStatus.authenticated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // ----------------------------------------------------------
  // LOGOUT
  // Signs out and clears current user state.
  // ----------------------------------------------------------
  Future<void> logout() async {
    await _authService.logout();
    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }

  // ----------------------------------------------------------
  // UPDATE LANGUAGE
  // Saves language preference and updates local user model.
  // ----------------------------------------------------------
  Future<void> updateLanguage(String language) async {
    if (_currentUser == null) return;

    try {
      await _authService.updateLanguage(_currentUser!.uid, language);
      _currentUser = _currentUser!.copyWith(language: language);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // ----------------------------------------------------------
  // CLEAR ERROR
  // Called from UI after showing an error message.
  // ----------------------------------------------------------
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ----------------------------------------------------------
  // PRIVATE HELPERS
  // ----------------------------------------------------------
  void _setLoading() {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    // Clean up "Exception: " prefix if present
    _errorMessage = message.replaceFirst('Exception: ', '');
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}