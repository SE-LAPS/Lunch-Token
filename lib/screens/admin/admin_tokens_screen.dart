import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/admin_service.dart';
import '../../utils/constants.dart';
import '../../models/token_model.dart';

class AdminTokensScreen extends StatefulWidget {
  const AdminTokensScreen({Key? key}) : super(key: key);

  @override
  State<AdminTokensScreen> createState() => _AdminTokensScreenState();
}

class _AdminTokensScreenState extends State<AdminTokensScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  TokenStatus? _selectedStatus;
  String _sortBy = 'date';
  bool _sortAscending = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
        title: const Text(
          'Token Management & Analytics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'All Tokens'),
            Tab(icon: Icon(Icons.analytics), text: 'Analytics'),
            Tab(icon: Icon(Icons.discount), text: 'Discounts'),
            Tab(icon: Icon(Icons.trending_up), text: 'Insights'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTokensTab(),
          _buildAnalyticsTab(),
          _buildDiscountsTab(),
          _buildInsightsTab(),
        ],
      ),
    );
  }

  Widget _buildTokensTab() {
    return Consumer<AdminService>(
        builder: (context, adminService, _) {
          if (adminService.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final tokens = adminService.allTokens;
        final filteredTokens = _getFilteredTokens(tokens);

        return Column(
          children: [
            _buildSearchAndFilter(),
            _buildTokenStats(adminService),
            Expanded(
              child: filteredTokens.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
            padding: const EdgeInsets.all(16),
                      itemCount: filteredTokens.length,
            itemBuilder: (context, index) {
                        final token = filteredTokens[index];
              final user = adminService.getUserById(token.userId);
                        return _buildEnhancedTokenCard(token, user);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSearchAndFilter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search Bar
          TextField(
            decoration: InputDecoration(
              hintText: 'Search tokens by number, user, or status...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty 
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: AppColors.background,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value.toLowerCase();
              });
            },
          ),
          const SizedBox(height: 12),
          // Filters Row - Made responsive
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;
              
              if (isMobile) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatusFilter(),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSortFilter(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildSortDirectionButton(),
                        const SizedBox(width: 16),
                        _buildClearFiltersButton(),
                      ],
                    ),
                  ],
                );
              } else {
                return Row(
                  children: [
                    Expanded(flex: 2, child: _buildStatusFilter()),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: _buildSortFilter()),
                    const SizedBox(width: 8),
                    _buildSortDirectionButton(),
                    const SizedBox(width: 8),
                    _buildClearFiltersButton(),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilter() {
    return DropdownButtonFormField<TokenStatus?>(
      decoration: InputDecoration(
        labelText: 'Status Filter',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        filled: true,
        fillColor: AppColors.background,
      ),
      value: _selectedStatus,
      items: [
        const DropdownMenuItem(
          value: null, 
          child: Text('All Status', style: TextStyle(fontWeight: FontWeight.w500)),
        ),
        ...TokenStatus.values.map((status) => DropdownMenuItem(
          value: status,
          child: Row(
            children: [
              Icon(
                _getStatusIcon(status),
                size: 16,
                color: _getStatusColor(status),
              ),
              const SizedBox(width: 8),
              Text(
                status.toString().split('.').last.toUpperCase(),
                style: TextStyle(
                  color: _getStatusColor(status),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        )),
      ],
      onChanged: (value) {
        setState(() {
          _selectedStatus = value;
        });
      },
    );
  }

  Widget _buildSortFilter() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Sort By',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        filled: true,
        fillColor: AppColors.background,
      ),
      value: _sortBy,
      items: const [
        DropdownMenuItem(value: 'date', child: Text('Purchase Date')),
        DropdownMenuItem(value: 'status', child: Text('Status')),
        DropdownMenuItem(value: 'price', child: Text('Price')),
        DropdownMenuItem(value: 'user', child: Text('User')),
      ],
      onChanged: (value) {
        setState(() {
          _sortBy = value!;
        });
      },
    );
  }

  Widget _buildSortDirectionButton() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        onPressed: () {
          setState(() {
            _sortAscending = !_sortAscending;
          });
        },
        icon: Icon(
          _sortAscending ? Icons.arrow_upward : Icons.arrow_downward,
          color: AppColors.primary,
        ),
        tooltip: _sortAscending ? 'Sort Descending' : 'Sort Ascending',
      ),
    );
  }

  Widget _buildClearFiltersButton() {
    final hasFilters = _searchQuery.isNotEmpty || _selectedStatus != null || _sortBy != 'date' || _sortAscending;
    
    return Container(
      decoration: BoxDecoration(
        color: hasFilters ? AppColors.error.withOpacity(0.1) : AppColors.textSecondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        onPressed: hasFilters ? () {
          setState(() {
            _searchQuery = '';
            _selectedStatus = null;
            _sortBy = 'date';
            _sortAscending = false;
          });
        } : null,
        icon: Icon(
          Icons.clear_all,
          color: hasFilters ? AppColors.error : AppColors.textSecondary,
        ),
        tooltip: 'Clear All Filters',
      ),
    );
  }

  Widget _buildTokenStats(AdminService adminService) {
    final tokens = adminService.allTokens;
    final filteredTokens = _getFilteredTokens(tokens);
    final activeTokens = tokens.where((t) => t.status == TokenStatus.active && !t.isExpired).length;
    final usedTokens = tokens.where((t) => t.status == TokenStatus.used).length;
    final expiredTokens = tokens.where((t) => t.status == TokenStatus.expired || t.isExpired).length;
    final discountedTokens = tokens.where((t) => t.hasDiscount).length;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Overall stats
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;
              
              if (isMobile) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildStatChip('Total', tokens.length.toString(), AppColors.primary)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildStatChip('Active', activeTokens.toString(), AppColors.success)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildStatChip('Used', usedTokens.toString(), AppColors.secondary)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _buildStatChip('Expired', expiredTokens.toString(), AppColors.error)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildStatChip('Discounted', discountedTokens.toString(), AppColors.warning)),
                        const SizedBox(width: 8),
                        Expanded(child: _buildStatChip('Filtered', filteredTokens.length.toString(), AppColors.textSecondary)),
                      ],
                    ),
                  ],
                );
              } else {
                return Row(
                  children: [
                    _buildStatChip('Total', tokens.length.toString(), AppColors.primary),
                    const SizedBox(width: 8),
                    _buildStatChip('Active', activeTokens.toString(), AppColors.success),
                    const SizedBox(width: 8),
                    _buildStatChip('Used', usedTokens.toString(), AppColors.secondary),
                    const SizedBox(width: 8),
                    _buildStatChip('Expired', expiredTokens.toString(), AppColors.error),
                    const SizedBox(width: 8),
                    _buildStatChip('Discounted', discountedTokens.toString(), AppColors.warning),
                    const SizedBox(width: 8),
                    _buildStatChip('Filtered', filteredTokens.length.toString(), AppColors.textSecondary),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedTokenCard(TokenModel token, dynamic user) {
              return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          
          return ExpansionTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(token.status).withOpacity(0.1),
                    child: Icon(
                      _getStatusIcon(token.status),
                      color: _getStatusColor(token.status),
                size: 20,
              ),
            ),
            title: Row(
              children: [
                Flexible(
                  child: Text(
                    token.tokenNumber,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 14 : 16,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (token.hasDiscount)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${(token.discountAmount / token.price * 100).round()}% OFF',
                      style: TextStyle(
                        fontSize: isMobile ? 9 : 10,
                        color: AppColors.warning,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                Text(
                  'User: ${user?.name ?? 'Unknown'}',
                  style: TextStyle(fontSize: isMobile ? 12 : 14),
                ),
                Text(
                  'Status: ${token.status.toString().split('.').last.toUpperCase()}',
                  style: TextStyle(
                    fontSize: isMobile ? 12 : 14,
                    color: _getStatusColor(token.status),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                  '\$${token.finalPrice.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: isMobile ? 14 : 16,
                    fontWeight: FontWeight.bold,
                    color: token.hasDiscount ? AppColors.warning : AppColors.primary,
                  ),
                ),
                if (token.hasDiscount)
                  Text(
                    '\$${token.price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: isMobile ? 10 : 12,
                      decoration: TextDecoration.lineThrough,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        '${token.purchaseDate.month}/${token.purchaseDate.day}',
                  style: TextStyle(
                    fontSize: isMobile ? 10 : 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            children: [
              Padding(
                padding: EdgeInsets.all(isMobile ? 12 : 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Token ID', token.id, isMobile),
                    _buildDetailRow('User ID', token.userId, isMobile),
                    _buildDetailRow('Purchase Date', _formatDateTime(token.purchaseDate), isMobile),
                    _buildDetailRow('Valid Until', _formatDateTime(token.validUntil), isMobile),
                    if (token.usedAt != null)
                      _buildDetailRow('Used At', _formatDateTime(token.usedAt!), isMobile),
                    _buildDetailRow('Original Price', '\$${token.price.toStringAsFixed(2)}', isMobile),
                    if (token.hasDiscount) ...[
                      _buildDetailRow('Discount Amount', '\$${token.discountAmount.toStringAsFixed(2)}', isMobile),
                      _buildDetailRow('Discount Reason', token.discountReason, isMobile),
                    ],
                    _buildDetailRow('Final Price', '\$${token.finalPrice.toStringAsFixed(2)}', isMobile),
                    _buildDetailRow('Monthly Sequence', '#${token.monthlySequence}', isMobile),
                    _buildDetailRow('Purchase Month', token.purchaseMonth, isMobile),
                    if (token.analyticsData.isNotEmpty) ...[
                      SizedBox(height: isMobile ? 8 : 12),
                      Text(
                        'Analytics Data:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: isMobile ? 14 : 16,
                        ),
                      ),
                      ...token.analyticsData.entries.map((entry) =>
                        _buildDetailRow(entry.key, entry.value.toString(), isMobile)),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isMobile) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: isMobile ? 100 : 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
                fontSize: isMobile ? 12 : 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: isMobile ? 12 : 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab() {
    return Consumer<AdminService>(
      builder: (context, adminService, _) {
        if (adminService.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final monthlyComparison = adminService.aiInsights.isNotEmpty ? 
            adminService.aiInsights['monthlyComparison'] as Map<String, dynamic>? ?? {} : {};
        final currentMonth = monthlyComparison.isNotEmpty ? 
            monthlyComparison['currentMonth'] as Map<String, dynamic>? ?? {} : {};
        final previousMonth = monthlyComparison.isNotEmpty ? 
            monthlyComparison['previousMonth'] as Map<String, dynamic>? ?? {} : {};
        final growth = monthlyComparison.isNotEmpty ? 
            monthlyComparison['growth'] as Map<String, dynamic>? ?? {} : {};

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Monthly Token Analytics',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildMonthlyComparisonCard(
                Map<String, dynamic>.from(currentMonth),
                Map<String, dynamic>.from(previousMonth),
                Map<String, dynamic>.from(growth),
              ),
              const SizedBox(height: 16),
              _buildTokenDistributionCard(adminService),
              const SizedBox(height: 16),
              _buildRevenueAnalyticsCard(adminService),
              const SizedBox(height: 16),
              _buildTimeAnalyticsCard(adminService),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDiscountsTab() {
    return Consumer<AdminService>(
      builder: (context, adminService, _) {
        if (adminService.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final discountAnalytics = adminService.aiInsights.isNotEmpty ? 
            adminService.aiInsights['discountAnalytics'] as Map<String, dynamic>? ?? {} : {};
        final currentMonth = discountAnalytics.isNotEmpty ? 
            discountAnalytics['currentMonth'] as Map<String, dynamic>? ?? {} : {};
        final financial = discountAnalytics.isNotEmpty ? 
            discountAnalytics['financial'] as Map<String, dynamic>? ?? {} : {};
        final effectiveness = discountAnalytics.isNotEmpty ? 
            discountAnalytics['effectiveness'] as Map<String, dynamic>? ?? {} : {};

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Discount Analytics',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildDiscountOverviewCard(
                Map<String, dynamic>.from(currentMonth),
                Map<String, dynamic>.from(financial),
              ),
              const SizedBox(height: 16),
              _buildDiscountEffectivenessCard(Map<String, dynamic>.from(effectiveness)),
              const SizedBox(height: 16),
              _buildEarlyBirdProgressCard(Map<String, dynamic>.from(currentMonth)),
              const SizedBox(height: 16),
              _buildDiscountTrendsCard(adminService),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInsightsTab() {
    return Consumer<AdminService>(
      builder: (context, adminService, _) {
        if (adminService.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        final predictions = adminService.aiInsights.isNotEmpty ? 
            adminService.aiInsights['predictions'] as Map<String, dynamic>? ?? {} : {};
        final insights = adminService.aiInsights.isNotEmpty ? 
            adminService.aiInsights['insights'] as Map<String, dynamic>? ?? {} : {};

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'AI Insights & Predictions',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildPredictionsCard(Map<String, dynamic>.from(predictions)),
              const SizedBox(height: 16),
              _buildInsightsCard(Map<String, dynamic>.from(insights)),
              const SizedBox(height: 16),
              _buildRecommendationsCard(Map<String, dynamic>.from(predictions)),
              const SizedBox(height: 16),
              _buildPerformanceMetricsCard(adminService),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMonthlyComparisonCard(Map<String, dynamic> current, Map<String, dynamic> previous, Map<String, dynamic> growth) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Monthly Comparison',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildComparisonMetric(
                    'Current Month',
                    '${current['tokens'] ?? 0}',
                    'tokens',
                    AppColors.primary,
                  ),
                ),
                Expanded(
                  child: _buildComparisonMetric(
                    'Previous Month',
                    '${previous['tokens'] ?? 0}',
                    'tokens',
                    AppColors.textSecondary,
                  ),
                ),
                Expanded(
                  child: _buildComparisonMetric(
                    'Growth Rate',
                    '${growth['tokenGrowthRate']?.toStringAsFixed(1) ?? '0.0'}%',
                    growth['trend'] ?? 'Stable',
                    growth['isPositiveGrowth'] == true ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonMetric(String title, String value, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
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
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTokenDistributionCard(AdminService adminService) {
    final statusData = adminService.getTokenStatusDistribution();
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Token Status Distribution',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...statusData.entries.map((entry) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      color: _getStatusColorByName(entry.key),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(entry.key),
                  ),
                  Text(
                    entry.value.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueAnalyticsCard(AdminService adminService) {
    final stats = adminService.appStats;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Revenue Analytics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildRevenueMetric(
                    'Total Revenue',
                    '\$${stats['totalRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                    AppColors.success,
                  ),
                ),
                Expanded(
                  child: _buildRevenueMetric(
                    'Total Discount',
                    '\$${stats['totalDiscount']?.toStringAsFixed(2) ?? '0.00'}',
                    AppColors.warning,
                  ),
                ),
                Expanded(
                  child: _buildRevenueMetric(
                    'Avg Token Price',
                    '\$${stats['avgTokenPrice']?.toStringAsFixed(2) ?? '0.00'}',
                    AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueMetric(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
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

  Widget _buildDiscountOverviewCard(Map<String, dynamic> currentMonth, Map<String, dynamic> financial) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Discount Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDiscountMetric2(
                    'Early Bird Used',
                    '${currentMonth['earlyBirdTokens'] ?? 0}/20',
                    AppColors.warning,
                  ),
                ),
                Expanded(
                  child: _buildDiscountMetric2(
                    'Total Savings',
                    '\$${financial['totalDiscount']?.toStringAsFixed(2) ?? '0.00'}',
                    AppColors.success,
                  ),
                ),
                Expanded(
                  child: _buildDiscountMetric2(
                    'Avg Discount',
                    '\$${financial['averageDiscount']?.toStringAsFixed(2) ?? '0.00'}',
                    AppColors.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountMetric2(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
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

  Widget _buildDiscountEffectivenessCard(Map<String, dynamic> effectiveness) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Discount Effectiveness',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Total Discounted Tokens: ${effectiveness['totalDiscountedTokens'] ?? 0}'),
            const SizedBox(height: 8),
            Text('Conversion Rate: ${effectiveness['conversionRate']?.toStringAsFixed(1) ?? '0.0'}%'),
            const SizedBox(height: 8),
            Text('Average Discount: \$${effectiveness['averageDiscount']?.toStringAsFixed(2) ?? '0.00'}'),
          ],
        ),
      ),
    );
  }

  Widget _buildEarlyBirdProgressCard(Map<String, dynamic> currentMonth) {
    final used = currentMonth['earlyBirdTokens'] ?? 0;
    final remaining = currentMonth['remainingEarlyBird'] ?? 20;
    final progress = used / 20.0;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Early Bird Progress',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: AppColors.textSecondary.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.warning),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Used: $used'),
                Text('Remaining: $remaining'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPredictionsCard(Map<String, dynamic> predictions) {
    final currentMonth = predictions['currentMonth'] ?? {};
    final nextMonth = predictions['nextMonth'] ?? {};
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Predictions',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Current Month Projected: ${currentMonth['projected'] ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text('Next Month Predicted: ${nextMonth['predicted'] ?? 'N/A'}'),
            const SizedBox(height: 8),
            Text('Trend: ${nextMonth['trend'] ?? 'Stable'}'),
            const SizedBox(height: 8),
            Text('Confidence: ${(currentMonth['confidence']?.toDouble() ?? 0.0 * 100).toStringAsFixed(1)}%'),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightsCard(Map<String, dynamic> insights) {
    final performance = insights['performance'] ?? {};
    final userBehavior = insights['userBehavior'] ?? {};
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Key Insights',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text('Last 30 Days Sales: ${performance['last30Days'] ?? 0}'),
            const SizedBox(height: 8),
            Text('Daily Average: ${performance['averageDaily']?.toStringAsFixed(1) ?? '0.0'}'),
            const SizedBox(height: 8),
            Text('Active Users: ${userBehavior['activeUsers'] ?? 0}'),
            const SizedBox(height: 8),
            Text('Tokens per User: ${userBehavior['tokensPerUser']?.toStringAsFixed(1) ?? '0.0'}'),
            const SizedBox(height: 8),
            Text('Repeat Customers: ${userBehavior['repeatCustomers'] ?? 0}'),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsCard(Map<String, dynamic> predictions) {
    final recommendations = predictions['recommendations'] as List? ?? [];
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AI Recommendations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...recommendations.map((rec) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ', style: TextStyle(color: AppColors.primary)),
                  Expanded(child: Text(rec.toString())),
                ],
              ),
            )),
            if (recommendations.isEmpty)
              const Text('No specific recommendations at this time.'),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: AppColors.textSecondary,
          ),
          SizedBox(height: 16),
          Text(
            'No tokens found',
            style: TextStyle(
              fontSize: 18,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Try adjusting your search or filters',
            style: TextStyle(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  List<TokenModel> _getFilteredTokens(List<TokenModel> tokens) {
    var filtered = tokens.where((token) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final searchLower = _searchQuery.toLowerCase();
        if (!token.tokenNumber.toLowerCase().contains(searchLower) &&
            !token.status.toString().toLowerCase().contains(searchLower) &&
            !token.discountReason.toLowerCase().contains(searchLower) &&
            !token.userId.toLowerCase().contains(searchLower)) {
          return false;
        }
      }

      // Status filter
      if (_selectedStatus != null && token.status != _selectedStatus) {
        return false;
      }

      return true;
    }).toList();

    // Sort
    filtered.sort((a, b) {
      switch (_sortBy) {
        case 'date':
          return _sortAscending 
              ? a.purchaseDate.compareTo(b.purchaseDate)
              : b.purchaseDate.compareTo(a.purchaseDate);
        case 'status':
          return _sortAscending
              ? a.status.toString().compareTo(b.status.toString())
              : b.status.toString().compareTo(a.status.toString());
        case 'price':
          return _sortAscending
              ? a.finalPrice.compareTo(b.finalPrice)
              : b.finalPrice.compareTo(a.finalPrice);
        case 'user':
          return _sortAscending
              ? a.userId.compareTo(b.userId)
              : b.userId.compareTo(a.userId);
        default:
          return 0;
      }
    });

    return filtered;
  }

  Color _getStatusColor(TokenStatus status) {
    switch (status) {
      case TokenStatus.active:
        return AppColors.success;
      case TokenStatus.used:
        return AppColors.primary;
      case TokenStatus.expired:
        return AppColors.error;
    }
  }

  Color _getStatusColorByName(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return AppColors.success;
      case 'used':
        return AppColors.primary;
      case 'expired':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getStatusIcon(TokenStatus status) {
    switch (status) {
      case TokenStatus.active:
        return Icons.check_circle;
      case TokenStatus.used:
        return Icons.check;
      case TokenStatus.expired:
        return Icons.cancel;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildTimeAnalyticsCard(AdminService adminService) {
    final stats = adminService.appStats;
    final peakHours = stats['peakHours'] as Map<String, dynamic>? ?? {};
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Time-based Analytics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTimeMetric(
                    'Daily Average',
                    '${stats['dailyAverageTokens']?.toStringAsFixed(1) ?? '0.0'}',
                    'tokens/day',
                    AppColors.primary,
                  ),
                ),
                Expanded(
                  child: _buildTimeMetric(
                    'User Retention',
                    '${stats['userRetentionRate']?.toStringAsFixed(1) ?? '0.0'}%',
                    'monthly',
                    AppColors.success,
                  ),
                ),
                Expanded(
                  child: _buildTimeMetric(
                    'Growth Rate',
                    '${stats['monthlyGrowthRate']?.toStringAsFixed(1) ?? '0.0'}%',
                    'month/month',
                    AppColors.warning,
                  ),
                ),
              ],
            ),
            if (peakHours.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Peak Hours:',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ...peakHours.entries.map((entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.access_time, size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text('${entry.key}: ${entry.value} tokens'),
                  ],
                ),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeMetric(String title, String value, String subtitle, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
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
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDiscountTrendsCard(AdminService adminService) {
    final tokens = adminService.allTokens;
    final discountedTokens = tokens.where((t) => t.hasDiscount).toList();
    
    // Group by month
    final monthlyDiscounts = <String, List<TokenModel>>{};
    for (final token in discountedTokens) {
      final monthKey = '${token.purchaseDate.year}-${token.purchaseDate.month.toString().padLeft(2, '0')}';
      monthlyDiscounts.putIfAbsent(monthKey, () => []).add(token);
    }
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Discount Trends',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (monthlyDiscounts.isNotEmpty) ...[
              ...monthlyDiscounts.entries.take(3).map((entry) {
                final month = entry.key;
                final tokens = entry.value;
                final totalSavings = tokens.fold<double>(0, (sum, token) => sum + token.discountAmount);
                
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.warning,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text('$month: ${tokens.length} discounted tokens'),
                      ),
                      Text(
                        '\$${totalSavings.toStringAsFixed(2)} saved',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ] else ...[
              const Text('No discount data available yet.'),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceMetricsCard(AdminService adminService) {
    final stats = adminService.appStats;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Performance Metrics',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildMetricRow('Conversion Rate', '${stats['conversionRate']?.toStringAsFixed(1) ?? '0.0'}%'),
            _buildMetricRow('Average Order Value', '\$${stats['averageOrderValue']?.toStringAsFixed(2) ?? '0.00'}'),
            _buildMetricRow('Active Users', '${stats['totalUsers'] ?? 0}'),
            _buildMetricRow('Token Utilization', '${((stats['usedTokens'] ?? 0) / (stats['totalTokens'] ?? 1) * 100).toStringAsFixed(1)}%'),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
} 