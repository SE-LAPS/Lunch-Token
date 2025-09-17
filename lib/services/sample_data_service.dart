import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'dart:math';
import '../models/token_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class SampleDataService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Random _random = Random();
  
  /// Store comprehensive sample data to Firebase
  Future<void> storeSampleData({
    int userCount = 50,
    int previousMonthTokens = 100,
    int currentMonthTokens = 120,
  }) async {
    try {
      debugPrint('🔄 Generating comprehensive sample data...');
      
      // Generate users
      debugPrint('👥 Generating $userCount sample users...');
      final users = await generateSampleUsers(userCount);
      
      // Store users in Firebase with batching
      await _storeUsersInBatches(users);
      
      // Generate tokens
      debugPrint('🎫 Generating sample tokens...');
      final tokens = await generateSampleTokens(
        users,
        previousMonthTokens: previousMonthTokens,
        currentMonthTokens: currentMonthTokens,
      );
      
      // Store tokens in Firebase with batching
      await _storeTokensInBatches(tokens);
      
      // Generate PayPal transactions for some tokens
      debugPrint('💳 Generating PayPal transactions...');
      await generateSamplePayPalTransactions(tokens);
      
      debugPrint('✅ Sample data generation completed!');
      debugPrint('   - Users created: ${users.length}');
      debugPrint('   - Tokens created: ${tokens.length}');
      debugPrint('   - Previous month tokens: $previousMonthTokens');
      debugPrint('   - Current month tokens: $currentMonthTokens');
      
    } catch (e) {
      debugPrint('❌ Error generating sample data: $e');
      rethrow;
    }
  }

  /// Store users in batches to avoid Firebase write limits
  Future<void> _storeUsersInBatches(List<UserModel> users) async {
    const batchSize = 500;
    
    for (int i = 0; i < users.length; i += batchSize) {
      final batch = _firestore.batch();
      final endIndex = (i + batchSize < users.length) ? i + batchSize : users.length;
      
      for (int j = i; j < endIndex; j++) {
        final user = users[j];
        final userRef = _firestore.collection('users').doc(user.id);
        batch.set(userRef, user.toMap());
      }
      
      await batch.commit();
      debugPrint('   📝 Stored users batch ${(i / batchSize).floor() + 1}');
    }
  }

  /// Store tokens in batches to avoid Firebase write limits
  Future<void> _storeTokensInBatches(List<TokenModel> tokens) async {
    const batchSize = 500;
    
    for (int i = 0; i < tokens.length; i += batchSize) {
      final batch = _firestore.batch();
      final endIndex = (i + batchSize < tokens.length) ? i + batchSize : tokens.length;
      
      for (int j = i; j < endIndex; j++) {
        final token = tokens[j];
        final tokenRef = _firestore.collection('tokens').doc(token.id);
        batch.set(tokenRef, token.toMap());
      }
      
      await batch.commit();
      debugPrint('   🎫 Stored tokens batch ${(i / batchSize).floor() + 1}');
    }
  }
  
  /// Generate sample users for testing with realistic data
  Future<List<UserModel>> generateSampleUsers(int count) async {
    final List<UserModel> users = [];
    final List<String> firstNames = [
      'John', 'Jane', 'Mike', 'Sarah', 'David', 'Emma', 'Chris', 'Lisa', 'Tom', 'Anna', 
      'Bob', 'Kate', 'Alex', 'Mary', 'James', 'Linda', 'Robert', 'Patricia', 'Michael', 'Jennifer',
      'William', 'Elizabeth', 'Daniel', 'Maria', 'Richard', 'Susan', 'Charles', 'Jessica', 'Joseph', 'Karen'
    ];
    final List<String> lastNames = [
      'Smith', 'Johnson', 'Brown', 'Davis', 'Wilson', 'Miller', 'Moore', 'Taylor', 'Anderson', 'Jackson',
      'Thompson', 'White', 'Harris', 'Martin', 'Garcia', 'Martinez', 'Robinson', 'Clark', 'Rodriguez', 'Lewis'
    ];
    
    for (int i = 0; i < count; i++) {
      final firstName = firstNames[_random.nextInt(firstNames.length)];
      final lastName = lastNames[_random.nextInt(lastNames.length)];
      final email = '${firstName.toLowerCase()}.${lastName.toLowerCase()}${_random.nextInt(999)}@example.com';
      
      // Create realistic creation date distribution (70% recent, 30% older)
      final daysAgo = _random.nextDouble() < 0.7 ? 
          _random.nextInt(60) : _random.nextInt(180);
      final createdAt = DateTime.now().subtract(Duration(days: daysAgo));
      
      // Generate realistic token balance (30% have 0, 60% have 1-10, 10% have more)
      int tokenBalance;
      final balanceChance = _random.nextDouble();
      if (balanceChance < 0.3) {
        tokenBalance = 0;
      } else if (balanceChance < 0.9) {
        tokenBalance = _random.nextInt(10) + 1;
      } else {
        tokenBalance = _random.nextInt(20) + 11;
      }
      
      final user = UserModel(
        id: 'user_${i}_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(10000)}',
        name: '$firstName $lastName',
        email: email,
        tokenBalance: tokenBalance,
        createdAt: createdAt,
      );
      
      users.add(user);
    }
    
    return users;
  }
  
  /// Generate sample tokens with realistic patterns
  Future<List<TokenModel>> generateSampleTokens(List<UserModel> users, {
    int previousMonthTokens = 100,
    int currentMonthTokens = 120,
  }) async {
    final List<TokenModel> tokens = [];
    final now = DateTime.now();
    
    // Generate previous month tokens
    final previousMonth = DateTime(now.year, now.month - 1, 1);
    final previousMonthEnd = DateTime(now.year, now.month, 0);
    tokens.addAll(await _generateTokensForPeriod(
      users, previousMonthTokens, previousMonth, previousMonthEnd, isCurrentMonth: false
    ));
    
    // Generate current month tokens
    final currentMonth = DateTime(now.year, now.month, 1);
    tokens.addAll(await _generateTokensForPeriod(
      users, currentMonthTokens, currentMonth, now, isCurrentMonth: true
    ));
    
    // Generate historical data for better analytics (last 6 months)
    for (int monthOffset = 2; monthOffset <= 6; monthOffset++) {
      final month = DateTime(now.year, now.month - monthOffset, 1);
      final monthEnd = DateTime(now.year, now.month - monthOffset + 1, 0);
      
      // Generate progressive growth pattern
      final baseTokens = 60;
      final growthFactor = 1.0 + (0.1 * (6 - monthOffset)); // 10% growth per month
      final tokenCount = (baseTokens * growthFactor).round() + _random.nextInt(20);
      
      tokens.addAll(await _generateTokensForPeriod(
        users, tokenCount, month, monthEnd, isCurrentMonth: false
      ));
    }
    
    return tokens;
  }
  
  /// Generate tokens for a specific time period
  Future<List<TokenModel>> _generateTokensForPeriod(
    List<UserModel> users, 
    int tokenCount, 
    DateTime startDate, 
    DateTime endDate,
    {required bool isCurrentMonth}
  ) async {
    final List<TokenModel> tokens = [];
    final monthKey = '${startDate.year}-${startDate.month.toString().padLeft(2, '0')}';
    
    // Create realistic distribution throughout the month
    final List<DateTime> purchaseDates = _generateRealisticDates(startDate, endDate, tokenCount);
    
    int earlyBirdCount = 0;
    
    for (int i = 0; i < tokenCount; i++) {
      // Select user with weighted randomness (some users buy more)
      final user = _selectWeightedUser(users);
      final purchaseDate = purchaseDates[i];
      
      // Calculate discounts (first 20 get early bird discount)
      bool isEarlyBird = earlyBirdCount < 20 && _random.nextDouble() < 0.7;
      if (isEarlyBird) earlyBirdCount++;
      
      final basePrice = 5.0;
      final discountAmount = isEarlyBird ? basePrice * 0.20 : 0.0;
      final discountReason = isEarlyBird ? 'Early Bird Discount - First 20 buyers this month' : '';
      
      // Realistic token status distribution
      TokenStatus status;
      DateTime? usedAt;
      
      if (isCurrentMonth) {
        // Current month tokens - mostly active
        final statusChance = _random.nextDouble();
        if (statusChance < 0.6) {
          status = TokenStatus.active;
        } else if (statusChance < 0.85) {
          status = TokenStatus.used;
          usedAt = purchaseDate.add(Duration(hours: _random.nextInt(48) + 1));
        } else {
          status = TokenStatus.expired;
        }
      } else {
        // Historical months - mostly used/expired
        final statusChance = _random.nextDouble();
        if (statusChance < 0.75) {
          status = TokenStatus.used;
          usedAt = purchaseDate.add(Duration(hours: _random.nextInt(168) + 1));
        } else if (statusChance < 0.95) {
          status = TokenStatus.expired;
        } else {
          status = TokenStatus.active;
        }
      }
      
      // Enhanced analytics data
      final analyticsData = {
        'deviceType': _random.nextBool() ? 'mobile' : 'web',
        'purchaseMethod': ['app', 'paypal', 'card'][_random.nextInt(3)],
        'referralSource': ['organic', 'social', 'email', 'word_of_mouth', 'advertisement'][_random.nextInt(5)],
        'timeOfDay': _getTimeOfDay(purchaseDate),
        'dayOfWeek': _getDayOfWeek(purchaseDate),
        'userAgent': _random.nextBool() ? 'iOS' : 'Android',
        'sessionDuration': _random.nextInt(300) + 60,
        'isFirstPurchase': _random.nextDouble() < 0.3,
        'campaignId': _random.nextBool() ? 'promo_${_random.nextInt(5) + 1}' : null,
      };
      
      final token = TokenModel(
        id: 'token_${i}_${startDate.millisecondsSinceEpoch}_${_random.nextInt(10000)}',
        userId: user.id,
        tokenNumber: 'T${startDate.year}${startDate.month.toString().padLeft(2, '0')}-${(i + 1).toString().padLeft(4, '0')}',
        purchaseDate: purchaseDate,
        validUntil: purchaseDate.add(const Duration(hours: 24)),
        status: status,
        usedAt: usedAt,
        price: basePrice,
        discountAmount: discountAmount,
        discountReason: discountReason,
        monthlySequence: i + 1,
        purchaseMonth: monthKey,
        analyticsData: analyticsData,
      );
      
      tokens.add(token);
    }
    
    return tokens;
  }

  /// Select user with weighted randomness (Pareto principle)
  UserModel _selectWeightedUser(List<UserModel> users) {
    // 80% of purchases come from 20% of users
    if (_random.nextDouble() < 0.8) {
      final heavyUserCount = (users.length * 0.2).ceil();
      return users[_random.nextInt(heavyUserCount)];
    } else {
      return users[_random.nextInt(users.length)];
    }
  }
  
  /// Generate realistic purchase dates with patterns
  List<DateTime> _generateRealisticDates(DateTime start, DateTime end, int count) {
    final List<DateTime> dates = [];
    final totalDays = end.difference(start).inDays;
    
    for (int i = 0; i < count; i++) {
      // Weighted random day selection (favor weekdays)
      int dayOffset;
      if (_random.nextDouble() < 0.7) {
        // Weekdays preferred
        dayOffset = _random.nextInt(totalDays);
        final testDate = start.add(Duration(days: dayOffset));
        if (testDate.weekday > 5) {
          dayOffset = (dayOffset + _random.nextInt(2) + 1) % totalDays;
        }
      } else {
        dayOffset = _random.nextInt(totalDays);
      }
      
      // Weighted random hour selection (favor lunch hours)
      int hour;
      if (_random.nextDouble() < 0.4) {
        hour = 11 + _random.nextInt(3); // 11 AM - 1 PM (lunch time)
      } else if (_random.nextDouble() < 0.3) {
        hour = 8 + _random.nextInt(3); // 8 AM - 10 AM (morning)
      } else {
        hour = 8 + _random.nextInt(14); // 8 AM - 9 PM
      }
      
      final minute = _random.nextInt(60);
      final second = _random.nextInt(60);
      
      final date = start.add(Duration(
        days: dayOffset,
        hours: hour,
        minutes: minute,
        seconds: second,
      ));
      
      dates.add(date);
    }
    
    // Sort by date
    dates.sort();
    return dates;
  }
  
  String _getTimeOfDay(DateTime date) {
    final hour = date.hour;
    if (hour < 6) return 'night';
    if (hour < 12) return 'morning';
    if (hour < 18) return 'afternoon';
    return 'evening';
  }
  
  String _getDayOfWeek(DateTime date) {
    const days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
    return days[date.weekday % 7];
  }
  
  /// Clear all sample data
  Future<void> clearSampleData() async {
    try {
      debugPrint('🗑️ Clearing sample data...');
      
      // Delete all tokens
      final tokensSnapshot = await _firestore.collection('tokens').get();
      final batch = _firestore.batch();
      
      for (final doc in tokensSnapshot.docs) {
        batch.delete(doc.reference);
      }
      
      // Delete all users (except admin)
      final usersSnapshot = await _firestore.collection('users').get();
      for (final doc in usersSnapshot.docs) {
        final userData = doc.data();
        if (userData['email'] != 'admin@gmail.com') {
          batch.delete(doc.reference);
        }
      }
      
      await batch.commit();
      debugPrint('✅ Sample data cleared successfully!');
      
    } catch (e) {
      debugPrint('❌ Error clearing sample data: $e');
      rethrow;
    }
  }
  
  /// Generate sample PayPal transactions
  Future<void> generateSamplePayPalTransactions(List<TokenModel> tokens) async {
    try {
      final batch = _firestore.batch();
      
      // Create transactions for some tokens
      for (int i = 0; i < tokens.length; i += 3) {
        final token = tokens[i];
        
        final transaction = {
          'paymentId': 'PAY-${_random.nextInt(999999).toString().padLeft(6, '0')}',
          'orderId': 'ORD-${_random.nextInt(999999).toString().padLeft(6, '0')}',
          'userId': token.userId,
          'tokenCount': 1,
          'amount': token.finalPrice,
          'currency': 'USD',
          'status': 'COMPLETED',
          'timestamp': Timestamp.fromDate(token.purchaseDate),
          'source': 'lunch_token_app',
          'additionalData': {
            'tokenId': token.id,
            'paymentMethod': 'paypal',
          },
        };
        
        final transactionRef = _firestore.collection('paypal_transactions').doc();
        batch.set(transactionRef, transaction);
      }
      
      await batch.commit();
      debugPrint('✅ Sample PayPal transactions generated!');
      
    } catch (e) {
      debugPrint('❌ Error generating PayPal transactions: $e');
    }
  }
} 