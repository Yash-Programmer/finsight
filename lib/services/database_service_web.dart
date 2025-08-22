import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

/// Web-specific database service using SharedPreferences as fallback
class WebDatabaseService {
  static final WebDatabaseService _instance = WebDatabaseService._internal();
  factory WebDatabaseService() => _instance;
  WebDatabaseService._internal();

  // User management
  Future<bool> createUser(User user) async {
    try {
      // Check if user already exists
      final existingUsers = await _getUsers();
      if (existingUsers.any(
        (u) => u.email == user.email || u.username == user.username,
      )) {
        return false;
      }

      // Add new user
      existingUsers.add(user);
      await _saveUsers(existingUsers);
      return true;
    } catch (e) {
      debugPrint('Error creating user: $e');
      return false;
    }
  }

  Future<User?> getUserByEmail(String email) async {
    try {
      final users = await _getUsers();
      return users.firstWhere((user) => user.email == email);
    } catch (e) {
      return null;
    }
  }

  Future<User?> getUserByUsername(String username) async {
    try {
      final users = await _getUsers();
      return users.firstWhere((user) => user.username == username);
    } catch (e) {
      return null;
    }
  }

  Future<User?> authenticateUser(
    String usernameOrEmail,
    String password,
  ) async {
    try {
      final users = await _getUsers();
      // Note: Password authentication disabled for financial demo app
      // final passwordHash = sha256.convert(utf8.encode(password)).toString();

      return users.firstWhere(
        (user) =>
            (user.email == usernameOrEmail || user.username == usernameOrEmail),
        // && user.passwordHash == passwordHash,
      );
    } catch (e) {
      return null;
    }
  }

  Future<bool> updateUser(User user) async {
    try {
      final users = await _getUsers();
      final index = users.indexWhere((u) => u.id == user.id);

      if (index == -1) return false;

      users[index] = user;
      await _saveUsers(users);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Session management
  Future<String?> createSession(String userId, {Duration? duration}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionId = DateTime.now().millisecondsSinceEpoch.toString();
      final expiresAt = DateTime.now().add(
        duration ?? const Duration(days: 30),
      );

      await prefs.setString('session_id', sessionId);
      await prefs.setString('session_user_id', userId);
      await prefs.setString('session_expires', expiresAt.toIso8601String());

      return sessionId;
    } catch (e) {
      debugPrint('Error creating session: $e');
      return null;
    }
  }

  Future<String?> getValidSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final sessionId = prefs.getString('session_id');
      final expiresAtStr = prefs.getString('session_expires');

      if (sessionId == null || expiresAtStr == null) return null;

      final expiresAt = DateTime.parse(expiresAtStr);
      if (DateTime.now().isAfter(expiresAt)) {
        await clearSession();
        return null;
      }

      return sessionId;
    } catch (e) {
      return null;
    }
  }

  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('session_id');
      await prefs.remove('session_user_id');
      await prefs.remove('session_expires');
    } catch (e) {
      debugPrint('Error clearing session: $e');
    }
  }

  Future<String?> getCurrentUserId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString('session_user_id');
    } catch (e) {
      return null;
    }
  }

  // Private helper methods
  Future<List<User>> _getUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString('users') ?? '[]';
      final usersList = json.decode(usersJson) as List;

      return usersList.map((userMap) => User.fromMap(userMap)).toList();
    } catch (e) {
      debugPrint('Error getting users: $e');
      return [];
    }
  }

  Future<void> _saveUsers(List<User> users) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = json.encode(users.map((user) => user.toMap()).toList());
      await prefs.setString('users', usersJson);
    } catch (e) {
      debugPrint('Error saving users: $e');
    }
  }

  // Transaction management (simplified for web)
  Future<bool> addTransaction(Map<String, dynamic> transaction) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final transactionsJson = prefs.getString('transactions') ?? '[]';
      final transactions = json.decode(transactionsJson) as List;

      transaction['id'] = DateTime.now().millisecondsSinceEpoch;
      transaction['created_at'] = DateTime.now().toIso8601String();

      transactions.add(transaction);
      await prefs.setString('transactions', json.encode(transactions));
      return true;
    } catch (e) {
      debugPrint('Error adding transaction: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getUserTransactions(String userId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final transactionsJson = prefs.getString('transactions') ?? '[]';
      final allTransactions = json.decode(transactionsJson) as List;

      return allTransactions
          .where((t) => t['user_id'] == userId)
          .cast<Map<String, dynamic>>()
          .toList();
    } catch (e) {
      debugPrint('Error getting transactions: $e');
      return [];
    }
  }
}
