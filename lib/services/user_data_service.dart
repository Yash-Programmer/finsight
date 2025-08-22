import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/profile_completion_prompt.dart';
import '../utils/data_utils.dart';

class UserDataService {
  static const String _userDataKey = 'user_data';

  static Future<void> saveUserData(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();

    // Calculate profile completion if not already present
    if (!data.containsKey('profileCompletion')) {
      final profileCompletion =
          ProfileCompletionTracker.calculateProfileCompletion(data);
      data['profileCompletion'] = profileCompletion;
    }

    // Use safe encoding to handle DateTime objects
    final jsonString = DataUtils.safeEncode(data);
    await prefs.setString(_userDataKey, jsonString);
  }

  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_userDataKey);

    if (jsonString != null) {
      // Use safe decoding to handle DateTime objects
      return DataUtils.safeDecode(jsonString);
    }

    return null;
  }

  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userDataKey);
  }

  // Generate default user data
  static Map<String, dynamic> generateDefaultData() {
    return {
      'personalInfo': {
        'name': 'User',
        'nickname': 'User',
        'age': 25,
        'occupation': 'Salaried',
      },
      'financialSummary': {
        'monthlyIncome': 50000,
        'monthlySavings': 10000,
        'savingsRate': 20.0,
        'emergencyFund': 60000,
        'totalInvestments': 240000,
        'netWorth': 300000,
        'healthScore': 75,
      },
      'portfolio': {'Equity': 50.0, 'Debt': 40.0, 'Gold': 10.0},
      'goals': ['Buy a House', 'Emergency Fund'],
      'investments': ['Mutual Funds', 'Fixed Deposits'],
      'preferences': {
        'riskAppetite': 'Medium',
        'budgetingStyle': 'Traditional',
        'autoSuggest': true,
        'proMode': false,
        'reminders': true,
      },
      'recentTransactions': _generateDefaultTransactions(),
      'profileCompletion': {
        'basicInfo': 100,
        'financialInfo': 100,
        'goals': 100,
        'preferences': 100,
        'overall': 100,
      },
    };
  }

  static List<Map<String, dynamic>> _generateDefaultTransactions() {
    return [
      {
        'id': 'sal_001',
        'description': 'Salary Credit',
        'amount': 50000,
        'type': 'income',
        'category': 'Salary',
        'date': DateTime.now()
            .subtract(const Duration(days: 1))
            .toIso8601String(),
        'icon': '💰',
      },
      {
        'id': 'exp_001',
        'description': 'Groceries',
        'amount': -5000,
        'type': 'expense',
        'category': 'Food',
        'date': DateTime.now()
            .subtract(const Duration(days: 2))
            .toIso8601String(),
        'icon': '🛒',
      },
      {
        'id': 'exp_002',
        'description': 'Rent',
        'amount': -15000,
        'type': 'expense',
        'category': 'Housing',
        'date': DateTime.now()
            .subtract(const Duration(days: 3))
            .toIso8601String(),
        'icon': '🏠',
      },
      {
        'id': 'exp_003',
        'description': 'Utilities',
        'amount': -2000,
        'type': 'expense',
        'category': 'Utilities',
        'date': DateTime.now()
            .subtract(const Duration(days: 4))
            .toIso8601String(),
        'icon': '⚡',
      },
      {
        'id': 'exp_004',
        'description': 'Transport',
        'amount': -3000,
        'type': 'expense',
        'category': 'Transport',
        'date': DateTime.now()
            .subtract(const Duration(days: 5))
            .toIso8601String(),
        'icon': '🚗',
      },
    ];
  }
}
