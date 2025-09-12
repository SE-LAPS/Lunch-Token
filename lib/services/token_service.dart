import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/token_model.dart';
import '../utils/constants.dart';

class TokenService extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  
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

      final tokenId = _uuid.v4();
      final tokenNumber = 'T-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      
      final newToken = TokenModel(
        id: tokenId,
        userId: userId,
        tokenNumber: tokenNumber,
        purchaseDate: DateTime.now(),
        validUntil: DateTime.now().add(Duration(hours: TokenLimits.tokenValidityHours)),
        status: TokenStatus.active,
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

  Future<bool> useToken(String tokenId) async {
    try {
      await _firestore.collection('tokens').doc(tokenId).update({
        'status': 'used',
        'usedAt': DateTime.now().toIso8601String(),
      });

      final tokenIndex = _tokens.indexWhere((token) => token.id == tokenId);
      if (tokenIndex != -1) {
        _tokens[tokenIndex] = TokenModel(
          id: _tokens[tokenIndex].id,
          userId: _tokens[tokenIndex].userId,
          tokenNumber: _tokens[tokenIndex].tokenNumber,
          purchaseDate: _tokens[tokenIndex].purchaseDate,
          validUntil: _tokens[tokenIndex].validUntil,
          status: TokenStatus.used,
          usedAt: DateTime.now(),
        );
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