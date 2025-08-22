import 'package:flutter/foundation.dart';
import '../services/user_data_service.dart';

class DashboardProvider with ChangeNotifier {
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = false;
  String? _error;

  Map<String, dynamic>? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Financial metrics
  double get netWorth => _dashboardData?['net_worth']?.toDouble() ?? 0.0;
  double get monthlyIncome =>
      _dashboardData?['monthly_income']?.toDouble() ?? 0.0;
  double get monthlyExpenses =>
      _dashboardData?['monthly_expenses']?.toDouble() ?? 0.0;
  double get monthlySavings =>
      _dashboardData?['monthly_savings']?.toDouble() ?? 0.0;
  double get savingsHealthScore =>
      _dashboardData?['savings_health_score']?.toDouble() ?? 0.0;
  double get budgetUsagePercentage =>
      _dashboardData?['budget_usage_percentage']?.toDouble() ?? 0.0;

  // User profile information
  String get userName => _dashboardData?['user_name'] ?? 'User';
  int get userAge => _dashboardData?['user_age'] ?? 0;
  String get userOccupation =>
      _dashboardData?['user_occupation'] ?? 'Professional';
  double get realEstateValue =>
      _dashboardData?['real_estate_value']?.toDouble() ?? 0.0;
  double get totalEmi => _dashboardData?['total_emi']?.toDouble() ?? 0.0;
  String get riskAppetite => _dashboardData?['risk_appetite'] ?? 'Medium';
  double get savingsTargetPercentage =>
      _dashboardData?['savings_target_percentage']?.toDouble() ?? 20.0;

  List<String> get materialAssets {
    if (_dashboardData?['material_assets'] != null) {
      return List<String>.from(_dashboardData!['material_assets']);
    }
    return [];
  }

  List<String> get existingInvestments {
    if (_dashboardData?['existing_investments'] != null) {
      return List<String>.from(_dashboardData!['existing_investments']);
    }
    return [];
  }

  List<String> get financialGoals {
    if (_dashboardData?['financial_goals'] != null) {
      return List<String>.from(_dashboardData!['financial_goals']);
    }
    return [];
  }

  List<String> get loanTypes {
    if (_dashboardData?['loan_types'] != null) {
      return List<String>.from(_dashboardData!['loan_types']);
    }
    return [];
  }

  List<Map<String, dynamic>> get spendingByCategory {
    if (_dashboardData?['spending_by_category'] != null) {
      return List<Map<String, dynamic>>.from(
        _dashboardData!['spending_by_category'],
      );
    }
    return [];
  }

  List<Map<String, dynamic>> get recentTransactions {
    if (_dashboardData?['recent_transactions'] != null) {
      return List<Map<String, dynamic>>.from(
        _dashboardData!['recent_transactions'],
      );
    }
    return [];
  }

  List<Map<String, dynamic>> get activeGoals {
    if (_dashboardData?['active_goals'] != null) {
      return List<Map<String, dynamic>>.from(_dashboardData!['active_goals']);
    }
    return [];
  }

  List<String> get notifications {
    if (_dashboardData?['notifications'] != null) {
      return List<String>.from(_dashboardData!['notifications']);
    }
    return [];
  }

  Future<void> loadDashboardData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Get real user data instead of using mock data
      final userData = await UserDataService.getUserData();

      if (userData != null) {
        final personalInfo =
            userData['personalInfo'] as Map<String, dynamic>? ?? {};
        final financialSummary =
            userData['financialSummary'] as Map<String, dynamic>? ?? {};
        final recentTransactions =
            userData['recentTransactions'] as List<dynamic>? ?? [];

        _dashboardData = {
          // Financial Summary
          'net_worth': (financialSummary['netWorth'] ?? 0.0).toDouble(),
          'monthly_income': (financialSummary['monthlyIncome'] ?? 0.0)
              .toDouble(),
          'monthly_expenses':
              (financialSummary['monthlyIncome'] ?? 0.0).toDouble() -
              (financialSummary['monthlySavings'] ?? 0.0).toDouble(),
          'monthly_savings': (financialSummary['monthlySavings'] ?? 0.0)
              .toDouble(),
          'savings_health_score': (financialSummary['healthScore'] ?? 70)
              .toInt(),
          'budget_usage_percentage':
              (financialSummary['monthlySavings'] ?? 0.0).toDouble() /
              (financialSummary['monthlyIncome'] ?? 1.0).toDouble() *
              100,
          'spending_by_category': _generateSpendingByCategory(
            (financialSummary['monthlyIncome'] ?? 0.0).toDouble(),
          ),
          'recent_transactions': recentTransactions
              .map((t) => Map<String, dynamic>.from(t))
              .toList(),

          // User Registration Details
          'user_name': personalInfo['name'] ?? 'User',
          'user_age': personalInfo['age'] ?? 25,
          'user_occupation': personalInfo['occupation'] ?? 'Professional',
          'real_estate_value': 0.0,
          'total_emi': 0.0,
          'risk_appetite': 'Medium',
          'savings_target_percentage': 20.0,
          'material_assets': [],
          'existing_investments':
              userData['investments'] as List<dynamic>? ?? [],
          'financial_goals': userData['goals'] as List<dynamic>? ?? [],
          'loan_types': [],
          'has_loans': false,
          'monthly_expenses_actual':
              (financialSummary['monthlyIncome'] ?? 0.0).toDouble() -
              (financialSummary['monthlySavings'] ?? 0.0).toDouble(),
        };
      } else {
        // Fallback for users who haven't completed onboarding
        _dashboardData = {
          // Financial Summary
          'net_worth': 0.0,
          'monthly_income': 0.0,
          'monthly_expenses': 0.0,
          'monthly_savings': 0.0,
          'savings_health_score': 0.0,
          'budget_usage_percentage': 0.0,
          'spending_by_category': [],
          'recent_transactions': [],

          // User Registration Details
          'user_name': 'User',
          'user_age': 0,
          'user_occupation': 'Professional',
          'real_estate_value': 0.0,
          'total_emi': 0.0,
          'risk_appetite': 'Medium',
          'savings_target_percentage': 20.0,
          'material_assets': [],
          'existing_investments': [],
          'financial_goals': [],
          'loan_types': [],
          'has_loans': false,
          'monthly_expenses_actual': 0.0,
        };
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  List<Map<String, dynamic>> _generateSpendingByCategory(double monthlyIncome) {
    // Generate realistic spending categories based on income
    return [
      {'category': 'Food & Dining', 'amount': monthlyIncome * 0.15},
      {'category': 'Transportation', 'amount': monthlyIncome * 0.10},
      {'category': 'Shopping', 'amount': monthlyIncome * 0.08},
      {'category': 'Bills & Utilities', 'amount': monthlyIncome * 0.12},
    ];
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
