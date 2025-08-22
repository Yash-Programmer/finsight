import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_data_provider.dart';
import '../../providers/user_activity_provider.dart';
import '../../providers/dashboard_provider.dart';
import '../../utils/theme.dart';
import '../main_screen.dart';
import '../../widgets/profile_completion_prompt.dart';
import '../../widgets/contextual_data_collection.dart';
import '../profile_settings_screen.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
        );

    _animationController.forward();

    // Track dashboard visit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Load dashboard metrics
      final dashboardProvider = Provider.of<DashboardProvider>(
        context,
        listen: false,
      );
      dashboardProvider.loadDashboardData();

      final activityProvider = Provider.of<UserActivityProvider>(
        context,
        listen: false,
      );
      activityProvider.trackActivity('Dashboard', 'Viewed dashboard overview');
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedPremiumBackground(speedSeconds: 16),
          FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.spacingM),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.88),
                      borderRadius: BorderRadius.circular(
                        AppTheme.borderRadiusXLarge,
                      ),
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spacingL),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildGreeting(),
                          const SizedBox(height: AppTheme.spacingM),
                          _buildNewPlaceholderCard(),
                          const SizedBox(height: AppTheme.spacingL),
                          _buildKpiGrid(),
                          const SizedBox(height: AppTheme.spacingL),
                          ProfileCompletionPrompt(
                            tabName: 'Dashboard',
                            message:
                                ProfileCompletionTracker.getTabSpecificMessages(
                                  'Dashboard',
                                )['message']!,
                            actionText:
                                ProfileCompletionTracker.getTabSpecificMessages(
                                  'Dashboard',
                                )['actionText']!,
                            onAction: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const ProfileSettingsScreen(),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: AppTheme.spacingL),
                          ContextualDataCollection(
                            tabName: 'Dashboard',
                            onComplete: () => setState(() {}),
                          ),
                          const SizedBox(height: AppTheme.spacingL),
                          _buildQuickActions(),
                          // const SizedBox(height: AppTheme.spacingL),
                          // _buildSpendingOverview(),
                          const SizedBox(height: AppTheme.spacingL),
                          _buildRecentActivity(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGreeting() {
    return Consumer<UserDataProvider>(
      builder: (context, userProvider, child) {
        final userData = userProvider.userData;
        final personalInfo =
            userData?['personalInfo'] as Map<String, dynamic>? ?? {};
        final userName = personalInfo['name'] ?? 'User';
        final hour = DateTime.now().hour;
        String greeting;

        if (hour < 12) {
          greeting = 'Good morning';
        } else if (hour < 17) {
          greeting = 'Good afternoon';
        } else {
          greeting = 'Good evening';
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$greeting, $userName', style: AppTheme.heading1),
            const SizedBox(height: AppTheme.spacingXS),
            Text(
              'Here\'s your financial overview',
              style: AppTheme.bodyMedium.copyWith(color: AppTheme.textMedium),
            ),
          ],
        );
      },
    );
  }

  Widget _buildNewPlaceholderCard() {
    return GlassmorphismContainer(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Consumer<UserDataProvider>(
        builder: (context, userProvider, _) {
          final insights = userProvider.getFinancialInsights();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppTheme.accentGradient,
                      boxShadow: AppTheme.softShadow,
                    ),
                    child: const Icon(Icons.insights, color: Colors.white),
                  ),
                  const SizedBox(width: AppTheme.spacingM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome to FinSight', style: AppTheme.heading2),
                        const SizedBox(height: 4),
                        Text(
                          userProvider.getPersonalizedGreeting(),
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (insights.isNotEmpty) ...[
                const SizedBox(height: AppTheme.spacingM),
                Wrap(
                  spacing: AppTheme.spacingS,
                  runSpacing: AppTheme.spacingS,
                  children: insights
                      .take(3)
                      .map((tip) => _insightChip(tip))
                      .toList(),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _insightChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingM,
        vertical: AppTheme.spacingS,
      ),
      decoration: BoxDecoration(
        color: AppTheme.cardLightGray,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
      ),
      child: Text(text, style: AppTheme.bodySmall),
    );
  }

  Widget _buildKpiGrid() {
    return Consumer<DashboardProvider>(
      builder: (context, dash, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.space_dashboard, color: AppTheme.primaryNavy),
                const SizedBox(width: AppTheme.spacingS),
                Text('Your Overview', style: AppTheme.heading2),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 680;
                final items = <Widget>[
                  _KpiCard(
                    title: 'Net Worth',
                    value: _formatINR(dash.netWorth),
                    icon: Icons.account_balance_wallet,
                    color: AppTheme.primaryNavy,
                  ),
                  _KpiCard(
                    title: 'Income (mo)',
                    value: _formatINR(dash.monthlyIncome),
                    icon: Icons.trending_up,
                    color: AppTheme.accentSkyBlue,
                  ),
                  _KpiCard(
                    title: 'Expenses (mo)',
                    value: _formatINR(dash.monthlyExpenses),
                    icon: Icons.trending_down,
                    color: AppTheme.errorRedCoral,
                  ),
                  _KpiCard(
                    title: 'Savings (mo)',
                    value: _formatINR(dash.monthlySavings),
                    icon: Icons.savings,
                    color: AppTheme.secondaryEmerald,
                  ),
                ];

                if (isWide) {
                  return Row(
                    children: [
                      for (final w in items)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              right: AppTheme.spacingM,
                            ),
                            child: w,
                          ),
                        ),
                    ],
                  );
                }

                return Column(
                  children: [
                    for (final w in items)
                      Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppTheme.spacingM,
                        ),
                        child: w,
                      ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }

  String _formatINR(double amount) {
    if (amount >= 1e7) {
      return '₹${(amount / 1e7).toStringAsFixed(2)} Cr';
    } else if (amount >= 1e5) {
      return '₹${(amount / 1e5).toStringAsFixed(2)} L';
    } else if (amount >= 1e3) {
      return '₹${(amount / 1e3).toStringAsFixed(1)}k';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }

  Widget _buildSpendingOverview() {
    return Consumer<DashboardProvider>(
      builder: (context, dash, _) {
        final byCat = dash.spendingByCategory;
        final total = byCat.fold<double>(
          0.0,
          (s, m) => s + (m['amount'] as num).toDouble(),
        );

        if (byCat.isEmpty || total == 0) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.pie_chart_outline, color: AppTheme.accentSkyBlue),
                const SizedBox(width: AppTheme.spacingS),
                Text('Spending Overview', style: AppTheme.heading2),
              ],
            ),
            const SizedBox(height: AppTheme.spacingM),
            PremiumCard(
              useGlassmorphism: false,
              child: Column(
                children: byCat.map((e) {
                  final amount = (e['amount'] as num).toDouble();
                  final pct = (amount / total).clamp(0.0, 1.0);
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTheme.spacingS,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                e['category'] as String,
                                style: AppTheme.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppTheme.borderRadiusSmall,
                                ),
                                child: Stack(
                                  children: [
                                    Container(
                                      height: 8,
                                      color: AppTheme.cardLightGray,
                                    ),
                                    Container(
                                      height: 8,
                                      width:
                                          MediaQuery.of(context).size.width *
                                          pct,
                                      decoration: const BoxDecoration(
                                        gradient: AppTheme.accentGradient,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppTheme.spacingM),
                        Text(_formatINR(amount), style: AppTheme.bodyMedium),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quick Actions', style: AppTheme.heading2),
        const SizedBox(height: AppTheme.spacingM),
        Row(
          children: [
            Expanded(
              child: _buildActionCard(
                icon: Icons.add_circle_outline,
                title: 'Add Investment',
                color: AppTheme.accentSkyBlue,
                onTap: () {
                  final activityProvider = Provider.of<UserActivityProvider>(
                    context,
                    listen: false,
                  );
                  activityProvider.trackActivity(
                    'Add Investment',
                    'Opened investment addition tool',
                  );

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MainScreen(initialTab: 1),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),
            Expanded(
              child: _buildActionCard(
                icon: Icons.school_outlined,
                title: 'Learn',
                color: AppTheme.secondaryEmerald,
                onTap: () {
                  final activityProvider = Provider.of<UserActivityProvider>(
                    context,
                    listen: false,
                  );
                  activityProvider.trackActivity(
                    'Learn Hub',
                    'Navigated to Learn Hub from quick action',
                  );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MainScreen(initialTab: 2),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: AppTheme.spacingM),
            Expanded(
              child: _buildActionCard(
                icon: Icons.smart_toy_outlined,
                title: 'Ask AI',
                color: AppTheme.primaryNavy,
                onTap: () {
                  final activityProvider = Provider.of<UserActivityProvider>(
                    context,
                    listen: false,
                  );
                  activityProvider.trackActivity(
                    'Ask AI',
                    'Opened AI chat interface',
                  );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MainScreen(initialTab: 3),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Removed deprecated Send Money dialog; quick action now routes directly to Learn Hub.

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return PremiumCard(
      useGlassmorphism: true,
      onTap: onTap,
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingM),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.12),
                  color.withValues(alpha: 0.22),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: AppTheme.spacingS),
          Text(
            title,
            style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Consumer<UserActivityProvider>(
      builder: (context, activityProvider, child) {
        // Don't show for new users
        if (activityProvider.isNewUser) {
          return const SizedBox.shrink();
        }

        final recentActivities = activityProvider.recentActivities;

        // Don't show if no recent activities
        if (recentActivities.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Recent Activity', style: AppTheme.heading2),
            const SizedBox(height: AppTheme.spacingM),
            PremiumCard(
              child: Column(
                children: recentActivities.map((activity) {
                  return Column(
                    children: [
                      _buildActivityItem(
                        icon: _getActivityIcon(activity.action),
                        title: activity.action,
                        subtitle: activity.description,
                        time: activity.timeAgo,
                        color: _getActivityColor(activity.action),
                      ),
                      if (activity != recentActivities.last) const Divider(),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }

  IconData _getActivityIcon(String action) {
    switch (action.toLowerCase()) {
      case 'dashboard':
        return Icons.dashboard;
      case 'add investment':
        return Icons.add_circle_outline;
      case 'send money': // legacy
        return Icons.school_outlined;
      case 'ask ai':
        return Icons.smart_toy_outlined;
      case 'predictive':
        return Icons.trending_up;
      case 'learn hub':
        return Icons.school;
      case 'planning':
        return Icons.calculate;
      case 'reports':
        return Icons.analytics;
      case 'settings':
        return Icons.settings;
      case 'profile':
        return Icons.person;
      default:
        return Icons.info;
    }
  }

  Color _getActivityColor(String action) {
    switch (action.toLowerCase()) {
      case 'dashboard':
        return AppTheme.primaryNavy;
      case 'add investment':
        return AppTheme.accentSkyBlue;
      case 'send money': // legacy
        return AppTheme.secondaryEmerald;
      case 'ask ai':
        return AppTheme.primaryNavy;
      case 'predictive':
        return AppTheme.accentSkyBlue;
      case 'learn hub':
        return AppTheme.secondaryEmerald;
      case 'planning':
        return AppTheme.primaryNavy;
      case 'reports':
        return AppTheme.secondaryEmerald;
      case 'settings':
        return AppTheme.primaryNavy;
      case 'profile':
        return AppTheme.accentSkyBlue;
      default:
        return AppTheme.textMedium;
    }
  }

  Widget _buildActivityItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingS),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingS),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusSmall),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTheme.caption.copyWith(color: AppTheme.textMedium),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: AppTheme.caption.copyWith(color: AppTheme.textMedium),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return PremiumCard(
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
              gradient: LinearGradient(
                colors: [
                  color.withValues(alpha: 0.12),
                  color.withValues(alpha: 0.22),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: AppTheme.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.caption),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: AppTheme.heading2.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
