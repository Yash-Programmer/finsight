import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import '../../providers/user_activity_provider.dart';
import '../../widgets/profile_completion_prompt.dart';
import '../profile_settings_screen.dart';

// Mode for SIP Calculator
enum _SipCalcMode { sip, lumpsum }

// Helper class for SIP Fund
class _SIPFund {
  final String name;
  final double sipAmount;
  final int years;
  final double returnRate;
  _SIPFund(this.name, this.sipAmount, this.years, this.returnRate);
}

// Helper class for Goal SIP
class _GoalSIP {
  final String name;
  final double targetAmount;
  final int years;
  final double returnRate;
  _GoalSIP(this.name, this.targetAmount, this.years, this.returnRate);
}

// Helper class for Liquid Asset
class _LiquidAsset {
  final String name;
  final double amount;
  _LiquidAsset(this.name, this.amount);
}

class PlanningTab extends StatefulWidget {
  const PlanningTab({super.key});

  @override
  State<PlanningTab> createState() => _PlanningTabState();
}

class _PlanningTabState extends State<PlanningTab>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // SIP calculator mode (SIP vs Lumpsum)
  _SipCalcMode _sipCalcMode = _SipCalcMode.sip;

  // SIP Calculator controllers and state
  final TextEditingController _sipAmountController = TextEditingController(
    text: '5000',
  );
  final TextEditingController _sipReturnController = TextEditingController(
    text: '12',
  );
  final TextEditingController _sipYearsController = TextEditingController(
    text: '10',
  );
  double _sipTotalInvestment = 0;
  double _sipTotalReturns = 0;
  double _sipMaturityAmount = 0;

  // Lumpsum Calculator controllers
  final TextEditingController _lumpAmountController = TextEditingController(
    text: '100000',
  );
  final TextEditingController _lumpReturnController = TextEditingController(
    text: '12',
  );
  final TextEditingController _lumpYearsController = TextEditingController(
    text: '10',
  );

  // SIP vs Lump Sum controllers and state
  final TextEditingController _sipVsSIPAmountController = TextEditingController(
    text: '5000',
  );
  final TextEditingController _sipVsLumpSumController = TextEditingController(
    text: '60000',
  );
  final TextEditingController _sipVsReturnController = TextEditingController(
    text: '12',
  );
  final TextEditingController _sipVsYearsController = TextEditingController(
    text: '10',
  );

  // Goal-based SIP planning state
  final List<_GoalSIP> _goalSIPs = [
    _GoalSIP('House', 2000000, 10, 12),
    _GoalSIP('Education', 1500000, 8, 12),
    _GoalSIP('Retirement', 5000000, 20, 12),
  ];

  // Controllers for Goal-based SIP
  final List<TextEditingController> _goalNameControllers = [];
  final List<TextEditingController> _goalTargetControllers = [];
  final List<TextEditingController> _goalYearsControllers = [];
  final List<TextEditingController> _goalReturnControllers = [];

  void _initGoalControllers() {
    _goalNameControllers.clear();
    _goalTargetControllers.clear();
    _goalYearsControllers.clear();
    _goalReturnControllers.clear();
    for (final goal in _goalSIPs) {
      _goalNameControllers.add(TextEditingController(text: goal.name));
      _goalTargetControllers.add(
        TextEditingController(text: goal.targetAmount.toStringAsFixed(0)),
      );
      _goalYearsControllers.add(
        TextEditingController(text: goal.years.toString()),
      );
      _goalReturnControllers.add(
        TextEditingController(text: goal.returnRate.toStringAsFixed(1)),
      );
    }
  }

  void _addGoalSIP() {
    setState(() {
      _goalSIPs.add(_GoalSIP('New Goal', 1000000, 10, 12));
      _goalNameControllers.add(TextEditingController(text: 'New Goal'));
      _goalTargetControllers.add(TextEditingController(text: '1000000'));
      _goalYearsControllers.add(TextEditingController(text: '10'));
      _goalReturnControllers.add(TextEditingController(text: '12'));
    });
  }

  void _removeGoalSIP(int index) {
    setState(() {
      _goalSIPs.removeAt(index);
      _goalNameControllers[index].dispose();
      _goalTargetControllers[index].dispose();
      _goalYearsControllers[index].dispose();
      _goalReturnControllers[index].dispose();
      _goalNameControllers.removeAt(index);
      _goalTargetControllers.removeAt(index);
      _goalYearsControllers.removeAt(index);
      _goalReturnControllers.removeAt(index);
    });
  }

  double _calculateGoalSIP(double target, int years, double returnRate) {
    final r = returnRate / 100 / 12;
    final n = years * 12;
    if (r > 0 && n > 0) {
      final powResult = pow(1 + r, n);
      final powDouble = powResult is int
          ? powResult.toDouble()
          : powResult as double;
      return target / (((powDouble - 1.0) / r) * (1 + r));
    }
    return 0;
  }

  // SIP Portfolio Tracker state
  final List<_SIPFund> _sipFunds = [
    _SIPFund('Axis Bluechip Fund', 5000, 25, 15.2),
    _SIPFund('HDFC Mid-Cap Fund', 3000, 18, 12.8),
    _SIPFund('ICICI Pru Balanced', 2000, 12, 9.5),
  ];

  // Controllers for SIP Portfolio Tracker
  final List<TextEditingController> _fundNameControllers = [];
  final List<TextEditingController> _fundSIPControllers = [];
  final List<TextEditingController> _fundYearsControllers = [];
  final List<TextEditingController> _fundReturnControllers = [];

  void _initFundControllers() {
    _fundNameControllers.clear();
    _fundSIPControllers.clear();
    _fundYearsControllers.clear();
    _fundReturnControllers.clear();
    for (final fund in _sipFunds) {
      _fundNameControllers.add(TextEditingController(text: fund.name));
      _fundSIPControllers.add(
        TextEditingController(text: fund.sipAmount.toStringAsFixed(0)),
      );
      _fundYearsControllers.add(
        TextEditingController(text: fund.years.toString()),
      );
      _fundReturnControllers.add(
        TextEditingController(text: fund.returnRate.toStringAsFixed(1)),
      );
    }
  }

  void _addSIPFund() {
    setState(() {
      _sipFunds.add(_SIPFund('New Fund', 1000, 12, 10.0));
      _fundNameControllers.add(TextEditingController(text: 'New Fund'));
      _fundSIPControllers.add(TextEditingController(text: '1000'));
      _fundYearsControllers.add(TextEditingController(text: '12'));
      _fundReturnControllers.add(TextEditingController(text: '10.0'));
    });
  }

  void _removeSIPFund(int index) {
    setState(() {
      _sipFunds.removeAt(index);
      _fundNameControllers[index].dispose();
      _fundSIPControllers[index].dispose();
      _fundYearsControllers[index].dispose();
      _fundReturnControllers[index].dispose();
      _fundNameControllers.removeAt(index);
      _fundSIPControllers.removeAt(index);
      _fundYearsControllers.removeAt(index);
      _fundReturnControllers.removeAt(index);
    });
  }

  Map<String, double> _calculateSIPFundStats(_SIPFund fund) {
    final double p = fund.sipAmount;
    final double r = fund.returnRate / 100 / 12;
    final int n = fund.years * 12;
    double invested = p * n;
    double currentValue = 0;
    if (p > 0 && r > 0 && n > 0) {
      final powResult = pow(1 + r, n);
      final powDouble = powResult is int
          ? powResult.toDouble()
          : powResult as double;
      currentValue = p * (((powDouble - 1.0) / r) * (1 + r));
    }
    double returns = currentValue - invested;
    double returnsPct = invested > 0 ? (returns / invested) * 100 : 0;
    return {
      'invested': invested,
      'currentValue': currentValue,
      'returns': returns,
      'returnsPct': returnsPct,
    };
  }

  Map<String, double> _calculatePortfolioStats() {
    double totalInvested = 0;
    double totalCurrent = 0;
    for (final fund in _sipFunds) {
      final stats = _calculateSIPFundStats(fund);
      totalInvested += stats['invested']!;
      totalCurrent += stats['currentValue']!;
    }
    double totalReturns = totalCurrent - totalInvested;
    double totalReturnsPct = totalInvested > 0
        ? (totalReturns / totalInvested) * 100
        : 0;
    return {
      'invested': totalInvested,
      'currentValue': totalCurrent,
      'returns': totalReturns,
      'returnsPct': totalReturnsPct,
    };
  }

  // Emergency Fund Calculator controllers
  final TextEditingController _emergencyExpenseController =
      TextEditingController(text: '50000');
  final TextEditingController _emergencyDependentsController =
      TextEditingController(text: '2');
  final TextEditingController _emergencyJobSecurityController =
      TextEditingController(text: '7');

  // Emergency Fund state
  double _emergencyRecommended = 0;
  double _emergencyGap = 0;
  final List<_LiquidAsset> _liquidAssets = [
    _LiquidAsset('Savings Account', 50000),
    _LiquidAsset('Emergency Fund', 100000),
  ];
  double _cashFlowIncome = 0;
  double _cashFlowExpenses = 0;

  // Controllers for Cash Flow
  final TextEditingController _cashFlowIncomeController = TextEditingController(
    text: '0',
  );
  final TextEditingController _cashFlowExpensesController =
      TextEditingController(text: '0');

  // Controllers for Emergency Fund
  final List<TextEditingController> _assetNameControllers = [];
  final List<TextEditingController> _assetAmountControllers = [];

  void _initAssetControllers() {
    _assetNameControllers.clear();
    _assetAmountControllers.clear();
    for (final asset in _liquidAssets) {
      _assetNameControllers.add(TextEditingController(text: asset.name));
      _assetAmountControllers.add(
        TextEditingController(text: asset.amount.toStringAsFixed(0)),
      );
    }
  }

  void _addLiquidAsset() {
    setState(() {
      _liquidAssets.add(_LiquidAsset('New Asset', 10000));
      _assetNameControllers.add(TextEditingController(text: 'New Asset'));
      _assetAmountControllers.add(TextEditingController(text: '10000'));
    });
  }

  void _removeLiquidAsset(int index) {
    setState(() {
      _liquidAssets.removeAt(index);
      _assetNameControllers[index].dispose();
      _assetAmountControllers[index].dispose();
      _assetNameControllers.removeAt(index);
      _assetAmountControllers.removeAt(index);
    });
  }

  void _updateEmergencyFund() {
    final monthlyExpenses =
        double.tryParse(_emergencyExpenseController.text) ?? 0;
    final dependents = int.tryParse(_emergencyDependentsController.text) ?? 0;
    final jobSecurity = int.tryParse(_emergencyJobSecurityController.text) ?? 0;

    // Calculate recommended emergency fund
    double recommended = monthlyExpenses * 6; // Base 6 months
    recommended +=
        dependents * monthlyExpenses * 0.5; // Additional for dependents
    recommended +=
        (10 - jobSecurity) * monthlyExpenses * 0.3; // Job security factor

    final totalAssets = _liquidAssets.fold(
      0.0,
      (sum, asset) => sum + asset.amount,
    );
    final gap = recommended - totalAssets;

    setState(() {
      _emergencyRecommended = recommended;
      _emergencyGap = gap;
    });
  }

  void _updateCashFlow() {
    setState(() {
      _cashFlowIncome = double.tryParse(_cashFlowIncomeController.text) ?? 0;
      _cashFlowExpenses =
          double.tryParse(_cashFlowExpensesController.text) ?? 0;
    });
  }

  // AI Insights state
  List<String> _aiRecommendations = [
    'Increase SIP by 10% for Retirement Goal',
    'Consider adding Gold for diversification',
    'Review your emergency fund gap',
  ];
  List<String> _marketPredictions = [
    'Nifty 50: Bullish next 3 months',
    'US Markets: Volatile, expect swings',
    'Gold: Stable, moderate returns',
  ];
  List<String> _behavioralInsights = [
    'You tend to invest more during market highs',
    'Your SIPs are consistent, great discipline!',
    'You rarely rebalance your portfolio',
  ];
  List<String> _rebalancingSuggestions = [
    'Reduce equity by 5%, add to debt',
    'Increase liquid assets for safety',
    'Add 2% to international funds',
  ];

  void _refreshAIRecommendations() {
    setState(() {
      _aiRecommendations = [
        'Increase SIP by ${(10 + DateTime.now().millisecond % 10)}% for Retirement Goal',
        'Consider adding Gold for diversification',
        'Review your emergency fund gap',
        'Diversify into international markets',
        'Consider tax-saving investments',
      ];
    });
  }

  void _refreshMarketPredictions() {
    setState(() {
      _marketPredictions = [
        'Nifty 50: ${['Bullish', 'Bearish', 'Sideways'][DateTime.now().millisecond % 3]} next 3 months',
        'US Markets: Volatile, expect swings',
        'Gold: Stable, moderate returns',
        'Bond yields: Expected to rise',
        'Commodities: Mixed outlook',
      ];
    });
  }

  void _refreshBehavioralInsights() {
    setState(() {
      _behavioralInsights = [
        'You tend to invest more during market highs',
        'Your SIPs are consistent, great discipline!',
        'You rarely rebalance your portfolio',
        'Consider automated rebalancing',
        'Your risk tolerance is moderate',
      ];
    });
  }

  void _refreshRebalancingSuggestions() {
    setState(() {
      _rebalancingSuggestions = [
        'Reduce equity by ${(5 + DateTime.now().millisecond % 5)}%, add to debt',
        'Increase liquid assets for safety',
        'Add ${(2 + DateTime.now().millisecond % 3)}% to international funds',
        'Consider adding REITs for diversification',
        'Review bond allocation',
      ];
    });
  }

  // SIP vs Lump Sum chart data
  List<ChartData> _sipVsLumpSumChartData = [];

  // Retirement Planning state
  final TextEditingController _retirementCurrentAgeController =
      TextEditingController(text: '30');
  final TextEditingController _retirementRetirementAgeController =
      TextEditingController(text: '60');
  final TextEditingController _retirementCurrentSavingsController =
      TextEditingController(text: '500000');
  final TextEditingController _retirementMonthlyIncomeController =
      TextEditingController(text: '80000');
  final TextEditingController _retirementMonthlyExpensesController =
      TextEditingController(text: '50000');
  final TextEditingController _retirementExpectedReturnController =
      TextEditingController(text: '8');
  final TextEditingController _retirementInflationController =
      TextEditingController(text: '6');
  final TextEditingController _retirementLifeExpectancyController =
      TextEditingController(text: '85');

  double _retirementRequiredCorpus = 0;
  double _retirementMonthlyInvestment = 0;
  double _retirementReadinessScore = 0;
  double _retirementGap = 0;

  // FIRE Calculator state
  final TextEditingController _fireCurrentAgeController = TextEditingController(
    text: '30',
  );
  final TextEditingController _fireCurrentSavingsController =
      TextEditingController(text: '500000');
  final TextEditingController _fireMonthlyIncomeController =
      TextEditingController(text: '80000');
  final TextEditingController _fireMonthlyExpensesController =
      TextEditingController(text: '40000');
  final TextEditingController _fireExpectedReturnController =
      TextEditingController(text: '8');
  final TextEditingController _fireInflationController = TextEditingController(
    text: '6',
  );
  final TextEditingController _fireWithdrawalRateController =
      TextEditingController(text: '4');

  double _fireRequiredCorpus = 0;
  double _fireMonthlyInvestment = 0;
  int _fireYearsToFIRE = 0;
  int _fireFIREAge = 0;
  double _fireSavingsRate = 0;
  double _fireInvestmentMultiplier = 0;
  double _fireTotalWealthAtFIRE = 0;

  void _updateFIRECalculations() {
    final int currentAge = int.tryParse(_fireCurrentAgeController.text) ?? 30;
    final double currentSavings =
        double.tryParse(_fireCurrentSavingsController.text) ?? 0;
    final double monthlyIncome =
        double.tryParse(_fireMonthlyIncomeController.text) ?? 0;
    final double monthlyExpenses =
        double.tryParse(_fireMonthlyExpensesController.text) ?? 0;
    final double expectedReturn =
        double.tryParse(_fireExpectedReturnController.text) ?? 0;
    final double inflationRate =
        double.tryParse(_fireInflationController.text) ?? 0;
    final double withdrawalRate =
        double.tryParse(_fireWithdrawalRateController.text) ?? 4;

    if (currentAge > 0 &&
        monthlyIncome > 0 &&
        monthlyExpenses > 0 &&
        expectedReturn > 0) {
      // 1. Calculate Savings Per Year
      final double annualIncome = monthlyIncome * 12;
      final double annualExpenses = monthlyExpenses * 12;
      final double savingsPerYear = annualIncome - annualExpenses;

      // 2. Calculate Savings Rate
      final double savingsRate = annualIncome > 0
          ? (savingsPerYear / annualIncome) * 100
          : 0;

      // 3. Calculate FIRE Number (Target Wealth) using 4% Rule
      // FIRE Number = Annual Expenses × 25 (4% withdrawal rate)
      final double annualExpensesInRetirement =
          annualExpenses * (1 + inflationRate / 100);
      final double fireNumber =
          annualExpensesInRetirement * (100 / withdrawalRate);

      // 4. Calculate Years to Reach FIRE using compound growth formula
      // FV = P * (1 + r)^t + PMT * [((1 + r)^t – 1) / r]
      // Where: FV = Future Value (FIRE Number), P = Current Savings,
      // PMT = Annual Savings, r = Annual Return Rate, t = Years to FIRE
      double yearsToFIRE = 0;
      if (savingsPerYear > 0 && expectedReturn > 0) {
        final double annualReturnRate = expectedReturn / 100;
        final double targetAmount = fireNumber - currentSavings;

        if (targetAmount > 0 && savingsPerYear > 0 && annualReturnRate > 0) {
          // Using the compound growth formula to solve for t (years)
          // We'll use an iterative approach to find the exact years
          double testYears = 0;
          double futureValue = 0;

          // Start with a reasonable estimate
          testYears = targetAmount / savingsPerYear;

          // Iterate to find the exact years
          for (int i = 0; i < 100; i++) {
            final double compoundFactor =
                pow(1 + annualReturnRate, testYears) as double;
            futureValue =
                currentSavings * compoundFactor +
                savingsPerYear * ((compoundFactor - 1) / annualReturnRate);

            if ((futureValue - fireNumber).abs() < 1000) {
              // Within ₹1000 tolerance
              break;
            }

            if (futureValue < fireNumber) {
              testYears += 0.1;
            } else {
              testYears -= 0.1;
            }
          }

          yearsToFIRE = testYears;
        }
      }

      // 5. Calculate FIRE Age
      final int fireAge = currentAge + yearsToFIRE.round();

      // 6. Calculate Investment Multiplier
      final double investmentMultiplier = yearsToFIRE > 0 && expectedReturn > 0
          ? (pow(1 + expectedReturn / 100, yearsToFIRE) as double)
          : 1;

      // 7. Calculate Total Wealth at FIRE
      final double totalWealthAtFIRE =
          currentSavings * investmentMultiplier +
          savingsPerYear *
              ((investmentMultiplier - 1) / (expectedReturn / 100));

      setState(() {
        _fireRequiredCorpus = fireNumber;
        _fireMonthlyInvestment = savingsPerYear / 12;
        _fireYearsToFIRE = yearsToFIRE.round();
        _fireFIREAge = fireAge;
        _fireSavingsRate = savingsRate;
        _fireInvestmentMultiplier = investmentMultiplier;
        _fireTotalWealthAtFIRE = totalWealthAtFIRE;
      });
    } else {
      setState(() {
        _fireRequiredCorpus = 0;
        _fireMonthlyInvestment = 0;
        _fireYearsToFIRE = 0;
        _fireFIREAge = 0;
        _fireSavingsRate = 0;
        _fireInvestmentMultiplier = 0;
        _fireTotalWealthAtFIRE = 0;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this); // Updated to 4 tabs
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    // Add listeners for SIP Calculator
    _sipAmountController.addListener(_updateSIPResults);
    _sipReturnController.addListener(_updateSIPResults);
    _sipYearsController.addListener(_updateSIPResults);

    // Simple rebuild on Lumpsum changes
    _lumpAmountController.addListener(() => setState(() {}));
    _lumpReturnController.addListener(() => setState(() {}));
    _lumpYearsController.addListener(() => setState(() {}));

    // Add listeners for SIP vs Lump Sum
    _sipVsSIPAmountController.addListener(_updateSIPvsLumpSum);
    _sipVsLumpSumController.addListener(_updateSIPvsLumpSum);
    _sipVsReturnController.addListener(_updateSIPvsLumpSum);
    _sipVsYearsController.addListener(_updateSIPvsLumpSum);

    // Initialize goal controllers
    _initGoalControllers();

    // Initialize fund controllers
    _initFundControllers();

    // Initialize asset controllers
    _initAssetControllers();

    // Add listeners for Emergency Fund
    _emergencyExpenseController.addListener(_updateEmergencyFund);
    _emergencyDependentsController.addListener(_updateEmergencyFund);
    _emergencyJobSecurityController.addListener(_updateEmergencyFund);

    // Add listeners for Cash Flow
    _cashFlowIncomeController.addListener(_updateCashFlow);
    _cashFlowExpensesController.addListener(_updateCashFlow);

    // Add listeners for Retirement Planning
    _retirementCurrentAgeController.addListener(_updateRetirementCalculations);
    _retirementRetirementAgeController.addListener(
      _updateRetirementCalculations,
    );
    _retirementCurrentSavingsController.addListener(
      _updateRetirementCalculations,
    );
    _retirementMonthlyIncomeController.addListener(
      _updateRetirementCalculations,
    );
    _retirementMonthlyExpensesController.addListener(
      _updateRetirementCalculations,
    );
    _retirementExpectedReturnController.addListener(
      _updateRetirementCalculations,
    );
    _retirementInflationController.addListener(_updateRetirementCalculations);
    _retirementLifeExpectancyController.addListener(
      _updateRetirementCalculations,
    );

    // Add listeners for FIRE Calculator
    _fireCurrentAgeController.addListener(_updateFIRECalculations);
    _fireCurrentSavingsController.addListener(_updateFIRECalculations);
    _fireMonthlyIncomeController.addListener(_updateFIRECalculations);
    _fireMonthlyExpensesController.addListener(_updateFIRECalculations);
    _fireExpectedReturnController.addListener(_updateFIRECalculations);
    _fireInflationController.addListener(_updateFIRECalculations);
    _fireWithdrawalRateController.addListener(_updateFIRECalculations);

    // Initialize calculations
    _updateSIPResults();
    _updateSIPvsLumpSum();
    _updateEmergencyFund();
    _updateRetirementCalculations();
    _updateFIRECalculations();

    // Track activity when tab is viewed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final activityProvider = Provider.of<UserActivityProvider>(
        context,
        listen: false,
      );
      activityProvider.trackActivity(
        'Planning',
        'Viewed financial planning tools',
      );
    });
  }

  void _updateSIPResults() {
    final double p = double.tryParse(_sipAmountController.text) ?? 0;
    final double r =
        (double.tryParse(_sipReturnController.text) ?? 0) / 100 / 12;
    final int n = (int.tryParse(_sipYearsController.text) ?? 0) * 12;

    if (p > 0 && r > 0 && n > 0) {
      final powResult = pow(1 + r, n);
      final powDouble = powResult is int
          ? powResult.toDouble()
          : powResult as double;
      final maturity = p * (((powDouble - 1.0) / r) * (1 + r));
      final totalInvested = p * n;
      final totalReturns = maturity - totalInvested;

      setState(() {
        _sipTotalInvestment = totalInvested;
        _sipTotalReturns = totalReturns;
        _sipMaturityAmount = maturity;
      });
    } else {
      setState(() {
        _sipTotalInvestment = 0;
        _sipTotalReturns = 0;
        _sipMaturityAmount = 0;
      });
    }
  }

  void _updateSIPvsLumpSum() {
    final double sip = double.tryParse(_sipVsSIPAmountController.text) ?? 0;
    final double lumpSum = double.tryParse(_sipVsLumpSumController.text) ?? 0;
    final double r =
        (double.tryParse(_sipVsReturnController.text) ?? 0) / 100 / 12;
    final int years = int.tryParse(_sipVsYearsController.text) ?? 0;

    List<ChartData> data = [];
    for (int i = 1; i <= years; i++) {
      final int months = i * 12;
      final powResult = pow(1 + r, months);
      final powDouble = powResult is int
          ? powResult.toDouble()
          : powResult as double;
      final sipValue = sip > 0 && r > 0
          ? sip * (((powDouble - 1.0) / r) * (1 + r))
          : 0;
      final lumpSumValue = lumpSum > 0 && r > 0 ? lumpSum * powDouble : 0;
      data.add(
        ChartData('Y$i', sipValue.toDouble(), lumpSumValue.toDouble(), 0.0),
      );
    }

    setState(() {
      _sipVsLumpSumChartData = data;
    });
  }

  void _updateRetirementCalculations() {
    final int currentAge =
        int.tryParse(_retirementCurrentAgeController.text) ?? 30;
    final int retirementAge =
        int.tryParse(_retirementRetirementAgeController.text) ?? 60;
    final double currentSavings =
        double.tryParse(_retirementCurrentSavingsController.text) ?? 0;
    // monthlyIncome not required for current retirement computations
    final double monthlyExpenses =
        double.tryParse(_retirementMonthlyExpensesController.text) ?? 0;
    final double expectedReturn =
        double.tryParse(_retirementExpectedReturnController.text) ?? 0;
    final double inflationRate =
        double.tryParse(_retirementInflationController.text) ?? 0;
    final int lifeExpectancy =
        int.tryParse(_retirementLifeExpectancyController.text) ?? 85;

    if (currentAge > 0 &&
        retirementAge > currentAge &&
        expectedReturn > 0 &&
        inflationRate > 0) {
      final int yearsToRetirement = retirementAge - currentAge;
      final int yearsInRetirement = lifeExpectancy - retirementAge;

      // Calculate monthly expenses in retirement (adjusted for inflation)
      final double monthlyExpensesInRetirement =
          monthlyExpenses * pow(1 + inflationRate / 100, yearsToRetirement);

      // Calculate required corpus using the retirement corpus formula
      // Corpus = Monthly Expenses * 12 * (1 - (1 + real_return)^(-years)) / real_return
      final double realReturn = (expectedReturn - inflationRate) / 100;
      final double annualExpensesInRetirement =
          monthlyExpensesInRetirement * 12;

      double requiredCorpus = 0;
      if (realReturn > 0 && yearsInRetirement > 0) {
        final powResult = pow(1 + realReturn, yearsInRetirement);
        final powDouble = powResult is int
            ? powResult.toDouble()
            : powResult as double;
        requiredCorpus =
            annualExpensesInRetirement * (1 - 1 / powDouble) / realReturn;
      }

      // Calculate monthly investment needed using SIP formula
      final double r = expectedReturn / 100 / 12;
      final int n = yearsToRetirement * 12;
      double monthlyInvestment = 0;
      if (r > 0 && n > 0) {
        final powResult = pow(1 + r, n);
        final powDouble = powResult is int
            ? powResult.toDouble()
            : powResult as double;
        final futureValue = requiredCorpus - (currentSavings * powDouble);
        monthlyInvestment = futureValue > 0
            ? futureValue / (((powDouble - 1) / r) * (1 + r))
            : 0;
      }

      // Calculate readiness score based on current savings vs required corpus
      final double readinessScore = requiredCorpus > 0
          ? (currentSavings / requiredCorpus) * 100
          : 0;

      // Calculate gap
      final double gap = requiredCorpus - currentSavings;

      setState(() {
        _retirementRequiredCorpus = requiredCorpus;
        _retirementMonthlyInvestment = monthlyInvestment;
        _retirementReadinessScore = readinessScore.clamp(0, 100);
        _retirementGap = gap;
      });
    } else {
      setState(() {
        _retirementRequiredCorpus = 0;
        _retirementMonthlyInvestment = 0;
        _retirementReadinessScore = 0;
        _retirementGap = 0;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    _sipAmountController.dispose();
    _sipReturnController.dispose();
    _sipYearsController.dispose();
    _lumpAmountController.dispose();
    _lumpReturnController.dispose();
    _lumpYearsController.dispose();
    _sipVsSIPAmountController.dispose();
    _sipVsLumpSumController.dispose();
    _sipVsReturnController.dispose();
    _sipVsYearsController.dispose();
    _emergencyExpenseController.dispose();
    _emergencyDependentsController.dispose();
    _emergencyJobSecurityController.dispose();

    // Dispose goal controllers
    for (final c in _goalNameControllers) {
      c.dispose();
    }
    for (final c in _goalTargetControllers) {
      c.dispose();
    }
    for (final c in _goalYearsControllers) {
      c.dispose();
    }
    for (final c in _goalReturnControllers) {
      c.dispose();
    }

    // Dispose fund controllers
    for (final c in _fundNameControllers) {
      c.dispose();
    }
    for (final c in _fundSIPControllers) {
      c.dispose();
    }
    for (final c in _fundYearsControllers) {
      c.dispose();
    }
    for (final c in _fundReturnControllers) {
      c.dispose();
    }

    // Dispose asset controllers
    for (final c in _assetNameControllers) {
      c.dispose();
    }
    for (final c in _assetAmountControllers) {
      c.dispose();
    }

    // Dispose cash flow controllers
    _cashFlowIncomeController.dispose();
    _cashFlowExpensesController.dispose();

    // Dispose retirement controllers
    _retirementCurrentAgeController.dispose();
    _retirementRetirementAgeController.dispose();
    _retirementCurrentSavingsController.dispose();
    _retirementMonthlyIncomeController.dispose();
    _retirementMonthlyExpensesController.dispose();
    _retirementExpectedReturnController.dispose();
    _retirementInflationController.dispose();
    _retirementLifeExpectancyController.dispose();

    // Dispose FIRE controllers
    _fireCurrentAgeController.dispose();
    _fireCurrentSavingsController.dispose();
    _fireMonthlyIncomeController.dispose();
    _fireMonthlyExpensesController.dispose();
    _fireExpectedReturnController.dispose();
    _fireInflationController.dispose();
    _fireWithdrawalRateController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Planning'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(gradient: AppTheme.primaryGradient),
        ),
        foregroundColor: Colors.white,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(6),
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(32),
              ),
              child: TabBar(
                controller: _tabController,
                labelColor: AppTheme.primaryNavy,
                unselectedLabelColor: Colors.white,
                // Remove default bottom divider/hairline and fine-tune layout
                dividerColor: Colors.transparent,
                isScrollable: true,
                labelPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                splashFactory: NoSplash.splashFactory,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                ),
                indicatorPadding: const EdgeInsets.all(4),
                tabs: const [
                  Tab(icon: Icon(Icons.trending_up), text: 'SIP Planning'),
                  Tab(icon: Icon(Icons.savings), text: 'Emergency Fund'),
                  // Tab(icon: Icon(Icons.psychology), text: 'AI Insights'),
                  Tab(icon: Icon(Icons.flash_on), text: 'FIRE'),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          const AnimatedPremiumBackground(speedSeconds: 16),
          FadeTransition(
            opacity: _fadeAnimation,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSIPPlanningTab(),
                _buildEmergencyFundTab(),
                // _buildAIInsightsTab(),
                _buildFIRETab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSIPPlanningTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProfileCompletionPrompt(
            tabName: 'Planning',
            message: ProfileCompletionTracker.getTabSpecificMessages(
              'Planning',
            )['message']!,
            actionText: ProfileCompletionTracker.getTabSpecificMessages(
              'Planning',
            )['actionText']!,
            onAction: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileSettingsScreen(),
                ),
              );
            },
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildSIPCalculatorCard(),
          const SizedBox(height: AppTheme.spacingM),
          _buildSIPvsLumpSumCard(),
          const SizedBox(height: AppTheme.spacingM),
          _buildGoalBasedSIPCard(),
          // const SizedBox(height: AppTheme.spacingM),
          // _buildSIPPortfolioTrackerCard(),
          const SizedBox(height: AppTheme.spacingM),
          _buildRetirementCalculatorCard(),
          // const SizedBox(height: AppTheme.spacingM),
          // _buildRetirementReadinessCard(),
          // const SizedBox(height: AppTheme.spacingM),
          // _buildRetirementGapAnalysisCard(),
        ],
      ),
    );
  }

  Widget _buildSIPCalculatorCard() {
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.calculate, color: AppTheme.secondaryEmerald),
              const SizedBox(width: 8),
              Text('SIP Calculator', style: AppTheme.heading2),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildSipLumpsumToggle(),
          _buildSIPCalculatorForm(),
        ],
      ),
    );
  }

  Widget _buildSIPCalculatorForm() {
    // Parse values for both modes
    final double sipAmount =
        ((double.tryParse(_sipAmountController.text) ?? 0).clamp(
          0,
          200000,
        )).toDouble();
    final double sipReturn =
        ((double.tryParse(_sipReturnController.text) ?? 0).clamp(
          0,
          25,
        )).toDouble();
    final double sipYears =
        ((double.tryParse(_sipYearsController.text) ?? 0).clamp(
          1,
          40,
        )).toDouble();

    final double lumpAmount =
        ((double.tryParse(_lumpAmountController.text) ?? 0).clamp(
          0,
          10000000,
        )).toDouble();
    final double lumpReturn =
        ((double.tryParse(_lumpReturnController.text) ?? 0).clamp(
          0,
          25,
        )).toDouble();
    final double lumpYears =
        ((double.tryParse(_lumpYearsController.text) ?? 0).clamp(
          1,
          40,
        )).toDouble();

    // Compute values depending on mode
    double invested = 0, returns = 0, maturity = 0;
    if (_sipCalcMode == _SipCalcMode.sip) {
      invested = _sipTotalInvestment;
      returns = _sipTotalReturns;
      maturity = _sipMaturityAmount;
    } else {
      final r = lumpReturn / 100;
      final y = lumpYears.toInt();
      final powResult = pow(1 + r, y);
      final powDouble = powResult is int
          ? powResult.toDouble()
          : powResult as double;
      invested = lumpAmount;
      maturity = invested * powDouble;
      returns = maturity - invested;
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppTheme.spacingM),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 640;
          return isWide
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left: Inputs
                        Expanded(
                          child: Column(
                            children: [
                              if (_sipCalcMode == _SipCalcMode.sip) ...[
                                _buildSleekSlider(
                                  label: 'Monthly investment',
                                  badge: _valueBadge('₹ ${sipAmount.round()}'),
                                  value: sipAmount.toDouble(),
                                  min: 0,
                                  max: 200000,
                                  step: 1000,
                                  onChanged: (v) => _sipAmountController.text =
                                      v.round().toString(),
                                ),
                                const SizedBox(height: AppTheme.spacingL),
                                _buildSleekSlider(
                                  label: 'Expected return rate (p.a)',
                                  badge: _valueBadge(
                                    '${sipReturn.toStringAsFixed(1)}%',
                                  ),
                                  value: sipReturn,
                                  min: 0,
                                  max: 25,
                                  step: 0.5,
                                  onChanged: (v) => _sipReturnController.text =
                                      v.toStringAsFixed(1),
                                ),
                                const SizedBox(height: AppTheme.spacingL),
                                _buildSleekSlider(
                                  label: 'Time period',
                                  badge: _valueBadge('${sipYears.round()}Yr'),
                                  value: sipYears.toDouble(),
                                  min: 1,
                                  max: 40,
                                  step: 1,
                                  onChanged: (v) => _sipYearsController.text = v
                                      .round()
                                      .toString(),
                                ),
                              ] else ...[
                                _buildSleekSlider(
                                  label: 'Investment amount',
                                  badge: _valueBadge('₹ ${lumpAmount.round()}'),
                                  value: lumpAmount.toDouble(),
                                  min: 0,
                                  max: 10000000,
                                  step: 10000,
                                  onChanged: (v) => _lumpAmountController.text =
                                      v.round().toString(),
                                ),
                                const SizedBox(height: AppTheme.spacingL),
                                _buildSleekSlider(
                                  label: 'Expected return rate (p.a)',
                                  badge: _valueBadge(
                                    '${lumpReturn.toStringAsFixed(1)}%',
                                  ),
                                  value: lumpReturn,
                                  min: 0,
                                  max: 25,
                                  step: 0.5,
                                  onChanged: (v) => _lumpReturnController.text =
                                      v.toStringAsFixed(1),
                                ),
                                const SizedBox(height: AppTheme.spacingL),
                                _buildSleekSlider(
                                  label: 'Time period',
                                  badge: _valueBadge('${lumpYears.round()}Yr'),
                                  value: lumpYears.toDouble(),
                                  min: 1,
                                  max: 40,
                                  step: 1,
                                  onChanged: (v) => _lumpYearsController.text =
                                      v.round().toString(),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingL),
                        // Right: Donut
                        SizedBox(
                          width: 260,
                          height: 260,
                          child: _buildSipDonut(invested, returns),
                        ),
                      ],
                    ),
                    _buildSipSummaryRow(invested, returns, maturity),
                  ],
                )
              : Column(
                  children: [
                    if (_sipCalcMode == _SipCalcMode.sip) ...[
                      _buildSleekSlider(
                        label: 'Monthly investment',
                        badge: _valueBadge('₹ ${sipAmount.round()}'),
                        value: sipAmount.toDouble(),
                        min: 0,
                        max: 200000,
                        step: 1000,
                        onChanged: (v) =>
                            _sipAmountController.text = v.round().toString(),
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      _buildSleekSlider(
                        label: 'Expected return rate (p.a)',
                        badge: _valueBadge('${sipReturn.toStringAsFixed(1)}%'),
                        value: sipReturn,
                        min: 0,
                        max: 25,
                        step: 0.5,
                        onChanged: (v) =>
                            _sipReturnController.text = v.toStringAsFixed(1),
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      _buildSleekSlider(
                        label: 'Time period',
                        badge: _valueBadge('${sipYears.round()}Yr'),
                        value: sipYears.toDouble(),
                        min: 1,
                        max: 40,
                        step: 1,
                        onChanged: (v) =>
                            _sipYearsController.text = v.round().toString(),
                      ),
                    ] else ...[
                      _buildSleekSlider(
                        label: 'Investment amount',
                        badge: _valueBadge('₹ ${lumpAmount.round()}'),
                        value: lumpAmount.toDouble(),
                        min: 0,
                        max: 10000000,
                        step: 10000,
                        onChanged: (v) =>
                            _lumpAmountController.text = v.round().toString(),
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      _buildSleekSlider(
                        label: 'Expected return rate (p.a)',
                        badge: _valueBadge('${lumpReturn.toStringAsFixed(1)}%'),
                        value: lumpReturn,
                        min: 0,
                        max: 25,
                        step: 0.5,
                        onChanged: (v) =>
                            _lumpReturnController.text = v.toStringAsFixed(1),
                      ),
                      const SizedBox(height: AppTheme.spacingL),
                      _buildSleekSlider(
                        label: 'Time period',
                        badge: _valueBadge('${lumpYears.round()}Yr'),
                        value: lumpYears.toDouble(),
                        min: 1,
                        max: 40,
                        step: 1,
                        onChanged: (v) =>
                            _lumpYearsController.text = v.round().toString(),
                      ),
                    ],
                    const SizedBox(height: AppTheme.spacingL),
                    SizedBox(
                      height: 240,
                      child: _buildSipDonut(invested, returns),
                    ),
                    _buildSipSummaryRow(invested, returns, maturity),
                  ],
                );
        },
      ),
    );
  }

  // Segmented control for SIP / Lumpsum
  Widget _buildSipLumpsumToggle() {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppTheme.cardLightGray,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segChip('SIP', _sipCalcMode == _SipCalcMode.sip, () {
            setState(() => _sipCalcMode = _SipCalcMode.sip);
          }),
          const SizedBox(width: 6),
          _segChip('Lumpsum', _sipCalcMode == _SipCalcMode.lumpsum, () {
            setState(() => _sipCalcMode = _SipCalcMode.lumpsum);
          }),
        ],
      ),
    );
  }

  Widget _segChip(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.secondaryEmerald.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: AppTheme.bodyLarge.copyWith(
            color: selected ? AppTheme.secondaryEmerald : AppTheme.textDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  // Sleek, borderless slider row with a value badge
  Widget _buildSleekSlider({
    required String label,
    required Widget badge,
    required double value,
    required double min,
    required double max,
    required double step,
    required ValueChanged<double> onChanged,
  }) {
    final divisions = step > 0 ? ((max - min) / step).round() : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTheme.bodyLarge),
            badge,
          ],
        ),
        const SizedBox(height: AppTheme.spacingS),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppTheme.secondaryEmerald,
            inactiveTrackColor: AppTheme.cardLightGray,
            thumbColor: Colors.white,
            overlayColor: AppTheme.secondaryEmerald.withValues(alpha: 0.15),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: (v) {
              setState(() {});
              onChanged(v);
            },
          ),
        ),
      ],
    );
  }

  Widget _valueBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.secondaryEmerald.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: AppTheme.bodyLarge.copyWith(
          color: AppTheme.secondaryEmerald,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildSipDonut(double invested, double returns) {
    final List<_DonutData> data = [
      _DonutData('Invested amount', invested, Colors.indigo.shade50),
      _DonutData('Est. returns', returns, Colors.indigo.shade500),
    ];
    return SfCircularChart(
      legend: const Legend(isVisible: true, position: LegendPosition.right),
      series: <CircularSeries<_DonutData, String>>[
        DoughnutSeries<_DonutData, String>(
          dataSource: data,
          xValueMapper: (_DonutData d, _) => d.label,
          yValueMapper: (_DonutData d, _) => d.value,
          pointColorMapper: (_DonutData d, _) => d.color,
          innerRadius: '65%',
          radius: '90%',
        ),
      ],
    );
  }

  Widget _buildSipSummaryRow(double invested, double returns, double total) {
    return Padding(
      padding: const EdgeInsets.only(top: AppTheme.spacingM),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _summaryItem('Invested amount', invested),
                const SizedBox(height: 8),
                _summaryItem('Est. returns', returns),
                const SizedBox(height: 8),
                _summaryItem('Total value', total, isBold: true),
              ],
            ),
          ),
          const SizedBox(width: AppTheme.spacingL),
          GradientButton(
            text: 'INVEST NOW',
            gradient: AppTheme.successGradient,
            onPressed: () {},
            width: 160,
            height: 48,
            borderRadius: BorderRadius.circular(16),
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String label, double value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTheme.caption),
        Text(
          '₹${value.toStringAsFixed(0)}',
          style: (isBold
              ? AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w700)
              : AppTheme.bodyLarge),
        ),
      ],
    );
  }

  Widget _buildInputField(String label, TextEditingController controller) {
    return TextField(
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      keyboardType: TextInputType.number,
      controller: controller,
    );
  }

  // Premium slider field with label and live value display
  Widget _buildSliderField({
    required String label,
    required double value,
    required double min,
    required double max,
    required double step,
    required ValueChanged<double> onChanged,
    String? display,
  }) {
    final safeMin = min;
    final safeMax = max;
    final safeVal = value.clamp(safeMin, safeMax);
    final divisions = step > 0 ? ((safeMax - safeMin) / step).round() : null;
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: AppTheme.cardShadow,
        border: Border.all(color: AppTheme.cardLightGray),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                display ?? safeVal.toStringAsFixed(0),
                style: AppTheme.heading3.copyWith(color: AppTheme.primaryNavy),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppTheme.accentSkyBlue,
              inactiveTrackColor: AppTheme.cardLightGray,
              thumbColor: AppTheme.secondaryEmerald,
              overlayColor: AppTheme.secondaryEmerald.withValues(alpha: 0.15),
              trackHeight: 6,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
            ),
            child: Slider(
              value: safeVal,
              min: safeMin,
              max: safeMax,
              divisions: divisions == null || divisions <= 0 ? null : divisions,
              onChanged: (v) {
                setState(() {});
                onChanged(v);
              },
            ),
          ),
        ],
      ),
    );
  }

  // (moved _DonutData to top-level below ChartData)

  // Small premium ring percent widget used in Cash Flow section
  Widget _ringPercent({
    required double size,
    required double percent,
    required String label,
    required Color color,
  }) {
    final p = percent.clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: p,
              strokeWidth: 6,
              backgroundColor: AppTheme.cardLightGray,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${(p * 100).round()}%',
                style: AppTheme.bodyLarge.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(label, style: AppTheme.caption),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSIPvsLumpSumCard() {
    return PremiumCard(
      useGlassmorphism: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.compare_arrows, color: AppTheme.accentSkyBlue),
              const SizedBox(width: 8),
              Text('SIP vs Lump Sum', style: AppTheme.heading2),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildSliderField(
            label: 'SIP Amount (₹)',
            value: (double.tryParse(_sipVsSIPAmountController.text) ?? 0).clamp(
              0,
              200000,
            ),
            min: 0,
            max: 200000,
            step: 1000,
            onChanged: (v) =>
                _sipVsSIPAmountController.text = v.round().toString(),
            display:
                '₹${(double.tryParse(_sipVsSIPAmountController.text) ?? 0).round()}',
          ),
          const SizedBox(height: AppTheme.spacingS),
          _buildSliderField(
            label: 'Lump Sum (₹)',
            value: (double.tryParse(_sipVsLumpSumController.text) ?? 0).clamp(
              0,
              2000000,
            ),
            min: 0,
            max: 2000000,
            step: 5000,
            onChanged: (v) =>
                _sipVsLumpSumController.text = v.round().toString(),
            display:
                '₹${(double.tryParse(_sipVsLumpSumController.text) ?? 0).round()}',
          ),
          const SizedBox(height: AppTheme.spacingS),
          _buildSliderField(
            label: 'Return (%)',
            value: (double.tryParse(_sipVsReturnController.text) ?? 0).clamp(
              0,
              25,
            ),
            min: 0,
            max: 25,
            step: 0.5,
            onChanged: (v) =>
                _sipVsReturnController.text = v.toStringAsFixed(1),
            display:
                '${(double.tryParse(_sipVsReturnController.text) ?? 0).toStringAsFixed(1)}%',
          ),
          const SizedBox(height: AppTheme.spacingS),
          _buildSliderField(
            label: 'Years',
            value: (double.tryParse(_sipVsYearsController.text) ?? 0).clamp(
              1,
              40,
            ),
            min: 1,
            max: 40,
            step: 1,
            onChanged: (v) => _sipVsYearsController.text = v.round().toString(),
            display:
                '${(double.tryParse(_sipVsYearsController.text) ?? 0).round()}y',
          ),
          const SizedBox(height: AppTheme.spacingM),
          SizedBox(
            height: 220,
            child: SfCartesianChart(
              primaryXAxis: CategoryAxis(),
              primaryYAxis: NumericAxis(),
              legend: const Legend(isVisible: true),
              series: <CartesianSeries>[
                LineSeries<ChartData, String>(
                  name: 'SIP',
                  dataSource: _sipVsLumpSumChartData,
                  xValueMapper: (ChartData data, _) => data.year,
                  yValueMapper: (ChartData data, _) => data.bullValue,
                  color: AppTheme.secondaryEmerald,
                ),
                LineSeries<ChartData, String>(
                  name: 'Lump Sum',
                  dataSource: _sipVsLumpSumChartData,
                  xValueMapper: (ChartData data, _) => data.year,
                  yValueMapper: (ChartData data, _) => data.normalValue,
                  color: AppTheme.accentSkyBlue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGoalBasedSIPCard() {
    return PremiumCard(
      useGlassmorphism: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flag, color: AppTheme.accentSkyBlue),
              const SizedBox(width: 8),
              Text('Goal-based SIP Planning', style: AppTheme.heading2),
              const Spacer(),
              IconButton(
                icon: Icon(
                  Icons.add_circle_outline,
                  color: AppTheme.secondaryEmerald,
                ),
                onPressed: _addGoalSIP,
                tooltip: 'Add Goal',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          ..._goalSIPs.asMap().entries.map((entry) {
            final i = entry.key;
            final goal = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppTheme.spacingM),
              child: _buildGoalSIPRow(i, goal),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildGoalSIPRow(int index, _GoalSIP goal) {
    final nameController = _goalNameControllers[index];
    final targetController = _goalTargetControllers[index];
    final yearsController = _goalYearsControllers[index];
    final returnController = _goalReturnControllers[index];

    final requiredSIP = _calculateGoalSIP(
      double.tryParse(targetController.text) ?? 0,
      int.tryParse(yearsController.text) ?? 0,
      double.tryParse(returnController.text) ?? 0,
    );

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardLightGray,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(color: AppTheme.primaryNavy.withValues(alpha: 0.08)),
      ),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(labelText: 'Goal Name'),
                  controller: nameController,
                  onChanged: (value) {
                    setState(() {
                      _goalSIPs[index] = _GoalSIP(
                        value,
                        goal.targetAmount,
                        goal.years,
                        goal.returnRate,
                      );
                    });
                  },
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: AppTheme.errorRedCoral),
                onPressed: () => _removeGoalSIP(index),
                tooltip: 'Remove Goal',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          Row(
            children: [
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Target Amount (₹)',
                  ),
                  controller: targetController,
                  onChanged: (value) {
                    setState(() {
                      _goalSIPs[index] = _GoalSIP(
                        goal.name,
                        double.tryParse(value) ?? 0,
                        goal.years,
                        goal.returnRate,
                      );
                    });
                  },
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Years'),
                  controller: yearsController,
                  onChanged: (value) {
                    setState(() {
                      _goalSIPs[index] = _GoalSIP(
                        goal.name,
                        goal.targetAmount,
                        int.tryParse(value) ?? 0,
                        goal.returnRate,
                      );
                    });
                  },
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Return (%)'),
                  controller: returnController,
                  onChanged: (value) {
                    setState(() {
                      _goalSIPs[index] = _GoalSIP(
                        goal.name,
                        goal.targetAmount,
                        goal.years,
                        double.tryParse(value) ?? 0,
                      );
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Required SIP: ₹${requiredSIP.isNaN || requiredSIP.isInfinite ? 0 : requiredSIP.toStringAsFixed(0)} / month',
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.secondaryEmerald,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSIPPortfolioTrackerCard() {
    return PremiumCard(
      useGlassmorphism: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_fire_department, color: AppTheme.errorRedCoral),
              const SizedBox(width: 8),
              Text('SIP Portfolio Tracker', style: AppTheme.heading2),
              const Spacer(),
              IconButton(
                icon: Icon(
                  Icons.add_circle_outline,
                  color: AppTheme.secondaryEmerald,
                ),
                onPressed: _addSIPFund,
                tooltip: 'Add Fund',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          ..._sipFunds.asMap().entries.map((entry) {
            final i = entry.key;
            final fund = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
              child: _buildSIPFundRow(i, fund),
            );
          }),
          const Divider(height: 32),
          Builder(
            builder: (context) {
              final portfolioStats = _calculatePortfolioStats();
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Invested:', style: AppTheme.bodyLarge),
                      Text(
                        '₹${portfolioStats['invested']!.toStringAsFixed(0)}',
                        style: AppTheme.bodyLarge,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Current Value:', style: AppTheme.bodyLarge),
                      Text(
                        '₹${portfolioStats['currentValue']!.toStringAsFixed(0)}',
                        style: AppTheme.bodyLarge,
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Returns:', style: AppTheme.bodyLarge),
                      Text(
                        '${portfolioStats['returns']! >= 0 ? '+' : ''}₹${portfolioStats['returns']!.toStringAsFixed(0)}',
                        style: AppTheme.bodyLarge.copyWith(
                          color: portfolioStats['returns']! >= 0
                              ? AppTheme.secondaryEmerald
                              : AppTheme.errorRedCoral,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Returns %:', style: AppTheme.bodyLarge),
                      Text(
                        '${portfolioStats['returnsPct']! >= 0 ? '+' : ''}${portfolioStats['returnsPct']!.toStringAsFixed(1)}%',
                        style: AppTheme.bodyLarge.copyWith(
                          color: portfolioStats['returnsPct']! >= 0
                              ? AppTheme.secondaryEmerald
                              : AppTheme.errorRedCoral,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSIPFundRow(int index, _SIPFund fund) {
    final nameController = _fundNameControllers[index];
    final sipController = _fundSIPControllers[index];
    final yearsController = _fundYearsControllers[index];
    final returnController = _fundReturnControllers[index];

    final stats = _calculateSIPFundStats(
      _SIPFund(
        nameController.text,
        double.tryParse(sipController.text) ?? 0,
        int.tryParse(yearsController.text) ?? 0,
        double.tryParse(returnController.text) ?? 0,
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.secondaryEmerald.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(
          color: AppTheme.secondaryEmerald.withValues(alpha: 0.12),
        ),
      ),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: const InputDecoration(labelText: 'Fund Name'),
                  controller: nameController,
                  onChanged: (value) {
                    setState(() {
                      _sipFunds[index] = _SIPFund(
                        value,
                        fund.sipAmount,
                        fund.years,
                        fund.returnRate,
                      );
                    });
                  },
                ),
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: AppTheme.errorRedCoral),
                onPressed: () => _removeSIPFund(index),
                tooltip: 'Remove Fund',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          Row(
            children: [
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'SIP Amount (₹/mo)',
                  ),
                  controller: sipController,
                  onChanged: (value) {
                    setState(() {
                      _sipFunds[index] = _SIPFund(
                        fund.name,
                        double.tryParse(value) ?? 0,
                        fund.years,
                        fund.returnRate,
                      );
                    });
                  },
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Years'),
                  controller: yearsController,
                  onChanged: (value) {
                    setState(() {
                      _sipFunds[index] = _SIPFund(
                        fund.name,
                        fund.sipAmount,
                        int.tryParse(value) ?? 0,
                        fund.returnRate,
                      );
                    });
                  },
                ),
              ),
              const SizedBox(width: AppTheme.spacingS),
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Return (%)'),
                  controller: returnController,
                  onChanged: (value) {
                    setState(() {
                      _sipFunds[index] = _SIPFund(
                        fund.name,
                        fund.sipAmount,
                        fund.years,
                        double.tryParse(value) ?? 0,
                      );
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Invested: ₹${stats['invested']!.toStringAsFixed(0)}',
                style: AppTheme.bodyMedium,
              ),
              Text(
                'Current: ₹${stats['currentValue']!.toStringAsFixed(0)}',
                style: AppTheme.bodyMedium,
              ),
              Text(
                '${stats['returnsPct']! >= 0 ? '+' : ''}${stats['returnsPct']!.toStringAsFixed(1)}%',
                style: AppTheme.bodyMedium.copyWith(
                  color: stats['returnsPct']! >= 0
                      ? AppTheme.secondaryEmerald
                      : AppTheme.errorRedCoral,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyFundTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildEmergencyFundCalculator(),
          const SizedBox(height: AppTheme.spacingM),
          _buildLiquidAssetManagement(),
          // const SizedBox(height: AppTheme.spacingM),
          // _buildCashFlowPlanning(),
        ],
      ),
    );
  }

  Widget _buildEmergencyFundCalculator() {
    return PremiumCard(
      useGlassmorphism: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.savings, color: AppTheme.accentSkyBlue),
              const SizedBox(width: 8),
              Text('Emergency Fund Calculator', style: AppTheme.heading2),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildSliderField(
            label: 'Monthly Expenses (₹)',
            value: (double.tryParse(_emergencyExpenseController.text) ?? 0)
                .clamp(0, 300000),
            min: 0,
            max: 300000,
            step: 1000,
            onChanged: (v) =>
                _emergencyExpenseController.text = v.round().toString(),
            display:
                '₹${(double.tryParse(_emergencyExpenseController.text) ?? 0).round()}',
          ),
          const SizedBox(height: AppTheme.spacingS),
          _buildSliderField(
            label: 'Dependents',
            value: (double.tryParse(_emergencyDependentsController.text) ?? 0)
                .clamp(0, 6),
            min: 0,
            max: 6,
            step: 1,
            onChanged: (v) =>
                _emergencyDependentsController.text = v.round().toString(),
            display:
                '${(double.tryParse(_emergencyDependentsController.text) ?? 0).round()}',
          ),
          const SizedBox(height: AppTheme.spacingS),
          _buildSliderField(
            label: 'Job Security (1-10)',
            value: (double.tryParse(_emergencyJobSecurityController.text) ?? 7)
                .clamp(1, 10),
            min: 1,
            max: 10,
            step: 1,
            onChanged: (v) =>
                _emergencyJobSecurityController.text = v.round().toString(),
            display:
                '${(double.tryParse(_emergencyJobSecurityController.text) ?? 7).round()}/10',
          ),
          const SizedBox(height: AppTheme.spacingM),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              color: AppTheme.primaryNavy.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              border: Border.all(
                color: AppTheme.primaryNavy.withValues(alpha: 0.1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Recommended Fund: ₹${_emergencyRecommended.toStringAsFixed(0)}',
                  style: AppTheme.heading3,
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  'Gap: ₹${_emergencyGap > 0 ? _emergencyGap.toStringAsFixed(0) : '0'}',
                  style: AppTheme.bodyLarge.copyWith(
                    color: _emergencyGap > 0
                        ? AppTheme.errorRedCoral
                        : AppTheme.secondaryEmerald,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiquidAssetManagement() {
    final totalAssets = _liquidAssets.fold(0.0, (sum, a) => sum + a.amount);
    return PremiumCard(
      useGlassmorphism: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet, color: AppTheme.accentSkyBlue),
              const SizedBox(width: 8),
              Text('Liquid Asset Management', style: AppTheme.heading2),
              const Spacer(),
              IconButton(
                icon: Icon(
                  Icons.add_circle_outline,
                  color: AppTheme.secondaryEmerald,
                ),
                onPressed: _addLiquidAsset,
                tooltip: 'Add Asset',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          ..._liquidAssets.asMap().entries.map(
            (entry) => _buildLiquidAssetRow(entry.key, entry.value),
          ),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Liquid Assets:', style: AppTheme.bodyLarge),
              Text(
                '₹${totalAssets.toStringAsFixed(0)}',
                style: AppTheme.bodyLarge,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLiquidAssetRow(int index, _LiquidAsset asset) {
    final nameController = _assetNameControllers[index];
    final amountController = _assetAmountControllers[index];

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardLightGray,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(color: AppTheme.primaryNavy.withValues(alpha: 0.08)),
      ),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      margin: const EdgeInsets.only(bottom: AppTheme.spacingS),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              decoration: const InputDecoration(labelText: 'Asset Name'),
              controller: nameController,
              onChanged: (value) {
                setState(() {
                  _liquidAssets[index] = _LiquidAsset(value, asset.amount);
                });
                _updateEmergencyFund();
              },
            ),
          ),
          const SizedBox(width: AppTheme.spacingS),
          Expanded(
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Amount (₹)'),
              controller: amountController,
              onChanged: (value) {
                setState(() {
                  _liquidAssets[index] = _LiquidAsset(
                    asset.name,
                    double.tryParse(value) ?? 0,
                  );
                });
                _updateEmergencyFund();
              },
            ),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, color: AppTheme.errorRedCoral),
            onPressed: () => _removeLiquidAsset(index),
            tooltip: 'Remove Asset',
          ),
        ],
      ),
    );
  }

  Widget _buildCashFlowPlanning() {
    final savings = _cashFlowIncome - _cashFlowExpenses;
    final savingsRate = _cashFlowIncome > 0
        ? (savings / _cashFlowIncome) * 100
        : 0;
    return PremiumCard(
      useGlassmorphism: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up, color: AppTheme.accentSkyBlue),
              const SizedBox(width: 8),
              Text('Cash Flow Planning', style: AppTheme.heading2),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildSliderField(
            label: 'Monthly Income (₹)',
            value: (double.tryParse(_cashFlowIncomeController.text) ?? 0).clamp(
              0,
              300000,
            ),
            min: 0,
            max: 300000,
            step: 1000,
            onChanged: (v) =>
                _cashFlowIncomeController.text = v.round().toString(),
            display:
                '₹${(double.tryParse(_cashFlowIncomeController.text) ?? 0).round()}',
          ),
          const SizedBox(height: AppTheme.spacingS),
          _buildSliderField(
            label: 'Monthly Expenses (₹)',
            value: (double.tryParse(_cashFlowExpensesController.text) ?? 0)
                .clamp(0, 300000),
            min: 0,
            max: 300000,
            step: 1000,
            onChanged: (v) =>
                _cashFlowExpensesController.text = v.round().toString(),
            display:
                '₹${(double.tryParse(_cashFlowExpensesController.text) ?? 0).round()}',
          ),
          const SizedBox(height: AppTheme.spacingM),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Savings:', style: AppTheme.bodyLarge),
                        Text(
                          '₹${savings.toStringAsFixed(0)}',
                          style: AppTheme.bodyLarge.copyWith(
                            color: savings >= 0
                                ? AppTheme.secondaryEmerald
                                : AppTheme.errorRedCoral,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Savings Rate:', style: AppTheme.bodyLarge),
                        Text(
                          '${savingsRate.toStringAsFixed(1)}%',
                          style: AppTheme.bodyLarge.copyWith(
                            color: savingsRate >= 20
                                ? AppTheme.secondaryEmerald
                                : AppTheme.accentSkyBlue,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              _ringPercent(
                size: 72,
                percent: (savingsRate / 100).clamp(0.0, 1.0),
                label: 'Rate',
                color: savingsRate >= 20
                    ? AppTheme.secondaryEmerald
                    : AppTheme.accentSkyBlue,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsightsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAIRecommendationsCard(),
          const SizedBox(height: AppTheme.spacingL),
          _buildMarketPredictionsCard(),
          const SizedBox(height: AppTheme.spacingL),
          _buildBehavioralAnalysisCard(),
          const SizedBox(height: AppTheme.spacingL),
          _buildSmartRebalancingCard(),
        ],
      ),
    );
  }

  Widget _buildAIRecommendationsCard() {
    return PremiumCard(
      useGlassmorphism: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: AppTheme.accentSkyBlue),
              const SizedBox(width: 8),
              Text('Personalized Recommendations', style: AppTheme.heading2),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.refresh, color: AppTheme.secondaryEmerald),
                onPressed: _refreshAIRecommendations,
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          ..._aiRecommendations
              .take(3)
              .map(
                (rec) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline,
                        color: AppTheme.secondaryEmerald,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(rec, style: AppTheme.bodyLarge)),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildMarketPredictionsCard() {
    return PremiumCard(
      useGlassmorphism: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.trending_up, color: AppTheme.accentSkyBlue),
              const SizedBox(width: 8),
              Text('Market Predictions', style: AppTheme.heading2),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.refresh, color: AppTheme.secondaryEmerald),
                onPressed: _refreshMarketPredictions,
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          ..._marketPredictions
              .take(3)
              .map(
                (pred) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
                  child: Row(
                    children: [
                      Icon(Icons.show_chart, color: AppTheme.accentSkyBlue),
                      const SizedBox(width: 8),
                      Expanded(child: Text(pred, style: AppTheme.bodyLarge)),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildBehavioralAnalysisCard() {
    return PremiumCard(
      useGlassmorphism: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.psychology, color: AppTheme.accentSkyBlue),
              const SizedBox(width: 8),
              Text('Behavioral Analysis', style: AppTheme.heading2),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.refresh, color: AppTheme.secondaryEmerald),
                onPressed: _refreshBehavioralInsights,
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          ..._behavioralInsights
              .take(3)
              .map(
                (insight) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
                  child: Row(
                    children: [
                      Icon(Icons.insights, color: AppTheme.accentSkyBlue),
                      const SizedBox(width: 8),
                      Expanded(child: Text(insight, style: AppTheme.bodyLarge)),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildSmartRebalancingCard() {
    return PremiumCard(
      useGlassmorphism: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.balance, color: AppTheme.primaryNavy),
              const SizedBox(width: 8),
              Text('Smart Rebalancing', style: AppTheme.heading2),
              const Spacer(),
              IconButton(
                icon: Icon(Icons.refresh, color: AppTheme.secondaryEmerald),
                onPressed: _refreshRebalancingSuggestions,
                tooltip: 'Refresh',
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          ..._rebalancingSuggestions
              .take(3)
              .map(
                (sugg) => Padding(
                  padding: const EdgeInsets.only(bottom: AppTheme.spacingS),
                  child: Row(
                    children: [
                      Icon(Icons.sync_alt, color: AppTheme.accentSkyBlue),
                      const SizedBox(width: 8),
                      Expanded(child: Text(sugg, style: AppTheme.bodyLarge)),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildRetirementCalculatorCard() {
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.work, color: AppTheme.secondaryEmerald),
              const SizedBox(width: 8),
              Text('Retirement Calculator', style: AppTheme.heading2),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildRetirementCalculatorForm(),
        ],
      ),
    );
  }

  Widget _buildRetirementCalculatorForm() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildInputField(
                'Current Age',
                _retirementCurrentAgeController,
              ),
            ),
            const SizedBox(width: AppTheme.spacingS),
            Expanded(
              child: _buildInputField(
                'Retirement Age',
                _retirementRetirementAgeController,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacingS),
        _buildInputField(
          'Current Savings (₹)',
          _retirementCurrentSavingsController,
        ),
        const SizedBox(height: AppTheme.spacingS),
        Row(
          children: [
            Expanded(
              child: _buildInputField(
                'Monthly Income (₹)',
                _retirementMonthlyIncomeController,
              ),
            ),
            const SizedBox(width: AppTheme.spacingS),
            Expanded(
              child: _buildInputField(
                'Monthly Expenses (₹)',
                _retirementMonthlyExpensesController,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacingS),
        Row(
          children: [
            Expanded(
              child: _buildInputField(
                'Expected Return (%)',
                _retirementExpectedReturnController,
              ),
            ),
            const SizedBox(width: AppTheme.spacingS),
            Expanded(
              child: _buildInputField(
                'Inflation Rate (%)',
                _retirementInflationController,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.spacingS),
        _buildInputField(
          'Life Expectancy (Years)',
          _retirementLifeExpectancyController,
        ),
        const SizedBox(height: AppTheme.spacingM),
        _buildRetirementResults(),
      ],
    );
  }

  Widget _buildRetirementResults() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryNavy.withValues(alpha: 0.1),
            AppTheme.accentSkyBlue.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(color: AppTheme.primaryNavy.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Retirement Analysis', style: AppTheme.heading3),
          const SizedBox(height: AppTheme.spacingS),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Required Corpus:', style: AppTheme.bodyLarge),
              Text(
                '₹${_retirementRequiredCorpus.toStringAsFixed(0)}',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Monthly Investment:', style: AppTheme.bodyLarge),
              Text(
                '₹${_retirementMonthlyInvestment.toStringAsFixed(0)}',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.secondaryEmerald,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRetirementReadinessCard() {
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.assessment, color: AppTheme.accentSkyBlue),
              const SizedBox(width: 8),
              Text('Retirement Readiness', style: AppTheme.heading2),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _retirementReadinessScore >= 80
                      ? AppTheme.secondaryEmerald.withValues(alpha: 0.2)
                      : _retirementReadinessScore >= 60
                      ? AppTheme.accentSkyBlue.withValues(alpha: 0.2)
                      : AppTheme.errorRedCoral.withValues(alpha: 0.2),
                  Colors.white,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              border: Border.all(
                color: _retirementReadinessScore >= 80
                    ? AppTheme.secondaryEmerald
                    : _retirementReadinessScore >= 60
                    ? AppTheme.accentSkyBlue
                    : AppTheme.errorRedCoral,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Readiness Score:', style: AppTheme.bodyLarge),
                    Text(
                      '${_retirementReadinessScore.toStringAsFixed(1)}%',
                      style: AppTheme.heading2.copyWith(
                        color: _retirementReadinessScore >= 80
                            ? AppTheme.secondaryEmerald
                            : _retirementReadinessScore >= 60
                            ? AppTheme.accentSkyBlue
                            : AppTheme.errorRedCoral,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingS),
                LinearProgressIndicator(
                  value: _retirementReadinessScore / 100,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _retirementReadinessScore >= 80
                        ? AppTheme.secondaryEmerald
                        : _retirementReadinessScore >= 60
                        ? AppTheme.accentSkyBlue
                        : AppTheme.errorRedCoral,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  _retirementReadinessScore >= 80
                      ? 'Excellent! You\'re on track for retirement.'
                      : _retirementReadinessScore >= 60
                      ? 'Good progress, but consider increasing investments.'
                      : 'Action needed: Increase monthly investments.',
                  style: AppTheme.bodyMedium.copyWith(
                    color: _retirementReadinessScore >= 80
                        ? AppTheme.secondaryEmerald
                        : _retirementReadinessScore >= 60
                        ? AppTheme.accentSkyBlue
                        : AppTheme.errorRedCoral,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetirementGapAnalysisCard() {
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, color: AppTheme.primaryNavy),
              const SizedBox(width: 8),
              Text('Gap Analysis', style: AppTheme.heading2),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _retirementGap > 0
                      ? AppTheme.errorRedCoral.withValues(alpha: 0.2)
                      : AppTheme.secondaryEmerald.withValues(alpha: 0.2),
                  Colors.white,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              border: Border.all(
                color: _retirementGap > 0
                    ? AppTheme.errorRedCoral
                    : AppTheme.secondaryEmerald,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Funding Gap:', style: AppTheme.bodyLarge),
                    Text(
                      '₹${_retirementGap.toStringAsFixed(0)}',
                      style: AppTheme.bodyLarge.copyWith(
                        color: _retirementGap > 0
                            ? AppTheme.errorRedCoral
                            : AppTheme.secondaryEmerald,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  _retirementGap > 0
                      ? 'You need to save ₹${_retirementGap.toStringAsFixed(0)} more to meet your retirement goals.'
                      : 'Congratulations! You have sufficient funds for retirement.',
                  style: AppTheme.bodyMedium.copyWith(
                    color: _retirementGap > 0
                        ? AppTheme.errorRedCoral
                        : AppTheme.secondaryEmerald,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFIRETab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFIRECalculatorCard(),
          const SizedBox(height: AppTheme.spacingL),
          _buildFIREAnalysisCard(),
          const SizedBox(height: AppTheme.spacingL),
          _buildFIREStrategyCard(),
        ],
      ),
    );
  }

  Widget _buildFIRECalculatorCard() {
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flash_on, color: AppTheme.secondaryEmerald),
              const SizedBox(width: 8),
              Text('FIRE Calculator', style: AppTheme.heading2),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            'Financial Independence, Retire Early (FIRE) Calculator',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textMedium,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildFIRECalculatorForm(),
        ],
      ),
    );
  }

  Widget _buildFIRECalculatorForm() {
    return Column(
      children: [
        _buildSliderField(
          label: 'Current Age',
          value: (double.tryParse(_fireCurrentAgeController.text) ?? 30).clamp(
            18,
            70,
          ),
          min: 18,
          max: 70,
          step: 1,
          onChanged: (v) =>
              _fireCurrentAgeController.text = v.round().toString(),
          display:
              '${(double.tryParse(_fireCurrentAgeController.text) ?? 30).round()}',
        ),
        const SizedBox(height: AppTheme.spacingS),
        _buildSliderField(
          label: 'Current Savings (₹)',
          value: (double.tryParse(_fireCurrentSavingsController.text) ?? 0)
              .clamp(0, 5000000),
          min: 0,
          max: 5000000,
          step: 10000,
          onChanged: (v) =>
              _fireCurrentSavingsController.text = v.round().toString(),
          display:
              '₹${(double.tryParse(_fireCurrentSavingsController.text) ?? 0).round()}',
        ),
        const SizedBox(height: AppTheme.spacingS),
        _buildSliderField(
          label: 'Monthly Income (₹)',
          value: (double.tryParse(_fireMonthlyIncomeController.text) ?? 0)
              .clamp(0, 300000),
          min: 0,
          max: 300000,
          step: 1000,
          onChanged: (v) =>
              _fireMonthlyIncomeController.text = v.round().toString(),
          display:
              '₹${(double.tryParse(_fireMonthlyIncomeController.text) ?? 0).round()}',
        ),
        const SizedBox(height: AppTheme.spacingS),
        _buildSliderField(
          label: 'Monthly Expenses (₹)',
          value: (double.tryParse(_fireMonthlyExpensesController.text) ?? 0)
              .clamp(0, 300000),
          min: 0,
          max: 300000,
          step: 1000,
          onChanged: (v) =>
              _fireMonthlyExpensesController.text = v.round().toString(),
          display:
              '₹${(double.tryParse(_fireMonthlyExpensesController.text) ?? 0).round()}',
        ),
        const SizedBox(height: AppTheme.spacingS),
        _buildSliderField(
          label: 'Expected Return (%)',
          value: (double.tryParse(_fireExpectedReturnController.text) ?? 0)
              .clamp(0, 20),
          min: 0,
          max: 20,
          step: 0.5,
          onChanged: (v) =>
              _fireExpectedReturnController.text = v.toStringAsFixed(1),
          display:
              '${(double.tryParse(_fireExpectedReturnController.text) ?? 0).toStringAsFixed(1)}%',
        ),
        const SizedBox(height: AppTheme.spacingS),
        _buildSliderField(
          label: 'Inflation Rate (%)',
          value: (double.tryParse(_fireInflationController.text) ?? 0).clamp(
            0,
            15,
          ),
          min: 0,
          max: 15,
          step: 0.5,
          onChanged: (v) =>
              _fireInflationController.text = v.toStringAsFixed(1),
          display:
              '${(double.tryParse(_fireInflationController.text) ?? 0).toStringAsFixed(1)}%',
        ),
        const SizedBox(height: AppTheme.spacingS),
        _buildSliderField(
          label: 'Withdrawal Rate (%)',
          value: (double.tryParse(_fireWithdrawalRateController.text) ?? 4)
              .clamp(2, 8),
          min: 2,
          max: 8,
          step: 0.1,
          onChanged: (v) =>
              _fireWithdrawalRateController.text = v.toStringAsFixed(1),
          display:
              '${(double.tryParse(_fireWithdrawalRateController.text) ?? 4).toStringAsFixed(1)}%',
        ),
        const SizedBox(height: AppTheme.spacingM),
        _buildFIREResults(),
      ],
    );
  }

  Widget _buildFIREResults() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.secondaryEmerald.withValues(alpha: 0.1),
            AppTheme.accentSkyBlue.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(
          color: AppTheme.secondaryEmerald.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('FIRE Analysis', style: AppTheme.heading3),
          const SizedBox(height: AppTheme.spacingS),

          // Savings Per Year
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Savings Per Year:', style: AppTheme.bodyLarge),
              Text(
                '₹${(_fireMonthlyInvestment * 12).toStringAsFixed(0)}',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.secondaryEmerald,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),

          // Savings Rate
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Savings Rate:', style: AppTheme.bodyLarge),
              Text(
                '${_fireSavingsRate.toStringAsFixed(1)}%',
                style: AppTheme.bodyLarge.copyWith(
                  color: _fireSavingsRate >= 50
                      ? AppTheme.secondaryEmerald
                      : _fireSavingsRate >= 30
                      ? AppTheme.accentSkyBlue
                      : AppTheme.errorRedCoral,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),

          // FIRE Number (Target Wealth)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('FIRE Number:', style: AppTheme.bodyLarge),
              Text(
                '₹${_fireRequiredCorpus.toStringAsFixed(0)}',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),

          // Years to FIRE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Years to FIRE:', style: AppTheme.bodyLarge),
              Text(
                '$_fireYearsToFIRE years',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.secondaryEmerald,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),

          // FIRE Age
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('FIRE Age:', style: AppTheme.bodyLarge),
              Text(
                '$_fireFIREAge years',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.accentSkyBlue,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingS),

          // Total Wealth at FIRE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total Wealth at FIRE:', style: AppTheme.bodyLarge),
              Text(
                '₹${_fireTotalWealthAtFIRE.toStringAsFixed(0)}',
                style: AppTheme.bodyLarge.copyWith(
                  color: AppTheme.primaryNavy,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),

          // FIRE Tips
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingS),
            decoration: BoxDecoration(
              color: AppTheme.secondaryEmerald.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
              border: Border.all(
                color: AppTheme.secondaryEmerald.withValues(alpha: 0.3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '💡 Tips to Reach FIRE Faster:',
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppTheme.secondaryEmerald,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  _fireSavingsRate >= 50
                      ? '• Excellent savings rate! Keep it up.'
                      : _fireSavingsRate >= 30
                      ? '• Consider increasing your savings rate to 50%+'
                      : '• Focus on increasing income or reducing expenses',
                  style: AppTheme.bodyMedium,
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  _fireYearsToFIRE <= 10
                      ? '• You\'re on track for early retirement!'
                      : _fireYearsToFIRE <= 20
                      ? '• Consider side hustles or investment optimization'
                      : '• Explore higher-return investment strategies',
                  style: AppTheme.bodyMedium,
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  '• The 4% rule ensures sustainable withdrawals',
                  style: AppTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFIREAnalysisCard() {
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, color: AppTheme.accentSkyBlue),
              const SizedBox(width: 8),
              Text('FIRE Analysis', style: AppTheme.heading2),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  _fireYearsToFIRE <= 10
                      ? AppTheme.secondaryEmerald.withValues(alpha: 0.2)
                      : _fireYearsToFIRE <= 20
                      ? AppTheme.accentSkyBlue.withValues(alpha: 0.2)
                      : AppTheme.errorRedCoral.withValues(alpha: 0.2),
                  Colors.white,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              border: Border.all(
                color: _fireYearsToFIRE <= 10
                    ? AppTheme.secondaryEmerald
                    : _fireYearsToFIRE <= 20
                    ? AppTheme.accentSkyBlue
                    : AppTheme.errorRedCoral,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('FIRE Timeline:', style: AppTheme.bodyLarge),
                    Text(
                      _fireYearsToFIRE <= 10
                          ? 'Aggressive FIRE'
                          : _fireYearsToFIRE <= 20
                          ? 'Moderate FIRE'
                          : 'Long-term FIRE',
                      style: AppTheme.heading3.copyWith(
                        color: _fireYearsToFIRE <= 10
                            ? AppTheme.secondaryEmerald
                            : _fireYearsToFIRE <= 20
                            ? AppTheme.accentSkyBlue
                            : AppTheme.errorRedCoral,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  _fireYearsToFIRE <= 10
                      ? 'Excellent! You\'re on track for early retirement.'
                      : _fireYearsToFIRE <= 20
                      ? 'Good progress. Consider increasing savings rate.'
                      : 'Focus on increasing income or reducing expenses.',
                  style: AppTheme.bodyMedium.copyWith(
                    color: _fireYearsToFIRE <= 10
                        ? AppTheme.secondaryEmerald
                        : _fireYearsToFIRE <= 20
                        ? AppTheme.accentSkyBlue
                        : AppTheme.errorRedCoral,
                  ),
                ),
                const SizedBox(height: AppTheme.spacingS),
                Text(
                  'Investment Multiplier: ${_fireInvestmentMultiplier.toStringAsFixed(1)}x',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.primaryNavy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFIREStrategyCard() {
    return PremiumCard(
      useGlassmorphism: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics, color: AppTheme.primaryNavy),
              const SizedBox(width: 8),
              Text('FIRE Strategy', style: AppTheme.heading2),
            ],
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildStrategyItem(
            'Increase Savings Rate',
            'Aim for 50%+ savings rate to accelerate FIRE timeline',
            Icons.trending_up,
            AppTheme.secondaryEmerald,
          ),
          const SizedBox(height: AppTheme.spacingS),
          _buildStrategyItem(
            'Optimize Expenses',
            'Track and reduce unnecessary expenses',
            Icons.savings,
            AppTheme.accentSkyBlue,
          ),
          const SizedBox(height: AppTheme.spacingS),
          _buildStrategyItem(
            'Increase Income',
            'Consider side hustles or career advancement',
            Icons.work,
            AppTheme.primaryNavy,
          ),
          const SizedBox(height: AppTheme.spacingS),
          _buildStrategyItem(
            'Investment Strategy',
            'Focus on low-cost index funds for long-term growth',
            Icons.account_balance,
            AppTheme.secondaryEmerald,
          ),
        ],
      ),
    );
  }

  Widget _buildStrategyItem(
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: AppTheme.spacingS),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(description, style: AppTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChartData {
  final String year;
  final double bullValue;
  final double normalValue;
  final double bearValue;

  ChartData(this.year, this.bullValue, this.normalValue, this.bearValue);
}

// Donut chart data model
class _DonutData {
  final String label;
  final double value;
  final Color color;
  _DonutData(this.label, this.value, this.color);
}
