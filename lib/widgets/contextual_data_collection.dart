import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_data_provider.dart';
import '../utils/theme.dart';
import '../screens/profile_settings_screen.dart';

class ContextualDataCollection extends StatelessWidget {
  final String tabName;
  final VoidCallback? onComplete;

  const ContextualDataCollection({
    Key? key,
    required this.tabName,
    this.onComplete,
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

        final missingItems = _getMissingItems(userData);
        if (missingItems.isEmpty) {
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
                  Icon(Icons.quiz, color: AppTheme.primaryNavy, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Quick Questions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...missingItems
                  .take(2)
                  .map((item) => _buildQuestionItem(context, item)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ProfileSettingsScreen(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryNavy,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                      ),
                      child: const Text(
                        'Complete Profile',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      // Dismiss the prompt
                    },
                    child: const Text('Skip', style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuestionItem(BuildContext context, Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item['question'],
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          if (item['type'] == 'choice')
            ...(item['options'] as List<String>).map(
              (option) => RadioListTile<String>(
                title: Text(option),
                value: option,
                groupValue: item['currentValue'],
                onChanged: (value) {
                  _updateUserData(context, item['field'], value);
                },
                activeColor: AppTheme.primaryNavy,
                contentPadding: EdgeInsets.zero,
                dense: true,
              ),
            )
          else if (item['type'] == 'text')
            TextField(
              decoration: InputDecoration(
                hintText: item['placeholder'],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              onSubmitted: (value) {
                _updateUserData(context, item['field'], value);
              },
            ),
        ],
      ),
    );
  }

  void _updateUserData(BuildContext context, String field, dynamic value) {
    final userProvider = context.read<UserDataProvider>();
    final currentData = userProvider.userData ?? {};

    // Update the specific field
    final updatedData = Map<String, dynamic>.from(currentData);

    switch (field) {
      case 'budgetingStyle':
        updatedData['preferences'] = {
          ...(updatedData['preferences'] ?? {}),
          'budgetingStyle': value,
        };
        break;
      case 'emergencyFund':
        updatedData['financialSummary'] = {
          ...(updatedData['financialSummary'] ?? {}),
          'emergencyFund': double.tryParse(value.toString()) ?? 0,
        };
        break;
      case 'totalInvestments':
        updatedData['financialSummary'] = {
          ...(updatedData['financialSummary'] ?? {}),
          'totalInvestments': double.tryParse(value.toString()) ?? 0,
        };
        break;
      case 'additionalGoals':
        final currentGoals = List<String>.from(updatedData['goals'] ?? []);
        if (!currentGoals.contains(value)) {
          currentGoals.add(value);
          updatedData['goals'] = currentGoals;
        }
        break;
    }

    userProvider.saveUserData(updatedData);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Updated: $field'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  List<Map<String, dynamic>> _getMissingItems(Map<String, dynamic>? userData) {
    if (userData == null) return [];

    final items = <Map<String, dynamic>>[];

    // Check basic info
    final personalInfo =
        userData['personalInfo'] as Map<String, dynamic>? ?? {};
    if (personalInfo['nickname'] == null) {
      items.add({
        'question': 'What should we call you?',
        'type': 'text',
        'field': 'nickname',
        'placeholder': 'Enter your preferred name',
        'currentValue': personalInfo['name'] ?? '',
      });
    }

    // Check financial info
    final financialSummary =
        userData['financialSummary'] as Map<String, dynamic>? ?? {};
    if (financialSummary['emergencyFund'] == null ||
        financialSummary['emergencyFund'] == 0) {
      items.add({
        'question': 'How much do you have in emergency savings?',
        'type': 'text',
        'field': 'emergencyFund',
        'placeholder': 'Enter amount in ₹',
        'currentValue': '',
      });
    }

    if (financialSummary['totalInvestments'] == null ||
        financialSummary['totalInvestments'] == 0) {
      items.add({
        'question': 'What\'s your total investment portfolio value?',
        'type': 'text',
        'field': 'totalInvestments',
        'placeholder': 'Enter amount in ₹',
        'currentValue': '',
      });
    }

    // Check preferences
    final preferences = userData['preferences'] as Map<String, dynamic>? ?? {};
    if (preferences['budgetingStyle'] == null) {
      items.add({
        'question': 'What\'s your preferred budgeting method?',
        'type': 'choice',
        'field': 'budgetingStyle',
        'options': [
          'Traditional',
          '50/30/20 Rule',
          'Zero-Based',
          'Envelope Method',
        ],
        'currentValue': preferences['budgetingStyle'],
      });
    }

    // Check goals
    final goals = userData['goals'] as List<dynamic>? ?? [];
    if (goals.length < 2) {
      items.add({
        'question': 'What\'s another important financial goal?',
        'type': 'choice',
        'field': 'additionalGoals',
        'options': [
          'Buy a House',
          'Children\'s Education',
          'Travel & Leisure',
          'Debt Repayment',
        ],
        'currentValue': '',
      });
    }

    return items;
  }
}
