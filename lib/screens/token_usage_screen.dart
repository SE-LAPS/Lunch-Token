import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/token_service.dart';
import '../services/auth_service.dart';
import '../utils/constants.dart';

class TokenUsageScreen extends StatefulWidget {
  const TokenUsageScreen({Key? key}) : super(key: key);

  @override
  State<TokenUsageScreen> createState() => _TokenUsageScreenState();
}

class _TokenUsageScreenState extends State<TokenUsageScreen> {
  String selectedPeriod = 'Week';
  final List<String> periods = ['Week', 'Month', 'Year'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Token Usage',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.textPrimary),
            onSelected: (value) {
              setState(() {
                selectedPeriod = value;
              });
            },
            itemBuilder: (context) => periods.map((period) =>
              PopupMenuItem(
                value: period,
                child: Text(period),
              ),
            ).toList(),
          ),
        ],
      ),
      body: Consumer2<TokenService, AuthService>(
        builder: (context, tokenService, authService, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Overview cards
                _buildOverviewCards(tokenService),
                
                const SizedBox(height: 24),
                
                // Usage chart
                _buildUsageChart(tokenService),
                
                const SizedBox(height: 24),
                
                // Daily breakdown
                _buildDailyBreakdown(tokenService),
                
                const SizedBox(height: 24),
                
                // Weekly summary
                _buildWeeklySummary(tokenService),
                
                const SizedBox(height: 24),
                
                // Usage tips
                _buildUsageTips(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewCards(TokenService tokenService) {
    final todayUsage = tokenService.getTodayTokenCount();
    final weeklyUsage = _getWeeklyUsage(tokenService);
    final monthlyUsage = _getMonthlyUsage(tokenService);
    final averageDaily = _getAverageDaily(tokenService);

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Today',
            value: todayUsage.toString(),
            subtitle: 'tokens used',
            icon: Icons.today,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'This Week',
            value: weeklyUsage.toString(),
            subtitle: 'tokens used',
            icon: Icons.calendar_view_week,
            color: AppColors.secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildUsageChart(TokenService tokenService) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Usage Trend - $selectedPeriod',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  selectedPeriod,
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 1,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.textSecondary.withOpacity(0.1),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _getDateLabel(value.toInt()),
                          style: TextStyle(
                            color: AppColors.textSecondary.withOpacity(0.6),
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            color: AppColors.textSecondary.withOpacity(0.6),
                            fontSize: 10,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: 4,
                lineBarsData: [
                  LineChartBarData(
                    spots: _getChartData(tokenService),
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.primary,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withOpacity(0.1),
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

  Widget _buildDailyBreakdown(TokenService tokenService) {
    // Get dates when user actually obtained tokens
    final tokenDates = _getTokenActivityDates(tokenService);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Daily Breakdown',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          // Show message if no token activity
          if (tokenDates.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.textSecondary.withOpacity(0.2),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: AppColors.textSecondary.withOpacity(0.7),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'No token activity yet. Purchase your first token to see daily breakdown.',
                      style: TextStyle(
                        color: AppColors.textSecondary.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            // Show actual token activity days
            ...tokenDates.map((dateData) {
              final date = dateData['date'] as DateTime;
              final purchasedCount = dateData['purchased'] as int;
              final usedCount = dateData['used'] as int;
              final isToday = DateFormat('yyyy-MM-dd').format(date) == 
                             DateFormat('yyyy-MM-dd').format(DateTime.now());
            
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isToday ? AppColors.primary.withOpacity(0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isToday ? AppColors.primary.withOpacity(0.3) : 
                         AppColors.textSecondary.withOpacity(0.1),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          DateFormat('EEEE').format(date),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isToday ? AppColors.primary : AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          DateFormat('MMM d').format(date),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (purchasedCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '+$purchasedCount purchased',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.success,
                            ),
                          ),
                        ),
                      if (usedCount > 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$usedCount used',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.warning,
                            ),
                          ),
                        ),
                      if (purchasedCount == 0 && usedCount == 0)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.textSecondary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'No activity',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textSecondary.withOpacity(0.7),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildWeeklySummary(TokenService tokenService) {
    final weeklyUsage = _getWeeklyUsage(tokenService);
    final weeklyLimit = TokenLimits.dailyLimit * 7;
    final usagePercentage = (weeklyUsage / weeklyLimit) * 100;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Usage Progress',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary.withOpacity(0.8),
                ),
              ),
              Text(
                '${usagePercentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: usagePercentage / 100,
              backgroundColor: AppColors.textSecondary.withOpacity(0.1),
              valueColor: AlwaysStoppedAnimation<Color>(_getProgressColor(usagePercentage)),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '$weeklyUsage of $weeklyLimit tokens used this week',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary.withOpacity(0.7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageTips() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.secondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.secondary.withOpacity(0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: AppColors.secondary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Usage Tips',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _TipItem(text: 'Plan your meals in advance to optimize token usage'),
          _TipItem(text: 'Check the daily limit to avoid running out of tokens'),
          _TipItem(text: 'Consider purchasing tokens early in the day'),
        ],
      ),
    );
  }

  // Helper methods
  List<FlSpot> _getChartData(TokenService tokenService) {
    // Generate sample data for the last 7 days
    return List.generate(7, (index) {
      final date = DateTime.now().subtract(Duration(days: 6 - index));
      final usage = _getDayUsage(tokenService, date);
      return FlSpot(index.toDouble(), usage.toDouble());
    });
  }

  String _getDateLabel(int index) {
    final date = DateTime.now().subtract(Duration(days: 6 - index));
    return DateFormat('MM/dd').format(date);
  }

  int _getDayUsage(TokenService tokenService, DateTime date) {
    // Sample logic - in real app, you'd get actual usage data
    if (DateFormat('yyyy-MM-dd').format(date) == 
        DateFormat('yyyy-MM-dd').format(DateTime.now())) {
      return tokenService.getTodayTokenCount();
    }
    // Sample data for other days
    return (date.weekday % 3); // 0-2 tokens per day
  }

  int _getWeeklyUsage(TokenService tokenService) {
    int total = 0;
    for (int i = 0; i < 7; i++) {
      final date = DateTime.now().subtract(Duration(days: i));
      total += _getDayUsage(tokenService, date);
    }
    return total;
  }

  int _getMonthlyUsage(TokenService tokenService) {
    int total = 0;
    for (int i = 0; i < 30; i++) {
      final date = DateTime.now().subtract(Duration(days: i));
      total += _getDayUsage(tokenService, date);
    }
    return total;
  }

  double _getAverageDaily(TokenService tokenService) {
    return _getWeeklyUsage(tokenService) / 7.0;
  }

  Color _getUsageColor(int usage) {
    if (usage == 0) return AppColors.textSecondary;
    if (usage == 1) return AppColors.secondary;
    if (usage == 2) return AppColors.primary;
    return AppColors.error;
  }

  Color _getProgressColor(double percentage) {
    if (percentage < 50) return AppColors.secondary;
    if (percentage < 80) return AppColors.primary;
    return AppColors.error;
  }

  /// Get dates when user actually had token activity (purchased or used tokens)
  List<Map<String, dynamic>> _getTokenActivityDates(TokenService tokenService) {
    final Map<String, Map<String, int>> activityByDate = {};
    
    // Group tokens by purchase date
    for (final token in tokenService.tokens) {
      final purchaseDate = DateTime(
        token.purchaseDate.year,
        token.purchaseDate.month,
        token.purchaseDate.day,
      );
      final dateKey = DateFormat('yyyy-MM-dd').format(purchaseDate);
      
      if (!activityByDate.containsKey(dateKey)) {
        activityByDate[dateKey] = {'purchased': 0, 'used': 0};
      }
      
      // Count purchased tokens
      activityByDate[dateKey]!['purchased'] = 
          (activityByDate[dateKey]!['purchased'] ?? 0) + 1;
      
      // Count used tokens (if used on different day than purchased)
      if (token.usedAt != null) {
        final usedDate = DateTime(
          token.usedAt!.year,
          token.usedAt!.month,
          token.usedAt!.day,
        );
        final usedDateKey = DateFormat('yyyy-MM-dd').format(usedDate);
        
        if (!activityByDate.containsKey(usedDateKey)) {
          activityByDate[usedDateKey] = {'purchased': 0, 'used': 0};
        }
        
        activityByDate[usedDateKey]!['used'] = 
            (activityByDate[usedDateKey]!['used'] ?? 0) + 1;
      }
    }
    
    // Convert to list and sort by date (most recent first)
    final List<Map<String, dynamic>> result = [];
    final sortedKeys = activityByDate.keys.toList()
      ..sort((a, b) => b.compareTo(a)); // Recent first
    
    for (final dateKey in sortedKeys) {
      final date = DateFormat('yyyy-MM-dd').parse(dateKey);
      final activity = activityByDate[dateKey]!;
      
      result.add({
        'date': date,
        'purchased': activity['purchased'] ?? 0,
        'used': activity['used'] ?? 0,
      });
    }
    
    return result;
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(
                icon,
                size: 16,
                color: color.withOpacity(0.6),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: AppColors.textSecondary.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

class _TipItem extends StatelessWidget {
  final String text;

  const _TipItem({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.only(top: 8, right: 12),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary.withOpacity(0.8),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
} 