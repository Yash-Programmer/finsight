import 'package:flutter/foundation.dart';
import '../services/user_data_service.dart';
import '../widgets/profile_completion_prompt.dart';

class UserDataProvider extends ChangeNotifier {
  Map<String, dynamic>? _userData;
  bool _isLoading = false;

  UserDataProvider() {
    // Automatically load user data when provider is created
    _initializeUserData();
  }

  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;
  bool get isUserOnboarded => _userData != null;

  // Get profile completion percentage
  int get profileCompletionPercentage {
    if (_userData != null) {
      final profileCompletion =
          _userData!['profileCompletion'] as Map<String, dynamic>?;
      return profileCompletion?['overall'] ?? 0;
    }
    return 0;
  }

  // Get user's display name
  String get displayName {
    if (_userData != null) {
      final personalInfo = _userData!['personalInfo'] as Map<String, dynamic>?;
      return personalInfo?['nickname'] ?? personalInfo?['name'] ?? 'User';
    }
    return 'User';
  }

  // Get user's monthly income
  double get monthlyIncome {
    if (_userData != null) {
      final financialSummary =
          _userData!['financialSummary'] as Map<String, dynamic>?;
      return (financialSummary?['monthlyIncome'] ?? 0).toDouble();
    }
    return 0;
  }

  // Get user's monthly savings
  double get monthlySavings {
    if (_userData != null) {
      final financialSummary =
          _userData!['financialSummary'] as Map<String, dynamic>?;
      return (financialSummary?['monthlySavings'] ?? 0).toDouble();
    }
    return 0;
  }

  // Get user's savings percentage
  double get savingsPercentage {
    if (_userData != null) {
      final financialSummary =
          _userData!['financialSummary'] as Map<String, dynamic>?;
      return (financialSummary?['savingsRate'] ?? 0).toDouble();
    }
    return 0;
  }

  // Get user's financial health score
  int get healthScore {
    if (_userData != null) {
      final financialSummary =
          _userData!['financialSummary'] as Map<String, dynamic>?;
      return financialSummary?['healthScore'] ?? 70;
    }
    return 70;
  }

  // Get user's net worth
  double get netWorth {
    if (_userData != null) {
      final financialSummary =
          _userData!['financialSummary'] as Map<String, dynamic>?;
      return (financialSummary?['netWorth'] ?? 0).toDouble();
    }
    return 0;
  }

  // Get user's portfolio allocation
  Map<String, double> get portfolioAllocation {
    if (_userData != null) {
      final portfolio = _userData!['portfolio'] as Map<String, dynamic>?;
      if (portfolio != null) {
        return portfolio.map(
          (key, value) => MapEntry(key, (value as num).toDouble()),
        );
      }
    }
    return {};
  }

  // Get user's recent transactions
  List<Map<String, dynamic>> get recentTransactions {
    if (_userData != null) {
      final transactions = _userData!['recentTransactions'] as List<dynamic>?;
      if (transactions != null) {
        return transactions.map((t) => Map<String, dynamic>.from(t)).toList();
      }
    }
    return [];
  }

  // Initialize user data when provider is created
  Future<void> _initializeUserData() async {
    await loadUserData();
  }

  // Load user data on app start
  Future<void> loadUserData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final userData = await UserDataService.getUserData();
      if (userData != null) {
        _userData = userData;
      } else {
        // Load default data if no user data exists
        _userData = UserDataService.generateDefaultData();
        await UserDataService.saveUserData(_userData!);
      }
    } catch (e) {
      // Load default data on error
      _userData = UserDataService.generateDefaultData();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Save user data
  Future<void> saveUserData(Map<String, dynamic> userData) async {
    try {
      // Calculate profile completion
      final profileCompletion =
          ProfileCompletionTracker.calculateProfileCompletion(userData);
      userData['profileCompletion'] = profileCompletion;

      await UserDataService.saveUserData(userData);
      _userData = userData;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // Clear user data (for logout)
  Future<void> clearUserData() async {
    try {
      await UserDataService.clearUserData();
      _userData = null;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // Refresh user data (called when user logs in)
  Future<void> refreshUserData() async {
    await loadUserData();
  }

  // Update user profile
  Future<void> updateUserProfile(Map<String, dynamic> updates) async {
    if (_userData == null) return;

    // Create a new user data with updates
    final updatedData = Map<String, dynamic>.from(_userData!);

    if (updates.containsKey('personalInfo')) {
      updatedData['personalInfo'] = {
        ..._userData!['personalInfo'] as Map<String, dynamic>,
        ...updates['personalInfo'] as Map<String, dynamic>,
      };
    }

    if (updates.containsKey('financialSummary')) {
      updatedData['financialSummary'] = {
        ..._userData!['financialSummary'] as Map<String, dynamic>,
        ...updates['financialSummary'] as Map<String, dynamic>,
      };
    }

    await saveUserData(updatedData);
  }

  // Get personalized greeting based on time of day
  String getPersonalizedGreeting() {
    final hour = DateTime.now().hour;
    final name = displayName;

    if (hour < 12) {
      return 'Good morning, $name! ☀️';
    } else if (hour < 17) {
      return 'Good afternoon, $name! 🌤️';
    } else {
      return 'Good evening, $name! 🌙';
    }
  }

  // Get financial insights based on user data
  List<String> getFinancialInsights() {
    final insights = <String>[];

    if (_userData == null) return insights;

    // Savings rate insights
    if (savingsPercentage < 10) {
      insights.add(
        '💡 Try to save at least 10% of your income for a stronger financial foundation.',
      );
    } else if (savingsPercentage >= 20) {
      insights.add(
        '🎉 Excellent! You\'re saving ${savingsPercentage.toStringAsFixed(0)}% of your income.',
      );
    }

    // Investment insights
    final investments = _userData!['investments'] as List<dynamic>? ?? [];
    if (investments.isEmpty) {
      insights.add(
        '📈 Consider starting your investment journey with mutual funds or SIPs.',
      );
    }

    // Goal-based insights
    final goals = _userData!['goals'] as List<dynamic>? ?? [];
    if (goals.contains('Emergency Fund')) {
      insights.add(
        '🛡️ Aim to build an emergency fund worth 6-12 months of expenses.',
      );
    }

    // Age-based insights
    final personalInfo = _userData!['personalInfo'] as Map<String, dynamic>?;
    final age = personalInfo?['age'] ?? 25;
    if (age < 30) {
      insights.add(
        '⏰ Starting early gives you the power of compounding. Great job!',
      );
    }

    return insights;
  }
}
