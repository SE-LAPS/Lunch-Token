import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/admin_service.dart';
import '../../utils/constants.dart';
import 'admin_users_screen.dart';
import 'admin_tokens_screen.dart';
import 'attendance_tracking_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminService>(context, listen: false).refreshData();
      // Auto-generate sample data if dashboard is empty
      _autoGenerateSampleDataIfNeeded();
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Prevent back navigation from admin dashboard
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false, // Remove back button
        title: const Text(
          'AI-Powered Admin Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics, color: AppColors.primary),
            onPressed: () => _showAIInsightsDialog(),
            tooltip: 'AI Insights',
          ),
          IconButton(
            icon: const Icon(Icons.data_usage, color: AppColors.secondary),
            onPressed: () => _showSampleDataDialog(),
            tooltip: 'Sample Data',
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.textPrimary),
            onPressed: () {
              Provider.of<AdminService>(context, listen: false).refreshData();
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
            onSelected: (value) {
              if (value == 'logout') {
                _handleLogout();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: AppColors.error),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Consumer<AdminService>(
        builder: (context, adminService, _) {
          if (adminService.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading AI Analytics...'),
                ],
              ),
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final isTablet = constraints.maxWidth > 900;
              final isMobile = constraints.maxWidth < 600;

              if (isTablet) {
                return _buildTabletLayout(adminService);
              } else {
                return _buildMobileLayout(adminService, isMobile);
              }
            },
          );
        },
      ),
    ),
    );
  }

  Widget _buildTabletLayout(AdminService adminService) {
    return Row(
      children: [
        // Sidebar
        Container(
          width: 280,
          color: AppColors.surface,
          child: _buildSidebar(),
        ),
        // Main content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _buildMainContent(adminService, false),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileLayout(AdminService adminService, bool isMobile) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      child: Column(
        children: [
          _buildQuickActions(isMobile),
          const SizedBox(height: 20),
          _buildMainContent(adminService, isMobile),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.primary,
                child: Icon(
                  Icons.smart_toy,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'AI Administrator',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'admin@gmail.com',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const Divider(),
        Expanded(
          child: ListView(
            children: [
              _buildSidebarItem(Icons.dashboard, 'Dashboard', true),
              _buildSidebarItem(Icons.people, 'Users', false, onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
                );
              }),
              _buildSidebarItem(Icons.token, 'Token Management', false, onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AdminTokensScreen()),
                );
              }),
              _buildSidebarItem(Icons.analytics, 'AI Analytics', false, onTap: () {
                _showAIInsightsDialog();
              }),
              _buildSidebarItem(Icons.schedule, 'Attendance Track', false, onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AttendanceTrackingScreen()),
                );
              }),
              _buildSidebarItem(Icons.trending_up, 'Monthly Trends', false),
              _buildSidebarItem(Icons.discount, 'Discount Analytics', false),
              _buildSidebarItem(Icons.settings, 'Settings', false),
            ],
          ),
        ),
        const Divider(),
        _buildSidebarItem(Icons.logout, 'Logout', false, onTap: _handleLogout),
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSidebarItem(IconData icon, String title, bool isActive, {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? AppColors.primary : AppColors.textSecondary,
      ),
      title: Text(
        title,
        style: TextStyle(
          color: isActive ? AppColors.primary : AppColors.textSecondary,
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isActive,
      selectedTileColor: AppColors.primary.withOpacity(0.1),
      onTap: onTap,
    );
  }

  Widget _buildQuickActions(bool isMobile) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.flash_on, color: AppColors.warning, size: 20),
                SizedBox(width: 8),
                Text(
                  'AI-Powered Quick Actions',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 12 : 16),
            Row(
              children: [
                Expanded(
                  child: _buildQuickActionButton(
                    icon: Icons.people,
                    label: 'Manage Users',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
                      );
                    },
                    isMobile: isMobile,
                  ),
                ),
                SizedBox(width: isMobile ? 8 : 12),
                Expanded(
                  child: _buildQuickActionButton(
                    icon: Icons.token,
                    label: 'View Tokens',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AdminTokensScreen()),
                      );
                    },
                    isMobile: isMobile,
                  ),
                ),
                SizedBox(width: isMobile ? 8 : 12),
                Expanded(
                  child: _buildQuickActionButton(
                    icon: Icons.schedule,
                    label: 'Attendance Track',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const AttendanceTrackingScreen()),
                      );
                    },
                    isMobile: isMobile,
                  ),
                ),
                SizedBox(width: isMobile ? 8 : 12),
                Expanded(
                  child: _buildQuickActionButton(
                    icon: Icons.analytics,
                    label: 'AI Insights',
                    onTap: () => _showAIInsightsDialog(),
                    isMobile: isMobile,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required bool isMobile,
  }) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary.withOpacity(0.1),
        foregroundColor: AppColors.primary,
        elevation: 0,
        padding: EdgeInsets.symmetric(
          vertical: isMobile ? 12 : 16,
          horizontal: isMobile ? 8 : 12,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: isMobile ? 24 : 28),
          SizedBox(height: isMobile ? 4 : 8),
          Text(
            label,
            style: TextStyle(
              fontSize: isMobile ? 12 : 14,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(AdminService adminService, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildAIInsightsHeader(adminService, isMobile),
        SizedBox(height: isMobile ? 16 : 24),
        _buildStatsCards(adminService, isMobile),
        SizedBox(height: isMobile ? 16 : 24),
        _buildMonthlyComparisonCard(adminService, isMobile),
        SizedBox(height: isMobile ? 16 : 24),
        _buildChartsSection(adminService, isMobile),
        SizedBox(height: isMobile ? 16 : 24),
        _buildDiscountAnalyticsCard(adminService, isMobile),
        SizedBox(height: isMobile ? 16 : 24),
        _buildRecentActivity(adminService, isMobile),
      ],
    );
  }

  Widget _buildAIInsightsHeader(AdminService adminService, bool isMobile) {
    final aiInsights = adminService.aiInsights;
    final predictions = aiInsights['predictions'] ?? {};
    
    return Card(
      color: AppColors.primary.withOpacity(0.1),
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.smart_toy, color: AppColors.primary, size: 24),
                SizedBox(width: 8),
                Text(
                  'AI Analytics Overview',
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (predictions.isNotEmpty) ...[
              Text(
                'Predicted tokens this month: ${predictions['currentMonth']?['projected'] ?? 'N/A'}',
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Growth trend: ${predictions['nextMonth']?['trend'] ?? 'Stable'}',
                style: TextStyle(
                  fontSize: isMobile ? 14 : 16,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyComparisonCard(AdminService adminService, bool isMobile) {
    final monthlyComparison = adminService.aiInsights['monthlyComparison'] ?? {};
    final currentMonth = monthlyComparison['currentMonth'] ?? {};
    final previousMonth = monthlyComparison['previousMonth'] ?? {};
    final growth = monthlyComparison['growth'] ?? {};
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.compare_arrows, color: AppColors.secondary, size: 20),
                SizedBox(width: 8),
                Text(
                  'Monthly Comparison',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 12 : 16),
            Row(
              children: [
                Expanded(
                  child: _buildComparisonItem(
                    title: '${currentMonth['month'] ?? 'Current'} ${currentMonth['year'] ?? ''}',
                    tokens: currentMonth['tokens']?.toString() ?? '0',
                    revenue: '\$${currentMonth['revenue']?.toStringAsFixed(2) ?? '0.00'}',
                    color: AppColors.primary,
                    isMobile: isMobile,
                  ),
                ),
                SizedBox(width: isMobile ? 8 : 16),
                Expanded(
                  child: _buildComparisonItem(
                    title: '${previousMonth['month'] ?? 'Previous'} ${previousMonth['year'] ?? ''}',
                    tokens: previousMonth['tokens']?.toString() ?? '0',
                    revenue: '\$${previousMonth['revenue']?.toStringAsFixed(2) ?? '0.00'}',
                    color: AppColors.textSecondary,
                    isMobile: isMobile,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 12 : 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: (growth['isPositiveGrowth'] == true ? AppColors.success : AppColors.error).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    growth['isPositiveGrowth'] == true ? Icons.trending_up : Icons.trending_down,
                    color: growth['isPositiveGrowth'] == true ? AppColors.success : AppColors.error,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Growth: ${growth['tokenGrowthRate']?.toStringAsFixed(1) ?? '0.0'}% (${growth['trend'] ?? 'Stable'})',
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.w600,
                      color: growth['isPositiveGrowth'] == true ? AppColors.success : AppColors.error,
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

  Widget _buildComparisonItem({
    required String title,
    required String tokens,
    required String revenue,
    required Color color,
    required bool isMobile,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 12),
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isMobile ? 12 : 14,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: isMobile ? 4 : 8),
          Text(
            tokens,
            style: TextStyle(
              fontSize: isMobile ? 18 : 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          Text(
            'tokens',
            style: TextStyle(
              fontSize: isMobile ? 10 : 12,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: isMobile ? 4 : 8),
          Text(
            revenue,
            style: TextStyle(
              fontSize: isMobile ? 14 : 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountAnalyticsCard(AdminService adminService, bool isMobile) {
    final discountAnalytics = adminService.aiInsights['discountAnalytics'] ?? {};
    final currentMonth = discountAnalytics['currentMonth'] ?? {};
    final financial = discountAnalytics['financial'] ?? {};
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.discount, color: AppColors.warning, size: 20),
                SizedBox(width: 8),
                Text(
                  'Early Bird Discount Analytics',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 12 : 16),
            Row(
              children: [
                Expanded(
                  child: _buildDiscountMetric(
                    title: 'Early Bird Used',
                    value: '${currentMonth['earlyBirdTokens'] ?? 0}/20',
                    color: AppColors.warning,
                    isMobile: isMobile,
                  ),
                ),
                SizedBox(width: isMobile ? 8 : 16),
                Expanded(
                  child: _buildDiscountMetric(
                    title: 'Remaining',
                    value: '${currentMonth['remainingEarlyBird'] ?? 20}',
                    color: AppColors.success,
                    isMobile: isMobile,
                  ),
                ),
                SizedBox(width: isMobile ? 8 : 16),
                Expanded(
                  child: _buildDiscountMetric(
                    title: 'Total Discount',
                    value: '\$${financial['totalDiscount']?.toStringAsFixed(2) ?? '0.00'}',
                    color: AppColors.primary,
                    isMobile: isMobile,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountMetric({
    required String title,
    required String value,
    required Color color,
    required bool isMobile,
  }) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 8 : 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: isMobile ? 16 : 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: isMobile ? 2 : 4),
          Text(
            title,
            style: TextStyle(
              fontSize: isMobile ? 10 : 12,
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(AdminService adminService, bool isMobile) {
    final stats = adminService.appStats;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        // Determine layout based on screen width
        final isVerySmall = constraints.maxWidth < 400;
        final crossAxisCount = isVerySmall ? 1 : (isMobile ? 2 : 4);
        final aspectRatio = isVerySmall ? 3.0 : (isMobile ? 2.0 : 1.5);
        
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          childAspectRatio: aspectRatio,
          crossAxisSpacing: isMobile ? 8 : 16,
          mainAxisSpacing: isMobile ? 8 : 16,
      children: [
        _buildStatCard(
          title: 'Total Users',
          value: stats['totalUsers']?.toString() ?? '0',
          icon: Icons.people,
          color: AppColors.primary,
          isMobile: isMobile,
          subtitle: 'Retention: ${stats['userRetentionRate']?.toStringAsFixed(1) ?? '0'}%',
        ),
        _buildStatCard(
          title: 'Total Tokens',
          value: stats['totalTokens']?.toString() ?? '0',
          icon: Icons.token,
          color: AppColors.secondary,
          isMobile: isMobile,
          subtitle: 'Avg: \$${stats['avgTokenPrice']?.toStringAsFixed(2) ?? '0.00'}',
        ),
        _buildStatCard(
          title: 'Active Tokens',
          value: stats['activeTokens']?.toString() ?? '0',
          icon: Icons.check_circle,
          color: AppColors.success,
          isMobile: isMobile,
          subtitle: 'This month: ${stats['monthlyTokens'] ?? 0}',
        ),
        _buildStatCard(
          title: 'Revenue',
          value: '\$${stats['totalRevenue']?.toStringAsFixed(0) ?? '0'}',
          icon: Icons.attach_money,
          color: AppColors.warning,
          isMobile: isMobile,
          subtitle: 'Discount: ${stats['discountRate']?.toStringAsFixed(1) ?? '0'}%',
        ),
      ],
    );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool isMobile,
    String? subtitle,
  }) {
    return Card(
      elevation: 2,
      child: Container(
        padding: EdgeInsets.all(isMobile ? 8 : 16),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isVerySmall = constraints.maxWidth < 120;
            
            return Column(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Icon(
                    icon,
                    size: isVerySmall ? 20 : (isMobile ? 24 : 32),
                    color: color,
                  ),
                ),
                SizedBox(height: isVerySmall ? 4 : (isMobile ? 6 : 8)),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontSize: isVerySmall ? 14 : (isMobile ? 16 : 20),
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                SizedBox(height: isVerySmall ? 2 : (isMobile ? 4 : 6)),
                Flexible(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: isVerySmall ? 9 : (isMobile ? 10 : 12),
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (subtitle != null && !isVerySmall) ...[
                  SizedBox(height: isMobile ? 2 : 4),
                  Flexible(
                    child: Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: isMobile ? 8 : 10,
                        color: color,
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildChartsSection(AdminService adminService, bool isMobile) {
    if (isMobile) {
      // Stack charts vertically on mobile for better readability
      return Column(
        children: [
          _buildEnhancedTokenChart(adminService, isMobile),
          SizedBox(height: 16),
          _buildTokenStatusChart(adminService, isMobile),
        ],
      );
    } else {
      // Side-by-side layout for larger screens
      return Row(
        children: [
          Expanded(
            flex: 2,
            child: _buildEnhancedTokenChart(adminService, isMobile),
          ),
          SizedBox(width: 16),
          Expanded(
            child: _buildTokenStatusChart(adminService, isMobile),
          ),
        ],
      );
    }
  }

  Widget _buildEnhancedTokenChart(AdminService adminService, bool isMobile) {
    final enhancedStats = adminService.getEnhancedDailyTokenStats(7);
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart, color: AppColors.primary, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isMobile ? 'Token Sales (7 Days)' : 'Enhanced Token Sales (7 Days)',
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 16 : 20),
            SizedBox(
              height: isMobile ? 150 : 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final keys = enhancedStats.keys.toList();
                          if (value.toInt() < keys.length) {
                            return Text(
                              keys[value.toInt()],
                              style: TextStyle(
                                fontSize: isMobile ? 10 : 12,
                                color: AppColors.textSecondary,
                              ),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    // Tokens line
                    LineChartBarData(
                      spots: enhancedStats.entries
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) => FlSpot(
                                entry.key.toDouble(),
                                entry.value.value['tokens']?.toDouble() ?? 0.0,
                              ))
                          .toList(),
                      isCurved: true,
                      color: AppColors.primary,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.primary.withOpacity(0.1),
                      ),
                    ),
                    // Discounted tokens line
                    LineChartBarData(
                      spots: enhancedStats.entries
                          .toList()
                          .asMap()
                          .entries
                          .map((entry) => FlSpot(
                                entry.key.toDouble(),
                                entry.value.value['discounted']?.toDouble() ?? 0.0,
                              ))
                          .toList(),
                      isCurved: true,
                      color: AppColors.warning,
                      barWidth: 2,
                      dotData: const FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildChartLegend('Total Tokens', AppColors.primary),
                _buildChartLegend('Discounted', AppColors.warning),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartLegend(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTokenStatusChart(AdminService adminService, bool isMobile) {
    final statusData = adminService.getTokenStatusDistribution();
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Token Status',
              style: TextStyle(
                fontSize: isMobile ? 16 : 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: isMobile ? 16 : 20),
            SizedBox(
              height: isMobile ? 150 : 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: statusData['Active']?.toDouble() ?? 0,
                      title: 'Active\n${statusData['Active'] ?? 0}',
                      color: AppColors.success,
                      titleStyle: TextStyle(
                        fontSize: isMobile ? 10 : 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    PieChartSectionData(
                      value: statusData['Used']?.toDouble() ?? 0,
                      title: 'Used\n${statusData['Used'] ?? 0}',
                      color: AppColors.primary,
                      titleStyle: TextStyle(
                        fontSize: isMobile ? 10 : 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    PieChartSectionData(
                      value: statusData['Expired']?.toDouble() ?? 0,
                      title: 'Expired\n${statusData['Expired'] ?? 0}',
                      color: AppColors.error,
                      titleStyle: TextStyle(
                        fontSize: isMobile ? 10 : 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ],
                  sectionsSpace: 2,
                  centerSpaceRadius: isMobile ? 30 : 40,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(AdminService adminService, bool isMobile) {
    final recentUsers = adminService.allUsers.take(5).toList();
    
    return Card(
      child: Padding(
        padding: EdgeInsets.all(isMobile ? 12 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Users',
                  style: TextStyle(
                    fontSize: isMobile ? 16 : 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
                    );
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentUsers.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final user = recentUsers[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    user.name,
                    style: TextStyle(
                      fontSize: isMobile ? 14 : 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    user.email,
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  trailing: Text(
                    'Balance: ${user.tokenBalance}',
                    style: TextStyle(
                      fontSize: isMobile ? 12 : 14,
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAIInsightsDialog() {
    final adminService = Provider.of<AdminService>(context, listen: false);
    final visualizationData = adminService.aiInsights['visualizationData'] ?? {};
    final monthlyComparison = adminService.aiInsights['monthlyComparison'] ?? {};
    final discountAnalytics = adminService.aiInsights['discountAnalytics'] ?? {};
    final predictions = adminService.aiInsights['predictions'] ?? {};
    
    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.95,
          height: MediaQuery.of(context).size.height * 0.9,
          padding: const EdgeInsets.all(20),
          child: DefaultTabController(
            length: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.insights, color: AppColors.primary, size: 28),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'AI Analytics Dashboard',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TabBar(
                  labelColor: AppColors.primary,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.primary,
                  isScrollable: true,
                  tabs: const [
                    Tab(icon: Icon(Icons.trending_up), text: 'Trends'),
                    Tab(icon: Icon(Icons.pie_chart), text: 'Distribution'),
                    Tab(icon: Icon(Icons.schedule), text: 'Time Analysis'),
                    Tab(icon: Icon(Icons.analytics), text: 'Predictions'),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildTrendsVisualization(visualizationData, monthlyComparison),
                      _buildDistributionVisualization(visualizationData),
                      _buildTimeAnalysisVisualization(visualizationData),
                      _buildPredictionsVisualization(predictions, discountAnalytics),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrendsVisualization(Map<String, dynamic> data, Map<String, dynamic> comparison) {
    final monthlyTrend = data['monthlyTrend'] as Map<String, dynamic>? ?? {};
    final last30Days = data['last30Days'] as Map<String, dynamic>? ?? {};
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Monthly Trend Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.show_chart, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        '6-Month Token Sales Trend',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: monthlyTrend.isEmpty ? 
                      const Center(child: Text('No data available')) :
                      LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: AppColors.textSecondary.withOpacity(0.2),
                              strokeWidth: 1,
                            ),
                            getDrawingVerticalLine: (value) => FlLine(
                              color: AppColors.textSecondary.withOpacity(0.2),
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ),
                            ),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final entries = monthlyTrend.entries.toList();
                                  if (value.toInt() < entries.length) {
                                    final data = entries[value.toInt()].value as Map<String, dynamic>;
                                    return Text(
                                      data['month'] ?? '',
                                      style: const TextStyle(fontSize: 10),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            // Tokens line
                            LineChartBarData(
                              spots: monthlyTrend.entries.toList().asMap().entries.map((entry) {
                                final data = entry.value.value as Map<String, dynamic>;
                                return FlSpot(entry.key.toDouble(), (data['tokens'] ?? 0).toDouble());
                              }).toList(),
                              isCurved: true,
                              color: AppColors.primary,
                              barWidth: 3,
                              dotData: const FlDotData(show: true),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.primary.withOpacity(0.1),
                              ),
                            ),
                            // Revenue line
                            LineChartBarData(
                              spots: monthlyTrend.entries.toList().asMap().entries.map((entry) {
                                final data = entry.value.value as Map<String, dynamic>;
                                return FlSpot(entry.key.toDouble(), (data['revenue'] ?? 0.0) / 10); // Scale down for display
                              }).toList(),
                              isCurved: true,
                              color: AppColors.success,
                              barWidth: 2,
                              dotData: const FlDotData(show: true),
                            ),
                          ],
                        ),
                      ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildChartLegend('Tokens Sold', AppColors.primary),
                      _buildChartLegend('Revenue/10', AppColors.success),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // 30-Day Detail Chart
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.timeline, color: AppColors.secondary, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Last 30 Days Detailed View',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    child: last30Days.isEmpty ?
                      const Center(child: Text('No recent data available')) :
                      BarChart(
                        BarChartData(
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            ),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 5,
                                getTitlesWidget: (value, meta) {
                                  final entries = last30Days.entries.toList();
                                  if (value.toInt() < entries.length && value.toInt() % 5 == 0) {
                                    return Text(
                                      entries[value.toInt()].key,
                                      style: const TextStyle(fontSize: 8),
                                    );
                                  }
                                  return const Text('');
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: last30Days.entries.toList().asMap().entries.map((entry) {
                            final data = entry.value.value as Map<String, dynamic>;
                            return BarChartGroupData(
                              x: entry.key,
                              barRods: [
                                BarChartRodData(
                                  toY: (data['tokens'] ?? 0).toDouble(),
                                  color: AppColors.primary,
                                  width: 4,
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionVisualization(Map<String, dynamic> data) {
    final statusDistribution = data['statusDistribution'] as Map<String, int>? ?? {};
    final discountEffectiveness = data['discountEffectiveness'] as Map<String, dynamic>? ?? {};
    
    return SingleChildScrollView(
      child: Column(
        children: [
          // Token Status Distribution
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.pie_chart, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Token Status Distribution',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 250,
                    child: statusDistribution.isEmpty ?
                      const Center(child: Text('No status data available')) :
                      PieChart(
                        PieChartData(
                          sections: statusDistribution.entries.map((entry) {
                            Color color;
                            switch (entry.key.toLowerCase()) {
                              case 'active':
                                color = AppColors.success;
                                break;
                              case 'used':
                                color = AppColors.primary;
                                break;
                              case 'expired':
                                color = AppColors.error;
                                break;
                              default:
                                color = AppColors.textSecondary;
                            }
                            
                            return PieChartSectionData(
                              value: entry.value.toDouble(),
                              title: '${entry.key}\n${entry.value}',
                              color: color,
                              titleStyle: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              radius: 100,
                            );
                          }).toList(),
                          sectionsSpace: 2,
                          centerSpaceRadius: 40,
                        ),
                      ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // Discount Effectiveness
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.local_offer, color: AppColors.warning, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Discount Impact Analysis',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildMetricCard(
                          'Discounted Tokens',
                          '${discountEffectiveness['totalDiscounted'] ?? 0}',
                          AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMetricCard(
                          'Total Savings',
                          '\$${(discountEffectiveness['totalSavings'] ?? 0.0).toStringAsFixed(2)}',
                          AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildMetricCard(
                          'Avg Discount',
                          '\$${(discountEffectiveness['avgDiscount'] ?? 0.0).toStringAsFixed(2)}',
                          AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeAnalysisVisualization(Map<String, dynamic> data) {
    final hourlyDistribution = data['hourlyDistribution'] as Map<int, int>? ?? {};
    
    return SingleChildScrollView(
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.access_time, color: AppColors.secondary, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'Hourly Purchase Patterns',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 300,
                    child: hourlyDistribution.isEmpty ?
                      const Center(child: Text('No hourly data available')) :
                      BarChart(
                        BarChartData(
                          gridData: FlGridData(
                            show: true,
                            getDrawingHorizontalLine: (value) => FlLine(
                              color: AppColors.textSecondary.withOpacity(0.2),
                              strokeWidth: 1,
                            ),
                          ),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 30,
                                getTitlesWidget: (value, meta) => Text(
                                  value.toInt().toString(),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              ),
                            ),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                interval: 2,
                                getTitlesWidget: (value, meta) => Text(
                                  '${value.toInt()}:00',
                                  style: const TextStyle(fontSize: 9),
                                ),
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups: hourlyDistribution.entries.map((entry) {
                            final isLunchTime = entry.key >= 11 && entry.key <= 13;
                            return BarChartGroupData(
                              x: entry.key,
                              barRods: [
                                BarChartRodData(
                                  toY: entry.value.toDouble(),
                                  color: isLunchTime ? AppColors.warning : AppColors.primary,
                                  width: 8,
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildChartLegend('Regular Hours', AppColors.primary),
                      const SizedBox(width: 16),
                      _buildChartLegend('Lunch Peak (11-13)', AppColors.warning),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionsVisualization(Map<String, dynamic> predictions, Map<String, dynamic> discountAnalytics) {
    final currentMonth = predictions['currentMonth'] ?? {};
    final nextMonth = predictions['nextMonth'] ?? {};
    final growth = predictions['growth'] ?? {};
    final recommendations = predictions['recommendations'] as List? ?? [];
    
    return SingleChildScrollView(
      child: Column(
        children: [
          // Predictions Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.psychology, color: AppColors.primary, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'AI Predictions',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _buildPredictionCard(
                          'This Month',
                          '${currentMonth['projected'] ?? 'N/A'}',
                          'Projected tokens',
                          AppColors.primary,
                          confidence: currentMonth['confidence']?.toDouble(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPredictionCard(
                          'Next Month',
                          '${nextMonth['predicted'] ?? 'N/A'}',
                          'Predicted tokens',
                          AppColors.secondary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildPredictionCard(
                          'Growth Rate',
                          '${growth['userGrowthRate']?.toStringAsFixed(1) ?? '0.0'}%',
                          'Monthly growth',
                          AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // AI Recommendations
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb, color: AppColors.warning, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'AI Recommendations',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ...recommendations.map((rec) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border(
                        left: BorderSide(
                          width: 4,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: AppColors.primary, size: 16),
                        const SizedBox(width: 8),
                        Expanded(child: Text(rec.toString())),
                      ],
                    ),
                  )),
                  if (recommendations.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle, color: AppColors.success, size: 16),
                          SizedBox(width: 8),
                          Text('Your system is performing optimally! ✨'),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionCard(String title, String value, String subtitle, Color color, {double? confidence}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          if (confidence != null) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: confidence,
              backgroundColor: color.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
            const SizedBox(height: 4),
            Text(
              'Confidence: ${(confidence * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                fontSize: 9,
                color: color,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showSampleDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.data_usage, color: AppColors.secondary),
            const SizedBox(width: 8),
            const Text('Sample Data Management'),
          ],
        ),
        content: const Text(
          'Generate sample data to test the AI analytics features. This will create realistic test data including users, tokens, and transactions.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _generateSampleData();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Generate Sample Data'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _clearSampleData();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Clear Data'),
          ),
        ],
      ),
    );
  }

  void _generateSampleData() async {
    final adminService = Provider.of<AdminService>(context, listen: false);
    
    try {
      // Show loading dialog
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text('Generating comprehensive sample data...'),
                const SizedBox(height: 8),
                Text(
                  'This will create realistic data to demonstrate all features',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }
      
      // Generate comprehensive sample data
      await adminService.generateSampleData();
      
      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
        
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Sample Data Generated Successfully! 🎉',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Dashboard now shows: 25 users, 220+ tokens, 6 months of analytics',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      
    } catch (e) {
      // Close loading dialog if open
      if (mounted) {
        Navigator.of(context).pop();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error generating sample data: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _clearSampleData() async {
    final adminService = Provider.of<AdminService>(context, listen: false);
    
    // Show confirmation dialog
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Sample Data'),
        content: const Text(
          'Are you sure you want to clear all sample data? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Clear Data'),
          ),
        ],
      ),
    );
    
    if (shouldClear == true) {
      try {
        await adminService.clearSampleData();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Sample data cleared successfully'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error clearing sample data: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }

  void _autoGenerateSampleDataIfNeeded() async {
    final adminService = Provider.of<AdminService>(context, listen: false);
    
    // Wait a bit for the service to initialize
    await Future.delayed(const Duration(milliseconds: 1500));
    
    // Check if we have meaningful data
    if (mounted && adminService.allTokens.isEmpty && adminService.allUsers.length <= 1) {
      debugPrint('🔄 Dashboard appears empty, auto-generating sample data...');
      _generateSampleData();
    }
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Provider.of<AdminService>(context, listen: false).logoutAdmin();
              Navigator.of(context).pushNamedAndRemoveUntil('/auth', (route) => false);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
} 