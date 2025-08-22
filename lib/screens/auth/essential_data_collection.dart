import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/user_data_provider.dart';
import '../../utils/theme.dart';
import '../main_screen.dart';

class EssentialDataCollection extends StatefulWidget {
  const EssentialDataCollection({super.key});

  @override
  State<EssentialDataCollection> createState() =>
      _EssentialDataCollectionState();
}

class _EssentialDataCollectionState extends State<EssentialDataCollection>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _progress = 0.0;

  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _incomeController = TextEditingController();
  final TextEditingController _savingsController = TextEditingController();

  // Selected values
  String _selectedOccupation = 'Salaried';
  String _selectedRiskAppetite = 'Moderate';
  final List<String> _selectedGoals = [];
  int _age = 25;

  final List<_StepMeta> _steps = const [
    _StepMeta('Name', Icons.person_outline),
    _StepMeta('Age', Icons.cake_outlined),
    _StepMeta('Occupation', Icons.work_outline),
    _StepMeta('Income', Icons.currency_rupee_outlined),
    _StepMeta('Savings', Icons.savings_outlined),
    _StepMeta('Risk', Icons.trending_up),
    _StepMeta('Goals', Icons.flag_outlined),
  ];

  // Options
  final List<String> _occupations = [
    'Salaried',
    'Business Owner',
    'Freelancer',
    'Student',
    'Retired',
    'Other',
  ];

  final List<String> _riskLevels = ['Conservative', 'Moderate', 'Aggressive'];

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

  @override
  void initState() {
    super.initState();
    _ageController.text = _age.toString();
    _updateProgress();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _incomeController.dispose();
    _savingsController.dispose();
    super.dispose();
  }

  void _updateProgress() {
    setState(() {
      _progress = (_currentPage + 1) / 7;
    });
  }

  void _nextPage() {
    // Gate by step validation
    final error = _getStepValidationError(_currentPage);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red),
      );
      return;
    }

    if (_currentPage < 6) {
      setState(() => _currentPage++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _updateProgress();
    } else {
      _saveDataAndContinue();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      setState(() {
        _currentPage--;
      });
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      _updateProgress();
    }
  }

  void _saveDataAndContinue() async {
    // Validate required fields
    if (_nameController.text.trim().isEmpty ||
        _incomeController.text.trim().isEmpty ||
        _savingsController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validate goals selection
    if (_selectedGoals.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one financial goal'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    final age = _age;
    final income = double.tryParse(_incomeController.text);
    final savings = double.tryParse(_savingsController.text);

    if (income == null || savings == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter valid numbers'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (savings > income) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Savings cannot exceed income'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Create user data
    final userData = {
      'personalInfo': {
        'name': _nameController.text.trim(),
        'nickname': _nameController.text.trim(),
        'age': age,
        'occupation': _selectedOccupation,
      },
      'financialSummary': {
        'monthlyIncome': income,
        'monthlySavings': savings,
        'savingsRate': (savings / income * 100).roundToDouble(),
        'emergencyFund': savings * 6, // 6 months of savings
        'totalInvestments': savings * 12, // 1 year of savings
        'netWorth': savings * 12, // Starting net worth
        'healthScore': _calculateHealthScore(income, savings),
      },
      'portfolio': _generatePortfolioAllocation(_selectedRiskAppetite),
      'goals': _selectedGoals,
      'investments': _generateDefaultInvestments(_selectedRiskAppetite),
      'preferences': {
        'riskAppetite': _selectedRiskAppetite,
        'budgetingStyle': 'Traditional',
        'autoSuggest': true,
        'proMode': false,
        'reminders': true,
      },
      'recentTransactions': _generateDefaultTransactions(income, savings),
      'profileCompletion': {
        'basicInfo': 100,
        'financialInfo': 100,
        'goals': 100,
        'preferences': 100,
        'overall': 100,
      },
    };

    try {
      // Show a simple success message first
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data saved successfully! Navigating to main app...'),
          backgroundColor: Colors.green,
        ),
      );

      // Save user data
      final userProvider = context.read<UserDataProvider>();
      await userProvider.saveUserData(userData);

      // Navigate to main app
      if (!context.mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const MainScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  int _calculateHealthScore(double income, double savings) {
    final savingsRate = (savings / income) * 100;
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

  List<String> _generateDefaultInvestments(String riskAppetite) {
    switch (riskAppetite) {
      case 'Conservative':
        return ['Fixed Deposits', 'Government Bonds', 'Debt Mutual Funds'];
      case 'Aggressive':
        return ['Equity Mutual Funds', 'Direct Stocks', 'SIPs'];
      default: // Moderate
        return ['Mutual Funds', 'Fixed Deposits', 'SIPs'];
    }
  }

  List<Map<String, dynamic>> _generateDefaultTransactions(
    double income,
    double savings,
  ) {
    final expenses = income - savings;
    return [
      {
        'id': '1',
        'amount': income,
        'type': 'income',
        'category': 'Salary',
        'description': 'Monthly Salary',
        'date': DateTime.now()
            .subtract(const Duration(days: 5))
            .toIso8601String(),
      },
      {
        'id': '2',
        'amount': expenses * 0.3,
        'type': 'expense',
        'category': 'Food & Dining',
        'description': 'Monthly Groceries',
        'date': DateTime.now()
            .subtract(const Duration(days: 3))
            .toIso8601String(),
      },
      {
        'id': '3',
        'amount': expenses * 0.2,
        'type': 'expense',
        'category': 'Transportation',
        'description': 'Fuel & Transport',
        'date': DateTime.now()
            .subtract(const Duration(days: 2))
            .toIso8601String(),
      },
      {
        'id': '4',
        'amount': savings,
        'type': 'savings',
        'category': 'Savings',
        'description': 'Monthly Savings',
        'date': DateTime.now()
            .subtract(const Duration(days: 1))
            .toIso8601String(),
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const Positioned.fill(child: AnimatedPremiumBackground()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 900;
                final content = _buildContentCard();
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    children: [
                      _buildPremiumHeader(),
                      Expanded(
                        child: isWide
                            ? Row(
                                children: [
                                  Expanded(child: _buildLeftHeroPanel()),
                                  Expanded(child: content),
                                ],
                              )
                            : content,
                      ),
                      _buildBottomNav(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLeftHeroPanel() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 10, 0),
      child: GlassmorphismContainer(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildProgressRing(size: 80),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Let\'s personalize FinSight',
                        style: AppTheme.heading1.copyWith(fontSize: 22),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Answer a few quick questions to tailor insights',
                        style: AppTheme.caption.copyWith(
                          color: AppTheme.textMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildStepChips(),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bolt, color: AppTheme.secondaryEmerald),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Tip: You can refine details later in Profile',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textMedium,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.6)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildNamePage(),
              _buildAgePage(),
              _buildOccupationPage(),
              _buildIncomePage(),
              _buildSavingsPage(),
              _buildRiskAppetitePage(),
              _buildGoalsPage(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          if (_currentPage > 0)
            Expanded(
              child: TextButton.icon(
                onPressed: _previousPage,
                icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                label: const Text('Back'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  foregroundColor: AppTheme.primaryNavy,
                ),
              ),
            ),
          if (_currentPage > 0) const SizedBox(width: 16),
          Expanded(
            child: GradientButton(
              text: _currentPage == 6 ? 'Finish' : 'Continue',
              onPressed: _isCurrentStepValid() ? _nextPage : null,
              height: 54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNamePage() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: "What's your name?",
            subtitle: "We'll use this to personalize your experience",
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 40),
          _buildTextField(
            controller: _nameController,
            label: 'Full Name',
            icon: Icons.person,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildAgePage() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: 'How old are you?',
            subtitle: 'This helps us provide age-appropriate financial advice',
            icon: Icons.cake_outlined,
          ),
          const SizedBox(height: 24),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$_age',
                    style: const TextStyle(
                      fontSize: 44,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'years',
                    style: TextStyle(color: AppTheme.textMedium, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.primaryNavy,
              inactiveTrackColor: Colors.grey.shade300,
              thumbColor: AppTheme.primaryNavy,
              overlayColor: AppTheme.primaryNavy.withValues(alpha: 0.1),
            ),
            child: Slider(
              min: 16,
              max: 75,
              divisions: 59,
              value: _age.toDouble(),
              label: '$_age',
              onChanged: (v) {
                setState(() {
                  _age = v.round();
                  _ageController.text = _age.toString();
                });
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOccupationPage() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: 'What do you do?',
            subtitle:
                'Your occupation helps us understand your income stability',
            icon: Icons.work_outline,
          ),
          const SizedBox(height: 16),
          _SingleSelectGrid(
            options: _occupations
                .map(
                  (o) => _OptionData(
                    label: o,
                    icon: _occupationIcon(o),
                    subtitle: _occupationSubtitle(o),
                  ),
                )
                .toList(),
            selectedLabel: _selectedOccupation,
            onSelected: (label) => setState(() => _selectedOccupation = label),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomePage() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: "What's your monthly income?",
            subtitle: 'This helps us create personalized financial plans',
            icon: Icons.currency_rupee_outlined,
          ),
          const SizedBox(height: 24),
          _buildTextField(
            controller: _incomeController,
            label: 'Monthly Income (₹)',
            icon: Icons.attach_money,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final amount in ['20,000', '40,000', '60,000', '1,00,000'])
                _QuickPickChip(
                  label: '₹$amount',
                  onTap: () => setState(
                    () => _incomeController.text = amount.replaceAll(',', ''),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSavingsPage() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: 'How much do you save monthly?',
            subtitle:
                'This helps us calculate your savings rate and financial health',
            icon: Icons.savings_outlined,
          ),
          const SizedBox(height: 24),
          _buildTextField(
            controller: _savingsController,
            label: 'Monthly Savings (₹)',
            icon: Icons.savings,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          _buildSavingsRateRow(),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final amount in ['5,000', '10,000', '15,000', '20,000'])
                _QuickPickChip(
                  label: '₹$amount',
                  onTap: () => setState(
                    () => _savingsController.text = amount.replaceAll(',', ''),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRiskAppetitePage() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: "What's your risk tolerance?",
            subtitle: 'This helps us suggest appropriate investment strategies',
            icon: Icons.trending_up,
          ),
          const SizedBox(height: 16),
          _SingleSelectGrid(
            options: _riskLevels
                .map(
                  (r) => _OptionData(
                    label: r,
                    icon: _riskIcon(r),
                    subtitle: _getRiskDescription(r),
                  ),
                )
                .toList(),
            selectedLabel: _selectedRiskAppetite,
            onSelected: (label) =>
                setState(() => _selectedRiskAppetite = label),
          ),
        ],
      ),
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

  Widget _buildGoalsPage() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(
            title: 'What are your financial goals?',
            subtitle: 'Select up to 3 primary goals (you can add more later)',
            icon: Icons.flag_outlined,
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final goal in _financialGoals)
                    _MultiSelectCard(
                      data: _OptionData(
                        label: goal,
                        icon: _goalIcon(goal),
                        subtitle: null,
                      ),
                      selected: _selectedGoals.contains(goal),
                      onTap: () {
                        setState(() {
                          final already = _selectedGoals.contains(goal);
                          if (already) {
                            _selectedGoals.remove(goal);
                          } else {
                            if (_selectedGoals.length >= 3) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('You can select up to 3 goals'),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                            } else {
                              _selectedGoals.add(goal);
                            }
                          }
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
          if (_selectedGoals.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text(
                'Please select at least one goal',
                style: TextStyle(color: Colors.red, fontSize: 14),
              ),
            ),
        ],
      ),
    );
  }

  // UI helpers
  Widget _buildPremiumHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: GlassmorphismContainer(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryNavy.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Step ${_currentPage + 1} of 7',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${(_progress * 100).round()}% Complete',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMedium,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, c) {
                final width = c.maxWidth;
                final progressWidth = width * _progress;
                return Container(
                  height: 12,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                  child: Stack(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 400),
                        width: progressWidth,
                        decoration: BoxDecoration(
                          gradient: AppTheme.accentGradient,
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: AppTheme.softShadow,
                        ),
                      ),
                      // subtle shine
                      Positioned.fill(
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: 0.25,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(999),
                                gradient: const LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.white, Colors.transparent],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: AppTheme.accentGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Text(
                  title,
                  key: ValueKey(title),
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppTheme.textMedium,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                height: 3,
                width: 80,
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey[50],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppTheme.primaryNavy, width: 1.6),
        ),
      ),
    );
  }

  // Validation helpers
  bool _isCurrentStepValid() => _getStepValidationError(_currentPage) == null;

  String? _getStepValidationError(int page) {
    switch (page) {
      case 0:
        return _nameController.text.trim().isEmpty
            ? 'Please enter your name'
            : null;
      case 1:
        return (_age < 16 || _age > 75) ? 'Please select a valid age' : null;
      case 2:
        return _selectedOccupation.isEmpty
            ? 'Please select an occupation'
            : null;
      case 3:
        final income = double.tryParse(_incomeController.text);
        return (income == null || income <= 0)
            ? 'Please enter a valid monthly income'
            : null;
      case 4:
        final income = double.tryParse(_incomeController.text) ?? 0;
        final savings = double.tryParse(_savingsController.text);
        if (savings == null || savings < 0) {
          return 'Please enter a valid monthly savings amount';
        }
        if (income > 0 && savings > income) {
          return 'Savings cannot exceed income';
        }
        return null;
      case 5:
        return _selectedRiskAppetite.isEmpty
            ? 'Please choose your risk tolerance'
            : null;
      case 6:
        return _selectedGoals.isEmpty
            ? 'Please select at least one financial goal'
            : null;
      default:
        return null;
    }
  }

  Widget _buildSavingsRateRow() {
    final income = double.tryParse(_incomeController.text) ?? 0;
    final savings = double.tryParse(_savingsController.text) ?? 0;
    final rate = (income > 0)
        ? ((savings / income) * 100).clamp(0, 999).toDouble()
        : 0;
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            boxShadow: AppTheme.cardShadow,
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.percent,
                size: 16,
                color: AppTheme.accentSkyBlue,
              ),
              const SizedBox(width: 6),
              Text(
                'Savings rate: ${rate.isFinite ? rate.toStringAsFixed(0) : '0'}% ',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        if (income > 0)
          Text(
            'Keep it above 20% for a healthy score',
            style: AppTheme.caption.copyWith(color: AppTheme.textMedium),
          ),
      ],
    );
  }

  IconData _occupationIcon(String occupation) {
    switch (occupation) {
      case 'Salaried':
        return Icons.work_outline;
      case 'Business Owner':
        return Icons.storefront;
      case 'Freelancer':
        return Icons.laptop_mac;
      case 'Student':
        return Icons.school;
      case 'Retired':
        return Icons.beach_access_outlined;
      default:
        return Icons.person_outline;
    }
  }

  String _occupationSubtitle(String occupation) {
    switch (occupation) {
      case 'Salaried':
        return 'Fixed monthly income';
      case 'Business Owner':
        return 'Variable, business-driven income';
      case 'Freelancer':
        return 'Project-based income';
      case 'Student':
        return 'Learning and early planning';
      case 'Retired':
        return 'Post-career income';
      default:
        return 'Other occupation';
    }
  }

  IconData _riskIcon(String risk) {
    switch (risk) {
      case 'Conservative':
        return Icons.shield_moon_outlined;
      case 'Moderate':
        return Icons.track_changes_outlined;
      case 'Aggressive':
        return Icons.whatshot_outlined;
      default:
        return Icons.trending_up;
    }
  }

  IconData _goalIcon(String goal) {
    if (goal.contains('Emergency')) return Icons.health_and_safety_outlined;
    if (goal.contains('House')) return Icons.house_outlined;
    if (goal.contains('Retirement')) return Icons.event_seat_outlined;
    if (goal.contains('Children')) return Icons.child_friendly_outlined;
    if (goal.contains('Travel')) return Icons.flight_takeoff;
    if (goal.contains('Business')) return Icons.business_center_outlined;
    if (goal.contains('Debt')) return Icons.receipt_long_outlined;
    if (goal.contains('Wealth')) return Icons.ssid_chart_outlined;
    return Icons.flag_outlined;
  }

  Widget _buildStepChips() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (int i = 0; i < _steps.length; i++)
          _StepChip(
            label: _steps[i].label,
            icon: _steps[i].icon,
            state: i < _currentPage
                ? StepState.done
                : (i == _currentPage ? StepState.active : StepState.todo),
          ),
      ],
    );
  }

  Widget _buildProgressRing({double size = 72}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: _progress),
      duration: const Duration(milliseconds: 400),
      builder: (context, value, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _RingPainter(progress: value),
              ),
              Text(
                '${(value * 100).round()}%',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------- Reusable UI Components (private to this file) ----------

class _OptionData {
  final String label;
  final IconData icon;
  final String? subtitle;
  _OptionData({required this.label, required this.icon, this.subtitle});
}

class _SingleSelectGrid extends StatelessWidget {
  final List<_OptionData> options;
  final String selectedLabel;
  final ValueChanged<String> onSelected;

  const _SingleSelectGrid({
    required this.options,
    required this.selectedLabel,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 520;
        final itemWidth = isWide
            ? (constraints.maxWidth - 12) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: options.map((o) {
            final selected = o.label == selectedLabel;
            return SizedBox(
              width: itemWidth,
              child: _SelectableCard(
                data: o,
                selected: selected,
                onTap: () => onSelected(o.label),
              ),
            );
          }).toList(),
        );
      },
    );
  }
}

class _MultiSelectCard extends StatelessWidget {
  final _OptionData data;
  final bool selected;
  final VoidCallback onTap;

  const _MultiSelectCard({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _SelectableCard(data: data, selected: selected, onTap: onTap);
  }
}

class _SelectableCard extends StatelessWidget {
  final _OptionData data;
  final bool selected;
  final VoidCallback onTap;

  const _SelectableCard({
    required this.data,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.02 : 1.0,
      duration: const Duration(milliseconds: 150),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected
                ? AppTheme.primaryNavy.withValues(alpha: 0.06)
                : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppTheme.primaryNavy : Colors.grey.shade200,
              width: selected ? 1.6 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
              if (selected)
                BoxShadow(
                  color: AppTheme.accentSkyBlue.withValues(alpha: 0.25),
                  blurRadius: 18,
                  spreadRadius: 2,
                  offset: const Offset(0, 6),
                ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: selected
                      ? AppTheme.primaryNavy.withValues(alpha: 0.12)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  data.icon,
                  color: selected ? AppTheme.primaryNavy : Colors.grey[700],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.label,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: selected ? AppTheme.primaryNavy : Colors.black87,
                      ),
                    ),
                    if (data.subtitle != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        data.subtitle!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textMedium,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected ? Icons.check_circle : Icons.circle_outlined,
                color: selected ? AppTheme.primaryNavy : Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickPickChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickPickChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

// Step meta
class _StepMeta {
  final String label;
  final IconData icon;
  const _StepMeta(this.label, this.icon);
}

enum StepState { done, active, todo }

class _StepChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final StepState state;
  const _StepChip({
    required this.label,
    required this.icon,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final isDone = state == StepState.done;
    final isActive = state == StepState.active;
    final bg = isActive
        ? AppTheme.accentSkyBlue.withValues(alpha: 0.15)
        : (isDone
              ? AppTheme.secondaryEmerald.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.7));
    final borderColor = isActive
        ? AppTheme.accentSkyBlue
        : (isDone
              ? AppTheme.secondaryEmerald
              : Colors.white.withValues(alpha: 0.5));
    final fg = isActive
        ? AppTheme.accentSkyBlue
        : (isDone ? AppTheme.secondaryEmerald : AppTheme.textMedium);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: borderColor.withValues(alpha: 0.8)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isDone ? Icons.check_circle : icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress; // 0..1
  _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = 8.0;
    final rect = Offset.zero & size;
    final center = rect.center;
    final radius = size.width / 2 - stroke;

    final basePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(center, radius, basePaint);

    final gradient = SweepGradient(
      startAngle: -3.14 / 2,
      endAngle: -3.14 / 2 + progress * 6.283,
      colors: const [AppTheme.accentSkyBlue, AppTheme.secondaryEmerald],
    );
    final progressPaint = Paint()
      ..shader = gradient.createShader(
        Rect.fromCircle(center: center, radius: radius),
      )
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    final start = -3.14 / 2;
    final sweep = progress * 6.283;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
