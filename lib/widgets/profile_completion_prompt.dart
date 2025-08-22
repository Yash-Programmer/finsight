import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_data_provider.dart';
import '../utils/theme.dart';

class ProfileCompletionPrompt extends StatelessWidget {
  final String tabName;
  final String message;
  final String actionText;
  final VoidCallback onAction;

  const ProfileCompletionPrompt({
    Key? key,
    required this.tabName,
    required this.message,
    required this.actionText,
    required this.onAction,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<UserDataProvider>(
      builder: (context, userProvider, child) {
        final userData = userProvider.userData;
        final profileCompletion =
            userData?['profileCompletion'] as Map<String, dynamic>? ?? {};
        final overallCompletion = profileCompletion['overall'] ?? 0;

        // Don't show if profile is 100% complete
        if (overallCompletion >= 100) {
          return const SizedBox.shrink();
        }

        return Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryNavy.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.primaryNavy.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppTheme.primaryNavy,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Complete Your Profile',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onAction,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryNavy,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: Text(
                        actionText,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      // Dismiss the prompt
                    },
                    child: const Text('Later', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class ProfileCompletionTracker {
  static Map<String, String> getTabSpecificMessages(String tabName) {
    switch (tabName) {
      case 'Dashboard':
        return {
          'message':
              'Complete your financial profile to get personalized insights and recommendations.',
          'actionText': 'Update Profile',
        };
      case 'Planning':
        return {
          'message':
              'Add your current investments and loan details for accurate calculations.',
          'actionText': 'Add Details',
        };
      case 'Predictive':
        return {
          'message':
              'Share your investment preferences for better market predictions.',
          'actionText': 'Set Preferences',
        };
      case 'Transactions':
        return {
          'message':
              'Connect your bank account or add transactions for better tracking.',
          'actionText': 'Add Transactions',
        };
      case 'Reports':
        return {
          'message':
              'Complete your financial data for detailed analytics and insights.',
          'actionText': 'Complete Data',
        };
      default:
        return {
          'message': 'Complete your profile for a better experience.',
          'actionText': 'Update Profile',
        };
    }
  }

  static Map<String, dynamic> calculateProfileCompletion(
    Map<String, dynamic>? userData,
  ) {
    if (userData == null) return {'overall': 0};

    int basicInfo = 0;
    int financialInfo = 0;
    int goals = 0;
    int preferences = 0;

    // Basic Info (25%)
    final personalInfo =
        userData['personalInfo'] as Map<String, dynamic>? ?? {};
    if (personalInfo['name'] != null &&
        personalInfo['name'].toString().isNotEmpty) {
      basicInfo += 25;
    }
    if (personalInfo['age'] != null) {
      basicInfo += 25;
    }
    if (personalInfo['occupation'] != null) {
      basicInfo += 25;
    }
    // Make nickname optional - use name if nickname is not set
    if (personalInfo['nickname'] != null || personalInfo['name'] != null) {
      basicInfo += 25;
    }

    // Financial Info (30%)
    final financialSummary =
        userData['financialSummary'] as Map<String, dynamic>? ?? {};
    if (financialSummary['monthlyIncome'] != null &&
        financialSummary['monthlyIncome'] > 0) {
      financialInfo += 30;
    }
    if (financialSummary['monthlySavings'] != null &&
        financialSummary['monthlySavings'] > 0) {
      financialInfo += 30;
    }
    if (financialSummary['emergencyFund'] != null) {
      financialInfo += 20;
    }
    if (financialSummary['totalInvestments'] != null) {
      financialInfo += 20;
    }

    // Goals (25%)
    final goalsList = userData['goals'] as List<dynamic>? ?? [];
    if (goalsList.isNotEmpty) {
      goals += 50;
    }
    // Make multiple goals optional - give full points for having any goals
    if (goalsList.isNotEmpty) {
      goals += 50;
    }

    // Preferences (20%)
    final preferencesData =
        userData['preferences'] as Map<String, dynamic>? ?? {};
    if (preferencesData['riskAppetite'] != null) {
      preferences += 50;
    }
    // Make budgeting style optional - give full points for having risk appetite
    if (preferencesData['riskAppetite'] != null) {
      preferences += 50;
    }

    final overall =
        ((basicInfo * 0.25) +
                (financialInfo * 0.30) +
                (goals * 0.25) +
                (preferences * 0.20))
            .round();

    return {
      'basicInfo': basicInfo,
      'financialInfo': financialInfo,
      'goals': goals,
      'preferences': preferences,
      'overall': overall,
    };
  }
}
