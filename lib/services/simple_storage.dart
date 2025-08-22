import 'dart:convert';
import 'web_storage_stub.dart' if (dart.library.html) 'web_storage_web.dart';
import 'package:flutter/foundation.dart';

/// Simple, bulletproof storage that ACTUALLY works on web
class SimpleStorage {
  static const String _userKey = 'finsight_users';

  /// Save user credentials - SIMPLE and DIRECT
  static void saveUser(
    String email,
    String password,
    Map<String, dynamic> userData,
  ) {
    try {
      final users = getUsers();

      // Remove existing user if any
      users.removeWhere((u) => u['email'] == email);

      // Add new user
      users.add({
        'email': email,
        'password': password,
        'userData': userData,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });

      // Save to localStorage (no-op on non-web)
      WebStorage.localSet(_userKey, jsonEncode(users));

      if (kDebugMode) {
        debugPrint('✅ User saved: $email');
        debugPrint('✅ Total users: ${users.length}');
      }
    } catch (e) {
      debugPrint('❌ Error saving user: $e');
    }
  }

  /// Get user credentials - SIMPLE and DIRECT
  static Map<String, dynamic>? getUser(String email, String password) {
    try {
      final users = getUsers();
      if (kDebugMode) {
        debugPrint(
          '🔍 Looking for user: $email in ${users.length} total users',
        );
      }

      for (final user in users) {
        if (kDebugMode) {
          debugPrint('🔍 Checking: ${user['email']} vs $email');
        }
        if (user['email'] == email && user['password'] == password) {
          if (kDebugMode) debugPrint('✅ User found and password matches!');
          return user;
        }
      }

      if (kDebugMode) debugPrint('❌ User not found or password mismatch');
      return null;
    } catch (e) {
      debugPrint('❌ Error getting user: $e');
      return null;
    }
  }

  /// Get all users - SIMPLE and DIRECT
  static List<Map<String, dynamic>> getUsers() {
    try {
      final data = WebStorage.localGet(_userKey);
      if (data == null || data.isEmpty) {
        if (kDebugMode) debugPrint('📋 No users in storage');
        return [];
      }

      final users = List<Map<String, dynamic>>.from(jsonDecode(data));
      if (kDebugMode) debugPrint('📋 Found ${users.length} users in storage');
      return users;
    } catch (e) {
      debugPrint('❌ Error getting users: $e');
      return [];
    }
  }

  /// Clear all users
  static void clearUsers() {
    WebStorage.localRemove(_userKey);
    if (kDebugMode) debugPrint('✅ All users cleared');
  }

  /// Debug storage
  static void debugStorage() {
    if (!kDebugMode) return;
    debugPrint('🔍 === STORAGE DEBUG ===');
    debugPrint('localStorage length: ${WebStorage.localLength()}');
    final data = WebStorage.localGet(_userKey);
    debugPrint(
      'Raw data: ${data?.substring(0, data.length > 200 ? 200 : data.length)}...',
    );
    final users = getUsers();
    debugPrint('Parsed users count: ${users.length}');
    for (int i = 0; i < users.length; i++) {
      debugPrint('User $i: ${users[i]['email']}');
    }
    debugPrint('🔍 === END DEBUG ===');
  }
}
