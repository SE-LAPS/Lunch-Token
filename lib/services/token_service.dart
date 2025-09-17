import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/token_model.dart';
import '../utils/constants.dart';
import 'ai_analytics_service.dart';

class TokenService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  final AIAnalyticsService _aiAnalytics = AIAnalyticsService();
  
  List<TokenModel> _tokens = [];
  bool _isLoading = false;

  List<TokenModel> get tokens => _tokens;
  bool get isLoading => _isLoading;

  List<TokenModel> get activeTokens => 
      _tokens.where((token) => token.status == TokenStatus.active && !token.isExpired).toList();

  List<TokenModel> get usedTokens => 
      _tokens.where((token) => token.status == TokenStatus.used).toList();

  List<TokenModel> get expiredTokens => 
      _tokens.where((token) => token.status == TokenStatus.expired || token.isExpired).toList();

  Future<void> loadTokens(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Try to load with ordering first
      QuerySnapshot snapshot = await _firestore
          .collection('tokens')
          .where('userId', isEqualTo: userId)
          .orderBy('purchaseDate', descending: true)
          .get();

      _tokens = snapshot.docs
          .map((doc) => TokenModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      // Update expired tokens
      await _updateExpiredTokens();
    } catch (e) {
      print('Error loading tokens with ordering: $e');
      
      // Fallback: try loading without ordering if index is missing
      try {
        QuerySnapshot snapshot = await _firestore
            .collection('tokens')
            .where('userId', isEqualTo: userId)
            .get();

        _tokens = snapshot.docs
            .map((doc) => TokenModel.fromMap(doc.data() as Map<String, dynamic>))
            .toList();

        // Sort locally by purchase date (descending)
        _tokens.sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));

        // Update expired tokens
        await _updateExpiredTokens();
      } catch (e2) {
        print('Error loading tokens without ordering: $e2');
        // If there's still an error, initialize with empty list
        _tokens = [];
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _updateExpiredTokens() async {
    final now = DateTime.now();
    for (TokenModel token in _tokens) {
      if (token.status == TokenStatus.active && now.isAfter(token.validUntil)) {
        await _firestore.collection('tokens').doc(token.id).update({
          'status': 'expired',
        });
      }
    }
  }

  Future<TokenModel?> purchaseToken(String userId) async {
    try {
      // Check daily limit
      final today = DateTime.now();
      final todayTokens = _tokens.where((token) => 
          token.purchaseDate.day == today.day &&
          token.purchaseDate.month == today.month &&
          token.purchaseDate.year == today.year
      ).length;

      if (todayTokens >= TokenLimits.dailyLimit) {
        throw Exception('Daily token limit reached');
      }

      // Get current month's tokens for discount calculation
      final currentMonth = DateTime(today.year, today.month, 1);
      final currentMonthTokens = await _getCurrentMonthTokens();
      
      // Calculate pricing with AI-powered discounts
      final basePrice = 5.0;
      final shouldApplyDiscount = _aiAnalytics.shouldApplyEarlyBirdDiscount(userId, currentMonthTokens);
      final discountAmount = shouldApplyDiscount ? _aiAnalytics.calculateEarlyBirdDiscount(basePrice) : 0.0;
      final discountReason = shouldApplyDiscount ? 'Early Bird Discount - First 20 buyers this month' : '';
      
      // Get monthly sequence
      final monthlySequence = _aiAnalytics.getMonthlySequence(currentMonthTokens);
      final purchaseMonth = '${today.year}-${today.month.toString().padLeft(2, '0')}';

      final tokenId = _uuid.v4();
      final tokenNumber = 'T-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      
      final newToken = TokenModel(
        id: tokenId,
        userId: userId,
        tokenNumber: tokenNumber,
        purchaseDate: DateTime.now(),
        validUntil: DateTime.now().add(Duration(hours: TokenLimits.tokenValidityHours)),
        status: TokenStatus.active,
        price: basePrice,
        discountAmount: discountAmount,
        discountReason: discountReason,
        monthlySequence: monthlySequence,
        purchaseMonth: purchaseMonth,
        analyticsData: {
          'deviceType': 'mobile', // Could be detected from platform
          'purchaseMethod': 'app',
          'hasEarlyBirdDiscount': shouldApplyDiscount,
          'originalPrice': basePrice,
          'finalPrice': basePrice - discountAmount,
          'purchaseTime': DateTime.now().toIso8601String(),
        },
      );

      await _firestore.collection('tokens').doc(tokenId).set(newToken.toMap());
      
      _tokens.insert(0, newToken);
      notifyListeners();
      
      return newToken;
    } catch (e) {
      print('Error purchasing token: $e');
      return null;
    }
  }

  /// Get current month's tokens for discount analysis
  Future<List<TokenModel>> _getCurrentMonthTokens() async {
    try {
      final now = DateTime.now();
      final currentMonth = DateTime(now.year, now.month, 1);
      final nextMonth = DateTime(now.year, now.month + 1, 1);
      
      QuerySnapshot snapshot = await _firestore
          .collection('tokens')
          .where('purchaseDate', isGreaterThanOrEqualTo: currentMonth.toIso8601String())
          .where('purchaseDate', isLessThan: nextMonth.toIso8601String())
          .orderBy('purchaseDate')
          .get();

      return snapshot.docs
          .map((doc) => TokenModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading current month tokens: $e');
      return [];
    }
  }

  /// Get monthly statistics
  Future<Map<String, dynamic>> getMonthlyStatistics() async {
    try {
      final now = DateTime.now();
      final currentMonth = DateTime(now.year, now.month, 1);
      final previousMonth = DateTime(currentMonth.year, currentMonth.month - 1, 1);
      
      // Load all tokens for analytics
      final allTokensSnapshot = await _firestore.collection('tokens').get();
      final allTokens = allTokensSnapshot.docs
          .map((doc) => TokenModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      
      // Calculate analytics
      final monthlyComparison = _aiAnalytics.calculateMonthlyComparison(allTokens);
      final discountAnalytics = _aiAnalytics.calculateDiscountAnalytics(allTokens);
      
      return {
        'monthlyComparison': monthlyComparison,
        'discountAnalytics': discountAnalytics,
        'currentMonthTokens': allTokens.where((t) => 
            t.purchaseDate.isAfter(currentMonth)).length,
        'previousMonthTokens': allTokens.where((t) => 
            t.purchaseDate.isAfter(previousMonth) && 
            t.purchaseDate.isBefore(currentMonth)).length,
      };
    } catch (e) {
      print('Error calculating monthly statistics: $e');
      return {};
    }
  }

  Future<bool> useToken(String tokenId) async {
    try {
      await _firestore.collection('tokens').doc(tokenId).update({
        'status': 'used',
        'usedAt': DateTime.now().toIso8601String(),
      });

      // Update local list
      final tokenIndex = _tokens.indexWhere((token) => token.id == tokenId);
      if (tokenIndex != -1) {
        // Create new token with updated status (since TokenModel is immutable)
        final oldToken = _tokens[tokenIndex];
        final updatedToken = TokenModel(
          id: oldToken.id,
          userId: oldToken.userId,
          tokenNumber: oldToken.tokenNumber,
          purchaseDate: oldToken.purchaseDate,
          validUntil: oldToken.validUntil,
          status: TokenStatus.used,
          usedAt: DateTime.now(),
          price: oldToken.price,
          discountAmount: oldToken.discountAmount,
          discountReason: oldToken.discountReason,
          monthlySequence: oldToken.monthlySequence,
          purchaseMonth: oldToken.purchaseMonth,
          analyticsData: {
            ...oldToken.analyticsData,
            'usedAt': DateTime.now().toIso8601String(),
          },
        );
        
        _tokens[tokenIndex] = updatedToken;
        notifyListeners();
      }

      return true;
    } catch (e) {
      print('Error using token: $e');
      return false;
    }
  }

  int getTodayTokenCount() {
    final today = DateTime.now();
    return _tokens.where((token) => 
        token.purchaseDate.day == today.day &&
        token.purchaseDate.month == today.month &&
        token.purchaseDate.year == today.year
    ).length;
  }
}