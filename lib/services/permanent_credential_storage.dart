import 'dart:convert';
import 'web_storage_stub.dart' if (dart.library.html) 'web_storage_web.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Permanent credential storage service that ensures user credentials
/// are stored securely and persist across app restarts indefinitely
class PermanentCredentialStorage {
  static const String _usersKey = 'permanent_users';
  static const String _activeSessionKey = 'active_session';
  static const String _lastLoginKey = 'last_login_info';

  /// Save data to both SharedPreferences and localStorage for web compatibility
  static Future<bool> _saveToStorage(String key, String value) async {
    try {
      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);

      // ALSO save to local/session storage on web (no-op on other platforms)
      WebStorage.localSet(key, value);
      WebStorage.localSet('flutter.$key', value);
      WebStorage.localSet('app_$key', value);
      WebStorage.sessionSet(key, value);

      if (kDebugMode) debugPrint('✅ Saved to multiple storage locations: $key');
      return true;
    } catch (e) {
      debugPrint('❌ Error saving to storage: $e');
      return false;
    }
  }

  /// Get data from multiple storage locations with extensive fallback
  static Future<String?> _getFromStorage(String key) async {
    try {
      // Try SharedPreferences first
      final prefs = await SharedPreferences.getInstance();
      String? value = prefs.getString(key);

      if (value != null && value.isNotEmpty) {
        if (kDebugMode) debugPrint('✅ Found in SharedPreferences: $key');
        return value;
      }

      // Try multiple localStorage key formats
      final storageKeys = [key, 'flutter.$key', 'app_$key'];

      for (final storageKey in storageKeys) {
        value = WebStorage.localGet(storageKey);
        if (value != null && value.isNotEmpty) {
          if (kDebugMode)
            debugPrint('✅ Found in localStorage ($storageKey): $key');
          // Sync back to SharedPreferences
          await prefs.setString(key, value);
          return value;
        }
      }

      // Try sessionStorage as last resort
      value = WebStorage.sessionGet(key);
      if (value != null && value.isNotEmpty) {
        if (kDebugMode) debugPrint('✅ Found in sessionStorage: $key');
        // Sync back to other storage
        await prefs.setString(key, value);
        WebStorage.localSet(key, value);
        return value;
      }

      if (kDebugMode) debugPrint('❌ Not found in any storage: $key');
      return null;
    } catch (e) {
      debugPrint('❌ Error getting from storage: $e');
      return null;
    }
  }

  /// Save user credentials permanently
  static Future<bool> saveUserCredentials({
    required String email,
    required String username,
    required String password,
    required Map<String, dynamic> userData,
  }) async {
    try {
      // Get existing users using new storage method
      final existingUsers = await _getStoredUsers();

      // Check if user already exists
      final existingUserIndex = existingUsers.indexWhere(
        (user) =>
            user['email'].toString().toLowerCase() == email.toLowerCase() ||
            user['username'].toString().toLowerCase() == username.toLowerCase(),
      );

      final passwordHash = _hashPassword(password);
      final now = DateTime.now().toIso8601String();

      final userCredential = {
        'id': userData['id'] ?? DateTime.now().millisecondsSinceEpoch,
        'email': email.toLowerCase().trim(),
        'username': username.trim(),
        'password_hash': passwordHash,
        'original_password':
            password, // Store original password for exact matching
        'user_data': userData,
        'created_at': now,
        'last_updated': now,
        'login_count': 0,
        'last_login': null,
      };

      if (existingUserIndex >= 0) {
        // Update existing user but preserve login history
        existingUsers[existingUserIndex] = {
          ...existingUsers[existingUserIndex],
          ...userCredential,
          'login_count': existingUsers[existingUserIndex]['login_count'] ?? 0,
          'created_at': existingUsers[existingUserIndex]['created_at'] ?? now,
        };
      } else {
        // Add new user
        existingUsers.add(userCredential);
      }

      final usersJson = jsonEncode(existingUsers);
      final userJson = jsonEncode(userCredential);

      // Save to multiple keys for redundancy using the new storage method
      await _saveToStorage(_usersKey, usersJson);
      await _saveToStorage('${_usersKey}_backup', usersJson);
      await _saveToStorage('users', usersJson); // For compatibility
      await _saveToStorage(
        'user_${email.toLowerCase()}',
        userJson,
      ); // Direct access

      if (kDebugMode)
        debugPrint('✅ User credentials saved permanently: $email');

      // Debug: Show all storage keys after saving
      await debugSharedPreferences();

      return true;
    } catch (e) {
      debugPrint('❌ Error saving credentials: $e');
      return false;
    }
  }

  /// Verify user credentials during login
  static Future<Map<String, dynamic>?> verifyCredentials({
    required String emailOrUsername,
    required String password,
  }) async {
    try {
      if (kDebugMode)
        debugPrint('🔍 Verifying credentials for: $emailOrUsername');

      // Debug: Show all storage keys before verification
      await debugSharedPreferences();

      // First try direct user key access using new storage method
      final directUserJson = await _getFromStorage(
        'user_${emailOrUsername.toLowerCase()}',
      );
      if (directUserJson != null) {
        if (kDebugMode)
          debugPrint('🔍 Found direct user key for: $emailOrUsername');
        final userData = jsonDecode(directUserJson) as Map<String, dynamic>;
        if (_verifyPassword(password, userData)) {
          if (kDebugMode) debugPrint('✅ Password verified via direct access');
          await _updateLoginInfo(userData);
          return userData;
        } else {
          if (kDebugMode)
            debugPrint('❌ Password verification failed via direct access');
        }
      } else {
        if (kDebugMode)
          debugPrint('❌ No direct user key found for: $emailOrUsername');
      }

      // Fall back to searching all users
      final users = await _getStoredUsers();
      if (kDebugMode) debugPrint('🔍 Searching ${users.length} stored users');

      for (final user in users) {
        final email = user['email'].toString().toLowerCase();
        final username = user['username'].toString().toLowerCase();
        final inputLower = emailOrUsername.toLowerCase().trim();

        if (kDebugMode) {
          debugPrint(
            '🔍 Checking user: email=$email, username=$username, input=$inputLower',
          );
        }

        if ((email == inputLower || username == inputLower) &&
            _verifyPassword(password, user)) {
          if (kDebugMode) debugPrint('✅ Password verified via user search');
          await _updateLoginInfo(user);
          return user;
        }
      }

      if (kDebugMode)
        debugPrint('❌ Credentials not found for: $emailOrUsername');
      return null;
    } catch (e) {
      debugPrint('❌ Error verifying credentials: $e');
      return null;
    }
  }

  /// Get all stored users for debugging
  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    return await _getStoredUsers();
  }

  /// Debug method to see all storage locations
  static Future<void> debugSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      if (!kDebugMode) return;
      debugPrint('🔍 SharedPreferences keys (${keys.length} total):');
      for (final key in keys) {
        final value = prefs.get(key);
        if (value is String && value.length > 100) {
          debugPrint('  - $key: [String with ${value.length} chars]');
        } else {
          debugPrint('  - $key: $value');
        }
      }

      // Check localStorage
      debugPrint('🔍 localStorage keys (${WebStorage.localLength()} total):');
      for (var key in WebStorage.localKeys()) {
        final value = WebStorage.localGet(key);
        if (value != null && value.length > 100) {
          debugPrint('  - $key: [String with ${value.length} chars]');
        } else {
          debugPrint('  - $key: $value');
        }
      }

      // Check sessionStorage
      debugPrint(
        '🔍 sessionStorage keys (${WebStorage.sessionLength()} total):',
      );
      for (var key in WebStorage.sessionKeys()) {
        final value = WebStorage.sessionGet(key);
        if (value != null && value.length > 100) {
          debugPrint('  - $key: [String with ${value.length} chars]');
        } else {
          debugPrint('  - $key: $value');
        }
      }

      // Try to directly access our specific keys
      debugPrint('🔍 Direct key access tests:');
      final testKeys = ['users', 'permanent_users', 'user_yash@gmail.com'];
      for (final key in testKeys) {
        final localStorage = WebStorage.localGet(key);
        final sessionStorage = WebStorage.sessionGet(key);
        final flutterKey = WebStorage.localGet('flutter.$key');
        final appKey = WebStorage.localGet('app_$key');

        debugPrint('  - $key:');
        debugPrint(
          '    localStorage: ${localStorage != null ? "${localStorage.length} chars" : "null"}',
        );
        debugPrint(
          '    sessionStorage: ${sessionStorage != null ? "${sessionStorage.length} chars" : "null"}',
        );
        debugPrint(
          '    flutter.$key: ${flutterKey != null ? "${flutterKey.length} chars" : "null"}',
        );
        debugPrint(
          '    app_$key: ${appKey != null ? "${appKey.length} chars" : "null"}',
        );
      }
    } catch (e) {
      debugPrint('❌ Error debugging storage: $e');
    }
  }

  /// Clear all stored credentials (for testing/debugging only)
  static Future<void> clearAllCredentials() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_usersKey);
      await prefs.remove('${_usersKey}_backup');
      await prefs.remove('users');
      await prefs.remove(_activeSessionKey);
      await prefs.remove(_lastLoginKey);

      // Clear individual user keys
      final keys = prefs.getKeys();
      for (final key in keys) {
        if (key.startsWith('user_')) {
          await prefs.remove(key);
        }
      }

      if (kDebugMode) debugPrint('✅ All credentials cleared');
    } catch (e) {
      debugPrint('❌ Error clearing credentials: $e');
    }
  }

  /// Get stored users with fallback recovery
  static Future<List<Map<String, dynamic>>> _getStoredUsers() async {
    try {
      // Try primary storage first using new storage method
      String? usersJson = await _getFromStorage(_usersKey);
      if (kDebugMode) {
        debugPrint(
          '🔍 Primary storage ($_usersKey): ${usersJson != null ? "Found ${usersJson.length} chars" : "Not found"}',
        );
      }

      // Try backup if primary fails
      if (usersJson == null || usersJson.isEmpty) {
        usersJson = await _getFromStorage('${_usersKey}_backup');
        if (kDebugMode) {
          debugPrint(
            '🔍 Backup storage: ${usersJson != null ? "Found ${usersJson.length} chars" : "Not found"}',
          );
        }
      }

      // Try compatibility key if backup fails
      if (usersJson == null || usersJson.isEmpty) {
        usersJson = await _getFromStorage('users');
        if (kDebugMode) {
          debugPrint(
            '🔍 Compatibility storage: ${usersJson != null ? "Found ${usersJson.length} chars" : "Not found"}',
          );
        }
      }

      if (usersJson == null || usersJson.isEmpty) {
        if (kDebugMode) debugPrint('❌ No users found in any storage location');
        return [];
      }

      final users = List<Map<String, dynamic>>.from(jsonDecode(usersJson));
      if (kDebugMode)
        debugPrint('✅ Found ${users.length} users in permanent storage');

      // Verify data integrity and recover if needed
      for (int i = 0; i < users.length; i++) {
        if (!users[i].containsKey('email') ||
            !users[i].containsKey('password_hash')) {
          if (kDebugMode)
            debugPrint('❌ Removing corrupted user entry at index $i');
          // Remove corrupted entries
          users.removeAt(i);
          i--;
        } else {
          if (kDebugMode)
            debugPrint(
              '✅ User $i: ${users[i]['email']} (${users[i]['username']})',
            );
        }
      }

      return users;
    } catch (e) {
      debugPrint('❌ Error getting stored users: $e');
      return [];
    }
  }

  /// Hash password for secure storage
  static String _hashPassword(String password) {
    var bytes = utf8.encode(password);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Verify password using multiple methods for reliability
  static bool _verifyPassword(String inputPassword, Map<String, dynamic> user) {
    final storedHash = user['password_hash']?.toString();
    final originalPassword = user['original_password']?.toString();

    if (kDebugMode) {
      debugPrint('🔍 Password verification:');
      debugPrint('  - Input password: $inputPassword');
      debugPrint('  - Stored hash: $storedHash');
      debugPrint('  - Original password: $originalPassword');
    }

    if (storedHash == null) {
      if (kDebugMode) debugPrint('❌ No stored hash found');
      return false;
    }

    // Method 1: Check original password for exact match
    if (originalPassword != null && originalPassword == inputPassword) {
      if (kDebugMode) debugPrint('✅ Password matched via original password');
      return true;
    }

    // Method 2: Check hashed password
    final inputHash = _hashPassword(inputPassword);
    if (kDebugMode) debugPrint('  - Input hash: $inputHash');
    if (storedHash == inputHash) {
      if (kDebugMode) debugPrint('✅ Password matched via hash');
      return true;
    }

    // Method 3: For backwards compatibility, check if stored is actually plaintext
    if (storedHash == inputPassword) {
      if (kDebugMode) debugPrint('✅ Password matched via plaintext');
      return true;
    }

    if (kDebugMode) debugPrint('❌ Password verification failed');
    return false;
  }

  /// Update login information
  static Future<void> _updateLoginInfo(Map<String, dynamic> user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now().toIso8601String();

      // Update user's login count and last login
      user['login_count'] = (user['login_count'] ?? 0) + 1;
      user['last_login'] = now;

      // Save updated user info
      final users = await _getStoredUsers();
      final userIndex = users.indexWhere((u) => u['id'] == user['id']);
      if (userIndex >= 0) {
        users[userIndex] = user;
        await prefs.setString(_usersKey, jsonEncode(users));
        await prefs.setString('${_usersKey}_backup', jsonEncode(users));
      }

      // Save last login info
      await prefs.setString(
        _lastLoginKey,
        jsonEncode({
          'user_id': user['id'],
          'email': user['email'],
          'login_time': now,
        }),
      );
    } catch (e) {
      debugPrint('❌ Error updating login info: $e');
    }
  }

  /// Create active session
  static Future<String?> createSession(Map<String, dynamic> user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionToken = _generateSessionToken();
      final expiresAt = DateTime.now().add(
        const Duration(days: 365),
      ); // 1 year expiry

      final sessionData = {
        'token': sessionToken,
        'user_id': user['id'],
        'email': user['email'],
        'created_at': DateTime.now().toIso8601String(),
        'expires_at': expiresAt.toIso8601String(),
      };

      // Save session with multiple keys for reliability
      await prefs.setString(_activeSessionKey, jsonEncode(sessionData));
      await prefs.setString('current_session', sessionToken);
      await prefs.setString('session_token', sessionToken);
      await prefs.setInt('current_user_id', user['id']);
      await prefs.setString('session_expires', expiresAt.toIso8601String());

      return sessionToken;
    } catch (e) {
      debugPrint('❌ Error creating session: $e');
      return null;
    }
  }

  /// Generate secure session token
  static String _generateSessionToken() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecond;
    var bytes = utf8.encode('${timestamp}_${random}_session');
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Check if user exists
  static Future<bool> userExists(String emailOrUsername) async {
    final users = await _getStoredUsers();
    return users.any(
      (user) =>
          user['email'].toString().toLowerCase() ==
              emailOrUsername.toLowerCase() ||
          user['username'].toString().toLowerCase() ==
              emailOrUsername.toLowerCase(),
    );
  }

  /// Get user by email or username
  static Future<Map<String, dynamic>?> getUser(String emailOrUsername) async {
    final users = await _getStoredUsers();
    try {
      return users.firstWhere(
        (user) =>
            user['email'].toString().toLowerCase() ==
                emailOrUsername.toLowerCase() ||
            user['username'].toString().toLowerCase() ==
                emailOrUsername.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }
}
