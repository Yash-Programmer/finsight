import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../providers/user_data_provider.dart';
import '../utils/theme.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _incomeController = TextEditingController();
  final _savingsController = TextEditingController();
  final _emergencyFundController = TextEditingController();
  final _investmentsController = TextEditingController();

  String _selectedOccupation = 'Salaried';
  String _selectedRiskAppetite = 'Moderate';
  String _selectedBudgetingStyle = '50/30/20';
  List<String> _selectedGoals = [];
  List<String> _selectedInvestments = [];

  bool _autoSuggest = true;
  bool _proMode = false;
  bool _reminders = true;

  final List<String> _occupations = [
    'Salaried',
    'Business Owner',
    'Freelancer',
    'Student',
    'Retired',
    'Other',
  ];

  final List<String> _riskLevels = ['Conservative', 'Moderate', 'Aggressive'];

  final List<String> _budgetingStyles = [
    '50/30/20',
    'Zero-based',
    'Envelope',
    'Pay-yourself-first',
  ];

  final List<String> _financialGoals = [
    'Emergency Fund',
    'Buy a House',
    'Retirement Planning',
    'Children\'s Education',
    'Travel & Leisure',
    'Business Investment',
    'Debt Repayment',
    'Wealth Building',
  ];

  final List<String> _investmentOptions = [
    'Mutual Funds',
    'Fixed Deposits',
    'Direct Stocks',
    'SIPs',
    'Government Bonds',
    'Debt Mutual Funds',
    'Equity Mutual Funds',
    'Gold',
    'Real Estate',
    'PPF',
    'NPS',
  ];

  @override
  void initState() {
    super.initState();
    // Ensure default values are valid
    if (!_occupations.contains(_selectedOccupation)) {
      _selectedOccupation = _occupations.first;
    }
    if (!_riskLevels.contains(_selectedRiskAppetite)) {
      _selectedRiskAppetite = _riskLevels.first;
    }
    if (!_budgetingStyles.contains(_selectedBudgetingStyle)) {
      _selectedBudgetingStyle = _budgetingStyles.first;
    }
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _incomeController.dispose();
    _savingsController.dispose();
    _emergencyFundController.dispose();
    _investmentsController.dispose();
    super.dispose();
  }

  void _loadUserData() {
    final userProvider = context.read<UserDataProvider>();
    final userData = userProvider.userData;

    if (userData != null) {
      final personalInfo =
          userData['personalInfo'] as Map<String, dynamic>? ?? {};
      final financialSummary =
          userData['financialSummary'] as Map<String, dynamic>? ?? {};
      final preferences =
          userData['preferences'] as Map<String, dynamic>? ?? {};
      final goals = userData['goals'] as List<dynamic>? ?? [];
      final investments = userData['investments'] as List<dynamic>? ?? [];

      _nameController.text = personalInfo['name']?.toString() ?? '';
      _ageController.text = personalInfo['age']?.toString() ?? '';
      _incomeController.text =
          financialSummary['monthlyIncome']?.toString() ?? '';
      _savingsController.text =
          financialSummary['monthlySavings']?.toString() ?? '';
      _emergencyFundController.text =
          financialSummary['emergencyFund']?.toString() ?? '';
      _investmentsController.text =
          financialSummary['totalInvestments']?.toString() ?? '';

      _selectedOccupation =
          personalInfo['occupation']?.toString() ?? 'Salaried';
      // Ensure the selected occupation exists in the available options
      if (!_occupations.contains(_selectedOccupation)) {
        _selectedOccupation = 'Salaried';
      }

      _selectedRiskAppetite =
          preferences['riskAppetite']?.toString() ?? 'Moderate';
      // Ensure the selected risk appetite exists in the available options
      if (!_riskLevels.contains(_selectedRiskAppetite)) {
        _selectedRiskAppetite = 'Moderate';
      }

      _selectedBudgetingStyle =
          preferences['budgetingStyle']?.toString() ?? '50/30/20';
      // Ensure the selected budgeting style exists in the available options
      if (!_budgetingStyles.contains(_selectedBudgetingStyle)) {
        _selectedBudgetingStyle = '50/30/20';
      }
      _selectedGoals = goals.map((e) => e.toString()).toList();
      _selectedInvestments = investments.map((e) => e.toString()).toList();

      _autoSuggest = preferences['autoSuggest'] ?? true;
      _proMode = preferences['proMode'] ?? false;
      _reminders = preferences['reminders'] ?? true;
    }
  }

  Future<void> _saveProfile() async {
    if (kDebugMode) debugPrint('Save Profile button pressed');

    // Only validate if fields are not empty (don't require all fields)
    final name = _nameController.text.trim();
    final age = _ageController.text.trim();
    final income = _incomeController.text.trim();
    final savings = _savingsController.text.trim();

    if (name.isNotEmpty && age.isNotEmpty) {
      final ageValue = int.tryParse(age);
      if (ageValue == null || ageValue < 18 || ageValue > 100) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid age (18-100)'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    if (income.isNotEmpty && savings.isNotEmpty) {
      final incomeValue = double.tryParse(income);
      final savingsValue = double.tryParse(savings);

      if (incomeValue == null || incomeValue <= 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid income'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (savingsValue == null || savingsValue < 0) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter a valid savings amount'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (savingsValue > incomeValue) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Savings cannot exceed income'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    if (kDebugMode) debugPrint('Validation passed');

    final userProvider = context.read<UserDataProvider>();
    final currentData = userProvider.userData ?? {};

    final updatedData = {
      'personalInfo': {
        'name': _nameController.text.trim(),
        'nickname': _nameController.text.trim(),
        'age': int.tryParse(_ageController.text) ?? 25,
        'occupation': _selectedOccupation,
      },
      'financialSummary': {
        'monthlyIncome': double.tryParse(_incomeController.text) ?? 0,
        'monthlySavings': double.tryParse(_savingsController.text) ?? 0,
        'savingsRate': _calculateSavingsRate(),
        'emergencyFund': double.tryParse(_emergencyFundController.text) ?? 0,
        'totalInvestments': double.tryParse(_investmentsController.text) ?? 0,
        'netWorth': _calculateNetWorth(),
        'healthScore': _calculateHealthScore(),
      },
      'portfolio': _generatePortfolioAllocation(_selectedRiskAppetite),
      'goals': _selectedGoals,
      'investments': _selectedInvestments,
      'preferences': {
        'riskAppetite': _selectedRiskAppetite,
        'budgetingStyle': _selectedBudgetingStyle,
        'autoSuggest': _autoSuggest,
        'proMode': _proMode,
        'reminders': _reminders,
      },
      'recentTransactions': currentData['recentTransactions'] ?? [],
    };

    try {
      if (kDebugMode) debugPrint('Saving user data...');
      await userProvider.saveUserData(updatedData);
      if (kDebugMode) debugPrint('User data saved successfully');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      debugPrint('Error saving profile: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving profile: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  double _calculateSavingsRate() {
    final income = double.tryParse(_incomeController.text) ?? 0;
    final savings = double.tryParse(_savingsController.text) ?? 0;
    return income > 0 ? (savings / income * 100).roundToDouble() : 0;
  }

  double _calculateNetWorth() {
    final emergencyFund = double.tryParse(_emergencyFundController.text) ?? 0;
    final investments = double.tryParse(_investmentsController.text) ?? 0;
    return emergencyFund + investments;
  }

  int _calculateHealthScore() {
    final savingsRate = _calculateSavingsRate();
    if (savingsRate >= 20) return 90;
    if (savingsRate >= 15) return 80;
    if (savingsRate >= 10) return 70;
    if (savingsRate >= 5) return 60;
    return 50;
  }

  Map<String, double> _generatePortfolioAllocation(String riskAppetite) {
    switch (riskAppetite) {
      case 'Conservative':
        return {'Equity': 30.0, 'Debt': 60.0, 'Gold': 10.0};
      case 'Aggressive':
        return {'Equity': 70.0, 'Debt': 20.0, 'Gold': 10.0};
      default: // Moderate
        return {'Equity': 50.0, 'Debt': 40.0, 'Gold': 10.0};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Settings'),
        backgroundColor: AppTheme.primaryNavy,
        foregroundColor: Colors.white,
      ),
      body: Consumer<UserDataProvider>(
        builder: (context, userProvider, child) {
          final completionPercentage = userProvider.profileCompletionPercentage;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Completion Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.person_outline,
                                color: AppTheme.primaryNavy,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Profile Completion',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: completionPercentage / 100,
                            backgroundColor: Colors.grey[200],
                            valueColor: AlwaysStoppedAnimation<Color>(
                              completionPercentage >= 100
                                  ? Colors.green
                                  : AppTheme.primaryNavy,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '$completionPercentage% Complete',
                            style: TextStyle(
                              fontSize: 14,
                              color: completionPercentage >= 100
                                  ? Colors.green
                                  : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Personal Information Section
                  _buildSectionHeader('Personal Information', Icons.person),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ageController,
                    decoration: const InputDecoration(
                      labelText: 'Age',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _occupations.contains(_selectedOccupation)
                        ? _selectedOccupation
                        : _occupations.first,
                    decoration: const InputDecoration(
                      labelText: 'Occupation',
                      border: OutlineInputBorder(),
                    ),
                    items: _occupations.map((occupation) {
                      return DropdownMenuItem(
                        value: occupation,
                        child: Text(occupation),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedOccupation = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 20),

                  // Financial Information Section
                  _buildSectionHeader(
                    'Financial Information',
                    Icons.account_balance_wallet,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _incomeController,
                    decoration: const InputDecoration(
                      labelText: 'Monthly Income (₹)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _savingsController,
                    decoration: const InputDecoration(
                      labelText: 'Monthly Savings (₹)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _emergencyFundController,
                    decoration: const InputDecoration(
                      labelText: 'Emergency Fund (₹)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _investmentsController,
                    decoration: const InputDecoration(
                      labelText: 'Total Investments (₹)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 20),

                  // Risk Appetite Section
                  _buildSectionHeader('Risk Appetite', Icons.trending_up),
                  const SizedBox(height: 12),
                  ...(_riskLevels.map(
                    (risk) => RadioListTile<String>(
                      title: Text(risk),
                      subtitle: Text(_getRiskDescription(risk)),
                      value: risk,
                      groupValue: _riskLevels.contains(_selectedRiskAppetite)
                          ? _selectedRiskAppetite
                          : _riskLevels.first,
                      onChanged: (value) {
                        setState(() {
                          _selectedRiskAppetite = value!;
                        });
                      },
                      activeColor: AppTheme.primaryNavy,
                    ),
                  )),
                  const SizedBox(height: 20),

                  // Financial Goals Section
                  _buildSectionHeader('Financial Goals', Icons.flag),
                  const SizedBox(height: 12),
                  const Text(
                    'Select your primary financial goals (up to 3):',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  ...(_financialGoals.map(
                    (goal) => CheckboxListTile(
                      title: Text(goal),
                      value: _selectedGoals.contains(goal),
                      onChanged: (value) {
                        setState(() {
                          if (value == true && _selectedGoals.length < 3) {
                            _selectedGoals.add(goal);
                          } else if (value == false) {
                            _selectedGoals.remove(goal);
                          }
                        });
                      },
                      activeColor: AppTheme.primaryNavy,
                    ),
                  )),
                  const SizedBox(height: 20),

                  // Investment Preferences Section
                  _buildSectionHeader(
                    'Investment Preferences',
                    Icons.account_balance,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Select your current or preferred investments:',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _investmentOptions.map((investment) {
                      final isSelected = _selectedInvestments.contains(
                        investment,
                      );
                      return FilterChip(
                        label: Text(investment),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedInvestments.add(investment);
                            } else {
                              _selectedInvestments.remove(investment);
                            }
                          });
                        },
                        selectedColor: AppTheme.primaryNavy.withOpacity(0.2),
                        checkmarkColor: AppTheme.primaryNavy,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),

                  // Preferences Section
                  _buildSectionHeader('Preferences', Icons.settings),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _budgetingStyles.contains(_selectedBudgetingStyle)
                        ? _selectedBudgetingStyle
                        : _budgetingStyles.first,
                    decoration: const InputDecoration(
                      labelText: 'Budgeting Style',
                      border: OutlineInputBorder(),
                    ),
                    items: _budgetingStyles
                        .map(
                          (style) => DropdownMenuItem(
                            value: style,
                            child: Text(style),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedBudgetingStyle = value!;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Auto Suggestions'),
                    subtitle: const Text(
                      'Get personalized financial suggestions',
                    ),
                    value: _autoSuggest,
                    onChanged: (value) {
                      setState(() {
                        _autoSuggest = value;
                      });
                    },
                    activeColor: AppTheme.primaryNavy,
                  ),
                  SwitchListTile(
                    title: const Text('Pro Mode'),
                    subtitle: const Text(
                      'Advanced features and detailed analytics',
                    ),
                    value: _proMode,
                    onChanged: (value) {
                      setState(() {
                        _proMode = value;
                      });
                    },
                    activeColor: AppTheme.primaryNavy,
                  ),
                  SwitchListTile(
                    title: const Text('Reminders'),
                    subtitle: const Text(
                      'Get notifications for important financial tasks',
                    ),
                    value: _reminders,
                    onChanged: (value) {
                      setState(() {
                        _reminders = value;
                      });
                    },
                    activeColor: AppTheme.primaryNavy,
                  ),
                  const SizedBox(height: 20),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (kDebugMode)
                          debugPrint('Save Profile button clicked!');
                        _saveProfile();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryNavy,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Save Profile',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.primaryNavy),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  String _getRiskDescription(String risk) {
    switch (risk) {
      case 'Conservative':
        return 'Prefer stable, low-risk investments with steady returns';
      case 'Moderate':
        return 'Balance between growth and stability';
      case 'Aggressive':
        return 'Seek higher returns and comfortable with market volatility';
      default:
        return '';
    }
  }
}
