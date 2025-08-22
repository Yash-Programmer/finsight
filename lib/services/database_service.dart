import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/user.dart';
import '../services/user_data_service.dart';
import '../services/simple_storage.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;
  static bool _useFallback = false;

  factory DatabaseService() => _instance;
  DatabaseService._internal() {
    _useFallback =
        true; // Force fallback to SharedPreferences for all platforms
  }

  Future<Database?> get database async {
    if (_useFallback) return null; // Use SharedPreferences fallback

    if (_database != null) return _database!;

    try {
      _database = await _initDatabase();
      return _database!;
    } catch (e) {
      debugPrint(
        '⚠️ Database initialization failed: $e. Switching to fallback mode.',
      );
      _useFallback = true;
      return null;
    }
  }

  Future<Database> _initDatabase() async {
    try {
      String path;

      if (kIsWeb) {
        // For web, use a simple database name
        path = 'finsight_web.db';
      } else {
        // For mobile and desktop platforms, use a proper path
        final databasesPath = await getDatabasesPath();
        path = join(databasesPath, 'finsight.db');
      }

      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      // Enhanced error handling with fallback options
      try {
        if (kIsWeb) {
          // Try in-memory database for web as last resort
          return await openDatabase(
            ':memory:',
            version: 1,
            onCreate: _onCreate,
          );
        }

        // For other platforms, try a simple path
        return await openDatabase(
          'finsight_fallback.db',
          version: 1,
          onCreate: _onCreate,
        );
      } catch (fallbackError) {
        // If everything fails, enable fallback mode
        _useFallback = true;
        rethrow;
      }
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        email TEXT UNIQUE NOT NULL,
        username TEXT UNIQUE NOT NULL,
        password_hash TEXT NOT NULL,
        name TEXT NOT NULL,
        age INTEGER,
        monthly_income REAL NOT NULL DEFAULT 0,
        monthly_savings REAL NOT NULL DEFAULT 0,
        monthly_expenses REAL NOT NULL DEFAULT 0,
        real_estate_value REAL NOT NULL DEFAULT 0,
        material_assets TEXT NOT NULL DEFAULT '[]',
        existing_investments TEXT NOT NULL DEFAULT '[]',
        financial_goals TEXT NOT NULL DEFAULT '[]',
        has_loans INTEGER NOT NULL DEFAULT 0,
        loan_types TEXT NOT NULL DEFAULT '[]',
        total_emi REAL DEFAULT 0,
        savings_target_percentage REAL NOT NULL DEFAULT 20,
        risk_appetite TEXT NOT NULL DEFAULT 'balanced',
        tech_savviness TEXT DEFAULT 'newbie',
        auto_suggest_investments INTEGER NOT NULL DEFAULT 1,
        pro_mode INTEGER NOT NULL DEFAULT 0,
        budgeting_style TEXT DEFAULT 'traditional',
        enable_reminders INTEGER NOT NULL DEFAULT 1,
        nickname TEXT,
        profile_picture TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // User sessions table for authentication
    await db.execute('''
      CREATE TABLE user_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        session_token TEXT UNIQUE NOT NULL,
        expires_at TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Transactions table for financial data
    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        amount REAL NOT NULL,
        description TEXT,
        date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database schema upgrades here if needed
  }

  // Authentication methods

  String _generateSessionToken() {
    var bytes = utf8.encode(
      '${DateTime.now().millisecondsSinceEpoch}_${DateTime.now().microsecond}',
    );
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  Future<Map<String, dynamic>> registerUser({
    required String email,
    required String username,
    required String password,
  }) async {
    try {
      debugPrint('🔄 SIMPLE Registration for: $email');

      // Use the bulletproof simple storage
      final userData = {
        'id': DateTime.now().millisecondsSinceEpoch,
        'email': email,
        'username': username,
        'name': username,
        'age': 25,
        'monthly_income': 50000,
        'monthly_savings': 10000,
        'monthly_expenses': 40000,
        'real_estate_value': 0,
        'material_assets': jsonEncode([]),
        'existing_investments': jsonEncode([]),
        'financial_goals': jsonEncode(['Wealth Building']),
        'has_loans': 0,
        'loan_types': jsonEncode([]),
        'total_emi': 0,
        'risk_appetite': 'balanced',
        'savings_target_percentage': 20.0,
        'pro_mode': 0,
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      // Save using simple storage
      SimpleStorage.saveUser(email, password, userData);

      // Save default user data
      final defaultUserData = UserDataService.generateDefaultData();
      await UserDataService.saveUserData(defaultUserData);

      // Create session
      final sessionToken = _generateSessionToken();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_session', sessionToken);
      await prefs.setString('session_token', sessionToken);
      await prefs.setInt('current_user_id', userData['id'] as int);

      debugPrint('✅ SIMPLE Registration successful: $email');
      SimpleStorage.debugStorage();

      return {'success': true, 'user': userData, 'session_token': sessionToken};
    } catch (e) {
      debugPrint('🚨 SIMPLE Registration error: $e');
      return {
        'success': false,
        'error': 'Registration failed: ${e.toString()}',
      };
    }
  }

  Future<Map<String, dynamic>> loginUser({
    required String emailOrUsername,
    required String password,
  }) async {
    try {
      debugPrint('🔐 SIMPLE Login attempt for: $emailOrUsername');

      // Use the bulletproof simple storage
      final user = SimpleStorage.getUser(emailOrUsername, password);

      if (user == null) {
        debugPrint('❌ SIMPLE Login failed - invalid credentials');
        SimpleStorage.debugStorage();
        return {'success': false, 'error': 'Invalid credentials'};
      }

      // Create session
      final sessionToken = _generateSessionToken();
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('current_session', sessionToken);
      await prefs.setString('session_token', sessionToken);
      await prefs.setInt('current_user_id', user['userData']['id'] as int);

      debugPrint('✅ SIMPLE Login successful for: $emailOrUsername');

      return {
        'success': true,
        'user': user['userData'],
        'session_token': sessionToken,
      };
    } catch (e) {
      debugPrint('🚨 SIMPLE Login error: $e');
      return {'success': false, 'error': 'Login failed: ${e.toString()}'};
    }
  }

  Future<User?> getUserBySessionToken(String sessionToken) async {
    try {
      final db = await database;

      if (db == null) {
        // Use SharedPreferences fallback
        final prefs = await SharedPreferences.getInstance();
        // Check both current_session and session_token for compatibility
        final currentSession =
            prefs.getString('current_session') ??
            prefs.getString('session_token');
        final expiresStr = prefs.getString('session_expires');
        final userId = prefs.getInt('current_user_id');

        if (currentSession == sessionToken &&
            expiresStr != null &&
            userId != null &&
            DateTime.parse(expiresStr).isAfter(DateTime.now())) {
          final users = await _getStoredUsers();
          final userData = users.firstWhere(
            (u) => u['id'] == userId,
            orElse: () => <String, dynamic>{},
          );
          if (userData.isNotEmpty) {
            return UserFromMap.fromMap(userData);
          }
        }
        return null;
      }

      final now = DateTime.now().toIso8601String();

      final sessionRecords = await db.rawQuery(
        '''
        SELECT u.* FROM users u
        INNER JOIN user_sessions s ON u.id = s.user_id
        WHERE s.session_token = ? AND s.expires_at > ?
      ''',
        [sessionToken, now],
      );

      if (sessionRecords.isEmpty) {
        return null;
      }

      return UserFromMap.fromMap(sessionRecords.first);
    } catch (e) {
      return null;
    }
  }

  Future<bool> logoutUser(String sessionToken) async {
    try {
      final db = await database;

      if (db == null) {
        // Use SharedPreferences fallback
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('current_session');
        await prefs.remove('session_token');
        await prefs.remove('current_user_id');
        await prefs.remove('session_expires');

        // Clear onboarding data from SharedPreferences
        await UserDataService.clearUserData();

        return true;
      }

      await db.delete(
        'user_sessions',
        where: 'session_token = ?',
        whereArgs: [sessionToken],
      );

      // Clear onboarding data from SharedPreferences
      await UserDataService.clearUserData();

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateUserProfile(
    int userId,
    Map<String, dynamic> updates,
  ) async {
    try {
      final db = await database;

      if (db == null) {
        // Use SharedPreferences fallback
        final users = await _getStoredUsers();
        final index = users.indexWhere((u) => u['id'] == userId);
        if (index == -1) return false;

        users[index] = {
          ...users[index],
          ...updates,
          'updated_at': DateTime.now().toIso8601String(),
        };
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('users', jsonEncode(users));

        return true;
      }

      updates['updated_at'] = DateTime.now().toIso8601String();

      await db.update('users', updates, where: 'id = ?', whereArgs: [userId]);

      // Update onboarding data in SharedPreferences if profile data is being updated
      final userRecord = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );
      if (userRecord.isNotEmpty) {}

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<User?> getUserById(int userId) async {
    try {
      final db = await database;

      if (db == null) {
        // Use SharedPreferences fallback
        final users = await _getStoredUsers();
        final userData = users.firstWhere(
          (u) => u['id'] == userId,
          orElse: () => <String, dynamic>{},
        );
        if (userData.isNotEmpty) {
          return UserFromMap.fromMap(userData);
        }
        return null;
      }

      final userRecords = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [userId],
      );

      if (userRecords.isEmpty) {
        return null;
      }

      return UserFromMap.fromMap(userRecords.first);
    } catch (e) {
      return null;
    }
  }

  // Transaction methods
  Future<bool> addTransaction({
    required int userId,
    required String type,
    required String category,
    required double amount,
    String? description,
    DateTime? date,
  }) async {
    try {
      final db = await database;

      if (db == null) {
        // Use SharedPreferences fallback
        final prefs = await SharedPreferences.getInstance();
        final transactionsJson = prefs.getString('transactions') ?? '[]';
        final transactions = jsonDecode(transactionsJson) as List;

        final now = DateTime.now().toIso8601String();
        transactions.add({
          'id': DateTime.now().millisecondsSinceEpoch,
          'user_id': userId,
          'type': type,
          'category': category,
          'amount': amount,
          'description': description,
          'date': (date ?? DateTime.now()).toIso8601String(),
          'created_at': now,
        });

        await prefs.setString('transactions', jsonEncode(transactions));
        return true;
      }

      final now = DateTime.now().toIso8601String();

      await db.insert('transactions', {
        'user_id': userId,
        'type': type,
        'category': category,
        'amount': amount,
        'description': description,
        'date': (date ?? DateTime.now()).toIso8601String(),
        'created_at': now,
      });

      return true;
    } catch (e) {
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> getUserTransactions(
    int userId, {
    int? limit,
  }) async {
    try {
      final db = await database;

      if (db == null) {
        // Use SharedPreferences fallback
        final prefs = await SharedPreferences.getInstance();
        final transactionsJson = prefs.getString('transactions') ?? '[]';
        final allTransactions = jsonDecode(transactionsJson) as List;

        final userTransactions = allTransactions
            .where((t) => t['user_id'] == userId)
            .cast<Map<String, dynamic>>()
            .toList();

        // Sort by date descending
        userTransactions.sort((a, b) {
          final dateA = DateTime.parse(a['date'] ?? a['created_at']);
          final dateB = DateTime.parse(b['date'] ?? b['created_at']);
          return dateB.compareTo(dateA);
        });

        if (limit != null && userTransactions.length > limit) {
          return userTransactions.take(limit).toList();
        }
        return userTransactions;
      }

      final query =
          '''
        SELECT * FROM transactions 
        WHERE user_id = ? 
        ORDER BY date DESC, created_at DESC
        ${limit != null ? 'LIMIT $limit' : ''}
      ''';

      return await db.rawQuery(query, [userId]);
    } catch (e) {
      return [];
    }
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  // SharedPreferences helper

  Future<List<Map<String, dynamic>>> _getStoredUsers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final usersJson = prefs.getString('users') ?? '[]';
      final users = List<Map<String, dynamic>>.from(jsonDecode(usersJson));

      // Debug: Print stored users (without sensitive info)
      debugPrint('📋 Stored users count: ${users.length}');
      for (var user in users) {
        debugPrint(
          '  - Email: ${user['email']}, Username: ${user['username']}',
        );
      }

      return users;
    } catch (e) {
      debugPrint('🚨 Error getting stored users: $e');
      return [];
    }
  }

  // Removed unused fallback auth/registration methods
}

// Extension for User.fromMap
extension UserFromMap on User {
  static User fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'],
      email: map['email'],
      username: map['username'],
      name: map['name'],
      age: map['age'],
      monthlyIncome: (map['monthly_income'] ?? 0.0).toDouble(),
      monthlySavings: (map['monthly_savings'] ?? 0.0).toDouble(),
      monthlyExpenses: (map['monthly_expenses'] ?? 0.0).toDouble(),
      realEstateValue: (map['real_estate_value'] ?? 0.0).toDouble(),
      materialAssets: List<String>.from(
        jsonDecode(map['material_assets'] ?? '[]'),
      ),
      savingsTargetPercentage: (map['savings_target_percentage'] ?? 20.0)
          .toDouble(),
      riskAppetite: map['risk_appetite'] ?? 'balanced',
      proMode: (map['pro_mode'] ?? 0) == 1,
      profilePicture: map['profile_picture'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
