import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/token_model.dart';
import '../utils/constants.dart';
import 'dart:async';

class AdminService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Admin credentials
  static const String _adminEmail = 'admin@gmail.com';
  static const String _adminPassword = 'admin123';
  
  bool _isAdminLoggedIn = false;
  List<UserModel> _allUsers = [];
  List<TokenModel> _allTokens = [];
  List<Map<String, dynamic>> _paypalTransactions = [];
  Map<String, dynamic> _appStats = {};
  bool _isLoading = false;

  // Stream subscriptions for real-time updates
  StreamSubscription<QuerySnapshot>? _usersSubscription;
  StreamSubscription<QuerySnapshot>? _tokensSubscription;
  StreamSubscription<QuerySnapshot>? _paypalSubscription;
  Timer? _statsUpdateTimer;

  // Getters
  bool get isAdminLoggedIn => _isAdminLoggedIn;
  List<UserModel> get allUsers => _allUsers;
  List<TokenModel> get allTokens => _allTokens;
  List<Map<String, dynamic>> get paypalTransactions => _paypalTransactions;
  Map<String, dynamic> get appStats => _appStats;
  bool get isLoading => _isLoading;

  /// Admin login with Firebase authentication and real-time setup
  Future<bool> loginAdmin(String email, String password) async {
    debugPrint('Admin login attempt: $email');
    
    if (email.trim().toLowerCase() == _adminEmail.toLowerCase() && 
        password == _adminPassword) {
      
      debugPrint('Admin credentials validated, proceeding with Firebase authentication');
      _isLoading = true;
      notifyListeners();

      try {
        // Try to sign in with Firebase
        try {
          await _auth.signInWithEmailAndPassword(
            email: _adminEmail,
            password: _adminPassword,
          );
          debugPrint('Admin Firebase sign-in successful');
        } catch (authError) {
          debugPrint('Admin sign-in failed, attempting to create admin account: $authError');
          
          // If sign-in fails, try to create the admin account
          try {
            UserCredential result = await _auth.createUserWithEmailAndPassword(
              email: _adminEmail,
              password: _adminPassword,
            );
            
            // Create admin user document in Firestore
            if (result.user != null) {
              await _firestore.collection('users').doc(result.user!.uid).set({
                'name': 'Administrator',
                'email': _adminEmail,
                'tokenBalance': 0,
                'isAdmin': true,
                'createdAt': FieldValue.serverTimestamp(),
              });
              debugPrint('Admin account created successfully');
            }
          } catch (createError) {
            debugPrint('Failed to create admin account: $createError');
            _isLoading = false;
            notifyListeners();
            return false;
          }
        }
        
        // Ensure admin user document exists with proper admin flag
        await _ensureAdminUserDocument();
        
        _isAdminLoggedIn = true;
        debugPrint('Admin login successful, setting up dashboard');
        
        // Set up real-time listeners (don't fail login if these have permission issues)
        try {
          await _setupRealTimeListeners();
        } catch (e) {
          debugPrint('Real-time listeners setup failed, but continuing with admin login: $e');
        }
        
        // Start periodic stats updates
        _startStatsUpdates();
        
        _isLoading = false;
        notifyListeners();
        debugPrint('Admin login completed successfully');
        return true;
      } catch (e) {
        debugPrint('Admin setup failed: $e');
        _isLoading = false;
        notifyListeners();
        return false;
      }
    }
    
    debugPrint('Invalid admin credentials provided');
    return false;
  }

  /// Admin logout with cleanup
  void logoutAdmin() {
    _isAdminLoggedIn = false;
    
    // Cancel all subscriptions
    _usersSubscription?.cancel();
    _tokensSubscription?.cancel();
    _paypalSubscription?.cancel();
    _statsUpdateTimer?.cancel();
    
    // Clear data
    _allUsers.clear();
    _allTokens.clear();
    _paypalTransactions.clear();
    _appStats.clear();
    
    // Sign out from Firebase
    _auth.signOut();
    
    notifyListeners();
  }

  /// Ensure admin user document exists in Firestore with proper admin flag
  Future<void> _ensureAdminUserDocument() async {
    try {
      final currentUser = _auth.currentUser;
      if (currentUser == null) return;

      final userDoc = await _firestore.collection('users').doc(currentUser.uid).get();
      
      if (!userDoc.exists) {
        // Create admin user document
        await _firestore.collection('users').doc(currentUser.uid).set({
          'name': 'Administrator',
          'email': _adminEmail,
          'tokenBalance': 0,
          'isAdmin': true,
          'createdAt': FieldValue.serverTimestamp(),
        });
        debugPrint('Admin user document created');
      } else {
        // Update existing document to ensure it has admin flag
        await _firestore.collection('users').doc(currentUser.uid).update({
          'isAdmin': true,
        });
        debugPrint('Admin user document updated with admin flag');
      }
    } catch (e) {
      debugPrint('Error ensuring admin user document: $e');
    }
  }

    /// Set up real-time listeners for all Firebase collections
  Future<void> _setupRealTimeListeners() async {
    // Real-time users listener
    try {
      _usersSubscription = _firestore
          .collection('users')
          .snapshots()
          .listen((snapshot) {
        _allUsers = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id; // Add document ID to data map
          return UserModel.fromMap(data);
        }).toList();

        // Sort by creation date (newest first)
        _allUsers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        _calculateAppStats();
        notifyListeners();
      }, onError: (error) {
        debugPrint('Error in users stream: $error');
      });
    } catch (e) {
      debugPrint('Failed to set up users listener: $e');
    }

    // Real-time tokens listener
    try {
      _tokensSubscription = _firestore
          .collection('tokens')
          .snapshots()
          .listen((snapshot) {
        _allTokens = snapshot.docs.map((doc) {
          final data = doc.data();
          return TokenModel.fromMap(data);
        }).toList();

        // Sort by purchase date (newest first)
        _allTokens.sort((a, b) => b.purchaseDate.compareTo(a.purchaseDate));
        _calculateAppStats();
        notifyListeners();
      }, onError: (error) {
        debugPrint('Error in tokens stream: $error');
      });
    } catch (e) {
      debugPrint('Failed to set up tokens listener: $e');
    }

    // Real-time PayPal transactions listener
    try {
      _paypalSubscription = _firestore
          .collection('paypal_transactions')
          .snapshots()
          .listen((snapshot) {
        _paypalTransactions = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return data;
        }).toList();

        // Sort by transaction date (newest first)
        _paypalTransactions.sort((a, b) {
          DateTime getDate(dynamic timestamp) {
            if (timestamp is Timestamp) {
              return timestamp.toDate();
            } else if (timestamp is String) {
              return DateTime.parse(timestamp);
            } else if (timestamp is DateTime) {
              return timestamp;
            }
            return DateTime.now();
          }
          
          final dateA = getDate(a['timestamp']);
          final dateB = getDate(b['timestamp']);
          return dateB.compareTo(dateA);
        });
        
        _calculateAppStats();
        notifyListeners();
      }, onError: (error) {
        debugPrint('Error in PayPal transactions stream: $error');
      });
    } catch (e) {
      debugPrint('Failed to set up PayPal transactions listener: $e');
    }
  }

  /// Start periodic statistics updates
  void _startStatsUpdates() {
    // Update stats every 30 seconds
    _statsUpdateTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _calculateAppStats();
    });
    
    // Initial calculation
    _calculateAppStats();
  }

  /// Refresh all data manually
  Future<void> refreshData() async {
    _calculateAppStats();
    notifyListeners();
  }

  /// Calculate app statistics (private method)
  void _calculateAppStats() {
    try {
      final totalUsers = _allUsers.length;
      final totalTokens = _allTokens.length;
      
      final activeTokens = _allTokens.where((token) => 
          token.status == TokenStatus.active && !token.isExpired).length;
      
      final usedTokens = _allTokens.where((token) => 
          token.status == TokenStatus.used).length;
      
      final expiredTokens = _allTokens.where((token) => 
          token.status == TokenStatus.expired || token.isExpired).length;

      // Calculate revenue (assuming $5 per token)
      final totalRevenue = totalTokens * 5.0;

      // Get recent activity (last 7 days)
      final sevenDaysAgo = DateTime.now().subtract(const Duration(days: 7));
      final recentUsers = _allUsers.where((user) => 
          user.createdAt.isAfter(sevenDaysAgo)).length;
      
      final recentTokens = _allTokens.where((token) => 
          token.purchaseDate.isAfter(sevenDaysAgo)).length;

      // Monthly statistics
      final now = DateTime.now();
      final firstDayOfMonth = DateTime(now.year, now.month, 1);
      final monthlyTokens = _allTokens.where((token) => 
          token.purchaseDate.isAfter(firstDayOfMonth)).length;
      
      final monthlyRevenue = monthlyTokens * 5.0;

      _appStats = {
        'totalUsers': totalUsers,
        'totalTokens': totalTokens,
        'activeTokens': activeTokens,
        'usedTokens': usedTokens,
        'expiredTokens': expiredTokens,
        'totalRevenue': totalRevenue,
        'recentUsers': recentUsers,
        'recentTokens': recentTokens,
        'monthlyTokens': monthlyTokens,
        'monthlyRevenue': monthlyRevenue,
        'lastUpdated': DateTime.now(),
      };
    } catch (e) {
      debugPrint('Error calculating stats: $e');
      _appStats = {};
    }
  }

  /// Get user by ID
  UserModel? getUserById(String userId) {
    try {
      return _allUsers.firstWhere((user) => user.id == userId);
    } catch (e) {
      return null;
    }
  }

  /// Get tokens by user ID
  List<TokenModel> getTokensByUserId(String userId) {
    return _allTokens.where((token) => token.userId == userId).toList();
  }

  /// Delete user (admin function)
  Future<bool> deleteUser(String userId) async {
    try {
      // Delete user document
      await _firestore.collection('users').doc(userId).delete();
      
      // Delete all user's tokens
      final userTokens = _allTokens.where((token) => token.userId == userId).toList();
      for (final token in userTokens) {
        await _firestore.collection('tokens').doc(token.id).delete();
      }

      // Data will be automatically updated via real-time listeners
      return true;
    } catch (e) {
      debugPrint('Error deleting user: $e');
      return false;
    }
  }

  /// Search users
  List<UserModel> searchUsers(String query) {
    if (query.isEmpty) return _allUsers;
    
    final lowercaseQuery = query.toLowerCase();
    return _allUsers.where((user) => 
        user.name.toLowerCase().contains(lowercaseQuery) ||
        user.email.toLowerCase().contains(lowercaseQuery) ||
        user.id.contains(query)
    ).toList();
  }

  /// Get daily token statistics for chart
  Map<String, int> getDailyTokenStats(int days) {
    final Map<String, int> dailyStats = {};
    final now = DateTime.now();

    for (int i = days - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dateKey = '${date.month}/${date.day}';
      
      final tokensForDay = _allTokens.where((token) => 
          token.purchaseDate.year == date.year &&
          token.purchaseDate.month == date.month &&
          token.purchaseDate.day == date.day
      ).length;
      
      dailyStats[dateKey] = tokensForDay;
    }

    return dailyStats;
  }

  /// Get token status distribution
  Map<String, int> getTokenStatusDistribution() {
    return {
      'Active': _allTokens.where((token) => 
          token.status == TokenStatus.active && !token.isExpired).length,
      'Used': _allTokens.where((token) => 
          token.status == TokenStatus.used).length,
      'Expired': _allTokens.where((token) => 
          token.status == TokenStatus.expired || token.isExpired).length,
    };
  }

  /// Store PayPal transaction in Firebase for real-time tracking
  Future<void> storePayPalTransaction({
    required String paymentId,
    required String orderId,
    required String userId,
    required int tokenCount,
    required double amount,
    required String status,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      await _firestore.collection('paypal_transactions').add({
        'paymentId': paymentId,
        'orderId': orderId,
        'userId': userId,
        'tokenCount': tokenCount,
        'amount': amount,
        'currency': 'USD',
        'status': status,
        'timestamp': FieldValue.serverTimestamp(),
        'source': 'lunch_token_app',
        'additionalData': additionalData ?? {},
      });
      debugPrint('PayPal transaction stored: $paymentId');
    } catch (e) {
      debugPrint('Error storing PayPal transaction: $e');
    }
  }

  /// Get recent PayPal transactions
  List<Map<String, dynamic>> getRecentPayPalTransactions({int limit = 10}) {
    return _paypalTransactions.take(limit).toList();
  }

  /// Get PayPal revenue statistics
  Map<String, dynamic> getPayPalStats() {
    final totalTransactions = _paypalTransactions.length;
    final totalRevenue = _paypalTransactions.fold<double>(
      0.0, 
      (sum, transaction) => sum + ((transaction['amount'] as num?)?.toDouble() ?? 0.0)
    );
    
    final successfulTransactions = _paypalTransactions
        .where((transaction) => transaction['status'] == 'COMPLETED')
        .length;

    // This month's transactions
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final monthlyTransactions = _paypalTransactions.where((transaction) {
      DateTime getDate(dynamic timestamp) {
        if (timestamp is Timestamp) {
          return timestamp.toDate();
        } else if (timestamp is String) {
          return DateTime.parse(timestamp);
        } else if (timestamp is DateTime) {
          return timestamp;
        }
        return DateTime.now();
      }
      
      final timestamp = getDate(transaction['timestamp']);
      return timestamp.isAfter(firstDayOfMonth);
    }).length;

    return {
      'totalTransactions': totalTransactions,
      'totalRevenue': totalRevenue,
      'successfulTransactions': successfulTransactions,
      'monthlyTransactions': monthlyTransactions,
      'averageTransactionValue': totalTransactions > 0 ? totalRevenue / totalTransactions : 0.0,
    };
  }

  @override
  void dispose() {
    _usersSubscription?.cancel();
    _tokensSubscription?.cancel();
    _paypalSubscription?.cancel();
    _statsUpdateTimer?.cancel();
    super.dispose();
  }
} 