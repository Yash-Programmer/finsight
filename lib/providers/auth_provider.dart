import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/database_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _currentUser;
  bool _isLoggedIn = false;
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentSessionToken;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Initialize auth state
  Future<void> initializeAuth() async {
    _setLoading(true);
    try {
      // Check for existing session token
      final prefs = await SharedPreferences.getInstance();
      final sessionToken =
          prefs.getString('current_session') ??
          prefs.getString('session_token');

      if (sessionToken != null) {
        final databaseService = DatabaseService();
        final user = await databaseService.getUserBySessionToken(sessionToken);
        if (user != null) {
          _currentUser = user;
          _isLoggedIn = true;
          _currentSessionToken = sessionToken;
        }
      }
    } catch (e) {
      _setError('Failed to initialize authentication: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Register user
  Future<bool> registerUser({
    required String email,
    required String username,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final databaseService = DatabaseService();

      final result = await databaseService.registerUser(
        email: email,
        username: username,
        password: password,
      );

      if (result['success']) {
        _currentUser = User.fromJson(result['user']);
        _currentSessionToken = result['session_token'];
        _isLoggedIn = true;
        notifyListeners();
        return true;
      } else {
        _setError(result['error'] ?? 'Registration failed');
        return false;
      }
    } catch (e) {
      _setError('Registration failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Login user
  Future<bool> loginUser({
    required String emailOrUsername,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();

    try {
      final databaseService = DatabaseService();
      final result = await databaseService.loginUser(
        emailOrUsername: emailOrUsername,
        password: password,
      );

      if (result['success']) {
        _currentUser = User.fromJson(result['user']);
        _currentSessionToken = result['session_token'];
        _isLoggedIn = true;
        notifyListeners();
        return true;
      } else {
        _setError(result['error'] ?? 'Login failed');
        return false;
      }
    } catch (e) {
      _setError('Login failed: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Logout user
  Future<void> logoutUser() async {
    _setLoading(true);
    try {
      if (_currentSessionToken != null) {
        final databaseService = DatabaseService();
        await databaseService.logoutUser(_currentSessionToken!);
      }

      // Clear local state
      _currentUser = null;
      _isLoggedIn = false;
      _currentSessionToken = null;
      notifyListeners();
    } catch (e) {
      _setError('Logout failed: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Clear all data
  Future<void> clearAllData() async {
    _setLoading(true);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      _currentUser = null;
      _isLoggedIn = false;
      _currentSessionToken = null;
      notifyListeners();
    } catch (e) {
      _setError('Failed to clear data: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Get all users (for debugging)
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString('users') ?? '[]';
      return List<Map<String, dynamic>>.from(jsonDecode(usersJson));
    } catch (e) {
      return [];
    }
  }

  // Private helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
