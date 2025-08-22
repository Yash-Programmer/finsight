import 'package:flutter/foundation.dart';
import '../services/user_data_service.dart';

// Deprecated: Unused legacy provider (profile). Removed during cleanup on 2025-08-13.
class ProfileProvider with ChangeNotifier {
  List<Map<String, dynamic>> _goals = [];
  Map<String, dynamic> _statistics = {};
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get goals => _goals;
  Map<String, dynamic> get statistics => _statistics;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadGoals() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Load real user data to generate goals
      final userData = await UserDataService.getUserData();

      if (userData != null) {
        final financialSummary =
            userData['financialSummary'] as Map<String, dynamic>? ?? {};
        final monthlyIncome = (financialSummary['monthlyIncome'] ?? 50000)
            .toDouble();
        final monthlySavings = (financialSummary['monthlySavings'] ?? 10000)
            .toDouble();
        final userGoals = userData['goals'] as List<dynamic>? ?? [];

        _goals = [];
        int goalId = 1;

        // Generate goals based on user's selected financial goals
        for (dynamic goal in userGoals) {
          Map<String, dynamic> goalData = _createGoalFromUserSelection(
            goal.toString(),
            goalId,
            monthlyIncome,
            monthlySavings,
          );
          _goals.add(goalData);
          goalId++;
        }

        // If no goals selected, add default emergency fund
        if (_goals.isEmpty) {
          _goals.add({
            'id': 1,
            'title': 'Emergency Fund',
            'target_amount': monthlySavings * 6,
            'current_amount': monthlySavings * 2,
            'progress_percentage': 33.3,
            'target_date': DateTime.now()
                .add(const Duration(days: 365))
                .toIso8601String(),
            'priority': 'high',
            'is_achieved': false,
          });
        }
      } else {
        _goals = [];
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Map<String, dynamic> _createGoalFromUserSelection(
    String goalType,
    int id,
    double monthlyIncome,
    double monthlySavings,
  ) {
    switch (goalType) {
      case 'Emergency Fund':
        return {
          'id': id,
          'title': 'Emergency Fund',
          'target_amount': monthlySavings * 6, // 6 months of savings
          'current_amount': monthlySavings * 2, // 2 months already saved
          'progress_percentage': 33.3,
          'target_date': DateTime.now()
              .add(const Duration(days: 365))
              .toIso8601String(),
          'priority': 'high',
          'is_achieved': false,
        };
      case 'House Down Payment':
        return {
          'id': id,
          'title': 'House Down Payment',
          'target_amount': monthlyIncome * 24, // 2 years income
          'current_amount': monthlyIncome * 8, // 8 months saved
          'progress_percentage': 33.3,
          'target_date': DateTime.now()
              .add(const Duration(days: 730))
              .toIso8601String(),
          'priority': 'high',
          'is_achieved': false,
        };
      case 'Retirement':
        return {
          'id': id,
          'title': 'Retirement Planning',
          'target_amount': monthlyIncome * 300, // 25 years income
          'current_amount': monthlyIncome * 24, // 2 years saved
          'progress_percentage': 8.0,
          'target_date': DateTime.now()
              .add(const Duration(days: 9125))
              .toIso8601String(), // 25 years
          'priority': 'medium',
          'is_achieved': false,
        };
      case 'Vacation':
        return {
          'id': id,
          'title': 'Dream Vacation',
          'target_amount': monthlyIncome * 2, // 2 months income
          'current_amount': monthlyIncome * 0.5, // Half month saved
          'progress_percentage': 25.0,
          'target_date': DateTime.now()
              .add(const Duration(days: 180))
              .toIso8601String(),
          'priority': 'low',
          'is_achieved': false,
        };
      default:
        return {
          'id': id,
          'title': goalType,
          'target_amount': monthlyIncome * 4, // 4 months income
          'current_amount': monthlyIncome * 1, // 1 month saved
          'progress_percentage': 25.0,
          'target_date': DateTime.now()
              .add(const Duration(days: 365))
              .toIso8601String(),
          'priority': 'medium',
          'is_achieved': false,
        };
    }
  }

  Future<void> loadStatistics() async {
    try {
      await Future.delayed(const Duration(milliseconds: 500));
      _statistics = {
        'account_age_days': 45,
        'total_transactions': 127,
        'total_goals': 3,
        'achieved_goals': 1,
        'goal_achievement_rate': 33.3,
        'total_investments': 5,
      };
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<bool> createGoal(Map<String, dynamic> goalData) async {
    try {
      _goals.add(goalData);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateGoal(int goalId, Map<String, dynamic> updates) async {
    try {
      final goalIndex = _goals.indexWhere((goal) => goal['id'] == goalId);
      if (goalIndex != -1) {
        _goals[goalIndex] = {..._goals[goalIndex], ...updates};
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }
}
