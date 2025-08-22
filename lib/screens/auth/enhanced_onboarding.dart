import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_data_provider.dart';
import '../../providers/user_activity_provider.dart';
import '../../utils/theme.dart';
import '../main_screen.dart';

class EnhancedOnboarding extends StatefulWidget {
  const EnhancedOnboarding({super.key});

  @override
  State<EnhancedOnboarding> createState() => _EnhancedOnboardingState();
}

class _EnhancedOnboardingState extends State<EnhancedOnboarding>
    with TickerProviderStateMixin {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  double _progress = 0.0;

  // Animation controllers
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _incomeController = TextEditingController();
  final TextEditingController _savingsController = TextEditingController();

  // Selected values
  String _selectedOccupation = 'Salaried';
  String _selectedRiskAppetite = 'Moderate';
  final List<String> _selectedGoals = [];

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

    // Initialize animations
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _updateProgress();
    _startAnimations();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _nameController.dispose();
    _ageController.dispose();
    _incomeController.dispose();
    _savingsController.dispose();
    super.dispose();
  }

  void _startAnimations() {
    _fadeController.forward();
    _slideController.forward();
  }

  void _updateProgress() {
    setState(() {
      _progress = (_currentPage + 1) / 7;
    });
  }

  void _nextPage() {
    if (_currentPage < 6) {
      setState(() {
        _currentPage++;
      });
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      _updateProgress();
      _restartAnimations();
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
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      _updateProgress();
      _restartAnimations();
    }
  }

  void _restartAnimations() {
    _fadeController.reset();
    _slideController.reset();
    _fadeController.forward();
    _slideController.forward();
  }

  void _saveDataAndContinue() async {
    try {
      final userProvider = Provider.of<UserDataProvider>(
        context,
        listen: false,
      );
      final activityProvider = Provider.of<UserActivityProvider>(
        context,
        listen: false,
      );

      // Track onboarding completion
      activityProvider.trackActivity(
        'Onboarding',
        'Completed essential data collection',
      );

      // Save user data
      final userData = {
        'personalInfo': {
          'name': _nameController.text.trim(),
          'age': int.tryParse(_ageController.text) ?? 25,
          'occupation': _selectedOccupation,
        },
        'financialSummary': {
          'monthlyIncome': double.tryParse(_incomeController.text) ?? 50000.0,
          'monthlySavings': double.tryParse(_savingsController.text) ?? 10000.0,
          'riskAppetite': _selectedRiskAppetite,
        },
        'goals': _selectedGoals,
        'profileCompletion': {
          'overall': 85,
          'personalInfo': 100,
          'financialInfo': 100,
          'goals': 75,
          'preferences': 75,
        },
      };

      await userProvider.saveUserData(userData);

      // Navigate to main screen
      if (!context.mounted) return;
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const MainScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 800),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppTheme.primaryNavy, AppTheme.accentSkyBlue],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildProgressBar(),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(AppTheme.spacingM),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppTheme.borderRadiusLarge,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                      _updateProgress();
                      _restartAnimations();
                    },
                    children: [
                      _buildWelcomePage(),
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
              _buildNavigationButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Step ${_currentPage + 1} of 8',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${(_progress * 100).round()}% Complete',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: _progress,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomePage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingXL),
                decoration: BoxDecoration(
                  color: AppTheme.primaryNavy.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.rocket_launch,
                  size: 80,
                  color: AppTheme.primaryNavy,
                ),
              ),
              const SizedBox(height: AppTheme.spacingXL),
              Text(
                'Welcome to FinSight!',
                style: AppTheme.heading1.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'Let\'s personalize your financial journey by collecting a few essential details.',
                style: AppTheme.bodyLarge.copyWith(color: AppTheme.textMedium),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingXL),
              Container(
                padding: const EdgeInsets.all(AppTheme.spacingL),
                decoration: BoxDecoration(
                  color: AppTheme.secondaryEmerald.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(
                    AppTheme.borderRadiusMedium,
                  ),
                  border: Border.all(
                    color: AppTheme.secondaryEmerald.withValues(alpha: 0.3),
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.security,
                      color: AppTheme.secondaryEmerald,
                      size: 32,
                    ),
                    const SizedBox(height: AppTheme.spacingS),
                    Text(
                      'Your data is secure and private',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.secondaryEmerald,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNamePage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person, size: 64, color: AppTheme.primaryNavy),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'What\'s your name?',
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'We\'ll use this to personalize your experience',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingXL),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  hintText: 'Enter your full name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.borderRadiusMedium,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.borderRadiusMedium,
                    ),
                    borderSide: BorderSide(
                      color: AppTheme.primaryNavy,
                      width: 2,
                    ),
                  ),
                ),
                textAlign: TextAlign.center,
                style: AppTheme.heading3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAgePage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cake, size: 64, color: AppTheme.primaryNavy),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'How old are you?',
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'This helps us provide age-appropriate financial advice',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingXL),
              TextField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Enter your age',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.borderRadiusMedium,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.borderRadiusMedium,
                    ),
                    borderSide: BorderSide(
                      color: AppTheme.primaryNavy,
                      width: 2,
                    ),
                  ),
                ),
                textAlign: TextAlign.center,
                style: AppTheme.heading3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOccupationPage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.work, size: 64, color: AppTheme.primaryNavy),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'What do you do?',
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'This helps us understand your income patterns',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingXL),
              ...(_occupations
                  .map(
                    (occupation) => Container(
                      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                      child: RadioListTile<String>(
                        title: Text(occupation),
                        value: occupation,
                        groupValue: _selectedOccupation,
                        onChanged: (value) {
                          setState(() {
                            _selectedOccupation = value!;
                          });
                        },
                        activeColor: AppTheme.primaryNavy,
                      ),
                    ),
                  )
                  .toList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIncomePage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.trending_up,
                size: 64,
                color: AppTheme.secondaryEmerald,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'What\'s your monthly income?',
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'This helps us create realistic financial plans',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingXL),
              TextField(
                controller: _incomeController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: '₹ Enter amount',
                  prefixIcon: const Icon(Icons.currency_rupee),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.borderRadiusMedium,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.borderRadiusMedium,
                    ),
                    borderSide: BorderSide(
                      color: AppTheme.secondaryEmerald,
                      width: 2,
                    ),
                  ),
                ),
                style: AppTheme.heading3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSavingsPage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.savings, size: 64, color: AppTheme.accentSkyBlue),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'How much do you save monthly?',
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'This helps us optimize your savings strategy',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingXL),
              TextField(
                controller: _savingsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: '₹ Enter amount',
                  prefixIcon: const Icon(Icons.savings),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.borderRadiusMedium,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.borderRadiusMedium,
                    ),
                    borderSide: BorderSide(
                      color: AppTheme.accentSkyBlue,
                      width: 2,
                    ),
                  ),
                ),
                style: AppTheme.heading3,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRiskAppetitePage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.psychology, size: 64, color: AppTheme.primaryNavy),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'What\'s your risk tolerance?',
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'This helps us recommend suitable investments',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingXL),
              ...(_riskLevels
                  .map(
                    (risk) => Container(
                      margin: const EdgeInsets.only(bottom: AppTheme.spacingM),
                      child: RadioListTile<String>(
                        title: Text(risk),
                        subtitle: Text(_getRiskDescription(risk)),
                        value: risk,
                        groupValue: _selectedRiskAppetite,
                        onChanged: (value) {
                          setState(() {
                            _selectedRiskAppetite = value!;
                          });
                        },
                        activeColor: AppTheme.primaryNavy,
                      ),
                    ),
                  )
                  .toList()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGoalsPage() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Padding(
          padding: const EdgeInsets.all(AppTheme.spacingXL),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.flag, size: 64, color: AppTheme.secondaryEmerald),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'What are your financial goals?',
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Text(
                'Select all that apply (you can add more later)',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppTheme.spacingL),
              Expanded(
                child: ListView.builder(
                  itemCount: _financialGoals.length,
                  itemBuilder: (context, index) {
                    final goal = _financialGoals[index];
                    return CheckboxListTile(
                      title: Text(goal),
                      value: _selectedGoals.contains(goal),
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            _selectedGoals.add(goal);
                          } else {
                            _selectedGoals.remove(goal);
                          }
                        });
                      },
                      activeColor: AppTheme.secondaryEmerald,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Row(
        children: [
          if (_currentPage > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _previousPage,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Colors.white),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppTheme.borderRadiusMedium,
                    ),
                  ),
                ),
                child: const Text(
                  'Previous',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          if (_currentPage > 0) const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton(
              onPressed: _nextPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.primaryNavy,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    AppTheme.borderRadiusMedium,
                  ),
                ),
              ),
              child: Text(
                _currentPage == 7 ? 'Get Started' : 'Next',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getRiskDescription(String risk) {
    switch (risk) {
      case 'Conservative':
        return 'Prefer stable, low-risk investments';
      case 'Moderate':
        return 'Balance between growth and stability';
      case 'Aggressive':
        return 'Seek higher returns with higher risk';
      default:
        return '';
    }
  }
}
