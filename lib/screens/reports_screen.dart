import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../providers/transaction_provider.dart';
import '../providers/user_activity_provider.dart';
import '../utils/theme.dart';
import '../widgets/profile_completion_prompt.dart';
import 'profile_settings_screen.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPeriod = '30 Days';
  final List<String> _periods = [
    '7 Days',
    '30 Days',
    '3 Months',
    '6 Months',
    '1 Year',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);

    // Track activity when reports page is viewed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final activityProvider = Provider.of<UserActivityProvider>(
        context,
        listen: false,
      );
      activityProvider.trackActivity(
        'Reports',
        'Viewed financial reports and analytics',
      );
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Financial Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _showShareDialog(context),
          ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () => _showExportDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildQuickStats(),
          _buildPeriodSelector(),
          _buildTabBar(),
          Expanded(
            child: Column(
              children: [
                ProfileCompletionPrompt(
                  tabName: 'Reports',
                  message: ProfileCompletionTracker.getTabSpecificMessages(
                    'Reports',
                  )['message']!,
                  actionText: ProfileCompletionTracker.getTabSpecificMessages(
                    'Reports',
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
                Expanded(child: _buildTabBarView()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats() {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, child) {
        final transactions = transactionProvider.transactions;
        final totalIncome = transactions
            .where((t) => !t.isExpense)
            .fold(0.0, (sum, t) => sum + t.amount);
        final totalExpenses = transactions
            .where((t) => t.isExpense)
            .fold(0.0, (sum, t) => sum + t.amount);
        final netSavings = totalIncome - totalExpenses;

        return Container(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          decoration: BoxDecoration(
            color: AppTheme.primaryNavy.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          ),
          child: Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Income',
                  '₹${totalIncome.toStringAsFixed(0)}',
                  AppTheme.secondaryEmerald,
                  Icons.trending_up,
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: _buildStatCard(
                  'Total Expenses',
                  '₹${totalExpenses.toStringAsFixed(0)}',
                  AppTheme.errorRedCoral,
                  Icons.trending_down,
                ),
              ),
              const SizedBox(width: AppTheme.spacingM),
              Expanded(
                child: _buildStatCard(
                  'Net Savings',
                  '₹${netSavings.toStringAsFixed(0)}',
                  netSavings >= 0
                      ? AppTheme.accentSkyBlue
                      : AppTheme.errorRedCoral,
                  Icons.savings,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingS),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          Text(
            title,
            style: AppTheme.caption.copyWith(color: AppTheme.textMedium),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingM),
      child: Row(
        children: [
          Text('Period: ', style: AppTheme.bodyMedium),
          const SizedBox(width: AppTheme.spacingS),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTheme.spacingS,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: AppTheme.textLight),
                borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
              ),
              child: DropdownButton<String>(
                value: _selectedPeriod,
                isExpanded: true,
                underline: const SizedBox(),
                items: _periods.map((period) {
                  return DropdownMenuItem(value: period, child: Text(period));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPeriod = value!;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: AppTheme.glassmorphismBackground,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: AppTheme.primaryNavy,
        unselectedLabelColor: AppTheme.textMedium,
        indicator: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
        ),
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Investments'),
          Tab(text: 'Budget'),
          Tab(text: 'Insights'),
        ],
      ),
    );
  }

  Widget _buildTabBarView() {
    return TabBarView(
      controller: _tabController,
      children: [
        _buildOverviewTab(),
        _buildInvestmentsTab(),
        _buildBudgetTab(),
        _buildInsightsTab(),
      ],
    );
  }

  Widget _buildOverviewTab() {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, child) {
        final transactions = transactionProvider.transactions;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChartCard(
                'Spending by Category',
                _buildCategoryPieChart(transactions),
              ),
              const SizedBox(height: AppTheme.spacingM),
              _buildChartCard(
                'Income vs Expenses',
                _buildIncomeExpenseBarChart(transactions),
              ),
              const SizedBox(height: AppTheme.spacingM),
              _buildChartCard(
                'Monthly Trend',
                _buildMonthlyTrendLineChart(transactions),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInvestmentsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildChartCard('Portfolio Performance', _buildPortfolioLineChart()),
          const SizedBox(height: AppTheme.spacingM),
          _buildChartCard('Asset Allocation', _buildAssetAllocationPieChart()),
          const SizedBox(height: AppTheme.spacingM),
          _buildChartCard('SIP vs Lump Sum', _buildSIPvsLumpSumChart()),
        ],
      ),
    );
  }

  Widget _buildBudgetTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildChartCard('Budget vs Actual', _buildBudgetVsActualChart()),
          const SizedBox(height: AppTheme.spacingM),
          _buildChartCard(
            'Category Budget Tracking',
            _buildCategoryBudgetChart(),
          ),
          const SizedBox(height: AppTheme.spacingM),
          _buildChartCard('Savings Goals', _buildSavingsGoalsChart()),
        ],
      ),
    );
  }

  Widget _buildInsightsTab() {
    return Consumer<TransactionProvider>(
      builder: (context, transactionProvider, child) {
        final transactions = transactionProvider.transactions;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildChartCard(
                'Spending Patterns',
                _buildSpendingPatternsChart(transactions),
              ),
              const SizedBox(height: AppTheme.spacingM),
              _buildChartCard(
                'Income Sources',
                _buildIncomeSourcesChart(transactions),
              ),
              const SizedBox(height: AppTheme.spacingM),
              _buildChartCard(
                'Transaction Frequency',
                _buildTransactionFrequencyChart(transactions),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChartCard(String title, Widget chart) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTheme.heading3.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: AppTheme.spacingM),
          SizedBox(height: 200, child: chart),
        ],
      ),
    );
  }

  // Real Interactive Charts

  Widget _buildCategoryPieChart(List<Transaction> transactions) {
    final categoryData = <String, double>{};
    for (final transaction in transactions.where((t) => t.isExpense)) {
      categoryData[transaction.category] =
          (categoryData[transaction.category] ?? 0) + transaction.amount;
    }

    final pieChartSections = categoryData.entries.map((entry) {
      final colors = [
        AppTheme.primaryNavy,
        AppTheme.secondaryEmerald,
        AppTheme.accentSkyBlue,
        AppTheme.errorRedCoral,
        Colors.orange,
        Colors.purple,
      ];
      final color =
          colors[categoryData.keys.toList().indexOf(entry.key) % colors.length];

      return PieChartSectionData(
        value: entry.value,
        title: '${entry.key}\n₹${entry.value.toStringAsFixed(0)}',
        color: color,
        radius: 60,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return PieChart(
      PieChartData(
        sections: pieChartSections,
        centerSpaceRadius: 40,
        sectionsSpace: 2,
      ),
    );
  }

  Widget _buildIncomeExpenseBarChart(List<Transaction> transactions) {
    final income = transactions
        .where((t) => !t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
    final expenses = transactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: (income + expenses) * 1.2,
        barTouchData: BarTouchData(enabled: false),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                const titles = ['Income', 'Expenses'];
                return Text(
                  titles[value.toInt()],
                  style: const TextStyle(fontSize: 12),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  '₹${value.toInt()}',
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        barGroups: [
          BarChartGroupData(
            x: 0,
            barRods: [
              BarChartRodData(
                toY: income,
                color: AppTheme.secondaryEmerald,
                width: 40,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          ),
          BarChartGroupData(
            x: 1,
            barRods: [
              BarChartRodData(
                toY: expenses,
                color: AppTheme.errorRedCoral,
                width: 40,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyTrendLineChart(List<Transaction> transactions) {
    final monthlyData = <FlSpot>[];
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];

    for (int i = 0; i < months.length; i++) {
      final monthTransactions = transactions
          .where((t) => t.timestamp.month == i + 1)
          .toList();
      final monthIncome = monthTransactions
          .where((t) => !t.isExpense)
          .fold(0.0, (sum, t) => sum + t.amount);
      final monthExpenses = monthTransactions
          .where((t) => t.isExpense)
          .fold(0.0, (sum, t) => sum + t.amount);
      final netAmount = monthIncome - monthExpenses;
      monthlyData.add(FlSpot(i.toDouble(), netAmount));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(show: true),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                return Text(
                  months[value.toInt()],
                  style: const TextStyle(fontSize: 12),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  '₹${value.toInt()}',
                  style: const TextStyle(fontSize: 10),
                );
              },
            ),
          ),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        lineBarsData: [
          LineChartBarData(
            spots: monthlyData,
            isCurved: true,
            color: AppTheme.primaryNavy,
            barWidth: 3,
            dotData: FlDotData(show: true),
          ),
        ],
      ),
    );
  }

  Widget _buildPortfolioLineChart() {
    final portfolioData = <ChartData>[
      ChartData(1, 10000),
      ChartData(2, 10500),
      ChartData(3, 11200),
      ChartData(4, 10800),
      ChartData(5, 12000),
      ChartData(6, 12500),
      ChartData(7, 13200),
      ChartData(8, 12800),
      ChartData(9, 14000),
      ChartData(10, 14500),
      ChartData(11, 15200),
      ChartData(12, 16000),
    ];

    return SfCartesianChart(
      primaryXAxis: NumericAxis(
        title: AxisTitle(text: 'Month'),
        majorGridLines: const MajorGridLines(width: 0),
      ),
      primaryYAxis: NumericAxis(
        title: AxisTitle(text: 'Portfolio Value (₹)'),
        majorGridLines: const MajorGridLines(width: 0),
      ),
      series: <CartesianSeries>[
        AreaSeries<ChartData, int>(
          dataSource: portfolioData,
          xValueMapper: (ChartData data, _) => data.x,
          yValueMapper: (ChartData data, _) => data.y,
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryNavy.withValues(alpha: 0.3),
              AppTheme.primaryNavy.withValues(alpha: 0.1),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderColor: AppTheme.primaryNavy,
          borderWidth: 2,
        ),
      ],
      tooltipBehavior: TooltipBehavior(enable: true),
    );
  }

  Widget _buildAssetAllocationPieChart() {
    final assetData = <PieData>[
      PieData('Equity', 45, AppTheme.primaryNavy),
      PieData('Debt', 25, AppTheme.secondaryEmerald),
      PieData('Gold', 15, Colors.orange),
      PieData('Real Estate', 10, AppTheme.accentSkyBlue),
      PieData('Cash', 5, AppTheme.errorRedCoral),
    ];

    return SfCircularChart(
      series: <CircularSeries>[
        PieSeries<PieData, String>(
          dataSource: assetData,
          xValueMapper: (PieData data, _) => data.x,
          yValueMapper: (PieData data, _) => data.y,
          pointColorMapper: (PieData data, _) => data.color,
          dataLabelSettings: const DataLabelSettings(
            isVisible: true,
            labelPosition: ChartDataLabelPosition.outside,
          ),
        ),
      ],
      tooltipBehavior: TooltipBehavior(enable: true),
    );
  }

  Widget _buildSIPvsLumpSumChart() {
    final sipData = <ChartData>[
      ChartData(1, 5000),
      ChartData(2, 10250),
      ChartData(3, 15750),
      ChartData(4, 21500),
      ChartData(5, 27500),
      ChartData(6, 33750),
      ChartData(7, 40250),
      ChartData(8, 47000),
      ChartData(9, 54000),
      ChartData(10, 61250),
      ChartData(11, 68750),
      ChartData(12, 76500),
    ];

    final lumpSumData = <ChartData>[
      ChartData(1, 60000),
      ChartData(2, 63000),
      ChartData(3, 66150),
      ChartData(4, 69458),
      ChartData(5, 72931),
      ChartData(6, 76577),
      ChartData(7, 80406),
      ChartData(8, 84426),
      ChartData(9, 88647),
      ChartData(10, 93080),
      ChartData(11, 97734),
      ChartData(12, 102620),
    ];

    return SfCartesianChart(
      primaryXAxis: NumericAxis(
        title: AxisTitle(text: 'Month'),
        majorGridLines: const MajorGridLines(width: 0),
      ),
      primaryYAxis: NumericAxis(
        title: AxisTitle(text: 'Investment Value (₹)'),
        majorGridLines: const MajorGridLines(width: 0),
      ),
      legend: Legend(isVisible: true),
      series: <CartesianSeries>[
        LineSeries<ChartData, int>(
          dataSource: sipData,
          xValueMapper: (ChartData data, _) => data.x,
          yValueMapper: (ChartData data, _) => data.y,
          name: 'SIP (₹5,000/month)',
          color: AppTheme.secondaryEmerald,
          width: 3,
        ),
        LineSeries<ChartData, int>(
          dataSource: lumpSumData,
          xValueMapper: (ChartData data, _) => data.x,
          yValueMapper: (ChartData data, _) => data.y,
          name: 'Lump Sum (₹60,000)',
          color: AppTheme.primaryNavy,
          width: 3,
        ),
      ],
      tooltipBehavior: TooltipBehavior(enable: true),
    );
  }

  Widget _buildBudgetVsActualChart() {
    final budgetData = <ChartData>[
      ChartData('Food', 8000, 7500),
      ChartData('Transport', 5000, 4800),
      ChartData('Entertainment', 3000, 3200),
      ChartData('Shopping', 4000, 4500),
      ChartData('Bills', 6000, 5800),
    ];

    return SfCartesianChart(
      primaryXAxis: CategoryAxis(
        majorGridLines: const MajorGridLines(width: 0),
      ),
      primaryYAxis: NumericAxis(
        title: AxisTitle(text: 'Amount (₹)'),
        majorGridLines: const MajorGridLines(width: 0),
      ),
      legend: Legend(isVisible: true),
      series: <CartesianSeries>[
        ColumnSeries<ChartData, String>(
          dataSource: budgetData,
          xValueMapper: (ChartData data, _) => data.x.toString(),
          yValueMapper: (ChartData data, _) => data.y,
          name: 'Budget',
          color: AppTheme.primaryNavy,
        ),
        ColumnSeries<ChartData, String>(
          dataSource: budgetData,
          xValueMapper: (ChartData data, _) => data.x.toString(),
          yValueMapper: (ChartData data, _) => data.z,
          name: 'Actual',
          color: AppTheme.secondaryEmerald,
        ),
      ],
      tooltipBehavior: TooltipBehavior(enable: true),
    );
  }

  Widget _buildCategoryBudgetChart() {
    final categoryData = <ChartData>[
      ChartData('Food', 8000, 7500),
      ChartData('Transport', 5000, 4800),
      ChartData('Entertainment', 3000, 3200),
      ChartData('Shopping', 4000, 4500),
      ChartData('Bills', 6000, 5800),
    ];

    return SfCartesianChart(
      primaryXAxis: CategoryAxis(
        majorGridLines: const MajorGridLines(width: 0),
      ),
      primaryYAxis: NumericAxis(
        title: AxisTitle(text: 'Amount (₹)'),
        majorGridLines: const MajorGridLines(width: 0),
      ),
      series: <CartesianSeries>[
        BarSeries<ChartData, String>(
          dataSource: categoryData,
          xValueMapper: (ChartData data, _) => data.x.toString(),
          yValueMapper: (ChartData data, _) => data.y,
          name: 'Budget',
          color: AppTheme.primaryNavy,
        ),
        BarSeries<ChartData, String>(
          dataSource: categoryData,
          xValueMapper: (ChartData data, _) => data.x.toString(),
          yValueMapper: (ChartData data, _) => data.z,
          name: 'Spent',
          color: AppTheme.secondaryEmerald,
        ),
      ],
      tooltipBehavior: TooltipBehavior(enable: true),
    );
  }

  Widget _buildSavingsGoalsChart() {
    final goalsData = <ChartData>[
      ChartData('Emergency Fund', 100000, 75000),
      ChartData('Vacation', 50000, 30000),
      ChartData('New Car', 300000, 120000),
      ChartData('House Down Payment', 500000, 180000),
    ];

    return SfCartesianChart(
      primaryXAxis: CategoryAxis(
        majorGridLines: const MajorGridLines(width: 0),
      ),
      primaryYAxis: NumericAxis(
        title: AxisTitle(text: 'Amount (₹)'),
        majorGridLines: const MajorGridLines(width: 0),
      ),
      series: <CartesianSeries>[
        BarSeries<ChartData, String>(
          dataSource: goalsData,
          xValueMapper: (ChartData data, _) => data.x.toString(),
          yValueMapper: (ChartData data, _) => data.y,
          name: 'Target',
          color: AppTheme.primaryNavy,
        ),
        BarSeries<ChartData, String>(
          dataSource: goalsData,
          xValueMapper: (ChartData data, _) => data.x.toString(),
          yValueMapper: (ChartData data, _) => data.z,
          name: 'Saved',
          color: AppTheme.secondaryEmerald,
        ),
      ],
      tooltipBehavior: TooltipBehavior(enable: true),
    );
  }

  Widget _buildSpendingPatternsChart(List<Transaction> transactions) {
    final dayOfWeekData = <ChartData>[
      ChartData('Mon', 12000),
      ChartData('Tue', 8500),
      ChartData('Wed', 9500),
      ChartData('Thu', 11000),
      ChartData('Fri', 15000),
      ChartData('Sat', 18000),
      ChartData('Sun', 14000),
    ];

    return SfCartesianChart(
      primaryXAxis: CategoryAxis(
        majorGridLines: const MajorGridLines(width: 0),
      ),
      primaryYAxis: NumericAxis(
        title: AxisTitle(text: 'Amount (₹)'),
        majorGridLines: const MajorGridLines(width: 0),
      ),
      series: <CartesianSeries>[
        ColumnSeries<ChartData, String>(
          dataSource: dayOfWeekData,
          xValueMapper: (ChartData data, _) => data.x.toString(),
          yValueMapper: (ChartData data, _) => data.y,
          color: AppTheme.primaryNavy,
        ),
      ],
      tooltipBehavior: TooltipBehavior(enable: true),
    );
  }

  Widget _buildIncomeSourcesChart(List<Transaction> transactions) {
    final incomeSources = <String, double>{};
    for (final transaction in transactions.where((t) => !t.isExpense)) {
      incomeSources[transaction.subtitle] =
          (incomeSources[transaction.subtitle] ?? 0) + transaction.amount;
    }

    final incomeData = incomeSources.entries
        .map((entry) => ChartData(entry.key, entry.value))
        .toList();

    return SfCircularChart(
      series: <CircularSeries>[
        PieSeries<ChartData, String>(
          dataSource: incomeData,
          xValueMapper: (ChartData data, _) => data.x.toString(),
          yValueMapper: (ChartData data, _) => data.y,
          dataLabelSettings: const DataLabelSettings(
            isVisible: true,
            labelPosition: ChartDataLabelPosition.outside,
          ),
        ),
      ],
      tooltipBehavior: TooltipBehavior(enable: true),
    );
  }

  Widget _buildTransactionFrequencyChart(List<Transaction> transactions) {
    final hourlyData = <ChartData>[
      ChartData('6-9 AM', 8),
      ChartData('9-12 PM', 12),
      ChartData('12-3 PM', 15),
      ChartData('3-6 PM', 18),
      ChartData('6-9 PM', 22),
      ChartData('9-12 AM', 5),
    ];

    return SfCartesianChart(
      primaryXAxis: CategoryAxis(
        majorGridLines: const MajorGridLines(width: 0),
      ),
      primaryYAxis: NumericAxis(
        title: AxisTitle(text: 'Number of Transactions'),
        majorGridLines: const MajorGridLines(width: 0),
      ),
      series: <CartesianSeries>[
        LineSeries<ChartData, String>(
          dataSource: hourlyData,
          xValueMapper: (ChartData data, _) => data.x.toString(),
          yValueMapper: (ChartData data, _) => data.y,
          color: AppTheme.accentSkyBlue,
          width: 3,
        ),
      ],
      tooltipBehavior: TooltipBehavior(enable: true),
    );
  }

  void _showShareDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Share Report'),
        content: const Text('Share functionality will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Export Report'),
        content: const Text('Export functionality will be implemented here.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

// Helper classes for chart data
class ChartData {
  final dynamic x;
  final double y;
  final double? z;

  ChartData(this.x, this.y, [this.z]);
}

class PieData {
  final String x;
  final double y;
  final Color color;

  PieData(this.x, this.y, this.color);
}
