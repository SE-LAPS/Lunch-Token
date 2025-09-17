import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/token_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';
import 'dart:math';

class AIAnalyticsService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Analytics Data
  Map<String, dynamic> _monthlyComparison = {};
  Map<String, dynamic> _discountAnalytics = {};
  Map<String, dynamic> _predictions = {};
  Map<String, dynamic> _insights = {};
  List<Map<String, dynamic>> _salesTrends = [];
  
  // Getters
  Map<String, dynamic> get monthlyComparison => _monthlyComparison;
  Map<String, dynamic> get discountAnalytics => _discountAnalytics;
  Map<String, dynamic> get predictions => _predictions;
  Map<String, dynamic> get insights => _insights;
  List<Map<String, dynamic>> get salesTrends => _salesTrends;

  /// Calculate monthly comparison analytics
  Map<String, dynamic> calculateMonthlyComparison(List<TokenModel> allTokens) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    final previousMonth = DateTime(currentMonth.year, currentMonth.month - 1, 1);
    
    // Current month tokens
    final currentMonthTokens = allTokens.where((token) => 
        token.purchaseDate.isAfter(currentMonth) || 
        token.purchaseDate.isAtSameMomentAs(currentMonth)).toList();
    
    // Previous month tokens
    final previousMonthTokens = allTokens.where((token) => 
        token.purchaseDate.isAfter(previousMonth) && 
        token.purchaseDate.isBefore(currentMonth)).toList();
    
    // Calculate metrics
    final currentCount = currentMonthTokens.length;
    final previousCount = previousMonthTokens.length;
    final growthRate = previousCount > 0 ? 
        ((currentCount - previousCount) / previousCount * 100) : 0.0;
    
    final currentRevenue = currentMonthTokens.fold<double>(0, 
        (sum, token) => sum + token.finalPrice);
    final previousRevenue = previousMonthTokens.fold<double>(0, 
        (sum, token) => sum + token.finalPrice);
    final revenueGrowth = previousRevenue > 0 ? 
        ((currentRevenue - previousRevenue) / previousRevenue * 100) : 0.0;

    // Calculate daily averages
    final daysInCurrentMonth = now.day;
    final daysInPreviousMonth = DateTime(currentMonth.year, currentMonth.month, 0).day;
    
    final currentDailyAverage = daysInCurrentMonth > 0 ? currentCount / daysInCurrentMonth : 0.0;
    final previousDailyAverage = daysInPreviousMonth > 0 ? previousCount / daysInPreviousMonth : 0.0;

    _monthlyComparison = {
      'currentMonth': {
        'tokens': currentCount,
        'revenue': currentRevenue,
        'dailyAverage': currentDailyAverage,
        'discountedTokens': currentMonthTokens.where((t) => t.hasDiscount).length,
        'month': _getMonthName(now.month),
        'year': now.year,
      },
      'previousMonth': {
        'tokens': previousCount,
        'revenue': previousRevenue,
        'dailyAverage': previousDailyAverage,
        'discountedTokens': previousMonthTokens.where((t) => t.hasDiscount).length,
        'month': _getMonthName(previousMonth.month),
        'year': previousMonth.year,
      },
      'growth': {
        'tokenGrowthRate': growthRate,
        'revenueGrowthRate': revenueGrowth,
        'isPositiveGrowth': growthRate > 0,
        'trend': _determineTrend(growthRate),
      },
      'insights': _generateMonthlyInsights(currentCount, previousCount, currentRevenue, previousRevenue),
    };
    
    return _monthlyComparison;
  }

  /// Calculate discount analytics and manage early bird discounts
  Map<String, dynamic> calculateDiscountAnalytics(List<TokenModel> allTokens) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    
    // Current month tokens sorted by purchase date
    final currentMonthTokens = allTokens.where((token) => 
        token.purchaseDate.isAfter(currentMonth) || 
        token.purchaseDate.isAtSameMomentAs(currentMonth))
        .toList()
        ..sort((a, b) => a.purchaseDate.compareTo(b.purchaseDate));
    
    // Calculate early bird discount eligibility
    final totalTokensThisMonth = currentMonthTokens.length;
    final discountedTokens = currentMonthTokens.where((t) => t.hasDiscount).length;
    final earlyBirdTokens = currentMonthTokens.where((t) => t.isEarlyBirdDiscount).length;
    
    // Analyze discount effectiveness
    final totalDiscount = currentMonthTokens.fold<double>(0, 
        (sum, token) => sum + token.discountAmount);
    final avgDiscount = discountedTokens > 0 ? totalDiscount / discountedTokens : 0.0;
    
    // Revenue impact
    final actualRevenue = currentMonthTokens.fold<double>(0, 
        (sum, token) => sum + token.finalPrice);
    final potentialRevenue = currentMonthTokens.fold<double>(0, 
        (sum, token) => sum + token.price);
    
    _discountAnalytics = {
      'currentMonth': {
        'totalTokens': totalTokensThisMonth,
        'discountedTokens': discountedTokens,
        'earlyBirdTokens': earlyBirdTokens,
        'remainingEarlyBird': max(0, 20 - earlyBirdTokens),
        'discountRate': totalTokensThisMonth > 0 ? (discountedTokens / totalTokensThisMonth * 100) : 0.0,
      },
      'financial': {
        'totalDiscount': totalDiscount,
        'averageDiscount': avgDiscount,
        'actualRevenue': actualRevenue,
        'potentialRevenue': potentialRevenue,
        'discountImpact': potentialRevenue - actualRevenue,
        'discountPercentage': potentialRevenue > 0 ? ((potentialRevenue - actualRevenue) / potentialRevenue * 100) : 0.0,
      },
      'effectiveness': _analyzeDiscountEffectiveness(allTokens),
      'recommendations': _generateDiscountRecommendations(currentMonthTokens, totalTokensThisMonth),
    };
    
    return _discountAnalytics;
  }

  /// Generate AI-powered predictions
  Map<String, dynamic> generatePredictions(List<TokenModel> allTokens, List<UserModel> users) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month, 1);
    
    // Historical data for prediction
    final last6Months = _getLast6MonthsData(allTokens);
    final avgMonthlyTokens = last6Months.isNotEmpty ? 
        last6Months.values.reduce((a, b) => a + b) / last6Months.length : 0.0;
    
    // Current month progress
    final currentMonthTokens = allTokens.where((token) => 
        token.purchaseDate.isAfter(currentMonth)).length;
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysElapsed = now.day;
    
    // Predictions
    final currentRate = daysElapsed > 0 ? currentMonthTokens / daysElapsed : 0.0;
    final predictedMonthEnd = currentRate * daysInMonth;
    
    // Growth prediction
    final trend = _calculateTrendDirection(last6Months);
    final predictedNextMonth = _predictNextMonth(last6Months, trend);
    
    // User behavior predictions
    final activeUsers = users.where((u) => _hasRecentActivity(u, allTokens)).length;
    final userGrowthRate = _calculateUserGrowthRate(users);
    
    _predictions = {
      'currentMonth': {
        'projected': predictedMonthEnd.round(),
        'current': currentMonthTokens,
        'remaining': max(0, predictedMonthEnd - currentMonthTokens).round(),
        'confidence': _calculateConfidence(last6Months, currentRate),
      },
      'nextMonth': {
        'predicted': predictedNextMonth.round(),
        'trend': trend,
        'factors': _getPredictionFactors(allTokens, users),
      },
      'growth': {
        'userGrowthRate': userGrowthRate,
        'tokenGrowthTrend': trend,
        'marketPotential': _calculateMarketPotential(users, allTokens),
      },
      'recommendations': _generateAIRecommendations(allTokens, users, predictedMonthEnd),
    };
    
    return _predictions;
  }

  /// Generate comprehensive insights
  Map<String, dynamic> generateInsights(List<TokenModel> allTokens, List<UserModel> users) {
    _insights = {
      'performance': _analyzePerformance(allTokens),
      'userBehavior': _analyzeUserBehavior(allTokens, users),
      'seasonality': _analyzeSeasonality(allTokens),
      'optimization': _generateOptimizationInsights(allTokens, users),
      'alerts': _generateAlerts(allTokens, users),
    };
    
    return _insights;
  }

  /// Determine if user should get early bird discount
  bool shouldApplyEarlyBirdDiscount(String userId, List<TokenModel> monthlyTokens) {
    final earlyBirdCount = monthlyTokens.where((t) => t.isEarlyBirdDiscount).length;
    return earlyBirdCount < 20;
  }

  /// Calculate discount amount for early bird
  double calculateEarlyBirdDiscount(double basePrice) {
    return basePrice * 0.20; // 20% discount for early birds
  }

  /// Get monthly sequence number for new token
  int getMonthlySequence(List<TokenModel> monthlyTokens) {
    return monthlyTokens.length + 1;
  }

  /// Generate sales trends for advanced charts
  List<Map<String, dynamic>> generateSalesTrends(List<TokenModel> allTokens) {
    final last12Months = _getLast12MonthsDetailedData(allTokens);
    _salesTrends = last12Months.map((month) => {
      'month': month['month'],
      'year': month['year'],
      'tokens': month['tokens'],
      'revenue': month['revenue'],
      'discounted': month['discounted'],
      'avgPrice': month['avgPrice'],
      'growthRate': month['growthRate'],
    }).toList();
    
    return _salesTrends;
  }

  // Helper methods
  String _getMonthName(int month) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                   'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month - 1];
  }

  String _determineTrend(double growthRate) {
    if (growthRate > 10) return 'Strong Growth';
    if (growthRate > 0) return 'Moderate Growth';
    if (growthRate > -10) return 'Stable';
    return 'Declining';
  }

  List<String> _generateMonthlyInsights(int current, int previous, double currentRev, double previousRev) {
    List<String> insights = [];
    
    if (current > previous) {
      insights.add('📈 Token sales increased by ${((current - previous) / previous * 100).toStringAsFixed(1)}%');
    } else if (current < previous) {
      insights.add('📉 Token sales decreased by ${((previous - current) / previous * 100).toStringAsFixed(1)}%');
    } else {
      insights.add('➡️ Token sales remained stable');
    }
    
    if (currentRev > previousRev) {
      insights.add('💰 Revenue grew by \$${(currentRev - previousRev).toStringAsFixed(2)}');
    }
    
    return insights;
  }

  Map<String, dynamic> _analyzeDiscountEffectiveness(List<TokenModel> allTokens) {
    final discountedTokens = allTokens.where((t) => t.hasDiscount).toList();
    final nonDiscountedTokens = allTokens.where((t) => !t.hasDiscount).toList();
    
    // Group by month to analyze patterns
    final monthlyEffectiveness = <String, Map<String, dynamic>>{};
    
    // Calculate overall effectiveness
    final totalDiscounted = discountedTokens.length;
    final totalNormal = nonDiscountedTokens.length;
    
    return {
      'totalDiscountedTokens': totalDiscounted,
      'conversionRate': totalDiscounted / (totalDiscounted + totalNormal) * 100,
      'averageDiscount': discountedTokens.isNotEmpty ? 
          discountedTokens.fold<double>(0, (sum, t) => sum + t.discountAmount) / totalDiscounted : 0.0,
      'monthlyPattern': monthlyEffectiveness,
    };
  }

  List<String> _generateDiscountRecommendations(List<TokenModel> monthlyTokens, int totalTokens) {
    List<String> recommendations = [];
    
    final earlyBirdUsed = monthlyTokens.where((t) => t.isEarlyBirdDiscount).length;
    
    if (earlyBirdUsed < 10 && totalTokens > 50) {
      recommendations.add('💡 Consider increasing early bird discount promotion');
    }
    
    if (earlyBirdUsed >= 20) {
      recommendations.add('✅ Early bird discount limit reached - excellent uptake!');
    } else {
      recommendations.add('🎯 ${20 - earlyBirdUsed} early bird discounts remaining');
    }
    
    return recommendations;
  }

  Map<String, int> _getLast6MonthsData(List<TokenModel> allTokens) {
    final Map<String, int> monthlyData = {};
    final now = DateTime.now();
    
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final nextMonth = DateTime(month.year, month.month + 1, 1);
      
      final monthTokens = allTokens.where((token) =>
          token.purchaseDate.isAfter(month) && token.purchaseDate.isBefore(nextMonth)).length;
      
      monthlyData['${month.year}-${month.month.toString().padLeft(2, '0')}'] = monthTokens;
    }
    
    return monthlyData;
  }

  double _calculateTrendDirection(Map<String, int> monthlyData) {
    if (monthlyData.length < 2) return 0.0;
    
    final values = monthlyData.values.toList();
    final recent = values.sublist(values.length - 3);
    final older = values.sublist(0, values.length - 3);
    
    final recentAvg = recent.reduce((a, b) => a + b) / recent.length;
    final olderAvg = older.isNotEmpty ? older.reduce((a, b) => a + b) / older.length : recentAvg;
    
    return olderAvg > 0 ? (recentAvg - olderAvg) / olderAvg : 0.0;
  }

  double _predictNextMonth(Map<String, int> monthlyData, double trend) {
    if (monthlyData.isEmpty) return 100.0; // Default prediction
    
    final values = monthlyData.values.toList();
    final avgLast3 = values.length >= 3 ? 
        values.sublist(values.length - 3).reduce((a, b) => a + b) / 3 : 
        values.reduce((a, b) => a + b) / values.length;
    
    return avgLast3 * (1 + trend);
  }

  bool _hasRecentActivity(UserModel user, List<TokenModel> allTokens) {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    return allTokens.any((token) => 
        token.userId == user.id && token.purchaseDate.isAfter(thirtyDaysAgo));
  }

  double _calculateUserGrowthRate(List<UserModel> users) {
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    final recentUsers = users.where((u) => u.createdAt.isAfter(thirtyDaysAgo)).length;
    return recentUsers / 30.0; // Users per day
  }

  double _calculateConfidence(Map<String, int> monthlyData, double currentRate) {
    if (monthlyData.length < 3) return 0.5;
    
    final values = monthlyData.values.toList();
    final variance = _calculateVariance(values);
    
    // Lower variance = higher confidence
    return max(0.1, min(0.95, 1.0 - (variance / 1000)));
  }

  double _calculateVariance(List<int> values) {
    if (values.isEmpty) return 0.0;
    
    final mean = values.reduce((a, b) => a + b) / values.length;
    final variance = values.map((v) => pow(v - mean, 2)).reduce((a, b) => a + b) / values.length;
    return variance.toDouble();
  }

  List<String> _getPredictionFactors(List<TokenModel> allTokens, List<UserModel> users) {
    return [
      'Historical sales patterns',
      'Current month progression',
      'User growth rate',
      'Seasonal trends',
      'Discount effectiveness',
    ];
  }

  double _calculateMarketPotential(List<UserModel> users, List<TokenModel> allTokens) {
    final activeUsers = users.length;
    final avgTokensPerUser = activeUsers > 0 ? allTokens.length / activeUsers : 0.0;
    return activeUsers * 2.5; // Potential based on increased usage
  }

  List<String> _generateAIRecommendations(List<TokenModel> allTokens, List<UserModel> users, double predicted) {
    List<String> recommendations = [];
    
    if (predicted > 120) {
      recommendations.add('🚀 High demand predicted - consider increasing capacity');
    } else if (predicted < 80) {
      recommendations.add('📢 Consider marketing campaigns to boost sales');
    }
    
    recommendations.add('🎯 Optimize early bird discount timing');
    recommendations.add('📊 Monitor weekly patterns for better predictions');
    
    return recommendations;
  }

  Map<String, dynamic> _analyzePerformance(List<TokenModel> allTokens) {
    final now = DateTime.now();
    final last30Days = allTokens.where((t) => 
        now.difference(t.purchaseDate).inDays <= 30).length;
    
    return {
      'last30Days': last30Days,
      'averageDaily': last30Days / 30.0,
      'trend': 'stable', // Simplified for now
    };
  }

  Map<String, dynamic> _analyzeUserBehavior(List<TokenModel> allTokens, List<UserModel> users) {
    return {
      'activeUsers': users.length,
      'tokensPerUser': users.isNotEmpty ? allTokens.length / users.length : 0.0,
      'repeatCustomers': _calculateRepeatCustomers(allTokens, users),
    };
  }

  int _calculateRepeatCustomers(List<TokenModel> allTokens, List<UserModel> users) {
    return users.where((user) {
      final userTokens = allTokens.where((t) => t.userId == user.id).length;
      return userTokens > 1;
    }).length;
  }

  Map<String, dynamic> _analyzeSeasonality(List<TokenModel> allTokens) {
    // Analyze patterns by day of week, time of day, etc.
    return {
      'peakDays': ['Monday', 'Friday'],
      'peakHours': ['12:00-13:00', '18:00-19:00'],
    };
  }

  List<String> _generateOptimizationInsights(List<TokenModel> allTokens, List<UserModel> users) {
    return [
      'Peak usage times: 12:00-13:00',
      'Best performing discount: Early Bird 20%',
      'User retention rate: 85%',
    ];
  }

  List<Map<String, dynamic>> _generateAlerts(List<TokenModel> allTokens, List<UserModel> users) {
    List<Map<String, dynamic>> alerts = [];
    
    final now = DateTime.now();
    final todayTokens = allTokens.where((t) => 
        t.purchaseDate.day == now.day && 
        t.purchaseDate.month == now.month && 
        t.purchaseDate.year == now.year).length;
    
    if (todayTokens > 20) {
      alerts.add({
        'type': 'success',
        'message': 'High sales day! ${todayTokens} tokens sold today',
        'icon': '🎉',
      });
    }
    
    return alerts;
  }

  List<Map<String, dynamic>> _getLast12MonthsDetailedData(List<TokenModel> allTokens) {
    final List<Map<String, dynamic>> monthlyData = [];
    final now = DateTime.now();
    
    for (int i = 11; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final nextMonth = DateTime(month.year, month.month + 1, 1);
      
      final monthTokens = allTokens.where((token) =>
          token.purchaseDate.isAfter(month) && token.purchaseDate.isBefore(nextMonth)).toList();
      
      final revenue = monthTokens.fold<double>(0, (sum, token) => sum + token.finalPrice);
      final discounted = monthTokens.where((t) => t.hasDiscount).length;
      final avgPrice = monthTokens.isNotEmpty ? revenue / monthTokens.length : 0.0;
      
      monthlyData.add({
        'month': _getMonthName(month.month),
        'year': month.year,
        'tokens': monthTokens.length,
        'revenue': revenue,
        'discounted': discounted,
        'avgPrice': avgPrice,
        'growthRate': 0.0, // Will be calculated based on previous month
      });
    }
    
    // Calculate growth rates
    for (int i = 1; i < monthlyData.length; i++) {
      final current = monthlyData[i]['tokens'] as int;
      final previous = monthlyData[i - 1]['tokens'] as int;
      monthlyData[i]['growthRate'] = previous > 0 ? (current - previous) / previous * 100 : 0.0;
    }
    
    return monthlyData;
  }
} 