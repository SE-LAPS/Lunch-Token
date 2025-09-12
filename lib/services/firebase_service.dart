import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';
import '../models/token_model.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Collections
  static const String usersCollection = 'users';
  static const String tokensCollection = 'tokens';
  static const String transactionsCollection = 'transactions';

  // User operations
  static Future<void> createUser(UserModel user) async {
    try {
      await _firestore.collection(usersCollection).doc(user.id).set(user.toMap());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  static Future<UserModel?> getUser(String userId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(usersCollection).doc(userId).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  static Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(usersCollection).doc(userId).update(data);
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  // Token operations
  static Future<void> createToken(TokenModel token) async {
    try {
      await _firestore.collection(tokensCollection).doc(token.id).set(token.toMap());
    } catch (e) {
      throw Exception('Failed to create token: $e');
    }
  }

  static Future<TokenModel?> getToken(String tokenId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(tokensCollection).doc(tokenId).get();
      if (doc.exists && doc.data() != null) {
        return TokenModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get token: $e');
    }
  }

  static Future<List<TokenModel>> getUserTokens(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(tokensCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => TokenModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get user tokens: $e');
    }
  }

  static Future<void> updateToken(String tokenId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection(tokensCollection).doc(tokenId).update(data);
    } catch (e) {
      throw Exception('Failed to update token: $e');
    }
  }

  static Future<void> deleteToken(String tokenId) async {
    try {
      await _firestore.collection(tokensCollection).doc(tokenId).delete();
    } catch (e) {
      throw Exception('Failed to delete token: $e');
    }
  }

  // Transaction operations
  static Future<void> createTransaction(Map<String, dynamic> transaction) async {
    try {
      await _firestore.collection(transactionsCollection).add(transaction);
    } catch (e) {
      throw Exception('Failed to create transaction: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getUserTransactions(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(transactionsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => {
                'id': doc.id,
                ...doc.data() as Map<String, dynamic>,
              })
          .toList();
    } catch (e) {
      throw Exception('Failed to get user transactions: $e');
    }
  }

  // Utility methods
  static String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  static User? getCurrentUser() {
    return _auth.currentUser;
  }

  static Stream<DocumentSnapshot> watchUser(String userId) {
    return _firestore.collection(usersCollection).doc(userId).snapshots();
  }

  static Stream<QuerySnapshot> watchUserTokens(String userId) {
    return _firestore
        .collection(tokensCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  // Batch operations
  static Future<void> performBatchWrite(List<Map<String, dynamic>> operations) async {
    try {
      WriteBatch batch = _firestore.batch();

      for (var operation in operations) {
        String type = operation['type'];
        String collection = operation['collection'];
        String docId = operation['docId'];
        Map<String, dynamic>? data = operation['data'];

        DocumentReference docRef = _firestore.collection(collection).doc(docId);

        switch (type) {
          case 'set':
            batch.set(docRef, data!);
            break;
          case 'update':
            batch.update(docRef, data!);
            break;
          case 'delete':
            batch.delete(docRef);
            break;
        }
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to perform batch write: $e');
    }
  }
}

